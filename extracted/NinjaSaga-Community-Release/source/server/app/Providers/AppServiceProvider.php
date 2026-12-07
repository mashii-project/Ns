<?php

namespace App\Providers;

use App\Support\GameClock;
use App\Support\Settings;
use Illuminate\Support\Facades\View;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Outgoing mail through the outside providers, in their order (App\Mailing\ProviderTransport).
        \Illuminate\Support\Facades\Mail::extend('providers', fn () => new \App\Mailing\ProviderTransport());

        // Admin-panel settings (mail, captcha, payments, ...) override .env values.
        Settings::applyToConfig();

        View::composer('site.partials.top', fn ($view) => $view->with('gameClock', GameClock::forView()));

        // Game events that appear on the website Activity page.
        foreach ([\App\Models\Character::class, \App\Models\CharacterFriend::class] as $model) {
            $model::observe(\App\Observers\ActivityObserver::class);
        }
    }
}
