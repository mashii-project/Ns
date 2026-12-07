<?php

namespace Tests\Feature;

use App\Filament\Resources\LoginEvents\Pages\ListLoginEvents;
use App\Game\Support\GameDb;
use App\Mail\AccountActionMail;
use App\Models\GameSession;
use App\Models\LoginEvent;
use App\Models\PaymentOrder;
use App\Models\User;
use App\Support\AccountSecurity;
use App\Support\TwoFactor;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\Mail;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Account security: the sign-in log and e-mails, password reset with the authenticator, forms
 * against bots, sign-up limits per browser, and removal of accounts nobody uses.
 */
class AccountSecurityTest extends TestCase
{
    use RefreshDatabase;

    private const MARK_A = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
    private const MARK_B = 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        Mail::fake();
    }

    private function signIn(string $username, string $password, string $mark): \Illuminate\Testing\TestResponse
    {
        $r = $this->withUnencryptedCookie('gj_dev', $mark)->post('/login', ['username' => $username, 'password' => $password]);
        auth()->logout();

        return $r;
    }

    private function sent(string $subject): int
    {
        return Mail::sent(AccountActionMail::class, fn ($m) => $m->subjectLine === $subject)->count();
    }

    public function test_sign_ins_are_logged_and_a_new_browser_is_reported(): void
    {
        User::factory()->create(['username' => 'shikamaru', 'password' => 'Shadow123']);
        $this->signIn('shikamaru', 'Shadow123', self::MARK_A);   // the first sign-in: nothing to report
        $this->signIn('shikamaru', 'Shadow123', self::MARK_A);
        $this->assertSame(0, $this->sent('New sign-in to your Genjutsu account'));
        $this->signIn('shikamaru', 'Shadow123', self::MARK_B);
        $this->assertSame(1, $this->sent('New sign-in to your Genjutsu account'));

        $this->post('/login', ['username' => 'shikamaru', 'password' => 'nope']);
        $this->post('/login', ['username' => 'nobody_here', 'password' => 'nope']);
        $this->assertSame(['ok', 'ok', 'ok', 'wrong_password', 'wrong_password'], LoginEvent::orderBy('id')->pluck('result')->all());
        $this->assertNull(LoginEvent::latest('id')->value('user_id'));   // an account that does not exist

        $user = User::where('username', 'shikamaru')->first();
        $this->actingAs($user)->get('/settings')->assertSee('Recent Sign-Ins')->assertSee('127.0.*.*');

        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_ADMIN])->save();
        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
        Livewire::test(ListLoginEvents::class)->assertCanSeeTableRecords(LoginEvent::all());
    }

    public function test_password_and_two_step_changes_tell_the_owner(): void
    {
        $user = User::factory()->create(['password' => 'Konoha123']);
        GameSession::open($user, '10.0.0.1');
        $this->actingAs($user)->post('/settings/password', ['current_password' => 'Konoha123', 'password' => 'Konoha456', 'password_confirmation' => 'Konoha456']);
        $this->assertSame(1, $this->sent('Your Genjutsu password was changed'));
        $this->assertSame(0, GameSession::where('user_id', $user->id)->count());

        $codes = TwoFactor::enable($user, TwoFactor::newSecret());
        $user->forceFill(['reset_method' => 'both'])->save();
        $this->post('/settings/two-factor/disable', ['current_password' => 'Konoha456', 'code' => $codes[0]]);
        $this->assertSame(1, $this->sent('Two-step sign-in was turned off'));
        $this->assertSame('email', $user->fresh()->reset_method);   // a code needs the authenticator
    }

    public function test_password_reset_with_the_authenticator(): void
    {
        $user = User::factory()->create(['username' => 'itachi', 'password' => 'Crows1234']);
        $codes = TwoFactor::enable($user, TwoFactor::newSecret());
        $this->actingAs($user)->post('/settings/reset-method', ['reset_method' => 'code', 'current_password' => 'Crows1234'])->assertSessionHasNoErrors();
        auth()->logout();

        // an e-mail link is not sent to an account that resets with its code only
        $this->post('/forgot-password', ['email' => $user->email])->assertSessionHas('status');
        $this->assertSame(0, $this->sent('Reset your Genjutsu password'));

        $this->post('/forgot-password/code', ['username' => 'itachi', 'code' => 'wrong-codes', 'password' => 'Moon12345', 'password_confirmation' => 'Moon12345'])
            ->assertSessionHasErrors(['code' => 'The username or the code is not correct.']);
        $this->post('/forgot-password/code', ['username' => 'nobody', 'code' => $codes[1], 'password' => 'Moon12345', 'password_confirmation' => 'Moon12345'])
            ->assertSessionHasErrors(['code' => 'The username or the code is not correct.']);
        $this->post('/forgot-password/code', ['username' => 'itachi', 'code' => $codes[0], 'password' => 'Moon12345', 'password_confirmation' => 'Moon12345'])
            ->assertRedirect(route('site.login'));
        $this->assertSame(1, $this->sent('Your Genjutsu password was changed'));
        $this->post('/login', ['username' => 'itachi', 'password' => 'Moon12345'])->assertRedirect(route('site.login.two-factor'));

        // "both": the e-mail link page asks for a code too
        $user->forceFill(['reset_method' => 'both'])->save();
        $this->get('/reset-password/token?email=' . urlencode($user->email))->assertSee('Code from your authenticator app');
        $this->actingAs($user->fresh())->post('/settings/reset-method', ['reset_method' => 'code', 'current_password' => 'Moon12345']);
        TwoFactor::disable($user->fresh());
        $this->actingAs($user->fresh())->post('/settings/reset-method', ['reset_method' => 'code', 'current_password' => 'Moon12345'])->assertSessionHasErrors('reset_method', null, 'twofactor');
    }

    public function test_forms_refuse_bots_throwaway_mail_and_too_many_accounts_from_one_browser(): void
    {
        config(['genjutsu.form_guard' => true, 'genjutsu.signup.per_device_day' => 2, 'genjutsu.signup.per_ip_day' => 0, 'genjutsu.signup.per_ip_month' => 0]);
        $form = fn (string $name, array $extra = []) => array_merge(['username' => $name, 'email' => "$name@example.com", 'password' => 'Secret123', 'password_confirmation' => 'Secret123',
            'terms' => '1', 'form_time' => Crypt::encryptString((string) (time() - 10))], $extra);

        $this->post('/register', $form('robot1', ['website' => 'http://spam.example']))->assertSessionHasErrors('form');
        $this->post('/register', $form('robot2', ['form_time' => Crypt::encryptString((string) time())]))->assertSessionHasErrors('form');
        $this->post('/register', array_diff_key($form('robot3'), ['form_time' => 1]))->assertSessionHasErrors('form');
        $this->post('/register', $form('tempy', ['email' => 'tempy@mailinator.com']))->assertSessionHasErrors('email');
        $this->assertTrue(AccountSecurity::disposable('x@mx.yopmail.com'));
        $this->assertFalse(AccountSecurity::disposable('x@gmail.com'));

        foreach (['first', 'second'] as $name) {
            $this->withUnencryptedCookie('gj_dev', self::MARK_A)->post('/register', $form($name))->assertSessionHasNoErrors();
        }
        $this->withUnencryptedCookie('gj_dev', self::MARK_A)->post('/register', $form('third'))->assertSessionHasErrors('username');
        $this->assertSame(self::MARK_A, User::where('username', 'first')->value('registration_device'));
        $this->assertNotNull(User::where('username', 'first')->value('last_seen_at'));
    }

    public function test_accounts_nobody_uses_are_warned_then_removed_with_their_ninjas(): void
    {
        $old = User::factory()->create(['username' => 'ghost']);
        $ninja = $this->character($old, 'GhostNinja');
        $heir = $this->character(User::factory()->create(), 'Heir');
        GameDb::table('character_items')->insert(['character_id' => $ninja->id, 'category' => 'weapon', 'item_id' => 1, 'quantity' => 1]);
        $clan = GameDb::table('clans')->insertGetId(['name' => 'Ghosts', 'master_id' => $ninja->id, 'season' => 1, 'reputation' => 10, 'created_at' => now(), 'updated_at' => now()]);
        foreach ([[$ninja, 5], [$heir, 50]] as [$c, $gain]) {
            GameDb::table('clan_members')->insert(['character_id' => $c->id, 'clan_id' => $clan, 'season' => 1, 'reputation_gain' => $gain, 'joined_at' => now()]);
        }
        $payer = User::factory()->create();
        \Illuminate\Support\Facades\DB::table('payment_orders')->insert(['public_id' => 'GJ-TESTPAYER', 'user_id' => $payer->id, 'method' => 'nowpayments',
            'status' => PaymentOrder::STATUS_COMPLETED, 'package_name' => 'Tokens', 'price_cents' => 500, 'currency' => 'USD', 'created_at' => now(), 'updated_at' => now()]);
        $staff = User::factory()->create();
        $staff->forceFill(['role' => User::ROLE_SUPPORT])->save();
        foreach ([$old, $payer, $staff] as $u) {
            $u->forceFill(['last_seen_at' => now()->subDays(80)])->save();
        }

        AccountSecurity::inactive();   // 80 days: a warning (14 days before)
        $this->assertSame(1, $this->sent('Your Genjutsu account will be removed'));
        $this->assertNotNull($old->fresh()->inactive_warned_at);
        AccountSecurity::inactive();
        $this->assertSame(1, $this->sent('Your Genjutsu account will be removed'));   // warned once

        $this->travel(11)->days();   // 91 days
        AccountSecurity::inactive();
        $this->assertNull(User::find($old->id));
        $this->assertSame(0, GameDb::table('characters')->where('id', $ninja->id)->count());
        $this->assertSame(0, GameDb::table('character_items')->where('character_id', $ninja->id)->count());
        $this->assertSame($heir->id, (int) GameDb::table('clans')->where('id', $clan)->value('master_id'));   // the clan goes on
        $this->assertNotNull(User::find($payer->id));   // bought tokens: kept
        $this->assertNotNull(User::find($staff->id));

        // signing in keeps an account
        $this->actingAs($payer)->get('/settings');
        $this->assertTrue($payer->fresh()->last_seen_at->isToday());
    }
}
