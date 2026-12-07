<?php

namespace Tests\Feature;

use App\Giveaways\TokenGiveawayJoin;
use App\Giveaways\TokenGiveaways;
use App\Models\Character;
use App\Models\CharacterMail;
use App\Models\DiscordLink;
use App\Models\NewsPost;
use App\Models\TokenGiveaway;
use App\Models\TokenGiveawayEntry;
use App\Models\TokenGiveawayWinner;
use App\Models\User;
use App\Support\FreeTokens;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request as HttpRequest;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

/**
 * Free Token giveaways on Discord: the weekly row, opening (message + news once), the Join button's
 * answers, the draw (hidden rules, one delivery, device groups), the winners message retried on its
 * own, the public pages and the signed interaction endpoint.
 */
class TokenGiveawayTest extends TestCase
{
    use RefreshDatabase;

    private const GUILD = '900000000000000001';

    private const CHANNEL = '600000000000000001';

    private string $secret;

    private int $messages = 0;

    /** Discord answers with an error this many times before it works again. */
    private int $failures = 0;

    private int $ids = 0;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        $pair = sodium_crypto_sign_keypair();
        $this->secret = sodium_crypto_sign_secretkey($pair);
        config(['social.discord' => [
            'news_webhook' => null, 'app_id' => '800000000000000001', 'public_key' => bin2hex(sodium_crypto_sign_publickey($pair)),
            'bot_token' => 'bot-token', 'client_secret' => 'client-secret', 'guild_id' => self::GUILD,
            'linked_role' => null, 'emblem_role' => null, 'link_reward' => null, 'daily_reward' => null,
            'dm' => false,   // the winners' personal DMs have their own test
        ]]);
        config(['genjutsu.giveaways' => [
            'enabled' => true, 'channel_id' => self::CHANNEL,
            'weekly' => ['enabled' => false, 'weekday' => 6, 'hour' => 20, 'hours' => 48, 'prize' => 1000, 'prize_days' => 7, 'winners' => 5],
            // the automatic series stay off unless a test turns one on (from their anchor day on, a
            // run would make and open one next to the test's own giveaway)
            'auto' => ['enabled' => false], 'emblem' => ['enabled' => false],
            'min_level' => 10, 'min_discord_days' => 7, 'sit_out' => 1, 'announce' => true,
        ]]);
        Http::fake(['discord.com/*' => function (HttpRequest $r) {
            if ($this->failures > 0) {
                $this->failures--;

                return Http::response(['message' => 'Service unavailable'], 503);
            }

            return $r->method() === 'POST' ? Http::response(['id' => (string) (710000000000000000 + ++$this->messages)]) : Http::response(['id' => '1']);
        }]);
    }

    /** A Discord id made at this moment (its first bits are the time). */
    private static function discordIdAt(CarbonImmutable $at): string
    {
        return (string) (((int) $at->getPreciseTimestamp(3) - 1420070400000) << 22);
    }

    /** A game account with a ninja, linked to an old Discord account. */
    private function player(string $name, int $level = 30, ?string $discordId = null): User
    {
        $user = User::factory()->create(['username' => 'acct' . strtolower($name), 'email' => strtolower($name) . '@mail.test']);
        $this->character($user, $name, ['level' => $level]);
        $this->ids++;
        DiscordLink::create(['user_id' => $user->id, 'discord_id' => $discordId ?? (string) (111111111111111100 + $this->ids), 'discord_name' => $name, 'linked_at' => now()]);

        return $user;
    }

    private function discordOf(User $user): string
    {
        return (string) DiscordLink::where('user_id', $user->id)->value('discord_id');
    }

    private function giveaway(array $attrs = [], string $status = 'open'): TokenGiveaway
    {
        $g = new TokenGiveaway(($attrs + ['title' => 'Test Giveaway', 'prize' => 500, 'prize_days' => 7, 'winners' => 3,
            'starts_at' => now()->subHour(), 'ends_at' => now()->addHour()]));
        $g->forceFill(['status' => $status] + ($status === 'scheduled' ? [] : ['channel_id' => self::CHANNEL, 'message_id' => '700000000000000001']))->save();

        return $g;
    }

    private function enter(TokenGiveaway $g, User ...$users): void
    {
        foreach ($users as $u) {
            TokenGiveawayEntry::create(['giveaway_id' => $g->id, 'user_id' => $u->id, 'discord_id' => $this->discordOf($u)]);
        }
        $g->forceFill(['entries' => TokenGiveawayEntry::where('giveaway_id', $g->id)->count()])->save();
    }

    private function interaction(array $body, bool $badSignature = false): \Illuminate\Testing\TestResponse
    {
        $json = json_encode($body);
        $ts = (string) time();
        $sig = $badSignature ? str_repeat('0', 128) : bin2hex(sodium_crypto_sign_detached($ts . $json, $this->secret));

        return $this->call('POST', '/discord/interactions', [], [], [], [
            'HTTP_X-Signature-Ed25519' => $sig, 'HTTP_X-Signature-Timestamp' => $ts, 'CONTENT_TYPE' => 'application/json',
        ], $json);
    }

    private function click(string $customId, string $discordId, ?string $guild = self::GUILD): string
    {
        return (string) $this->interaction(['type' => 3, 'guild_id' => $guild, 'member' => ['user' => ['id' => $discordId]],
            'data' => ['custom_id' => $customId, 'component_type' => 2]])->assertOk()->assertJsonPath('data.flags', 64)->json('data.content');
    }

    private function posts(): int
    {
        return count(Http::recorded(fn (HttpRequest $r) => $r->method() === 'POST' && str_contains($r->url(), '/channels/' . self::CHANNEL . '/messages')));
    }

    private function edits(): int
    {
        return count(Http::recorded(fn (HttpRequest $r) => $r->method() === 'PATCH'));
    }

    public function test_the_automatic_giveaways_run_one_after_another(): void
    {
        config(['genjutsu.giveaways.auto' => ['enabled' => true, 'anchor' => '2026-11-23', 'every_days' => 3, 'hour' => 20,
            'prize_min' => 500, 'prize' => 2500, 'step' => 100, 'winners' => 1], 'genjutsu.game_timezone' => 'Asia/Kuala_Lumpur']);
        // before the anchor: the first window is Monday 23 Nov 20:00 to Thursday 26 Nov 20:00
        $this->travelTo(CarbonImmutable::parse('2026-11-22 12:00', 'Asia/Kuala_Lumpur'));
        [$start, $end, $series] = TokenGiveaways::weeklyWindow();
        $this->assertSame('2026-11-23 12:00', $start->format('Y-m-d H:i'));   // UTC
        $this->assertSame('2026-11-26 12:00', $end->format('Y-m-d H:i'));
        $this->assertSame('auto:2026-11-23', $series);

        TokenGiveaways::run();
        TokenGiveaways::run();
        $this->assertSame(1, TokenGiveaway::count());
        $g = TokenGiveaway::first();
        $this->assertSame(['scheduled', 1], [$g->status, $g->winners]);
        $this->assertTrue($g->prize >= 500 && $g->prize <= 2500 && $g->prize % 100 === 0);
        $this->assertSame(0, $this->posts());

        // inside the window: the same row, now open
        $this->travelTo(CarbonImmutable::parse('2026-11-25 10:00', 'Asia/Kuala_Lumpur'));
        TokenGiveaways::run();
        $this->assertSame(1, TokenGiveaway::count());
        $this->assertSame('open', $g->refresh()->status);

        // the next one starts when this one ends
        $this->travelTo(CarbonImmutable::parse('2026-11-26 21:00', 'Asia/Kuala_Lumpur'));
        [$start, , $series] = TokenGiveaways::weeklyWindow();
        $this->assertSame(['2026-11-26 12:00', 'auto:2026-11-26'], [$start->format('Y-m-d H:i'), $series]);
        $this->travelTo(CarbonImmutable::parse('2026-12-05 21:00', 'Asia/Kuala_Lumpur'));
        $this->assertSame('auto:2026-12-05', TokenGiveaways::weeklyWindow()[2]);

        // no Discord: nothing is made
        config(['genjutsu.giveaways.channel_id' => '']);
        $n = TokenGiveaway::count();
        TokenGiveaways::run();
        $this->assertSame($n, TokenGiveaway::count());
    }

    public function test_small_prizes_come_much_more_often(): void
    {
        config(['genjutsu.giveaways.auto.prize_min' => 500, 'genjutsu.giveaways.auto.prize' => 2500, 'genjutsu.giveaways.auto.step' => 100]);
        $small = 0;
        $big = 0;
        for ($i = 0; $i < 2000; $i++) {
            $p = TokenGiveaways::drawPrize();
            $this->assertTrue($p >= 500 && $p <= 2500);
            $small += $p <= 1000 ? 1 : 0;
            $big += $p >= 2000 ? 1 : 0;
        }
        $this->assertGreaterThan($big * 5, $small);
    }

    public function test_the_prize_ladder_steps_down_from_prize_to_lowest(): void
    {
        $g = new TokenGiveaway(['prize' => 250, 'prize_min' => 50, 'winners' => 5]);
        $this->assertSame([250, 200, 150, 100, 50, 50], array_map(fn ($i) => TokenGiveaways::prizeFor($g, $i), [0, 1, 2, 3, 4, 7]));
        $this->assertSame('5 winners, 50 to 250 Tokens each', $g->prizeLine());

        $flat = new TokenGiveaway(['prize' => 250, 'winners' => 5]);
        $this->assertSame([250, 250, 250], array_map(fn ($i) => TokenGiveaways::prizeFor($flat, $i), [0, 2, 4]));
        $this->assertSame(250, TokenGiveaways::prizeFor(new TokenGiveaway(['prize' => 250, 'prize_min' => 250, 'winners' => 5]), 3));
        $this->assertSame(250, TokenGiveaways::prizeFor(new TokenGiveaway(['prize' => 250, 'prize_min' => 50, 'winners' => 1]), 0));
    }

    public function test_a_ladder_giveaway_stores_and_delivers_each_winners_amount(): void
    {
        $g = $this->giveaway(['prize' => 250, 'prize_min' => 50, 'prize_days' => 14, 'winners' => 3, 'ends_at' => now()->subMinute()]);
        $players = [$this->player('Aa'), $this->player('Bb'), $this->player('Cc')];
        $this->enter($g, ...$players);
        $this->travelTo(now()->startOfSecond());
        TokenGiveaways::run();

        $rows = TokenGiveawayWinner::where('giveaway_id', $g->id)->orderBy('id')->get();
        $this->assertSame([250, 150, 50], $rows->pluck('prize')->map(fn ($v) => (int) $v)->all());
        foreach ($rows as $w) {
            $this->assertSame((int) $w->prize, (int) User::whereKey($w->user_id)->value('tokens'));
            $this->assertSame(1, CharacterMail::where('character_id', Character::where('user_id', $w->user_id)->value('id'))->where('title', 'You won ' . $w->prize . ' Tokens')->count());
        }
        // the winners message lists every amount in the drawn order
        $first = $rows[0]->discord_id;
        Http::assertSent(fn (HttpRequest $r) => $r->method() === 'POST' && str_contains((string) $r['content'], "<@$first> won **250 Tokens**")
            && str_contains((string) $r['content'], '**50 Tokens**') && strpos($r['content'], '250 Tokens') < strpos($r['content'], '50 Tokens'));
    }

    public function test_opening_posts_the_message_and_the_news_once(): void
    {
        $g = $this->giveaway(['starts_at' => now()->subMinute()], 'scheduled');

        // not set up: waits and says why
        config(['genjutsu.giveaways.channel_id' => '']);
        TokenGiveaways::run();
        $this->assertSame('scheduled', $g->refresh()->status);
        $this->assertStringContainsString('No giveaway channel', (string) $g->error);
        $this->assertSame(0, $this->posts());

        config(['genjutsu.giveaways.channel_id' => self::CHANNEL]);
        TokenGiveaways::run();
        TokenGiveaways::run();
        $g->refresh();
        $this->assertSame(['open', self::CHANNEL, null], [$g->status, $g->channel_id, $g->error]);
        $this->assertNotNull($g->message_id);
        $this->assertSame(1, $this->posts());
        Http::assertSent(fn (HttpRequest $r) => $r->method() === 'POST' && $r->hasHeader('Authorization', 'Bot bot-token')
            && $r['components'][0]['components'][0]['custom_id'] === 'gw:join:' . $g->id
            && $r['components'][0]['components'][1]['url'] === route('site.giveaways.show', $g->id)
            && str_contains($r['embeds'][0]['description'], '3 winners, 500 Tokens each')
            // the new giveaway pings everyone so nobody misses it
            && $r['content'] === '@everyone' && $r['allowed_mentions']['parse'] === ['everyone']);

        $this->assertSame(1, NewsPost::where('source_key', 'giveaway:token:' . $g->id)->count());
        $post = NewsPost::find($g->news_post_id);
        $this->assertStringContainsString('UTC', $post->body);
        $this->assertTrue($post->share);
    }

    public function test_a_giveaway_whose_time_passed_before_it_could_open_is_cancelled(): void
    {
        config(['genjutsu.giveaways.channel_id' => '']);
        $g = $this->giveaway(['starts_at' => now()->subHours(3), 'ends_at' => now()->subMinute()], 'scheduled');
        TokenGiveaways::run();
        $this->assertSame('cancelled', $g->refresh()->status);
        $this->assertStringStartsWith('Never opened', (string) $g->error);
    }

    public function test_join_answers(): void
    {
        $g = $this->giveaway();
        $id = 'gw:join:' . $g->id;

        $this->assertStringStartsWith('Link your Discord to your game account first', $this->click($id, '111111111111111999'));

        $banned = $this->player('Banned');
        $banned->forceFill(['banned_at' => now()])->save();
        $this->assertSame('Your game account cannot join giveaways.', $this->click($id, $this->discordOf($banned)));

        $low = $this->player('Low', 9);
        $this->assertSame('You need a ninja at level 10 or higher to join.', $this->click($id, $this->discordOf($low)));

        $young = $this->player('Young', 30, self::discordIdAt(now()->toImmutable()->subDays(2)));
        $this->assertSame('Your Discord account must be at least 7 days old to join.', $this->click($id, $this->discordOf($young)));

        $ok = $this->player('Naruto');
        $answer = $this->click($id, $this->discordOf($ok));
        $this->assertStringStartsWith('You are in! The draw is <t:' . $g->ends_at->getTimestamp() . ':R>', $answer);
        $this->assertSame('You are already in.', $this->click($id, $this->discordOf($ok)));
        $this->assertSame(1, $g->refresh()->entries);

        // not open
        $later = $this->giveaway([], 'scheduled');
        $this->assertSame('This giveaway is not open.', $this->click('gw:join:' . $later->id, $this->discordOf($ok)));
        $this->assertSame('This giveaway is not open.', $this->click('gw:join:999999', $this->discordOf($ok)));
        $over = $this->giveaway(['ends_at' => now()->subMinute()]);
        $this->assertSame('This giveaway is not open.', $this->click('gw:join:' . $over->id, $this->discordOf($ok)));

        // another server, a bad button
        $this->assertSame('Join on the Genjutsu Discord server.', $this->click($id, $this->discordOf($ok), '123456789012345678'));
        $this->assertSame('This button is not known.', $this->click('gw:join:01', $this->discordOf($ok)));
        $this->assertSame('This button is not known.', $this->click('gw:join:1 OR 1', $this->discordOf($ok)));
        $this->assertSame(1, TokenGiveawayEntry::count());
    }

    public function test_one_entry_per_discord_account_and_clicks_are_limited(): void
    {
        $g = $this->giveaway();
        $id = 'gw:join:' . $g->id;
        $first = $this->player('First');
        $discord = $this->discordOf($first);
        $this->assertStringStartsWith('You are in!', $this->click($id, $discord));

        // the same Discord account linked to a second game account afterwards
        DiscordLink::where('user_id', $first->id)->delete();
        $second = User::factory()->create();
        $this->character($second, 'Second', ['level' => 40]);
        DiscordLink::create(['user_id' => $second->id, 'discord_id' => $discord, 'discord_name' => 'Second', 'linked_at' => now()]);
        $this->assertSame('You are already in.', $this->click($id, $discord));
        $this->assertSame(1, TokenGiveawayEntry::where('giveaway_id', $g->id)->count());

        // a few clicks a minute
        for ($i = 0; $i < 3; $i++) {
            $this->click($id, $discord);
        }
        $this->assertSame('Slow down a little and try again in a minute.', $this->click($id, $discord));
    }

    public function test_the_draw_skips_hidden_cases_and_delivers_once(): void
    {
        $g = $this->giveaway(['winners' => 5, 'ends_at' => now()->addMinute()]);
        $ok = $this->player('Winner');
        $banned = $this->player('Cheater');
        $moved = $this->player('Moved');
        $this->enter($g, $ok, $banned, $moved);
        $banned->forceFill(['banned_at' => now()])->save();
        DiscordLink::where('user_id', $moved->id)->update(['discord_id' => '222222222222222222']);

        $this->travel(2)->minutes();
        TokenGiveaways::run();
        TokenGiveaways::run();
        $this->assertNull(TokenGiveaways::draw($g->id), 'drawn once');

        $g->refresh();
        $this->assertSame('ended', $g->status);
        $this->assertNotNull($g->announced_at);
        $this->assertSame([$ok->id], TokenGiveawayWinner::where('giveaway_id', $g->id)->pluck('user_id')->map(fn ($v) => (int) $v)->all());
        $this->assertSame('banned', TokenGiveawayEntry::where('user_id', $banned->id)->value('skipped'));
        $this->assertSame('unlinked', TokenGiveawayEntry::where('user_id', $moved->id)->value('skipped'));
        $this->assertSame(1, TokenGiveawayWinner::where('user_id', $ok->id)->whereNotNull('delivered_at')->count());
        $this->assertSame(500, (int) User::whereKey($ok->id)->value('tokens'));
        $this->assertNotNull(TokenGiveawayWinner::first()->delivered_at);
        $this->assertSame(1, CharacterMail::where('character_id', Character::where('user_id', $ok->id)->value('id'))->where('title', 'You won 500 Tokens')->count());

        // the message lost its buttons and names the winner; a new message mentions them
        Http::assertSent(fn (HttpRequest $r) => $r->method() === 'PATCH' && $r['components'] === [] && str_contains($r['embeds'][0]['description'], '<@' . $this->discordOf($ok) . '>'));
        Http::assertSent(fn (HttpRequest $r) => $r->method() === 'POST' && str_contains((string) $r['content'], '<@' . $this->discordOf($ok) . '>')
            && $r['allowed_mentions']['users'] === [$this->discordOf($ok)]);
        $this->assertSame(1, $this->posts());

        // a delivery run again gives nothing more
        TokenGiveawayWinner::query()->update(['delivered_at' => null]);
        TokenGiveaways::deliverDue();
        $this->assertSame(500, (int) User::whereKey($ok->id)->value('tokens'));
        $this->assertSame(1, CharacterMail::where('title', 'You won 500 Tokens')->count());
    }

    public function test_last_winners_sit_out_silently(): void
    {
        config(['genjutsu.giveaways.sit_out_days' => 0]);   // the count alone; the days have their own test
        $a = $this->player('Alpha');
        $b = $this->player('Bravo');
        $first = $this->giveaway(['winners' => 1, 'ends_at' => now()->subMinute()]);
        $this->enter($first, $a);
        TokenGiveaways::run();
        $this->assertSame([$a->id], TokenGiveawayWinner::where('giveaway_id', $first->id)->pluck('user_id')->map(fn ($v) => (int) $v)->all());

        $second = $this->giveaway(['winners' => 2, 'ends_at' => now()->subMinute()]);
        $this->enter($second, $a, $b);
        TokenGiveaways::run();
        $this->assertSame([$b->id], TokenGiveawayWinner::where('giveaway_id', $second->id)->pluck('user_id')->map(fn ($v) => (int) $v)->all());
        $this->assertSame('recent_winner', TokenGiveawayEntry::where('giveaway_id', $second->id)->where('user_id', $a->id)->value('skipped'));

        // N = 1: two giveaways later Alpha can win again; 0 switches the rule off
        $third = $this->giveaway(['winners' => 2, 'ends_at' => now()->subMinute()]);
        $this->enter($third, $a);
        TokenGiveaways::run();
        $this->assertSame(1, TokenGiveawayWinner::where('giveaway_id', $third->id)->count());

        config(['genjutsu.giveaways.sit_out' => 0]);
        $fourth = $this->giveaway(['winners' => 2, 'ends_at' => now()->subMinute()]);
        $this->enter($fourth, $a);
        TokenGiveaways::run();
        $this->assertSame(1, TokenGiveawayWinner::where('giveaway_id', $fourth->id)->count());
    }

    public function test_a_winner_of_the_last_days_sits_out_even_after_another_giveaway(): void
    {
        $a = $this->player('Alpha');
        $b = $this->player('Bravo');
        $c = $this->player('Charlie');
        $weekly = $this->giveaway(['winners' => 1, 'ends_at' => now()->subMinute()]);
        $this->enter($weekly, $a);
        TokenGiveaways::run();

        // staff run an extra one three days later: Bravo wins it
        $this->travel(3)->days();
        $extra = $this->giveaway(['winners' => 1, 'ends_at' => now()->subMinute()]);
        $this->enter($extra, $b);
        TokenGiveaways::run();
        $this->assertSame([$b->id], TokenGiveawayWinner::where('giveaway_id', $extra->id)->pluck('user_id')->map(fn ($v) => (int) $v)->all());

        // the next weekly one, a week after the first: last week's winner still sits out
        $this->travel(4)->days();
        $next = $this->giveaway(['winners' => 3, 'ends_at' => now()->subMinute()]);
        $this->enter($next, $a, $b, $c);
        TokenGiveaways::run();
        $this->assertSame([$c->id], TokenGiveawayWinner::where('giveaway_id', $next->id)->pluck('user_id')->map(fn ($v) => (int) $v)->all());
        $this->assertSame('recent_winner', TokenGiveawayEntry::where('giveaway_id', $next->id)->where('user_id', $a->id)->value('skipped'));

        // two weeks after the win Alpha can win again
        $this->travel(8)->days();
        $later = $this->giveaway(['winners' => 1, 'ends_at' => now()->subMinute()]);
        $this->enter($later, $a);
        TokenGiveaways::run();
        $this->assertSame(1, TokenGiveawayWinner::where('giveaway_id', $later->id)->count());
    }

    public function test_a_device_group_wins_at_most_once(): void
    {
        for ($run = 0; $run < 5; $run++) {
            $g = $this->giveaway(['winners' => 3, 'ends_at' => now()->subMinute()]);
            $users = [];
            foreach (['One', 'Two', 'Three'] as $n) {
                $users[] = $u = $this->player($n . $run);
                $u->forceFill(['registration_device' => 'dev-' . $run . '-' . $n])->save();
            }
            // One and Two registered on one browser; Three signed in from it
            $users[1]->forceFill(['registration_device' => 'dev-' . $run . '-One'])->save();
            DB::table('login_events')->insert(['user_id' => $users[2]->id, 'result' => 'ok', 'device' => 'dev-' . $run . '-One', 'ip' => '10.0.0.1', 'created_at' => now()]);
            $this->enter($g, ...$users);
            config(['genjutsu.giveaways.sit_out' => 0]);
            TokenGiveaways::run();
            $this->assertSame(1, TokenGiveawayWinner::where('giveaway_id', $g->id)->count());
            $this->assertSame(2, TokenGiveawayEntry::where('giveaway_id', $g->id)->where('skipped', 'same_device')->count());
        }
    }

    public function test_fewer_entrants_than_winners_and_none(): void
    {
        $g = $this->giveaway(['winners' => 5, 'ends_at' => now()->subMinute()]);
        $this->enter($g, $this->player('Ino'), $this->player('Sai'));
        $empty = $this->giveaway(['winners' => 5, 'ends_at' => now()->subMinute()]);
        TokenGiveaways::run();
        $this->assertSame(2, TokenGiveawayWinner::where('giveaway_id', $g->id)->count());
        $this->assertSame(['ended', 0], [$empty->refresh()->status, TokenGiveawayWinner::where('giveaway_id', $empty->id)->count()]);
        $this->assertNotNull($empty->announced_at);
        $this->assertSame(1, $this->posts(), 'only the giveaway with winners gets a winners message');
    }

    public function test_the_winners_message_is_tried_again_without_a_second_draw(): void
    {
        $g = $this->giveaway(['winners' => 1, 'ends_at' => now()->subMinute()]);
        $winner = $this->player('Lucky');
        $this->enter($g, $winner);

        $this->failures = 1;   // the message edit fails once
        TokenGiveaways::run();
        $g->refresh();
        $this->assertSame('ended', $g->status);
        $this->assertNull($g->announced_at);
        $this->assertNotNull($g->error);
        $this->assertSame(0, $this->posts());
        $this->assertSame(1, TokenGiveawayWinner::count());

        TokenGiveaways::run();
        TokenGiveaways::run();
        $g->refresh();
        $this->assertNotNull($g->announced_at);
        $this->assertNull($g->error);
        $this->assertSame(1, $this->posts());
        $this->assertSame(1, TokenGiveawayWinner::count());
        $this->assertSame(500, (int) User::whereKey($winner->id)->value('tokens'));
    }

    public function test_the_count_on_the_message_follows_the_entries(): void
    {
        $g = $this->giveaway();
        $g->forceFill(['edited_at' => now()])->save();
        $this->enter($g, $this->player('Kiba'));
        TokenGiveaways::run();
        $this->assertSame(0, $this->edits(), 'at most once a minute');
        $this->travel(61)->seconds();
        TokenGiveaways::run();
        TokenGiveaways::run();
        $this->assertSame(1, $this->edits());
        $this->assertSame(1, $g->refresh()->shown_entries);
    }

    public function test_staff_cancel_and_end_now(): void
    {
        $g = $this->giveaway();
        $this->assertSame('Cancelled; the Discord message says so.', TokenGiveaways::cancel($g));
        $this->assertSame('cancelled', $g->refresh()->status);
        Http::assertSent(fn (HttpRequest $r) => $r->method() === 'PATCH' && str_contains($r['embeds'][0]['description'], 'cancelled') && $r['components'] === []);
        $this->assertSame('It is not open.', TokenGiveaways::endNow($g));

        $open = $this->giveaway(['winners' => 1]);
        $p = $this->player('Shino');
        $this->enter($open, $p);
        $this->assertStringStartsWith('Drawn: 1 winner(s), prizes delivered.', TokenGiveaways::endNow($open));
        $this->assertSame(500, (int) User::whereKey($p->id)->value('tokens'));
        $this->assertNotNull($open->refresh()->announced_at);

        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
        $this->actingAs($admin)->get('/admin/token-giveaways')->assertOk()->assertSee('Test Giveaway');
        $this->actingAs($admin)->get('/admin/token-giveaways/' . $open->id)->assertOk()->assertSee('Shino')->assertSee('delivered');
        $this->actingAs($admin)->get('/admin/token-giveaways/create')->assertOk();
    }

    public function test_staff_make_a_giveaway_in_game_time(): void
    {
        config(['genjutsu.game_timezone' => 'Asia/Kuala_Lumpur']);
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
        $this->actingAs($admin);
        \Filament\Facades\Filament::setCurrentPanel(\Filament\Facades\Filament::getPanel('admin'));

        \Livewire\Livewire::test(\App\Filament\Resources\TokenGiveaways\Pages\CreateTokenGiveaway::class)
            ->fillForm(['title' => 'Staff Giveaway', 'prize' => 2000, 'prize_days' => 3, 'winners' => 2,
                'starts_at' => '2030-01-05 20:00', 'ends_at' => '2030-01-07 20:00'])
            ->call('create')->assertHasNoFormErrors();
        $g = TokenGiveaway::where('title', 'Staff Giveaway')->firstOrFail();
        $this->assertSame(['scheduled', $admin->id, '2030-01-05 12:00'], [$g->status, (int) $g->created_by, $g->starts_at->utc()->format('Y-m-d H:i')]);

        \Livewire\Livewire::test(\App\Filament\Resources\TokenGiveaways\Pages\CreateTokenGiveaway::class)
            ->fillForm(['title' => 'Bad', 'prize' => 0, 'prize_days' => 3, 'winners' => 2, 'starts_at' => '2030-01-05 20:00', 'ends_at' => '2030-01-04 20:00'])
            ->call('create')->assertHasFormErrors(['prize', 'ends_at']);
    }

    public function test_the_weekly_ninja_emblem_giveaway_runs_next_to_the_token_ones(): void
    {
        config(['genjutsu.giveaways.auto' => ['enabled' => false], 'genjutsu.game_timezone' => 'Asia/Kuala_Lumpur',
            'genjutsu.giveaways.emblem' => ['enabled' => true, 'anchor' => '2026-11-24', 'every_days' => 7, 'hour' => 20, 'days' => 7, 'winners' => 1]]);
        $this->travelTo(CarbonImmutable::parse('2026-11-23 12:00', 'Asia/Kuala_Lumpur'));
        [$start, $end, $series] = TokenGiveaways::weeklyWindow(null, 'emblem');
        $this->assertSame(['2026-11-24 12:00', '2026-12-01 12:00', 'emblem:2026-11-24'], [$start->format('Y-m-d H:i'), $end->format('Y-m-d H:i'), $series]);

        TokenGiveaways::run();
        TokenGiveaways::run();
        $g = TokenGiveaway::sole();
        $this->assertSame(['emblem', 7, 1, 'Ninja Emblem Giveaway'], [$g->kind, $g->prize, $g->winners, $g->title]);
        $this->assertSame('1 winner, 7-day Ninja Emblem', $g->prizeLine());

        // its news says what it gives and who cannot join
        $this->travelTo(CarbonImmutable::parse('2026-11-25 10:00', 'Asia/Kuala_Lumpur'));
        TokenGiveaways::run();
        $news = NewsPost::where('source_key', 'giveaway:token:' . $g->id)->first();
        $this->assertSame('Ninja Emblem giveaway on Discord', $news->title);
        $this->assertStringContainsString('cannot join', $news->body);
        Http::assertSent(fn (HttpRequest $r) => $r->method() === 'POST' && str_contains((string) ($r['embeds'][0]['description'] ?? ''), 'Ninja Emblem for good'));
    }

    public function test_an_emblem_winner_gets_emblem_days_and_owners_of_a_lasting_emblem_stay_out(): void
    {
        $g = $this->giveaway(['title' => 'Ninja Emblem Giveaway', 'prize' => 7, 'winners' => 2, 'ends_at' => now()->addMinute()]);
        $g->forceFill(['kind' => 'emblem'])->save();
        $free = $this->player('Freebie');
        $owner = $this->player('Owner');
        $owner->forceFill(['account_type' => User::TYPE_EMBLEM, 'emblem_expires_at' => null])->save();
        $later = $this->player('Later');

        $this->assertStringContainsString('already have the Ninja Emblem for good', $this->click('gw:join:' . $g->id, $this->discordOf($owner)));
        $this->assertStringContainsString('You are in', $this->click('gw:join:' . $g->id, $this->discordOf($free)));
        $this->enter($g, $later);
        $later->forceFill(['account_type' => User::TYPE_EMBLEM, 'emblem_expires_at' => null])->save();   // bought it for good after joining

        $this->travel(2)->minutes();
        TokenGiveaways::run();
        $this->assertSame([$free->id], TokenGiveawayWinner::where('giveaway_id', $g->id)->pluck('user_id')->map(fn ($v) => (int) $v)->all());
        $this->assertSame('has_emblem', TokenGiveawayEntry::where('user_id', $later->id)->value('skipped'));
        $free->refresh();
        $this->assertTrue($free->isPremium());
        $this->assertTrue($free->emblem_expires_at->between(now()->addDays(7)->subMinute(), now()->addDays(7)->addMinute()));
        $this->assertSame(0, (int) $free->tokens);
        $this->assertSame(1, CharacterMail::where('title', 'You won a 7-day Ninja Emblem')->count());
        Http::assertSent(fn (HttpRequest $r) => $r->method() === 'POST' && str_contains((string) $r['content'], '7-day Ninja Emblem'));

        // a running Emblem gets the days on top; delivered once
        TokenGiveawayWinner::query()->update(['delivered_at' => null]);
        TokenGiveaways::deliverDue();
        $this->assertTrue($free->fresh()->emblem_expires_at->between(now()->addDays(14)->subMinute(), now()->addDays(14)->addMinute()));
        $this->assertSame(2, CharacterMail::where('title', 'You won a 7-day Ninja Emblem')->count());

        // a winner who got the Emblem for good meanwhile gets Tokens instead
        $w = TokenGiveawayWinner::create(['giveaway_id' => $g->id, 'user_id' => $owner->id, 'discord_id' => $this->discordOf($owner), 'prize' => 7]);
        $this->assertTrue(TokenGiveaways::deliver($w->id));
        $this->assertSame(700, (int) $owner->fresh()->tokens);
        $this->assertTrue($owner->fresh()->hasLastingEmblem());
    }

    public function test_the_pages_show_ninja_names_only(): void
    {
        $g = $this->giveaway(['winners' => 1, 'ends_at' => now()->subMinute()]);
        $win = $this->player('Hinata');
        $out = $this->player('Neji');
        $this->enter($g, $win, $out);
        $out->forceFill(['banned_at' => now()])->save();
        TokenGiveaways::run();
        $open = $this->giveaway(['title' => 'Running Giveaway']);
        $this->enter($open, $this->player('Tenten'));

        $index = $this->get('/giveaways')->assertOk()->assertSee('Running Giveaway')->assertSee('Hinata')->assertSee('anti-abuse checks decide who can win');
        $show = $this->get('/giveaways/' . $g->id)->assertOk()->assertSee('Hinata')->assertSee('Neji')->assertSee('Winner');
        foreach ([$index, $show] as $page) {
            foreach (['accthinata', 'acctneji', 'hinata@mail.test', 'neji@mail.test', 'banned', 'unlinked', 'recent_winner', 'same_device', 'sits out', 'Same device'] as $secret) {
                $page->assertDontSee($secret);
            }
        }
        $this->get('/giveaways/999999')->assertNotFound();
        $this->get('/')->assertSee(route('site.giveaways'));

        config(['genjutsu.giveaways.enabled' => false]);
        $this->get('/giveaways')->assertNotFound();
        $this->get('/')->assertDontSee(route('site.giveaways'));
    }

    public function test_the_signed_endpoint_routes_the_button_and_the_command(): void
    {
        $g = $this->giveaway();
        $p = $this->player('Choji');
        $body = ['type' => 3, 'guild_id' => self::GUILD, 'member' => ['user' => ['id' => $this->discordOf($p)]], 'data' => ['custom_id' => 'gw:join:' . $g->id, 'component_type' => 2]];
        $this->interaction($body, true)->assertStatus(401);
        $this->assertSame(0, TokenGiveawayEntry::count());
        $this->interaction($body)->assertOk()->assertJsonPath('type', 4)->assertJsonPath('data.flags', 64)
            ->assertJsonPath('data.allowed_mentions', ['parse' => []]);
        $this->assertSame(1, TokenGiveawayEntry::count());
        $this->interaction(['type' => 3, 'guild_id' => self::GUILD, 'member' => ['user' => ['id' => '1']], 'data' => ['custom_id' => 'other']])
            ->assertOk()->assertJsonPath('data.content', 'This is not known.');

        $this->interaction(['type' => 2, 'guild_id' => self::GUILD, 'member' => ['user' => ['id' => '1']], 'data' => ['name' => 'giveaway']])
            ->assertOk()->assertJsonPath('data.embeds.0.title', 'Test Giveaway')
            ->assertJsonPath('data.embeds.0.url', 'https://discord.com/channels/' . self::GUILD . '/' . self::CHANNEL . '/700000000000000001');
        TokenGiveaways::cancel($g);
        $this->interaction(['type' => 2, 'guild_id' => self::GUILD, 'member' => ['user' => ['id' => '1']], 'data' => ['name' => 'giveaway']])
            ->assertOk()->assertJsonPath('data.content', 'There is no giveaway right now.');
        $this->assertGreaterThan(1420070400000, TokenGiveawayJoin::discordCreated('111111111111111111'));
    }

    public function test_personal_news_goes_to_the_players_discord_dms(): void
    {
        config(['social.discord.dm' => true]);
        $user = $this->player('Winner');
        $plain = User::factory()->create(['username' => 'acctplain', 'email' => 'plain@mail.test']);

        $this->assertTrue(\App\Social\Discord::dmUser($user->id, 'You won 500 Tokens!'));
        Http::assertSent(fn (HttpRequest $r) => str_ends_with($r->url(), '/users/@me/channels') && $r['recipient_id'] === $this->discordOf($user));
        Http::assertSent(fn (HttpRequest $r) => str_contains($r->url(), '/channels/') && str_ends_with($r->url(), '/messages')
            && ($r['content'] ?? null) === 'You won 500 Tokens!' && $r['allowed_mentions']['parse'] === []);
        // no linked Discord: nothing is sent
        $this->assertFalse(\App\Social\Discord::dmUser($plain->id, 'You won 500 Tokens!'));
        // at most 10 a player an hour, so nothing turns into bulk messages
        foreach (range(2, 10) as $i) {
            \App\Social\Discord::dmUser($user->id, "message $i");
        }
        $this->assertFalse(\App\Social\Discord::dmUser($user->id, 'message 11'));
        // turned off: nothing
        config(['social.discord.dm' => false]);
        Cache::flush();
        $this->assertFalse(\App\Social\Discord::dmUser($user->id, 'off'));
    }
}
