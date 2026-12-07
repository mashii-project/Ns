<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\EventDrops;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Leveling;
use App\Game\Support\Ledger;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;

/**
 * EudemonGarden.* — the old Hunting House (hunting_house, OldHuntingHouse): fixed rooms
 * of bosses, a few battles per room per day, more for tokens. Settings: config game.eudemon.
 */
class EudemonService
{
    private const STATE = 'eudemon.used';   // {day: Y-m-d, rooms: {room: battles used}}

    /** EudemonGarden.getHuntingStatus(key) -> result.room [{boss, rank, rewards, status, time, xp, gold}] */
    public function getHuntingStatus(Context $ctx): array
    {
        $c = $ctx->character();
        $max = $this->dailyBattles($ctx);
        $used = $this->used($c);
        $rooms = [];
        foreach ($this->rooms() as $i => [$bosses, $rank]) {
            [$xp, $gold] = $this->xpGold($c, $bosses);
            $rooms[] = [
                'boss' => $bosses,
                'rank' => (int) $rank,
                'rewards' => array_map(fn ($m) => 'item_' . $m, array_slice(array_unique(array_merge(self::magatamaOf((int) $rank), $this->materials($bosses))), 0, 6)),
                'status' => 1,
                'time' => max(0, $max - (int) ($used[$i] ?? 0)),
                'xp' => \App\Game\Support\MissionRewards::battleXp($xp),   // with the weekend Double XP, as a win pays it
                'gold' => $gold,
            ];
        }

        return ['status' => 1, 'result' => ['room' => $rooms], 'q7' => '', 'q7f' => ''];
    }

    /** EudemonGarden.buyHuntingTime(key, room, hash(room)) — the room's battles back for tokens. */
    public function buyHuntingTime(Context $ctx): array
    {
        $c = $ctx->character();
        $room = $this->room($ctx->int(1, 0, 999));
        if (!$ctx->signed((string) $room, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        $max = $this->dailyBattles($ctx);
        GameDb::transaction(function () use ($c, $room) {
            $used = $this->used($c);
            if ((int) ($used[$room] ?? 0) === 0) {
                throw new GameError('You still have all your battles for today.');
            }
            Wallet::spend($c, 0, (int) config('game.eudemon.extra_tokens'), 'eudemon.refill.' . $room);
            $used[$room] = 0;
            $this->save($c, $used);
        });

        return ['status' => 1, 'get_times' => $max, 'update_inventory' => Rewards::updateBlock($c, ['add_item_id' => [], 'pets' => [], 'xp' => 0])];
    }

    /** EudemonGarden.startHunting(key, room, check, hash(room + bosses), check2, "enemyA,enemyB") */
    public function startHunting(Context $ctx): array
    {
        $c = $ctx->character();
        $room = $this->room($ctx->int(1, 0, 999));
        $bossStr = $ctx->str(5, 60);
        if (!$ctx->signed($room . $bossStr, (string) $ctx->arg(3, ''))) {
            throw new GameError('Invalid request.');
        }
        [$bosses] = $this->rooms()[$room];
        if ($bossStr !== implode(',', $bosses)) {
            throw new GameError('This boss is not in this room.');
        }
        foreach ($bosses as $id) {
            if ((int) $c->level < (int) (GameData::get('enemies')[$id]['minLevel'] ?? 1)) {
                throw new GameError('Your level is too low for this boss.');
            }
        }
        $max = $this->dailyBattles($ctx);
        GameDb::transaction(function () use ($c, $room, $max) {
            $used = $this->used($c);
            if ((int) ($used[$room] ?? 0) >= $max) {
                throw new GameError('You have used all chances today.');
            }
            $used[$room] = (int) ($used[$room] ?? 0) + 1;
            $this->save($c, $used);
        });

        return ['status' => 1, 'startBattleId' => BattleGuard::start($c, 'eudemon', (string) $room)];
    }

    /**
     * EudemonGarden.finishHunting(key, room, itemsUsed, result 0 win / 1 lose, hash(room + result), logVer, startBattleId, log, logHash)
     * -> reward ["xp_N", "gold_N", "item_N"...], reward_get (Battle.getBossRewardResponse02)
     */
    public function finishHunting(Context $ctx): array
    {
        $c = $ctx->character();
        $room = $this->room($ctx->int(1, 0, 999));
        $result = $ctx->int(3, 0, 1);
        if (!$ctx->signed($room . $result, (string) $ctx->arg(4, ''))) {
            throw new GameError('Invalid request.');
        }
        $none = ['status' => 1, 'reward' => [], 'reward_get' => []];
        $used = CharacterService::consumeItems($c, $c->inventory(), $ctx->list(2, 200));
        $won = $result === 0;
        if ($won) {
            RecruitService::endParty($c);   // the client empties its party after every won boss battle
        }
        // The panel does not get a battle id of its own (Central.main.startBattleId is the last mission's).
        if (BattleGuard::finishAny($c, 'eudemon', $won ? 4.0 : 0.0) !== (string) $room || !$won
            || !\App\Game\Support\BattleAudit::check($ctx, $c, 'eudemon', (string) $room, 5)) {
            return $none;
        }
        [$bosses] = $this->rooms()[$room];
        [$xp, $gold] = $this->xpGold($c, $bosses);
        if ((int) $c->rank >= Character::RANK_TUTOR) {
            $xp = 0;
        }
        // the Divine Tree's XP & Gold bonus of battles, and the weekend Double XP
        $xp = \App\Game\Support\MissionRewards::battleXp(\App\Game\Ui\Panels\DivineTree::boost($c, $xp));
        $gold = \App\Game\Ui\Panels\DivineTree::boost($c, $gold);
        $materials = $this->materials($bosses);
        $per = (int) config('game.eudemon.drops_per_boss')[$ctx->user()->isPremium() ? 1 : 0];
        $drops = [];
        for ($i = 0; $materials && $i < $per * count($bosses); $i++) {
            $drops[] = 'item' . $materials[random_int(0, count($materials) - 1)];
        }
        // a Justice Badge (the Justice Badge exchange)
        $badges = \App\Game\Ui\Panels\JusticeBadge::drop($c);
        [, $rank] = $this->rooms()[$room];
        // everything is given; the reply lists the first 10 (MissionResult has 10 reward icons)
        $drops = array_merge(EventDrops::roll('eudemon'), $badges, self::magatama((int) $rank), $drops);

        $got = GameDb::transaction(function () use ($c, $room, $xp, $gold, $drops, $used) {
            Wallet::addGold($c, $gold, 'eudemon.' . $room);
            Leveling::addXp($c, $xp);
            $got = [];
            foreach ($drops as $id) {
                if ($p = Inventory::parse($id)) {
                    $c->inventory()->add($p[0], $p[1]);
                    $got[] = 'item_' . $p[1];
                }
            }
            Ledger::record($c, 'eudemon.reward.' . $room, 0, 0, array_merge($got, $used));

            return $got;
        });

        $shown = array_slice($got, 0, HuntingService::MAX_ICONS);

        return ['status' => 1, 'reward' => array_merge(['xp_' . $xp, 'gold_' . $gold], $shown), 'reward_get' => $shown];
    }

    // ---------------------------------------------------------------------

    private function rooms(): array
    {
        return array_values((array) config('game.eudemon.rooms'));
    }

    private function room(int $i): int
    {
        if (!isset($this->rooms()[$i])) {
            throw new GameError('Unknown room.');
        }

        return $i;
    }

    private function dailyBattles(Context $ctx): int
    {
        return (int) config('game.eudemon.battles')[$ctx->user()->isPremium() ? 1 : 0];
    }

    private function used(Character $c): array
    {
        $s = (array) State::get($c->id, self::STATE, []);

        return ($s['day'] ?? null) === now()->toDateString() ? (array) ($s['rooms'] ?? []) : [];
    }

    private function save(Character $c, array $used): void
    {
        State::put($c->id, self::STATE, ['day' => now()->toDateString(), 'rooms' => $used]);
    }

    /** [xp, gold] of a win: the bosses' own + per level, as the panel shows them. */
    private function xpGold(Character $c, array $bosses): array
    {
        $xp = $gold = 0;
        foreach ($bosses as $id) {
            $b = GameData::get('enemies')[$id] ?? [];
            $xp += (int) ($b['xp'] ?? 0) + (int) config('game.eudemon.xp_per_level') * (int) $c->level;
            $gold += (int) ($b['gold'] ?? 0) + (int) config('game.eudemon.gold_per_level') * (int) $c->level;
        }

        return [$xp, $gold];
    }

    /** @return int[] material item numbers the bosses drop */
    /** The magatama a room of this rank can give (numbers, for the room's reward icons). */
    private static function magatamaOf(int $rank): array
    {
        $cfg = (array) config('game.eudemon.magatama');
        $ids = array_filter([$cfg['by_rank'][$rank] ?? null, $rank >= 5 ? ($cfg['rare'][0] ?? null) : null]);

        return array_map(fn ($id) => (int) substr((string) $id, 4), array_values($ids));
    }

    /** A win's magatama for the Blacksmith House: ["item904", ...]. */
    public static function magatama(int $rank): array
    {
        $cfg = (array) config('game.eudemon.magatama');
        $id = $cfg['by_rank'][$rank] ?? null;
        if ($id === null) {
            return [];
        }
        $out = [$id];
        if (random_int(1, 100) <= (int) ($cfg['extra_chance'] ?? 0)) {
            $out[] = $id;
        }
        [$rare, $chance] = array_pad((array) ($cfg['rare'] ?? []), 2, 0);
        if ($rank >= 5 && $rare && random_int(1, 100) <= (int) $chance) {
            $out[] = $rare;
        }

        return $out;
    }

    private function materials(array $bosses): array
    {
        $out = [];
        foreach ($bosses as $id) {
            foreach (array_filter(explode(',', (string) (GameData::get('enemies')[$id]['material'] ?? ''))) as $m) {
                $out[] = (int) $m;
            }
        }

        return array_values(array_unique($out));
    }
}
