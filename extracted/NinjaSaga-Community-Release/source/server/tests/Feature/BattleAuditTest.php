<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Support\BattleAudit;
use App\Game\Support\BattleGuard;
use App\Game\Support\ClientHash;
use App\Game\Support\GameDb;
use App\Game\Support\State;
use App\Models\Character;
use App\Models\CheatSignal;
use App\Models\GameSession;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** The server's check of the client's signed battle flow log (App\Game\Support\BattleAudit). */
class BattleAuditTest extends TestCase
{
    use RefreshDatabase;

    private User $user;

    private Character $c;

    protected function setUp(): void
    {
        parent::setUp();
        config(['genjutsu.anticheat.battle_audit' => 'enforce']);
        $this->user = User::factory()->create();
        // a level 10 ninja with Lightning Edge (skill1, damage 20) and the Kunai (wpn1)
        $this->c = $this->character($this->user, 'Auditor', ['level' => 10, 'lightning' => 10, 'equipped_skills' => '1']);
        $this->c->inventory()->add('skill', 1);
        $this->c->inventory()->add('weapon', 1);
        BattleGuard::$lastElapsed = 30.0;
    }

    /** Context of a finish call: args 0..3 filler, then logVer, battle id, log, hash (BattleAudit at 4). */
    private function finish(array $log, ?callable $tamper = null, string $ref = 'msn1'): bool
    {
        $session = GameSession::open($this->user, '10.0.0.5');
        $key = (string) $session->session_key;
        $json = json_encode($log);
        $hash = ClientHash::make($key, '1' . 'abc' . $json);
        if ($tamper) {
            [$json, $hash] = $tamper($json, $hash);
        }
        $ctx = new Context('CharacterService.updateCharacter', [$key, 0, 0, 0, '1', 'abc', $json, $hash], '10.0.0.5');
        $ctx->session = $session;
        $ctx->user = $this->user;
        $ctx->character = $this->c;

        return BattleAudit::check($ctx, $this->c->fresh(), 'mission', $ref, 4);
    }

    private function log(array $steps, string $gear = 'wpn1,,', int $rounds = 3): array
    {
        return ['battles' => [['start_log' => $gear, 'step_log' => $steps, 'step' => $rounds, 'enemyid' => ['ene_01']]]];
    }

    public function test_a_fair_battle_passes_and_is_recorded(): void
    {
        $this->assertTrue($this->finish($this->log([['action' => 'skill1', 'dmg' => 30], ['action' => 'wpn1', 'dmg' => 12], ['action' => 'charge', 'dmg' => 0]])));
        $row = GameDb::table('battle_audits')->first();
        $this->assertSame([1, null, 3, 3, 30, 'skill1'], [(int) $row->ok, $row->reason, (int) $row->rounds, (int) $row->hits, (int) $row->max_hit, $row->max_action]);
        $this->assertSame(0, CheatSignal::count());
    }

    public function test_a_hit_far_above_the_limit_is_a_note_for_staff(): void
    {
        // instant kill weapons, seal scrolls and percent jutsu log the enemy's whole HP: the battle
        // pays, staff get a flag that weighs nothing
        $this->assertTrue($this->finish($this->log([['action' => 'skill1', 'dmg' => 99999]])));
        $row = GameDb::table('battle_audits')->first();
        $this->assertSame([1, 'damage_too_high'], [(int) $row->ok, $row->reason]);
        $signal = CheatSignal::firstOrFail();
        $this->assertSame(['battle_damage_too_high', 0], [$signal->kind, (int) $signal->weight]);
    }

    public function test_a_hit_that_landed_is_read_from_its_negative_hp_change(): void
    {
        // BattleProcessor.processDamage logs a landed hit as the enemy's HP change
        $this->assertTrue($this->finish($this->log([['action' => 'skill1', 'dmg' => -45], ['action' => 'skill1', 'dmg' => -99999]])));
        $row = GameDb::table('battle_audits')->first();
        $this->assertSame([99999, 'skill1', 'damage_too_high'], [(int) $row->max_hit, $row->max_action, $row->reason]);
    }

    public function test_hits_that_take_a_share_of_the_enemys_hp_have_no_limit(): void
    {
        // Red Card (instant kill), a seal scroll (seal_gan) and a Ninja Sage jutsu (effects in the client)
        $this->c->inventory()->add('weapon', 176);
        $this->c->forceFill(['equipped_weapon' => 176])->save();
        $this->assertNull(BattleAudit::cap($this->c, 'wpn176'));
        $this->assertNull(BattleAudit::cap($this->c, 'item1008'));
        $this->assertNull(BattleAudit::cap($this->c, 'skill20193'));
        $this->assertNotNull(BattleAudit::cap($this->c, 'skill1'));
        $this->assertTrue($this->finish($this->log([['action' => 'wpn176', 'dmg' => -250000], ['action' => 'item1008', 'dmg' => -180000]], 'wpn176,,')));
        $row = GameDb::table('battle_audits')->first();
        $this->assertSame([1, null, 0, 250000], [(int) $row->ok, $row->reason, (int) $row->max_ratio, (int) $row->max_hit]);
        $this->assertSame(0, CheatSignal::count());
    }

    public function test_a_jutsu_the_ninja_does_not_have_pays_nothing(): void
    {
        $this->assertFalse($this->finish($this->log([['action' => 'skill22219', 'dmg' => 50]])));
        $this->assertSame('unowned_skill', GameDb::table('battle_audits')->value('reason'));
    }

    public function test_gear_swapped_in_the_client_pays_nothing(): void
    {
        $this->assertFalse($this->finish($this->log([['action' => 'wpn21765', 'dmg' => 1]], 'wpn21765,,')));
        $this->assertSame('gear_mismatch', GameDb::table('battle_audits')->value('reason'));
        $this->assertSame(['battle_gear_mismatch', 4], [CheatSignal::firstOrFail()->kind, (int) CheatSignal::firstOrFail()->weight]);
    }

    public function test_gear_the_ninja_has_but_the_server_did_not_save_pays(): void
    {
        // an equipment save that failed: the client fights with its own Kotetsu, the server has the Kunai on
        $this->c->inventory()->add('weapon', 111);
        $this->assertTrue($this->finish($this->log([['action' => 'wpn111', 'dmg' => -40]], 'wpn111,,')));
        $row = GameDb::table('battle_audits')->first();
        $this->assertSame([1, 'gear_desync'], [(int) $row->ok, $row->reason]);
        $this->assertSame(0, CheatSignal::count());
    }

    public function test_a_jutsu_the_ninja_had_before_pays(): void
    {
        // upgraded or reset in the academy, still in a client that is a step behind
        \App\Game\Support\Ledger::record($this->c, 'academy.skill57', -500, 0);
        $this->assertTrue($this->finish($this->log([['action' => 'skill57', 'dmg' => -30]])));
        $this->assertSame([1, 'skill_desync'], [(int) GameDb::table('battle_audits')->value('ok'), GameDb::table('battle_audits')->value('reason')]);
        // one that only looks alike (skill5) is not proof
        $this->assertFalse(BattleAudit::had($this->c, 'skill', 5));
    }

    public function test_a_removed_log_pays_nothing(): void
    {
        $session = GameSession::open($this->user, '10.0.0.5');
        $ctx = new Context('CharacterService.updateCharacter', [(string) $session->session_key, 0, 0, 0, '1', 'abc', '', ''], '10.0.0.5');
        $ctx->session = $session;
        $ctx->user = $this->user;
        $ctx->character = $this->c;
        $this->assertFalse(BattleAudit::check($ctx, $this->c->fresh(), 'mission', 'msn1', 4));
        $this->assertSame('no_log', GameDb::table('battle_audits')->value('reason'));
        $this->assertSame(0, (int) CheatSignal::firstOrFail()->weight);   // pays nothing, blames no one
    }

    public function test_a_changed_log_pays_nothing(): void
    {
        $this->assertFalse($this->finish($this->log([['action' => 'skill1', 'dmg' => 30]]),
            fn ($json, $hash) => [str_replace('"dmg":30', '"dmg":31', $json), $hash]));
        $this->assertSame('log_signature', GameDb::table('battle_audits')->value('reason'));
    }

    public function test_many_rounds_in_no_time_pay_nothing(): void
    {
        BattleGuard::$lastElapsed = 5.0;
        $this->assertFalse($this->finish($this->log([['action' => 'skill1', 'dmg' => 30]], 'wpn1,,', 20)));
        $this->assertSame('too_fast_for_rounds', GameDb::table('battle_audits')->value('reason'));
    }

    public function test_observe_mode_records_but_pays_and_weighs_nothing(): void
    {
        config(['genjutsu.anticheat.battle_audit' => 'observe']);
        $this->assertTrue($this->finish($this->log([['action' => 'skill22219', 'dmg' => 50]])));
        $this->assertSame(0, (int) GameDb::table('battle_audits')->value('ok'));
        $this->assertSame(0, (int) CheatSignal::firstOrFail()->weight);
    }

    public function test_the_cap_follows_attribute_points(): void
    {
        $weak = BattleAudit::cap($this->c, 'skill1');
        $strong = $this->character($this->user, 'Strong', ['level' => 10, 'lightning' => 60, 'fire' => 0]);
        $this->assertGreaterThan($weak, BattleAudit::cap($strong, 'skill1'));
        $this->assertLessThan(1000, $weak);   // Lightning Edge at level 10 cannot deal four digits
    }

    public function test_special_jounin_exam_stages_lend_the_class_jutsu(): void
    {
        // msn207 (hard stage 3-2) fights with Sensation Class Jutsu before the ninja picked a class
        $this->assertTrue($this->finish($this->log([['action' => 'skill2001', 'dmg' => 0]]), null, 'msn207'));
        $this->assertSame(0, CheatSignal::where('weight', '>', 0)->count());
        // anywhere else it is a jutsu the ninja does not have
        $this->assertFalse($this->finish($this->log([['action' => 'skill2001', 'dmg' => 0]])));
    }

    public function test_a_recruited_friends_weapon_is_a_note_not_a_failed_battle(): void
    {
        $friend = $this->character(User::factory()->create(), 'Helper', ['level' => 11]);
        $friend->forceFill(['equipped_weapon' => 21880, 'equipped_skills' => '12'])->save();
        // without the friend in today's party the weapon is one the ninja never had
        $this->assertFalse($this->finish($this->log([['action' => 'wpn21880', 'dmg' => 10]])));
        CheatSignal::query()->delete();
        State::put($this->c->id, 'recruit.today', ['date' => now(config('genjutsu.game_timezone'))->toDateString(), 'ids' => [(int) $friend->id]]);
        $this->assertTrue($this->finish($this->log([['action' => 'wpn21880', 'dmg' => 10], ['action' => 'skill12', 'dmg' => 5]])));
        $this->assertSame('party_action', GameDb::table('battle_audits')->orderByDesc('id')->value('reason'));
        $this->assertSame(0, CheatSignal::where('weight', '>', 0)->count());
    }
}
