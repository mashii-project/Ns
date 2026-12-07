<?php

namespace App\Game\Pass;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\NsPools;
use App\Game\Support\Rewards;
use App\Models\Character;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\Log;

/**
 * The Seasonal Pass (config/pass.php, docs/plan/B5-SEASON-PASS.md): one pass a season, whose run is
 * the Event Calendar's "pass.<season>" occurrence. 50 tiers of Pass XP; three tracks:
 *   free   a reward every second tier, for everyone;
 *   emblem a reward every tier, while the account has a Ninja Emblem (or bought Emblem+);
 *   plus   a reward every tier, after Emblem+ was bought for this run ($5 in the Store, for accounts
 *          with a Ninja Emblem for good: Fulfillment calls grantPlus).
 * Progress is per account (season_pass), rewards go to the ninja that claims them. Pass XP comes
 * from won battles (BattleAudit::check), rated Arena battles (PvpRecords), the first XP of a day
 * (daily login) and three weekly challenges.
 */
final class SeasonPass
{
    public const TRACKS = ['free', 'emblem', 'plus'];

    /** Battle kinds of BattleAudit::check that count as boss battles. */
    private const BOSS_KINDS = ['boss', 'eudemon', 'event', 'dragon', 'monster', 'crew', 'smission'];

    private static array $rewardCache = [];

    // ---- the running pass ----------------------------------------------------------------------

    /** @return array{season: string, key: string, run: string, name: string, start: CarbonImmutable, end: ?CarbonImmutable}|null */
    public static function current(?CarbonImmutable $at = null): ?array
    {
        foreach (array_keys((array) config('pass.seasons')) as $season) {
            $key = 'pass.' . $season;
            if ($occ = Calendar::run($key, $at)) {
                return [
                    'season' => (string) $season, 'key' => $key,
                    'run' => $key . ':' . $occ['start']->format('Y-m-d'),
                    'name' => (string) config("pass.seasons.$season.name"),
                    'start' => $occ['start'], 'end' => $occ['end'],
                ];
            }
        }

        return null;
    }

    public static function tierOf(int $xp): int
    {
        return min((int) config('pass.tiers'), intdiv($xp, max(1, (int) config('pass.tier_xp'))));
    }

    // ---- rewards -------------------------------------------------------------------------------

    /**
     * Every tier's rewards of a run: [tier => ['free' => ids|null, 'emblem' => ids, 'plus' => ids]].
     * Picked from the Ninja Sage items of the season's theme by a seed of the run, so each run (and
     * each year) has its own mix and every server process gets the same one.
     */
    public static function rewards(array $pass): array
    {
        if (isset(self::$rewardCache[$pass['run']])) {
            return self::$rewardCache[$pass['run']];
        }
        $theme = (string) config("pass.seasons.{$pass['season']}.theme", '');
        $seed = crc32($pass['run']);
        $used = [];
        $salt = 0;
        // a themed piece of this kind; when the theme has none left, a themed piece of another kind
        $pick = function (string $word) use ($theme, $seed, &$used, &$salt): array {
            foreach (array_unique([$word, 'weapon', 'back', 'hair', 'costume']) as $kind) {
                for ($try = 0; $try < 40; $try++) {
                    $ids = NsPools::prize($kind, $seed, ++$salt, $theme);
                    if (!array_intersect($ids, $used) && Rewards::isValid($ids[0])) {
                        array_push($used, ...$ids);

                        return $ids;
                    }
                }
                if ($word === 'pet') {
                    break;   // a pet stays a pet
                }
            }

            return ['token_100'];
        };
        $scroll = $pass['season'] === 'winter' ? 'item643' : 'item641';   // the Christmas Market takes District 3 scrolls
        $magatama = fn (int $t, int $n) => 'item' . (904 + intdiv($t, 5) % 5) . '_' . $n;   // the five colours in turn
        $out = [];
        for ($t = 1; $t <= (int) config('pass.tiers'); $t++) {
            // free: every second tier; a themed piece every tenth
            $free = null;
            if ($t % 2 === 0) {
                $free = match (true) {
                    $t % 10 === 0 => $pick([10 => 'skill', 20 => 'weapon', 30 => 'back', 40 => 'accessory', 50 => 'hair'][$t]),
                    default => [['gold_' . (2000 + $t * 100)], [$scroll . '_2'], [$magatama($t, 1)], ['token_20']][intdiv($t, 2) % 4],
                };
            }
            // emblem: every tier; a jutsu on the fives, gear on the tens
            $emblem = match (true) {
                $t % 10 === 5 => $pick('skill'),
                $t % 10 === 0 => $pick(($t / 10) % 2 ? 'weapon' : 'back'),
                default => [['token_50'], ['gold_' . (5000 + $t * 200)], [$scroll . '_3'], [$magatama($t, 2)]][($t % 5) - 1],
            };
            // emblem+: every tier; a costume (with its hairstyle) on the tens, a pet with the last one
            $plus = match (true) {
                $t === (int) config('pass.tiers') => [...$pick('costume'), ...$pick('pet')],
                $t % 10 === 0 => $pick('costume'),
                $t % 10 === 5 => $pick('back'),
                default => match ($t % 5) {
                    1 => $pick('weapon'),
                    2 => $pick('accessory'),
                    3 => ['token_100'],
                    default => $pick('hair'),
                },
            };
            $out[$t] = ['free' => $free, 'emblem' => $emblem, 'plus' => $plus];
        }

        return self::$rewardCache[$pass['run']] = $out;
    }

    // ---- progress ------------------------------------------------------------------------------

    /** The account's row of a run, made when missing (lock: inside a transaction). */
    private static function row(int $userId, string $run, bool $lock = false): object
    {
        GameDb::table('season_pass')->insertOrIgnore(['user_id' => $userId, 'run' => $run, 'created_at' => now(), 'updated_at' => now()]);
        $q = GameDb::table('season_pass')->where(['user_id' => $userId, 'run' => $run]);

        return $lock ? $q->lockForUpdate()->first() : $q->first();
    }

    /** Pass XP after a won battle that BattleAudit let pay. Never throws: a pass error must not cost a reward. */
    public static function battleWon(Character $c, string $kind, string $ref): void
    {
        try {
            if ($kind === 'mission') {
                $grade = strtoupper((string) (GameData::mission($ref)['grade'] ?? ''));
                $xp = (array) config('pass.xp.mission');
                self::award((int) $c->user_id, (int) ($xp[$grade] ?? $xp['']), 'missions');
            } elseif (in_array($kind, self::BOSS_KINDS, true)) {
                self::award((int) $c->user_id, (int) config('pass.xp.boss'), 'boss');
            }
        } catch (\Throwable $e) {
            Log::warning('season pass xp not given', ['char' => $c->id, 'kind' => $kind, 'error' => mb_substr($e->getMessage(), 0, 160)]);
        }
    }

    /** Pass XP of a rated Arena battle (PvpRecords::record). */
    public static function arena(int $characterId, bool $won): void
    {
        try {
            $userId = (int) GameDb::table('characters')->where('id', $characterId)->value('user_id');
            if ($userId > 0) {
                self::award($userId, (int) config($won ? 'pass.xp.arena_win' : 'pass.xp.arena_lose'), 'arena');
            }
        } catch (\Throwable $e) {
            Log::warning('season pass arena xp not given', ['char' => $characterId, 'error' => mb_substr($e->getMessage(), 0, 160)]);
        }
    }

    /**
     * Adds Pass XP within the daily cap (the first XP of a game day brings the daily login XP too)
     * and counts a weekly challenge, whose XP comes on top of the cap once it is done.
     * Returns the XP added.
     */
    public static function award(int $userId, int $xp, ?string $weekly = null, ?CarbonImmutable $at = null): int
    {
        $pass = self::current($at);
        if ($pass === null || $userId <= 0) {
            return 0;
        }
        $now = $at ?? Calendar::now();

        return GameDb::transaction(function () use ($userId, $xp, $weekly, $pass, $now) {
            $r = self::row($userId, $pass['run'], true);
            $today = $now->format('Y-m-d');
            $dayXp = $r->day === $today ? (int) $r->day_xp : 0;
            $want = max(0, $xp) + ($r->day === $today ? 0 : (int) config('pass.xp.login'));
            $capped = min($want, max(0, (int) config('pass.daily_cap') - $dayXp));
            $gain = $capped;
            $week = $now->format('o-\WW');
            $counts = $r->week === $week ? (array) json_decode((string) $r->week_counts, true) : [];
            $done = $r->week === $week ? (array) json_decode((string) $r->week_done, true) : [];
            $challenges = (array) config('pass.weekly');
            if ($weekly !== null && isset($challenges[$weekly])) {
                $counts[$weekly] = (int) ($counts[$weekly] ?? 0) + 1;
                if ($counts[$weekly] >= (int) $challenges[$weekly]['need'] && !in_array($weekly, $done, true)) {
                    $done[] = $weekly;
                    $gain += (int) $challenges[$weekly]['xp'];
                }
            }
            $max = (int) config('pass.tiers') * (int) config('pass.tier_xp');
            GameDb::table('season_pass')->where('id', $r->id)->update([
                'xp' => min($max, (int) $r->xp + $gain), 'day' => $today, 'day_xp' => $dayXp + $capped,
                'week' => $week, 'week_counts' => json_encode((object) $counts), 'week_done' => json_encode(array_values($done)),
                'updated_at' => now(),
            ]);

            return $gain;
        });
    }

    // ---- claims and Emblem+ --------------------------------------------------------------------

    /** May this account claim this track's rewards now? */
    private static function opens(string $track, User $user, object $r): bool
    {
        return match ($track) {
            'free' => true,
            'emblem' => $user->isPremium() || (bool) $r->plus,
            'plus' => (bool) $r->plus,
            default => false,
        };
    }

    /** Claims one tier of one track for the ninja $c. Returns Rewards::grant()'s result. */
    public static function claim(Character $c, User $user, string $track, int $tier): array
    {
        $pass = self::current() ?? throw new GameError('No pass is running now.');
        $rewards = self::rewards($pass)[$tier][$track] ?? null;
        if (!in_array($track, self::TRACKS, true) || !$rewards) {
            throw new GameError('There is no such reward.');
        }

        return GameDb::transaction(function () use ($c, $user, $pass, $track, $tier, $rewards) {
            $r = self::row((int) $user->id, $pass['run'], true);
            $claims = (array) json_decode((string) $r->claims, true);
            if (in_array("$track:$tier", $claims, true)) {
                throw new GameError('You have this reward already.');
            }
            if (self::tierOf((int) $r->xp) < $tier) {
                throw new GameError('Reach tier ' . $tier . ' first.');
            }
            if (!self::opens($track, $user, $r)) {
                throw new GameError($track === 'plus' ? 'This reward needs Emblem+ for this pass.' : 'This reward needs a Ninja Emblem or Emblem+.');
            }
            $claims[] = "$track:$tier";
            GameDb::table('season_pass')->where('id', $r->id)->update(['claims' => json_encode($claims), 'updated_at' => now()]);

            return Rewards::grant($c, self::owned($c, $rewards), 'pass.' . $track . '.' . $tier);
        });
    }

    /** Claims everything this account can claim now. Returns [granted, number of rewards]. */
    public static function claimAll(Character $c, User $user): array
    {
        $pass = self::current() ?? throw new GameError('No pass is running now.');
        $r = self::row((int) $user->id, $pass['run']);
        $claims = (array) json_decode((string) $r->claims, true);
        $all = ['add_item_id' => [], 'gold' => 0, 'tokens' => 0, 'xp' => 0, 'pets' => []];
        $n = 0;
        foreach (self::rewards($pass) as $tier => $tracks) {
            if ($tier > self::tierOf((int) $r->xp)) {
                break;
            }
            foreach ($tracks as $track => $rewards) {
                if ($rewards && !in_array("$track:$tier", $claims, true) && self::opens($track, $user, $r)) {
                    $g = self::claim($c, $user, $track, $tier);
                    $all['add_item_id'] = [...$all['add_item_id'], ...$g['add_item_id']];
                    $all['pets'] = [...$all['pets'], ...$g['pets']];
                    foreach (['gold', 'tokens', 'xp'] as $k) {
                        $all[$k] += (int) $g[$k];
                    }
                    $n++;
                }
            }
        }

        return [$all, $n];
    }

    /** A gear piece, hairstyle or jutsu the ninja owns already becomes 5,000 gold instead. */
    private static function owned(Character $c, array $rewards): array
    {
        $inv = $c->inventory();

        return array_map(function ($r) use ($c, $inv) {
            [$id] = Rewards::splitCount($r);
            if (preg_match('/^pet(\d+)$/', $id, $m)) {
                return \App\Models\CharacterPet::where(['character_id' => $c->id, 'pet_id' => (int) $m[1]])->exists() ? 'gold_5000' : $r;
            }
            $own = str_starts_with($id, 'set') || str_starts_with($id, 'hair') ? (GameData::forGender($id, (int) $c->gender) ?? $id) : $id;
            $parsed = Inventory::parse($own);

            return $parsed !== null && in_array($parsed[0], ['back', 'accessory', 'set', 'hair', 'skill'], true) && $inv->has($parsed[0], $parsed[1]) ? 'gold_5000' : $r;
        }, $rewards);
    }

    public static function hasPlus(int $userId): bool
    {
        $pass = self::current();

        return $pass !== null && (bool) GameDb::table('season_pass')->where(['user_id' => $userId, 'run' => $pass['run']])->value('plus');
    }

    /** Emblem+ of the running pass (the Store's "pass.plus.<season>" package, staff). False outside a pass. */
    public static function grantPlus(int $userId): bool
    {
        $pass = self::current();
        if ($pass === null) {
            return false;
        }
        self::row($userId, $pass['run']);

        return GameDb::table('season_pass')->where(['user_id' => $userId, 'run' => $pass['run']])->update(['plus' => true, 'updated_at' => now()]) > 0;
    }

    // ---- what the client shows -----------------------------------------------------------------

    public static function view(Character $c, User $user): array
    {
        $pass = self::current();
        if ($pass === null) {
            return ['open' => false];
        }
        self::award((int) $user->id, 0);   // the daily login XP comes with opening the pass too
        $r = self::row((int) $user->id, $pass['run']);
        $claims = (array) json_decode((string) $r->claims, true);
        $tierXp = (int) config('pass.tier_xp');
        $tier = self::tierOf((int) $r->xp);
        $now = Calendar::now();
        $week = $now->format('o-\WW');
        $counts = $r->week === $week ? (array) json_decode((string) $r->week_counts, true) : [];
        $done = $r->week === $week ? (array) json_decode((string) $r->week_done, true) : [];
        $tiers = [];
        foreach (self::rewards($pass) as $t => $tracks) {
            $row = ['tier' => $t];
            foreach ($tracks as $track => $rewards) {
                $row[$track] = $rewards ? [
                    'items' => array_map(fn ($x) => \App\Game\Ui\Panel::icon((string) $x, (int) $c->gender), $rewards),
                    'names' => array_map(fn ($x) => \App\Game\Ui\Panel::rewardName((string) $x, (int) $c->gender), $rewards),
                    'claimed' => in_array("$track:$t", $claims, true),
                ] : null;
            }
            $tiers[] = $row;
        }

        return [
            'open' => true,
            'season' => $pass['season'],
            'name' => $pass['name'],
            'ends' => $pass['end'] ? max(0, $pass['end']->getTimestamp() - $now->getTimestamp()) : 0,
            'xp' => (int) $r->xp,
            'tier' => $tier,
            'tier_xp' => $tierXp,
            'tiers_max' => (int) config('pass.tiers'),
            'day_xp' => $r->day === $now->format('Y-m-d') ? (int) $r->day_xp : 0,
            'day_cap' => (int) config('pass.daily_cap'),
            'emblem' => $user->isPremium(),
            'plus' => (bool) $r->plus,
            'plus_package' => (int) (\App\Support\StorePackages::forGame('pass.plus.' . $pass['season'], $user)['id'] ?? 0),
            'plus_price' => (string) (\App\Support\StorePackages::forGame('pass.plus.' . $pass['season'], $user)['price'] ?? '$5.00'),
            'lasting_emblem' => $user->hasLastingEmblem(),
            'weekly' => array_map(fn ($k, $w) => ['id' => $k, 'label' => $w['label'], 'n' => min((int) $w['need'], (int) ($counts[$k] ?? 0)),
                'need' => (int) $w['need'], 'xp' => (int) $w['xp'], 'done' => in_array($k, $done, true)], array_keys((array) config('pass.weekly')), (array) config('pass.weekly')),
            'tiers' => $tiers,
        ];
    }
}
