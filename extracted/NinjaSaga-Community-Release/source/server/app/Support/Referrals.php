<?php

namespace App\Support;

use App\Game\Services\InviteService;
use App\Game\Services\MailService;
use App\Game\Support\BattleAudit;
use App\Game\Support\GameDb;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\CheatSignal;
use App\Models\PaymentOrder;
use App\Models\ReferralReward;
use App\Models\TokenLedgerEntry;
use App\Models\User;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * Invite friends. When a player who registered with an invite link gets a ninja to the required
 * level, the inviter and the friend both get reward_tokens, and the inviter a Friendship Kunai for
 * the game's Invite Friends shop. payOut() (job "referrals", every 10 minutes) writes a pending row
 * (referral_rewards) and checks it hold_hours later, so cheating found meanwhile counts:
 *  - an account removed, unverified or banned, the same device as the inviter, or a failed battle
 *    check of the friend: nothing (rejected);
 *  - the same sign-up network (real friends share a house or an internet cafe), cheat signals of the
 *    last 7 days on either account, a battle check without weight, or an inviter with
 *    monthly_auto_limit rewards paid this calendar month: staff decide (review, Admin > Invite rewards);
 *  - otherwise both accounts are paid at once.
 * The row and both accounts are locked in one transaction with the tokens and their ledger lines, so
 * a friend pays once at most. Players only see a general line, never what the check found.
 *
 * The inviter also gets a share of every Store purchase of the player it invited
 * (commission(): a percent of the tokens, Site Settings), except for accounts of its
 * own network or browser (a second account of the same person).
 */
class Referrals
{
    public const COMMISSION = 'referral';   // token ledger reason of an inviter's share

    /** Wallet ledger reasons of the level reward (written as game:referral.lv20.*). */
    public const INVITER = 'referral.lv20.inviter';

    public const INVITEE = 'referral.lv20.invitee';

    /** What a player is told when the check turned an invite down (never the detail). */
    public const NOT_PASSED = 'Did not pass the fair-play check.';

    public static function requiredLevel(): int
    {
        return max(1, (int) config('genjutsu.referral.required_level', 20));
    }

    /** Tokens each of the two gets (0 = none; the Friendship Kunai stays). */
    public static function rewardTokens(): int
    {
        return max(0, min(100000, (int) config('genjutsu.referral.reward_tokens', 2500)));
    }

    /** Hours between reaching the level and the fair-play check. */
    public static function holdHours(): int
    {
        return max(0, min(720, (int) config('genjutsu.referral.hold_hours', 24)));
    }

    /** Rewards one inviter is paid without staff in a calendar month (0 = no limit). */
    public static function monthlyLimit(): int
    {
        return max(0, (int) config('genjutsu.referral.monthly_auto_limit', 10));
    }

    /** Friendship Kunai the inviter gets with each reward. */
    public static function kunai(): int
    {
        return max(0, (int) config('genjutsu.referral.kunai', 1));
    }

    /** Percent of the tokens an invited player buys that its inviter gets (0 = off, at most 20). */
    public static function commissionPercent(): int
    {
        return max(0, min(20, (int) config('genjutsu.referral.commission_percent', 5)));
    }

    /** @return array{invited: int, reached: int, rewarded: int, share: int} */
    public static function stats(User $user): array
    {
        $invited = User::where('referred_by', $user->id)->whereNotNull('email_verified_at');
        $reached = (clone $invited)->whereIn('id', self::usersAtLevel((clone $invited)->pluck('id')->all()));

        return [
            'invited' => $invited->count(),
            'reached' => $reached->count(),
            'rewarded' => ReferralReward::where('inviter_id', $user->id)->where('state', ReferralReward::PAID)->count(),
            'share' => (int) TokenLedgerEntry::where('user_id', $user->id)->where('reason', self::COMMISSION)->sum('delta'),
        ];
    }

    /**
     * The players this account invited (verified accounts, newest first) for the Friends page: name,
     * strongest ninja's level, where the invite stands and its pill (ok, wait, bad or '').
     *
     * @return list<array{name: string, level: int, status: string, tone: string, note: ?string}>
     */
    public static function invitees(User $user, int $limit = 30): array
    {
        $friends = User::where('referred_by', $user->id)->whereNotNull('email_verified_at')->latest('id')->limit($limit)
            ->get(['id', 'username', 'banned_at', 'banned_until', 'referral_rewarded_at']);
        if ($friends->isEmpty()) {
            return [];
        }
        $ids = $friends->pluck('id')->all();
        $levels = Character::whereIn('user_id', $ids)->groupBy('user_id')->selectRaw('user_id, max(level) as top')->pluck('top', 'user_id');
        $states = ReferralReward::whereIn('invitee_id', $ids)->pluck('state', 'invitee_id');
        $need = self::requiredLevel();

        return $friends->map(function (User $f) use ($levels, $states, $need) {
            $level = (int) ($levels[$f->id] ?? 0);
            $state = $states[$f->id] ?? null;
            [$status, $tone] = match (true) {
                $state === ReferralReward::PAID => ['Paid', 'ok'],
                $state === ReferralReward::REJECTED => ['Not eligible', 'bad'],
                $state !== null => ['Checking', 'wait'],
                $f->referral_rewarded_at !== null => ['Done', ''],   // handled by the invite reward before 2026-11-29
                $f->isBanned() => ['Not eligible', 'bad'],
                $level >= $need => ['Checking', 'wait'],
                default => ["Level $level/$need", ''],
            };

            return ['name' => (string) $f->username, 'level' => $level, 'status' => $status, 'tone' => $tone,
                'note' => $tone === 'bad' ? self::NOT_PASSED : null];
        })->all();
    }

    /**
     * The inviter's share of a delivered Store order of the player it invited. Runs inside
     * Fulfillment::complete's transaction (the order row is locked there): the tokens go on the
     * inviter's account with a token ledger line tied to the order, once per order. Nothing for a
     * banned inviter or one of the buyer's own network or browser.
     *
     * @return array{inviter: User, tokens: int}|null what was paid, for commissionNote()
     */
    public static function commission(PaymentOrder $order, User $buyer): ?array
    {
        $percent = self::commissionPercent();
        $tokens = intdiv(max(0, (int) $order->tokens) * $percent, 100);
        if ($tokens <= 0 || !$buyer->referred_by || (int) $buyer->referred_by === (int) $buyer->id) {
            return null;
        }
        if (TokenLedgerEntry::where('payment_order_id', $order->id)->where('reason', self::COMMISSION)->exists()) {
            return null;
        }
        /** @var User|null $inviter */
        $inviter = User::whereKey($buyer->referred_by)->lockForUpdate()->first();
        if (!$inviter || $inviter->isBanned()) {
            return null;
        }
        $sameNetwork = $inviter->registration_ip && $inviter->registration_ip === $buyer->registration_ip;
        $sameBrowser = (AntiCheat::linkedAccounts((int) $buyer->id)[(int) $inviter->id]['devices'] ?? 0) > 0;
        if ($sameNetwork || $sameBrowser) {
            Log::info('Invite share skipped', ['order' => $order->public_id, 'inviter' => $inviter->id, 'same_network' => $sameNetwork, 'same_browser' => $sameBrowser]);

            return null;
        }

        $inviter->tokens = (int) $inviter->tokens + $tokens;
        $inviter->save();
        TokenLedgerEntry::create([
            'user_id' => $inviter->id,
            'delta' => $tokens,
            'balance_after' => (int) $inviter->tokens,
            'reason' => self::COMMISSION,
            'payment_order_id' => $order->id,
            'note' => mb_substr("$percent% of {$buyer->username}'s purchase {$order->public_id}", 0, 255),
        ]);

        return ['inviter' => $inviter, 'tokens' => $tokens];
    }

    /** After the purchase's transaction: a line in the inviter's in-game mail (the game database is its own). */
    public static function commissionNote(array $paid, User $buyer): void
    {
        $character = Character::where('user_id', $paid['inviter']->id)->orderByDesc('level')->first();
        if (!$character) {
            return;
        }
        try {
            MailService::send($character, 'Invite share',
                "Your friend {$buyer->username} bought tokens in the Store. As their inviter you got {$paid['tokens']} Tokens. They are already on your account. Thank you for inviting!", []);
            \App\Social\Discord::dmCharacter((int) $character->id, "🎁 Invite share: your friend bought tokens, so you got **{$paid['tokens']} Tokens** on your Genjutsu account. Thank you for inviting!");
        } catch (\Throwable $e) {
            Log::warning('Invite share mail failed', ['inviter' => $paid['inviter']->id, 'error' => $e->getMessage()]);
        }
    }

    /**
     * The job "referrals" (every 10 minutes): a pending row for every invited friend that reached the
     * level, then the fair-play check of every row that is due. Returns the rewards paid.
     */
    public static function payOut(): int
    {
        if (self::rewardTokens() <= 0 && self::kunai() <= 0) {
            return 0;   // invites give nothing on this server
        }
        self::queueReached();

        $paid = 0;
        ReferralReward::where('state', ReferralReward::PENDING)->where('due_at', '<=', now())
            ->chunkById(100, function ($rows) use (&$paid) {
                foreach ($rows as $row) {
                    if (self::check((int) $row->id) === ReferralReward::PAID) {
                        $paid++;
                    }
                }
            });

        return $paid;
    }

    /**
     * Staff approve a row waiting for review (Admin > Invite rewards): both accounts are paid as the
     * check pays. Returns paid, gone (an account was removed), banned, or done (decided already).
     */
    public static function approve(ReferralReward $reward, User $staff): string
    {
        $paid = null;
        $result = DB::transaction(function () use ($reward, $staff, &$paid) {
            $row = ReferralReward::whereKey($reward->id)->lockForUpdate()->first();
            if (!$row || $row->state !== ReferralReward::REVIEW) {
                return 'done';
            }
            [$invitee, $inviter] = self::lockAccounts($row);
            if (!$invitee || !$inviter) {
                return 'gone';
            }
            if ($invitee->isBanned() || $inviter->isBanned()) {
                return 'banned';
            }
            $paid = self::pay($row, $invitee, $inviter, (int) $staff->id);

            return 'paid';
        });
        if ($paid !== null) {
            self::announce($paid);
        }

        return $result;
    }

    /** Staff turn a row waiting for review down: nothing is paid. The note stays for staff. False when decided already. */
    public static function reject(ReferralReward $reward, User $staff, string $note = ''): bool
    {
        return DB::transaction(function () use ($reward, $staff, $note) {
            $row = ReferralReward::whereKey($reward->id)->lockForUpdate()->first();
            if (!$row || $row->state !== ReferralReward::REVIEW) {
                return false;
            }
            $reasons = (array) $row->reasons;
            if (trim($note) !== '') {
                $reasons['staff'] = mb_substr(trim($note), 0, 200);
            }
            self::close($row, $reasons, (int) $staff->id);

            return true;
        });
    }

    /** Of these accounts, the ones with a character at the required level (game database). */
    private static function usersAtLevel(array $userIds): array
    {
        return $userIds ? Character::whereIn('user_id', $userIds)->where('level', '>=', self::requiredLevel())
            ->distinct()->pluck('user_id')->all() : [];
    }

    /**
     * A pending row for every invited friend (verified, not banned, invite not handled yet) with a
     * ninja at the required level and no row yet; checked hold_hours later.
     */
    private static function queueReached(): void
    {
        User::query()
            ->whereNotNull('referred_by')->whereColumn('referred_by', '!=', 'id')
            ->whereNull('referral_rewarded_at')   // also the invites the reward before 2026-11-29 handled
            ->whereNotNull('email_verified_at')->whereNull('banned_at')
            ->whereNotIn('id', ReferralReward::query()->select('invitee_id'))
            ->select(['id', 'referred_by'])
            ->chunkById(500, function ($users) {
                $atLevel = array_flip(self::usersAtLevel($users->pluck('id')->all()));
                foreach ($users as $u) {
                    if (!isset($atLevel[$u->id])) {
                        continue;
                    }
                    try {
                        (new ReferralReward())->forceFill([
                            'invitee_id' => (int) $u->id,
                            'inviter_id' => (int) $u->referred_by,
                            'state' => ReferralReward::PENDING,
                            'reached_at' => now(),
                            'due_at' => now()->addHours(self::holdHours()),
                        ])->save();
                    } catch (UniqueConstraintViolationException) {
                        // another run wrote it a moment ago
                    }
                }
            });
    }

    /** The fair-play check of one due row, then paid, review or rejected. Returns the new state (null: nothing to do). */
    private static function check(int $rowId): ?string
    {
        $paid = null;
        $state = DB::transaction(function () use ($rowId, &$paid) {
            $row = ReferralReward::whereKey($rowId)->lockForUpdate()->first();
            if (!$row || $row->state !== ReferralReward::PENDING || $row->due_at === null || $row->due_at->isFuture()) {
                return null;
            }
            [$invitee, $inviter] = self::lockAccounts($row);
            [$reject, $review] = self::findings($invitee, $inviter);
            if ($reject !== []) {
                self::close($row, $reject + $review, null);

                return ReferralReward::REJECTED;
            }
            if ($review !== []) {
                $row->forceFill(['state' => ReferralReward::REVIEW, 'reasons' => $review])->save();

                return ReferralReward::REVIEW;
            }
            $paid = self::pay($row, $invitee, $inviter, null);

            return ReferralReward::PAID;
        });
        if ($paid !== null) {
            self::announce($paid);
        }

        return $state;
    }

    /** Both accounts of a row locked in id order (two checks never wait on each other): [invitee, inviter], null when removed. */
    private static function lockAccounts(ReferralReward $row): array
    {
        $ids = array_values(array_unique(array_filter([(int) $row->invitee_id, (int) $row->inviter_id])));
        sort($ids);
        $users = User::whereIn('id', $ids)->orderBy('id')->lockForUpdate()->get()->keyBy('id');

        return [$users->get((int) $row->invitee_id), $row->inviter_id ? $users->get((int) $row->inviter_id) : null];
    }

    /**
     * What the fair-play check finds: [reasons to reject, reasons for staff], each code => detail
     * (ReferralReward::REASONS). Runs inside the transaction that locked both accounts.
     *
     * @return array{0: array<string, mixed>, 1: array<string, mixed>}
     */
    private static function findings(?User $invitee, ?User $inviter): array
    {
        if (!$invitee || !$inviter) {
            return [['account_gone' => $invitee ? 'inviter' : 'friend'], []];
        }
        $reject = $review = [];
        $who = fn (callable $test) => implode(', ', array_keys(array_filter(['friend' => $test($invitee), 'inviter' => $test($inviter)])));

        if (($unverified = $who(fn (User $u) => $u->email_verified_at === null)) !== '') {
            $reject['not_verified'] = $unverified;
        }
        if (($banned = $who(fn (User $u) => $u->isBanned())) !== '') {
            $reject['banned'] = $banned;
        }

        // the same browser mark (user_traces), or the same one at sign-up
        $marks = (int) (AntiCheat::linkedAccounts((int) $invitee->id)[(int) $inviter->id]['devices'] ?? 0);
        $signUp = filled($invitee->registration_device) && $invitee->registration_device === $inviter->registration_device;
        if ($marks > 0 || $signUp || (int) $invitee->id === (int) $inviter->id) {
            $reject['same_device'] = $marks > 0 ? "$marks shared browser mark(s)" : 'same browser at sign-up';
        }

        if ($inviter->registration_ip && $inviter->registration_ip === $invitee->registration_ip) {
            $review['same_ip'] = true;
        }

        // the friend's failed battle checks: one with weight fails the invite, one without goes to staff
        $failed = GameDb::table('battle_audits')->where('user_id', $invitee->id)->where('ok', 0)
            ->selectRaw('reason, count(*) as n')->groupBy('reason')->pluck('n', 'reason');
        $list = fn ($rows) => $rows->map(fn ($n, $reason) => ($reason ?: 'unknown') . ' x' . (int) $n)->implode(', ');
        $weighted = $failed->filter(fn ($n, $reason) => (BattleAudit::ENFORCED[$reason] ?? 1) > 0);
        if ($weighted->isNotEmpty()) {
            $reject['failed_audit'] = $list($weighted);
        } elseif ($failed->isNotEmpty()) {
            $review['audit_note'] = $list($failed);
        }

        $signals = CheatSignal::whereIn('user_id', [$invitee->id, $inviter->id])->where('weight', '>', 0)
            ->where('created_at', '>=', now()->subDays(7))->groupBy('user_id')->selectRaw('user_id, sum(weight) as total')->pluck('total', 'user_id');
        if ($signals->isNotEmpty()) {
            $review['cheat_signals'] = collect(['friend' => (int) $invitee->id, 'inviter' => (int) $inviter->id])
                ->filter(fn ($id) => isset($signals[$id]))->map(fn ($id, $whose) => $whose . ' ' . (int) $signals[$id])->implode(', ');
        }

        $limit = self::monthlyLimit();
        if ($limit > 0) {
            $paid = ReferralReward::where('inviter_id', $inviter->id)->where('state', ReferralReward::PAID)
                ->where('paid_at', '>=', now()->startOfMonth())->count();
            if ($paid >= $limit) {
                $review['monthly_limit'] = "$paid paid this month";
            }
        }

        return [$reject, $review];
    }

    /**
     * Pays both accounts, inside the transaction that locked the row and both accounts: the row paid,
     * the friend's invite closed, reward_tokens to each with its ledger line. Returns what announce() tells.
     */
    private static function pay(ReferralReward $row, User $invitee, User $inviter, ?int $staffId): array
    {
        $tokens = self::rewardTokens();
        $row->forceFill(['state' => ReferralReward::PAID, 'paid_at' => now(), 'decided_by' => $staffId])->save();
        User::whereKey($invitee->id)->update(['referral_rewarded_at' => now()]);
        if ($tokens > 0) {
            $level = self::requiredLevel();
            Wallet::addTokens((int) $inviter->id, $tokens, self::INVITER, "Invite reward #{$row->id}: friend {$invitee->username} reached level $level");
            Wallet::addTokens((int) $invitee->id, $tokens, self::INVITEE, "Invite reward #{$row->id}: invited by {$inviter->username}");
        }

        return ['row' => (int) $row->id, 'invitee' => $invitee, 'inviter' => $inviter, 'tokens' => $tokens];
    }

    /** A row ends without pay; the friend's invite is closed. */
    private static function close(ReferralReward $row, array $reasons, ?int $staffId): void
    {
        $row->forceFill(['state' => ReferralReward::REJECTED, 'reasons' => $reasons ?: null, 'decided_by' => $staffId])->save();
        User::whereKey($row->invitee_id)->update(['referral_rewarded_at' => now()]);
    }

    /**
     * After the payment's transaction (the game database and Discord are apart): the inviter's
     * Friendship Kunai, a notice mail without attachments to each account's strongest ninja, and a
     * Discord message. A failure here is logged; the tokens are paid already.
     */
    private static function announce(array $paid): void
    {
        /** @var User $invitee */
        $invitee = $paid['invitee'];
        /** @var User $inviter */
        $inviter = $paid['inviter'];
        $level = self::requiredLevel();
        $tokens = (int) $paid['tokens'];
        $amount = number_format($tokens);

        try {
            $kunai = self::kunai();
            $have = $kunai > 0 ? (int) State::userUpdate((int) $inviter->id, InviteService::KUNAI, fn ($v) => (int) $v + $kunai, 0) : 0;
            $character = self::strongest((int) $inviter->id);
            if ($character) {
                MailService::send($character, 'Invite reward',
                    "Your friend {$invitee->username} reached level $level and passed the fair-play check."
                    . ($tokens > 0 ? " You both got $amount Tokens. Yours are already on your account." : '')
                    . ($kunai > 0 ? " You also got a Friendship Kunai (you have $have now): trade them for rewards in the Invite Friends panel." : '')
                    . ' Thank you for inviting!', []);
                \App\Social\Discord::dmCharacter((int) $character->id, $tokens > 0
                    ? "🎁 Invite reward: your friend {$invitee->username} reached level $level, so you both got **$amount Tokens** on Genjutsu. Thank you for inviting!"
                    : "🎁 Invite reward: your friend {$invitee->username} reached level $level. Your Friendship Kunai is waiting in the game!");
            }
        } catch (\Throwable $e) {
            Log::warning('Invite reward notice failed', ['reward' => $paid['row'], 'user' => $inviter->id, 'error' => $e->getMessage()]);
        }

        if ($tokens <= 0) {
            return;
        }
        try {
            $character = self::strongest((int) $invitee->id);
            if ($character) {
                MailService::send($character, "A gift from your friend's invite",
                    "You reached level $level after joining with the invite of {$inviter->username}, so you both got $amount Tokens. "
                    . 'Yours are already on your account. Have fun, ninja!', []);
                \App\Social\Discord::dmCharacter((int) $character->id,
                    "🎁 A gift from your friend's invite: you reached level $level, so **$amount Tokens** are on your Genjutsu account. Have fun!");
            }
        } catch (\Throwable $e) {
            Log::warning('Invite reward notice failed', ['reward' => $paid['row'], 'user' => $invitee->id, 'error' => $e->getMessage()]);
        }
    }

    private static function strongest(int $userId): ?Character
    {
        return Character::where('user_id', $userId)->orderByDesc('level')->orderBy('id')->first();
    }
}
