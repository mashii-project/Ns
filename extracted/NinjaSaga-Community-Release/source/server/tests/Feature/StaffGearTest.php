<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Services\GearService;
use App\Game\Support\BattleAudit;
use App\Game\Support\BattleGuard;
use App\Game\Support\ClientHash;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\NsPools;
use App\Game\Support\Rewards;
use App\Game\Ui\Panels\Encyclopedia;
use App\Models\Character;
use App\Models\GameSession;
use App\Models\User;
use App\Support\CheatAudit;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Staff, test and developer gear (GameData::STAFF_ONLY and block()): Kinjutsu: Heavenly Punishment
 * (kills every enemy outright), 3.3's GM weapons, Ninja Sage's developer sets. No ninja may get,
 * keep, wear or see them.
 */
class StaffGearTest extends TestCase
{
    use RefreshDatabase;

    private User $user;

    private Character $c;

    protected function setUp(): void
    {
        parent::setUp();
        $this->user = User::factory()->create();
        $this->c = $this->character($this->user, 'Keeper', ['level' => 80, 'gender' => 1]);
    }

    public function test_the_data_marks_staff_gear_and_nothing_else(): void
    {
        foreach ([['skill', 22219], ['weapon', 9999], ['weapon', 9999999], ['weapon', 21765], ['back', 9999], ['set', 22537],
            ['hair', 20661], ['skill', 27038], ['skill', 20994], ['pet', 20012]] as [$cat, $id]) {
            $this->assertTrue(GameData::blocked($cat, $id), "$cat:$id");
        }
        // 3.3's own gear with a rare instant kill, a training back item, ported jutsu of the market
        foreach ([['weapon', 176], ['weapon', 1066], ['back', 432], ['skill', 22217], ['skill', 22254], ['weapon', 1]] as [$cat, $id]) {
            $this->assertFalse(GameData::blocked($cat, $id), "$cat:$id");
        }
        $this->assertSame(GameData::NEVER, (int) GameData::skill('skill22219')['level']);
        $this->assertTrue(GameData::skill('skill22219')['gj_blocked']);
    }

    public function test_staff_gear_never_lands_in_a_bag(): void
    {
        $inv = $this->c->inventory();
        $inv->add('skill', 22219);
        $inv->add('weapon', 9999);
        $inv->add('set', 22537);
        $this->assertSame(0, GameDb::table('character_items')->where('character_id', $this->c->id)->count());
    }

    public function test_rewards_skip_staff_gear_and_staff_pets(): void
    {
        $got = Rewards::grant($this->c, ['skill22219', 'hair20661', 'pet20012', 'gold100'], 'test');
        $this->assertSame(['gold100'], $got['add_item_id']);
        $this->assertSame([], $got['pets']);
        $this->assertSame(0, GameDb::table('character_pets')->where('character_id', $this->c->id)->count());
        $this->assertSame(0, GameDb::table('character_items')->where('character_id', $this->c->id)->count());

        $this->expectException(GameError::class);
        Rewards::createPet($this->c, 20012);
    }

    public function test_staff_gear_already_in_a_bag_cannot_be_worn(): void
    {
        foreach ([['skill', 22219], ['weapon', 9999]] as [$cat, $id]) {
            GameDb::table('character_items')->insert(['character_id' => $this->c->id, 'category' => $cat, 'item_id' => $id, 'quantity' => 1,
                'created_at' => now(), 'updated_at' => now()]);
        }
        $session = GameSession::open($this->user, '10.0.0.5');
        $equip = function (string $weapon, array $skills) use ($session) {
            $ctx = new Context('CharacterDAO.equipCharacter', [$session->session_key, $this->c->id, '', $weapon, $skills, '', ''], '10.0.0.5');
            $ctx->session = $session;
            $ctx->user = $this->user;
            $ctx->character = $this->c->fresh();

            return app(GearService::class)->equipCharacter($ctx);
        };
        try {
            $equip('', ['skill22219']);
            $this->fail('a staff jutsu was equipped');
        } catch (GameError) {
        }
        try {
            $equip('wpn9999', []);
            $this->fail('a GM weapon was equipped');
        } catch (GameError) {
        }
        $this->assertSame('', (string) $this->c->fresh()->equipped_skills);
    }

    public function test_no_shop_prize_or_encyclopedia_list_shows_staff_gear(): void
    {
        $this->assertArrayNotHasKey('skill22219', NsPools::ported('skills'));
        $this->assertArrayNotHasKey('set22536', NsPools::ported('body_sets_boy'));
        $this->assertArrayNotHasKey('wpn22202', NsPools::ported('weapons'));
        $hidden = Encyclopedia::hidden();
        foreach (['skill22219', 'wpn9999', 'set22537', 'hair20661', 'pet20012'] as $id) {
            $this->assertContains($id, $hidden);
        }
    }

    public function test_the_audit_lists_staff_gear_in_a_bag(): void
    {
        GameDb::table('character_items')->insert(['character_id' => $this->c->id, 'category' => 'set', 'item_id' => 22537, 'quantity' => 1,
            'created_at' => now(), 'updated_at' => now()]);
        $found = array_filter(CheatAudit::run(), fn ($f) => $f['character'] === $this->c->id && $f['kind'] === 'staff_item');
        $this->assertSame(['set:22537'], array_values(array_column($found, 'detail')));
    }

    public function test_a_battle_with_staff_gear_fails_its_check(): void
    {
        config(['genjutsu.anticheat.battle_audit' => 'enforce']);
        GameDb::table('character_items')->insert(['character_id' => $this->c->id, 'category' => 'skill', 'item_id' => 22219, 'quantity' => 1,
            'created_at' => now(), 'updated_at' => now()]);
        $this->c->forceFill(['equipped_skills' => '22219'])->save();
        BattleGuard::$lastElapsed = 30.0;
        $session = GameSession::open($this->user, '10.0.0.5');
        $key = (string) $session->session_key;
        $json = json_encode(['battles' => [['start_log' => 'wpn1,,', 'step_log' => [['action' => 'skill22219', 'dmg' => 0]], 'step' => 1]]]);
        $ctx = new Context('CharacterService.updateCharacter', [$key, 0, 0, 0, '1', 'abc', $json, ClientHash::make($key, '1abc' . $json)], '10.0.0.5');
        $ctx->session = $session;
        $ctx->user = $this->user;
        $ctx->character = $this->c;

        // in the bag (only staff can put it there): the battle pays nothing, the player is not blamed
        $this->assertFalse(BattleAudit::check($ctx, $this->c->fresh(), 'mission', 'msn2', 4));
        $this->assertSame('staff_gear_owned', GameDb::table('battle_audits')->value('reason'));
        $this->assertSame(0, (int) \App\Models\CheatSignal::firstOrFail()->weight);
    }
}
