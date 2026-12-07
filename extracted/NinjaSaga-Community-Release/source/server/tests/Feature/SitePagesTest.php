<?php

namespace Tests\Feature;

use App\Game\Events\Calendar;
use App\Game\Events\EventAnnouncer;
use App\Game\Support\Clans;
use App\Game\Support\GameDb;
use App\Game\Support\Seasons;
use App\Models\Character;
use App\Models\NewsPost;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Tests\TestCase;

class SitePagesTest extends TestCase
{
    use RefreshDatabase;

    private function ninja(string $name, array $stats = [], string $role = User::ROLE_PLAYER): Character
    {
        $user = User::factory()->create();
        $user->forceFill(['role' => $role])->save();
        $c = new Character();
        $c->forceFill(['user_id' => $user->id, 'name' => $name, 'gender' => 0, 'rank' => 1, 'hair' => '01_0', 'face' => '01_0',
            'equipped_weapon' => 1, 'equipped_body_set' => 1, 'equipped_skills' => '', 'inv_slots' => []] + $stats)->save();

        return $c;
    }

    private function pvp(Character $c, int $points, int $win, int $lose): void
    {
        GameDb::table('character_pvp')->insert([
            'character_id' => $c->id, 'season' => Seasons::current('pvp')['number'], 'season_points' => $points,
            'season_win' => $win, 'season_lose' => $lose, 'updated_at' => now(),
        ]);
    }

    public function test_public_pages_render(): void
    {
        foreach (['/', '/news', '/news?server=classic', '/leaderboard/pve', '/leaderboard/pvp', '/clans', '/clan-war', '/terms'] as $url) {
            $this->get($url)->assertOk();
        }
    }

    public function test_pvp_ladder_orders_by_points_and_hides_banned_and_staff(): void
    {
        $this->pvp($this->ninja('Second'), 300, 9, 2);
        $this->pvp($this->ninja('First'), 900, 30, 4);
        $this->ninja('NoBattles');
        $this->pvp($this->ninja('StaffChar', [], User::ROLE_ADMIN), 5000, 1, 0);
        $cheater = $this->ninja('Cheater');
        $this->pvp($cheater, 7000, 99, 0);
        $cheater->user->ban('test');
        Cache::flush();

        $this->get('/leaderboard/pvp')
            ->assertOk()
            ->assertSeeInOrder(['First', '900', 'Second', '300'])
            ->assertDontSee('NoBattles')
            ->assertDontSee('StaffChar')
            ->assertDontSee('Cheater');
    }

    public function test_level_ladder(): void
    {
        $this->ninja('Lower', ['level' => 40, 'xp' => 10]);
        $this->ninja('Higher', ['level' => 60, 'xp' => 5]);

        $this->get('/leaderboard/pve')->assertOk()->assertSeeInOrder(['Higher', 'Lower']);
    }

    public function test_clan_ranking_and_war_results(): void
    {
        $master = $this->ninja('Pain');
        foreach ([['Akatsuki', 5000], ['Leaf', 7000]] as [$name, $rep]) {
            GameDb::table('clans')->insert(['name' => $name, 'master_id' => $master->id, 'season' => Clans::season(), 'reputation' => $rep,
                'member_slots' => 20, 'buildings' => '{}', 'created_at' => now(), 'updated_at' => now()]);
        }
        $this->get('/clans')->assertOk()->assertSeeInOrder(['Leaf', '7,000', 'Akatsuki', '5,000']);

        GameDb::table('clan_season_results')->insert([
            ['season' => 1, 'rank' => 1, 'clan_id' => 2, 'name' => 'Leaf', 'reputation' => 7000, 'members' => 3, 'created_at' => now()],
            ['season' => 1, 'rank' => 2, 'clan_id' => 1, 'name' => 'Akatsuki', 'reputation' => 5000, 'members' => 1, 'created_at' => now()],
        ]);
        $this->get('/clan-war')->assertOk()->assertSee('Season 1')->assertSeeInOrder(['Leaf', '7,000', 'Akatsuki', '5,000']);
    }

    public function test_news_shows_only_published_posts_and_strips_html(): void
    {
        NewsPost::create(['title' => 'Grand Opening', 'body' => "**Welcome!**\n\n<script>alert(1)</script>\n\n[bad](javascript:alert(1))", 'published_at' => now()->subHour()]);
        NewsPost::create(['title' => 'Secret Draft', 'body' => 'x']);
        NewsPost::create(['title' => 'Next Week', 'body' => 'x', 'published_at' => now()->addWeek()]);

        $this->get('/news')->assertOk()->assertSee('Grand Opening')->assertDontSee('Secret Draft')->assertDontSee('Next Week');

        $html = $this->get('/news/grand-opening')->assertOk()->assertSee('<strong>Welcome!</strong>', false)->getContent();
        $this->assertStringNotContainsString('<script>alert', $html);
        $this->assertStringNotContainsString('javascript:alert', $html);

        $this->get('/news/next-week')->assertNotFound();
        $this->get('/news/secret-draft')->assertNotFound();
    }

    public function test_sitemap_and_robots(): void
    {
        NewsPost::create(['title' => 'Big Update', 'body' => 'x', 'published_at' => now()->subHour()]);
        NewsPost::create(['title' => 'Hidden Draft', 'body' => 'x']);

        $xml = $this->get('/sitemap.xml')->assertOk()->assertHeader('Content-Type', 'application/xml; charset=UTF-8')->getContent();
        $this->assertStringContainsString('<loc>' . route('site.news.show', 'big-update') . '</loc>', $xml);
        $this->assertStringContainsString('<loc>' . route('site.home') . '</loc>', $xml);
        $this->assertStringNotContainsString('hidden-draft', $xml);
        $this->assertNotFalse(simplexml_load_string($xml));

        $this->get('/robots.txt')->assertOk()->assertSee('Sitemap: ' . route('site.sitemap'));
    }

    public function test_a_replaced_post_keeps_its_link(): void
    {
        config(['genjutsu.news_moved' => ['old-post' => 'new-post']]);
        $new = NewsPost::create(['title' => 'New Post', 'body' => 'x']);   // a draft for now

        $this->get('/news/old-post')->assertRedirect(route('site.news'))->assertStatus(302);
        $new->forceFill(['published_at' => now()->subMinute()])->save();
        $this->get('/news/old-post')->assertRedirect(route('site.news.show', 'new-post'))->assertStatus(301);
        $this->get('/news/never-was')->assertNotFound();
    }

    public function test_news_belongs_to_a_server(): void
    {
        config(['genjutsu.servers.sage.enabled' => true]);
        NewsPost::create(['title' => 'Classic Patch', 'server' => 'classic', 'body' => 'a', 'published_at' => now()]);
        NewsPost::create(['title' => 'Sage Patch', 'server' => 'sage', 'body' => 'b', 'published_at' => now()]);
        NewsPost::create(['title' => 'Site Notice', 'server' => 'all', 'body' => 'c', 'published_at' => now()]);

        $this->get('/news?server=classic')->assertOk()->assertSee('Classic Patch')->assertSee('Site Notice')->assertDontSee('Sage Patch');
        $this->get('/news?server=sage')->assertOk()->assertSee('Sage Patch')->assertSee('Site Notice')->assertDontSee('Classic Patch');
    }

    public function test_events_announce_themselves_once(): void
    {
        GameDb::table('game_events')->insert([
            'key' => 'test_event', 'name' => 'Test Event', 'recurrence' => 'weekly', 'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]),
            'params' => json_encode(['news' => ['title' => 'Test Event is on!', 'body' => 'Play now.']]), 'enabled' => true,
            'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();

        $this->assertSame(['Test Event is on!'], EventAnnouncer::run());
        $this->assertSame([], EventAnnouncer::run());
        $post = NewsPost::where('title', 'Test Event is on!')->firstOrFail();
        $this->assertSame('classic', $post->server);
        $this->get('/news')->assertOk()->assertSee('Test Event is on!');
    }

    public function test_an_event_that_runs_every_day_is_announced_once_a_week(): void
    {
        $this->travelTo(CarbonImmutable::parse('2026-11-04 10:00', config('genjutsu.game_timezone')));   // a Wednesday
        GameDb::table('game_events')->insert([
            'key' => 'daily_event', 'name' => 'Daily Event', 'recurrence' => 'weekly', 'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]),
            'params' => json_encode(['news' => ['title' => 'Daily Event is on!', 'body' => 'Play now.']]), 'enabled' => true,
            'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
        $this->assertSame(['Daily Event is on!'], EventAnnouncer::run());

        $this->travel(1)->days();
        Calendar::forget();
        $this->assertSame([], EventAnnouncer::run());

        $this->travel(6)->days();
        Calendar::forget();
        $this->assertSame(['Daily Event is on!'], EventAnnouncer::run());
    }

    public function test_play_goes_straight_to_the_only_open_server(): void
    {
        $user = User::factory()->create();
        $this->actingAs($user)->get('/play')->assertRedirect(route('site.play.server', 'classic'));
        $this->get('/play/classic')->assertOk()->assertDontSee('Change server')->assertCookie(\App\Support\GameServers::COOKIE, 'classic');
        $this->get('/play/sage')->assertRedirect(route('site.play'));
    }

    public function test_play_offers_the_server_choice_when_two_are_open(): void
    {
        config(['genjutsu.servers.sage.enabled' => true]);
        $user = User::factory()->create();
        $this->actingAs($user)->get('/play')->assertOk()->assertSee('Choose Your Server')->assertSee('Play Classic');
        $this->get('/play/classic')->assertOk()->assertSee('Change server');
        $this->get('/play/sage')->assertOk();
    }

    public function test_news_slugs_are_unique(): void
    {
        $a = NewsPost::create(['title' => 'Patch Notes', 'body' => 'a', 'published_at' => now()]);
        $b = NewsPost::create(['title' => 'Patch Notes', 'body' => 'b', 'published_at' => now()]);

        $this->assertSame('patch-notes', $a->slug);
        $this->assertSame('patch-notes-2', $b->slug);
    }
}
