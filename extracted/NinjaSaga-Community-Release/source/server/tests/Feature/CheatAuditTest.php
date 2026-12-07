<?php

namespace Tests\Feature;

use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Models\User;
use App\Support\CheatAudit;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** The account audit (php artisan anticheat:audit and the daily staff flags). */
class CheatAuditTest extends TestCase
{
    use RefreshDatabase;

    public function test_daily_repeats_a_rollback_took_back_are_no_finding_anymore(): void
    {
        $c = $this->character(User::factory()->create(), 'Repeater', ['level' => 30]);
        $id = (string) collect(GameData::get('missions'))->first(fn ($m) => !empty($m['daily']))['id'];
        $line = function (string $action, string $at) use ($c) {
            GameDb::table('game_ledger')->insert(['user_id' => $c->user_id, 'character_id' => $c->id, 'action' => $action,
                'gold' => 0, 'tokens' => 0, 'items' => null, 'created_at' => $at]);
        };
        $day = now()->subDay()->setTime(12, 0);
        $line("mission.$id", $day->toDateTimeString());
        $line("mission.$id", $day->copy()->addMinutes(5)->toDateTimeString());
        $repeats = fn () => array_values(array_filter(CheatAudit::run(), fn ($f) => $f['character'] === $c->id && $f['kind'] === 'daily_repeat'));
        $this->assertCount(1, $repeats());

        // the rollback took the repeat back: no finding; a repeat after it is one again
        $line('rollback.daily_repeat', $day->copy()->addHour()->toDateTimeString());
        $this->assertSame([], $repeats());
        $line("mission.$id", $day->copy()->addHours(2)->toDateTimeString());
        $line("mission.$id", $day->copy()->addHours(3)->toDateTimeString());
        $this->assertCount(1, $repeats());
    }
}
