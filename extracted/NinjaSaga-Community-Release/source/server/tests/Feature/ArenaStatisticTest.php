<?php

namespace Tests\Feature;

use App\Game\Support\GameDb;
use App\Game\Support\Seasons;
use App\Game\Ui\NsEventMenu;
use App\Game\Ui\Panels;
use App\Game\Ui\Panels\ArenaStatistic;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

/** Arena Statistic (Ninja Sage ArenaStatistic): the ninja's Arena battles by season and overall. */
class ArenaStatisticTest extends TestCase
{
    use RefreshDatabase;

    private function match(int $season, string $type, int $a, int $b, int $winner, int $seconds = 120): void
    {
        GameDb::table('pvp_battles')->insert([
            'match_key' => (string) Str::uuid(), 'type' => $type, 'mode' => 1, 'team_a' => json_encode([$a]), 'team_b' => json_encode([$b]),
            'winners' => json_encode([$winner]), 'left' => json_encode([]), 'seconds' => $seconds, 'rated' => true, 'season' => $season, 'created_at' => now(),
        ]);
    }

    public function test_quick_matches_and_tournaments_by_season(): void
    {
        $this->travelTo(now()->addDays(120));   // a few seasons in, so an older one exists
        $user = User::factory()->create();
        $c = $this->character($user, 'Arena Regular', ['level' => 60]);
        $other = $this->character(User::factory()->create(), 'Sparring Foe', ['level' => 60]);
        $now = Seasons::number('pvp');
        $this->assertGreaterThan(1, $now);
        $old = $now - 1;
        $me = (int) $c->id;
        $foe = (int) $other->id;

        // the season running: 3 quick matches (2 won), 1 tournament (won)
        $this->match($now, 'quick', $me, $foe, $me, 100);
        $this->match($now, 'quick', $foe, $me, $me, 200);
        $this->match($now, 'quick', $me, $foe, $foe, 300);
        $this->match($now, 'tournament', $me, $foe, $me, 400);
        // a private room does not count, nor the matches of others
        $this->match($now, 'private', $me, $foe, $me);
        $this->match($now, 'quick', $foe, $foe + 1000, $foe);
        if ($old !== $now) {
            $this->match($old, 'quick', $me, $foe, $foe, 60);   // an older season: 1 quick match lost
        }

        $ns = Panels::get('arenastat', $c, $user)->view('ns')['ns'];
        $cur = $ns['seasonal'][0];
        $this->assertSame($now, $cur['season']);
        $this->assertSame([4, 3, 2, 67, 1, 1, 100, '4m 10s'], [$cur['stats']['total_battles'], $cur['stats']['attacks'], $cur['stats']['attack_win'],
            $cur['stats']['win_rate_attack'], $cur['stats']['defends'], $cur['stats']['defend_win'], $cur['stats']['win_rate_defend'], $cur['stats']['avg_battle_time']]);
        $o = $ns['overall'];
        $played = $old !== $now ? 2 : 1;
        $this->assertSame($played, $o['seasons_played']);
        $this->assertSame($old !== $now ? 5 : 4, $o['total_battles']);
        $this->assertSame('-', $o['performance_grade']);   // under 10 battles
        $this->assertSame('Season ' . $now, $o['best_season']);
        if ($old !== $now) {
            $this->assertSame(['Season ' . $old, 0], [$o['worst_season'], $o['worst_season_win_rate']]);
            $this->assertCount(2, $ns['seasonal']);
        }

        // a ninja without battles still sees the season running
        $fresh = $this->character(User::factory()->create(), 'New Comer', ['level' => 20]);
        $empty = Panels::get('arenastat', $fresh, $fresh->user)->view('ns')['ns'];
        $this->assertSame([$now, 0], [$empty['seasonal'][0]['season'], $empty['seasonal'][0]['stats']['total_battles']]);

        // Event Menu > Main Features with Ninja Sage's Profile button
        $entry = collect(NsEventMenu::data($c, $user)['features'])->firstWhere('open', 'gjui:arenastat');
        $this->assertSame(['Arena Statistic', 'gj/icons/ns_arena_profile.png'], [$entry['name'], $entry['img']]);
    }

    public function test_performance_grades(): void
    {
        $this->assertSame(['-', 'S+', 'S', 'A+', 'A', 'B+', 'B', 'C+', 'C'], [
            ArenaStatistic::grade(90, 9), ArenaStatistic::grade(85, 10), ArenaStatistic::grade(70, 20), ArenaStatistic::grade(62, 20),
            ArenaStatistic::grade(55, 20), ArenaStatistic::grade(50, 20), ArenaStatistic::grade(40, 20), ArenaStatistic::grade(30, 20), ArenaStatistic::grade(10, 20),
        ]);
    }
}
