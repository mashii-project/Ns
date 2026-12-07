<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameData;
use App\Game\Ui\Panel;
use App\Models\Character;

/**
 * Encyclopedia (Ninja Sage Panels.Encyclopedia and its screens Items, Skills, NPCs, Pets, Enemies and
 * Effects; the building of its village, Event Menu > Main Features here). The client lists the game's
 * own data (items, jutsu, pets, enemies); this window adds what only Ninja Sage's data has: the buff
 * and debuff list, the NPCs and the battle backgrounds (gamedata ns/encyclopedia.json,
 * tools/ninjasage/port_encyclopedia.py).
 *
 * The Enemies screen fights up to three enemies as a practice battle (Ninja Sage's TEST_MATCH):
 * EASY / NORMAL / HARD scale the enemies (client), nothing is paid and nothing counts.
 */
class Encyclopedia extends Panel
{
    /** Ninja Sage's difficulties (Encyclopedia_Enemy.setDifficulty): name => enemy stat multiplier */
    public const DIFFICULTY = ['EASY' => 0.7, 'NORMAL' => 1.0, 'HARD' => 1.2];

    public const MAX_ENEMIES = 3;

    /**
     * Entries of the data library that are not in the game: their file is in no client source and no
     * web archive (two weapons, a costume, a material) or they stand for another player's ninja (the
     * Random Player Character enemies), and nothing gives them. The lists leave them out, where they
     * would be an empty box. tools/assets/audit.mjs reports an entry without its file unless it is
     * listed here, and a listed entry whose files turned up.
     */
    public const HIDDEN = ['wpn775', 'wpn9999999', 'wpn1765', 'set1844', 'set1845', 'item706', 'enemy216', 'enemy217', 'enemy218'];

    /** HIDDEN plus every staff or test entry of the data (Dev's Weapon, tester jutsu, ...). */
    public static function hidden(): array
    {
        static $list = null;
        if ($list === null) {
            $list = self::HIDDEN;
            foreach (['weapons', 'skills', 'back_items', 'accessories', 'pets', 'hairs', 'body_sets_boy', 'body_sets_girl', 'items'] as $set) {
                foreach (GameData::get($set) as $id => $x) {
                    $text = (string) ($x['name'] ?? '') . ' ' . (string) ($x['description'] ?? '');
                    if (!empty($x['gj_blocked']) || preg_match('/\b(dev|developer|tester|testing|admin|debug)\b/i', $text)) {
                        $list[] = (string) $id;
                    }
                }
            }
            $list = array_values(array_unique($list));
        }

        return $list;
    }

    public function title(): string
    {
        return 'Encyclopedia';
    }

    public function hubCard(): ?array
    {
        return $this->card([], $this->title(), 'Every item, jutsu, pet, NPC, enemy and effect of the game.', $this->button('Open', '@open', $this->key));
    }

    public static function data(): array
    {
        static $data = null;

        return $data ??= (array) json_decode((string) @file_get_contents(GameData::dir() . '/ns/encyclopedia.json'), true);
    }

    public function view(string $tab): array
    {
        $d = self::data();
        $ns = [
            'npcs' => array_values((array) ($d['npcs'] ?? [])),
            'effects' => ['buffs' => array_values((array) ($d['effects']['buffs'] ?? [])), 'debuffs' => array_values((array) ($d['effects']['debuffs'] ?? []))],
            'backgrounds' => array_values((array) ($d['background'] ?? [])),
            'difficulty' => array_map(fn ($name, $m) => ['name' => $name, 'multiplier' => $m], array_keys(self::DIFFICULTY), self::DIFFICULTY),
            'hidden' => self::hidden(),
        ];

        return $tab === 'ns' ? ['ns' => $ns] : ['info' => 'Every item, jutsu, pet, NPC, enemy and effect of the game.', 'cards' => [], 'actions' => []];
    }

    /**
     * practice "1.2.3-1047-HARD" (enemy1, enemy2 and enemy3 on mission_1047's battlefield; GjUi
     * arguments are letters, digits, "_", "." and "-"): the battle the client starts.
     */
    public function act(string $action, string $arg): array
    {
        if ($action !== 'practice') {
            throw new GameError('Invalid request.');
        }
        [$list, $bg, $level] = explode('-', $arg) + ['', '', 'NORMAL'];
        $nums = array_values(array_filter(explode('.', $list), 'strlen'));
        if ($nums === [] || count($nums) > self::MAX_ENEMIES) {
            throw new GameError('Choose one to three enemies.');
        }
        $enemies = [];
        foreach ($nums as $n) {
            $id = 'enemy' . $n;
            if (!ctype_digit($n) || !isset(GameData::get('enemies')[$id]) || in_array($id, self::HIDDEN, true)) {
                throw new GameError('This enemy is not available.');
            }
            $enemies[] = $id;
        }
        $bg = 'mission_' . $bg;
        if (!in_array($bg, (array) (self::data()['background'] ?? []), true)) {
            throw new GameError('This battlefield is not available.');
        }
        if (!isset(self::DIFFICULTY[$level])) {
            throw new GameError('Invalid request.');
        }
        BattleGuard::start($this->c, 'practice', implode(',', $enemies));

        return ['battle' => ['enemies' => $enemies, 'bg' => 1, 'nsbg' => "gj/ns/bg/$bg.swf",
            'practice' => ['difficulty' => $level, 'multiplier' => self::DIFFICULTY[$level]]]];
    }

    /**
     * ItemDAO.getBossReward of a practice battle: nothing to pay, and not a rewarded battle for the
     * anti-cheat counts (the hourly cap, the play-pattern log). Null when the battle is another one.
     */
    public static function bossReward(Context $ctx, Character $c, array $bosses, bool $won): ?array
    {
        $live = BattleGuard::peek($c);
        if (!$live || $live['kind'] !== 'practice') {
            return null;
        }
        BattleGuard::drop($c, 'practice');

        return ['status' => 1, 'reward' => [], 'reward_get' => []];
    }
}
