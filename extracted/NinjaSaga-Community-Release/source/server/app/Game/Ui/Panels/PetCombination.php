<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Support\CharacterPresenter;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;
use App\Models\CharacterPet;

/**
 * Pet Combination: 3.3's Easter 2014 dragon combination (Pet Centre, "Pet Combination") on Ninja Sage's
 * PetCombination screen (client gj/ns/PetCombination.swf). The rules are 3.3's own data (pets.json):
 * two combinable dragons (combine_group dragon1..dragon3), each at combine_lv and with combine_maturity
 * MP, cost the sum of their combine_requirement gold (two (I) = 100,000, (I) + (II) = 150,000). Half the
 * time it works (80% while Ninja Sage's 500-token boost runs, 3 hours): both pets go and a random dragon
 * comes, either a combined one of the next tier or a basic one of the same tier (as 3.3 announced it);
 * a failure keeps the pets and halves their MP.
 */
class PetCombination extends Panel
{
    public const RATE = 50;

    public const RATE_BOOSTED = 80;

    public const BOOST_TOKENS = 500;

    public const BOOST_SECONDS = 10800;

    private const BOOST = 'petcombo.boost_until';

    /** 1-4 from combine_group "dragonN", 0 when the pet does not combine. */
    public static function tier(array $data): int
    {
        return preg_match('/^dragon([1-4])$/', (string) ($data['combine_group'] ?? ''), $m) ? (int) $m[1] : 0;
    }

    public static function gold(array $data): int
    {
        return preg_match('/^gold_(\d+)$/', (string) ($data['combine_requirement'] ?? ''), $m) ? (int) $m[1] : 0;
    }

    /** A random dragon for a combination whose highest tier was $tier: the next tier or the same one. */
    public static function result(int $tier): int
    {
        $to = random_int(1, 100) <= 50 ? min(4, $tier + 1) : $tier;
        $pool = [];
        foreach (GameData::get('pets') as $key => $data) {
            if (self::tier((array) $data) === $to && preg_match('/^pet(\d+)$/', (string) $key, $m)) {
                $pool[] = (int) $m[1];
            }
        }
        if ($pool === []) {
            throw new GameError('No dragon of that kind exists.');
        }

        return $pool[random_int(0, count($pool) - 1)];
    }

    /** @return list<int> the level each of the pet's skills opens at (the list's skill slots) */
    private static function skillLevels(int $petId): array
    {
        $out = [];
        for ($i = 0; $i < 6; $i++) {
            $level = \App\Game\Support\PetSkills::level($petId, $i);
            if ($level === PHP_INT_MAX) {
                break;   // the pet has no such skill
            }
            $out[] = max(1, $level);
        }

        return $out;
    }

    /**
     * @param  list<int>  $levels
     * @return list<string> each skill's tooltip as Ninja Sage words it: name, level, cooldown, description
     */
    private static function skillTips(array $data, array $levels): array
    {
        $list = is_array($data['skill'] ?? null) ? $data['skill'] : [];
        $tips = [];
        foreach ($levels as $i => $level) {
            $s = (array) ($list[$i] ?? []);
            $name = (string) ($s['name'] ?? 'Skill ' . ($i + 1));
            // 3.3's descriptions open with the name in bold
            $text = (string) preg_replace('/^<b>.*?<\/b>(<br>)?/i', '', (string) ($s['description'] ?? ''));
            $tips[] = '<b>' . $name . '</b><br>(Skill)<br><br>Level: ' . $level . '<br><font color="#ffcc00">Cooldown: '
                . (int) ($s['cooldown'] ?? 0) . '</font>' . ($text !== '' ? '<br><br>' . $text : '');
        }

        return $tips;
    }

    public function title(): string
    {
        return 'Pet Combination';
    }

    private function boostLeft(): int
    {
        return max(0, (int) State::get($this->c->id, self::BOOST, 0) - now()->getTimestamp());
    }

    public function view(string $tab): array
    {
        $pets = [];
        foreach (CharacterPet::where('character_id', $this->c->id)->orderByDesc('maturity')->orderByDesc('level')->orderBy('id')->get() as $pet) {
            $data = GameData::pet('pet' . $pet->pet_id) ?? [];
            $tier = self::tier($data);
            if ($tier < 1 || $tier > 3) {
                continue;   // only dragons that combine further
            }
            $shown = CharacterPresenter::pet($pet);
            $levels = self::skillLevels((int) $pet->pet_id);
            $pets[] = [
                'pet_id' => (int) $pet->id,
                'pet_name' => (string) $pet->name,
                'kind' => (string) ($data['name'] ?? $pet->name),
                'pet_level' => (int) $pet->level,
                'pet_mp' => (int) $pet->maturity,
                'req_level' => (int) ($data['combine_lv'] ?? 20),
                'req_mp' => (int) ($data['combine_maturity'] ?? 100),
                'gold' => self::gold($data),
                'swf' => $shown['swfName'],
                'cls' => $shown['clsName'],
                'skills' => $shown['skills'],
                'skill_levels' => $levels,
                'skill_tips' => self::skillTips($data, $levels),
            ];
        }
        $boost = $this->boostLeft();
        // the dragons a combination can give, by tier (the reward list: Ninja Sage's DragonHuntReward screen)
        $ranks = ['rank_i' => [], 'rank_ii' => [], 'rank_iii' => [], 'rank_iv' => []];
        foreach (GameData::get('pets') as $key => $data) {
            $tier = self::tier((array) $data);
            if ($tier > 0) {
                $ranks[array_keys($ranks)[$tier - 1]][] = (string) $key;
            }
        }

        return ['ns' => [
            'ranks' => array_map(fn (array $keys) => $this->icons($keys), $ranks),
            'pets' => $pets,
            'boost' => $boost,
            'boost_price' => self::BOOST_TOKENS,
            'rate' => $boost > 0 ? self::RATE_BOOSTED : self::RATE,
            'gold' => (int) $this->c->gold,
            'tokens' => Wallet::tokens((int) $this->user->id),
        ]];
    }

    public function act(string $action, string $arg): array
    {
        return match ($action) {
            'combine' => $this->combine($arg),
            'boost' => $this->boost(),
            default => throw new GameError('Invalid request.'),
        };
    }

    private function combine(string $arg): array
    {
        if (!preg_match('/^(\d+)-(\d+)$/', $arg, $m) || $m[1] === $m[2]) {
            throw new GameError('Choose two different pets.');
        }
        $pets = CharacterPet::where('character_id', $this->c->id)->whereIn('id', [(int) $m[1], (int) $m[2]])->lockForUpdate()->get();
        if ($pets->count() !== 2) {
            throw new GameError('Pet not found.');
        }
        if (GameDb::table('gj_pet_villa')->where('character_id', $this->c->id)->whereIn('pet_id', $pets->pluck('id'))->exists()) {
            throw new GameError('A pet in the Pet Villa cannot be combined. Check it out first.');
        }
        $gold = 0;
        $tier = 0;
        foreach ($pets as $pet) {
            $data = GameData::pet('pet' . $pet->pet_id) ?? [];
            $t = self::tier($data);
            if ($t < 1 || $t > 3) {
                throw new GameError($pet->name . ' cannot be combined.');
            }
            if ((int) $pet->level < (int) ($data['combine_lv'] ?? 20) || (int) $pet->maturity < (int) ($data['combine_maturity'] ?? 100)) {
                throw new GameError('Pet is not mature enough: both pets need level ' . (int) ($data['combine_lv'] ?? 20) . ' and ' . (int) ($data['combine_maturity'] ?? 100) . ' MP.');
            }
            $gold += self::gold($data);
            $tier = max($tier, $t);
        }
        Wallet::spend($this->c, $gold, 0, 'pet_combination');

        if (random_int(1, 100) > ($this->boostLeft() > 0 ? self::RATE_BOOSTED : self::RATE)) {
            $lost = [];
            foreach ($pets as $pet) {
                $lost[(string) $pet->id] = (int) $pet->maturity - intdiv((int) $pet->maturity, 2);
                $pet->forceFill(['maturity' => intdiv((int) $pet->maturity, 2)])->save();
            }

            return ['spent' => true, 'client' => ['success' => false, 'lost' => $lost]];
        }

        $removed = $pets->pluck('id')->map(fn ($id) => (int) $id)->all();
        CharacterPet::whereIn('id', $removed)->delete();
        $result = self::result($tier);

        return ['granted' => Rewards::grant($this->c, ['pet' . $result], 'pet_combination'), 'client' => ['success' => true, 'pet' => 'pet' . $result, 'removed' => $removed]];
    }

    private function boost(): array
    {
        if ($this->boostLeft() > 0) {
            throw new GameError('The boost is already running.');
        }
        Wallet::spend($this->c, 0, self::BOOST_TOKENS, 'pet_combination.boost');
        State::put($this->c->id, self::BOOST, now()->getTimestamp() + self::BOOST_SECONDS);

        return ['spent' => true, 'message' => 'The combine rate is boosted to ' . self::RATE_BOOSTED . '% for 3 hours.'];
    }
}
