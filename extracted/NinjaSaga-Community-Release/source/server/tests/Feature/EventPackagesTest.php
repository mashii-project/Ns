<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\GameDb;
use App\Game\Support\Wallet;
use App\Game\Ui\Panels;
use App\Models\CharacterPet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Packages of 3.3 event screens whose popup no archive kept (App\Game\Ui\Panels\EventPackages,
 * config packages.windows): Mother's Day's kinjutsu and Soccer Fever's Pet and Ninja Packages.
 */
class EventPackagesTest extends TestCase
{
    use RefreshDatabase;

    private function runEvent(string $key): void
    {
        GameDb::table('game_events')->insert([
            'key' => $key, 'name' => $key, 'recurrence' => 'weekly', 'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]),
            'params' => json_encode([]), 'enabled' => true, 'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
    }

    private static function buttons(array $view): array
    {
        return array_map(fn ($card) => $card['button']['label'], $view['cards']);
    }

    public function test_mothers_day_kinjutsu_line_with_upgrade_and_level(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Mother Tester', ['level' => 80]);
        $window = fn () => Panels::get('pkg_mothersday', $c->fresh(), $user->fresh());
        $this->assertFalse($window()->available());

        $this->runEvent('mothersday2016');
        Wallet::addTokens($user->id, 10000, 'test');
        $this->assertTrue($window()->available());
        // learn either line's first jutsu; the upgrades wait for it
        $this->assertSame(['Buy', 'Locked', 'Buy', 'Locked'], self::buttons($window()->view('')));

        $window()->act('buy', 'kinjutsu-2');   // Matriarchal Caress, free price
        $this->assertSame(10000 - 2999, Wallet::tokens($user->id));
        $this->assertSame(['Buy', 'Locked', 'Owned', 'Buy'], self::buttons($window()->view('')));
        $this->assertThrows(fn () => $window()->act('buy', 'kinjutsu-2'), GameError::class);

        // the upgrade replaces Caress and adds the Mother's Day back item
        $result = $window()->act('buy', 'kinjutsu-3');
        $this->assertSame(['skill676'], $result['removed']);
        $this->assertSame(10000 - 2999 - 1800, Wallet::tokens($user->id));
        $inv = $c->fresh()->inventory();
        $this->assertTrue($inv->hasClientId('skill677'));
        $this->assertTrue($inv->hasClientId('back242'));
        $this->assertFalse($inv->hasClientId('skill676'));
        // Caress counts as owned through its upgrade: not sold again
        $this->assertSame(['Buy', 'Locked', 'Owned', 'Owned'], self::buttons($window()->view('')));
        $this->assertThrows(fn () => $window()->act('buy', 'kinjutsu-2'), GameError::class);
        $this->assertSame(10000 - 2999 - 1800, Wallet::tokens($user->id));
    }

    public function test_mothers_day_needs_the_level_and_takes_emblem_prices(): void
    {
        $this->runEvent('mothersday2016');
        $user = User::factory()->create(['account_type' => User::TYPE_EMBLEM]);
        $c = $this->character($user, 'Young Tester', ['level' => 30]);
        Wallet::addTokens($user->id, 5000, 'test');
        $window = fn () => Panels::get('pkg_mothersday', $c->fresh(), $user->fresh());

        $view = $window()->view('');
        $this->assertSame(['Buy', 'Locked', 'Level 60', 'Locked'], self::buttons($view));
        $this->assertStringContainsString('975 tokens', $view['cards'][0]['text']);
        $this->assertThrows(fn () => $window()->act('buy', 'kinjutsu-2'), GameError::class);
        $this->assertSame(5000, Wallet::tokens($user->id));

        $window()->act('buy', 'kinjutsu-0');   // Matriarchal Solicitude, Ninja Emblem price
        $this->assertSame(5000 - 975, Wallet::tokens($user->id));
        // Kindness (level 40) waits for the level even after Solicitude
        $this->assertThrows(fn () => $window()->act('buy', 'kinjutsu-1'), GameError::class);
    }

    public function test_soccer_pet_once_and_jerseys_for_the_ninjas_gender(): void
    {
        $this->runEvent('offer.soccer_packages');
        $user = User::factory()->create();
        $c = $this->character($user, 'Soccer Tester', ['level' => 20, 'gold' => 3500000]);
        $c->forceFill(['gender' => 1])->save();   // a girl (the helper's defaults win over $stats)
        Wallet::addTokens($user->id, 1500, 'test');
        $window = fn () => Panels::get('pkg_soccer', $c->fresh(), $user->fresh());

        $view = $window()->view('ninja');
        $this->assertSame(['pet', 'ninja'], array_column($view['tabs'], 'id'));
        $this->assertSame('set2545', $view['cards'][0]['items'][0]['code']);   // the girl's jersey

        $window()->act('buy', 'pet-0');
        $this->assertSame(500, Wallet::tokens($user->id));
        $this->assertTrue(CharacterPet::where(['character_id' => $c->id, 'pet_id' => 227])->exists());
        $this->assertThrows(fn () => $window()->act('buy', 'pet-0'), GameError::class);

        $window()->act('buy', 'ninja-0');
        $this->assertSame(500000, (int) $c->fresh()->gold);
        $this->assertTrue($c->fresh()->inventory()->hasClientId('set2545'));
        $this->assertSame(['Owned', 'Buy'], self::buttons($window()->view('ninja')));
        // not enough gold for the second jersey
        $this->assertThrows(fn () => $window()->act('buy', 'ninja-1'), GameError::class);
    }
}
