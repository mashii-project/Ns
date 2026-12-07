<?php

namespace Tests\Feature;

use App\Filament\Resources\FreeTokenGrants\Pages\ListFreeTokenGrants;
use App\Filament\Resources\Users\Pages\ListUsers;
use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Services\CharacterDAO;
use App\Game\Services\SpecialRewardService;
use App\Game\Services\SystemService;
use App\Game\Support\ClientHash;
use App\Game\Support\GameDb;
use App\Game\Ui\Panels;
use App\Models\Character;
use App\Models\CharacterMail;
use App\Models\FreeTokenGrant;
use App\Models\GameSession;
use App\Models\User;
use App\Support\FreeTokens;
use Filament\Actions\Testing\TestAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Around Free Tokens: the hourly job, staff giving and taking back, the welcome gift with the trial,
 * the game's token figures, the Market Bank, and the website showing the balance.
 */
class FreeTokensAdminTest extends TestCase
{
    use RefreshDatabase;

    private function player(int $tokens = 0, int $level = 20): array
    {
        $user = User::factory()->create(['account_type' => User::TYPE_FREE]);
        $user->forceFill(['tokens' => $tokens])->save();
        $c = $this->character($user, 'Ft' . random_int(10000, 99999), ['level' => $level, 'gold' => 1000]);

        return [$user, $c];
    }

    private function ctx(User $user, ?Character $c, array|\Closure $args, string $target): Context
    {
        $session = GameSession::open($user, '10.0.0.5');
        $ctx = new Context($target, $args instanceof \Closure ? $args((string) $session->session_key) : $args, '10.0.0.5');
        $ctx->session = $session;
        $ctx->user = $user;
        $ctx->character = $c;

        return $ctx;
    }

    private function admin(string $role = User::ROLE_ADMIN): User
    {
        $admin = User::factory()->create();
        $admin->forceFill(['role' => $role])->save();
        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));

        return $admin;
    }

    public function test_the_job_ends_grants_and_warns_once(): void
    {
        [$user, $c] = $this->player();
        $soon = FreeTokens::grant($user->id, 300, now()->addDays(2), 'admin');
        $short = FreeTokens::grant($user->id, 100, now()->addHours(3), 'admin');

        $this->travel(28)->hours();   // $short is over, $soon ends within a day
        $this->artisan('freetokens:expire')->expectsOutput('1 grant(s) ended, 1 ending soon mail(s) sent.')->assertSuccessful();
        $this->assertSame('expired', DB::table('free_token_grants')->where('id', $short)->value('closed_as'));
        $this->assertNotNull(DB::table('free_token_grants')->where('id', $soon)->value('warned_at'));
        $this->assertSame(1, CharacterMail::where('character_id', $c->id)->where('title', 'Your Free Tokens end soon')->count());

        $this->artisan('freetokens:expire')->expectsOutput('0 grant(s) ended, 0 ending soon mail(s) sent.')->assertSuccessful();
        $this->assertSame(1, CharacterMail::where('character_id', $c->id)->count());
        $this->assertNotNull(\App\Automation\Modules::get('free_tokens'));
    }

    public function test_staff_give_tokens_that_never_end(): void
    {
        [$user] = $this->player(0, 10);
        $strong = $this->character($user, 'Strongest', ['level' => 40]);
        $admin = $this->admin();

        Livewire::test(ListUsers::class)
            ->callAction(TestAction::make('giveTokens')->table($user), ['amount' => 1500, 'reason' => 'Bug report reward', 'note' => 'stream prize', 'mail' => true])
            ->assertHasNoActionErrors();

        $this->assertSame(1500, (int) $user->fresh()->tokens);
        $this->assertSame(0, FreeTokens::balance($user->id));
        $row = DB::table('token_ledger')->where('user_id', $user->id)->orderByDesc('id')->first();
        $this->assertSame(1500, (int) $row->delta);
        $this->assertStringContainsString('admin.gift:' . $admin->id, $row->note);
        $this->assertStringContainsString('stream prize', $row->note);
        $mail = CharacterMail::where('character_id', $strong->id)->firstOrFail();
        $this->assertSame('You got 1,500 Tokens', $mail->title);
        $this->assertStringContainsString('Bug report reward', $mail->body);

        // no mail when asked not to
        Livewire::test(ListUsers::class)
            ->callAction(TestAction::make('giveTokens')->table($user), ['amount' => 10, 'mail' => false])
            ->assertHasNoActionErrors();
        $this->assertSame(1510, (int) $user->fresh()->tokens);
        $this->assertSame(1, CharacterMail::where('character_id', $strong->id)->count());

        // the rule for changing tokens: an admin cannot give to another admin, a moderator cannot give at all
        $other = User::factory()->create();
        $other->forceFill(['role' => User::ROLE_ADMIN])->save();
        Livewire::test(ListUsers::class)->assertActionHidden(TestAction::make('giveTokens')->table($other));
        $this->admin(User::ROLE_MODERATOR);
        Livewire::test(ListUsers::class)->assertActionHidden(TestAction::make('giveTokens')->table($user));
    }

    public function test_staff_take_back_what_is_left(): void
    {
        [$user] = $this->player();
        $live = FreeTokens::grant($user->id, 800, now()->addDays(5), 'admin');
        $gone = FreeTokens::grant($user->id, 50, now()->addDays(5), 'giveaway', '3');
        FreeTokens::revoke($gone);
        $admin = $this->admin();

        Livewire::test(ListFreeTokenGrants::class)
            ->assertCanSeeTableRecords(FreeTokenGrant::all())
            ->filterTable('state', 'revoked')->assertCanSeeTableRecords([FreeTokenGrant::find($gone)])->assertCanNotSeeTableRecords([FreeTokenGrant::find($live)])
            ->resetTableFilters()
            ->assertActionHidden(TestAction::make('takeBack')->table(FreeTokenGrant::find($gone)))
            ->callAction(TestAction::make('takeBack')->table(FreeTokenGrant::find($live)));

        $g = FreeTokenGrant::find($live);
        $this->assertSame(['revoked', 800, 'revoked'], [$g->closed_as, $g->closed_left, $g->state()]);
        $this->assertSame(0, FreeTokens::balance($user->id));
        $this->assertSame('revoked:' . $admin->id, DB::table('free_token_ledger')->where('user_id', $user->id)->orderByDesc('id')->value('reason'));
    }

    public function test_the_trial_popup_offers_and_the_claim_gives_the_welcome_gift_once(): void
    {
        [$user, $c] = $this->player();
        $dao = new CharacterDAO();

        $extra = $dao->getExtraData($this->ctx($user, $c, ['k'], 'CharacterDAO.getExtraData'))['result'];
        // the trial popup no longer names Free Tokens and there is no Free Token bar
        $this->assertSame(1, $extra['claim_fowte']);
        $this->assertArrayNotHasKey('free_token_gift', $extra);
        $this->assertArrayNotHasKey('free_token', $extra);

        $claim = fn () => (new SpecialRewardService())->claimTrialEmblem($this->ctx($user->fresh(), $c, fn (string $key) => [$key, 1, ClientHash::make($key, '1')], 'SpecialReward.claimTrialEmblem'));
        $this->assertSame(['status' => 1], $claim());
        $this->assertSame(2500, (int) $user->fresh()->tokens);   // real tokens since 2026-11-22
        $this->assertSame(1, CharacterMail::where('character_id', $c->id)->where('title', 'Your welcome gift: 2,500 Tokens')->count());

        $extra = $dao->getExtraData($this->ctx($user->fresh(), $c, ['k'], 'CharacterDAO.getExtraData'))['result'];
        $this->assertArrayNotHasKey('free_token', $extra);
        $this->assertSame(2500, $extra['totalToken']);
        $this->assertArrayNotHasKey('free_token_gift', $extra);

        try {
            $claim();
        } catch (GameError) {
        }
        $this->assertSame(2500, (int) $user->fresh()->tokens);   // once
    }

    public function test_the_login_reply_counts_free_tokens_and_stays_signed(): void
    {
        [$user] = $this->player(400);
        FreeTokens::grant($user->id, 250, now()->addDays(3), 'admin');
        $session = GameSession::open($user, '10.0.0.5');

        $reply = SystemService::accountReply($user, $session);
        [$id, $type, $tokens, $key] = $reply['result'];
        $this->assertSame(650, $tokens);
        $this->assertSame(ClientHash::make($key, $id . '|' . $type . '|' . $tokens), $reply['signature']);
    }

    public function test_game_replies_with_update_inventory_carry_the_free_token_bar(): void
    {
        [$user, $c] = $this->player();
        FreeTokens::grant($user->id, 900, now()->addDays(3), 'admin');
        $session = GameSession::open($user, '10.0.0.5');
        $session->forceFill(['character_id' => $c->id])->save();

        // a real route through the gateway; the service behind it only answers with a balance change
        app()->instance(\App\Game\Services\MiscService::class, new class {
            public function reviveBattleCharacter(Context $ctx): array
            {
                return ['status' => 1, 'update_inventory' => ['gold' => 1]];
            }
        });
        $msg = new \SabreAMF_Message();
        $msg->addBody(['target' => 'CharacterService.reviveBattleCharacter', 'response' => '/1', 'data' => [$session->session_key]]);
        $out = new \SabreAMF_OutputStream();
        $msg->serialize($out);

        $raw = $this->call('POST', '/amf', [], [], [], ['CONTENT_TYPE' => 'application/x-amf'], $out->getRawData())->assertOk()->getContent();
        $reply = new \SabreAMF_Message();
        $reply->deserialize(new \SabreAMF_InputStream($raw));
        $data = json_decode(json_encode($reply->getBodies()[0]['data']), true);

        $this->assertSame(1, $data['update_inventory']['gold']);
        $this->assertSame(900, $data['update_inventory']['free_token']);
        $this->assertSame(FreeTokens::date(FreeTokens::summary($user->id)['ends']), $data['update_inventory']['free_token_date']);
    }

    public function test_a_purchase_reply_without_update_inventory_still_carries_the_free_tokens(): void
    {
        [$user, $c] = $this->player(400);
        FreeTokens::grant($user->id, 900, now()->addDays(3), 'admin');
        $session = GameSession::open($user, '10.0.0.5');
        $session->forceFill(['character_id' => $c->id])->save();
        FreeTokens::$changed = [];   // as a new request starts

        // the 3.3 shops answer like this: the client takes the price off its own token figure
        app()->instance(\App\Game\Services\MiscService::class, new class {
            public static bool $buy = true;

            public function reviveBattleCharacter(Context $ctx): array
            {
                if (self::$buy) {
                    FreeTokens::take((int) $ctx->user()->id, 200, 'shop.wpn1');
                }

                return ['status' => 1];
            }
        });
        $ask = function () use ($session): array {
            $msg = new \SabreAMF_Message();
            $msg->addBody(['target' => 'CharacterService.reviveBattleCharacter', 'response' => '/1', 'data' => [$session->session_key]]);
            $out = new \SabreAMF_OutputStream();
            $msg->serialize($out);
            $raw = $this->call('POST', '/amf', [], [], [], ['CONTENT_TYPE' => 'application/x-amf'], $out->getRawData())->assertOk()->getContent();
            $reply = new \SabreAMF_Message();
            $reply->deserialize(new \SabreAMF_InputStream($raw));

            return json_decode(json_encode($reply->getBodies()[0]['data']), true);
        };

        $data = $ask();
        $this->assertSame(700, $data['free_token_now']['free_token']);
        $this->assertArrayHasKey('free_token_date', $data['free_token_now']);

        // a reply of a request that did not touch them stays as the service wrote it
        app(\App\Game\Services\MiscService::class)::$buy = false;
        $this->assertSame(['status' => 1], $ask());
    }

    public function test_the_market_bank_refuses_free_tokens(): void
    {
        [$user, $c] = $this->player(100, 30);
        FreeTokens::grant($user->id, 5000, now()->addDays(3), 'admin');
        $bank = fn (int $n) => GameDb::transaction(fn () => Panels::get('trade', $c->fresh(), $user->fresh())->act('tocoin', (string) $n));

        try {
            $bank(500);
            $this->fail('the Bank took Free Tokens');
        } catch (GameError $e) {
            $this->assertSame('You do not have that many.', $e->getMessage());
        }
        $bank(100);
        $this->assertSame([5000, 0, 100], [FreeTokens::balance($user->id), (int) $user->fresh()->tokens, \App\Game\Support\MarketCoins::balance($user->id)]);
    }

    public function test_the_store_and_settings_show_the_balance(): void
    {
        [$user] = $this->player(70);
        FreeTokens::grant($user->id, 1234, now()->addDays(3), 'admin');
        $this->actingAs($user);

        foreach ([route('site.store'), route('site.settings')] as $page) {
            $this->get($page)->assertOk()->assertSee('Free Tokens')->assertSee('1,234')->assertSee('used before tokens.')->assertSee('UTC');
        }

        config(['genjutsu.free_tokens.enabled' => false]);
        [$none] = $this->player();
        $this->actingAs($none)->get(route('site.settings'))->assertOk()->assertDontSee('Free Tokens');
    }
}
