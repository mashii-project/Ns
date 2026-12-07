<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Services\CharacterExtraService;
use App\Game\Support\BattleGuard;
use App\Game\Support\Wallet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/** The Sensor Division quiz (Special Jounin exam msn203 / msn230): its 30 token Tip is paid on the server. */
class SensorQuizTest extends TestCase
{
    use RefreshDatabase;

    private function pay(User $user, $c, string $arg): array
    {
        $ctx = new Context('CharacterDAO.payMinigame', ['key', $arg], '127.0.0.1');
        $ctx->user = $user->fresh();
        $ctx->character = $c->fresh();

        return app(CharacterExtraService::class)->payMinigame($ctx);
    }

    public function test_a_tip_in_the_quiz_costs_30_tokens(): void
    {
        $user = User::factory()->create();
        DB::table('users')->where('id', $user->id)->update(['tokens' => 100]);
        $c = $this->character($user, 'Sensor', ['level' => 60]);
        BattleGuard::start($c, 'mission', 'msn203');

        $this->assertSame(1, $this->pay($user, $c, '203')['status']);
        $this->assertSame(70, Wallet::paid($user->id));
        $this->assertSame(1, DB::table('token_ledger')->where('user_id', $user->id)->where('delta', -30)->count());
    }

    public function test_the_easy_quiz_tip_works_too(): void
    {
        $user = User::factory()->create();
        DB::table('users')->where('id', $user->id)->update(['tokens' => 30]);
        $c = $this->character($user, 'Easy', ['level' => 60]);
        BattleGuard::start($c, 'mission', 'msn230');

        $this->assertSame(1, $this->pay($user, $c, '230')['status']);
        $this->assertSame(0, Wallet::paid($user->id));
    }

    public function test_no_tip_outside_the_quiz(): void
    {
        $user = User::factory()->create();
        DB::table('users')->where('id', $user->id)->update(['tokens' => 100]);
        $c = $this->character($user, 'Elsewhere', ['level' => 60]);
        BattleGuard::start($c, 'mission', 'msn205');   // another exam stage

        $this->expectException(GameError::class);
        try {
            $this->pay($user, $c, '203');
        } finally {
            $this->assertSame(100, Wallet::paid($user->id));
        }
    }

    public function test_heal_all_targets_in_the_medical_division_costs_30_tokens(): void
    {
        $user = User::factory()->create();
        DB::table('users')->where('id', $user->id)->update(['tokens' => 100]);
        $c = $this->character($user, 'Medic', ['level' => 60]);
        BattleGuard::start($c, 'mission', 'msn201');

        $this->assertSame(1, $this->pay($user, $c, '201')['status']);
        $this->assertSame(1, $this->pay($user, $c, '201')['status']);
        $this->assertSame(40, Wallet::paid($user->id));
    }

    public function test_every_mini_game_buy_charges_its_own_price(): void
    {
        $user = User::factory()->create();
        DB::table('users')->where('id', $user->id)->update(['tokens' => 1000]);
        $c = $this->character($user, 'Tutor', ['level' => 80]);
        $paid = 0;
        foreach (CharacterExtraService::MINIGAME_BUYS as $arg => [$mission, $price]) {
            BattleGuard::start($c, 'mission', "msn$mission");
            $this->assertSame(1, $this->pay($user, $c, (string) $arg)['status'], "buy $arg");
            $paid += $price;
            $this->assertSame(1000 - $paid, Wallet::paid($user->id), "buy $arg");
            if ($paid > 900) {
                DB::table('users')->where('id', $user->id)->update(['tokens' => 1000]);
                $paid = 0;
            }
        }
    }

    public function test_a_ninja_tutor_option_only_works_in_its_mission(): void
    {
        $user = User::factory()->create();
        DB::table('users')->where('id', $user->id)->update(['tokens' => 100]);
        $c = $this->character($user, 'Wrong', ['level' => 80]);
        BattleGuard::start($c, 'mission', 'msn250');

        $this->expectException(GameError::class);
        try {
            $this->pay($user, $c, '249003');
        } finally {
            $this->assertSame(100, Wallet::paid($user->id));
        }
    }

    public function test_a_tip_needs_the_tokens(): void
    {
        $user = User::factory()->create();
        DB::table('users')->where('id', $user->id)->update(['tokens' => 10]);
        $c = $this->character($user, 'Poor', ['level' => 60]);
        BattleGuard::start($c, 'mission', 'msn203');

        $this->expectException(GameError::class);
        $this->pay($user, $c, '203');
    }
}
