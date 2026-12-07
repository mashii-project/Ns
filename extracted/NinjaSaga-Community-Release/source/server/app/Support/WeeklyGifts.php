<?php

namespace App\Support;

use App\Game\Services\MailService;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\User;
use App\Models\WeeklyUpdate;
use App\Models\WeeklyUpdateGift;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * The thank-you gift of a published Weekly Update (App\Support\WeeklyUpdates), given by the job
 * "weekly_gift" (every minute, bounty.gift.batch accounts a run). It goes to every account that:
 *  - was made before the update was published, is not banned and is not staff;
 *  - was seen (website or game, users.last_seen_at) in the bounty.gift.active_days days before;
 *  - has a ninja (the notice mail goes to the strongest one);
 *  - is the most recently seen of its device group: accounts that used the same browser mark
 *    (user_traces, seen in the bounty.gift.device_days days before; 0 = any time) are one group,
 *    also through other accounts, and a group gets one gift.
 * Accounts are read in id order after gift_cursor, so a run that stops goes on where it was. The
 * group of an account is decided when the first of its accounts comes up, and once a group has the
 * gift its other accounts are skipped. Each gift is one transaction under the update's row lock: the
 * weekly_update_gifts row (unique per update and account) and the Tokens (ledger reason weekly_gift)
 * together, so nothing is given twice, whatever runs again. preview() goes the same way and writes
 * nothing (weekly:gifts --dry-run, the admin's Publish dialog).
 */
final class WeeklyGifts
{
    /** The token ledger's reason for the gift (the note says which update). */
    public const REASON = 'weekly_gift';

    /** Device groups: how far the browser marks are followed, and how many accounts at most. */
    private const GROUP_ROUNDS = 4;
    private const GROUP_LIMIT = 5000;

    /** Accounts read at a time by preview(). */
    private const PREVIEW_BATCH = 500;

    /** The job: the next batch of the oldest update whose gift is running. @return list<string> */
    public static function run(?int $updateId = null): array
    {
        // the scheduler's run and a run by hand never give at the same time
        $lock = Cache::lock('weekly-gifts:run', 900);
        if (!$lock->get()) {
            return ['already running'];
        }
        try {
            $u = WeeklyUpdate::where('gift_state', 'running')->whereNotNull('published_at')
                ->when($updateId, fn ($q) => $q->whereKey($updateId))->orderBy('id')->first();
            if ($u === null) {
                return [];
            }
            $r = self::batch($u);

            return ['Weekly Update #' . $u->number . ': ' . $r['given'] . ' gift(s) given, ' . $r['looked'] . ' account(s) looked at' . ($r['done'] ? ', done' : '')];
        } finally {
            $lock->release();
        }
    }

    /**
     * One batch of an update's gift; the last one (fewer accounts than the batch) sets it done.
     *
     * @return array{given: int, looked: int, done: bool}
     */
    public static function batch(WeeklyUpdate $u, ?int $limit = null): array
    {
        if ($u->gift_state !== 'running' || $u->published_at === null) {
            return ['given' => 0, 'looked' => 0, 'done' => $u->gift_state === 'done'];
        }
        if (!WeeklyUpdates::validGift($u->gift_tokens)) {
            [$min, $max] = WeeklyUpdates::giftRange();
            throw new \RuntimeException('Weekly Update #' . $u->number . ': the gift must be between ' . number_format($min) . ' and ' . number_format($max) . ' Tokens.');
        }
        $limit = max(1, $limit ?? (int) config('bounty.gift.batch', 100));
        $at = CarbonImmutable::instance($u->published_at);
        $ids = self::candidates($at)->where('id', '>', (int) $u->gift_cursor)->orderBy('id')->limit($limit)
            ->pluck('id')->map(fn ($id) => (int) $id)->all();

        $given = 0;
        if ($ids !== []) {
            foreach (self::choose($ids, $at, fn (array $users) => self::givenIn((int) $u->id, $users)) as $userId => [$characterId, $group]) {
                if (self::give($u, $userId, $characterId, $group)) {
                    $given++;
                }
            }
            WeeklyUpdate::whereKey($u->id)->where('gift_state', 'running')->update(['gift_cursor' => end($ids), 'updated_at' => now()]);
        }
        $done = count($ids) < $limit;
        if ($done) {
            WeeklyUpdate::whereKey($u->id)->where('gift_state', 'running')->update(['gift_state' => 'done', 'gift_done_at' => now(), 'updated_at' => now()]);
        }
        $u->refresh();

        return ['given' => $given, 'looked' => count($ids), 'done' => $done];
    }

    /**
     * How far the gift reaches, writing nothing: the accounts that would get it (for a draft as if
     * it were published now; for a running gift what is left after the cursor), their Tokens, and how
     * many got it already.
     *
     * @return array{accounts: int, tokens: int, each: int, given: int}
     */
    public static function preview(WeeklyUpdate $u): array
    {
        $each = (int) $u->gift_tokens;
        $id = $u->exists ? (int) $u->id : 0;
        $given = $id > 0 ? WeeklyUpdateGift::where('weekly_update_id', $id)->count() : 0;
        if ($u->gift_state === 'done') {
            return ['accounts' => 0, 'tokens' => 0, 'each' => $each, 'given' => $given];
        }
        $at = $u->published_at !== null ? CarbonImmutable::instance($u->published_at) : CarbonImmutable::now();
        $cursor = $u->gift_state === 'running' ? (int) $u->gift_cursor : 0;
        $planned = [];
        $has = function (array $users) use ($id, &$planned): array {
            return ($id > 0 ? self::givenIn($id, $users) : []) + array_intersect_key($planned, array_flip($users));
        };
        do {
            $ids = self::candidates($at)->where('id', '>', $cursor)->orderBy('id')->limit(self::PREVIEW_BATCH)
                ->pluck('id')->map(fn ($v) => (int) $v)->all();
            if ($ids === []) {
                break;
            }
            foreach (array_keys(self::choose($ids, $at, $has)) as $userId) {
                $planned[$userId] = true;
            }
            $cursor = end($ids);
        } while (count($ids) === self::PREVIEW_BATCH);
        $n = count($planned);

        return ['accounts' => $n, 'tokens' => $n * $each, 'each' => $each, 'given' => $given];
    }

    /** Accounts that may get the gift of an update published at $at (the device rule comes on top). */
    public static function candidates(CarbonImmutable $at): Builder
    {
        $days = max(1, (int) config('bounty.gift.active_days', 14));
        $staff = array_values(array_diff(User::ROLES, [User::ROLE_PLAYER]));

        return User::query()
            ->where(fn ($q) => $q->whereNull('created_at')->orWhere('created_at', '<', $at))
            // not banned now (a timed ban that ran out counts as over, as User::isBanned)
            ->where(fn ($q) => $q->whereNull('banned_at')->orWhere(fn ($q) => $q->whereNotNull('banned_until')->where('banned_until', '<=', now())))
            ->where(fn ($q) => $q->whereNull('role')->orWhereNotIn('role', $staff))
            ->where('last_seen_at', '>=', $at->subDays($days));
    }

    /**
     * Who gets the gift for these accounts (in id order): the most recently seen account that may get
     * it in each one's device group, unless the group has the gift already.
     *
     * @param list<int> $ids
     * @param callable(list<int>): array<int, true> $given the accounts of the list that have the gift
     * @return array<int, array{int, list<int>}> user id => [ninja for the mail, the device group]
     */
    private static function choose(array $ids, CarbonImmutable $at, callable $given): array
    {
        $groups = self::deviceGroups($ids, $at);
        $everyone = array_values(array_unique(array_merge(...array_values($groups))));
        $eligible = self::eligible($everyone, $at);
        $has = $given($everyone);
        $out = [];
        $decided = [];
        foreach ($ids as $id) {
            $group = $groups[$id];
            $key = $group[0];
            if (isset($decided[$key])) {
                continue;
            }
            $decided[$key] = true;
            if (array_intersect_key($has, array_flip($group)) !== []) {
                continue;   // one gift per device group
            }
            $best = null;
            foreach ($group as $m) {
                if (isset($eligible[$m]) && ($best === null || $eligible[$m]['seen'] > $eligible[$best]['seen']
                    || ($eligible[$m]['seen'] === $eligible[$best]['seen'] && $m < $best))) {
                    $best = $m;
                }
            }
            if ($best !== null) {
                $out[$best] = [$eligible[$best]['character'], $group];
            }
        }

        return $out;
    }

    /**
     * Each account's device group: the accounts linked to it by browser marks they shared, itself
     * included, sorted by id.
     *
     * @param list<int> $ids
     * @return array<int, list<int>>
     */
    public static function deviceGroups(array $ids, CarbonImmutable $at): array
    {
        $days = max(0, (int) config('bounty.gift.device_days', 90));
        $since = $days > 0 ? $at->subDays($days) : null;
        $traces = fn () => DB::table('user_traces')->where('device', '!=', '')
            ->when($since !== null, fn ($q) => $q->where('last_seen_at', '>=', $since))->select('user_id', 'device')->distinct();

        $parent = [];
        $find = function (string $x) use (&$parent, &$find): string {
            $parent[$x] ??= $x;

            return $parent[$x] === $x ? $x : ($parent[$x] = $find($parent[$x]));
        };
        $union = function (string $a, string $b) use (&$parent, $find): void {
            $ra = $find($a);
            $rb = $find($b);
            if ($ra !== $rb) {
                $parent[$ra] = $rb;
            }
        };

        $users = array_fill_keys($ids, true);
        $marks = [];
        $frontier = $ids;
        for ($round = 0; $frontier !== [] && $round < self::GROUP_ROUNDS && count($users) < self::GROUP_LIMIT; $round++) {
            $new = [];
            foreach (array_chunk($frontier, 500) as $chunk) {
                foreach ($traces()->whereIn('user_id', $chunk)->get() as $t) {
                    $union('u' . (int) $t->user_id, 'd' . $t->device);
                    if (!isset($marks[(string) $t->device])) {
                        $marks[(string) $t->device] = true;
                        $new[] = (string) $t->device;
                    }
                }
            }
            $frontier = [];
            foreach (array_chunk($new, 500) as $chunk) {
                foreach ($traces()->whereIn('device', $chunk)->get() as $t) {
                    $uid = (int) $t->user_id;
                    $union('u' . $uid, 'd' . $t->device);
                    if (!isset($users[$uid])) {
                        $users[$uid] = true;
                        $frontier[] = $uid;
                    }
                }
            }
        }

        $byRoot = [];
        foreach (array_keys($users) as $uid) {
            $byRoot[$find('u' . $uid)][] = (int) $uid;
        }
        $out = [];
        foreach ($byRoot as $members) {
            sort($members);
            foreach ($members as $m) {
                $out[$m] = $members;
            }
        }

        return array_intersect_key($out, array_flip($ids));
    }

    /**
     * The accounts of the list that may get the gift: user id => [last seen (timestamp), strongest ninja].
     *
     * @param list<int> $userIds
     * @return array<int, array{seen: int, character: int}>
     */
    private static function eligible(array $userIds, CarbonImmutable $at): array
    {
        $out = [];
        foreach (array_chunk($userIds, 500) as $chunk) {
            $seen = [];
            foreach (self::candidates($at)->whereIn('id', $chunk)->get(['id', 'last_seen_at']) as $user) {
                $seen[(int) $user->id] = (int) $user->last_seen_at?->getTimestamp();
            }
            if ($seen === []) {
                continue;
            }
            $ninjas = [];
            foreach (Character::whereIn('user_id', array_keys($seen))->orderByDesc('level')->orderBy('id')->get(['id', 'user_id']) as $c) {
                $ninjas[(int) $c->user_id] ??= (int) $c->id;
            }
            foreach ($seen as $id => $time) {
                if (isset($ninjas[$id])) {
                    $out[$id] = ['seen' => $time, 'character' => $ninjas[$id]];
                }
            }
        }

        return $out;
    }

    /** @param list<int> $userIds @return array<int, true> the accounts of the list that got the update's gift */
    private static function givenIn(int $updateId, array $userIds): array
    {
        $out = [];
        foreach (array_chunk($userIds, 500) as $chunk) {
            foreach (WeeklyUpdateGift::where('weekly_update_id', $updateId)->whereIn('user_id', $chunk)->pluck('user_id') as $id) {
                $out[(int) $id] = true;
            }
        }

        return $out;
    }

    /**
     * One gift, in one transaction under the update's row lock. false = the account or its device
     * group has it already, or the gift is not running anymore.
     *
     * @param list<int> $group
     */
    private static function give(WeeklyUpdate $u, int $userId, int $characterId, array $group): bool
    {
        $tokens = (int) $u->gift_tokens;
        $number = (int) $u->number;

        return DB::transaction(function () use ($u, $userId, $characterId, $group, $tokens, $number) {
            $locked = WeeklyUpdate::whereKey($u->id)->lockForUpdate()->first(['id', 'gift_state']);
            if ($locked === null || $locked->gift_state !== 'running') {
                return false;
            }
            foreach (array_chunk($group, 500) as $chunk) {
                if (WeeklyUpdateGift::where('weekly_update_id', $u->id)->whereIn('user_id', $chunk)->exists()) {
                    return false;   // given meanwhile to an account of the group
                }
            }
            $inserted = DB::table('weekly_update_gifts')->insertOrIgnore([
                'weekly_update_id' => $u->id, 'user_id' => $userId, 'character_id' => $characterId, 'tokens' => $tokens, 'created_at' => now(),
            ]);
            if ($inserted !== 1) {
                return false;
            }
            Wallet::addTokens($userId, $tokens, self::REASON, 'Weekly Update #' . $number . ' gift');
            DB::afterCommit(fn () => self::tell($userId, $characterId, $tokens));

            return true;
        });
    }

    /** The notice mail in the game, once the gift is saved. */
    private static function tell(int $userId, int $characterId, int $tokens): void
    {
        try {
            MailService::send($characterId, 'Weekly Update gift',
                'Weekly Update gift: ' . number_format($tokens) . ' Tokens are on your account. Thank you for playing Genjutsu!', []);
        } catch (\Throwable $e) {
            Log::warning('weekly gift mail not sent', ['user' => $userId, 'error' => mb_substr($e->getMessage(), 0, 160)]);
        }
    }
}
