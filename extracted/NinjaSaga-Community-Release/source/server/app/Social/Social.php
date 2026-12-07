<?php

namespace App\Social;

use App\Automation\Automation;
use App\Models\AutomationDeadLetter;
use App\Models\NewsPost;
use App\Models\SocialShare;
use Illuminate\Support\Facades\DB;

/**
 * News posts shared on the Discord news channel by the job "social" (every minute):
 *  - a published post set to "share" (automatic posts too, unless turned off) gets a share per
 *    platform that is set up, once (social_shares is unique per post and platform);
 *  - a failed share is tried again after 1 and 5 minutes; the third failure is a dead letter
 *    "social:<platform>"; "slow down" answers wait without using up a try.
 * The same posts are in the news RSS feed (NewsController::rss), which Zapier posts on the
 * Facebook Page: Meta only shows posts of a reviewed (Live) app to everyone.
 */
final class Social
{
    private const TRIES = 3;

    /** Minutes before the second and third try. */
    private const WAIT = [1, 5];

    /** @return list<string> the platforms set up */
    public static function platforms(): array
    {
        return array_values(array_filter(array_keys(SocialShare::PLATFORMS), fn (string $p) => self::ready($p)));
    }

    public static function ready(string $platform): bool
    {
        return match ($platform) {
            'discord' => DiscordNews::ready(),
            default => false,
        };
    }

    /** @return list<string> */
    public static function run(): array
    {
        if (!config('social.share.enabled', true)) {
            return ['sharing is off'];
        }
        return array_merge(self::queue(), self::sendDue());
    }

    /** Posts published in the last day that a platform did not get yet. @return list<string> */
    public static function queue(): array
    {
        $done = [];
        foreach (self::platforms() as $platform) {
            $posts = NewsPost::published()->where('share', true)->where('published_at', '>=', now()->subDay())
                ->when(!config('social.share.auto_posts', true), fn ($q) => $q->whereNull('source_key'))
                ->whereNotExists(fn ($q) => $q->select(DB::raw(1))->from('social_shares')
                    ->whereColumn('social_shares.news_post_id', 'news_posts.id')->where('social_shares.platform', $platform))
                ->orderBy('published_at')->limit(20)->get();
            foreach ($posts as $post) {
                SocialShare::firstOrCreate(['news_post_id' => $post->id, 'platform' => $platform], ['status' => 'pending']);
                $done[] = "queued \"{$post->title}\" for $platform";
            }
        }

        return $done;
    }

    /** @return list<string> */
    public static function sendDue(): array
    {
        $done = [];
        $due = SocialShare::with('post')->where('status', 'pending')
            ->where(fn ($q) => $q->whereNull('next_try_at')->orWhere('next_try_at', '<=', now()))
            ->orderBy('id')->limit(10)->get();
        foreach ($due as $share) {
            $done[] = self::send($share);
        }

        return $done;
    }

    public static function send(SocialShare $share): string
    {
        $post = $share->post;
        $label = SocialShare::PLATFORMS[$share->platform] ?? $share->platform;
        if ($post === null || !$post->isPublished() || !self::ready($share->platform)) {
            $share->update(['status' => 'failed', 'error' => $post === null || !$post->isPublished() ? 'The post was removed or unpublished.' : "$label is not set up anymore."]);

            return "skipped a share on $label";
        }

        try {
            $id = DiscordNews::post($post);
            $share->update(['status' => 'sent', 'remote_id' => mb_substr($id, 0, 80), 'sent_at' => now(), 'error' => null, 'next_try_at' => null, 'tries' => $share->tries + 1]);
            AutomationDeadLetter::open()->where('module', 'social:' . $share->platform)
                ->update(['resolution' => 'recovered', 'resolved_at' => now(), 'updated_at' => now()]);

            return "shared \"{$post->title}\" on $label";
        } catch (RetryLater $e) {
            $share->update(['next_try_at' => now()->addSeconds($e->seconds), 'error' => mb_substr($e->getMessage(), 0, 255)]);

            return "$label asked to wait {$e->seconds} s";
        } catch (\Throwable $e) {
            $tries = $share->tries + 1;
            $last = $tries >= self::TRIES;
            $share->update(['tries' => $tries, 'error' => mb_substr($e->getMessage(), 0, 255), 'status' => $last ? 'failed' : 'pending',
                'next_try_at' => $last ? null : now()->addMinutes(self::WAIT[$tries - 1] ?? 5)]);
            if ($last) {
                Automation::deadLetter('social:' . $share->platform, "Sharing \"{$post->title}\" on $label failed " . self::TRIES . ' times: ' . $e->getMessage(), self::TRIES);
            }

            return "sharing \"{$post->title}\" on $label failed ($tries/" . self::TRIES . ')';
        }
    }

    /** Failed shares of a post (or a platform) go again. */
    public static function retry(?int $postId = null, ?string $platform = null): int
    {
        return SocialShare::where('status', 'failed')
            ->when($postId, fn ($q) => $q->where('news_post_id', $postId))
            ->when($platform, fn ($q) => $q->where('platform', $platform))
            ->update(['status' => 'pending', 'tries' => 0, 'next_try_at' => null, 'error' => null]);
    }

    /** For the status page. @return array{ok: ?bool, text: string} */
    public static function summary(string $platform): array
    {
        if (!self::ready($platform)) {
            return ['ok' => null, 'text' => 'Not set up: Site Settings, Community'];
        }
        $last = SocialShare::where('platform', $platform)->whereIn('status', ['sent', 'failed'])->latest('updated_at')->first();
        $waiting = SocialShare::where('platform', $platform)->where('status', 'pending')->count();
        $text = match (true) {
            $last === null => 'Nothing shared yet',
            $last->status === 'sent' => 'Last post shared ' . $last->sent_at?->diffForHumans(),
            default => 'Last share failed: ' . $last->error,
        };

        return ['ok' => $last === null ? null : $last->status === 'sent', 'text' => $text . ($waiting ? " · $waiting waiting" : '')];
    }
}
