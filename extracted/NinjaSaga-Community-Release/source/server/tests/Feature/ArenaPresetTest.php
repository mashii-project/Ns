<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Support\GameDb;
use App\Game\Ui\NsEventMenu;
use App\Game\Ui\Panels;
use App\Models\CharacterPet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Arena Preset (Ninja Sage ArenaPreset): four saved sets of gear, jutsu and pet. */
class ArenaPresetTest extends TestCase
{
    use RefreshDatabase;

    public function test_presets_save_the_gear_on_now_and_know_which_is_worn(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Quick Changer', ['level' => 40]);
        GameDb::table('characters')->where('id', $c->id)->update(['equipped_body_set' => 1, 'equipped_weapon' => 1, 'equipped_back_item' => 0,
            'equipped_accessory' => 0, 'equipped_skills' => '1,2']);
        $panel = fn () => Panels::get('arenapreset', $c->fresh(), $user->fresh());

        $ns = $panel()->view('ns')['ns'];
        $this->assertCount(4, $ns['presets']);
        $this->assertSame(['Preset 1', false, false], [$ns['presets'][0]['name'], $ns['presets'][0]['saved'], $ns['presets'][0]['used']]);
        $this->assertSame('', $ns['current']);

        $panel()->act('save', '1');
        $ns = $panel()->view('ns')['ns'];
        $this->assertSame(['set' => 'set1', 'weapon' => 'wpn1', 'back' => '', 'accessory' => '', 'skills' => ['skill1', 'skill2'], 'pet' => ''], $ns['presets'][1]['data']);
        $this->assertTrue($ns['presets'][1]['used']);
        $this->assertSame('Preset 2', $ns['current']);
        $this->assertStringContainsString('Back item: none', $ns['presets'][1]['tip']);
        $this->assertStringContainsString('Pet: none', $ns['presets'][1]['tip']);

        // the pet is part of a preset (Ninja Sage's presets hold one): another pet out, another preset
        $pet = CharacterPet::create(['character_id' => $c->id, 'pet_id' => 5, 'name' => 'Suki', 'level' => 30, 'xp' => 0, 'maturity' => 100, 'equipped' => true, 'skills' => '']);
        $this->assertFalse($panel()->view('ns')['ns']['presets'][1]['used']);
        $panel()->act('save', '2');
        $ns = $panel()->view('ns')['ns'];
        $this->assertSame((string) $pet->id, $ns['presets'][2]['data']['pet']);
        $this->assertTrue($ns['presets'][2]['used']);
        $this->assertStringContainsString('Pet: Suki', $ns['presets'][2]['tip']);
        $pet->delete();
        $ns = $panel()->view('ns')['ns'];
        $this->assertStringContainsString('Pet: a pet you no longer have', $ns['presets'][2]['tip']);
        $this->assertTrue($ns['presets'][1]['used']);

        // other gear on: the preset is not worn any more; the same jutsu in another order still match
        GameDb::table('characters')->where('id', $c->id)->update(['equipped_skills' => '2,1']);
        $this->assertTrue($panel()->view('ns')['ns']['presets'][1]['used']);
        GameDb::table('characters')->where('id', $c->id)->update(['equipped_weapon' => 2]);
        $ns = $panel()->view('ns')['ns'];
        $this->assertFalse($ns['presets'][1]['used']);
        $this->assertSame('', $ns['current']);

        foreach (['4', '-1', 'x', ''] as $bad) {
            $this->assertThrows(fn () => $panel()->act('save', $bad), GameError::class);
        }
        $this->assertThrows(fn () => $panel()->act('use', '1'), GameError::class);

        // Event Menu > Main Features with Ninja Sage's Preset button
        $entry = collect(NsEventMenu::data($c, $user)['features'])->firstWhere('open', 'gjui:arenapreset');
        $this->assertSame(['Arena Preset', 'gj/icons/ns_arena_preset.png'], [$entry['name'], $entry['img']]);
    }
}
