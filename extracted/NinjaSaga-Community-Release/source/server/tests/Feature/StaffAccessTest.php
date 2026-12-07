<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\AdminUserSeeder;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Staff permissions: no hard-coded back doors, roles separate from membership.
 */
class StaffAccessTest extends TestCase
{
    use RefreshDatabase;

    private function makeUser(array $attributes = [], string $role = User::ROLE_PLAYER): User
    {
        $user = User::factory()->create($attributes);
        $user->forceFill(['role' => $role])->save();

        return $user->fresh();
    }

    public function test_upstream_backdoor_email_does_not_grant_panel_access(): void
    {
        $user = $this->makeUser(['email' => 'admin@ninjasage.test']);

        $this->assertFalse($user->canAccessPanel(Filament::getPanel('admin')));
    }

    public function test_only_verified_staff_can_access_the_panel(): void
    {
        $panel = Filament::getPanel('admin');

        $this->assertFalse($this->makeUser()->canAccessPanel($panel));
        $this->assertFalse($this->makeUser(['account_type' => User::TYPE_EMBLEM])->canAccessPanel($panel));
        $this->assertTrue($this->makeUser([], User::ROLE_SUPPORT)->canAccessPanel($panel));
        $this->assertFalse($this->makeUser(['email_verified_at' => null], User::ROLE_ADMIN)->canAccessPanel($panel));
    }

    public function test_role_is_not_mass_assignable(): void
    {
        $user = User::create([
            'name' => 'x', 'username' => 'x1', 'email' => 'x1@example.com', 'password' => 'secret-secret',
            'role' => User::ROLE_SUPERADMIN,
        ]);

        $this->assertSame(User::ROLE_PLAYER, $user->fresh()->role);
    }

    public function test_admin_seeder_creates_one_superadmin_and_never_resets_it(): void
    {
        $this->seed(AdminUserSeeder::class);
        $admin = User::where('role', User::ROLE_SUPERADMIN)->firstOrFail();
        $hash = $admin->password;

        $this->assertNotTrue(password_verify('admin', $hash));

        $this->seed(AdminUserSeeder::class);
        $this->assertSame(1, User::where('role', User::ROLE_SUPERADMIN)->count());
        $this->assertSame($hash, $admin->fresh()->password);
    }
}
