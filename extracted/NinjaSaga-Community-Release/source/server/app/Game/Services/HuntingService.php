<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Leveling;
use App\Game\Support\Ledger;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use Illuminate\Support\Facades\Log;

/**
 * Hunting House (HuntingHouse2): boss fights paid with Kari Badges (item509),
 * rewarding gold, xp and the boss's materials for the forge.
 *
 * The bosses on offer rotate by themselves (config game.hunting.zones, every
 * rotation_hours); event bosses appear while a "hunting_special" event runs and
 * a "hunting_drop" event multiplies the drops (params {"multiplier": 2}).
 */
class HuntingService
{
    public const BADGE = 509;   // item509 Kari Badge (essence)
    public const MAX_ICONS = 10;

    /** ItemDAO.getCharacterHuntingList(key) -> hunting_list, hunting_cost, update_time, get_hunting_passport, ... */
    public function getCharacterHuntingList(Context $ctx): array
    {
        $c = $ctx->character();

        return [
            'status' => 1,
            'hunting_list' => self::currentList($c),
            'hunting_cost' => self::cost(),
            'update_time' => 0,
            'next_rotation' => self::secondsToRotation(),
            'hunting_daren' => $ctx->user()->isPremium(),
            'get_hunting_passport' => !self::claimedBadgesToday($c),
            'show_item' => 'item509',
            'z9' => '',
            'z9f' => '',
        ];
    }

    /** ItemDAO.getDailyHuntingPassport(key) -> reward: badges added (5 free / 10 emblem, once per game day) */
    public function getDailyHuntingPassport(Context $ctx): array
    {
        $c = $ctx->character();
        $amount = (int) config('game.hunting.daily_badges')[$ctx->user()->isPremium() ? 1 : 0];
        GameDb::transaction(function () use ($c, $amount) {
            $last = State::get($c->id, 'hunting.badges_date');
            if ($last === self::today()) {
                throw new GameError('You already collected today\'s Kari Badges.');
            }
            State::put($c->id, 'hunting.badges_date', self::today());
            $c->inventory()->add('essence', self::BADGE, $amount);
            Ledger::record($c, 'hunting.daily_badges', 0, 0, ['item' . self::BADGE . '_' . $amount]);
        });

        return ['status' => 1, 'reward' => $amount];
    }

    /** ItemDAO.startHunting(key, "enemy89" | "enemy89,enemy91", slot, check) -> startBattleId */
    public function startHunting(Context $ctx): array
    {
        $c = $ctx->character();
        $bosses = self::parseBosses($ctx->str(1, 60));
        if (!self::isOffered($c, $bosses)) {
            throw new GameError('This boss is not in the Hunting House right now.');
        }
        foreach ($bosses as $id) {
            $boss = GameData::get('enemies')[$id] ?? throw new GameError('Unknown boss.');
            if ((int) $c->level < (int) ($boss['minLevel'] ?? 1)) {
                throw new GameError('Your level is too low for this boss.');
            }
        }
        $free = array_diff($bosses, (array) config('game.hunting.free_bosses')) === [];

        GameDb::transaction(function () use ($c, $free, $bosses) {
            if (!$free) {
                $c->inventory()->remove('essence', self::BADGE, self::cost());
            }
            Ledger::record($c, 'hunting.start', 0, 0, $free ? [] : ['item' . self::BADGE . '_' . self::cost()]);
        });

        return ['status' => 1, 'startBattleId' => BattleGuard::start($c, 'boss', implode(',', $bosses))];
    }

    /**
     * CharacterDAO.startHunting / finishHunting(key, [[enemyId, level], ...], rand, hash) — the
     * client's own log of boss battles of level 5-10 characters (Main.logBossBattle). On the
     * finish, rand's "% 9 % 2" digit says won (1) or lost. Checked and logged; rewards come
     * from ItemDAO.getBossReward.
     */
    public function logBossStart(Context $ctx): array
    {
        return $this->huntLog($ctx, true);
    }

    public function logBossFinish(Context $ctx): array
    {
        return $this->huntLog($ctx, false);
    }

    private function huntLog(Context $ctx, bool $start): array
    {
        $c = $ctx->character();
        $enemies = array_slice($ctx->list(1, 6), 0, 6);
        $rand = (string) $ctx->arg(2, '');
        $str = '';
        foreach ($enemies as $e) {
            $str .= (int) ($e[0] ?? 0) . (int) ($e[1] ?? 0);
        }
        if (!preg_match('/^\d{1,10}$/', $rand) || !$ctx->signed($str . $rand, (string) $ctx->arg(3, ''))) {
            Log::channel('game')->notice('boss battle log rejected', ['char' => $c->id]);

            return ['status' => 1];
        }
        Log::channel('game')->info($start ? 'boss battle start' : 'boss battle finish', [
            'char' => $c->id, 'enemies' => $str, 'won' => $start ? null : ((int) $rand % 9 % 2 === 1),
        ]);

        return ['status' => 1];
    }

    /**
     * ItemDAO.getBossReward(key, signature, bossIds, result 0 win / 1 lose, eventArray, logVer, startBattleId, log, logHash)
     * -> reward: ["xp_N", "gold_N", "item_N", ...], reward_get: the items added
     * The client adds the xp and gold to its own display, so no update_inventory here.
     */
    public function getBossReward(Context $ctx): array
    {
        $c = $ctx->character();
        $bosses = self::parseBosses($ctx->str(2, 60));
        $won = (int) $ctx->arg(3, 1) === 0;
        $none = ['status' => 1, 'reward' => [], 'reward_get' => []];
        if ($won) {
            RecruitService::endParty($c);   // the client empties its party after every won boss battle
        }
        if ($practice =\App\Game\Ui\Panels\Encyclopedia::bossReward($ctx, $c, $bosses, $won)) {
            return $practice;   // an Encyclopedia practice battle: nothing to pay
        }
        if ($event = \App\Game\Events\EventBattles::bossReward($ctx, $c, $bosses, $won)) {
            return $event;   // an event battle (Halloween and the like)
        }
        if ($dragon = \App\Game\Ui\Panels\DragonHunt::bossReward($ctx, $c, $bosses, $won)) {
            return $dragon;   // a Dragon Hunt battle
        }
        if ($monster = \App\Game\Ui\Panels\MonsterHunter::bossReward($ctx, $c, $bosses, $won)) {
            return $monster;   // a Monster Hunter battle
        }
        if ($crew = \App\Game\Crew\Castles::bossReward($ctx, $c, $bosses, $won)) {
            return $crew;   // a crew war Phase 1 battle
        }
        if (!BattleGuard::finish($c, 'boss', implode(',', $bosses), $ctx->arg(6), $won ? 4.0 : 0.0) || !$won
            || !\App\Game\Support\BattleAudit::check($ctx, $c, 'boss', implode(',', $bosses), 5)) {
            return $none;
        }

        $level = (int) $c->level;
        $premium = $ctx->user()->isPremium();
        $perBoss = (int) config('game.hunting.drops_per_boss')[$premium ? 1 : 0];
        $multiplier = max(1, (int) (Calendar::current('hunting_drop')['params']['multiplier'] ?? 1));
        $gold = 0;
        $xp = 0;
        $drops = [];
        foreach ($bosses as $id) {
            $boss = GameData::get('enemies')[$id];
            $gold += (int) $boss['gold'] + (int) config('game.hunting.gold_per_level') * $level;
            $xp += (int) $boss['xp'] + (int) config('game.hunting.xp_per_level') * $level;
            $materials = array_values(array_filter(explode(',', (string) ($boss['material'] ?? ''))));
            for ($i = 0; $materials && $i < $perBoss * $multiplier; $i++) {
                $drops[] = (int) $materials[random_int(0, count($materials) - 1)];
            }
        }
        // Running events may add their own pieces (Six-Element Gauntlet stones); they keep their icons.
        $extra = array_map(fn ($id) => (int) substr($id, 4), \App\Game\Events\EventDrops::roll('hunting'));
        if (random_int(1, 100) <= (int) config('game.hunting.dragon_ball_chance', 0)) {
            $extra[] = (int) substr(\App\Game\Ui\Panels\DragonHunt::randomBall(), 4);   // a Dragon Ball for Dragon Hunt
        }
        foreach (\App\Game\Ui\Panels\JusticeBadge::drop($c) as $badge) {
            $extra[] = (int) substr($badge, 4);   // a Justice Badge (the Justice Badge exchange)
        }
        // Everything is given. MissionResult has 10 reward icons, so the reply lists the first 10
        // (the event's pieces first); the rest is in the bag without an icon. Cutting the list
        // itself took boss materials away whenever an event dropped many pieces.
        $drops = array_merge($extra, $drops);
        // the Divine Tree's XP & Gold bonus of battles, and the weekend Double XP
        $xp = \App\Game\Support\MissionRewards::battleXp(\App\Game\Ui\Panels\DivineTree::boost($c, $xp));
        $gold = \App\Game\Ui\Panels\DivineTree::boost($c, $gold);
        if ((int) $c->rank >= Character::RANK_TUTOR) {
            $xp = 0;   // Battle.onShowBattleWin: tutors gain no battle xp
        }

        $got = GameDb::transaction(function () use ($c, $gold, $xp, $drops, $bosses) {
            Wallet::addGold($c, $gold, 'hunting.' . implode(',', $bosses));
            Leveling::addXp($c, $xp);
            $got = [];
            foreach ($drops as $num) {
                $p = Inventory::parse('item' . $num);
                if ($p) {
                    $c->inventory()->add($p[0], $p[1]);
                    $got[] = 'item_' . $num;
                }
            }
            Ledger::record($c, 'hunting.reward', 0, 0, $got);

            return $got;
        });

        $shown = array_slice($got, 0, self::MAX_ICONS);

        return ['status' => 1, 'reward' => array_merge(['xp_' . $xp, 'gold_' . $gold], $shown), 'reward_get' => $shown];
    }

    // ---------------------------------------------------------------------

    /**
     * {zone0: [[id], ...] events, zone1..5: [ids]} for the current rotation. Each zone
     * picks among the pool entries the character's level allows (boss minLevel).
     */
    public static function currentList(Character $c): array
    {
        $period = self::period();
        $enemies = GameData::get('enemies');
        $allowed = fn (array $entry) => array_reduce($entry, fn ($ok, $id) => $ok && (int) ($enemies[$id]['minLevel'] ?? 999) <= (int) $c->level, true);
        // event bosses: the ones the event row names, or by themselves one of the panel's event
        // bosses, a different one every week
        $special = Calendar::current('hunting_special');
        $bosses = (array) ($special['params']['bosses'] ?? []);
        if ($special && !$bosses && ($pool = (array) config('game.hunting.special_bosses'))) {
            $bosses = [[$pool[intdiv(time(), 604800) % count($pool)]]];
        }
        $list = ['zone0' => array_values(array_map(fn ($b) => array_values((array) $b), $bosses))];
        foreach ((array) config('game.hunting.zones') as $zone => $pool) {
            $pool = array_values(array_filter((array) $pool, $allowed));
            $list['zone' . $zone] = $pool ? array_values($pool[crc32($period . ':' . $zone) % count($pool)]) : [];
        }
        // Every other rotation the top zone brings the next boss ported from Ninja Sage (in turn,
        // so all of them come round), and every day when no boss there suits the level yet: they
        // scale with the player's level like 3.3's data bosses.
        $ns = self::nsBosses();
        $zone = 'zone' . (int) config('game.hunting.ns_zone', 5);
        if ($ns && isset($list[$zone]) && ($period % 2 === 1 || $list[$zone] === [])) {
            $list[$zone] = [$ns[intdiv($period, 2) % count($ns)]];
        }

        return $list;
    }

    /** Ids of the Hunting House bosses ported from Ninja Sage (their SWF has the hunting picture). */
    public static function nsBosses(): array
    {
        $file = GameData::dir() . '/ns/enemies.json';
        if (!is_file($file)) {
            return [];
        }

        return array_values(array_map(fn ($e) => (string) $e['id'], array_filter((array) json_decode((string) file_get_contents($file), true),
            fn ($e) => !empty($e['gj_hunting']))));
    }

    private static function isOffered(Character $c, array $bosses): bool
    {
        $key = implode(',', $bosses);
        foreach (self::currentList($c) as $zone => $entry) {
            foreach ($zone === 'zone0' ? $entry : [$entry] as $e) {
                if (implode(',', $e) === $key) {
                    return true;
                }
            }
        }

        return false;
    }

    /** "enemy89,enemy91" -> ['enemy89', 'enemy91'] (1-2 known enemies, order kept). */
    private static function parseBosses(string $raw): array
    {
        $ids = array_values(array_filter(explode(',', $raw)));
        if (!$ids || count($ids) > 3) {   // hunting: 1-2, event trios (Odin's Trial): 3
            throw new GameError('Invalid boss.');
        }
        foreach ($ids as $id) {
            if (!preg_match('/^enemy\d{1,5}$/', $id) || !isset(GameData::get('enemies')[$id])) {
                throw new GameError('Invalid boss.');
            }
        }

        return $ids;
    }

    private static function cost(): int
    {
        return max(0, (int) config('game.hunting.cost', 5));
    }

    private static function rotationSeconds(): int
    {
        return max(1, (int) config('game.hunting.rotation_hours', 3)) * 3600;
    }

    /** Rotations start at midnight in the game timezone. */
    private static function localTime(): int
    {
        return time() + now(config('genjutsu.game_timezone'))->getOffset();
    }

    private static function period(): int
    {
        return intdiv(self::localTime(), self::rotationSeconds());
    }

    private static function secondsToRotation(): int
    {
        return self::rotationSeconds() - self::localTime() % self::rotationSeconds();
    }

    private static function claimedBadgesToday(Character $c): bool
    {
        return State::get($c->id, 'hunting.badges_date') === self::today();
    }

    private static function today(): string
    {
        return now(config('genjutsu.game_timezone'))->toDateString();
    }
}
