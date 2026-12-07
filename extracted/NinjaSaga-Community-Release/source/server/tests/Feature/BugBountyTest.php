<?php

namespace Tests\Feature;

use App\Filament\Resources\BugBounties\BugBountyResource;
use App\Filament\Resources\BugBounties\Pages\CreateBugBounty;
use App\Filament\Resources\BugBounties\Pages\EditBugBounty;
use App\Filament\Resources\BugBounties\Pages\ListBugBounties;
use App\Models\BugBounty;
use App\Models\CharacterMail;
use App\Models\DiscordLink;
use App\Models\User;
use App\Support\BugBounties;
use Filament\Actions\Testing\TestAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request as HttpRequest;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Bug Bounty: a confirmed report pays once (Tokens, ledger, a mail on the strongest ninja, a Discord
 * DM), staff record and pay it in the admin, and the website's Bug Hunters list.
 */
class BugBountyTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        Mail::fake();
        // the bot is set up so the DM is tried; Discord itself is faked
        config(['social.discord' => [
            'news_webhook' => null, 'app_id' => '800000000000000001', 'public_key' => null, 'bot_token' => 'bot-token',
            'client_secret' => 'client-secret', 'guild_id' => '900000000000000001', 'linked_role' => null, 'emblem_role' => null,
            'link_reward' => null, 'daily_reward' => null, 'dm' => true,
        ]]);
        Http::fake(['discord.com/*' => Http::response(['id' => '710000000000000001'])]);
        Http::preventStrayRequests();
    }

    private function player(string $name, int $level = 20): User
    {
        $user = User::factory()->create(['username' => 'acct' . strtolower($name), 'email' => strtolower($name) . '@mail.test']);
        $this->character($user, $name, ['level' => $level]);

        return $user;
    }

    private function bounty(User $user, array $attrs = []): BugBounty
    {
        return BugBounty::create($attrs + ['user_id' => $user->id, 'title' => 'Pet skips its turn', 'severity' => 'major', 'tokens' => 8000]);
    }

    private function admin(string $role = User::ROLE_ADMIN): User
    {
        $admin = User::factory()->create();
        $admin->forceFill(['role' => $role])->save();
        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));

        return $admin;
    }

    public function test_the_rewards_follow_the_severity_within_the_range(): void
    {
        $this->assertSame(['minor' => 3000, 'medium' => 5000, 'major' => 8000, 'critical' => 10000], BugBounties::rewards());
        $this->assertSame([3000, 10000], BugBounties::range());
        $this->assertTrue(BugBounties::validTokens(3000));
        $this->assertTrue(BugBounties::validTokens('10000'));
        $this->assertFalse(BugBounties::validTokens(2999));
        $this->assertFalse(BugBounties::validTokens(10001));
        $this->assertFalse(BugBounties::validTokens('5000.5'));
        $this->assertFalse(BugBounties::validTokens(5000.0));

        config(['bounty.severities.critical' => 50000]);   // a config value out of the range is kept inside it
        $this->assertSame(10000, BugBounties::tokensFor('critical'));
    }

    public function test_a_bounty_pays_once(): void
    {
        $user = $this->player('Aiko', 20);
        $strong = $this->character($user, 'AikoMain', ['level' => 45]);
        DiscordLink::create(['user_id' => $user->id, 'discord_id' => '111111111111111111', 'discord_name' => 'aiko_dc', 'linked_at' => now()]);
        $b = $this->bounty($user);

        $this->assertTrue(BugBounties::pay($b, 7));
        $this->assertFalse(BugBounties::pay($b, 7));      // a double click
        $this->assertFalse(BugBounties::pay($b->id, 8));  // a second staff member at the same time

        $this->assertSame(8000, (int) $user->fresh()->tokens);
        $ledger = DB::table('token_ledger')->where('user_id', $user->id)->get();
        $this->assertCount(1, $ledger);
        $this->assertSame([8000, 8000, 'game:reward.bug_report', 'bounty #' . $b->id . ': Pet skips its turn'],
            [(int) $ledger[0]->delta, (int) $ledger[0]->balance_after, $ledger[0]->reason, $ledger[0]->note]);
        $b->refresh();
        $this->assertSame(['paid', 7], [$b->state, $b->paid_by]);
        $this->assertNotNull($b->paid_at);

        $mail = CharacterMail::where('character_id', $strong->id)->sole();
        $this->assertSame('Thank you for your bug report!', $mail->title);
        $this->assertStringContainsString('8,000 Tokens', $mail->body);
        $this->assertStringContainsString('Pet skips its turn', $mail->body);
        $this->assertNull($mail->rewards);
        $this->assertSame(1, CharacterMail::count());

        // one Discord DM, after the payment was saved
        Http::assertSent(fn (HttpRequest $r) => str_contains($r->url(), '/channels/710000000000000001/messages') && str_contains((string) $r['content'], '8,000 Tokens'));
        Http::assertSentCount(2);   // the DM channel and the message
    }

    public function test_a_bounty_outside_the_range_or_of_a_removed_account_is_not_paid(): void
    {
        $user = $this->player('Bren');
        foreach ([2999, 10001] as $tokens) {
            $b = $this->bounty($user, ['severity' => 'minor', 'tokens' => $tokens]);
            try {
                BugBounties::pay($b);
                $this->fail('paid ' . $tokens);
            } catch (\RuntimeException $e) {
                $this->assertStringContainsString('between 3,000 and 10,000 Tokens', $e->getMessage());
            }
            $this->assertSame('pending', $b->fresh()->state);
        }
        $gone = $this->bounty($user, ['user_id' => 999999]);
        $this->expectException(\RuntimeException::class);
        try {
            BugBounties::pay($gone);
        } finally {
            $this->assertSame('pending', $gone->fresh()->state);
            $this->assertSame(0, (int) $user->fresh()->tokens);
            $this->assertSame(0, DB::table('token_ledger')->count());
            $this->assertSame(0, CharacterMail::count());
            Http::assertNothingSent();
        }
    }

    public function test_staff_record_and_pay_a_bounty_in_the_admin(): void
    {
        $user = $this->player('Kumo', 30);
        DiscordLink::create(['user_id' => $user->id, 'discord_id' => '222222222222222222', 'discord_name' => 'kumo_dc', 'linked_at' => now()]);

        // the player search finds the account by account, ninja and Discord name
        foreach (['acctkum', 'Kum', 'kumo_d'] as $search) {
            $this->assertArrayHasKey($user->id, BugBounties::searchPlayers($search), $search);
        }
        $this->assertStringContainsString('Discord: kumo_dc', BugBounties::searchPlayers('Kumo')[$user->id]);

        $mod = $this->admin(User::ROLE_MODERATOR);
        $this->get(BugBountyResource::getUrl('index'))->assertOk()->assertSee('Bug bounties');
        $this->get(BugBountyResource::getUrl('create'))->assertOk()->assertSee('Never describe how an exploit works.');
        Livewire::test(CreateBugBounty::class)
            ->fillForm(['user_id' => $user->id])
            ->assertSchemaStateSet(['discord_name' => 'kumo_dc'])
            ->fillForm(['severity' => 'major'])
            ->assertSchemaStateSet(['tokens' => 8000])
            ->fillForm(['title' => 'Sensor quiz gives its reward twice', 'source' => 'Ticket #12', 'tokens' => 12000])
            ->call('create')
            ->assertHasFormErrors(['tokens']);
        Livewire::test(CreateBugBounty::class)
            ->fillForm(['user_id' => $user->id, 'severity' => 'medium', 'title' => 'The quiz reward comes twice — on a reload', 'tokens' => 5000])
            ->call('create')
            ->assertHasFormErrors(['title']);
        Livewire::test(CreateBugBounty::class)
            ->fillForm(['user_id' => $user->id])
            ->fillForm(['severity' => 'major', 'title' => 'Sensor quiz gives its reward twice', 'source' => 'Ticket #12', 'tokens' => 9000])
            ->call('create')
            ->assertHasNoFormErrors();
        $b = BugBounty::sole();
        $this->assertSame([9000, 'pending', $mod->id, 'Ticket #12', 'kumo_dc'], [$b->tokens, $b->state, $b->created_by, $b->source, $b->discord_name]);

        // moderators record bounties, admins pay them
        Livewire::test(ListBugBounties::class)->assertCanSeeTableRecords([$b])->assertActionHidden(TestAction::make('pay')->table($b));
        $admin = $this->admin();
        Livewire::test(ListBugBounties::class)
            ->callAction(TestAction::make('pay')->table($b))
            ->assertHasNoActionErrors();
        $this->assertSame(9000, (int) $user->fresh()->tokens);
        $this->assertSame(['paid', $admin->id], [$b->fresh()->state, $b->fresh()->paid_by]);

        // paid: no second payment, no changes, no removal
        Livewire::test(ListBugBounties::class)
            ->assertActionHidden(TestAction::make('pay')->table($b->fresh()))
            ->assertActionHidden(TestAction::make('edit')->table($b->fresh()))
            ->assertActionHidden(TestAction::make('delete')->table($b->fresh()))
            ->filterTable('state', 'pending')->assertCanNotSeeTableRecords([$b])
            ->resetTableFilters()->filterTable('state', 'paid')->assertCanSeeTableRecords([$b]);
        $this->get(BugBountyResource::getUrl('edit', ['record' => $b]))->assertForbidden();
        $this->assertFalse($b->fresh()->delete());
        $this->assertSame(9000, (int) $user->fresh()->tokens);
        $this->assertSame(1, DB::table('token_ledger')->where('user_id', $user->id)->count());

        // a pending one can be removed by an admin
        $wrong = BugBounty::create(['user_id' => $user->id, 'title' => 'Not a bug after all', 'severity' => 'minor', 'tokens' => 3000]);
        Livewire::test(ListBugBounties::class)->callAction(TestAction::make('delete')->table($wrong))->assertHasNoActionErrors();
        $this->assertNull(BugBounty::find($wrong->id));
        $this->assertSame(1, BugBounty::count());
    }

    public function test_a_pending_bounty_is_edited_and_paid_from_its_page(): void
    {
        $user = $this->player('Kaito');
        $b = $this->bounty($user, ['severity' => 'minor', 'tokens' => 3000]);
        $this->admin();
        $this->get(BugBountyResource::getUrl('edit', ['record' => $b]))->assertOk()->assertSee('Pay now');

        Livewire::test(EditBugBounty::class, ['record' => $b->getRouteKey()])
            ->fillForm(['severity' => 'critical'])
            ->assertSchemaStateSet(['tokens' => 10000])
            ->call('save')
            ->assertHasNoFormErrors();
        $this->assertSame(['critical', 10000], [$b->fresh()->severity, $b->fresh()->tokens]);

        Livewire::test(EditBugBounty::class, ['record' => $b->getRouteKey()])
            ->callAction('pay')
            ->assertHasNoActionErrors()
            ->assertRedirect();
        $this->assertSame(10000, (int) $user->fresh()->tokens);
    }

    public function test_the_bug_bounty_page_lists_the_paid_bounties(): void
    {
        $user = $this->player('Aiko');
        $this->bounty($user, ['title' => 'Store shows a wrong price', 'severity' => 'medium', 'tokens' => 5000]);
        $older = $this->bounty($user, ['title' => 'Pet turn freezes the battle']);
        $this->bounty($user, ['title' => 'Secret exploit we keep private']);
        BugBounties::pay($older);
        $this->travel(1)->hours();
        BugBounties::pay(BugBounty::where('title', 'Store shows a wrong price')->sole());

        $html = $this->get('/bug-bounty')->assertOk()
            ->assertSee('Bug Hunters')->assertSee('#bug-reports')->assertSee('Bug report')
            ->assertSee('3,000 Tokens')->assertSee('10,000 Tokens')
            ->assertSeeInOrder(['Store shows a wrong price', '5,000', 'Pet turn freezes the battle', '8,000'])
            ->assertSee('Aiko')
            ->assertDontSee('Secret exploit we keep private')
            ->assertDontSee('acctaiko')   // never the account name
            ->getContent();
        $this->assertSame(1, preg_match('/<main\b.*?<\/main>/s', $html, $main));
        $this->assertDoesNotMatchRegularExpression('/\x{2014}|\x{2013}|--/u', strip_tags($main[0]));   // no dash sentences

        $this->assertSame(url('/bug-bounty'), route('site.bounty'));
        $this->get('/')->assertOk()->assertSee(route('site.bounty'));   // the footer links it
        $this->get('/sitemap.xml')->assertOk()->assertSee('<loc>' . route('site.bounty') . '</loc>', false);
    }
}
