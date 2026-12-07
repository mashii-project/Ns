<?php

namespace App\Support;

use App\Game\Support\GameDb;
use App\Game\Support\Rewards;
use App\Models\ActivityClaim;
use App\Models\ActivityPost;
use App\Models\Character;
use App\Models\User;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;

/**
 * The website Activity feed. Game events create posts; other players can
 * claim a small reward from each post (once per post, a few per day).
 */
class ActivityFeed
{
    /** The same character posts the same kind of thing at most this often. */
    private const COOLDOWN_MINUTES = 20;

    public static function enabled(): bool
    {
        return (bool) config('genjutsu.activity.enabled', true);
    }

    /**
     * Add a post. Never throws: a feed problem must not break the game action
     * that triggered it.
     */
    public static function post(Character $character, string $type, string $message, bool $withReward = true, ?string $cooldownKey = null): ?ActivityPost
    {
        if (!self::enabled() || !isset(ActivityPost::TYPES[$type])) {
            return null;
        }

        try {
            $user = $character->relationLoaded('user') ? $character->user : $character->user()->first(['id', 'banned_at']);
            if (!$user || $user->banned_at !== null) {
                return null;
            }

            if (!Cache::add('activity:' . $character->id . ':' . ($cooldownKey ?? $type), 1, now()->addMinutes(self::COOLDOWN_MINUTES))) {
                return null;
            }

            $reward = trim((string) config('genjutsu.activity.claim_reward', ''));

            return ActivityPost::create([
                'character_id' => $character->id,
                'type' => $type,
                'message' => mb_substr($message, 0, 255),
                'reward' => $withReward && $reward !== '' ? $reward : null,
                'max_claims' => max(1, (int) config('genjutsu.activity.claims_per_post', 10)),
                'expires_at' => now()->addHours(max(1, (int) config('genjutsu.activity.post_hours', 48))),
            ]);
        } catch (\Throwable $e) {
            Log::warning('Activity post failed: ' . $e->getMessage());
            return null;
        }
    }

    public static function claimsLeftToday(User $user): int
    {
        $limit = max(0, (int) config('genjutsu.activity.daily_claims', 10));
        $start = now(config('genjutsu.game_timezone'))->startOfDay()->utc();
        $used = ActivityClaim::where('user_id', $user->id)->where('created_at', '>=', $start)->count();

        return max(0, $limit - $used);
    }

    /** @return array{0: bool, 1: string} */
    public static function claim(User $user, int $postId, Character $receiver): array
    {
        if ($receiver->user_id !== $user->id) {
            return [false, 'Choose one of your own characters.'];
        }

        if (self::claimsLeftToday($user) <= 0) {
            return [false, 'You have claimed all your rewards for today. Come back tomorrow!'];
        }

        return GameDb::transaction(function () use ($user, $postId, $receiver) {   // posts, claims and the receiver live in the game database
            /** @var ActivityPost|null $post */
            $post = ActivityPost::whereKey($postId)->lockForUpdate()->first();
            if (!$post || !$post->isClaimable()) {
                return [false, 'This reward is no longer available.'];
            }
            if (Character::whereKey($post->character_id)->value('user_id') === $user->id) {
                return [false, 'You cannot claim rewards from your own activity.'];
            }
            if (ActivityClaim::where('activity_post_id', $post->id)->where('user_id', $user->id)->exists()) {
                return [false, 'You already claimed this reward.'];
            }

            ActivityClaim::create(['activity_post_id' => $post->id, 'user_id' => $user->id, 'character_id' => $receiver->id]);
            $post->increment('claims');

            Rewards::grant($receiver, [$post->reward], 'activity.claim');

            return [true, 'Reward claimed for ' . $receiver->name . '!'];
        });
    }

    /** Human label of a reward id, e.g. "gold_1000" → "1,000 Gold". */
    public static function rewardLabel(?string $reward): string
    {
        if (!$reward) {
            return '';
        }
        [$id, $qty] = array_pad(explode(':', $reward, 2), 2, '1');
        foreach (['gold_' => 'Gold', 'tokens_' => 'Tokens', 'tp_' => 'TP', 'ss_' => 'SS'] as $prefix => $name) {
            if (str_starts_with($id, $prefix)) {
                return number_format((int) substr($id, strlen($prefix)) * max(1, (int) $qty)) . ' ' . $name;
            }
        }
        if (str_starts_with($id, 'xp_percent_')) {
            return substr($id, 11) . '% XP';
        }

        return 'a reward';
    }

    // ----------------------------------------------------------- PvP results

    /**
     * The PvP server writes battles straight to the database, so new wins are
     * picked up from pvp_battles by the scheduler.
     */
    public static function importPvpWins(): int
    {
        $cursor = (int) Cache::get('activity:pvp-cursor', 0);
        if ($cursor === 0) {
            // First run: start from now, do not flood the feed with history.
            Cache::forever('activity:pvp-cursor', max(1, (int) GameDb::table('pvp_battles')->max('id')));
            return 0;
        }

        $battles = GameDb::table('pvp_battles')->where('id', '>', $cursor)->orderBy('id')->limit(200)
            ->get(['id', 'team_a', 'team_b', 'winners', 'mode']);
        if ($battles->isEmpty()) {
            return 0;
        }

        $teams = $battles->map(fn ($b) => [
            'id' => (int) $b->id,
            'all' => array_map('intval', array_merge(json_decode($b->team_a, true) ?: [], json_decode($b->team_b, true) ?: [])),
            'winners' => array_map('intval', json_decode($b->winners, true) ?: []),
        ]);
        $names = Character::whereIn('id', $teams->flatMap(fn ($t) => $t['all'])->unique())->get(['id', 'name', 'user_id'])->keyBy('id');

        $posted = 0;
        foreach ($teams as $t) {
            $winners = array_values(array_filter(array_map(fn ($id) => $names[$id] ?? null, $t['winners'])));
            $losers = array_values(array_filter(array_map(fn ($id) => $names[$id] ?? null, array_diff($t['all'], $t['winners']))));
            if (!$winners || !$losers) {
                continue;
            }
            $message = count($winners) === 1 && count($losers) === 1
                ? $winners[0]->name . ' defeated ' . $losers[0]->name . ' in an Arena battle!'
                : implode(' & ', array_map(fn ($c) => $c->name, $winners)) . ' won a team battle in the Arena!';
            if (self::post($winners[0], 'battle', $message)) {
                $posted++;
            }
        }

        Cache::forever('activity:pvp-cursor', (int) $teams->last()['id']);

        return $posted;
    }
}
