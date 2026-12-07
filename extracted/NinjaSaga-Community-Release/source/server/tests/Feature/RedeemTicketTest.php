<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Crew\Crews;
use App\Game\Services\InviteService;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\State;
use App\Game\Ui\Panels;
use App\Game\Ui\Panels\RedeemTicket;
use App\Models\CharacterPet;
use App\Models\PaymentOrder;
use App\Models\TokenPackage;
use App\Models\User;
use App\Payments\Fulfillment;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Redeem Ticket (Ninja Sage RedeemTicket): tickets from token purchases, the rewards they buy. */
class RedeemTicketTest extends TestCase
{
    use RefreshDatabase;

    private function buy(User $user, int $tokens): void
    {
        $package = TokenPackage::create(['name' => "$tokens Tokens", 'tokens' => $tokens, 'price_cents' => 100, 'is_active' => true]);
        $order = PaymentOrder::fromPackage($package, $user, 'classic', ['price_cents' => 100, 'list_price_cents' => null, 'tokens' => $tokens, 'bonus_tokens' => 0, 'promotion' => null], PaymentOrder::METHOD_CRYPTO, null, null);
        $order->save();
        $this->assertTrue(Fulfillment::complete($order));
    }

    public function test_every_5000_tokens_bought_give_a_ticket(): void
    {
        $user = User::factory()->create();
        $this->buy($user, 12000);
        $this->assertSame([2, 2000], [(int) $user->fresh()->redeem_tickets, (int) $user->fresh()->redeem_progress]);
        $this->buy($user, 3000);
        $this->assertSame([3, 0], [(int) $user->fresh()->redeem_tickets, (int) $user->fresh()->redeem_progress]);

        // a reseller's code counts too (the tokens among its rewards)
        RedeemTicket::earnFromCode($user->id, ['token5000', 'emblem36500']);
        $this->assertSame(4, (int) $user->fresh()->redeem_tickets);
    }

    public function test_tickets_buy_the_rewards(): void
    {
        $user = User::factory()->create();
        $user->forceFill(['redeem_tickets' => 10, 'tokens' => 0])->save();
        $c = $this->character($user, 'Ticket Holder', ['level' => 40, 'gold' => 0]);
        $panel = fn () => Panels::get('redeem', $c->fresh(), $user->fresh());

        $ns = $panel()->view('ns')['ns'];
        $this->assertSame([10, 5000], [$ns['tickets'], $ns['per_tokens']]);
        $this->assertSame(['tokens', 500, 1], [$ns['exchanges'][0]['code'], $ns['exchanges'][0]['qty'], $ns['exchanges'][0]['cost']]);
        $pet = collect($ns['exchanges'])->firstWhere('code', 'pet');
        $this->assertSame('pet' . RedeemTicket::weekPet(), $pet['pet']);
        $this->assertFalse($pet['owned']);
        // every Bijuu of the week gets Ninja Sage's words (3.3's data has none for most)
        $this->assertSame(RedeemTicket::PET_TEXTS[RedeemTicket::weekPet()], $pet['description']);
        $this->assertSame([], array_diff(array_values(\App\Game\Services\TailPetService::SLOTS), array_keys(RedeemTicket::PET_TEXTS)));
        $this->assertSame(['item819', 'item775_2'], [$ns['dragon_balls'][0]['icon'], $ns['dragon_balls'][0]['balls'][0]]);

        // two tickets of tokens, then gold, SS, prestige, merit, kunai, PvP points, stamina rolls
        $panel()->act('exchange', 'tokens-2');
        $this->assertSame([8, 1000], [(int) $user->fresh()->redeem_tickets, (int) $user->fresh()->tokens]);
        $panel()->act('exchange', 'gold-1');
        $this->assertSame(40000, (int) $c->fresh()->gold);
        $panel()->act('exchange', 'ss-1');
        $this->assertSame(300, (int) $c->fresh()->senjutsu_spirit);
        $panel()->act('exchange', 'prestige-1');
        $this->assertSame(5000, (int) $c->fresh()->prestige);
        $panel()->act('exchange', 'friendship_kunai-1');
        $this->assertSame(100, (int) State::userGet($user->id, InviteService::KUNAI, 0));
        $panel()->act('exchange', 'onigiri-1');
        [$cat, $num] = Inventory::parse('item824');
        $this->assertSame(10, $c->fresh()->inventory()->count($cat, $num));
        $this->assertSame(3, (int) $user->fresh()->redeem_tickets);

        // the Tailed Beast of the week, once
        $panel()->act('exchange', 'pet-1');
        $this->assertTrue(CharacterPet::where('character_id', $c->id)->where('pet_id', RedeemTicket::weekPet())->exists());
        $this->assertThrows(fn () => $panel()->act('exchange', 'pet-1'), GameError::class);

        // a Dragon Ball package: two tickets, the colour's seven balls, two each
        $this->assertThrows(fn () => $panel()->act('exchange', 'dragon_ball-1-9'), GameError::class);
        $panel()->act('exchange', 'dragon_ball-1-0');
        [$cat, $num] = Inventory::parse('item775');
        $this->assertSame(2, $c->fresh()->inventory()->count($cat, $num));
        [$cat, $num] = Inventory::parse('item781');
        $this->assertSame(2, $c->fresh()->inventory()->count($cat, $num));
        $this->assertSame(0, (int) $user->fresh()->redeem_tickets);

        // no ticket left
        $this->assertThrows(fn () => $panel()->act('exchange', 'merit-1'), GameError::class);
        $this->assertThrows(fn () => $panel()->act('exchange', 'nothing-1'), GameError::class);
    }

    public function test_the_pet_changes_every_monday(): void
    {
        $monday = CarbonImmutable::parse('2026-11-09 00:00', config('genjutsu.game_timezone'));
        $this->assertSame(RedeemTicket::weekPet($monday), RedeemTicket::weekPet($monday->addDays(6)->setTime(23, 59)));
        $this->assertNotSame(RedeemTicket::weekPet($monday), RedeemTicket::weekPet($monday->addWeek()));
    }
}
