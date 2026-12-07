<?php

namespace Tests\Feature;

use App\Filament\Resources\NewsPosts\Pages\EditNewsPost;
use App\Filament\Resources\Users\Pages\EditUser;
use App\Models\NewsPost;
use App\Models\User;
use Filament\Actions\DeleteAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Filament 4 authorizes Delete through get*AuthorizationResponse(), not can*(): StaffResource answers
 * those with the resource's own rules, so a role below a page's deleteRole() never gets a Delete.
 */
class AdminDeleteAccessTest extends TestCase
{
    use RefreshDatabase;

    private function staff(string $role): User
    {
        $u = User::factory()->create();
        $u->forceFill(['role' => $role])->save();
        $this->actingAs($u);
        Filament::setCurrentPanel(Filament::getPanel('admin'));

        return $u;
    }

    public function test_only_a_super_admin_deletes_accounts_and_never_its_own(): void
    {
        $player = User::factory()->create();

        $this->staff(User::ROLE_ADMIN);
        Livewire::test(EditUser::class, ['record' => $player->getRouteKey()])->assertActionHidden(DeleteAction::class);

        $super = $this->staff(User::ROLE_SUPERADMIN);
        Livewire::test(EditUser::class, ['record' => $player->getRouteKey()])->assertActionVisible(DeleteAction::class);
        Livewire::test(EditUser::class, ['record' => $super->getRouteKey()])->assertActionHidden(DeleteAction::class);
    }

    public function test_moderators_write_news_but_only_admins_delete_it(): void
    {
        $post = NewsPost::create(['title' => 'Patch notes', 'slug' => 'patch-notes', 'body' => 'Fixes.', 'published_at' => now()]);

        $this->staff(User::ROLE_MODERATOR);
        Livewire::test(EditNewsPost::class, ['record' => $post->getRouteKey()])->assertActionHidden(DeleteAction::class);

        $this->staff(User::ROLE_ADMIN);
        Livewire::test(EditNewsPost::class, ['record' => $post->getRouteKey()])->assertActionVisible(DeleteAction::class);
    }
}
