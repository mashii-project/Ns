<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Services\SystemService;
use App\Mail\AccountActionMail;
use App\Models\GameSession;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\URL;
use Tests\TestCase;

class SiteAuthTest extends TestCase
{
    use RefreshDatabase;

    private function registration(array $overrides = []): array
    {
        return array_merge([
            'username' => 'Kakashi_01',
            'email' => 'kakashi@example.com',
            'password' => 'Sharingan99',
            'password_confirmation' => 'Sharingan99',
            'terms' => '1',
        ], $overrides);
    }

    public function test_register_creates_unverified_player_and_sends_verification(): void
    {
        Mail::fake();

        $this->post('/register', $this->registration())->assertRedirect(route('site.verify.notice'));

        $user = User::where('username', 'Kakashi_01')->firstOrFail();
        $this->assertNull($user->email_verified_at);
        $this->assertSame(User::ROLE_PLAYER, $user->role);
        $this->assertSame(0, (int) $user->tokens);
        Mail::assertSent(AccountActionMail::class, fn ($m) => $m->hasTo('kakashi@example.com') && str_contains($m->url, '/verify-email/'));

        $this->get(route('site.verify.notice'))->assertOk()->assertSee('kakashi@example.com');
    }

    public function test_one_network_can_only_create_a_few_accounts(): void
    {
        Mail::fake();
        config(['genjutsu.signup.per_ip_day' => 2, 'genjutsu.signup.per_ip_month' => 3]);
        $reg = fn (int $i) => $this->post('/register', $this->registration(['username' => "Alt_$i", 'email' => "alt$i@example.com"]));

        // the hourly limiter is a cache; the daily / 30-day caps come from the accounts table
        $reg(1)->assertRedirect(route('site.verify.notice'));
        $reg(2)->assertRedirect(route('site.verify.notice'));
        \Illuminate\Support\Facades\RateLimiter::clear('web-register:127.0.0.1');
        $reg(3)->assertSessionHasErrors('username');
        $this->assertSame(2, User::where('registration_ip', '127.0.0.1')->count());

        // a day later the daily cap is free again, the 30-day cap still counts
        $this->travel(25)->hours();
        $reg(4)->assertRedirect(route('site.verify.notice'));
        $reg(5)->assertSessionHasErrors('username');
        $this->assertSame(3, User::where('registration_ip', '127.0.0.1')->count());
    }

    public function test_register_validation(): void
    {
        Mail::fake();

        $this->post('/register', $this->registration(['username' => 'ad min']))->assertSessionHasErrors('username');
        $this->post('/register', $this->registration(['username' => 'Admin']))->assertSessionHasErrors('username');
        $this->post('/register', $this->registration(['password' => 'short', 'password_confirmation' => 'short']))->assertSessionHasErrors('password');
        $this->post('/register', $this->registration(['terms' => null]))->assertSessionHasErrors('terms');
        $this->assertSame(0, User::count());
    }

    public function test_captcha_is_required_when_enabled(): void
    {
        Mail::fake();
        config(['genjutsu.captcha.provider' => 'turnstile', 'genjutsu.captcha.secret' => 'secret']);
        Http::fake(['challenges.cloudflare.com/*' => fn ($request) => Http::response(['success' => $request['response'] === 'good'])]);

        $this->post('/register', $this->registration(['cf-turnstile-response' => 'bad']))->assertSessionHasErrors('captcha');
        $this->assertSame(0, User::count());

        $this->post('/register', $this->registration(['cf-turnstile-response' => 'good']))
            ->assertRedirect(route('site.verify.notice'));
        $this->assertSame(1, User::count());
    }

    public function test_verification_link_activates_account_and_tampered_link_fails(): void
    {
        $user = User::factory()->unverified()->create();
        $url = URL::temporarySignedRoute('site.verify', now()->addDay(), ['id' => $user->id, 'hash' => sha1($user->email)]);

        $this->get($url . 'x')->assertForbidden();
        $this->assertNull($user->fresh()->email_verified_at);

        $this->get($url)->assertRedirect(route('site.login'));
        $this->assertNotNull($user->fresh()->email_verified_at);
    }

    public function test_login_requires_verified_email_and_throttles(): void
    {
        $user = User::factory()->unverified()->create(['username' => 'Itachi', 'password' => 'Tsukuyomi7']);

        $this->post('/login', ['username' => 'Itachi', 'password' => 'Tsukuyomi7'])->assertRedirect(route('site.verify.notice'));
        $this->assertGuest();

        $user->forceFill(['email_verified_at' => now()])->save();
        $this->post('/login', ['username' => 'itachi@nowhere', 'password' => 'nope'])->assertSessionHasErrors('username');
        $this->post('/login', ['username' => 'Itachi', 'password' => 'Tsukuyomi7'])->assertRedirect(route('site.play'));
        $this->assertAuthenticatedAs($user);
    }

    public function test_login_is_rate_limited(): void
    {
        User::factory()->create(['username' => 'Guy', 'password' => 'YouthPower8']);

        for ($i = 0; $i < 5; $i++) {
            $this->post('/login', ['username' => 'Guy', 'password' => 'wrong-pass1']);
        }
        $this->post('/login', ['username' => 'Guy', 'password' => 'YouthPower8'])->assertSessionHasErrors('username');
        $this->assertGuest();
    }

    public function test_password_reset_flow_does_not_reveal_accounts(): void
    {
        Mail::fake();
        $user = User::factory()->create(['email' => 'sakura@example.com']);
        GameSession::open($user, '127.0.0.1');

        $this->post('/forgot-password', ['email' => 'nobody@example.com'])->assertSessionHas('status');
        Mail::assertNothingSent();

        $this->post('/forgot-password', ['email' => 'sakura@example.com'])->assertSessionHas('status');
        $sent = null;
        Mail::assertSent(AccountActionMail::class, function ($m) use (&$sent) { $sent = $m; return true; });
        parse_str((string) parse_url($sent->url, PHP_URL_QUERY), $q);
        $token = basename((string) parse_url($sent->url, PHP_URL_PATH));

        $this->post('/reset-password', ['token' => $token, 'email' => $q['email'], 'password' => 'NewChakra42', 'password_confirmation' => 'NewChakra42'])
            ->assertRedirect(route('site.login'));

        $this->post('/login', ['username' => $user->username, 'password' => 'NewChakra42'])->assertRedirect(route('site.play'));
        $this->assertSame(0, GameSession::where('user_id', $user->id)->count(), 'a new password ends game sessions');
    }

    public function test_game_login_refuses_unverified_accounts(): void
    {
        $user = User::factory()->unverified()->create(['username' => 'naruto', 'password' => 'Rasengan11']);

        try {
            app(SystemService::class)->login(new Context('SystemService.login', ['naruto', 'Rasengan11', '3.3.00810'], '127.0.0.1'));
            $this->fail('An unverified account must not get a game session.');
        } catch (GameError $e) {
            $this->assertStringContainsString('verify', $e->getMessage());
        }
        $this->assertNull($user->fresh()->email_verified_at);
        $this->assertSame(0, GameSession::where('user_id', $user->id)->count());
    }
}
