<?php

namespace Tests\Feature;

use App\Mail\AccountActionMail;
use App\Models\User;
use App\Support\TwoFactor;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use PragmaRX\Google2FA\Google2FA;
use Tests\TestCase;

class AccountSettingsTest extends TestCase
{
    use RefreshDatabase;

    private function code(string $secret, int $offset = 0): string
    {
        $g = new Google2FA();

        return $g->oathTotp($secret, $g->getTimestamp() + $offset);
    }

    public function test_any_player_can_turn_on_two_step_sign_in_from_settings(): void
    {
        $user = User::factory()->create(['password' => 'Kunai12345']);
        $this->actingAs($user);

        $this->get('/settings')->assertOk()->assertSee('Set Up Authenticator');

        $this->post('/settings/two-factor/start', ['current_password' => 'wrong'])->assertSessionHasErrors('current_password', null, 'twofactor');
        $this->post('/settings/two-factor/start', ['current_password' => 'Kunai12345'])->assertRedirect();

        $secret = session('settings.two_factor_setup');
        $this->assertNotEmpty($secret);
        $this->get('/settings')->assertOk()->assertSee('data:image/svg+xml', false);

        $this->post('/settings/two-factor/confirm', ['code' => '000000'])->assertSessionHasErrors('code', null, 'twofactor');
        $this->assertFalse(TwoFactor::enabled($user->fresh()));

        $this->post('/settings/two-factor/confirm', ['code' => $this->code($secret)])->assertSessionHas('recovery_codes');
        $this->assertTrue(TwoFactor::enabled($user->fresh()));
        $this->assertSame(8, TwoFactor::recoveryCodesLeft($user->fresh()));
    }

    public function test_login_asks_for_the_code_only_when_two_step_is_on(): void
    {
        $plain = User::factory()->create(['username' => 'Plain', 'password' => 'Shuriken88']);
        $this->post('/login', ['username' => 'Plain', 'password' => 'Shuriken88'])->assertRedirect(route('site.play'));
        $this->assertAuthenticatedAs($plain);
        $this->post('/logout');

        $user = User::factory()->create(['username' => 'Guarded', 'password' => 'Shuriken88']);
        $secret = TwoFactor::newSecret();
        $codes = TwoFactor::enable($user, $secret);

        $this->post('/login', ['username' => 'Guarded', 'password' => 'Shuriken88'])->assertRedirect(route('site.login.two-factor'));
        $this->assertGuest();
        $this->get('/login/two-factor')->assertOk()->assertSee('Authentication code');

        $this->post('/login/two-factor', ['code' => '123456'])->assertSessionHasErrors('code');
        $this->assertGuest();

        $this->post('/login/two-factor', ['code' => $this->code($secret)])->assertRedirect(route('site.play'));
        $this->assertAuthenticatedAs($user);
        $this->post('/logout');

        // Recovery codes work once.
        $this->post('/login', ['username' => 'Guarded', 'password' => 'Shuriken88']);
        $this->post('/login/two-factor', ['code' => $codes[0]])->assertRedirect(route('site.play'));
        $this->post('/logout');
        $this->post('/login', ['username' => 'Guarded', 'password' => 'Shuriken88']);
        $this->post('/login/two-factor', ['code' => $codes[0]])->assertSessionHasErrors('code');
        $this->assertGuest();
    }

    public function test_a_used_code_cannot_be_reused(): void
    {
        $user = User::factory()->create();
        $secret = TwoFactor::newSecret();
        TwoFactor::enable($user, $secret);
        $code = $this->code($secret);

        $this->assertTrue(TwoFactor::verify($user->fresh(), $code));
        $this->assertFalse(TwoFactor::verify($user->fresh(), $code));
    }

    public function test_the_code_step_cannot_be_skipped(): void
    {
        $user = User::factory()->create(['username' => 'Skipper', 'password' => 'Shuriken88']);
        TwoFactor::enable($user, TwoFactor::newSecret());

        $this->post('/login', ['username' => 'Skipper', 'password' => 'Shuriken88']);
        $this->get('/play')->assertRedirect(route('site.login'));
        $this->assertGuest();

        $this->get('/login/two-factor');
        $this->travel(6)->minutes();
        $this->post('/login/two-factor', ['code' => '000000'])->assertRedirect(route('site.login'));
    }

    public function test_turning_two_step_off_needs_password_and_code(): void
    {
        $user = User::factory()->create(['password' => 'Kunai12345']);
        $secret = TwoFactor::newSecret();
        TwoFactor::enable($user, $secret);
        $this->actingAs($user->fresh());

        $this->post('/settings/two-factor/disable', ['current_password' => 'Kunai12345', 'code' => '000000'])->assertSessionHasErrors('code', null, 'twofactor');
        $this->assertTrue(TwoFactor::enabled($user->fresh()));

        $this->post('/settings/two-factor/disable', ['current_password' => 'Kunai12345', 'code' => $this->code($secret)])->assertRedirect();
        $this->assertFalse(TwoFactor::enabled($user->fresh()));
    }

    public function test_change_password(): void
    {
        $user = User::factory()->create(['password' => 'OldPass123']);
        \App\Models\GameSession::open($user, '127.0.0.1');
        $this->actingAs($user);

        $this->post('/settings/password', ['current_password' => 'nope', 'password' => 'NewPass456', 'password_confirmation' => 'NewPass456'])
            ->assertSessionHasErrors('current_password', null, 'password');

        $this->post('/settings/password', ['current_password' => 'OldPass123', 'password' => 'NewPass456', 'password_confirmation' => 'NewPass456'])
            ->assertSessionHas('ok_password');

        $this->assertTrue(Hash::check('NewPass456', $user->fresh()->password));
        $this->assertSame(0, \App\Models\GameSession::where('user_id', $user->id)->count(), 'a new password ends game sessions');
        $this->assertAuthenticatedAs($user);
    }

    public function test_change_email_needs_confirmation_from_the_new_address(): void
    {
        Mail::fake();
        $user = User::factory()->create(['email' => 'old@example.com', 'password' => 'OldPass123']);
        User::factory()->create(['email' => 'taken@example.com']);
        $this->actingAs($user);

        $this->post('/settings/email', ['email' => 'taken@example.com', 'current_password' => 'OldPass123'])->assertSessionHasErrors('email', null, 'email');

        $this->post('/settings/email', ['email' => 'new@example.com', 'current_password' => 'OldPass123'])->assertSessionHas('ok_email');
        $this->assertSame('old@example.com', $user->fresh()->email);

        $sent = null;
        Mail::assertSent(AccountActionMail::class, function ($m) use (&$sent) { $sent = $m; return $m->hasTo('new@example.com'); });

        $this->get($sent->url . 'x')->assertForbidden();
        $this->get($sent->url)->assertRedirect();
        $this->assertSame('new@example.com', $user->fresh()->email);

        // The same link cannot be used again once the address has changed.
        $this->get($sent->url)->assertRedirect(route('site.login'));
    }

    public function test_admin_panel_has_no_login_page_and_opens_for_signed_in_staff(): void
    {
        $this->get('/admin/login')->assertNotFound();
        $this->get('/admin')->assertRedirect(route('site.login'));

        $player = User::factory()->create();
        $this->actingAs($player)->get('/admin')->assertForbidden();

        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_ADMIN])->save();
        $this->actingAs($admin->fresh())->get('/admin')->assertOk();
        $this->get('/')->assertSee('Admin Panel');
    }
}
