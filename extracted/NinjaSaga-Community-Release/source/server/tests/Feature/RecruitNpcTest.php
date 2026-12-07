<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Services\RecruitService;
use App\Game\Support\Wallet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** CharacterDAO.recruitNpc: the ninjas RecruitFriends_2 lists for the character's level bracket. */
class RecruitNpcTest extends TestCase
{
    use RefreshDatabase;

    private function hire(User $user, $c, int $npc): array
    {
        $ctx = new Context('CharacterDAO.recruitNpc', ['key', $npc, Wallet::tokens($user->id)], '127.0.0.1');
        $ctx->user = $user;
        $ctx->character = $c->fresh();

        return app(RecruitService::class)->recruitNpc($ctx);
    }

    public function test_a_low_level_ninja_hires_the_level_20_ninjas_but_not_higher(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Young Hirer', ['level' => 9]);
        Wallet::addTokens($user->id, 100, 'test');

        $this->assertSame(1, $this->hire($user, $c, 2)['status']);   // Gekko, level 20: 20 tokens
        $this->assertSame(80, Wallet::tokens($user->id));
        $this->assertSame('2', (string) $c->fresh()->active_npc);
        $this->assertThrows(fn () => $this->hire($user, $c, 3), GameError::class);   // Shuji, level 40
    }

    public function test_a_ninja_still_in_the_party_is_hired_again_for_free_without_an_error(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Rehirer', ['level' => 9]);
        Wallet::addTokens($user->id, 100, 'test');
        $this->hire($user, $c, 2);                                  // 20 tokens

        $again = $this->hire($user, $c, 2);                         // the client lost its party: no error
        $this->assertSame(1, $again['status']);
        $this->assertTrue($again['old_recruit']);                   // the client keeps its token figure
        $this->assertSame(80, Wallet::tokens($user->id));           // paid once
        $this->assertSame('2', (string) $c->fresh()->active_npc);
    }

    public function test_a_party_the_client_no_longer_shows_makes_room_for_a_new_hire(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Full Party', ['level' => 25, 'active_npc' => '1,2']);
        Wallet::addTokens($user->id, 500, 'test');

        $this->assertSame(1, $this->hire($user, $c, 3)['status']);       // Shuji, level 40 bracket
        $this->assertSame('2,3', (string) $c->fresh()->active_npc);      // the oldest left
    }

    public function test_a_won_boss_battle_ends_the_party_as_the_client_does(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Boss Winner', ['level' => 9, 'active_npc' => '2']);
        $ctx = new Context('ItemDAO.getBossReward', ['key', 'sig', 'enemy1,enemy2', 0, []], '127.0.0.1');
        $ctx->user = $user;
        $ctx->character = $c->fresh();
        (new \App\Game\Services\HuntingService)->getBossReward($ctx);

        $this->assertSame('', (string) $c->fresh()->active_npc);
    }

    public function test_brackets_follow_the_recruit_panel(): void
    {
        $this->assertSame([20, 20, 40, 40, 60, 80, 80], array_map([RecruitService::class, 'npcTier'], [1, 20, 21, 40, 60, 61, 90]));
    }
}
