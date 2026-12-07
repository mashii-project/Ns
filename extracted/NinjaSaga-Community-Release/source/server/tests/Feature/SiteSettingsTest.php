<?php

namespace Tests\Feature;

use App\Filament\Pages\SiteSettings;
use App\Models\User;
use App\Support\Settings;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Livewire\Livewire;
use Tests\TestCase;

class SiteSettingsTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Settings::flush();
    }

    private function staff(string $role): User
    {
        $user = User::factory()->create();
        $user->forceFill(['role' => $role])->save();

        return $user->fresh();
    }

    public function test_values_are_stored_encrypted_and_override_config(): void
    {
        Settings::save(['mail.host' => 'smtp.example.com', 'mail.password' => 'p@ss-word', 'nowpayments.sandbox' => false], 1);
        Settings::applyToConfig();

        $this->assertSame('smtp.example.com', config('mail.mailers.smtp.host'));
        $this->assertSame('smtp', config('mail.default'));
        $this->assertSame('p@ss-word', config('mail.mailers.smtp.password'));
        $this->assertFalse(config('payments.nowpayments.sandbox'));

        $raw = DB::table('site_settings')->where('key', 'mail.password')->value('value');
        $this->assertStringNotContainsString('p@ss-word', $raw);
    }

    public function test_empty_value_removes_override(): void
    {
        Settings::save(['social.discord' => 'https://discord.gg/abc']);
        Settings::save(['social.discord' => '']);

        $this->assertFalse(Settings::has('social.discord'));
    }

    public function test_only_superadmins_can_open_the_page(): void
    {
        $this->actingAs($this->staff(User::ROLE_ADMIN));
        $this->assertFalse(SiteSettings::canAccess());

        $this->actingAs($this->staff(User::ROLE_SUPERADMIN));
        $this->assertTrue(SiteSettings::canAccess());
    }

    public function test_page_saves_and_keeps_secrets_when_left_empty(): void
    {
        $this->actingAs($this->staff(User::ROLE_SUPERADMIN));
        Settings::save(['captcha.secret' => 'old-secret']);

        $page = Livewire::test(SiteSettings::class);
        $page
            ->assertSeeHtml('wire:submit="save"')   // a save button under the fields of every tab
            ->assertSet('data.captcha__secret', '')
            ->set('data.captcha__site_key', '0x4AAAA-site')
            ->set('data.captcha__provider', 'turnstile')
            ->set('data.social__discord', 'https://discord.gg/genjutsu')
            ->call('save');

        $this->assertSame([], $page->errors()->toArray());

        $this->assertSame('0x4AAAA-site', Settings::get('captcha.site_key'));
        $this->assertSame('old-secret', Settings::get('captcha.secret'));
        $this->assertSame('https://discord.gg/genjutsu', Settings::get('social.discord'));
    }
}
