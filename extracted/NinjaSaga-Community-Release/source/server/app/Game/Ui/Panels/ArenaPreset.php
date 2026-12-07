<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Ui\Panel;
use App\Models\CharacterPet;

/**
 * Arena Preset (Ninja Sage ArenaPreset, the Preset of its Arena village): four saved sets of gear,
 * jutsu and pet. Ninja Sage picks the one its Shadow War defends with; this Arena is fought live, so
 * a preset is put on: Use dresses the ninja in it (the client, the way the Gear menu does, saved by
 * CharacterDAO.equipCharacter, which checks every piece; the pet the way the Pets menu does, by
 * CharacterDAO.activatePet / deactivatePet), Save (Ninja Sage's Edit button) keeps what the ninja has
 * on now. Ninja Sage's hair and colours stay out: 3.3 sells every hair change.
 */
class ArenaPreset extends Panel
{
    public const SLOTS = 4;

    public function title(): string
    {
        return 'Arena Preset';
    }

    public function hubCard(): ?array
    {
        return $this->card([], $this->title(), 'Save up to four sets of gear, jutsu and pet and switch between them in one click.',
            $this->button('Open', '@open', $this->key));
    }

    /** What the ninja has on now, in client ids ("" = nothing; pet = the client's pet id, its row). */
    private function current(): array
    {
        $c = GameDb::table('characters')->where('id', $this->c->id)->first(['equipped_body_set', 'equipped_weapon', 'equipped_back_item', 'equipped_accessory', 'equipped_skills']);
        $id = fn (string $prefix, $n) => (int) $n > 0 ? $prefix . (int) $n : '';
        $skills = array_values(array_filter(array_map('intval', explode(',', (string) $c->equipped_skills))));
        $pet = CharacterPet::where('character_id', $this->c->id)->where('equipped', true)->value('id');

        return [
            'set' => $id('set', $c->equipped_body_set), 'weapon' => $id('wpn', $c->equipped_weapon),
            'back' => $id('back', $c->equipped_back_item), 'accessory' => $id('acsy', $c->equipped_accessory),
            'skills' => array_map(fn ($s) => 'skill' . $s, $skills), 'pet' => $pet ? (string) $pet : '',
        ];
    }

    /** Same gear, the same pet and the same jutsu (in any order). */
    private static function same(array $a, array $b): bool
    {
        foreach (['set', 'weapon', 'back', 'accessory', 'pet'] as $k) {
            if ((string) ($a[$k] ?? '') !== (string) ($b[$k] ?? '')) {
                return false;
            }
        }
        $x = array_map('strval', (array) ($a['skills'] ?? []));
        $y = array_map('strval', (array) ($b['skills'] ?? []));
        sort($x);
        sort($y);

        return $x === $y;
    }

    /** The preset's pieces in words, for the row's tooltip. */
    private function words(array $d): string
    {
        $gender = (int) $this->c->gender;
        $name = fn (?array $row, string $id) => $id === '' ? 'none' : (string) ($row['name'] ?? $id);
        $jutsu = array_map(fn ($s) => (string) (GameData::skill($s)['name'] ?? $s), (array) ($d['skills'] ?? []));
        $pet = ($d['pet'] ?? '') === '' ? null : CharacterPet::where('character_id', $this->c->id)->whereKey((int) $d['pet'])->first(['pet_id', 'name']);
        $petName = $pet === null ? (($d['pet'] ?? '') === '' ? 'none' : 'a pet you no longer have')
            : ((string) $pet->name !== '' ? (string) $pet->name : (string) (GameData::pet('pet' . $pet->pet_id)['name'] ?? 'Pet'));

        return 'Weapon: ' . $name(GameData::weapon((string) $d['weapon']), (string) $d['weapon'])
            . "\nClothing: " . $name(GameData::bodySet((string) $d['set'], $gender), (string) $d['set'])
            . "\nBack item: " . $name(GameData::backItem((string) $d['back']), (string) $d['back'])
            . "\nAccessory: " . $name(GameData::accessory((string) $d['accessory']), (string) $d['accessory'])
            . "\nPet: " . $petName
            . "\nJutsu: " . ($jutsu ? implode(', ', $jutsu) : 'none');
    }

    public function view(string $tab): array
    {
        $now = $this->current();
        $rows = GameDb::table('character_presets')->where('character_id', $this->c->id)->get()->keyBy('slot');
        $presets = [];
        $using = '';
        for ($slot = 0; $slot < self::SLOTS; $slot++) {
            $r = $rows[$slot] ?? null;
            $data = $r ? (array) json_decode((string) $r->data, true) : null;
            $used = $data !== null && self::same($data, $now);
            $name = $r ? (string) $r->name : 'Preset ' . ($slot + 1);
            if ($used && $using === '') {
                $using = $name;
            }
            $presets[] = ['slot' => $slot, 'name' => $name, 'saved' => $data !== null, 'used' => $used && $using === $name,
                'data' => $data, 'tip' => $data !== null ? $this->words($data) : 'Empty. Save keeps the gear, jutsu and pet you have on now here.'];
        }
        $ns = ['presets' => $presets, 'current' => $using];

        return $tab === 'ns' ? ['ns' => $ns] : ['info' => 'Four saved sets of gear, jutsu and pet.', 'cards' => [], 'actions' => []];
    }

    /** save "2": the gear and jutsu on now go into preset 3. */
    public function act(string $action, string $arg): array
    {
        if ($action !== 'save' || !ctype_digit($arg) || (int) $arg >= self::SLOTS) {
            throw new GameError('Invalid request.');
        }
        $slot = (int) $arg;
        $now = $this->current();
        if ($now['weapon'] === '' && $now['set'] === '') {
            throw new GameError('Put on your gear first.');
        }
        $name = (string) (GameDb::table('character_presets')->where(['character_id' => $this->c->id, 'slot' => $slot])->value('name') ?: 'Preset ' . ($slot + 1));
        GameDb::table('character_presets')->updateOrInsert(['character_id' => $this->c->id, 'slot' => $slot],
            ['name' => $name, 'data' => json_encode($now), 'updated_at' => now()]);

        return ['message' => $name . ' now holds the gear, jutsu and pet you have on.'];
    }
}
