<?php

namespace Tests\Feature;

use App\Filament\Resources\Users\Pages\ListUsers;
use App\Game\Amf\Context;
use App\Game\Support\ClientHash;
use App\Game\Amf\GameError;
use App\Game\Services\CharacterDAO;
use App\Game\Services\SpecialRewardService;
use App\Models\Character;
use App\Models\CharacterMail;
use App\Models\GameSession;
use App\Models\PaymentOrder;
use App\Models\TokenPackage;
use App\Models\User;
use App\Payments\Fulfillment;
use App\Support\EmblemTrial;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * The free Ninja Emblem trial: once per account from the game's trial popup, every game benefit of
 * the Emblem for its days, no currency gifts, a reminder at its end, nothing deleted afterwards,
 * and the Store still sells the Emblem (for good) during it.
 */
class EmblemTrialTest extends TestCase
{
    use RefreshDatabase;

    private function player(): array
    {
        $user = User::factory()->create(['account_type' => User::TYPE_FREE]);
        $c = $this->character($user, 'Trial' . random_int(1000, 9999), ['level' => 20]);

        return [$user, $c];
    }

    /** $args may be a function of the session key (signed requests). */
    private function ctx(User $user, ?Character $c, array|\Closure $args, string $target = 'SpecialReward.claimTrialEmblem'): Context
    {
        $session = GameSession::open($user, '10.0.0.5');
        $ctx = new Context($target, $args instanceof \Closure ? $args((string) $session->session_key) : $args, '10.0.0.5');
        $ctx->session = $session;
        $ctx->user = $user;
        $ctx->character = $c;

        return $ctx;
    }

    private function claim(User $user, ?Character $c = null, ?string $hash = null): array
    {
        $ctx = $this->ctx($user, $c, fn (string $key) => [$key, 1, $hash ?? ClientHash::make($key, '1')]);

        return (new SpecialRewardService())->claimTrialEmblem($ctx);
    }

    public function test_a_free_account_takes_the_trial_once(): void
    {
        [$user, $c] = $this->player();
        $this->assertSame(['claim_fowte' => 1, 'trial_emblem_days' => 7], EmblemTrial::extraData($user));

        $this->assertSame(['status' => 1], $this->claim($user, $c));
        $user->refresh();
        $this->assertTrue($user->isPremium());
        $this->assertTrue($user->onEmblemTrial());
        $this->assertFalse($user->hasLastingEmblem());
        $this->assertSame(User::TYPE_EMBLEM, $user->gameAccountType());
        $this->assertEqualsWithDelta(7 * 86400, now()->diffInSeconds($user->emblem_expires_at), 5);
        // no offer any more, and no reminder while most of it is left
        $this->assertSame(['claim_fowte' => 0], EmblemTrial::extraData($user));

        try {
            $this->claim($user, $c);
            $this->fail('A second trial was given.');
        } catch (GameError $e) {
            $this->assertStringContainsString('already has the Ninja Emblem', $e->getMessage());
        }

        // a forged request is refused before anything happens
        [$other] = $this->player();
        $this->expectException(GameError::class);
        try {
            $this->claim($other, null, 'forged');
        } finally {
            $this->assertNull($other->fresh()->emblem_trial_at);
        }
    }

    public function test_the_trial_reminds_then_ends_without_deleting_anything(): void
    {
        [$user, $first] = $this->player();
        $this->claim($user, $first);
        // more ninjas while the Emblem runs (6 slots)
        $second = $this->character($user, 'TrialTwo' . random_int(100, 999));
        $dao = new CharacterDAO();
        $dao->getCharacterById($this->ctx($user->fresh(), null, ['k', $second->id], 'CharacterDAO.getCharacterById'));

        // the last two days: the game's popup reminds (seconds left and the end date)
        $this->travel(5 * 24 + 12)->hours();
        $extra = EmblemTrial::extraData($user->fresh());
        $this->assertSame(0, $extra['claim_fowte']);
        $this->assertEqualsWithDelta(36 * 3600, $extra['trial_emblem_expire_time'], 5);
        $this->assertNotEmpty($extra['trial_emblem_expire_date_14']);

        // ended: a free account again, nothing deleted, the second ninja waits locked
        $this->travel(2)->days();
        $user->refresh();
        $this->assertFalse($user->isPremium());
        $this->assertFalse($user->onEmblemTrial());
        $this->assertSame(['claim_fowte' => 0], EmblemTrial::extraData($user));   // once per account
        $this->assertSame(2, Character::where('user_id', $user->id)->count());
        $dao->getCharacterById($this->ctx($user, null, ['k', $first->id], 'CharacterDAO.getCharacterById'));
        try {
            $dao->getCharacterById($this->ctx($user, null, ['k', $second->id], 'CharacterDAO.getCharacterById'));
            $this->fail('A locked ninja opened without the Emblem.');
        } catch (GameError $e) {
            $this->assertSame('This character needs an active Ninja Emblem.', $e->getMessage());
        }

        // one mail to the ninja that stays open, never twice
        $this->assertSame(1, EmblemTrial::mailEnded());
        $this->assertSame(0, EmblemTrial::mailEnded());
        // (the trial also brought the welcome Free Tokens mail)
        $this->assertSame(1, CharacterMail::where('character_id', $first->id)->where('title', 'Your free Ninja Emblem has ended')->count());
        $this->assertNotNull($user->fresh()->emblem_trial_ended_at);
        $this->assertSame(0, CharacterMail::where('character_id', $second->id)->count());
    }

    public function test_the_trial_has_no_currency_gifts(): void
    {
        [$user, $c] = $this->player();
        $this->claim($user, $c);
        $user->refresh();

        $flags = SpecialRewardService::extraData($c, $user);
        $this->assertFalse($flags['premium_daily_token']);
        $this->assertFalse($flags['premium_claim_skill_set']);
        foreach (['premiumDailyToken', 'premiumClaimSkillSet'] as $gift) {
            try {
                (new SpecialRewardService())->$gift($this->ctx($user, $c, ['k'], 'SpecialReward.' . $gift));
                $this->fail("$gift was given to a trial.");
            } catch (GameError $e) {
                $this->assertStringContainsString('not with the free trial', $e->getMessage());
            }
        }
        // only the welcome gift (real tokens since 2026-11-22), no daily emblem tokens
        $this->assertSame(\App\Support\FreeTokens::welcomeAmount(), (int) $user->fresh()->tokens);
    }

    public function test_the_store_sells_the_emblem_for_good_during_the_trial(): void
    {
        [$user, $c] = $this->player();
        $this->claim($user, $c);
        $package = TokenPackage::create(['name' => 'Ninja Emblem', 'tokens' => 0, 'price_cents' => 999, 'is_active' => true, 'grants_emblem' => true]);

        $this->actingAs($user->fresh())->get(route('site.store'))->assertOk()
            ->assertSee('Free Ninja Emblem until')->assertDontSee('Owned');
        $this->get(route('site.settings'))->assertOk()->assertSee('Free Ninja Emblem until');

        $quote = ['price_cents' => 999, 'list_price_cents' => null, 'tokens' => 0, 'bonus_tokens' => 0, 'promotion' => null];
        $order = PaymentOrder::fromPackage($package, $user->fresh(), 'classic', $quote, PaymentOrder::METHOD_CRYPTO, $c->id, null);
        $order->save();
        $this->assertTrue(Fulfillment::complete($order, $user));

        $user->refresh();
        $this->assertTrue($user->hasLastingEmblem());
        $this->assertFalse($user->onEmblemTrial());
        $this->travel(30)->days();
        $this->assertTrue($user->fresh()->isPremium());
        $this->assertSame(0, EmblemTrial::mailEnded());   // a bought Emblem is not an ended trial
    }

    public function test_staff_see_free_emblem_and_trial_accounts_apart(): void
    {
        [$trial, $c] = $this->player();
        $this->claim($trial, $c);
        [$free] = $this->player();
        [$owner] = $this->player();
        $owner->forceFill(['account_type' => User::TYPE_EMBLEM])->save();
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_ADMIN])->save();

        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
        Livewire::test(ListUsers::class)
            ->assertTableColumnFormattedStateSet('account_type', 'Free trial', $trial->fresh())
            ->assertTableColumnFormattedStateSet('account_type', 'Free', $free)
            ->assertTableColumnFormattedStateSet('account_type', 'Ninja Emblem', $owner);
    }

    public function test_the_trial_can_be_switched_off_and_skips_emblem_owners(): void
    {
        [$owner] = $this->player();
        $owner->forceFill(['account_type' => User::TYPE_EMBLEM])->save();
        $this->assertSame(['claim_fowte' => 0], EmblemTrial::extraData($owner));

        config(['genjutsu.emblem_trial.enabled' => false]);
        [$user, $c] = $this->player();
        $this->assertSame(['claim_fowte' => 0], EmblemTrial::extraData($user));
        $this->expectException(GameError::class);
        $this->claim($user, $c);
    }
}
