<?php

use App\Http\Controllers\Install\InstallController;
use Illuminate\Support\Facades\Route;

// The installer wizard of a fresh upload. Registered only while App\Install\InstallState::active()
// (bootstrap/app.php), so an installed server has no /install at all.
Route::middleware('web')->prefix('install')->name('install.')->group(function () {
    Route::get('/', [InstallController::class, 'index'])->name('index');
    Route::post('/unlock', [InstallController::class, 'unlock'])->middleware('throttle:20,1')->name('unlock');
    Route::post('/run', [InstallController::class, 'run'])->name('run');
    Route::get('/{step}', [InstallController::class, 'show'])->where('step', '[a-z]+')->name('step');
    Route::post('/{step}', [InstallController::class, 'save'])->where('step', '[a-z]+')->name('save');
});
