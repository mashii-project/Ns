<?php

namespace Database\Seeders;

use App\Models\TokenPackage;
use Illuminate\Database\Seeder;

/**
 * Starter Store packages (Ninja Emblem and the token packs), added at install by "events:seed".
 * Only while the Store has no package of its own: rows without a code (the packages the game's
 * own screens sell carry one, App\Support\StorePackages). Edit prices and contents afterwards
 * under Payments → Store packages.
 */
class StorePackageSeeder extends Seeder
{
    public function run(): void
    {
        if (TokenPackage::whereNull('code')->exists()) {
            $this->command?->info('Store packages already exist; leaving them unchanged.');
            return;
        }

        $packages = [
            ['name' => 'Ninja Emblem', 'description' => 'Premium membership with extra daily rewards.', 'tokens' => 3000, 'grants_emblem' => true, 'price_cents' => 750, 'badge' => 'Limited', 'sort' => 1],
            ['name' => 'Ninja Emblem', 'description' => 'Premium membership with extra daily rewards.', 'tokens' => 0, 'grants_emblem' => true, 'price_cents' => 500, 'sort' => 2],
            ['name' => '98,800 Tokens', 'tokens' => 98800, 'price_cents' => 6250, 'badge' => 'Best value', 'sort' => 10],
            ['name' => '58,800 Tokens', 'tokens' => 58800, 'price_cents' => 3750, 'sort' => 11],
            ['name' => '18,800 Tokens', 'tokens' => 18800, 'price_cents' => 1250, 'sort' => 12],
            ['name' => '7,800 Tokens', 'tokens' => 7800, 'price_cents' => 625, 'sort' => 13],
            ['name' => '2,200 Tokens', 'tokens' => 2200, 'price_cents' => 250, 'sort' => 14],
            ['name' => '1,000 Tokens', 'tokens' => 1000, 'price_cents' => 125, 'compare_cents' => 250, 'sort' => 15],
        ];

        foreach ($packages as $p) {
            TokenPackage::create($p + ['is_active' => true]);
        }

        $this->command?->info(count($packages) . ' store packages created.');
    }
}
