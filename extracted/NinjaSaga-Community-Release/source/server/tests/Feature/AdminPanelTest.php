<?php

namespace Tests\Feature;

use App\Filament\Pages\ItemCatalog;
use App\Filament\Resources\ActivityPosts\Pages\ListActivityPosts;
use App\Filament\Resources\ChatMessages\Pages\ListChatMessages;
use App\Filament\Resources\GameEvents\Pages\CreateGameEvent;
use App\Filament\Resources\GameEvents\Pages\EditGameEvent;
use App\Filament\Resources\GameEvents\Pages\ListGameEvents;
use App\Filament\Resources\GiftCodes\Pages\CreateGiftCode;
use App\Filament\Resources\GiftCodes\Pages\ListGiftCodes;
use App\Filament\Resources\NewsPosts\Pages\CreateNewsPost;
use App\Filament\Resources\NewsPosts\Pages\EditNewsPost;
use App\Filament\Resources\NewsPosts\Pages\ListNewsPosts;
use App\Filament\Resources\PaymentOrders\Pages\ListPaymentOrders;
use App\Filament\Resources\SupportTickets\Pages\ListSupportTickets;
use App\Filament\Resources\SupportTickets\Pages\ViewSupportTicket;
use App\Filament\Resources\TokenLedger\Pages\ListTokenLedger;
use App\Filament\Resources\TokenPackages\Pages\CreateTokenPackage;
use App\Filament\Resources\TokenPackages\Pages\EditTokenPackage;
use App\Filament\Resources\TokenPackages\Pages\ListTokenPackages;
use App\Filament\Resources\Users\Pages\CreateUser;
use App\Filament\Resources\Users\Pages\EditUser;
use App\Filament\Resources\Users\Pages\ListUsers;
use App\Models\ChatMessage;
use App\Models\GameEvent;
use App\Models\GiftCode;
use App\Models\NewsPost;
use App\Models\PaymentOrder;
use App\Models\TokenPackage;
use App\Models\User;
use App\Support\SupportDesk;
use Filament\Actions\Testing\TestAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Every admin panel section works end to end: lists (with their filters and query
 * changes), create and edit forms, and the actions staff use every day.
 */
class AdminPanelTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;

    protected function setUp(): void
    {
        parent::setUp();
        $this->admin = User::factory()->create(['username' => 'boss']);
        $this->admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
        $this->actingAs($this->admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_pages_open_inside_the_website(): void
    {
        $this->get('/' . config('genjutsu.admin_path'))->assertOk()
            ->assertSee('Admin Panel')->assertSee('Server time')->assertSee('Terms of Service');
    }

    public function test_users_list_filters_ban_and_edit(): void
    {
        $player = User::factory()->create(['username' => 'naruto']);
        $banned = User::factory()->create(['username' => 'sasuke']);
        $banned->ban('test');

        Livewire::test(ListUsers::class)
            ->assertCanSeeTableRecords([$player, $banned])
            ->filterTable('banned', true)->assertCanSeeTableRecords([$banned])->assertCanNotSeeTableRecords([$player])
            ->resetTableFilters()
            ->callAction(TestAction::make('ban')->table($player), ['reason' => 'cheating']);
        $this->assertTrue($player->fresh()->isBanned());
        $this->assertSame('cheating', $player->fresh()->ban_reason);

        Livewire::test(ListUsers::class)->callAction(TestAction::make('unban')->table($player));
        $this->assertFalse($player->fresh()->isBanned());

        Livewire::test(EditUser::class, ['record' => $player->getRouteKey()])
            ->fillForm(['tokens' => 777])->call('save')->assertHasNoFormErrors();
        $this->assertSame(777, (int) $player->fresh()->tokens);

        Livewire::test(CreateUser::class)
            ->fillForm(['name' => 'Rock Lee', 'username' => 'rocklee', 'email' => 'lee@genjutsu.test', 'password' => 'Youth4ever!', 'role' => User::ROLE_PLAYER])
            ->call('create')->assertHasNoFormErrors();
        $this->assertTrue(User::where('username', 'rocklee')->exists());
    }

    public function test_support_ticket_list_reply_and_close(): void
    {
        $player = User::factory()->create();
        $ticket = SupportDesk::open($player, array_key_first(\App\Models\SupportTicket::CATEGORIES), 'Lost my pet', 'Where did it go?');

        Livewire::test(ListSupportTickets::class)->assertCanSeeTableRecords([$ticket])
            ->filterTable('status', \App\Models\SupportTicket::STATUS_OPEN)->assertCanSeeTableRecords([$ticket]);

        Livewire::test(ViewSupportTicket::class, ['record' => $ticket->getRouteKey()])
            ->callAction('reply', ['body' => 'It is back in your bag.', 'close' => false])->assertHasNoActionErrors();
        $this->assertSame(\App\Models\SupportTicket::STATUS_ANSWERED, $ticket->fresh()->status);
        $this->assertSame(2, $ticket->messages()->count());

        Livewire::test(ViewSupportTicket::class, ['record' => $ticket->getRouteKey()])->callAction('close');
        $this->assertTrue($ticket->fresh()->isClosed());
        Livewire::test(ViewSupportTicket::class, ['record' => $ticket->getRouteKey()])->callAction('reopen');
        $this->assertFalse($ticket->fresh()->isClosed());
    }

    public function test_orders_that_need_attention_are_delivered_or_rejected_by_hand(): void
    {
        $package = TokenPackage::create(['name' => '7,800 Tokens', 'tokens' => 7800, 'price_cents' => 625, 'is_active' => true]);
        $quote = ['price_cents' => 625, 'list_price_cents' => null, 'tokens' => 7800, 'bonus_tokens' => 0, 'promotion' => null];
        $order = function (User $u, string $method) use ($package, $quote) {
            $o = PaymentOrder::fromPackage($package, $u, 'classic', $quote, $method, null, '127.0.0.1');
            $o->forceFill(['status' => PaymentOrder::STATUS_PARTIAL, 'pay_method' => $method === PaymentOrder::METHOD_CARD ? 'paypal' : null, 'provider' => $method === PaymentOrder::METHOD_CARD ? 'paygate' : 'nowpayments'])->save();

            return $o;
        };
        $buyer = User::factory()->create(['tokens' => 0]);
        $other = User::factory()->create(['tokens' => 0]);
        $a = $order($buyer, PaymentOrder::METHOD_CARD);
        $b = $order($other, PaymentOrder::METHOD_CRYPTO);

        // Partial payments open on the "Needs attention" tab and count in the menu badge.
        $this->assertSame('2', \App\Filament\Resources\PaymentOrders\PaymentOrderResource::getNavigationBadge());
        Livewire::test(ListPaymentOrders::class)->assertSet('activeTab', 'problems')->assertCanSeeTableRecords([$a, $b])
            ->filterTable('method', PaymentOrder::METHOD_CARD)->assertCanSeeTableRecords([$a])->assertCanNotSeeTableRecords([$b])
            ->assertSee('PayPal')
            ->callAction(TestAction::make('deliver')->table($a), ['note' => 'topped up'])->assertHasNoActionErrors();
        $this->assertSame(PaymentOrder::STATUS_COMPLETED, $a->fresh()->status);
        $this->assertSame(7800, (int) $buyer->fresh()->tokens);

        Livewire::test(ListPaymentOrders::class)
            ->callAction(TestAction::make('reject')->table($b), ['reason' => 'The payment was refunded.'])->assertHasNoActionErrors();
        $this->assertSame(PaymentOrder::STATUS_REJECTED, $b->fresh()->status);
        $this->assertSame(0, (int) $other->fresh()->tokens);

        Livewire::test(ListTokenLedger::class)->assertSuccessful()->assertSee($buyer->username);
    }

    public function test_payment_health_page_shows_providers_and_methods(): void
    {
        config(['payments.card.enabled' => true, 'payments.gateways.paygate.wallet' => '0x' . str_repeat('a', 40)]);
        \Illuminate\Support\Facades\Http::fake(['*' => \Illuminate\Support\Facades\Http::response(['providers' => [
            ['id' => 'applepay', 'provider_name' => 'Apple Pay', 'status' => 'active', 'minimum_currency' => 'USD', 'minimum_amount' => 10],
        ]])]);
        \App\Models\PaymentHealth::note('paygate', true, 120);
        \App\Models\PaymentHealth::note('card2crypto', false, 5000, 'wallet: timed out?address=0xabc&callback=secret');

        $this->get('/' . config('genjutsu.admin_path') . '/payment-health')->assertOk()
            ->assertSee('PayGate.to')->assertSee('Card2Crypto')->assertSee('NOWPayments')
            ->assertSee('Working')->assertSee('Not set up')->assertSee('Apple Pay')->assertSee('own page')
            ->assertDontSee('callback=secret');
    }

    public function test_store_packages_are_created_and_edited(): void
    {
        Livewire::test(CreateTokenPackage::class)
            ->fillForm(['name' => 'Big Pack', 'tokens' => 50000, 'price_cents' => 3000, 'is_active' => true])
            ->call('create')->assertHasNoFormErrors();
        $p = TokenPackage::where('name', 'Big Pack')->firstOrFail();
        Livewire::test(EditTokenPackage::class, ['record' => $p->getRouteKey()])
            ->fillForm(['tokens' => 55000])->call('save')->assertHasNoFormErrors();
        $this->assertSame(55000, (int) $p->fresh()->tokens);
        Livewire::test(ListTokenPackages::class)->assertCanSeeTableRecords([$p]);
    }

    public function test_news_posts_are_written_and_edited(): void
    {
        Livewire::test(CreateNewsPost::class)
            ->fillForm(['title' => 'Server maintenance', 'summary' => 'Short break.', 'body' => 'We will be back soon.', 'server' => 'all', 'published_at' => now()])
            ->call('create')->assertHasNoFormErrors();
        $post = NewsPost::where('title', 'Server maintenance')->firstOrFail();
        Livewire::test(EditNewsPost::class, ['record' => $post->getRouteKey()])
            ->fillForm(['title' => 'Server maintenance done'])->call('save')->assertHasNoFormErrors();
        $this->assertSame('Server maintenance done', $post->fresh()->title);
        Livewire::test(ListNewsPosts::class)->assertCanSeeTableRecords([$post->fresh()]);
        Livewire::test(ListActivityPosts::class)->assertSuccessful();
    }

    public function test_events_keep_their_gameplay_settings_when_edited(): void
    {
        Livewire::test(CreateGameEvent::class)
            ->fillForm(['key' => 'double_gold', 'name' => 'Double Gold', 'recurrence' => 'weekly', 'rule.days' => [6], 'enabled' => true])
            ->call('create')->assertHasNoFormErrors();
        $this->assertTrue(GameEvent::where('key', 'double_gold')->exists());

        $event = GameEvent::create(['key' => 'offer.merchant', 'name' => 'Mysterious Merchant', 'recurrence' => 'weekly', 'rule' => ['days' => [5]],
            'params' => ['button' => 'MysteriousMerchant_icon', 'panel' => 'limited_package_store_2018', 'popup' => true,
                'cls' => 'ninjasaga.linkage.LimitSkill2018', 'tip' => 'Merchant', 'level' => 10, 'multiplier' => 3], 'enabled' => true]);
        Livewire::test(EditGameEvent::class, ['record' => $event->getRouteKey()])
            ->fillForm(['name' => 'The Merchant'])->call('save')->assertHasNoFormErrors();
        $params = $event->fresh()->params;
        $this->assertSame('The Merchant', $event->fresh()->name);
        $this->assertSame(3, $params['multiplier']);          // not in the form: kept
        $this->assertSame('ninjasaga.linkage.LimitSkill2018', $params['cls']);
        Livewire::test(ListGameEvents::class)->assertCanSeeTableRecords([$event->fresh()]);
    }

    public function test_gift_codes_are_made_one_by_one_and_in_batches(): void
    {
        $form = ['name' => 'Discord giveaway', 'code1' => 'abcd2345', 'code2' => 'EFGH6789JKMN2345', 'min_level' => 1, 'enabled' => true];
        Livewire::test(CreateGiftCode::class)->fillForm($form + ['rewards' => ['gold_5000', 'set1286|set1287']])
            ->call('create')->assertHasNoFormErrors();
        $code = GiftCode::firstOrFail();
        $this->assertSame('ABCD2345', $code->code1);
        $this->assertSame(['gold_5000', 'set1286|set1287'], $code->rewards);
        Livewire::test(CreateGiftCode::class)->fillForm(['code1' => 'ZZZZ2345', 'rewards' => ['nothing99']] + $form)
            ->call('create')->assertHasFormErrors(['rewards']);

        Livewire::test(ListGiftCodes::class)
            ->callAction('batch', data: ['name' => 'Stream', 'count' => 5, 'rewards' => ['token_10'], 'min_level' => 1])
            ->assertHasNoActionErrors();
        $batch = GiftCode::where('name', 'Stream')->get();
        $this->assertCount(5, $batch);
        $this->assertSame(5, $batch->pluck('code2')->unique()->count());
        $this->assertSame(1, (int) $batch->first()->max_uses);
        Livewire::test(ListGiftCodes::class)->assertCanSeeTableRecords($batch);
    }
    public function test_users_list_flags_accounts_from_the_same_network(): void
    {
        $alts = collect(range(1, 3))->map(fn ($i) => User::factory()->create(['username' => "AltFarm$i"]))
            ->each(fn ($u) => $u->forceFill(['registration_ip' => '203.0.113.7'])->save());
        $solo = User::factory()->create(['username' => 'SoloNinja']);
        $solo->forceFill(['registration_ip' => '198.51.100.9'])->save();

        Livewire::test(ListUsers::class)
            ->filterTable('shared_network', true)
            ->assertCanSeeTableRecords($alts)
            ->assertCanNotSeeTableRecords([$solo])
            ->assertSee('+2');
    }

    public function test_item_catalog_lists_ported_items_with_their_reward_ids(): void
    {
        $rows = ItemCatalog::rows();
        $ported = collect($rows)->where('source', 'ns');
        $this->assertNotEmpty($ported, 'Ninja Sage items are in the catalog');
        $set = $ported->firstWhere('kind', 'body_sets_boy');
        $this->assertMatchesRegularExpression('/^set2\d{4}$/', $set['id']);

        Livewire::test(ItemCatalog::class)
            ->assertOk()
            ->searchTable($set['name'])
            ->assertSee($set['id'])
            ->filterTable('source', 'ns')
            ->assertSee('Ninja Sage');
        $this->get('/admin/item-catalog')->assertOk();
    }

    public function test_chat_log_removes_messages_and_mutes_senders(): void
    {
        \Illuminate\Support\Facades\Http::fake(['127.0.0.1:3000/*' => \Illuminate\Support\Facades\Http::response(['ok' => true])]);
        $player = User::factory()->create(['username' => 'chatter']);
        $c = $this->character($player, 'Chatter');
        $ids = \App\Game\Chat\Chat::log([
            ['channel' => 'global', 'from' => $c->id, 'text' => 'hello world'],
            ['channel' => 'pm', 'from' => $c->id, 'to' => $c->id, 'text' => 'secret'],
        ]);
        $this->assertCount(2, array_filter($ids));
        $msg = ChatMessage::findOrFail($ids[0]);

        Livewire::test(ListChatMessages::class)->assertCanSeeTableRecords(ChatMessage::all())
            ->filterTable('channel', 'pm')->assertCanSeeTableRecords([ChatMessage::find($ids[1])])->assertCanNotSeeTableRecords([$msg]);
        Livewire::test(ListChatMessages::class)->callAction(TestAction::make('remove')->table($msg))->assertHasNoActionErrors();
        $this->assertNotNull($msg->fresh()->deleted_at);
        $this->assertSame([], array_filter(\App\Game\Chat\Chat::history('global'), fn ($m) => $m['id'] === $msg->id));

        Livewire::test(ListChatMessages::class)->callAction(TestAction::make('mute')->table(ChatMessage::find($ids[1])), data: ['hours' => 24, 'reason' => 'spam'])
            ->assertHasNoActionErrors();
        $this->assertTrue($player->fresh()->isChatMuted());
        \Illuminate\Support\Facades\Http::assertSent(fn ($r) => str_contains($r->url(), '/internal/chat/delete'));
        \Illuminate\Support\Facades\Http::assertSent(fn ($r) => str_contains($r->url(), '/internal/chat/refresh'));

        Livewire::test(ListUsers::class)->callAction(TestAction::make('chatUnmute')->table($player))->assertHasNoActionErrors();
        $this->assertFalse($player->fresh()->isChatMuted());
    }
}
