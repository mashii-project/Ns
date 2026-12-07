<?php

namespace Tests\Feature;

use App\Automation\Automation;
use App\Filament\Pages\SiteSettings;
use App\Filament\Resources\NewsPosts\Pages\ListNewsPosts;
use App\Models\AutomationDeadLetter;
use App\Models\NewsPost;
use App\Models\SocialShare;
use App\Models\User;
use App\Social\DiscordNews;
use App\Social\Social;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request as HttpRequest;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Livewire\Livewire;
use Tests\TestCase;

/** News shared on the Discord news channel (once, retried, dead letters, admin) and the RSS feed Zapier posts on Facebook. */
class SocialShareTest extends TestCase
{
    use RefreshDatabase;

    private const WEBHOOK = 'https://discord.com/api/webhooks/123456789012345678/abcdefghijklmnopqrstuvwxyz0123456789ABCD';

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        config([
            'social.share' => ['enabled' => true, 'auto_posts' => true],
            'social.discord.news_webhook' => self::WEBHOOK,
        ]);
    }

    private function news(string $title, array $extra = []): NewsPost
    {
        $post = NewsPost::create(array_merge(['title' => $title, 'server' => 'all', 'summary' => "About $title", 'body' => 'Text', 'published_at' => now()->subMinute()], $extra));
        if (isset($extra['source_key'])) {
            $post->source_key = $extra['source_key'];
            $post->save();
        }

        return $post;
    }

    public function test_new_posts_go_to_the_discord_news_channel_once(): void
    {
        Http::fake(['discord.com/*' => Http::response(['id' => '555'])]);
        $post = $this->news('Dragon Hunt is back');
        $this->news('Quiet post', ['share' => false]);
        $this->news('Draft', ['published_at' => null]);
        $this->news('Old news', ['published_at' => now()->subDays(3)]);

        Social::run();
        Social::run();
        Http::assertSentCount(1);
        Http::assertSent(fn (HttpRequest $r) => str_starts_with($r->url(), self::WEBHOOK . '?wait=true')
            && $r['embeds'][0]['title'] === 'Dragon Hunt is back' && $r['embeds'][0]['url'] === route('site.news.show', $post->slug)
            && $r['embeds'][0]['image']['url'] === $post->imageUrl() && $r['allowed_mentions'] === ['parse' => ['everyone']] && $r['content'] === '@everyone');
        $this->assertSame(['sent'], SocialShare::pluck('status')->all());
        $this->assertSame('555', SocialShare::value('remote_id'));

        // automatic posts can be left out
        config(['social.share.auto_posts' => false]);
        $this->news('Special Deals are open!', ['source_key' => 'classic:event:deals:2026-W45']);
        Social::run();
        $this->assertSame(1, SocialShare::count());

        $this->assertFalse(DiscordNews::validWebhook('https://evil.example/api/webhooks/1/abc'));
        config(['social.discord.news_webhook' => null]);
        $this->assertSame([], Social::platforms());
    }

    public function test_a_failing_share_is_tried_three_times_and_slow_down_answers_wait(): void
    {
        $answer = Http::response(['message' => 'Unknown Webhook', 'code' => 10015], 404);
        Http::fake(function () use (&$answer) {
            return $answer;
        });
        $this->news('Season rewards');

        Social::run();
        $share = SocialShare::sole();
        $this->assertSame(['pending', 1], [$share->status, $share->tries]);
        Social::run();
        $this->assertSame(1, $share->fresh()->tries);   // waits a minute first
        $this->travel(61)->seconds();
        Social::run();
        $this->travel(301)->seconds();
        Social::run();
        $share->refresh();
        $this->assertSame(['failed', 3], [$share->status, $share->tries]);
        $this->assertStringContainsString('Unknown Webhook', $share->error);
        $this->assertSame(1, AutomationDeadLetter::open()->where('module', 'social:discord')->count());

        $answer = Http::response(['message' => 'You are being rate limited.', 'retry_after' => 2.5], 429);
        $this->assertSame(1, Social::retry());
        Social::run();
        $share->refresh();
        $this->assertSame(['pending', 0], [$share->status, $share->tries]);   // a slow down uses no try
        $this->assertTrue($share->next_try_at->between(now()->addSeconds(2), now()->addSeconds(4)));

        $answer = Http::response(['id' => '999']);
        $this->travel(5)->seconds();
        Social::run();
        $this->assertSame('sent', $share->fresh()->status);
        $this->assertSame(0, AutomationDeadLetter::open()->where('module', 'social:discord')->count());   // closed by itself
    }

    public function test_the_rss_feed_lists_the_shared_news_for_zapier(): void
    {
        $older = $this->news('Tom & Jerry <3 the Arena', ['published_at' => now()->subHours(2)]);
        $newer = $this->news('Dragon Hunt is back');
        $this->news('Quiet post', ['share' => false]);
        $this->news('Draft', ['published_at' => null]);
        $this->news('Special Deals are open!', ['source_key' => 'classic:event:deals:2026-W45', 'published_at' => now()->subHour()]);

        $response = $this->get('/news/rss.xml')->assertOk()->assertHeader('Content-Type', 'application/rss+xml; charset=UTF-8');
        $this->assertSame([], $response->headers->getCookies());   // no session: Cloudflare and Zapier get the same file
        $rss = simplexml_load_string($response->getContent());
        $this->assertNotFalse($rss);
        $items = [];
        foreach ($rss->channel->item as $item) {
            $items[] = $item;
        }
        $this->assertSame(['Dragon Hunt is back', 'Special Deals are open!', 'Tom & Jerry <3 the Arena'], array_map(fn ($i) => (string) $i->title, $items));
        $this->assertSame(route('site.news.show', $newer->slug), (string) $items[0]->link);
        $this->assertSame(route('site.news.show', $newer->slug), (string) $items[0]->guid);
        $this->assertSame($newer->imageUrl(), (string) $items[0]->enclosure['url']);
        // the whole post (summary first) for the Facebook post Zapier makes of it
        $this->assertSame("About Dragon Hunt is back\n\nText", (string) $items[0]->description);
        $this->assertSame($older->published_at->toRfc2822String(), (string) $items[2]->pubDate);

        // the same two switches as the Discord sharing
        config(['social.share.auto_posts' => false]);
        $rss = simplexml_load_string($this->get('/news/rss.xml')->getContent());
        $this->assertSame(2, count($rss->channel->item));
        config(['social.share.enabled' => false]);
        $rss = simplexml_load_string($this->get('/news/rss.xml')->getContent());
        $this->assertSame(0, count($rss->channel->item));
        $this->assertSame(route('site.news.rss'), (string) $rss->channel->children('http://www.w3.org/2005/Atom')->link->attributes()['href']);

        // the site's pages point feed readers at it
        $this->get('/news')->assertOk()->assertSee(route('site.news.rss'), false);
    }

    public function test_the_old_facebook_page_way_is_cleaned_up(): void
    {
        $post = $this->news('Patch notes');
        SocialShare::create(['news_post_id' => $post->id, 'platform' => 'discord', 'status' => 'sent', 'sent_at' => now()]);
        DB::table('social_shares')->insert(['news_post_id' => $post->id, 'platform' => 'facebook', 'status' => 'failed', 'tries' => 3, 'created_at' => now(), 'updated_at' => now()]);
        DB::table('site_settings')->insert([
            ['key' => 'facebook.page_token', 'value' => 'old', 'created_at' => now(), 'updated_at' => now()],
            ['key' => 'facebook.app_secret', 'value' => 'old', 'created_at' => now(), 'updated_at' => now()],
            ['key' => 'share.enabled', 'value' => '1', 'created_at' => now(), 'updated_at' => now()],
        ]);
        Automation::deadLetter('social:facebook', 'Sharing failed 3 times', 3);
        Automation::deadLetter('social:facebook-token', 'The Facebook Page token does not work anymore', 1);

        (require database_path('migrations/2026_11_16_000100_remove_facebook_page_sharing.php'))->up();

        $this->assertSame(['discord'], SocialShare::pluck('platform')->all());
        $this->assertSame(0, DB::table('site_settings')->where('key', 'like', 'facebook.%')->count());
        $this->assertSame(1, DB::table('site_settings')->where('key', 'share.enabled')->count());
        $this->assertSame(0, AutomationDeadLetter::open()->where('module', 'like', 'social:facebook%')->count());
    }

    public function test_admin_sees_shares_and_can_share_again(): void
    {
        Http::fake(['*' => Http::response(['message' => 'down'], 500)]);
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
        $post = $this->news('Clan war results');
        SocialShare::create(['news_post_id' => $post->id, 'platform' => 'discord', 'status' => 'failed', 'tries' => 3, 'error' => 'HTTP 500']);

        Livewire::test(ListNewsPosts::class)
            ->assertSee('Discord: failed')
            ->callTableAction('shareAgain', $post);
        $this->assertSame('pending', SocialShare::where('platform', 'discord')->value('status'));

        Livewire::test(SiteSettings::class)->assertSee('Sharing news')->assertSee('News channel webhook')->assertSee('/news/rss.xml')
            ->assertDontSee('Page access token');
        $this->get('/admin/system-status')->assertOk()->assertSee('Discord')->assertDontSee('Facebook Page token');
    }
}
