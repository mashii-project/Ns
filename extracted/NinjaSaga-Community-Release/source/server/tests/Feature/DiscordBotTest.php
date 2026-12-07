<?php

namespace Tests\Feature;

use App\Filament\Pages\SiteSettings;
use App\Models\CharacterMail;
use App\Models\DiscordLink;
use App\Models\DiscordReward;
use App\Models\User;
use App\Social\Discord;
use App\Social\DiscordLinks;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request as HttpRequest;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Livewire\Livewire;
use Tests\TestCase;

/** The Discord bot: signed slash commands, linking with rewards that are never paid twice, roles, the game button. */
class DiscordBotTest extends TestCase
{
    use RefreshDatabase;

    private const GUILD = '900000000000000001';

    private string $secret;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        $pair = sodium_crypto_sign_keypair();
        $this->secret = sodium_crypto_sign_secretkey($pair);
        config(['social.discord' => [
            'news_webhook' => null, 'app_id' => '800000000000000001', 'public_key' => bin2hex(sodium_crypto_sign_publickey($pair)),
            'bot_token' => 'bot-token', 'client_secret' => 'client-secret', 'guild_id' => self::GUILD,
            'linked_role' => '700000000000000001', 'emblem_role' => '700000000000000002',
            'link_reward' => 'gold_20000', 'daily_reward' => 'gold_3000',
        ], 'genjutsu.social.discord' => 'https://discord.gg/genjutsu']);
    }

    /** A request as Discord signs it. */
    private function interaction(array $body, ?int $time = null, bool $badSignature = false): \Illuminate\Testing\TestResponse
    {
        $json = json_encode($body);
        $ts = (string) ($time ?? time());
        $sig = bin2hex(sodium_crypto_sign_detached($ts . $json, $this->secret));
        if ($badSignature) {
            $sig = str_repeat('0', 128);
        }

        return $this->call('POST', '/discord/interactions', [], [], [], [
            'HTTP_X-Signature-Ed25519' => $sig, 'HTTP_X-Signature-Timestamp' => $ts, 'CONTENT_TYPE' => 'application/json',
        ], $json);
    }

    private function command(string $name, string $discordId, array $options = [], ?string $guild = self::GUILD): \Illuminate\Testing\TestResponse
    {
        return $this->interaction(['type' => 2, 'guild_id' => $guild, 'member' => ['user' => ['id' => $discordId]], 'data' => ['name' => $name, 'options' => $options]]);
    }

    /** Discord's answers for the OAuth2 sign-in and the bot. */
    private function fakeDiscord(string $discordId = '111111111111111111', int $memberStatus = 200): void
    {
        Http::fake([
            'discord.com/api/v10/oauth2/token' => Http::response(['access_token' => 'player-token', 'token_type' => 'Bearer']),
            'discord.com/api/v10/users/@me' => Http::response(['id' => $discordId, 'username' => 'naruto', 'global_name' => 'Naruto']),
            'discord.com/api/v10/guilds/*' => fn (HttpRequest $r) => $r->method() === 'GET'
                ? Http::response(['user' => ['id' => $discordId]], $memberStatus)
                : Http::response(null, $r->method() === 'PUT' && !str_contains($r->url(), '/roles/') ? 201 : 204),
            'discord.com/api/v10/applications/*' => fn (HttpRequest $r) => Http::response($r->data()),
        ]);
    }

    private function linkThroughDiscord(User $user): \Illuminate\Testing\TestResponse
    {
        $this->actingAs($user)->get('/discord/link')->assertRedirectContains('https://discord.com/oauth2/authorize?');
        $state = session('discord.state');

        return $this->actingAs($user)->get('/discord/callback?code=abc&state=' . $state);
    }

    public function test_only_requests_signed_by_discord_are_answered(): void
    {
        $this->interaction(['type' => 1])->assertOk()->assertExactJson(['type' => 1]);
        $this->interaction(['type' => 1], null, true)->assertStatus(401);
        $this->interaction(['type' => 1], time() - 900)->assertStatus(401);   // an old request played again
        $this->postJson('/discord/interactions', ['type' => 1])->assertStatus(401);
    }

    public function test_status_top_and_events_commands(): void
    {
        $user = User::factory()->create();
        $this->character($user, 'Kakashi', ['level' => 70, 'xp' => 5]);
        $this->character(User::factory()->create(), 'Guy', ['level' => 65]);

        $this->command('status', '1')->assertOk()->assertJsonPath('type', 4)->assertJsonPath('data.embeds.0.fields.0.name', 'Online');
        $top = $this->command('top', '1', [['name' => 'board', 'value' => 'pve']])->assertOk();
        $this->assertStringStartsWith('1. **Kakashi** Lv 70', $top->json('data.embeds.0.description'));
        $this->assertStringContainsString('2. **Guy** Lv 65', $top->json('data.embeds.0.description'));
        $this->command('top', '1', [['name' => 'board', 'value' => 'clans']])->assertOk()->assertJsonPath('data.embeds.0.title', 'Top 10: Clans');
        $this->command('top', '1', [['name' => 'board', 'value' => 'pvp']])->assertOk()->assertJsonPath('data.embeds.0.title', 'Top 10: Arena');
        $this->command('events', '1')->assertOk()->assertJsonPath('data.embeds.0.fields.0.name', 'Running now');
        $this->command('support', '1')->assertOk()->assertJsonPath('data.content', 'Open a ticket and the team answers you there: ' . route('site.support'));
        $this->command('link', '1')->assertOk()->assertJsonPath('data.flags', 64)->assertJsonPath('data.content', 'Link your Genjutsu account here: ' . route('site.discord.link'));
    }

    public function test_linking_gives_the_reward_once_and_the_daily_reward_once_a_day(): void
    {
        $this->fakeDiscord();
        $user = User::factory()->create();
        $strong = $this->character($user, 'Strong', ['level' => 60]);
        $this->character($user, 'Weak', ['level' => 10]);

        $this->linkThroughDiscord($user)->assertRedirect(route('site.settings') . '#discord')->assertSessionHas('ok_discord');
        $this->assertSame('Naruto', DiscordLink::where('user_id', $user->id)->value('discord_name'));
        $this->assertSame(1, CharacterMail::where('character_id', $strong->id)->where('title', 'Discord linked')->count());
        Http::assertSent(fn (HttpRequest $r) => $r->method() === 'PUT' && str_ends_with($r->url(), '/guilds/' . self::GUILD . '/members/111111111111111111')
            && $r['access_token'] === 'player-token' && $r['roles'] === ['700000000000000001'] && $r->hasHeader('Authorization', 'Bot bot-token'));

        // another game account cannot take the same Discord account
        $other = User::factory()->create();
        $this->linkThroughDiscord($other)->assertSessionHasErrors('discord');
        $this->assertSame(1, DiscordLink::count());

        // unlinking and linking again pays nothing more
        $this->actingAs($user)->post('/discord/unlink')->assertRedirect();
        Http::assertSent(fn (HttpRequest $r) => $r->method() === 'DELETE' && str_ends_with($r->url(), '/roles/700000000000000001'));
        $this->linkThroughDiscord($user);
        $this->assertSame(1, CharacterMail::where('title', 'Discord linked')->count());

        // the daily reward: website button, then /daily the same day
        $this->assertTrue(Discord::gameButton($user)['daily']);
        $this->actingAs($user)->post('/discord/daily')->assertSessionHas('ok_discord', 'Your daily reward is in your game mail.');
        $this->command('daily', '111111111111111111')->assertJsonPath('data.content', 'You already got today\'s reward. Come back tomorrow!');
        $this->assertFalse(Discord::gameButton($user)['daily']);
        $side = \App\Game\Events\SideButtons::forCharacter($strong, $user)['untiyBtn'];
        $this->assertSame([true, 'Discord rewards', false, 'gj/icons/ns_discord.png'], [$side['discord'], $side['tip'], $side['isNew'], $side['icon']]);
        $this->travel(1)->days();
        $this->assertTrue(\App\Game\Events\SideButtons::forCharacter($strong, $user)['untiyBtn']['isNew']);   // tomorrow's reward waits
        $this->command('daily', '111111111111111111')->assertJsonPath('data.content', 'Your daily reward is in your game mail. See you tomorrow!');
        $this->command('daily', '111111111111111111', [], '123')->assertJsonPath('data.content', 'Use /daily on the Genjutsu Discord server.');
        $this->assertSame(2, CharacterMail::where('character_id', $strong->id)->where('title', 'Discord daily reward')->count());
        $this->assertSame(3, DiscordReward::count());
        $this->command('link', '111111111111111111')->assertJsonPath('data.content', 'Your Discord is linked to **' . $user->username . '**. Use /daily each day for your reward.');
    }

    public function test_the_daily_reward_needs_the_player_on_the_server(): void
    {
        $this->fakeDiscord('222222222222222222', 404);
        $user = User::factory()->create();
        $this->character($user, 'Lee', ['level' => 30]);
        DiscordLink::create(['user_id' => $user->id, 'discord_id' => '222222222222222222', 'discord_name' => 'Lee', 'linked_at' => now()]);

        $this->assertSame('not_member', DiscordLinks::daily($user));
        $this->actingAs($user)->post('/discord/daily')->assertSessionHasErrors(['discord' => 'Join the Genjutsu Discord server first, then try again.']);
        $this->assertSame(0, CharacterMail::count());
    }

    public function test_the_emblem_role_follows_the_emblem(): void
    {
        $this->fakeDiscord();
        $user = User::factory()->create();
        $user->forceFill(['account_type' => User::TYPE_EMBLEM, 'emblem_expires_at' => now()->addDays(2)])->save();
        DiscordLink::create(['user_id' => $user->id, 'discord_id' => '111111111111111111', 'discord_name' => 'Naruto', 'linked_at' => now()]);

        $this->assertSame(['gave the emblem role (Naruto)'], DiscordLinks::syncRoles());
        $this->assertSame([], DiscordLinks::syncRoles());
        $this->travel(3)->days();
        $this->assertSame(['took the emblem role (Naruto)'], DiscordLinks::syncRoles());
        Http::assertSent(fn (HttpRequest $r) => $r->method() === 'PUT' && str_ends_with($r->url(), '/members/111111111111111111/roles/700000000000000002'));
        Http::assertSent(fn (HttpRequest $r) => $r->method() === 'DELETE' && str_ends_with($r->url(), '/members/111111111111111111/roles/700000000000000002'));
    }

    public function test_the_game_button_and_the_discord_address(): void
    {
        $user = User::factory()->create();
        $this->assertSame(['linked' => false, 'daily' => false], Discord::gameButton($user));
        $this->get('/discord')->assertRedirect(route('site.settings') . '#discord');

        $ninja = $this->character($user, 'Ino');
        $this->assertTrue(\App\Game\Events\SideButtons::forCharacter($ninja, $user)['untiyBtn']['isNew']);   // "New!" until linked

        // no linking: no game button (the invite is the website header's link)
        config(['social.discord.client_secret' => null]);
        $this->assertNull(Discord::gameButton($user));
        $this->assertArrayNotHasKey('untiyBtn', \App\Game\Events\SideButtons::forCharacter($ninja, $user));
        $this->get('/discord')->assertRedirect('https://discord.gg/genjutsu');
        config(['genjutsu.social.discord' => '']);
        $this->get('/discord')->assertRedirect(route('site.home'));
    }

    public function test_admin_sets_up_the_slash_commands(): void
    {
        $this->fakeDiscord();
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));

        Livewire::test(SiteSettings::class)->callAction('discordCommands')->assertNotified('7 slash command(s) set up on the Discord server');
        Http::assertSent(fn (HttpRequest $r) => $r->method() === 'PUT' && str_ends_with($r->url(), '/applications/800000000000000001/guilds/' . self::GUILD . '/commands')
            && collect($r->data())->pluck('name')->all() === ['status', 'top', 'events', 'link', 'daily', 'support', 'giveaway']);
        $this->get('/admin/system-status')->assertOk()->assertSee('Discord bot');

        $this->actingAs($admin)->get('/settings')->assertSee('Link Discord');
    }
}
