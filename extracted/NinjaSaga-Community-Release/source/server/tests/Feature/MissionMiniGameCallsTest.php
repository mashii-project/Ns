<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Amf\Registry;
use App\Game\Services\CharacterExtraService;
use App\Game\Support\BattleGuard;
use App\Game\Support\Wallet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/** Calls the 3.3 mission SWFs make that used to end in "lost connection": every one now has an answer. */
class MissionMiniGameCallsTest extends TestCase
{
    use RefreshDatabase;

    private function amf(string $target, User $user, $c, array $args): array
    {
        [$class, $method] = Registry::find($target);
        $ctx = new Context($target, $args, '127.0.0.1');
        $ctx->user = $user->fresh();
        $ctx->character = $c->fresh();

        return app($class)->{$method}($ctx);
    }

    public function test_every_mission_swf_call_is_registered(): void
    {
        foreach (['CharacterDAO.payMinigame', 'CharacterDAO.payMissiongame', 'CharacterDAO.checkMiniGameTimeKick',
            'CharacterDAO.startMission', 'SSTraining.startSSMission'] as $target) {
            $this->assertNotNull(Registry::find($target), $target);
        }
    }

    public function test_the_ninja_mind_hint_costs_5_tokens_or_5000_gold(): void
    {
        $user = User::factory()->create();
        DB::table('users')->where('id', $user->id)->update(['tokens' => 20]);
        $c = $this->character($user, 'Mind', ['level' => 40, 'gold' => 6000]);
        BattleGuard::start($c, 'mission', 'msn134');
        $ctx = new Context('x', ['key'], '127.0.0.1');

        $this->assertSame(1, $this->amf('CharacterDAO.payMissiongame', $user, $c, ['key', 'msn134', 'token', $ctx->hash('msn134,token')])['status']);
        $this->assertSame(15, Wallet::paid($user->id));
        $this->assertSame(1, $this->amf('CharacterDAO.payMissiongame', $user, $c, ['key', 'msn134', 'gold', $ctx->hash('msn134,gold')])['status']);
        $this->assertSame(1000, (int) $c->fresh()->gold);
    }

    public function test_the_ninja_mind_hint_needs_its_mission_and_hash(): void
    {
        $user = User::factory()->create();
        DB::table('users')->where('id', $user->id)->update(['tokens' => 20]);
        $c = $this->character($user, 'Wrong', ['level' => 40]);
        BattleGuard::start($c, 'mission', 'msn135');
        $ctx = new Context('x', ['key'], '127.0.0.1');

        try {
            $this->amf('CharacterDAO.payMissiongame', $user, $c, ['key', 'msn134', 'token', $ctx->hash('msn134,token')]);
            $this->fail('outside its mission');
        } catch (GameError) {
        }
        BattleGuard::start($c, 'mission', 'msn134');
        try {
            $this->amf('CharacterDAO.payMissiongame', $user, $c, ['key', 'msn134', 'token', 'bad']);
            $this->fail('bad hash');
        } catch (GameError) {
        }
        $this->assertSame(20, Wallet::paid($user->id));
    }

    public function test_mission_announcements_answer_without_changing_anything(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Tutor', ['level' => 80]);
        BattleGuard::start($c, 'mission', 'msn247');

        $this->assertSame(1, $this->amf('CharacterDAO.startMission', $user, $c, ['key', null, 'x'])['status']);
        $this->assertSame(1, $this->amf('SSTraining.startSSMission', $user, $c, ['key', null])['status']);
        $this->assertSame(1, $this->amf('CharacterDAO.checkMiniGameTimeKick', $user, $c, ['key', 4, 30, 'msn247', 'x'])['status']);
        $this->assertSame('msn247', BattleGuard::peek($c)['ref']);
    }
}
