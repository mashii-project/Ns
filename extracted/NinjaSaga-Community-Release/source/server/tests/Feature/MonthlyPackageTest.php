<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Events\Calendar;
use App\Game\Events\SideButtons;
use App\Game\Services\MonthlyPackageService;
use App\Game\Support\GameDb;
use App\Game\Support\MonthlyPackage;
use App\Models\Character;
use App\Models\CharacterMail;
use App\Models\GameSession;
use App\Models\PaymentOrder;
use App\Models\User;
use App\Payments\Fulfillment;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

/**
 * Monthly packages: every Ninja Emblem or big token purchase of the period is one claim, used on
 * the package the buyer chose at the Store checkout (mailed, or claimed in the game, where the
 * Package button opens its own popup); a claim without a choice is for an offered package. A
 * claim is used once, and a character gets each package once, ever.
 */
class MonthlyPackageTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        // November: the featured package is 'patriot'
        $this->travelTo(CarbonImmutable::create(2026, 11, 15, 12, 0, 0, config('genjutsu.game_timezone', 'UTC')));
        Calendar::forget();
    }

    private function claim(User $user, Character $c, string $key): array
    {
        $method = MonthlyPackage::PACKAGES[$key][0];
        $ctx = new Context('SpecialReward.' . $method, [], '10.0.0.5');
        $ctx->session = GameSession::open($user, '10.0.0.5');
        $ctx->user = $user;
        $ctx->character = $c;

        return (new MonthlyPackageService())->$method($ctx);
    }

    private function buy(User $user, int $tokens = 18800, bool $emblem = false): void
    {
        PaymentOrder::forceCreate(['public_id' => 'GJ-TESTPKG' . random_int(10000, 99999), 'user_id' => $user->id, 'method' => 'nowpayments',
            'status' => 'completed', 'package_name' => 'Test', 'price_cents' => 625, 'currency' => 'usd', 'tokens' => $tokens,
            'grants_emblem' => $emblem, 'credited_at' => now()]);
    }

    private function event(array $params): void
    {
        GameDb::table('game_events')->insert([
            'key' => 'monthly_package', 'name' => 'Monthly Package', 'recurrence' => 'weekly', 'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]),
            'params' => json_encode($params), 'enabled' => true, 'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
    }

    public function test_offered_from_config(): void
    {
        $this->assertSame('patriot', MonthlyPackage::current()['key']);
        $all = MonthlyPackage::offered();
        $this->assertCount(count(MonthlyPackage::PACKAGES), $all);
        $this->assertSame(['patriot', 'magic', 'sakura', 'valentine'], array_slice($all, 0, 4));   // the months order from November

        config(['game.monthly_package.choices' => 3]);
        $this->assertSame(['patriot', 'magic', 'sakura'], MonthlyPackage::offered());
        config(['game.monthly_package.choices' => 1]);
        $this->assertSame(['patriot'], MonthlyPackage::offered());
    }

    public function test_offered_from_the_calendar_event(): void
    {
        $this->event(['packages' => ['soccer', 'easter', 'nope']]);
        $this->assertSame('soccer', MonthlyPackage::current()['key']);
        $this->assertSame(['soccer', 'easter'], MonthlyPackage::offered());

        GameDb::table('game_events')->update(['params' => json_encode(['package' => 'magic', 'packages' => ['soccer', 'easter']])]);
        Calendar::forget();
        $this->assertSame(['magic', 'soccer', 'easter'], MonthlyPackage::offered());   // the featured one always first
    }

    public function test_a_non_featured_offered_package_can_be_claimed(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Chooser');
        $this->assertSame(MonthlyPackage::NO_CLAIM, $this->claim($user, $c, 'march')['message']);   // no purchase yet

        $this->buy($user, 7800);
        $this->assertSame(MonthlyPackage::NO_CLAIM, $this->claim($user, $c, 'march')['message']);   // too small
        $this->buy($user);
        $this->assertTrue(MonthlyPackage::waiting($c, $user));
        $out = $this->claim($user, $c, 'march');
        $this->assertStringContainsString('March Package has been added', $out['message']);
        $this->assertContains('pet141', $out['update_inventory']['add_item_id']);
        $this->assertTrue(MonthlyPackage::claimedBy($c, 'march'));
        $this->assertFalse(MonthlyPackage::waiting($c->fresh(), $user->fresh()));
    }

    public function test_a_package_not_on_offer_is_refused(): void
    {
        config(['game.monthly_package.choices' => 2]);   // patriot, magic
        $user = User::factory()->create();
        $c = $this->character($user, 'Refused');
        $this->buy($user, 0, true);

        $out = $this->claim($user, $c, 'march');
        $this->assertStringContainsString('not on offer', $out['message']);
        $this->assertArrayNotHasKey('update_inventory', $out);
        $this->assertSame(1, MonthlyPackage::claimsLeft($user));
    }

    public function test_one_claim_is_used_once(): void
    {
        $user = User::factory()->create();
        $a = $this->character($user, 'First');
        $b = $this->character($user, 'Second');
        $this->buy($user);

        $this->assertArrayHasKey('update_inventory', $this->claim($user, $a, 'patriot'));
        $this->assertSame(MonthlyPackage::NO_CLAIM, $this->claim($user, $b, 'magic')['message']);   // another ninja, another package: same claim
        $this->assertSame(MonthlyPackage::NO_CLAIM, $this->claim($user, $a, 'magic')['message']);
        $this->assertSame(0, MonthlyPackage::claimsLeft($user));

        $this->buy($user, 0, true);
        $this->assertArrayHasKey('update_inventory', $this->claim($user, $b, 'magic'));
        $this->assertSame(2, GameDb::table('monthly_package_claims')->where('user_id', $user->id)->count());
    }

    public function test_a_character_gets_each_package_once_ever(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Twice');
        $this->buy($user);
        $this->assertArrayHasKey('update_inventory', $this->claim($user, $c, 'valentine'));

        // next month, a new claim: valentine again is refused, another package works
        $this->travelTo(CarbonImmutable::create(2026, 12, 3, 12, 0, 0, config('genjutsu.game_timezone', 'UTC')));
        $this->buy($user);
        $out = $this->claim($user, $c, 'valentine');
        $this->assertStringContainsString('already claimed', $out['message']);
        $this->assertArrayNotHasKey('update_inventory', $out);
        $this->assertSame(1, MonthlyPackage::claimsLeft($user));
        $this->assertArrayHasKey('update_inventory', $this->claim($user, $c, 'magic'));
    }

    /** A delivered Store order whose buyer chose $key at checkout. */
    private function order(User $user, string $key, string $delivery, ?Character $to = null, int $tokens = 18800): PaymentOrder
    {
        $order = PaymentOrder::forceCreate(['public_id' => 'GJ-TESTPKG' . random_int(10000, 99999), 'user_id' => $user->id, 'method' => 'nowpayments',
            'status' => 'pending', 'package_name' => 'Test', 'price_cents' => 1500, 'currency' => 'usd', 'tokens' => $tokens,
            'character_id' => $to?->id, 'monthly_package' => $key, 'monthly_delivery' => $delivery]);
        $this->assertTrue(Fulfillment::complete($order));

        return $order->fresh();
    }

    public function test_the_package_button_opens_the_month_s_popup_without_a_choice(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Window');
        $side = SideButtons::forCharacter($c, $user);
        $this->assertSame(['popup_4th_claim_code_p11', true, MonthlyPackage::POPUP_CLASS, 'Patriot Package', false],
            [$side['PackageBtn']['panel'], $side['PackageBtn']['popup'], $side['PackageBtn']['cls'], $side['PackageBtn']['tip'], $side['PackageBtn']['isNew']]);
        $this->assertArrayNotHasKey('gjui', $side['PackageBtn']);   // the game's own popup, no window of ours

        $this->buy($user);   // a claim without a choice: the month's package
        $this->assertTrue(SideButtons::forCharacter($c, $user)['PackageBtn']['isNew']);
        $this->assertSame(1, MonthlyPackage::unassigned($user));
    }

    public function test_a_package_chosen_for_the_game_opens_from_the_package_button(): void
    {
        Mail::fake();
        $user = User::factory()->create();
        $c = $this->character($user, 'InGame');
        $order = $this->order($user, 'march', MonthlyPackage::DELIVERY_GAME);

        $this->assertSame(0, CharacterMail::where('character_id', $c->id)->count());
        $this->assertSame(0, MonthlyPackage::unassigned($user));
        $this->assertStringContainsString('Waiting in the game', $order->monthlyPackageState());
        $side = SideButtons::forCharacter($c, $user);
        $this->assertSame(['popup_4th_claim_code_p2', 'March Package', true], [$side['PackageBtn']['panel'], $side['PackageBtn']['tip'], $side['PackageBtn']['isNew']]);

        // the claim is for March: the month's package is refused and says so
        $out = $this->claim($user, $c, 'patriot');
        $this->assertSame('Your claim is for the March Package. Open it with the Package button.', $out['message']);
        $this->assertArrayNotHasKey('update_inventory', $out);

        $out = $this->claim($user, $c, 'march');
        $this->assertStringContainsString('March Package has been added', $out['message']);
        $this->assertContains('pet141', $out['update_inventory']['add_item_id']);
        $this->assertNotNull(MonthlyPackage::pickOfOrder($order->id)->claim_id);
        $this->assertSame('Claimed in the game', $order->monthlyPackageState());
        $side = SideButtons::forCharacter($c, $user);
        $this->assertSame(['popup_4th_claim_code_p11', false], [$side['PackageBtn']['panel'], $side['PackageBtn']['isNew']]);
        $this->assertSame(MonthlyPackage::NO_CLAIM, $this->claim($user, $c, 'magic')['message']);   // used
    }

    public function test_a_chosen_package_stays_after_its_month(): void
    {
        Mail::fake();
        $user = User::factory()->create();
        $c = $this->character($user, 'Later');
        $this->order($user, 'soccer', MonthlyPackage::DELIVERY_GAME);

        $this->travelTo(CarbonImmutable::create(2027, 1, 9, 12, 0, 0, config('genjutsu.game_timezone', 'UTC')));
        Calendar::forget();
        $this->assertSame('popup_4th_claim_code_p9', SideButtons::forCharacter($c, $user)['PackageBtn']['panel']);
        $this->assertArrayHasKey('update_inventory', $this->claim($user, $c, 'soccer'));
        $this->assertSame(MonthlyPackage::NO_CLAIM, $this->claim($user, $c, 'sakura')['message']);
    }

    public function test_a_package_chosen_for_mail_arrives_in_the_mailbox(): void
    {
        Mail::fake();
        $user = User::factory()->create();
        $first = $this->character($user, 'First');
        $girl = $this->character($user, 'Girl');
        $girl->forceFill(['gender' => 1])->save();
        $order = $this->order($user, 'magic', MonthlyPackage::DELIVERY_MAIL, $girl);

        $mail = CharacterMail::where('character_id', $girl->id)->firstOrFail();
        $this->assertSame(['Your Magic Package', CharacterMail::TYPE_REWARDS], [$mail->title, (int) $mail->type]);
        $this->assertSame(MonthlyPackage::rewards('magic', 1), $mail->rewards);   // the female set
        $this->assertSame(0, CharacterMail::where('character_id', $first->id)->count());
        $this->assertSame('Sent to the in-game mail of Girl', $order->monthlyPackageState());

        // the claim is used and the ninja has the package: nothing more to claim in the game
        $this->assertTrue(MonthlyPackage::claimedBy($girl, 'magic'));
        $this->assertSame([0, 0], [MonthlyPackage::claimsLeft($user), MonthlyPackage::unassigned($user)]);
        $this->assertFalse(SideButtons::forCharacter($girl, $user)['PackageBtn']['isNew']);
        $this->assertStringContainsString('already claimed', $this->claim($user, $girl, 'magic')['message']);
        $this->assertSame(MonthlyPackage::NO_CLAIM, $this->claim($user, $first, 'magic')['message']);

        // delivering the same order again changes nothing
        $this->assertFalse(Fulfillment::complete($order));
        $this->assertNull(MonthlyPackage::choose($user, 'magic', MonthlyPackage::DELIVERY_MAIL, $first, $order->id));
        $this->assertSame(1, CharacterMail::whereIn('character_id', [$first->id, $girl->id])->count());
    }

    public function test_mail_to_a_ninja_that_has_the_package_waits_in_the_game(): void
    {
        Mail::fake();
        $user = User::factory()->create();
        $a = $this->character($user, 'HasIt');
        $b = $this->character($user, 'Other');
        $this->buy($user);
        $this->claim($user, $a, 'patriot');

        $order = $this->order($user, 'patriot', MonthlyPackage::DELIVERY_MAIL, $a);
        $this->assertSame(0, CharacterMail::where('character_id', $a->id)->count());
        $this->assertStringContainsString('Waiting in the game', $order->monthlyPackageState());
        $this->assertFalse(SideButtons::forCharacter($a, $user)['PackageBtn']['isNew']);
        $this->assertTrue(SideButtons::forCharacter($b, $user)['PackageBtn']['isNew']);
        $this->assertArrayHasKey('update_inventory', $this->claim($user, $b, 'patriot'));
    }

    public function test_a_small_order_gives_no_package(): void
    {
        Mail::fake();
        $user = User::factory()->create();
        $c = $this->character($user, 'Small');
        $order = $this->order($user, 'magic', MonthlyPackage::DELIVERY_MAIL, $c, 7800);

        $this->assertNull(MonthlyPackage::pickOfOrder($order->id));
        $this->assertSame(0, CharacterMail::where('character_id', $c->id)->count());
        $this->assertSame(MonthlyPackage::NO_CLAIM, $this->claim($user, $c, 'magic')['message']);
    }

    public function test_a_claim_without_a_choice_is_chosen_on_the_store_page(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Picker');
        $this->actingAs($user)->get('/store/package')->assertRedirect('/store');   // nothing to choose

        $this->buy($user);
        $this->get('/store')->assertOk()->assertSee('free package to choose')->assertSee('Choose now');
        $this->get('/store/package')->assertOk()
            ->assertSee('Your free package')->assertSee('This month')->assertSee('Claim it in the game')->assertSee('Send it by in-game mail')
            ->assertSee('value="soccer"', false);

        $this->post('/store/package', ['monthly_package' => 'nope'])->assertSessionHasErrors('monthly_package');
        $this->post('/store/package', ['monthly_package' => 'soccer', 'monthly_delivery' => 'mail'])->assertSessionHasErrors('character_id');
        $this->post('/store/package', ['monthly_package' => 'soccer', 'monthly_delivery' => 'mail', 'character_id' => $c->id])
            ->assertRedirect('/store')->assertSessionHas('status', 'Your Soccer Package is in the in-game mail of your ninja.');
        $this->assertSame(MonthlyPackage::rewards('soccer', 0), CharacterMail::where('character_id', $c->id)->firstOrFail()->rewards);

        // the one claim is used
        $this->assertSame(0, MonthlyPackage::unassigned($user));
        $this->post('/store/package', ['monthly_package' => 'magic', 'monthly_delivery' => 'game'])->assertSessionHasErrors('store');
        $this->get('/store')->assertOk()->assertDontSee('Choose now');

        // a second claim, chosen for the game: it waits behind the Package button
        $this->buy($user, 0, true);
        $this->post('/store/package', ['monthly_package' => 'magic', 'monthly_delivery' => 'game'])
            ->assertRedirect('/store')->assertSessionHas('status', 'Your Magic Package waits in the game: open the Package button in the left menu.');
        $this->get('/store')->assertOk()->assertSee('Waiting in the game')->assertSee('Magic Package');
        $this->assertSame('popup_4th_claim_code_p15', SideButtons::forCharacter($c, $user)['PackageBtn']['panel']);

        // mail to a ninja that has the package already is refused before anything is used
        $this->buy($user);
        $this->post('/store/package', ['monthly_package' => 'soccer', 'monthly_delivery' => 'mail', 'character_id' => $c->id])->assertSessionHasErrors('monthly_package');
        $this->assertSame(1, MonthlyPackage::unassigned($user));
    }

    public function test_the_store_explains_the_choice(): void
    {
        $this->actingAs(User::factory()->create())->get('/store')
            ->assertOk()
            ->assertSee('Free package of your choice')
            ->assertSee('Choose it at checkout')
            ->assertDontSee('Choose now');
    }
}
