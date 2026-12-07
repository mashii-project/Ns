<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Store packages the game shows on its own screens (App\Support\StorePackages) are found by a
 * code, and a package may be on sale only while an event of the game calendar runs.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('token_packages', function (Blueprint $table) {
            $table->string('code', 40)->nullable()->unique()->after('server');   // e.g. "ns.ancestor"
            $table->string('event', 80)->nullable()->after('code');              // game_events key; null = always
        });
    }

    public function down(): void
    {
        Schema::table('token_packages', fn (Blueprint $table) => $table->dropColumn(['code', 'event']));
    }
};
