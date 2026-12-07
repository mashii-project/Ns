<?php

namespace App\Providers\Filament;

use App\Http\Middleware\PanelAuthenticate;
use App\Http\Responses\PanelLogoutResponse;
use Filament\Auth\Http\Responses\Contracts\LogoutResponse;
use Filament\Http\Middleware\AuthenticateSession;
use Filament\Http\Middleware\DisableBladeIconComponents;
use Filament\Http\Middleware\DispatchServingFilamentEvent;
use Filament\Pages\Dashboard;
use Filament\Panel;
use Filament\PanelProvider;
use Filament\Support\Colors\Color;
use Filament\View\PanelsRenderHook;
use Filament\Widgets\AccountWidget;
use Illuminate\Cookie\Middleware\AddQueuedCookiesToResponse;
use Illuminate\Cookie\Middleware\EncryptCookies;
use Illuminate\Foundation\Http\Middleware\PreventRequestForgery;
use Illuminate\Routing\Middleware\SubstituteBindings;
use Illuminate\Session\Middleware\StartSession;
use Illuminate\View\Middleware\ShareErrorsFromSession;

class AdminPanelProvider extends PanelProvider
{
    public function panel(Panel $panel): Panel
    {
        return $panel
            ->default()
            ->id('admin')
            ->path(config('genjutsu.admin_path'))
            ->brandName('Genjutsu Admin')
            // No login page here: staff sign in on the website (with their own
            // optional two-step sign-in) and open the panel from the site menu.
            ->colors([
                'primary' => Color::Purple,
                'danger' => Color::Rose,
            ])
            ->darkMode(true, isForced: true)
            // Shown inside the website: the site banner, status bar and menu above the panel,
            // the site footer under it, the site's fonts and colours (resources/site/css/admin.css).
            ->renderHook(PanelsRenderHook::HEAD_END, fn () => view('admin.site-head'))
            ->renderHook(PanelsRenderHook::BODY_START, fn () => view('admin.site-start'))
            ->renderHook(PanelsRenderHook::SCRIPTS_BEFORE, fn () => view('admin.site-end'))
            ->discoverResources(in: app_path('Filament/Resources'), for: 'App\Filament\Resources')
            ->discoverPages(in: app_path('Filament/Pages'), for: 'App\Filament\Pages')
            ->pages([
                Dashboard::class,
            ])
            ->discoverWidgets(in: app_path('Filament/Widgets'), for: 'App\Filament\Widgets')
            ->widgets([
                AccountWidget::class,
            ])
            ->middleware([
                \App\Http\Middleware\CanonicalHost::class,   // same official address as the site, or the sign-in cookie is not sent
                EncryptCookies::class,
                AddQueuedCookiesToResponse::class,
                StartSession::class,
                AuthenticateSession::class,
                ShareErrorsFromSession::class,
                PreventRequestForgery::class,
                SubstituteBindings::class,
                DisableBladeIconComponents::class,
                DispatchServingFilamentEvent::class,
            ])
            ->authMiddleware([
                PanelAuthenticate::class,
            ]);
    }

    public function register(): void
    {
        parent::register();

        // Signing out from the panel goes back to the website.
        $this->app->bind(LogoutResponse::class, PanelLogoutResponse::class);
    }
}
