<?php

namespace Tests\Feature;

use App\Game\Support\ArenaLeague as League;
use App\Game\Support\GameDb;
use App\Game\Support\Seasons;
use App\Game\Ui\Panels;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Arena League as Ninja Sage's PvpLeaderboard screen uses it (GjUi tab "ns"). */
class ArenaLeagueTest extends TestCase
{
    use RefreshDatabase;

    private function rated($c, int $points, int $win = 10, int $lose = 2): void
    {
        GameDb::table('character_pvp')->insert([
            'character_id' => $c->id, 'season' => Seasons::current('pvp')['number'], 'season_points' => $points,
            'season_win' => $win, 'season_lose' => $lose, 'updated_at' => now(),
        ]);
    }

    public function test_ns_leaderboard_place_and_rewards(): void
    {
        $user = User::factory()->create();
        $me = $this->character($user, 'Arena Tester', ['level' => 40]);
        $me->forceFill(['rank' => 4])->save();
        $this->rated($me, 1200);
        foreach ([3500, 2100, 900] as $i => $points) {
            $this->rated($this->character(User::factory()->create(), "Rival $i", ['level' => 50]), $points);
        }

        $ns = Panels::get('league', $me->fresh(), $user->fresh())->view('ns')['ns'];
        $this->assertSame(3, $ns['pos']);
        $this->assertSame(1200, $ns['points']);
        $this->assertSame('Diamond', $ns['league']);
        $this->assertSame(4, $ns['rank']);
        $this->assertSame(['Rival 0', 'Rival 1', 'Arena Tester', 'Rival 2'], array_column($ns['top'], 'name'));
        $this->assertSame(['Sage', 'Grandmaster', 'Diamond', 'Platinum'], array_column($ns['top'], 'league'));

        $this->assertSame(['1st Place', '2nd - 3rd Place', '4th - 10th Place', 'Diamond League'],
            array_column($ns['rewards'], 'label'));
        $season = Seasons::current('pvp')['number'];
        // a top rank's bonus is the same whatever league its player is in
        $top = League::topRewards($season, 1);
        $this->assertNotEmpty($top);
        // (a league's own prizes come first; a costume prize brings its hairstyle when one matches)
        $this->assertSame($top, array_slice(League::rewards($season, 7, 1), -count($top)));
        $this->assertSame($top, array_slice(League::rewards($season, 0, 1), -count($top)));
        $this->assertNotEmpty($ns['rewards'][3]['items']);
    }
}
