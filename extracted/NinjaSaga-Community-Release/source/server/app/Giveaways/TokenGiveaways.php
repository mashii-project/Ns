<?php

namespace App\Giveaways;

use App\Game\Events\EventAnnouncer;
use App\Models\Character;
use App\Models\DiscordLink;
use App\Models\NewsPost;
use App\Models\TokenGiveaway;
use App\Models\TokenGiveawayEntry;
use App\Models\TokenGiveawayWinner;
use App\Models\User;
use App\Social\Discord;
use App\Support\EventTimes;
use App\Support\FreeTokens;
use App\Support\GameClock;
use Carbon\CarbonImmutable;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

/**
 * Free Token giveaways run by the Discord bot. The job "giveaways" (every minute) takes each step once:
 *  1. the weekly automatic giveaway: its row for the current or next week (unique series);
 *  2. what is due opens: the bot posts the message with the Join button, and a news post (shared to
 *     the Discord news channel by the job "social" and listed in the news RSS feed) says it runs;
 *  3. while open, the message's participant count follows the entries (at most once a minute);
 *  4. what is over is drawn (one transaction, the giveaway row locked), the prizes are delivered as
 *     Free Tokens with a game mail, then the message shows the winners and a new message names them.
 *     A Discord failure there is tried again on later runs (announced_at); the draw never runs twice.
 *
 * Staff-only draw rules (never shown to players in any text, page, message, mail or API): entries
 * of banned accounts, of accounts whose Discord link is gone or changed, of last giveaways' winners
 * (and their device group) and all but one random entry of each device group are left out.
 */
final class TokenGiveaways
{
    /** Why the draw left an entry out: for staff only. */
    public const SKIPPED = [
        'banned' => 'Banned account',
        'unlinked' => 'Discord link gone or changed',
        'recent_winner' => 'Won a recent giveaway (sits out)',
        'same_device' => 'Same device as another entry (one of them drawn at random)',
        'has_emblem' => 'Has the Ninja Emblem for good (an Emblem prize is no use to them)',
    ];

    public const MAX_WINNERS = 100;

    private const COLOR = 0x8F2FD6;

    /** The participant count on the message changes at most this often. */
    private const EDIT_SECONDS = 60;

    public static function enabled(): bool
    {
        return (bool) config('genjutsu.giveaways.enabled', true);
    }

    public static function channelId(): string
    {
        $id = (string) config('genjutsu.giveaways.channel_id');

        return preg_match('/^\d{5,25}$/', $id) ? $id : '';
    }

    /** Why giveaways cannot open on Discord now (null = they can). For staff. */
    public static function notReady(): ?string
    {
        return match (true) {
            !self::enabled() => 'Giveaways are off (Site Settings, Community, Free Token giveaways).',
            !Discord::botReady() => 'The Discord bot is not set up (Site Settings, Community, Discord: application ID, bot token, server ID).',
            self::channelId() === '' => 'No giveaway channel is set (Site Settings, Community, Free Token giveaways).',
            default => null,
        };
    }

    /** The job "giveaways". @return list<string> what changed */
    public static function run(): array
    {
        if (!self::enabled()) {
            return ['giveaways are off'];
        }
        $done = array_filter([self::ensureWeekly(), self::ensureEmblem()]);

        return array_values(array_merge($done, self::openDue(), self::refreshCounts(), self::drawDue(), self::deliverDue(), self::announceDue()));
    }

    // ---- 1. the weekly giveaway --------------------------------------------------------------

    /**
     * The automatic giveaways run one after another, each every_days long from the anchor day at
     * hour (game time). The current window, or the first one when the anchor is still ahead:
     * [start, end, series] (UTC).
     */
    public static function weeklyWindow(?CarbonImmutable $now = null, string $series = 'auto'): array
    {
        $tz = (string) config('genjutsu.game_timezone');
        $now = ($now ?? now()->toImmutable())->setTimezone($tz);
        $hour = max(0, min(23, (int) config("genjutsu.giveaways.$series.hour", 20)));
        $days = max(1, min(14, (int) config("genjutsu.giveaways.$series.every_days", $series === 'emblem' ? 7 : 3)));
        $anchor = CarbonImmutable::parse((string) config("genjutsu.giveaways.$series.anchor", '2026-11-23'), $tz)->setTime($hour, 0);

        $start = $anchor;
        if ($now->greaterThanOrEqualTo($anchor)) {
            $start = $anchor->addDays(intdiv((int) $anchor->diffInDays($now, true), $days) * $days);
            while ($start->addDays($days)->lessThanOrEqualTo($now)) {
                $start = $start->addDays($days);
            }
        }

        return [$start->utc(), $start->addDays($days)->utc(), $series . ':' . $start->format('Y-m-d')];
    }

    /**
     * A prize between prize_min and prize in steps: an amount's chance falls with the square of its
     * height, so most prizes are small and the biggest is rare.
     */
    public static function drawPrize(): int
    {
        $low = max(1, (int) config('genjutsu.giveaways.auto.prize_min', 500));
        $high = max($low, (int) config('genjutsu.giveaways.auto.prize', 2500));
        $step = max(1, (int) config('genjutsu.giveaways.auto.step', 100));
        $weights = [];
        for ($a = $low; $a <= $high; $a += $step) {
            $weights[$a] = (int) round(1000000 / (($a / $low) ** 2));
        }
        $roll = random_int(1, array_sum($weights));
        foreach ($weights as $a => $w) {
            if (($roll -= $w) <= 0) {
                return $a;
            }
        }

        return $low;
    }

    /** Makes sure the current automatic giveaway exists (once per window, even if staff cancelled it). */
    public static function ensureWeekly(): ?string
    {
        if (!config('genjutsu.giveaways.auto.enabled', true) || self::notReady() !== null) {
            return null;
        }
        [$start, $end, $series] = self::weeklyWindow();
        if (TokenGiveaway::where('series', $series)->exists()) {
            return null;
        }
        $g = new TokenGiveaway([
            'title' => 'Token Giveaway',
            'prize' => self::drawPrize(),
            'prize_min' => null,
            'prize_days' => 1,
            'winners' => max(1, min(self::MAX_WINNERS, (int) config('genjutsu.giveaways.auto.winners', 1))),
            'starts_at' => $start,
            'ends_at' => $end,
        ]);
        $g->series = $series;
        try {
            $g->save();
        } catch (UniqueConstraintViolationException) {
            return null;
        }

        return "scheduled the giveaway {$series}";
    }

    /** Makes sure the current weekly Ninja Emblem giveaway exists (once per window, as ensureWeekly). */
    public static function ensureEmblem(): ?string
    {
        if (!config('genjutsu.giveaways.emblem.enabled', false) || self::notReady() !== null) {
            return null;
        }
        [$start, $end, $series] = self::weeklyWindow(null, 'emblem');
        if (TokenGiveaway::where('series', $series)->exists()) {
            return null;
        }
        $g = new TokenGiveaway([
            'title' => 'Ninja Emblem Giveaway',
            'prize' => max(1, min(90, (int) config('genjutsu.giveaways.emblem.days', 7))),
            'prize_min' => null,
            'prize_days' => 1,
            'winners' => max(1, min(self::MAX_WINNERS, (int) config('genjutsu.giveaways.emblem.winners', 1))),
            'starts_at' => $start,
            'ends_at' => $end,
        ]);
        $g->kind = 'emblem';
        $g->series = $series;
        try {
            $g->save();
        } catch (UniqueConstraintViolationException) {
            return null;
        }

        return "scheduled the giveaway {$series}";
    }

    // ---- 2. opening --------------------------------------------------------------------------

    /** @return list<string> */
    public static function openDue(): array
    {
        $done = [];
        foreach (TokenGiveaway::where('status', 'scheduled')->where('starts_at', '<=', now())->orderBy('starts_at')->limit(10)->get() as $g) {
            if ($g->ends_at->lessThanOrEqualTo(now())) {
                // its whole time passed before it could open: nobody could join, nothing to draw
                TokenGiveaway::whereKey($g->id)->where('status', 'scheduled')->update([
                    'status' => 'cancelled', 'updated_at' => now(),
                    'error' => mb_substr('Never opened: ' . ($g->error ?? self::notReady() ?? 'its time passed'), 0, 255),
                ]);
                $done[] = "giveaway #{$g->id} never opened";
                continue;
            }
            $done[] = self::open($g);
        }

        return $done;
    }

    /** Posts the giveaway on Discord and opens it (the job, or staff's "Post again"). */
    public static function open(TokenGiveaway $g): string
    {
        $lock = Cache::lock('token-giveaway:open:' . $g->id, 30);
        if (!$lock->get()) {
            return "giveaway #{$g->id} is being opened";
        }
        try {
            $g->refresh();
            if ($g->status !== 'scheduled') {
                return "giveaway #{$g->id} is {$g->status}";
            }
            if (($why = self::notReady()) !== null) {
                $g->forceFill(['error' => $why])->save();

                return "giveaway #{$g->id} waits: $why";
            }
            $channel = self::channelId();
            try {
                $messageId = Discord::postMessage($channel, array_merge(self::message($g, 'open'), self::ping()));
            } catch (\Throwable $e) {
                $g->forceFill(['error' => mb_substr($e->getMessage(), 0, 255)])->save();

                return "giveaway #{$g->id} could not open: " . mb_substr($e->getMessage(), 0, 120);
            }
            $g->forceFill(['status' => 'open', 'channel_id' => $channel, 'message_id' => $messageId,
                'shown_entries' => $g->entries, 'edited_at' => now(), 'error' => null])->save();
            self::news($g);

            return "opened giveaway #{$g->id}";
        } finally {
            $lock->release();
        }
    }

    /** The news post (once per giveaway) when the announce setting is on. */
    private static function news(TokenGiveaway $g): void
    {
        if (!config('genjutsu.giveaways.announce', true) || $g->news_post_id !== null) {
            return;
        }
        $source = 'giveaway:token:' . $g->id;
        $label = GameClock::forView()['label'];
        [$sg, $su] = EventTimes::both($g->starts_at);
        [$eg, $eu] = EventTimes::both($g->ends_at);
        $emblem = $g->isEmblem();
        $post = EventAnnouncer::publish($source, [
            'title' => $emblem ? 'Ninja Emblem giveaway on Discord' : 'Token giveaway on Discord',
            'summary' => $g->prizeLine() . '. Join on our Discord until ' . $eg . ' ' . $label . '.',
            'body' => ($emblem ? "A free Ninja Emblem giveaway is running on our Discord.\n\n" : "A Token giveaway is running on our Discord.\n\n")
                . '**Prize:** ' . $g->prizeLine() . "\n\n"
                . "**Starts:** {$sg} {$label} ({$su} UTC)\n\n"
                . "**Ends:** {$eg} {$label} ({$eu} UTC)\n\n"
                . 'To join, link your game account to Discord (website Settings, Discord section), then press Join on the giveaway message in our Discord. '
                . ($emblem ? 'The winner gets the Ninja Emblem on their account by themselves. Players who have the Emblem for good cannot join.'
                    : 'The winner gets the Tokens on their account by themselves.')
                . "\n\n[See the participants](" . route('site.giveaways.show', $g->id) . ')',
        ]) ?? NewsPost::where('source_key', $source)->first();
        if ($post) {
            $g->forceFill(['news_post_id' => $post->id])->save();
        }
    }

    // ---- 3. the participant count ------------------------------------------------------------

    /** @return list<string> */
    public static function refreshCounts(): array
    {
        if (self::notReady() !== null) {
            return [];
        }
        $done = [];
        $due = TokenGiveaway::where('status', 'open')->whereNotNull('message_id')->whereColumn('entries', '!=', 'shown_entries')
            ->where('ends_at', '>', now())
            ->where(fn ($q) => $q->whereNull('edited_at')->orWhere('edited_at', '<=', now()->subSeconds(self::EDIT_SECONDS)))
            ->orderBy('id')->limit(20)->get();
        foreach ($due as $g) {
            $count = $g->entries;
            try {
                Discord::editMessage((string) $g->channel_id, (string) $g->message_id, self::message($g, 'open'));
                $g->forceFill(['shown_entries' => $count, 'edited_at' => now()])->save();
                $done[] = "giveaway #{$g->id} shows $count participant(s)";
            } catch (\Throwable $e) {
                $g->forceFill(['edited_at' => now(), 'error' => mb_substr($e->getMessage(), 0, 255)])->save();
            }
        }

        return $done;
    }

    // ---- 4. the draw ---------------------------------------------------------------------------

    /** @return list<string> */
    public static function drawDue(): array
    {
        $done = [];
        foreach (TokenGiveaway::where('status', 'open')->where('ends_at', '<=', now())->orderBy('ends_at')->limit(10)->pluck('id') as $id) {
            if (($n = self::draw((int) $id)) !== null) {
                $done[] = "drew giveaway #$id: $n winner(s)";
            }
        }

        return $done;
    }

    /**
     * Draws an open giveaway whose time is over: entries that cannot win get their skipped code, the
     * winners are picked at random from the rest; status and winners are written together.
     * Returns how many won (null = nothing to draw: not open, not over, or drawn already).
     */
    public static function draw(int $id): ?int
    {
        return DB::transaction(function () use ($id) {
            $g = TokenGiveaway::whereKey($id)->lockForUpdate()->first();
            if ($g === null || $g->status !== 'open' || $g->ends_at === null || $g->ends_at->isFuture()) {
                return null;
            }
            $entries = TokenGiveawayEntry::where('giveaway_id', $g->id)->orderBy('id')->get();
            $skipped = self::skips($g, $entries);
            $pool = $entries->reject(fn (TokenGiveawayEntry $e) => isset($skipped[$e->id]))->values()->all();
            $won = self::pick($pool, $g->winners);

            foreach (array_unique($skipped) as $code) {
                TokenGiveawayEntry::whereIn('id', array_keys($skipped, $code, true))->update(['skipped' => $code]);
            }
            foreach ($won as $place => $e) {
                TokenGiveawayEntry::whereKey($e->id)->update(['won' => true]);
                TokenGiveawayWinner::create(['giveaway_id' => $g->id, 'user_id' => $e->user_id, 'discord_id' => $e->discord_id, 'prize' => self::prizeFor($g, $place)]);
            }
            $g->forceFill(['status' => 'ended', 'drawn_at' => now(), 'entries' => $entries->count()])->save();

            return count($won);
        });
    }

    /**
     * What the winner of this place gets (place 0 = the first one drawn). With a lowest prize the amounts
     * step down evenly from prize to prize_min (to the nearest 10); otherwise everyone gets prize.
     */
    public static function prizeFor(TokenGiveaway $g, int $place): int
    {
        $top = (int) $g->prize;
        $low = $g->prize_min;
        if ($low === null || (int) $low >= $top || $g->winners <= 1) {
            return $top;
        }
        $low = (int) $low;
        if ($place >= $g->winners - 1) {
            return $low;
        }
        $amount = $top - ($top - $low) * max(0, $place) / ($g->winners - 1);

        return max($low, min($top, (int) (round($amount / 10) * 10)));
    }

    /**
     * Entries that cannot win: [entry id => code]. Staff only (see SKIPPED); players are never told.
     *
     * @param Collection<int, TokenGiveawayEntry> $entries
     */
    private static function skips(TokenGiveaway $g, Collection $entries): array
    {
        $skipped = [];
        $ids = $entries->pluck('user_id')->unique()->values()->all();
        $users = [];
        $links = [];
        foreach (array_chunk($ids, 500) as $chunk) {
            $users += User::whereIn('id', $chunk)->get()->keyBy('id')->all();
            $links += DiscordLink::whereIn('user_id', $chunk)->pluck('discord_id', 'user_id')->all();
        }
        foreach ($entries as $e) {
            $user = $users[$e->user_id] ?? null;
            if ($user !== null && $user->isBanned()) {
                $skipped[$e->id] = 'banned';
            } elseif ($user === null || (string) ($links[$e->user_id] ?? '') !== (string) $e->discord_id) {
                $skipped[$e->id] = 'unlinked';
            } elseif ($g->isEmblem() && $user->hasLastingEmblem()) {
                $skipped[$e->id] = 'has_emblem';   // bought the Emblem for good after joining
            }
        }

        // winners of the last N giveaways and of every giveaway drawn in the last days (and every
        // account of their device group) sit out this one. The days keep last week's winner out
        // when staff ran an extra giveaway between two weekly ones.
        $left = $entries->reject(fn ($e) => isset($skipped[$e->id]));
        $sitOut = max(0, (int) config('genjutsu.giveaways.sit_out', 1));
        $sitDays = max(0, (int) config('genjutsu.giveaways.sit_out_days', 8));
        $recent = [];
        if ($sitOut > 0 || $sitDays > 0) {
            $drawn = fn () => TokenGiveaway::where('status', 'ended')->where('id', '!=', $g->id)->whereNotNull('drawn_at');
            $before = $sitOut > 0 ? $drawn()->orderByDesc('drawn_at')->orderByDesc('id')->limit($sitOut)->pluck('id')->all() : [];
            if ($sitDays > 0) {
                $before = array_merge($before, $drawn()->where('drawn_at', '>', now()->subDays($sitDays))->pluck('id')->all());
            }
            $recent = TokenGiveawayWinner::whereIn('giveaway_id', array_unique($before))->distinct()->pluck('user_id')->map(fn ($id) => (int) $id)->all();
        }
        $group = self::deviceGroups(array_values(array_unique(array_merge($left->pluck('user_id')->map(fn ($id) => (int) $id)->all(), $recent))));
        $hot = array_flip(array_map(fn ($id) => $group[$id], $recent));
        foreach ($left as $e) {
            if (isset($hot[$group[(int) $e->user_id]])) {
                $skipped[$e->id] = 'recent_winner';
            }
        }

        // one entry per device group takes part, chosen at random
        $byGroup = [];
        foreach ($left as $e) {
            if (!isset($skipped[$e->id])) {
                $byGroup[$group[(int) $e->user_id]][] = $e->id;
            }
        }
        foreach ($byGroup as $members) {
            if (count($members) > 1) {
                $keep = $members[random_int(0, count($members) - 1)];
                foreach ($members as $id) {
                    if ($id !== $keep) {
                        $skipped[$id] = 'same_device';
                    }
                }
            }
        }

        return $skipped;
    }

    /**
     * Accounts that share a browser mark (signed in from it in the last 30 days, or registered on it)
     * form one group: [user id => group key].
     *
     * @param list<int> $userIds
     */
    public static function deviceGroups(array $userIds): array
    {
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
        foreach (array_chunk($userIds, 500) as $chunk) {
            $marks = DB::table('login_events')->whereIn('user_id', $chunk)->where('result', 'ok')->whereNotNull('device')
                ->where('created_at', '>=', now()->subDays(30))->select('user_id', 'device')->distinct()->get();
            foreach ($marks as $m) {
                $union('u' . $m->user_id, 'd' . $m->device);
            }
            foreach (DB::table('users')->whereIn('id', $chunk)->whereNotNull('registration_device')->pluck('registration_device', 'id') as $id => $device) {
                if ((string) $device !== '') {
                    $union('u' . $id, 'd' . $device);
                }
            }
        }
        $groups = [];
        foreach ($userIds as $id) {
            $groups[$id] = $find('u' . $id);
        }

        return $groups;
    }

    /** Up to $n items at random, without replacement. */
    private static function pick(array $pool, int $n): array
    {
        $count = count($pool);
        for ($i = 0; $i < min($n, $count); $i++) {
            $j = random_int($i, $count - 1);
            [$pool[$i], $pool[$j]] = [$pool[$j], $pool[$i]];
        }

        return array_slice($pool, 0, max(0, min($n, $count)));
    }

    // ---- delivery ------------------------------------------------------------------------------

    /** @return list<string> */
    public static function deliverDue(): array
    {
        $n = 0;
        $failed = null;
        foreach (TokenGiveawayWinner::whereNull('delivered_at')->orderBy('id')->limit(200)->pluck('id') as $id) {
            try {
                $n += self::deliver((int) $id) ? 1 : 0;
            } catch (\Throwable $e) {
                $failed ??= $e;   // the other winners still get theirs; the job fails after them, so staff see it
            }
        }
        if ($failed !== null) {
            throw $failed;
        }

        return $n ? ["delivered $n prize(s)"] : [];
    }

    /** Puts one winner's prize on the account with a game mail; safe to run again (grant source + ref). */
    public static function deliver(int $winnerId): bool
    {
        return DB::transaction(function () use ($winnerId) {
            $w = TokenGiveawayWinner::whereKey($winnerId)->lockForUpdate()->first();
            if ($w === null || $w->delivered_at !== null) {
                return false;
            }
            $g = TokenGiveaway::findOrFail($w->giveaway_id);
            $amount = (int) ($w->prize ?? $g->prize);
            if ($g->isEmblem()) {
                $ok = self::deliverEmblem($w, $g, $amount);
                if ($ok) {
                    $userId = (int) $w->user_id;
                    DB::afterCommit(fn () => Discord::dmUser($userId, "🎉 You won the **{$g->title}** on the Genjutsu Discord! Your prize is already on your account. Congratulations!"));
                }

                return $ok;
            }
            // real tokens since 2026-11-22; once per winner and giveaway, also if delivered_at was lost
            $w->forceFill(['delivered_at' => now()])->save();
            if (DB::table('token_ledger')->where('user_id', $w->user_id)->where('note', 'giveaway.' . $g->id)->exists()) {
                return true;
            }
            \App\Game\Support\Wallet::addTokens((int) $w->user_id, $amount, 'giveaway.' . $g->id);
            $prize = number_format($amount);
            FreeTokens::mail((int) $w->user_id, "You won {$prize} Tokens",
                "You won the {$g->title} on our Discord! {$prize} Tokens are on your account. Congratulations!");
            $userId = (int) $w->user_id;
            DB::afterCommit(fn () => Discord::dmUser($userId, "🎉 You won **{$prize} Tokens** in the **{$g->title}** on the Genjutsu Discord! They are already on your account. Congratulations!"));

            return true;
        });
    }

    /**
     * A Ninja Emblem prize (inside deliver()'s transaction, the winner row locked): days of Emblem on
     * the account (Rewards::grantEmblem: from today, or added to an Emblem that still runs). Someone
     * who got the Emblem for good after the draw gets Tokens instead, so the win is never empty.
     */
    private static function deliverEmblem(TokenGiveawayWinner $w, TokenGiveaway $g, int $days): bool
    {
        $w->forceFill(['delivered_at' => now()])->save();
        $user = User::find($w->user_id);
        if ($user === null) {
            return true;
        }
        if ($user->hasLastingEmblem()) {
            $tokens = 100 * max(1, $days);
            \App\Game\Support\Wallet::addTokens((int) $user->id, $tokens, 'giveaway.' . $g->id);
            FreeTokens::mail((int) $user->id, 'You won the Ninja Emblem Giveaway',
                'You won the ' . $g->title . ' on our Discord! You already have the Ninja Emblem for good, so ' . number_format($tokens) . ' Tokens are on your account instead. Congratulations!');

            return true;
        }
        \App\Game\Support\Rewards::grantEmblem($user, $days);
        $until = $user->fresh()->emblem_expires_at?->setTimezone((string) config('genjutsu.game_timezone'))->format('j M Y, H:i');
        FreeTokens::mail((int) $user->id, 'You won a ' . $g->emblemLine(),
            'You won the ' . $g->title . ' on our Discord! Your Ninja Emblem is on' . ($until ? ' until ' . $until . ' (server time)' : '') . '. Congratulations!');

        return true;
    }

    // ---- the winners on Discord ----------------------------------------------------------------

    /** @return list<string> */
    public static function announceDue(): array
    {
        if (self::notReady() !== null) {
            return [];
        }
        $done = [];
        foreach (TokenGiveaway::where('status', 'ended')->whereNotNull('drawn_at')->whereNull('announced_at')->orderBy('id')->limit(10)->get() as $g) {
            if (TokenGiveawayWinner::where('giveaway_id', $g->id)->whereNull('delivered_at')->exists()) {
                continue;   // prizes first
            }
            $done[] = self::announce($g);
        }

        return $done;
    }

    /** The message shows the winners, then a new message names them. Failing: tried again on the next run. */
    public static function announce(TokenGiveaway $g): string
    {
        if ($g->message_id === null || $g->channel_id === null) {
            $g->forceFill(['announced_at' => now()])->save();

            return "giveaway #{$g->id} had no Discord message";
        }
        $winners = TokenGiveawayWinner::where('giveaway_id', $g->id)->orderBy('id')->get();
        $ids = $winners->pluck('discord_id')->map(fn ($id) => (string) $id)->all();
        try {
            try {
                Discord::editMessage($g->channel_id, $g->message_id, self::message($g, 'ended', $ids));
            } catch (\Throwable $e) {
                // the message may be gone (deleted by a moderator): the winners still get their message
                if (!str_contains($e->getMessage(), 'HTTP 404')) {
                    throw $e;
                }
            }
            if ($ids) {
                Discord::postMessage($g->channel_id, self::winnersMessage($g, $winners));
            }
        } catch (\Throwable $e) {
            $g->forceFill(['error' => mb_substr($e->getMessage(), 0, 255)])->save();

            return "the winners of giveaway #{$g->id} wait for Discord: " . mb_substr($e->getMessage(), 0, 120);
        }
        $g->forceFill(['announced_at' => now(), 'error' => null])->save();

        return "announced the winners of giveaway #{$g->id}";
    }

    // ---- staff ---------------------------------------------------------------------------------

    /** Cancels a scheduled or open giveaway; its Discord message says so. Returns a note for staff. */
    public static function cancel(TokenGiveaway $g): string
    {
        if (TokenGiveaway::whereKey($g->id)->whereIn('status', ['scheduled', 'open'])->update(['status' => 'cancelled', 'updated_at' => now()]) !== 1) {
            return 'It was not scheduled or open anymore.';
        }
        $g->refresh();
        if ($g->message_id === null || $g->channel_id === null) {
            return 'Cancelled.';
        }
        try {
            Discord::editMessage($g->channel_id, $g->message_id, self::message($g, 'cancelled'));

            return 'Cancelled; the Discord message says so.';
        } catch (\Throwable $e) {
            $g->forceFill(['error' => mb_substr($e->getMessage(), 0, 255)])->save();

            return 'Cancelled, but the Discord message could not be changed: ' . mb_substr($e->getMessage(), 0, 150);
        }
    }

    /** Ends an open giveaway now, draws, delivers and announces. Returns a note for staff. */
    public static function endNow(TokenGiveaway $g): string
    {
        if (TokenGiveaway::whereKey($g->id)->where('status', 'open')->update(['ends_at' => now(), 'updated_at' => now()]) !== 1) {
            return 'It is not open.';
        }
        $n = self::draw($g->id);
        if ($n === null) {
            return 'It was drawn already.';
        }
        foreach (TokenGiveawayWinner::where('giveaway_id', $g->id)->whereNull('delivered_at')->pluck('id') as $id) {
            self::deliver((int) $id);
        }
        $note = self::notReady() === null ? ' ' . ucfirst(self::announce($g->refresh())) . '.' : '';

        return "Drawn: $n winner(s), prizes delivered." . $note;
    }

    // ---- Discord messages ----------------------------------------------------------------------

    /**
     * The ping of a new giveaway's message (config genjutsu.giveaways.ping: "everyone", "here" or
     * "" for none), so nobody misses it. Only the first post pings: edits never do. The bot needs the
     * "Mention @everyone, @here and All Roles" permission in the channel.
     */
    private static function ping(): array
    {
        $who = (string) config('genjutsu.giveaways.ping', 'everyone');
        if (!in_array($who, ['everyone', 'here'], true)) {
            return [];
        }

        return ['content' => '@' . $who, 'allowed_mentions' => ['parse' => ['everyone']]];
    }

    /** The giveaway's message: open (Join button), ended (the winners) or cancelled. */
    public static function message(TokenGiveaway $g, string $state, array $winnerIds = []): array
    {
        $end = $g->ends_at->getTimestamp();
        $lines = ['**' . $g->prizeLine() . '**'];
        $components = [];
        if ($state === 'open') {
            $lines[] = "Ends <t:$end:R> (<t:$end:f>)";
            $lines[] = '';
            $lines[] = 'Press Join to enter. You need a game account linked to Discord.'
                . ($g->isEmblem() ? ' Not for players who have the Ninja Emblem for good.' : '');
            $components = [['type' => 1, 'components' => [
                ['type' => 2, 'style' => 1, 'label' => 'Join', 'emoji' => ['name' => "\u{1F389}"], 'custom_id' => 'gw:join:' . $g->id],
                ['type' => 2, 'style' => 5, 'label' => 'Participants', 'url' => route('site.giveaways.show', $g->id)],
                ['type' => 2, 'style' => 5, 'label' => 'Link your account', 'url' => route('site.settings') . '#discord'],
            ]]];
        } elseif ($state === 'ended') {
            $lines[] = "Ended <t:$end:R>";
            $lines[] = '';
            $lines[] = $winnerIds ? '**Winners:** ' . implode(', ', array_map(fn ($id) => "<@$id>", $winnerIds)) : 'No winners this time.';
            if ($winnerIds) {
                $lines[] = 'Prizes delivered.';
            }
        } else {
            $lines[] = 'This giveaway was cancelled.';
        }

        return [
            'embeds' => [[
                'title' => mb_substr($g->title, 0, 200),
                'url' => route('site.giveaways.show', $g->id),
                'color' => self::COLOR,
                'description' => implode("\n", $lines),
                'fields' => [['name' => 'Participants', 'value' => number_format($g->entries), 'inline' => true]],
            ]],
            'components' => $components,
            'allowed_mentions' => ['parse' => []],
        ];
    }

    /**
     * The message that names the winners (they are mentioned, so Discord tells them). With different
     * prizes every winner is listed with their own amount, in the order they were drawn.
     *
     * @param Collection<int, TokenGiveawayWinner>|null $winners the giveaway's winners; loaded when not given
     */
    public static function winnersMessage(TokenGiveaway $g, ?Collection $winners = null): array
    {
        $winners ??= TokenGiveawayWinner::where('giveaway_id', $g->id)->orderBy('id')->get();
        $ids = $winners->pluck('discord_id')->map(fn ($id) => (string) $id)->all();
        $amounts = $winners->map(fn (TokenGiveawayWinner $w) => (int) ($w->prize ?? $g->prize));
        $until = $g->drawn_at ?? now()->toImmutable();
        $until = $until->addDays($g->prize_days)->getTimestamp();

        if ($g->isEmblem()) {
            $content = "\u{1F389} Congratulations " . implode(', ', array_map(fn ($id) => "<@$id>", $ids)) . '! '
                . (count($ids) === 1 ? 'You won a **' . $g->emblemLine() . '**' : 'You won a **' . $g->emblemLine() . '** each')
                . " in the {$g->title}. It is on your game account now.";
        } elseif ($amounts->unique()->count() > 1) {
            $list = $winners->map(fn (TokenGiveawayWinner $w) => '<@' . $w->discord_id . '> won **' . number_format((int) ($w->prize ?? $g->prize)) . ' Tokens**')->implode("\n");
            $content = "\u{1F389} Congratulations to the winners of the {$g->title}!\n{$list}\nThe Tokens are on your game accounts now.";
        } else {
            $prize = number_format((int) ($amounts->first() ?? $g->prize));
            $content = "\u{1F389} Congratulations " . implode(', ', array_map(fn ($id) => "<@$id>", $ids)) . '! '
                . (count($ids) === 1 ? "You won **{$prize} Tokens**" : "You won **{$prize} Tokens** each")
                . " in the {$g->title}. They are on your game account now.";
        }

        return [
            'content' => $content,
            'allowed_mentions' => ['users' => array_slice($ids, 0, 100)],
            'message_reference' => ['message_id' => (string) $g->message_id, 'fail_if_not_exists' => false],
        ];
    }

    // ---- the website ---------------------------------------------------------------------------

    /** The name players see for each account: its strongest ninja. @param list<int> $userIds @return array<int, string> */
    public static function ninjaNames(array $userIds): array
    {
        $names = [];
        foreach (array_chunk(array_values(array_unique($userIds)), 500) as $chunk) {
            foreach (Character::whereIn('user_id', $chunk)->orderByDesc('level')->orderBy('id')->get(['user_id', 'name']) as $c) {
                $names[(int) $c->user_id] ??= (string) $c->name;
            }
        }

        return $names;
    }

    /** The giveaway's Discord message, for links. */
    public static function messageUrl(TokenGiveaway $g): ?string
    {
        $guild = (string) config('social.discord.guild_id');

        return $g->message_id && $g->channel_id && $guild !== '' ? "https://discord.com/channels/$guild/{$g->channel_id}/{$g->message_id}" : null;
    }
}
