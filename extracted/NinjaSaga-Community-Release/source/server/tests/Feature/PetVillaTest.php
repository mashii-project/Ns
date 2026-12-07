<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Services\InviteService;
use App\Game\Support\GameDb;
use App\Game\Support\Leveling;
use App\Game\Support\State;
use App\Game\Ui\Panels;
use App\Game\Ui\Panels\PetVilla;
use App\Models\CharacterPet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Pet Villa (Ninja Sage's PetVilla): two open rooms and two to buy, training on gold for a level at a
 * time, skip on tokens, cancel without a refund, checkout levels the pet up to its owner's level.
 */
class PetVillaTest extends TestCase
{
    use RefreshDatabase;

    private function pet($c, int $level): CharacterPet
    {
        return CharacterPet::create(['character_id' => $c->id, 'pet_id' => 1, 'name' => 'Pet' . $level, 'level' => $level,
            'xp' => Leveling::xpForLevel($level, 0.2), 'equipped' => false, 'skills' => '']);
    }

    private function act(string $action, string $arg, $c, User $user): array
    {
        return GameDb::transaction(fn () => Panels::get('petvilla', $c->fresh(), $user->fresh())->act($action, $arg));
    }

    private function villa($c, User $user): array
    {
        return Panels::get('petvilla', $c->fresh(), $user->fresh())->view('ns')['ns'];
    }

    public function test_training_levels_a_pet_and_costs_what_ninja_sage_charges(): void
    {
        $user = User::factory()->create();
        $user->forceFill(['tokens' => 1000])->save();
        $c = $this->character($user, 'Owner', ['level' => 12, 'gold' => 100000]);
        $pet = $this->pet($c, 10);
        $top = $this->pet($c, 12);

        $v = $this->villa($c, $user);
        $this->assertSame([1, 1, 0, 0], array_column($v['slots'], 'status'));
        $this->assertSame(20000, collect($v['pets'])->firstWhere('pet_id', $pet->id)['train_gold']);
        $this->assertSame('4h 0m', collect($v['pets'])->firstWhere('pet_id', $pet->id)['train_time_text']);

        $this->act('train', (string) $pet->id, $c, $user);
        $this->assertSame(80000, (int) $c->fresh()->gold);
        $slot = $this->villa($c, $user)['slots'][0];
        $this->assertSame([2, $pet->id, 14400, 240], [$slot['status'], $slot['pet_id'], $slot['completed_at'], $slot['skip_price']]);

        try {
            $this->act('train', (string) $top->id, $c, $user);   // at its owner's level
            $this->fail('A pet at its owner\'s level trained.');
        } catch (GameError $e) {
            $this->assertStringContainsString('reached your level', $e->getMessage());
        }
        try {
            $this->act('checkout', (string) $pet->id, $c, $user);
            $this->fail('A training was checked out early.');
        } catch (GameError $e) {
            $this->assertStringContainsString('not finished', $e->getMessage());
        }

        $this->travel(2)->hours();
        $this->act('skip', (string) $pet->id, $c, $user);   // 2 hours left: 120 tokens
        $this->assertSame(880, (int) $user->fresh()->tokens);
        $this->assertSame(3, $this->villa($c, $user)['slots'][0]['status']);
        $result = $this->act('checkout', (string) $pet->id, $c, $user);
        $this->assertSame(11, $result['client']['pet_level']);
        $this->assertSame(11, (int) $pet->fresh()->level);
        $this->assertSame(Leveling::xpForLevel(11, 0.2), (int) $pet->fresh()->xp);
        $this->assertSame(1, $this->villa($c, $user)['slots'][0]['status']);
    }

    public function test_the_pet_shop_buys_with_the_bare_id_it_sends(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Buyer', ['level' => 20, 'gold' => 150000]);
        $ctx = new \App\Game\Amf\Context('CharacterDAO.buyPet', ['key', '5', 'Suki', 'en'], '127.0.0.1');
        $ctx->user = $user;
        $ctx->character = $c->fresh();

        $reply = (new \App\Game\Services\PetService())->buyPet($ctx);
        $this->assertSame(1, $reply['status']);
        $this->assertSame(50000, (int) $c->fresh()->gold);
        $this->assertSame(5, (int) CharacterPet::where('character_id', $c->id)->value('pet_id'));
    }

    public function test_rooms_open_with_tokens_kunai_or_an_emblem_and_cancel_keeps_the_gold(): void
    {
        $user = User::factory()->create();
        $user->forceFill(['tokens' => 500])->save();
        State::userPut($user->id, InviteService::KUNAI, 350);
        $c = $this->character($user, 'Owner', ['level' => 30, 'gold' => 100000]);
        $pets = array_map(fn ($l) => $this->pet($c, $l), [5, 6, 7, 8]);

        $this->act('train', (string) $pets[0]->id, $c, $user);
        $this->act('train', (string) $pets[1]->id, $c, $user);
        try {
            $this->act('train', (string) $pets[2]->id, $c, $user);
            $this->fail('A pet trained without a free room.');
        } catch (GameError $e) {
            $this->assertStringContainsString('No training room is free', $e->getMessage());
        }

        $this->act('unlock', 'tokens', $c, $user);
        $this->assertSame(100, (int) $user->fresh()->tokens);
        $this->act('unlock', 'kunai', $c, $user);
        $this->assertSame(50, (int) State::userGet($user->id, InviteService::KUNAI));
        $this->assertSame([2, 2, 1, 1], array_column($this->villa($c, $user)['slots'], 'status'));

        $gold = (int) $c->fresh()->gold;
        $this->act('cancel', (string) $pets[0]->id, $c, $user);
        $this->assertSame($gold, (int) $c->fresh()->gold);   // no refund
        $this->assertSame(1, $this->villa($c, $user)['slots'][0]['status']);

        // an emblem opens every room
        $other = User::factory()->create();
        $other->forceFill(['account_type' => User::TYPE_EMBLEM, 'emblem_expires_at' => now()->addDays(5)])->save();
        $hero = $this->character($other, 'Emblem', ['level' => 30]);
        $this->assertSame([1, 1, 1, 1], array_column($this->villa($hero, $other)['slots'], 'status'));
        $this->expectException(GameError::class);
        $this->act('unlock', 'tokens', $hero, $other);   // nothing left to buy
    }
}
