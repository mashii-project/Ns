<?php

namespace Tests\Feature;

use App\Filament\Pages\SiteSettings;
use App\Filament\Resources\GameEvents\GameEventResource;
use App\Filament\Resources\NewsPosts\NewsPostResource;
use App\Filament\Resources\Users\UserResource;
use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Services\SystemService;
use App\Models\GameSession;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class BanAndRolesTest extends TestCase
{
    use RefreshDatabase;

    private function staff(string $role): User
    {
        $user = User::factory()->create();
        $user->forceFill(['role' => $role])->save();

        return $user->fresh();
    }

    /** SystemService.login(username, password, build) as the game client sends it. */
    private function gameLogin(string $username, string $password): array
    {
        return app(SystemService::class)->login(new Context('SystemService.login', [$username, $password, '3.3.00810'], '127.0.0.1'));
    }

    public function test_banned_account_cannot_sign_in_to_website_or_game(): void
    {
        $user = User::factory()->create(['username' => 'orochimaru', 'password' => 'Snakes4ever']);
        $this->assertSame(1, $this->gameLogin('orochimaru', 'Snakes4ever')['status']);
        $this->assertSame(1, GameSession::where('user_id', $user->id)->count());

        $user->ban('Using a bot');
        $this->assertSame(0, GameSession::where('user_id', $user->id)->count(), 'ban ends game sessions');

        $this->post('/login', ['username' => 'orochimaru', 'password' => 'Snakes4ever'])   // the reason, the end and the appeal link
            ->assertSessionHas('ban', fn ($ban) => $ban['reason'] === 'Using a bot' && $ban['until'] === null && str_contains($ban['appeal'], '/ban-appeal/'));
        $this->assertGuest();

        try {
            $this->gameLogin('orochimaru', 'Snakes4ever');
            $this->fail('A banned account must not get a game session.');
        } catch (GameError $e) {
            $this->assertStringContainsString('Using a bot', $e->getMessage());
        }
        $this->assertSame(0, GameSession::where('user_id', $user->id)->count());
    }

    public function test_signed_in_player_is_signed_out_when_banned(): void
    {
        $user = User::factory()->create();
        $this->actingAs($user)->get('/activity')->assertOk();

        $user->ban();
        $this->get('/activity')->assertRedirect(route('site.login'));
        $this->assertGuest();
    }

    public function test_unban_restores_access(): void
    {
        $user = User::factory()->create(['username' => 'jiraiya', 'password' => 'Toads1234']);
        $user->ban();
        $user->unban();

        $this->post('/login', ['username' => 'jiraiya', 'password' => 'Toads1234'])->assertRedirect(route('site.play'));
        $this->assertSame(1, $this->gameLogin('jiraiya', 'Toads1234')['status']);
    }

    public function test_banned_staff_lose_panel_access(): void
    {
        $admin = $this->staff(User::ROLE_ADMIN);
        $admin->ban();

        $this->assertFalse($admin->fresh()->canAccessPanel(\Filament\Facades\Filament::getPanel('admin')));
    }

    public function test_panel_sections_follow_staff_roles(): void
    {
        $this->actingAs($this->staff(User::ROLE_SUPPORT));
        $this->assertFalse(UserResource::canViewAny());
        $this->assertFalse(NewsPostResource::canViewAny());
        $this->assertFalse(GameEventResource::canViewAny());

        $this->actingAs($this->staff(User::ROLE_MODERATOR));
        $this->assertTrue(UserResource::canViewAny());
        $this->assertTrue(NewsPostResource::canCreate());
        $this->assertFalse(GameEventResource::canViewAny());

        $admin = $this->staff(User::ROLE_ADMIN);
        $this->actingAs($admin);
        $this->assertTrue(GameEventResource::canViewAny());
        $this->assertTrue(GameEventResource::canCreate());
        $this->assertFalse(GameEventResource::canDeleteAny());
        $this->assertFalse(SiteSettings::canAccess());
        $this->assertFalse(UserResource::canEdit($this->staff(User::ROLE_SUPERADMIN)));
        $this->assertTrue(UserResource::canEdit(User::factory()->create()));

        $super = $this->staff(User::ROLE_SUPERADMIN);
        $this->actingAs($super);
        $this->assertTrue(SiteSettings::canAccess());
        $this->assertTrue(GameEventResource::canDeleteAny());
        $this->assertFalse(UserResource::canDelete($super));
    }

    public function test_play_page_token_signs_the_game_in_once(): void
    {
        $user = User::factory()->create(['username' => 'kakashi']);
        $token = $this->actingAs($user)->postJson('/play/token')->assertOk()->json('token');

        $reply = $this->gameLogin(SystemService::TOKEN_LOGIN, $token);
        $this->assertSame(1, $reply['status']);
        $this->assertSame($user->id, $reply['result'][0]);

        $this->expectException(\App\Game\Amf\GameError::class);   // one-time
        $this->gameLogin(SystemService::TOKEN_LOGIN, $token);
    }

    public function test_banned_player_token_is_refused(): void
    {
        $user = User::factory()->create(['username' => 'itachi']);
        $token = \App\Support\GameLoginToken::issue($user);
        $user->forceFill(['banned_at' => now(), 'ban_reason' => 'test'])->save();

        $this->expectException(\App\Game\Amf\GameError::class);
        $this->gameLogin(SystemService::TOKEN_LOGIN, $token);
    }
}
