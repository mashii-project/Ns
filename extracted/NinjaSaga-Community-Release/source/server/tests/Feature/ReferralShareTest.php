<?php

namespace Tests\Feature;

use App\Game\Support\GameDb;
use App\Models\PaymentOrder;
use App\Models\TokenLedgerEntry;
use App\Models\TokenPackage;
use App\Models\User;
use App\Payments\Fulfillment;
use App\Support\Referrals;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/** Invite friends: the inviter's share of the tokens the invited player buys (Referrals::commission). */
class ReferralShareTest extends TestCase
{
    use RefreshDatabase;

    private User $inviter;

    protected function setUp(): void
    {
        parent::setUp();
        config(['genjutsu.referral.commission_percent' => 5]);
        $this->inviter = User::factory()->create(['tokens' => 100]);
        $this->inviter->forceFill(['registration_ip' => '10.0.0.1'])->save();
        $this->character($this->inviter, 'Inviter', ['level' => 30]);
    }

    private function invited(string $ip = '10.0.0.2'): User
    {
        $u = User::factory()->create();
        $u->forceFill(['referred_by' => $this->inviter->id, 'registration_ip' => $ip])->save();

        return $u;
    }

    private function order(User $user, int $tokens): PaymentOrder
    {
        $package = TokenPackage::create(['name' => "$tokens Tokens", 'tokens' => $tokens, 'price_cents' => 100, 'is_active' => true]);
        $order = PaymentOrder::fromPackage($package, $user, 'classic', ['price_cents' => 100, 'list_price_cents' => null, 'tokens' => $tokens, 'bonus_tokens' => 0, 'promotion' => null], PaymentOrder::METHOD_CRYPTO, null, null);
        $order->save();

        return $order;
    }

    public function test_the_inviter_gets_its_share_of_a_purchase_once(): void
    {
        $buyer = $this->invited();
        $order = $this->order($buyer, 2000);
        $this->assertTrue(Fulfillment::complete($order));

        $this->assertSame(2000, (int) $buyer->fresh()->tokens);
        $this->assertSame(200, (int) $this->inviter->fresh()->tokens);   // 100 + 5% of 2000
        $line = TokenLedgerEntry::where('user_id', $this->inviter->id)->where('reason', Referrals::COMMISSION)->first();
        $this->assertSame([100, 200, $order->id], [(int) $line->delta, (int) $line->balance_after, (int) $line->payment_order_id]);
        $this->assertSame(100, Referrals::stats($this->inviter)['share']);
        $mail = GameDb::table('character_mails')->where('title', 'Invite share')->first();
        $this->assertNotNull($mail);
        $this->assertStringContainsString('100 Tokens', (string) $mail->body);

        // delivered once: a second call pays nobody again
        $this->assertFalse(Fulfillment::complete($order));
        $this->assertSame(200, (int) $this->inviter->fresh()->tokens);
    }

    public function test_no_share_for_an_own_second_account_or_a_banned_inviter(): void
    {
        // same sign-up network
        $twin = $this->invited('10.0.0.1');
        $this->assertTrue(Fulfillment::complete($this->order($twin, 2000)));
        // same browser mark
        $alt = $this->invited();
        DB::table('user_traces')->insert([
            ['user_id' => $this->inviter->id, 'ip' => '10.0.0.9', 'device' => 'dev-same', 'hits' => 1, 'first_seen_at' => now(), 'last_seen_at' => now()],
            ['user_id' => $alt->id, 'ip' => '10.0.0.8', 'device' => 'dev-same', 'hits' => 1, 'first_seen_at' => now(), 'last_seen_at' => now()],
        ]);
        $this->assertTrue(Fulfillment::complete($this->order($alt, 2000)));
        $this->assertSame(100, (int) $this->inviter->fresh()->tokens);

        // banned inviter
        $this->inviter->forceFill(['banned_at' => now()])->save();
        $this->assertTrue(Fulfillment::complete($this->order($this->invited(), 2000)));
        $this->assertSame(100, (int) $this->inviter->fresh()->tokens);
        $this->assertSame(0, TokenLedgerEntry::where('reason', Referrals::COMMISSION)->count());
    }

    public function test_off_at_zero_percent_and_nothing_for_players_nobody_invited(): void
    {
        config(['genjutsu.referral.commission_percent' => 0]);
        $this->assertTrue(Fulfillment::complete($this->order($this->invited(), 2000)));
        config(['genjutsu.referral.commission_percent' => 5]);
        $this->assertTrue(Fulfillment::complete($this->order(User::factory()->create(), 2000)));
        $this->assertSame(100, (int) $this->inviter->fresh()->tokens);
        $this->assertSame(0, TokenLedgerEntry::where('reason', Referrals::COMMISSION)->count());
    }
}
