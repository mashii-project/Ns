<?php

use App\Game\Amf\Gateway;
use Illuminate\Support\Facades\Route;

// Public website and player panel
require __DIR__ . '/site.php';

// AMF gateway of the game client (NetConnection, see tools/client-build: <base>/amf/)
Route::post('/amf', Gateway::class)->name('game.amf');
Route::get('/amf', Gateway::class);
