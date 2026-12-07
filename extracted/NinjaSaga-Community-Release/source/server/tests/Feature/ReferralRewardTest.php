<?php

namespace Tests\Feature;

use App\Filament\Resources\ReferralRewards\Pages\ListReferralRewards;
use App\Game\Services\InviteService;
use App\Game\Support\GameDb;
use App\Game\Support\State;
use App\Models\Character;
use App\Models\CharacterMail;
use App\Models\CheatSignal;
use App\Models\ReferralReward;
use App\Models\User;
use App\Support\Referrals;
use Filament\Actions\Testing\TestAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Invite friends (App\Support\Referrals::payOut): a friend whose ninja reaches level 20 waits 24
 * hours, then the fair-play check pays both accounts once, sends the invite to staff or gives nothing.
 */
class ReferralRewardTest extends TestCase
{
    use RefreshDatabase;

    private User $inviter;

    private Character $inviterChar;

    protected function setUp(): void
    {
        parent::setUp();
        config(['genjutsu.referral' => ['required_level' => 20, 'reward_tokens' => 2500, 'hold_hours' => 24,
            'monthly_auto_limit' => 10, 'kunai' => 1, 'commission_percent' => 5]]);
        $this->inviter = User::factory()->create(['username' => 'Sensei', 'tokens' => 100]);
        $this->inviter->forceFill(['registration_ip' => '10.0.0.1'])->save();
        $this->inviterChar = $this->character($this->inviter, 'SenseiNinja', ['level' => 50]);
    }

    /** A verified player the inviter invited, with a ninja at $level. */
    private function friend(string $name, int $level = 20, string $ip = '10.0.0.2'): User
    {
        $u = User::factory()->create(['username' => $name, 'tokens' => 0]);
        $u->forceFill(['referred_by' => $this->inviter->id, 'registration_ip' => $ip])->save();
        $this->character($u, $name . 'Nin', ['level' => $level]);

        return $u;
    }

    /** Rows written now, checked after the 24-hour hold; returns the rewards paid by that check. */
    private function checkAfterHold(): int
    {
        Referrals::payOut();
        $this->travel(25)->hours();

        return Referrals::payOut();
    }

    private function row(User $friend): ReferralReward
    {
        return ReferralReward::where('invitee_id', $friend->id)->sole();
    }

    private function ledgerLines(User $u, string $reason): int
    {
        return DB::table('token_ledger')->where('user_id', $u->id)->where('reason', 'game:' . $reason)->count();
    }

    private function kunai(): int
    {
        return (int) State::userGet($this->inviter->id, InviteService::KUNAI, 0);
    }

    public function test_both_accounts_get_the_tokens_once_after_the_hold(): void
    {
        Mail::fake();
        $this->get('/register?ref=' . $this->inviter->referralCode())->assertOk()
            ->assertSee('Sensei')->assertSeeText('When your ninja reaches level 20, you both get 2,500 Tokens.');
        $this->withServerVariables(['REMOTE_ADDR' => '10.0.0.2'])->post('/register', [
            'username' => 'NewKid', 'email' => 'kid@example.com', 'password' => 'Ramen12345', 'password_confirmation' => 'Ramen12345', 'terms' => '1',
        ])->assertRedirect(route('site.verify.notice'));
        $kid = User::where('username', 'NewKid')->firstOrFail();
        $this->assertSame($this->inviter->id, (int) $kid->referred_by);
        $kid->forceFill(['email_verified_at' => now()])->save();
        $kidChar = $this->character($kid, 'KidNinja', ['level' => 10]);

        $this->assertSame(0, Referrals::payOut());
        $this->assertSame(0, ReferralReward::count(), 'nothing below level 20');

        // level 20: a pending row first, nothing paid during the hold
        $kidChar->forceFill(['level' => 20])->save();
        $this->assertSame(0, Referrals::payOut());
        $row = $this->row($kid);
        $this->assertSame([ReferralReward::PENDING, $this->inviter->id], [$row->state, (int) $row->inviter_id]);
        $this->assertEqualsWithDelta(now()->addHours(24)->getTimestamp(), $row->due_at->getTimestamp(), 5);
        $this->travel(23)->hours();
        $this->assertSame(0, Referrals::payOut(), 'still in the 24-hour hold');
        $this->assertSame([100, 0], [(int) $this->inviter->fresh()->tokens, (int) $kid->fresh()->tokens]);

        // after the hold: both paid, and a second run pays nobody again
        $this->travel(2)->hours();
        $this->assertSame(1, Referrals::payOut());
        $this->assertSame(0, Referrals::payOut());
        $this->assertSame([2600, 2500], [(int) $this->inviter->fresh()->tokens, (int) $kid->fresh()->tokens]);
        $this->assertSame([1, 1], [$this->ledgerLines($this->inviter, Referrals::INVITER), $this->ledgerLines($kid, Referrals::INVITEE)]);
        $this->assertSame(ReferralReward::PAID, $row->fresh()->state);
        $this->assertNotNull($row->fresh()->paid_at);
        $this->assertNotNull($kid->fresh()->referral_rewarded_at);
        $this->assertSame(1, $this->kunai(), 'one Friendship Kunai for the Invite Friends shop');

        // a notice to each strongest ninja, without attachments
        $notice = CharacterMail::where('character_id', $this->inviterChar->id)->sole();
        $this->assertSame('Invite reward', $notice->title);
        $this->assertEmpty($notice->rewards);
        $this->assertStringContainsString('2,500 Tokens', $notice->body);
        $gift = CharacterMail::where('character_id', $kidChar->id)->sole();
        $this->assertSame("A gift from your friend's invite", $gift->title);
        $this->assertEmpty($gift->rewards);
        $this->assertSame(['invited' => 1, 'reached' => 1, 'rewarded' => 1, 'share' => 0], Referrals::stats($this->inviter));
    }

    public function test_the_same_device_gets_nothing(): void
    {
        $alt = $this->friend('AltKid');
        DB::table('user_traces')->insert([
            ['user_id' => $this->inviter->id, 'ip' => '10.0.0.9', 'device' => 'dev-same', 'hits' => 1, 'first_seen_at' => now(), 'last_seen_at' => now()],
            ['user_id' => $alt->id, 'ip' => '10.0.0.8', 'device' => 'dev-same', 'hits' => 1, 'first_seen_at' => now(), 'last_seen_at' => now()],
        ]);

        $this->assertSame(0, $this->checkAfterHold());
        $row = $this->row($alt);
        $this->assertSame(ReferralReward::REJECTED, $row->state);
        $this->assertArrayHasKey('same_device', $row->reasons);
        $this->assertSame([100, 0], [(int) $this->inviter->fresh()->tokens, (int) $alt->fresh()->tokens]);
        $this->assertNotNull($alt->fresh()->referral_rewarded_at);
        $this->assertSame(0, CharacterMail::count());
        $this->assertSame(0, $this->kunai());
        $this->assertSame(0, Referrals::payOut());
        $this->assertSame(1, ReferralReward::count(), 'checked once');

        // the inviter only sees a general line, never what the check found
        $this->actingAs($this->inviter)->get('/friends')->assertOk()
            ->assertSeeInOrder(['<div class="cal-name">AltKid</div>', Referrals::NOT_PASSED, '<span class="pill bad">Not eligible</span>'], false)
            ->assertDontSee('same_device')->assertDontSee('browser mark');
    }

    public function test_the_same_sign_up_network_waits_for_staff(): void
    {
        $kid = $this->friend('HouseKid', 20, '10.0.0.1');

        $this->assertSame(0, $this->checkAfterHold());
        $row = $this->row($kid);
        $this->assertSame(ReferralReward::REVIEW, $row->state);
        $this->assertSame(['same_ip' => true], $row->reasons);
        $this->assertSame(0, (int) $kid->fresh()->tokens);
        $this->assertNull($kid->fresh()->referral_rewarded_at, 'still open for staff');
        $this->assertSame(0, Referrals::payOut(), 'a row for review waits for staff');
        $this->assertSame(ReferralReward::REVIEW, $row->fresh()->state);
    }

    public function test_a_failed_battle_check_gets_nothing(): void
    {
        $cheat = $this->friend('FakeGearKid');
        $noLog = $this->friend('NoLogKid');
        $audit = fn (User $u, bool $ok, ?string $reason) => GameDb::table('battle_audits')->insert([
            'user_id' => $u->id, 'character_id' => Character::where('user_id', $u->id)->value('id'), 'kind' => 'mission',
            'level' => 15, 'ok' => $ok, 'reason' => $reason, 'created_at' => now(),
        ]);
        $audit($cheat, true, null);
        $audit($cheat, false, 'gear_mismatch');
        $audit($noLog, false, 'no_log');   // a check without weight (in case a client path was missed): staff look

        $this->assertSame(0, $this->checkAfterHold());
        $this->assertSame(ReferralReward::REJECTED, $this->row($cheat)->state);
        $this->assertSame(['failed_audit' => 'gear_mismatch x1'], $this->row($cheat)->reasons);
        $this->assertSame(ReferralReward::REVIEW, $this->row($noLog)->state);
        $this->assertSame(['audit_note' => 'no_log x1'], $this->row($noLog)->reasons);
        $this->assertSame([100, 0, 0], [(int) $this->inviter->fresh()->tokens, (int) $cheat->fresh()->tokens, (int) $noLog->fresh()->tokens]);
    }

    public function test_recent_cheat_signals_wait_for_staff(): void
    {
        $kid = $this->friend('SignalKid');
        CheatSignal::create(['user_id' => $kid->id, 'kind' => 'battle_too_fast', 'weight' => 3]);
        CheatSignal::create(['user_id' => $this->inviter->id, 'kind' => 'nonstop_play', 'weight' => 0]);   // a flag only

        $this->assertSame(0, $this->checkAfterHold());
        $this->assertSame(ReferralReward::REVIEW, $this->row($kid)->state);
        $this->assertSame(['cheat_signals' => 'friend 3'], $this->row($kid)->reasons);
    }

    public function test_the_monthly_limit_waits_for_staff_who_approve_or_reject(): void
    {
        config(['genjutsu.referral.monthly_auto_limit' => 1]);
        $first = $this->friend('FirstKid');
        $second = $this->friend('SecondKid');
        $third = $this->friend('ThirdKid');

        $this->assertSame(1, $this->checkAfterHold());
        $this->assertSame(ReferralReward::PAID, $this->row($first)->state);
        $this->assertSame(['monthly_limit' => '1 paid this month'], $this->row($second)->reasons);
        $this->assertSame(ReferralReward::REVIEW, $this->row($third)->state);
        $this->assertSame(2600, (int) $this->inviter->fresh()->tokens);

        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_ADMIN])->save();
        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
        Livewire::test(ListReferralRewards::class)
            ->assertCanSeeTableRecords([$this->row($first), $this->row($second), $this->row($third)])
            ->assertActionHidden(TestAction::make('approve')->table($this->row($first)))
            ->callAction(TestAction::make('approve')->table($this->row($second)))->assertHasNoActionErrors()
            ->callAction(TestAction::make('reject')->table($this->row($third)), ['note' => 'one farm'])->assertHasNoActionErrors();

        // approve runs the same payment: both accounts once, the Kunai and the notices
        $paid = $this->row($second);
        $this->assertSame([ReferralReward::PAID, $admin->id], [$paid->state, (int) $paid->decided_by]);
        $this->assertSame([5100, 2500], [(int) $this->inviter->fresh()->tokens, (int) $second->fresh()->tokens]);
        $this->assertSame(2, $this->kunai());
        $this->assertSame(1, CharacterMail::where('title', "A gift from your friend's invite")
            ->where('character_id', Character::where('user_id', $second->id)->value('id'))->count());
        $this->assertSame('done', Referrals::approve($paid, $admin), 'decided rows are never paid again');
        $this->assertSame(1, $this->ledgerLines($second, Referrals::INVITEE));

        $rejected = $this->row($third);
        $this->assertSame([ReferralReward::REJECTED, 'one farm'], [$rejected->state, $rejected->reasons['staff']]);
        $this->assertSame(0, (int) $third->fresh()->tokens);
        $this->assertNotNull($third->fresh()->referral_rewarded_at);
        $this->assertFalse(Referrals::reject($rejected, $admin));
    }

    public function test_the_friends_page_shows_each_invited_player(): void
    {
        $this->friend('LowKid', 12);
        $checking = $this->friend('WaitKid');
        $paid = $this->friend('PaidKid', 30);
        $out = $this->friend('OutKid', 25);
        $unverified = $this->friend('GhostKid', 30);
        $unverified->forceFill(['email_verified_at' => null])->save();
        foreach ([[$checking, ReferralReward::PENDING], [$paid, ReferralReward::PAID], [$out, ReferralReward::REJECTED]] as [$u, $state]) {
            (new ReferralReward())->forceFill(['invitee_id' => $u->id, 'inviter_id' => $this->inviter->id, 'state' => $state,
                'reasons' => $state === ReferralReward::REJECTED ? ['failed_audit' => 'gear_mismatch x1'] : null,
                'reached_at' => now(), 'due_at' => now()->addDay()])->save();
        }

        $page = $this->actingAs($this->inviter)->get('/friends')->assertOk()
            ->assertSeeText('When a friend you invited reaches level 20, you both get 2,500 Tokens.')
            ->assertSee(Referrals::NOT_PASSED)->assertDontSee('gear_mismatch')->assertDontSee('<div class="cal-name">GhostKid</div>', false);
        foreach (['LowKid' => '<span class="pill">Level 12/20</span>', 'WaitKid' => '<span class="pill wait">Checking</span>',
            'PaidKid' => '<span class="pill ok">Paid</span>', 'OutKid' => '<span class="pill bad">Not eligible</span>'] as $name => $pill) {
            $page->assertSeeInOrder(['<div class="cal-name">' . $name . '</div>', $pill], false);
        }
    }

    public function test_nothing_happens_when_invites_give_nothing(): void
    {
        config(['genjutsu.referral.reward_tokens' => 0, 'genjutsu.referral.kunai' => 0]);
        $this->friend('NoPrizeKid');

        $this->assertSame(0, $this->checkAfterHold());
        $this->assertSame(0, ReferralReward::count());
    }
}
