<?php

namespace Tests\Feature;

use App\Game\Events\Calendar;
use App\Game\Support\GameDb;
use App\Game\Support\MissionRewards;
use App\Models\Character;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Tests\TestCase;

/** Weekend Double XP: paid for missions and every other battle, and shown on the mission result. */
class DoubleXpTest extends TestCase
{
    use RefreshDatabase;

    private User $user;

    private Character $c;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        config(['genjutsu.game_timezone' => 'Asia/Kuala_Lumpur', 'genjutsu.anticheat.battle_audit' => 'off']);
        GameDb::table('game_events')->insert(['key' => 'double_xp', 'name' => 'Weekend Double XP', 'recurrence' => 'weekly',
            'rule' => json_encode(['days' => [6, 0]]), 'params' => '{}', 'enabled' => true, 'created_at' => now(), 'updated_at' => now()]);
        Calendar::forget();
        $this->user = User::factory()->create();
        $this->c = $this->character($this->user, 'Grinder', ['level' => 1, 'xp' => 0, 'gold' => 0]);
    }

    private function at(string $time): void
    {
        $this->travelTo(CarbonImmutable::parse($time, 'Asia/Kuala_Lumpur'));
    }

    /** XP paid for a won msn2 (20 XP, 15 gold) and the client's claim. */
    private function win(int $xpClaim): int
    {
        return MissionRewards::paid($this->c->fresh(), \App\Game\Support\GameData::mission('msn2'), $xpClaim, 15)['xp'];
    }

    public function test_a_weekend_mission_pays_double_xp_whichever_client_sent_it(): void
    {
        $this->at('2026-11-21 12:00');   // Saturday
        // an older client leaves the event out of its claim: the server adds it
        $this->assertSame(40, $this->win(20));
        // the new client counts it itself (shown on the mission result): paid once, not twice
        $this->assertSame(40, $this->win(40));
        // a claim above both is cut to the cap
        $this->assertSame(40, $this->win(60));
    }

    public function test_a_weekday_mission_pays_single_xp(): void
    {
        $this->at('2026-11-19 12:00');   // Thursday
        $this->assertSame(20, $this->win(40));
        $this->assertSame(20, $this->win(20));
    }

    public function test_other_battles_get_double_xp_on_the_weekend(): void
    {
        $this->at('2026-11-22 23:00');   // Sunday
        $this->assertSame(300, MissionRewards::battleXp(150));
        $this->at('2026-11-23 00:30');   // Monday
        $this->assertSame(150, MissionRewards::battleXp(150));
    }

    public function test_the_mission_screen_learns_when_the_event_runs(): void
    {
        $this->at('2026-11-21 12:00');   // Saturday noon: runs, ends Monday 00:00
        $this->assertSame(['double_xp' => [0, 36 * 3600]], MissionRewards::clientWindows()['gj_xp']);
        $this->at('2026-11-20 12:00');   // Friday noon: starts in 12 hours, for two days
        $this->assertSame(['double_xp' => [12 * 3600, 60 * 3600]], MissionRewards::clientWindows()['gj_xp']);
        $this->at('2026-11-18 12:00');   // Wednesday: nothing within two days
        $this->assertSame([], MissionRewards::clientWindows()['gj_xp']);
    }
}
