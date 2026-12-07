<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Events\EventBattles;
use App\Game\Events\EventSeeder;
use App\Game\Services\WishingTreeService;
use App\Game\Support\GameDb;
use App\Game\Support\State;
use App\Game\Ui\Panels;
use App\Game\Ui\Panels\SeasonEvent;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Ninja Sage's Anniversary extras (game_data anniv2025): the Lucky Gods' treasures, the Fukubukuro
 * bags, the set packages, the anniversary Wishing Tree and the minigame; the World Master Games'
 * minigame.
 */
class AnniversaryExtrasTest extends TestCase
{
    use RefreshDatabase;

    private function startEvent(string $key): void
    {
        GameDb::table('game_events')->insert([
            'key' => $key, 'name' => $key, 'recurrence' => 'weekly',
            'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]), 'params' => json_encode([]), 'enabled' => true,
            'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
    }

    public function test_lucky_gods_drop_their_treasures_for_the_fukubukuro_bags(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Lucky Seeker', ['level' => 50]);
        $this->assertFalse(Panels::get('fukubukuro', $c, $user)->available());   // only during the festival
        $this->startEvent('gj.ev_anniversary');

        // each god drops its own treasure (Ebisu's Ebisu, Daikokuten's Paddy); Taikoman none
        $play = EventSeeder::play('gj.ev_anniversary');
        $this->assertSame(['item22166'], SeasonEvent::battleDrops($c, $user, $play, 0));
        $this->assertSame(['item22169'], SeasonEvent::battleDrops($c, $user, $play, 1));
        $this->assertSame([], SeasonEvent::battleDrops($c, $user, $play, 7));
        $ns = Panels::get('ev_anniversary', $c->fresh(), $user->fresh())->view('ns')['ns'];
        $this->assertSame('item22166', $ns['bosses'][0]['drops'][0]['code']);
        $this->assertSame(['Set Package', 'Fukubukuro', 'Wishing Tree', 'Minigame'], array_column($ns['extras'], 'label'));
        // Christmas's Pet Frenzy, on the Lucky Gods' own battle background
        $this->assertSame('gj/ns/bg/mission_1047.swf', $ns['minigame']['bg']);

        // the bags: five colours; the first red bag needs Ebisu, Beads and God Fire
        $bags = fn () => Panels::get('fukubukuro', $c->fresh(), $user->fresh());
        $view = $bags()->view('');
        $this->assertSame(['red', 'brown', 'grey', 'gold', 'rainbow'], array_column($view['tabs'], 'id'));
        $this->assertSame('Red Bag 1', $view['cards'][0]['title']);
        $this->assertSame('Needs Ebisu 1, Beads 1, God Fire 1', $view['cards'][0]['text']);
        $this->assertSame('Need more', $view['cards'][0]['button']['label']);
        $this->assertThrows(fn () => $bags()->act('open', '0'), GameError::class);
        $this->assertStringContainsString('of each treasure', $bags()->view('rainbow')['cards'][0]['text']);

        $inv = $c->fresh()->inventory();
        foreach ([22166 => 1, 22167 => 2, 22168 => 1] as $id => $n) {
            $inv->add('material', $id, $n);
        }
        $this->assertSame('Open', $bags()->view('red')['cards'][0]['button']['label']);
        $gold = (int) $c->fresh()->gold;
        $out = $bags()->act('open', '0');
        $this->assertSame(['item22166', 'item22167', 'item22168'], $out['removed']);
        $this->assertSame($gold + 100000, (int) $c->fresh()->gold);
        $after = $c->fresh()->inventory();
        $this->assertSame([0, 1, 0], [$after->count('material', 22166), $after->count('material', 22167), $after->count('material', 22168)]);
        $this->assertThrows(fn () => $bags()->act('open', '0'), GameError::class);   // no Ebisu left
        $this->assertThrows(fn () => $bags()->act('open', '99'), GameError::class);
        $this->assertThrows(fn () => $bags()->act('buy', '0'), GameError::class);
    }

    public function test_set_packages_and_the_anniversary_wishing_tree(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Samurai Fan', ['level' => 60]);
        $this->assertFalse(WishingTreeService::out());
        $this->assertSame([], WishingTreeService::shown());   // the tree's own Reward List
        $this->startEvent('gj.ev_anniversary');
        $this->assertSame(['gold0', 'tp0', 'token0', 'back22315', 'wpn22321', 'back22314', 'wpn22322'], WishingTreeService::shown());

        $pkg = Panels::get('pkg_anniversary', $c, $user);
        $this->assertTrue($pkg->available());
        $cards = $pkg->view('')['cards'];
        $this->assertCount(2, $cards);
        $this->assertSame('Samurai Armor Clothing', $cards[0]['title']);
        $this->assertStringContainsString('2,000,000 gold', $cards[0]['text']);
        $this->assertStringContainsString('4,499 tokens', $cards[1]['text']);
        $this->assertSame('pet149', end($cards[1]['items'])['code']);   // the Inari Fox

        // the tree is out all through the festival, with Ninja Sage's anniversary prizes; gear kept
        // once and owned is never drawn again
        $this->assertTrue(WishingTreeService::out());
        $this->assertSame(1, WishingTreeService::left($c, $user));
        $roll = new \ReflectionMethod(WishingTreeService::class, 'roll');
        $c->inventory()->add('back', 22314, 1);
        $c->inventory()->add('back', 22315, 1);
        $table = [['back22314', 1000], ['back22315', 1000], ['wpn22321', 1]];
        for ($i = 0; $i < 20; $i++) {
            $this->assertSame('wpn22321', $roll->invoke(null, $c->fresh(), $table));
        }
    }

    public function test_world_master_games_minigame_pays_event_points(): void
    {
        $this->startEvent('gj.ev_wmg');
        $user = User::factory()->create();
        $c = $this->character($user, 'Ball Player', ['level' => 30]);
        $menu = fn () => Panels::get('ev_wmg', $c->fresh(), $user->fresh());
        $ns = $menu()->view('ns')['ns'];
        $this->assertSame(['Minigame'], array_column($ns['extras'], 'label'));
        $this->assertSame(5, $ns['minigame']['energy']);
        $points = (int) $ns['points'];

        $menu()->act('mg_start', '');
        $run = EventBattles::occurrenceId(Calendar::current('gj.ev_wmg'));
        State::update($c->id, "season.gj.ev_wmg.$run", fn ($s) => ['mg' => time() - 61] + (array) $s, []);
        $result = $menu()->act('mg_finish', '45');   // rank C: 2 coins' worth = 20 Event Points, 3 Ninja Essence
        $this->assertSame(['C', 0, 20], [$result['client']['rank'], $result['client']['coins'], $result['client']['points']]);
        $this->assertSame($points + 20, (int) $menu()->view('ns')['ns']['points']);
    }
}
