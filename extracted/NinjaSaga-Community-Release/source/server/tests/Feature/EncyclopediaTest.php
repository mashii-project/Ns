<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Services\HuntingService;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameDb;
use App\Game\Ui\NsEventMenu;
use App\Game\Ui\Panels;
use App\Models\CheatSignal;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Encyclopedia (Ninja Sage Panels.Encyclopedia*): its data and the Enemies screen's practice battle. */
class EncyclopediaTest extends TestCase
{
    use RefreshDatabase;

    public function test_the_screens_get_the_effects_npcs_and_battlefields(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Book Worm', ['level' => 12]);
        $ns = Panels::get('encyclopedia', $c, $user)->view('ns')['ns'];

        $this->assertCount(20, $ns['npcs']);
        $this->assertSame(['npc_1', 'Shin', 'swf/npc/npc_1.swf', 'Npc_1'], [$ns['npcs'][0]['id'], $ns['npcs'][0]['name'], $ns['npcs'][0]['swf'], $ns['npcs'][0]['cls']]);
        $this->assertSame('gj/ns/npc/npc_107.swf', end($ns['npcs'])['swf']);
        $this->assertCount(41, $ns['effects']['buffs']);
        $this->assertCount(69, $ns['effects']['debuffs']);
        $this->assertContains('mission_1047', $ns['backgrounds']);
        $this->assertSame(['EASY', 'NORMAL', 'HARD'], array_column($ns['difficulty'], 'name'));
        // entries the game has no file for are left out of the lists
        $this->assertContains('wpn775', $ns['hidden']);
        $this->assertContains('enemy216', $ns['hidden']);

        // Event Menu > Main Features, with the picture of Ninja Sage's Encyclopedia building
        $entry = collect(NsEventMenu::data($c, $user)['features'])->firstWhere('open', 'gjui:encyclopedia');
        $this->assertSame(['Encyclopedia', 'gj/icons/ns_encyclopedia.png'], [$entry['name'], $entry['img']]);
    }

    public function test_a_practice_battle_pays_nothing_and_raises_no_signal(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Sparring Partner', ['level' => 30]);
        $panel = fn () => Panels::get('encyclopedia', $c->fresh(), $user->fresh());

        foreach (['', '1.2.3.4-1047-NORMAL', '99999-1047-NORMAL', '1-9999-NORMAL', '1-1047-NIGHTMARE', 'x1-1047-NORMAL', '216-1047-NORMAL'] as $bad) {
            $this->assertThrows(fn () => $panel()->act('practice', $bad), GameError::class);
        }

        $out = $panel()->act('practice', '1.2-1047-HARD');
        $this->assertSame(['enemy1', 'enemy2'], $out['battle']['enemies']);
        $this->assertSame('gj/ns/bg/mission_1047.swf', $out['battle']['nsbg']);
        $this->assertSame(['difficulty' => 'HARD', 'multiplier' => 1.2], $out['battle']['practice']);
        $this->assertSame('practice', BattleGuard::peek($c)['kind']);

        $gold = (int) $c->fresh()->gold;
        $xp = (int) $c->fresh()->xp;
        $ctx = new Context('ItemDAO.getBossReward', ['key', 'sig', 'enemy1,enemy2', 0, []], '127.0.0.1');
        $ctx->user = $user;
        $ctx->character = $c->fresh();
        $this->assertSame(['status' => 1, 'reward' => [], 'reward_get' => []], (new HuntingService)->getBossReward($ctx));

        $this->assertNull(BattleGuard::peek($c));
        $this->assertSame([$gold, $xp], [(int) $c->fresh()->gold, (int) $c->fresh()->xp]);
        $this->assertSame(0, CheatSignal::count());
        $this->assertSame(0, GameDb::table('battle_finishes')->where('character_id', $c->id)->count());
    }
}
