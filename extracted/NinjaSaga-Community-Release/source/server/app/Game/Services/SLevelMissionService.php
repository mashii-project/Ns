<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\EventDrops;
use App\Game\Events\EventEnergy;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Leveling;
use App\Game\Support\Ledger;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\User;

/**
 * SLevelMission.* — the S-grade missions (Mission Room "Grade S" -> Panel_80level_mission_map):
 * five stages of chapter 1 played in order with mission energy. Settings: config game.slevel.
 */
class SLevelMissionService
{
    private const ENERGY = 'slevel';
    private const CLEARED = 'slevel.cleared';    // stages cleared (0-5)
    private const ADVANCED_RAMEN = 900;
    private const RAMEN = 899;

    /** SLevelMission.getBattleStatus(key) -> remain_energy, energy_refill_remain, result {chapter_status, mission_status} */
    public function getBattleStatus(Context $ctx): array
    {
        $c = $ctx->character();
        $e = EventEnergy::status($c, $ctx->user(), self::ENERGY, $this->energyCfg(), 'always');

        return [
            'status' => 1,
            'remain_energy' => $e['n'],
            'energy_refill_remain' => $e['refill'],
            'result' => $this->chapter($c),
            'slf' => '',
        ];
    }

    /** SLevelMission.getChapterStatus(key) — the Mission Room list asks before opening the map. */
    public function getChapterStatus(Context $ctx): array
    {
        return ['status' => 1, 'result' => $this->chapter($ctx->character())];
    }

    /** SLevelMission.startMission(key, "msn274", hash) — energy for the stage; the mission follows. */
    public function startMission(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->str(1, 20, '/^msn\d+$/');
        if (!$ctx->signed($id, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        $i = $this->stageOf($id);
        [, $energy] = $this->stages()[$i];
        $mission = \App\Game\Support\GameData::mission($id);
        if ((int) $c->level < (int) ($mission['level'] ?? 0)) {
            throw new GameError('Level not enough.');
        }
        if ($i > (int) State::get($c->id, self::CLEARED, 0)) {
            throw new GameError('Clear the stages before this one first.');
        }
        EventEnergy::spend($c, $ctx->user(), self::ENERGY, $this->energyCfg(), 'always', (int) $energy);
        BattleGuard::start($c, 'smission', $id);

        return ['status' => 1, 'slf' => ''];
    }

    /**
     * SLevelMission.finishMission(key, "msn274", itemsUsed, 0 win / 1 lose, hash(id + result + items))
     * -> update_inventory.add_item_id [prize, "xpN", "goldN"], reward_list (Mission.getSGradeResponse)
     */
    public function finishMission(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->str(1, 20, '/^msn\d+$/');
        $items = $ctx->list(2, 200);
        $result = $ctx->int(3, 0, 1);
        if (!$ctx->signed($id . $result . implode(',', $items), (string) $ctx->arg(4, ''))) {
            throw new GameError('Invalid request.');
        }
        $i = $this->stageOf($id);
        $used = CharacterService::consumeItems($c, $c->inventory(), $items);
        $won = $result === 0;
        $sync = fn () => ['status' => 1, 'reward_list' => $this->rewardList(), 'update_inventory' => Rewards::updateBlock($c->fresh(), ['add_item_id' => [], 'pets' => [], 'xp' => 0]) + ['xp' => (int) $c->fresh()->xp]];
        if (BattleGuard::finishAny($c, 'smission', $won ? 8.0 : 0.0) !== $id || !$won) {
            return $sync();
        }
        \App\Game\Pass\SeasonPass::battleWon($c, 'smission', $id);
        [, , $gold, $xp] = $this->stages()[$i];
        // the Divine Tree's XP & Gold bonus of battles, and the weekend Double XP
        $xp = \App\Game\Support\MissionRewards::battleXp(\App\Game\Ui\Panels\DivineTree::boost($c, $xp));
        $gold = \App\Game\Ui\Panels\DivineTree::boost($c, $gold);
        if ((int) $c->rank >= Character::RANK_TUTOR) {
            $xp = 0;
        }
        $prize = $this->prize();
        $stones = EventDrops::roll('slevel');

        $granted = GameDb::transaction(function () use ($c, $i, $id, $gold, $xp, $prize, $stones, $used) {
            Wallet::addGold($c, $gold, 'slevel.' . $id);
            Leveling::addXp($c, $xp);
            $g = Rewards::grant($c, array_merge([$prize], $stones), 'slevel.' . $id);
            State::update($c->id, self::CLEARED, fn ($n) => max((int) $n, $i + 1), 0);
            Ledger::record($c, 'slevel.finish.' . $id, 0, 0, $used);

            return $g;
        });

        $block = Rewards::updateBlock($c, $granted);
        $block['add_item_id'] = array_merge([$granted['add_item_id'][0] ?? $prize, 'xp' . $xp, 'gold' . $gold], array_slice($granted['add_item_id'], 1));
        $block['xp'] = (int) $c->fresh()->xp;

        return ['status' => 1, 'reward_list' => $this->rewardList(), 'update_inventory' => $block];
    }

    /** SLevelMission.useRamen(key, 1 = Advanced Ramen (full) / 2 = Ramen (+10), hash) */
    public function useRamen(Context $ctx): array
    {
        $c = $ctx->character();
        $type = $ctx->int(1, 1, 2);
        if (!$ctx->signed((string) $type, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        $cfg = $this->energyCfg();
        $item = $type === 1 ? self::ADVANCED_RAMEN : self::RAMEN;
        GameDb::transaction(function () use ($c, $ctx, $cfg, $type, $item) {
            $e = EventEnergy::status($c, $ctx->user(), self::ENERGY, $cfg, 'always');
            if ($e['n'] >= $e['max']) {
                throw new GameError('Full Energy');
            }
            [$cat, $num] = Inventory::parse('item' . $item);
            if (!$c->inventory()->has($cat, $num)) {
                throw new GameError('You do not have this ramen.');
            }
            $c->inventory()->remove($cat, $num);
            if ($type === 1) {
                EventEnergy::fill($c, $ctx->user(), self::ENERGY, $cfg, 'always');
            } else {
                EventEnergy::add($c, $ctx->user(), self::ENERGY, $cfg, 'always', min(10, $e['max'] - $e['n']));
            }
        });

        return ['status' => 1, 'update_inventory' => ['remove_item_id' => ['item' . $item]]];
    }

    /** SLevelMission.buyBigRamen(key, 1-5, hash) — Advanced Ramen for tokens. */
    public function buyBigRamen(Context $ctx): array
    {
        $c = $ctx->character();
        $n = $ctx->int(1, 1, 5);
        if (!$ctx->signed((string) $n, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        $granted = GameDb::transaction(function () use ($c, $n) {
            Wallet::spend($c, 0, $n * (int) config('game.slevel.ramen_tokens'), 'slevel.ramen');

            return Rewards::grant($c, ['item' . self::ADVANCED_RAMEN . ($n > 1 ? '_' . $n : '')], 'slevel.ramen');
        });
        $block = Rewards::updateBlock($c, $granted);
        $block['showPopup'] = false;

        return ['status' => 1, 'update_inventory' => $block];
    }

    // ---------------------------------------------------------------------

    private function energyCfg(): array
    {
        $max = (int) config('game.slevel.energy');

        return ['hearts' => [$max, $max], 'refill_seconds' => (int) config('game.slevel.refill_seconds'),
            'no_energy' => 'Energy not enough'];
    }

    private function stages(): array
    {
        return array_values((array) config('game.slevel.stages'));
    }

    private function stageOf(string $id): int
    {
        foreach ($this->stages() as $i => $s) {
            if ($s[0] === $id) {
                return $i;
            }
        }
        throw new GameError('This is not an S-grade mission.');
    }

    /** chapter_status 1 = chapter 1 open (2 = finished), mission_status = stages cleared. */
    private function chapter(Character $c): array
    {
        $cleared = (int) State::get($c->id, self::CLEARED, 0);

        return ['chapter_status' => $cleared >= count($this->stages()) ? 2 : 1, 'mission_status' => min($cleared, count($this->stages()))];
    }

    private function prize(): string
    {
        $list = (array) config('game.slevel.rewards');
        $roll = random_int(1, max(1, array_sum(array_column($list, 1))));
        foreach ($list as [$item, $w]) {
            if (($roll -= (int) $w) <= 0) {
                return (string) $item;
            }
        }

        return (string) $list[0][0];
    }

    private function rewardList(): array
    {
        return array_map(fn ($r) => (string) $r[0], (array) config('game.slevel.rewards'));
    }
}
