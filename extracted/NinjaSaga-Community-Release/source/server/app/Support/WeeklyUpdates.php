<?php

namespace App\Support;

use App\Models\BugBounty;
use App\Models\NewsPost;
use App\Models\WeeklyUpdate;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * The Weekly Update: staff write its change lines, attach the week's bug bounties and choose the
 * thank-you gift (config bounty.gift, always within min_tokens..max_tokens). publish() makes one news
 * post of it and starts the gift (App\Support\WeeklyGifts, job "weekly_gift"):
 *  - the post is "Weekly Update #N: <title>": the lines, the Bug hunters of the week (the update's
 *    paid bounties, by ninja name, never the account name) and the gift line at the end;
 *  - it is shared on Discord and in the RSS feed for Facebook by the job "social", and goes in the
 *    daily news e-mail (App\Mailing\Newsletter);
 *  - publishing locks the row and moves it once (published_at), so a double click makes one post;
 *  - attached bounties that are still pending move on to the next update.
 * Player texts are short English, never sentences built with a dash.
 */
final class WeeklyUpdates
{
    /** A dash sentence ("—", "–" or "--"): never in player texts. */
    public const DASH = '/\x{2014}|\x{2013}|--/u';

    public static function hasDash(?string $text): bool
    {
        return $text !== null && preg_match(self::DASH, $text) === 1;
    }

    /** [min, max] Tokens of the gift. @return array{int, int} */
    public static function giftRange(): array
    {
        $min = max(1, (int) config('bounty.gift.min_tokens', 500));

        return [$min, max($min, (int) config('bounty.gift.max_tokens', 2500))];
    }

    public static function defaultGift(): int
    {
        [$min, $max] = self::giftRange();

        return max($min, min($max, (int) config('bounty.gift.default_tokens', 1000)));
    }

    /** A whole number of Tokens within the gift range (form strings count when they are digits only). */
    public static function validGift(mixed $tokens): bool
    {
        if (is_string($tokens) && preg_match('/^\d{1,9}$/', $tokens)) {
            $tokens = (int) $tokens;
        }
        [$min, $max] = self::giftRange();

        return is_int($tokens) && $tokens >= $min && $tokens <= $max;
    }

    public static function nextNumber(): int
    {
        return (int) WeeklyUpdate::max('number') + 1;
    }

    /** What stops the update from being published, for staff (empty = ready). @return list<string> */
    public static function problems(WeeklyUpdate $u): array
    {
        $out = [];
        if ($u->isPublished()) {
            $out[] = 'It is published already.';
        }
        if ((int) $u->number < 1) {
            $out[] = 'It needs a number.';
        }
        if (trim((string) $u->title) === '') {
            $out[] = 'It needs a title.';
        }
        $lines = $u->cleanLines();
        if ($lines === []) {
            $out[] = 'It needs at least one change line.';
        }
        if (!self::validGift($u->gift_tokens)) {
            [$min, $max] = self::giftRange();
            $out[] = 'The gift must be between ' . number_format($min) . ' and ' . number_format($max) . ' Tokens.';
        }
        foreach (array_merge([(string) $u->title], $lines) as $text) {
            if (self::hasDash($text)) {
                $out[] = 'Write "' . mb_strimwidth($text, 0, 60, '...') . '" without a dash sentence (use a comma or a full stop).';
            }
        }

        return $out;
    }

    /**
     * The news post: title, summary and Markdown body. $bounties: the bounties to name (default: the
     * update's own); only paid ones are named.
     *
     * @param iterable<BugBounty>|null $bounties
     * @return array{title: string, summary: string, body: string}
     */
    public static function news(WeeklyUpdate $u, ?iterable $bounties = null): array
    {
        $hunters = self::hunters($bounties ?? ($u->exists ? $u->bounties()->where('state', 'paid')->orderBy('paid_at')->orderBy('id')->get() : []));
        $parts = [];
        if ($lines = $u->cleanLines()) {
            $parts[] = "**What changed**\n\n" . implode("\n", array_map(fn (string $line) => '- ' . self::sentence($line), $lines));
        }
        if ($hunters) {
            $parts[] = "**Bug hunters this week**\n\n" . implode("\n", array_map(
                fn (array $h) => '- **' . $h['name'] . '**: ' . number_format($h['tokens']) . ' Tokens', $hunters));
        }
        [, $max] = BugBounties::range();
        $parts[] = 'Found a bug? Report it and earn up to ' . number_format($max) . ' Tokens: [Bug Bounty](' . route('site.bounty') . ')';
        $parts[] = 'Every active ninja gets ' . number_format((int) $u->gift_tokens) . ' Tokens as a thank you.';

        return [
            'title' => mb_substr('Weekly Update #' . (int) $u->number . ': ' . trim((string) $u->title), 0, 150),
            'summary' => $hunters
                ? 'This week\'s fixes and new content, our bug hunters and a gift for every active ninja.'
                : 'This week\'s fixes and new content, and a gift for every active ninja.',
            'body' => implode("\n\n", $parts),
        ];
    }

    /**
     * The paid bounties of the list by player, most Tokens first (then the first paid).
     *
     * @param iterable<BugBounty> $bounties
     * @return list<array{name: string, tokens: int}>
     */
    public static function hunters(iterable $bounties): array
    {
        $paid = collect($bounties)->filter(fn (BugBounty $b) => $b->isPaid())->values();
        $names = BugBounties::names($paid);
        $by = [];
        foreach ($paid as $i => $b) {
            $key = (int) $b->user_id;
            $by[$key] ??= ['name' => str_replace(['*', '[', ']', '`'], '', $names[(int) $b->id] ?? 'A ninja'), 'tokens' => 0, 'at' => $i];
            $by[$key]['tokens'] += (int) $b->tokens;
        }
        usort($by, fn (array $a, array $b) => [$b['tokens'], $a['at']] <=> [$a['tokens'], $b['at']]);

        return array_map(fn (array $h) => ['name' => $h['name'], 'tokens' => $h['tokens']], $by);
    }

    /** A change line as a sentence: capital first letter, a full stop when it has no end mark. */
    private static function sentence(string $line): string
    {
        $line = trim($line);
        $line = mb_strtoupper(mb_substr($line, 0, 1)) . mb_substr($line, 1);

        return preg_match('/[\p{L}\p{N})"\']$/u', $line) ? $line . '.' : $line;
    }

    /**
     * What the Preview shows for the form as it is now (not saved yet): a copy of the update with the
     * form's title, number, lines and gift, and the paid bounties picked in the form.
     *
     * @param array<string, mixed> $data the form's state
     * @return array{WeeklyUpdate, Collection<int, BugBounty>}
     */
    public static function draft(WeeklyUpdate $record, array $data): array
    {
        $copy = $record->replicate();
        $copy->number = is_numeric($data['number'] ?? null) ? (int) $data['number'] : (int) $record->number;
        $copy->title = is_string($data['title'] ?? null) ? $data['title'] : (string) $record->title;
        $copy->lines = is_array($data['lines'] ?? null) ? array_values($data['lines']) : $record->lines;
        $copy->gift_tokens = is_numeric($data['gift_tokens'] ?? null) ? (int) $data['gift_tokens'] : (int) $record->gift_tokens;
        $ids = array_values(array_filter(array_map('intval', (array) ($data['bounty_ids'] ?? [])), fn (int $id) => $id > 0));
        $bounties = $ids === [] ? collect() : BugBounty::whereIn('id', $ids)->where('state', 'paid')
            ->where(fn ($q) => $q->whereNull('weekly_update_id')->when($record->exists, fn ($q) => $q->orWhere('weekly_update_id', $record->id)))
            ->orderBy('paid_at')->orderBy('id')->get();

        return [$copy, $bounties];
    }

    // ---- bounties of an update -------------------------------------------------------------------

    /**
     * Bounties staff can attach: those of no update yet (the last 60 days) and the update's own.
     *
     * @return array<int, string> id => "#12 · Aiko · Store price · 5,000 · Paid"
     */
    public static function bountyOptions(?WeeklyUpdate $u): array
    {
        $own = $u?->exists ? (int) $u->id : null;
        $list = BugBounty::query()
            ->where(fn ($q) => $q->where(fn ($q) => $q->whereNull('weekly_update_id')->where('created_at', '>=', now()->subDays(60)))
                ->when($own, fn ($q) => $q->orWhere('weekly_update_id', $own)))
            ->orderByDesc('id')->limit(200)->get();
        $names = BugBounties::names($list);

        return $list->mapWithKeys(fn (BugBounty $b) => [(int) $b->id => '#' . $b->id . ' · ' . ($names[(int) $b->id] ?? 'A ninja') . ' · '
            . mb_strimwidth((string) $b->title, 0, 60, '...') . ' · ' . number_format((int) $b->tokens) . ' · ' . (BugBounty::STATES[$b->state] ?? $b->state)])->all();
    }

    /**
     * A new update starts with the bounties of no update yet that are this week's: made or paid since
     * the last update was published, or still pending (one that moved on from the last update).
     *
     * @return list<int>
     */
    public static function thisWeek(): array
    {
        $last = WeeklyUpdate::whereNotNull('published_at')->max('published_at');
        $since = $last !== null ? CarbonImmutable::parse($last) : now()->subDays(7);

        return BugBounty::whereNull('weekly_update_id')->where('created_at', '>=', now()->subDays(60))
            ->where(fn ($q) => $q->where('state', 'pending')->orWhere('created_at', '>=', $since)->orWhere('paid_at', '>=', $since))
            ->orderBy('id')->pluck('id')->map(fn ($id) => (int) $id)->all();
    }

    /** The update names these bounties (pending or paid, of no other update) and lets go of the others. @param list<int|string> $ids */
    public static function attach(WeeklyUpdate $u, array $ids): void
    {
        $ids = array_values(array_unique(array_filter(array_map('intval', $ids), fn (int $id) => $id > 0)));
        DB::transaction(function () use ($u, $ids) {
            $locked = WeeklyUpdate::whereKey($u->id)->lockForUpdate()->first(['id', 'published_at']);
            if ($locked === null || $locked->published_at !== null) {
                return;   // published: what it names stays as the news says
            }
            BugBounty::where('weekly_update_id', $u->id)->whereNotIn('id', $ids)->update(['weekly_update_id' => null, 'updated_at' => now()]);
            if ($ids !== []) {
                BugBounty::whereIn('id', $ids)->whereNull('weekly_update_id')->update(['weekly_update_id' => $u->id, 'updated_at' => now()]);
            }
        });
    }

    // ---- publishing --------------------------------------------------------------------------------

    /**
     * Publishes the update: one news post (shared and in the daily e-mail by themselves), and the
     * gift starts (gift_state running). Throws \RuntimeException, and nothing changes, when it is
     * published already or not ready (problems()).
     */
    public static function publish(WeeklyUpdate|int $update, ?int $staffId = null): NewsPost
    {
        $id = $update instanceof WeeklyUpdate ? (int) $update->getKey() : $update;

        return DB::transaction(function () use ($id, $staffId) {
            $u = WeeklyUpdate::whereKey($id)->lockForUpdate()->first();
            if ($u === null) {
                throw new \RuntimeException('This weekly update does not exist.');
            }
            if ($u->isPublished()) {
                throw new \RuntimeException('Weekly Update #' . $u->number . ' is published already.');
            }
            if ($problems = self::problems($u)) {
                throw new \RuntimeException(implode(' ', $problems));
            }

            // pending bounties wait for the next update; the paid ones are named
            BugBounty::where('weekly_update_id', $u->id)->where('state', '!=', 'paid')->update(['weekly_update_id' => null, 'updated_at' => now()]);
            $news = self::news($u);
            $now = now();
            $post = new NewsPost([
                'title' => $news['title'],
                'server' => 'all',
                'summary' => $news['summary'],
                'body' => $news['body'],
                'is_pinned' => false,
                'published_at' => $now,
                'share' => true,
                'mail' => 'digest',
            ]);
            $post->author_id = $staffId;
            $post->save();

            // the real guard: a second publish finds it published and the whole transaction rolls back
            $moved = WeeklyUpdate::whereKey($u->id)->whereNull('published_at')->update([
                'news_post_id' => $post->id, 'published_at' => $now, 'published_by' => $staffId,
                'gift_state' => 'running', 'gift_cursor' => 0, 'gift_done_at' => null, 'updated_at' => $now,
            ]);
            if ($moved !== 1) {
                throw new \RuntimeException('Weekly Update #' . $u->number . ' is published already.');
            }

            return $post;
        });
    }
}
