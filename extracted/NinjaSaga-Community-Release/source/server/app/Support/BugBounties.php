<?php

namespace App\Support;

use App\Game\Services\MailService;
use App\Game\Support\Wallet;
use App\Giveaways\TokenGiveaways;
use App\Models\BugBounty;
use App\Models\Character;
use App\Models\DiscordLink;
use App\Models\User;
use App\Social\Discord;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * Bug Bounty: staff write down a confirmed bug report (admin Bug bounties) with its reward by
 * severity (config bounty.severities, always within bounty.min_tokens..max_tokens) and pay it once:
 *  - pay() locks the row and moves it from pending to paid with one conditional update, in the same
 *    transaction as the Tokens (ledger reason reward.bug_report), so a double click or two staff at
 *    once pay it one time;
 *  - once the payment is saved the player gets a notice mail on their strongest ninja and a Discord
 *    DM when their Discord is linked.
 * The Bug Hunters list (/bug-bounty) and the Weekly Update name players by their ninja only, never
 * by the account name they sign in with.
 */
final class BugBounties
{
    /** Severity => [label, what it covers] (the website's reward table). */
    public const LEVELS = [
        'minor' => ['Minor', 'Visual or text mistakes'],
        'medium' => ['Medium', 'A feature does not work as it should'],
        'major' => ['Major', 'Lost progress or rewards, broken battles'],
        'critical' => ['Critical', 'Exploits, crashes, risks to accounts or the economy'],
    ];

    /** The token ledger's reason for a bounty (the note says which one). */
    public const REASON = 'reward.bug_report';

    /** [min, max] Tokens one report can pay. @return array{int, int} */
    public static function range(): array
    {
        $min = max(1, (int) config('bounty.min_tokens', 3000));

        return [$min, max($min, (int) config('bounty.max_tokens', 10000))];
    }

    /** Severity => Tokens (config, kept within the range). @return array<string, int> */
    public static function rewards(): array
    {
        [$min, $max] = self::range();
        $out = [];
        foreach (array_keys(self::LEVELS) as $key) {
            $out[$key] = max($min, min($max, (int) config("bounty.severities.$key", $min)));
        }

        return $out;
    }

    public static function tokensFor(?string $severity): ?int
    {
        return self::rewards()[(string) $severity] ?? null;
    }

    /** The severity select: "Major (8,000 Tokens)". @return array<string, string> */
    public static function options(): array
    {
        $rewards = self::rewards();

        return array_map(fn (string $key) => self::LEVELS[$key][0] . ' (' . number_format($rewards[$key]) . ' Tokens)', array_combine(array_keys(self::LEVELS), array_keys(self::LEVELS)));
    }

    /** A whole number of Tokens within the range (form strings count when they are digits only). */
    public static function validTokens(mixed $tokens): bool
    {
        if (is_string($tokens) && preg_match('/^\d{1,9}$/', $tokens)) {
            $tokens = (int) $tokens;
        }
        [$min, $max] = self::range();

        return is_int($tokens) && $tokens >= $min && $tokens <= $max;
    }

    /**
     * Pays a pending bounty. true = paid now; false = it was paid already (a second click). Throws
     * \RuntimeException, and nothing changes, when it cannot be paid (amount outside the range, the
     * account is gone).
     */
    public static function pay(BugBounty|int $bounty, ?int $staffId = null): bool
    {
        $id = $bounty instanceof BugBounty ? (int) $bounty->getKey() : $bounty;

        return DB::transaction(function () use ($id, $staffId) {
            $b = BugBounty::whereKey($id)->lockForUpdate()->first();
            if ($b === null) {
                throw new \RuntimeException('This bug bounty does not exist.');
            }
            if ($b->state !== 'pending') {
                return false;
            }
            $tokens = $b->tokens;
            if (!isset(self::LEVELS[$b->severity]) || !self::validTokens($tokens)) {
                [$min, $max] = self::range();
                throw new \RuntimeException('The reward must be between ' . number_format($min) . ' and ' . number_format($max) . ' Tokens.');
            }
            $userId = (int) $b->user_id;
            if (!User::whereKey($userId)->exists()) {
                throw new \RuntimeException('The player\'s account does not exist anymore.');
            }
            // the real guard: a second payment finds the row paid already and changes nothing
            $moved = BugBounty::whereKey($b->id)->where('state', 'pending')
                ->update(['state' => 'paid', 'paid_at' => now(), 'paid_by' => $staffId, 'updated_at' => now()]);
            if ($moved !== 1) {
                return false;
            }
            Wallet::addTokens($userId, $tokens, self::REASON, mb_substr('bounty #' . $b->id . ': ' . $b->title, 0, 255));
            $title = (string) $b->title;
            DB::afterCommit(fn () => self::tell($userId, $tokens, $title));

            return true;
        });
    }

    /** The player hears of the payment: a notice mail on their strongest ninja, a Discord DM when linked. */
    private static function tell(int $userId, int $tokens, string $title): void
    {
        $amount = number_format($tokens);
        $bug = rtrim(trim($title), '.!? ');
        try {
            if (($ninja = self::strongestNinja($userId)) !== null) {
                MailService::send($ninja, 'Thank you for your bug report!',
                    "$amount Tokens are on your account for your report: $bug. Thank you for helping us make Genjutsu better!", []);
            }
        } catch (\Throwable $e) {
            Log::warning('bug bounty mail not sent', ['user' => $userId, 'error' => mb_substr($e->getMessage(), 0, 160)]);
        }
        Discord::dmUser($userId, "Thank you for your bug report! **$amount Tokens** are on your Genjutsu account for: $bug.");
    }

    /** The account's strongest ninja (highest level, then the oldest): where its notices go. */
    public static function strongestNinja(int $userId): ?int
    {
        $id = Character::where('user_id', $userId)->orderByDesc('level')->orderBy('id')->value('id');

        return $id === null ? null : (int) $id;
    }

    /**
     * The name players see for each bounty: the ninja that reported it, else the account's strongest
     * ninja, else "A ninja".
     *
     * @param iterable<BugBounty> $bounties
     * @return array<int, string> bounty id => name
     */
    public static function names(iterable $bounties): array
    {
        $list = collect($bounties);
        $chars = [];
        foreach (array_chunk($list->pluck('character_id')->filter()->map(fn ($id) => (int) $id)->unique()->values()->all(), 500) as $chunk) {
            foreach (Character::whereIn('id', $chunk)->get(['id', 'user_id', 'name']) as $c) {
                $chars[(int) $c->id] = [(int) $c->user_id, (string) $c->name];
            }
        }
        $strongest = TokenGiveaways::ninjaNames($list->pluck('user_id')->map(fn ($id) => (int) $id)->all());
        $out = [];
        foreach ($list as $b) {
            $c = $chars[(int) $b->character_id] ?? null;
            $out[(int) $b->id] = $c !== null && $c[0] === (int) $b->user_id ? $c[1] : ($strongest[(int) $b->user_id] ?? 'A ninja');
        }

        return $out;
    }

    // ---- the admin's player search -------------------------------------------------------------

    /**
     * Accounts whose account name, ninja name or linked Discord name has this text.
     *
     * @return array<int, string> user id => label
     */
    public static function searchPlayers(string $search, int $limit = 25): array
    {
        $search = trim($search);
        if (mb_strlen($search) < 2) {
            return [];
        }
        $like = '%' . $search . '%';
        $ids = array_merge(
            User::where('username', 'like', $like)->orderBy('username')->limit($limit)->pluck('id')->all(),
            Character::where('name', 'like', $like)->orderByDesc('level')->limit($limit)->pluck('user_id')->all(),
            DiscordLink::where('discord_name', 'like', $like)->limit($limit)->pluck('user_id')->all(),
        );

        return self::labels(array_slice(array_values(array_unique(array_map('intval', $ids))), 0, $limit));
    }

    /**
     * "account · Ninja (Lv 30) · Discord: name" for the admin.
     *
     * @param list<int> $ids
     * @return array<int, string>
     */
    public static function labels(array $ids): array
    {
        if ($ids === []) {
            return [];
        }
        $users = User::whereIn('id', $ids)->pluck('username', 'id')->all();
        $ninjas = [];
        foreach (Character::whereIn('user_id', $ids)->orderByDesc('level')->orderBy('id')->get(['user_id', 'name', 'level']) as $c) {
            $ninjas[(int) $c->user_id] ??= $c->name . ' (Lv ' . (int) $c->level . ')';
        }
        $discord = DiscordLink::whereIn('user_id', $ids)->pluck('discord_name', 'user_id')->all();
        $out = [];
        foreach ($ids as $id) {
            if (isset($users[$id])) {
                $out[$id] = implode(' · ', array_filter([(string) $users[$id], $ninjas[$id] ?? null,
                    filled($discord[$id] ?? null) ? 'Discord: ' . $discord[$id] : null]));
            }
        }

        return $out;
    }

    /** The account's ninjas for the admin form: [character id => "Name (Lv 30)"]. @return array<int, string> */
    public static function ninjaOptions(?int $userId): array
    {
        if (!$userId) {
            return [];
        }

        return Character::where('user_id', $userId)->orderByDesc('level')->orderBy('id')->get(['id', 'name', 'level'])
            ->mapWithKeys(fn (Character $c) => [(int) $c->id => $c->name . ' (Lv ' . (int) $c->level . ')'])->all();
    }

    /** The account's linked Discord name, if any. */
    public static function discordName(?int $userId): ?string
    {
        return $userId ? DiscordLink::where('user_id', $userId)->value('discord_name') : null;
    }
}
