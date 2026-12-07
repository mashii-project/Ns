<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Events\EventForge;
use App\Game\Services\ForgeService;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Ui\Panels;
use App\Game\Ui\Panels\DailyGacha;
use App\Game\Ui\Panels\MonsterHunter;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Tests\TestCase;

/** Monster Hunter (Ninja Sage MonsterHunter): energy, the day's boss, its materials and their recipes. */
class MonsterHunterTest extends TestCase
{
    use RefreshDatabase;

    private function running(string ...$keys): void
    {
        foreach ($keys as $key) {
            GameDb::table('game_events')->insert([
                'key' => $key, 'name' => $key, 'recurrence' => 'weekly', 'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]),
                'params' => json_encode([]), 'enabled' => true, 'created_at' => now(), 'updated_at' => now(),
            ]);
        }
        Calendar::forget();
    }

    private function give($c, string $code, int $n = 1): void
    {
        [$cat, $num] = Inventory::parse($code);
        $c->inventory()->add($cat, $num, $n);
    }

    private function have($c, string $code): int
    {
        [$cat, $num] = Inventory::parse($code);

        return $c->fresh()->inventory()->count($cat, $num);
    }

    private function finish(User $user, $c, string $boss): array
    {
        $live = BattleGuard::peek($c);
        $live['t'] -= 30;
        Cache::put('battle:' . $c->id, $live, 600);
        $ctx = new Context('ItemDAO.getBossReward', ['key', 'sig', $boss, 0, []], '127.0.0.1');
        $ctx->user = $user;
        $ctx->character = $c->fresh();

        return MonsterHunter::bossReward($ctx, $c->fresh(), [$boss], true);
    }

    public function test_ten_battles_a_day_against_the_days_boss(): void
    {
        $this->running(MonsterHunter::EVENT);
        $user = User::factory()->create();
        $c = $this->character($user, 'Monster Seeker', ['level' => 40]);
        $menu = fn () => Panels::get('monster', $c->fresh(), $user->fresh());

        $ns = $menu()->view('ns')['ns'];
        $boss = MonsterHunter::boss();
        $this->assertContains($boss, ['enemy20075', 'enemy20076', 'enemy20086']);
        $this->assertSame([100, 100, $boss], [$ns['energy'], $ns['max'], $ns['boss']['id']]);
        $this->assertSame([40, 45, 2500, 2500], [...$ns['level'], $ns['gold'], $ns['xp']]);
        $this->assertSame(['item22077', 'item22076', 'item22078', 'item20874'], array_column($ns['rewards'], 'code'));

        // the next day brings the next boss
        $tomorrow = CarbonImmutable::now(config('genjutsu.game_timezone'))->startOfDay()->addDay();
        $this->assertNotSame($boss, MonsterHunter::boss($tomorrow));

        $out = $menu()->act('fight', '');
        $this->assertSame([$boss], $out['battle']['enemies']);
        $this->assertSame('gj/ns/bg/mission_1024.swf', $out['battle']['nsbg']);
        $this->assertSame(90, $menu()->view('ns')['ns']['energy']);

        // a win: gold, XP and at least the Mysterious Core (a certain drop)
        $gold = (int) $c->fresh()->gold;
        $reward = $this->finish($user, $c, $boss);
        $this->assertContains('item_22076', $reward['reward_get']);
        $this->assertSame($gold + 2500, (int) $c->fresh()->gold);
        $this->assertNull(BattleGuard::peek($c));

        // a finish for another boss than the one started pays nothing
        $menu()->act('fight', '');
        $this->assertSame([], $this->finish($user, $c, 'enemy1')['reward']);

        for ($i = 0; $i < 8; $i++) {
            $menu()->act('fight', '');
        }
        $this->assertSame(0, $menu()->view('ns')['ns']['energy']);
        $this->assertThrows(fn () => $menu()->act('fight', ''), GameError::class);
    }

    public function test_the_materials_forge_the_monster_hunter_gear(): void
    {
        $this->running(MonsterHunter::EVENT);
        $user = User::factory()->create();
        $c = $this->character($user, 'Bone Smith', ['level' => 60, 'gender' => 0]);

        $this->assertSame('22076:30,22078:10', EventForge::recipe('back22171'));
        $this->assertContains(['panel' => 'gjui:monster', 'materials' => ['item22076', 'item22078', 'item22077']],
            array_map(fn ($e) => ['panel' => $e['panel'], 'materials' => $e['materials']], EventForge::events()));

        $forge = fn (string $id) => (new ForgeService)->forgeObject(tap(new Context('ItemDAO.forgeObject', ['key', $id], '127.0.0.1'), function ($ctx) use ($user, $c) {
            $ctx->user = $user;
            $ctx->character = $c->fresh();
        }));
        $this->assertThrows(fn () => $forge('back22171'), GameError::class);   // no materials
        $this->give($c, 'item22076', 30);
        $this->give($c, 'item22078', 10);
        $forge('back22171');
        $this->assertTrue($c->fresh()->inventory()->has('back', 22171));
        $this->assertSame(0, $this->have($c, 'item22076'));
    }

    public function test_moyai_coins_are_daily_gacha_draws(): void
    {
        $this->running('gj.gacha');
        $user = User::factory()->create();
        $c = $this->character($user, 'Coin Spinner', ['level' => 30]);
        $gacha = fn () => Panels::get('gacha', $c->fresh(), $user->fresh());

        $this->give($c, DailyGacha::MOYAI, 2);
        $this->assertSame(3, $gacha()->view('ns')['ns']['coins']);   // today's free spin + 2 Moyai Coins
        $out = $gacha()->act('spin', 'free3');
        $this->assertSame([DailyGacha::MOYAI, DailyGacha::MOYAI], $out['removed']);
        $this->assertSame(0, $this->have($c, DailyGacha::MOYAI));
        $this->assertThrows(fn () => $gacha()->act('spin', 'free'), GameError::class);
    }
}
