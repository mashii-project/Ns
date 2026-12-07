<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Events\EventSeeder;
use App\Game\Pass\SeasonPass;
use App\Game\Support\GameDb;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/** The Seasonal Pass (App\Game\Pass\SeasonPass, config/pass.php). */
class SeasonPassTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        EventSeeder::seed();
        $this->at('2026-12-05 12:00');
    }

    private function at(string $when): void
    {
        $this->travelTo(CarbonImmutable::parse($when, (string) config('genjutsu.game_timezone')));
        \App\Game\Events\Calendar::forget();
    }

    private function xp(User $user): int
    {
        return (int) GameDb::table('season_pass')->where('user_id', $user->id)->value('xp');
    }

    public function test_the_calendar_runs_one_pass_a_season(): void
    {
        $this->assertSame('winter', SeasonPass::current()['season']);
        $this->assertSame('pass.winter:2026-12-01', SeasonPass::current()['run']);
        $this->at('2027-02-27 12:00');
        $this->assertSame('pass.winter:2026-12-01', SeasonPass::current()['run']);
        $this->at('2027-03-02 12:00');
        $this->assertSame('spring', SeasonPass::current()['season']);
        $this->at('2027-07-10 12:00');
        $this->assertSame('summer', SeasonPass::current()['season']);
        $this->at('2027-10-10 12:00');
        $this->assertSame('autumn', SeasonPass::current()['season']);
    }

    public function test_every_season_has_50_tiers_of_valid_rewards(): void
    {
        foreach (['2026-12-05', '2027-04-01', '2027-07-01', '2027-10-01'] as $day) {
            $this->at($day . ' 12:00');
            $pass = SeasonPass::current();
            $tiers = SeasonPass::rewards($pass);
            $this->assertCount(50, $tiers);
            foreach ($tiers as $t => $tracks) {
                $this->assertSame($t % 2 === 0, $tracks['free'] !== null, "free tier $t");
                foreach ($tracks as $track => $rewards) {
                    foreach ((array) $rewards as $r) {
                        $this->assertTrue(Rewards::isValid($r), "$day $track $t $r");
                    }
                }
            }
            $this->assertNotEmpty(array_filter($tiers[50]['plus'], fn ($r) => str_starts_with($r, 'pet')), "$day pet at 50");
            $gear = array_filter(array_merge(...array_map(fn ($x) => array_merge((array) $x['emblem'], (array) $x['plus']), $tiers)),
                fn ($r) => preg_match('/^(wpn|back|acsy|set|hair|skill)\d+$/', $r));
            $this->assertSame(count($gear), count(array_unique($gear)), "$day no reward twice");
        }
    }

    public function test_daily_login_cap_and_weekly_challenge(): void
    {
        $user = User::factory()->create();
        $this->assertSame(150 + 40, SeasonPass::award($user->id, 40));   // the first XP of the day brings the login XP
        $this->assertSame(40, SeasonPass::award($user->id, 40));
        for ($i = 0; $i < 60; $i++) {
            SeasonPass::award($user->id, 40);
        }
        $this->assertSame(2000, $this->xp($user));   // the daily cap
        $this->at('2026-12-06 12:00');
        $this->assertSame(150, SeasonPass::award($user->id, 0));   // a new day: the login XP again

        // 25 mission wins finish the weekly challenge: its 1,500 come on top of the cap
        $other = User::factory()->create();
        $got = 0;
        for ($i = 0; $i < 25; $i++) {
            $got += SeasonPass::award($other->id, 60, 'missions');
        }
        $this->assertSame(min(2000, 150 + 25 * 60) + 1500, $got);
        $this->assertSame(0, SeasonPass::award($other->id, 0, 'missions') - 0);   // paid once a week
    }

    public function test_won_battles_give_pass_xp_by_kind(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Passer', ['level' => 30]);
        SeasonPass::battleWon($c, 'boss', 'ene_1');
        $this->assertSame(150 + 80, $this->xp($user));
        SeasonPass::battleWon($c, 'arena', 'x');   // not a PvE kind: nothing
        $this->assertSame(230, $this->xp($user));
        SeasonPass::arena((int) $c->id, true);
        $this->assertSame(330, $this->xp($user));
    }

    public function test_claims_follow_tier_and_track(): void
    {
        $user = User::factory()->create();
        DB::table('users')->where('id', $user->id)->update(['tokens' => 10000]);
        $c = $this->character($user, 'Claimer', ['level' => 60]);
        $pass = SeasonPass::current();
        GameDb::table('season_pass')->insert(['user_id' => $user->id, 'run' => $pass['run'], 'xp' => 4000, 'day' => '2026-12-05', 'created_at' => now(), 'updated_at' => now()]);

        $g = SeasonPass::claim($c, $user->fresh(), 'free', 2);
        $this->assertNotEmpty(array_filter([$g['gold'], $g['tokens'], count($g['add_item_id'])]));
        try {
            SeasonPass::claim($c, $user->fresh(), 'free', 2);
            $this->fail('claimed twice');
        } catch (GameError) {
        }
        try {
            SeasonPass::claim($c, $user->fresh(), 'free', 6);
            $this->fail('tier not reached');
        } catch (GameError) {
        }
        try {
            SeasonPass::claim($c, $user->fresh(), 'emblem', 1);
            $this->fail('emblem track without an emblem');
        } catch (GameError) {
        }

        try {
            SeasonPass::claim($c, $user->fresh(), 'plus', 1);
            $this->fail('plus track without Emblem+');
        } catch (GameError) {
        }
        $this->assertTrue(SeasonPass::grantPlus($user->id));   // the Store's Emblem+ package
        SeasonPass::claim($c, $user->fresh(), 'plus', 1);
        SeasonPass::claim($c, $user->fresh(), 'emblem', 1);   // Emblem+ opens the Emblem track too
        $this->assertSame(10050, Wallet::paid($user->id));    // nothing paid in tokens; the Emblem tier 1 reward is 50 Tokens

        [, $n] = SeasonPass::claimAll($c, $user->fresh());
        $this->assertSame(4 * 3 - 3 - 2, $n);   // tiers 1-4: free on 2 and 4, emblem and plus on all, minus the 3 above
        $view = SeasonPass::view($c, $user->fresh());
        $this->assertSame(4, $view['tier']);
        $this->assertTrue($view['plus']);
        $this->assertTrue($view['tiers'][3]['plus']['claimed']);
        $this->assertCount(3, $view['weekly']);
    }

    public function test_emblem_plus_is_a_five_dollar_store_package_for_emblem_players(): void
    {
        \App\Support\StorePackages::sync();
        $package = \App\Models\TokenPackage::where('code', 'pass.plus.winter')->firstOrFail();
        $this->assertSame(500, (int) $package->price_cents);
        $this->assertTrue($package->onSale());   // the Winter Pass runs
        $this->assertFalse(\App\Models\TokenPackage::where('code', 'pass.plus.summer')->firstOrFail()->onSale());

        // no Ninja Emblem for good (a free trial is not one): refused
        $user = User::factory()->create();
        $this->actingAs($user)->get(route('site.store.checkout', $package))
            ->assertRedirect()->assertSessionHasErrors('store');

        // a Ninja Emblem player buys it; the paid order gives Emblem+ of this pass
        DB::table('users')->where('id', $user->id)->update(['account_type' => User::TYPE_EMBLEM, 'emblem_expires_at' => null]);
        $c = $this->character($user, 'Buyer', ['level' => 40]);
        $this->actingAs($user->fresh())->get(route('site.store.checkout', $package))->assertOk();
        $quote = ['price_cents' => 500, 'list_price_cents' => null, 'tokens' => 0, 'bonus_tokens' => 0, 'promotion' => null];
        $order = \App\Models\PaymentOrder::fromPackage($package, $user->fresh(), 'classic', $quote, \App\Models\PaymentOrder::METHOD_CRYPTO, $c->id, null);
        $order->save();
        $this->assertTrue(\App\Payments\Fulfillment::complete($order, $user));
        $this->assertTrue(SeasonPass::hasPlus($user->id));
        $this->assertStringContainsString('Emblem+', $order->fresh()->contents());
        $this->assertTrue(SeasonPass::view($c, $user->fresh())['plus']);

        // once per pass
        $this->actingAs($user->fresh())->get(route('site.store.checkout', $package))
            ->assertRedirect()->assertSessionHasErrors('store');
    }

    public function test_no_pass_outside_the_calendar(): void
    {
        GameDb::table('game_events')->where('key', 'like', 'pass.%')->update(['enabled' => false]);
        \App\Game\Events\Calendar::forget();
        $user = User::factory()->create();
        $this->assertNull(SeasonPass::current());
        $this->assertSame(0, SeasonPass::award($user->id, 100));
        $this->assertFalse(SeasonPass::view($this->character($user, 'Nopass'), $user)['open']);
    }
}
