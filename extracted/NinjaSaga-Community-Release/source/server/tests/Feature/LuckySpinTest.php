<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Services\LuckySpinService;
use App\Game\Support\State;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Daily Lucky Spin: the wheel finds its slot by dividing the prize by the multiplier of the login
 * day it showed, so a spin pays with that day's multiplier even when the game stayed open past
 * midnight (a player saw the light stop on a wrong slot and an old multiplier).
 */
class LuckySpinTest extends TestCase
{
    use RefreshDatabase;

    private function spin(User $user, $c): array
    {
        $ctx = new Context('RouletteService.luckySpin', ['key'], '127.0.0.1');
        $ctx->user = $user;
        $ctx->character = $c->fresh();

        return app(LuckySpinService::class)->luckySpin($ctx);
    }

    public function test_a_spin_after_midnight_pays_with_the_day_the_wheel_shows(): void
    {
        config(['game.lucky_spin.prizes' => [['gold_500', 1]]]);   // a known slot
        $tz = config('genjutsu.game_timezone');
        $user = User::factory()->create();
        $c = $this->character($user, 'Night Owl', ['level' => 10]);

        // day 3 of the run (x1) is on the wheel at 23:50
        $this->travelTo(CarbonImmutable::parse('2026-11-28 23:50', $tz));
        State::userPut($user->id, 'lucky_spin', ['date' => '2026-11-28', 'day' => 3, 'used' => 1]);
        $this->assertSame(3, LuckySpinService::forClient($c, $user)['lucky_spin_consecutive_day']);

        // after midnight the run is on day 4 (x2), but the open game still shows day 3
        $this->travelTo(CarbonImmutable::parse('2026-11-29 00:10', $tz));
        $this->assertSame(['gold_500'], $this->spin($user, $c)['reward']);

        // a reload shows day 4: the next spin pays x2
        $this->assertSame(4, LuckySpinService::forClient($c, $user)['lucky_spin_consecutive_day']);
        State::userUpdate($user->id, 'lucky_spin', fn ($s) => ['used' => 0] + (array) $s);
        $this->assertSame(['gold_1000'], $this->spin($user, $c)['reward']);

        $this->travelBack();
    }
}
