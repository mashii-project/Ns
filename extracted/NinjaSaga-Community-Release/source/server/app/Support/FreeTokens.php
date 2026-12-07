<?php

namespace App\Support;

use App\Models\Character;
use App\Models\CharacterMail;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;

/**
 * Free Tokens: tokens given for free (the welcome gift, staff gifts, giveaway prizes) that end on a
 * date. One pool per account, shared by all its ninjas, like tokens.
 *
 *  - Every gift is a grant with its own end. Spending takes from the grant that ends first.
 *  - A promo balance for the game's own shops: they pay for what the buyer's own ninja keeps or uses
 *    (App\Game\Support\Wallet::FREE_OK) and are used before tokens there. They never pay where value
 *    could leave the account or come back as tokens (the Market Bank, clans and crews, exchanges,
 *    games of chance), and gear the Market trades is marked when they paid for it, so it cannot be
 *    sold there. So a second account's Free Tokens never reach another account.
 *  - They never count as bought or spent tokens (spending rewards, Redeem Tickets, the token ledger).
 *  - The game client gets one token figure (tokens + Free Tokens: what a purchase can use) and the
 *    Free Token part beside it (fields()), and shows them as two bars.
 */
final class FreeTokens
{
    public const GRANTS = 'free_token_grants';
    public const LEDGER = 'free_token_ledger';
    public const MAX_GRANT = 1000000;
    public const MAX_DAYS = 365;

    /** Accounts whose balance changed in this request: [user id => true] (the game reply then carries it). */
    public static array $changed = [];

    /** Where they work, as players are told (mails, pages). */
    public const RULE = "They pay in the game's shops (gear, jutsu, pets, styles, packages) and are used first there. "
        . 'They cannot be traded, donated, exchanged or used for games of chance.';

    public static function enabled(): bool
    {
        return (bool) config('genjutsu.free_tokens.enabled', true);
    }

    private static function open(int $userId)
    {
        return DB::table(self::GRANTS)->where('user_id', $userId)->whereNull('closed_at')
            ->where('remaining', '>', 0)->where('expires_at', '>', now());
    }

    /** What the account can spend now. */
    public static function balance(int $userId): int
    {
        return (int) self::open($userId)->sum('remaining');
    }

    /** The balance with the next end: ['balance', 'ends' (CarbonImmutable|null), 'ending' (how many end then)]. */
    public static function summary(int $userId): array
    {
        $rows = self::open($userId)->orderBy('expires_at')->orderBy('id')->get(['remaining', 'expires_at']);
        if ($rows->isEmpty()) {
            return ['balance' => 0, 'ends' => null, 'ending' => 0];
        }
        $first = (string) $rows[0]->expires_at;

        return [
            'balance' => (int) $rows->sum('remaining'),
            'ends' => CarbonImmutable::parse($first),
            'ending' => (int) $rows->where('expires_at', $first)->sum('remaining'),
        ];
    }

    /** The game client's fields (getExtraData and every update_inventory): the Free Token bar. */
    public static function fields(int $userId): array
    {
        if (!self::enabled()) {
            return [];   // switched off: nothing can be spent, so no bar and no part in the token figure
        }
        $s = self::summary($userId);
        if ($s['balance'] <= 0) {
            return [];   // retired 2026-11-22: the game shows the F bar only while staff gave some
        }
        $out = ['free_token' => $s['balance']];
        if ($s['ends'] !== null) {
            $out['free_token_left'] = max(1, (int) now()->diffInSeconds($s['ends'], false));
            $out['free_token_date'] = self::date($s['ends']);
            $out['free_token_ending'] = $s['ending'];
        }

        return $out;
    }

    /** A date as players read it (game time). */
    public static function date(\DateTimeInterface $at): string
    {
        return CarbonImmutable::instance($at)->setTimezone((string) config('genjutsu.game_timezone'))->format('j M Y H:i');
    }

    /**
     * Gives Free Tokens that end at $ends. With a $ref, the same account gets the same source and ref
     * only once (null = it had it already). Returns the grant's id.
     */
    public static function grant(int $userId, int $amount, \DateTimeInterface $ends, string $source, ?string $ref = null, ?int $by = null, string $note = ''): ?int
    {
        $ends = CarbonImmutable::instance($ends);
        if ($amount < 1 || $amount > self::MAX_GRANT) {
            throw new \InvalidArgumentException('Free Tokens: the amount must be 1 to ' . self::MAX_GRANT . '.');
        }
        if ($ends->lessThanOrEqualTo(now()) || $ends->greaterThan(now()->addDays(self::MAX_DAYS))) {
            throw new \InvalidArgumentException('Free Tokens: the end must be within ' . self::MAX_DAYS . ' days from now.');
        }
        try {
            return DB::transaction(function () use ($userId, $amount, $ends, $source, $ref, $by, $note) {
                $id = (int) DB::table(self::GRANTS)->insertGetId([
                    'user_id' => $userId, 'amount' => $amount, 'remaining' => $amount,
                    'source' => mb_substr($source, 0, 20), 'ref' => $ref === null ? null : mb_substr($ref, 0, 64),
                    'note' => $note === '' ? null : mb_substr($note, 0, 255), 'granted_by' => $by,
                    'expires_at' => $ends, 'created_at' => now(),
                ]);
                self::ledger($userId, $amount, 'grant:' . $source, $id . ':' . $amount);

                return $id;
            });
        } catch (UniqueConstraintViolationException) {
            return null;
        }
    }

    /**
     * Takes up to $want from the grants that end first: [grant id => amount]. Call it inside a
     * DB::transaction that also takes the rest from tokens (Wallet::spend), so a failed purchase
     * takes nothing.
     */
    public static function take(int $userId, int $want, string $reason): array
    {
        $takes = [];
        if ($want < 1 || !self::enabled()) {
            return $takes;
        }
        $rows = self::open($userId)->orderBy('expires_at')->orderBy('id')->lockForUpdate()->get(['id', 'remaining']);
        foreach ($rows as $row) {
            if ($want < 1) {
                break;
            }
            $n = min($want, (int) $row->remaining);
            // conditional, so two requests can never take the same Free Tokens
            if (DB::table(self::GRANTS)->where('id', $row->id)->whereNull('closed_at')->where('remaining', '>=', $n)->decrement('remaining', $n) === 1) {
                $takes[(int) $row->id] = $n;
                $want -= $n;
            }
        }
        if ($takes) {
            self::ledger($userId, -array_sum($takes), mb_substr('game:' . $reason, 0, 40), self::note($takes));
        }

        return $takes;
    }

    /** Puts back what take() took (a purchase that failed after it). A grant that ended meanwhile stays ended. */
    public static function giveBack(int $userId, array $takes, string $reason): void
    {
        if (!$takes) {
            return;
        }
        DB::transaction(function () use ($userId, $takes, $reason) {
            $back = [];
            foreach ($takes as $id => $n) {
                if (DB::table(self::GRANTS)->where('id', $id)->where('user_id', $userId)->whereNull('closed_at')->increment('remaining', (int) $n) === 1) {
                    $back[$id] = (int) $n;
                }
            }
            if ($back) {
                self::ledger($userId, array_sum($back), mb_substr('game:' . $reason . ' refund', 0, 40), self::note($back));
            }
        });
    }

    /**
     * Every open grant becomes real tokens (Free Tokens were retired on 2026-11-22).
     * Returns [[user id => tokens], total].
     */
    public static function convertAll(): array
    {
        $accounts = [];
        $total = 0;
        foreach (DB::table(self::GRANTS)->whereNull('closed_at')->where('remaining', '>', 0)->orderBy('id')->pluck('id') as $id) {
            DB::transaction(function () use ($id, &$accounts, &$total) {
                $g = DB::table(self::GRANTS)->where('id', $id)->lockForUpdate()->first();
                if (!$g || $g->closed_at !== null || (int) $g->remaining < 1) {
                    return;
                }
                $left = (int) $g->remaining;
                DB::table(self::GRANTS)->where('id', $id)->update(['remaining' => 0, 'closed_at' => now(), 'closed_as' => 'converted', 'closed_left' => $left]);
                self::ledger((int) $g->user_id, -$left, 'converted', $id . ':' . $left);
                \App\Game\Support\Wallet::addTokens((int) $g->user_id, $left, 'free_tokens.converted');
                $accounts[(int) $g->user_id] = ($accounts[(int) $g->user_id] ?? 0) + $left;
                $total += $left;
            });
        }

        return [$accounts, $total];
    }

    /** Staff take a grant back: what is left of it is gone. Returns how many were left. */
    public static function revoke(int $grantId, ?int $by = null): int
    {
        return self::close($grantId, 'revoked', $by);
    }

    /** Closes the grants whose time is over (job free_tokens). Returns how many grants ended. */
    public static function expire(int $limit = 500): int
    {
        $done = 0;
        $ids = DB::table(self::GRANTS)->whereNull('closed_at')->where('expires_at', '<=', now())->orderBy('id')->limit($limit)->pluck('id');
        foreach ($ids as $id) {
            self::close((int) $id, 'expired');
            $done++;
        }

        return $done;
    }

    private static function close(int $grantId, string $as, ?int $by = null): int
    {
        return DB::transaction(function () use ($grantId, $as, $by) {
            $g = DB::table(self::GRANTS)->where('id', $grantId)->lockForUpdate()->first();
            if (!$g || $g->closed_at !== null) {
                return 0;
            }
            $left = (int) $g->remaining;
            DB::table(self::GRANTS)->where('id', $grantId)->update(['remaining' => 0, 'closed_at' => now(), 'closed_as' => $as, 'closed_left' => $left]);
            if ($left > 0) {
                // (an ended grant was out of the balance already: its line only records what was lost)
                self::ledger((int) $g->user_id, -$left, $as . ($by ? ':' . $by : ''), $grantId . ':' . $left);
            }

            return $left;
        });
    }

    /**
     * Mails accounts whose Free Tokens end within $hours (once per grant) to their strongest ninja.
     * Returns mails sent.
     */
    public static function warnEnding(?int $hours = null, int $limit = 300): int
    {
        $hours ??= max(1, (int) config('genjutsu.free_tokens.warn_hours', 24));
        $sent = 0;
        $rows = DB::table(self::GRANTS)->whereNull('closed_at')->whereNull('warned_at')->where('remaining', '>', 0)
            ->where('expires_at', '>', now())->where('expires_at', '<=', now()->addHours($hours))
            ->where('created_at', '<=', now()->subHours($hours))   // a short gift needs no warning right after it came
            ->orderBy('id')->limit($limit)->get();
        foreach ($rows as $g) {
            if (DB::table(self::GRANTS)->where('id', $g->id)->whereNull('warned_at')->update(['warned_at' => now()]) !== 1) {
                continue;
            }
            $left = number_format((int) $g->remaining);
            if (self::mail((int) $g->user_id, 'Your Free Tokens end soon',
                "{$left} of your Free Tokens end on " . self::date(CarbonImmutable::parse((string) $g->expires_at)) . " (game time).\n\n"
                . "Spend them in the game's shops before then: they are used first there. What is left after that time is gone.")) {
                $sent++;
            }
        }

        return $sent;
    }

    /** The welcome gift is on and worth something. */
    public static function welcomeAmount(): int
    {
        if (!config('genjutsu.free_tokens.welcome_enabled', true)) {
            return 0;
        }

        return max(0, min(self::MAX_GRANT, (int) config('genjutsu.free_tokens.welcome_amount', 2500)));
    }

    public static function welcomeDays(): int
    {
        return max(0, min(self::MAX_DAYS, (int) config('genjutsu.free_tokens.welcome_days', 7)));
    }

    /** What the account would get as its welcome gift right now (0 = nothing: taken, off, or held back). */
    public static function welcomeOffer(User $user): int
    {
        if ($user->free_tokens_welcome_at !== null || self::heldBack($user)) {
            return 0;
        }

        return self::welcomeAmount();
    }

    /**
     * The welcome gift, once per account (and per device and connection, see heldBack()): given with
     * the free Ninja Emblem trial, or at the first sign-in to the game when no trial is offered.
     * Returns the amount given (0 = nothing).
     */
    public static function welcome(User $user): int
    {
        $amount = self::welcomeAmount();
        if ($amount < 1 || $user->free_tokens_welcome_at !== null) {
            return 0;
        }

        $given = DB::transaction(function () use ($user, $amount) {
            /** @var User|null $locked */
            $locked = User::whereKey($user->id)->lockForUpdate()->first();
            if (!$locked || $locked->free_tokens_welcome_at !== null) {
                return 0;
            }
            $held = self::heldBack($locked);
            $locked->forceFill(['free_tokens_welcome_at' => now()])->save();
            $user->forceFill(['free_tokens_welcome_at' => $locked->free_tokens_welcome_at])->syncOriginalAttribute('free_tokens_welcome_at');
            if ($held) {
                return 0;
            }

            // real tokens since 2026-11-22: players found expiring Free Tokens confusing
            \App\Game\Support\Wallet::addTokens((int) $locked->id, $amount, 'welcome');

            return $amount;
        });
        if ($given > 0) {
            self::mail((int) $user->id, 'Your welcome gift: ' . number_format($given) . ' Tokens',
                'Welcome, ninja! ' . number_format($given) . ' Tokens are on your account. They never expire: spend them anywhere in the game.');
        }

        return $given;
    }

    /**
     * One welcome gift per device and a few per connection: another account from the same browser
     * mark, or too many accounts from the same sign-up address, already got one.
     */
    public static function heldBack(User $user): bool
    {
        $got = fn () => DB::table('users')->where('id', '!=', $user->id)->whereNotNull('free_tokens_welcome_at');
        if (config('genjutsu.free_tokens.welcome_one_per_device', true)) {
            $devices = DB::table('login_events')->where('user_id', $user->id)->whereNotNull('device')->distinct()->pluck('device')->all();
            if ($user->registration_device) {
                $devices[] = (string) $user->registration_device;
            }
            $devices = array_values(array_unique($devices));
            if ($devices) {
                if ($got()->whereIn('registration_device', $devices)->exists()) {
                    return true;
                }
                $others = DB::table('login_events')->whereIn('device', $devices)->where('user_id', '!=', $user->id)->distinct()->pluck('user_id')->all();
                if ($others && $got()->whereIn('id', $others)->exists()) {
                    return true;
                }
            }
        }
        $perIp = (int) config('genjutsu.free_tokens.welcome_per_ip', 3);
        if ($perIp > 0 && $user->registration_ip && $got()->where('registration_ip', $user->registration_ip)->count() >= $perIp) {
            return true;
        }

        return false;
    }

    /** A mail without rewards to the account's strongest ninja; false when it has none yet. */
    public static function mail(int $userId, string $title, string $body): bool
    {
        $id = Character::where('user_id', $userId)->orderByDesc('level')->orderBy('id')->value('id');
        if (!$id) {
            return false;
        }
        CharacterMail::send((int) $id, $title, $body);

        return true;
    }

    private static function note(array $takes): string
    {
        return mb_substr(implode(',', array_map(fn ($id, $n) => $id . ':' . $n, array_keys($takes), $takes)), 0, 255);
    }

    private static function ledger(int $userId, int $delta, string $reason, string $note = ''): void
    {
        self::$changed[$userId] = true;
        DB::table(self::LEDGER)->insert([
            'user_id' => $userId, 'delta' => $delta, 'balance_after' => self::balance($userId),
            'reason' => mb_substr($reason, 0, 40), 'note' => $note === '' ? null : $note, 'created_at' => now(),
        ]);
    }
}
