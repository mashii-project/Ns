<?php

namespace App\Social;

use App\Models\NewsPost;
use Illuminate\Support\Facades\Http;

/** A news post as a message in the Discord news channel, through the channel's webhook. */
final class DiscordNews
{
    public static function ready(): bool
    {
        return self::validWebhook((string) config('social.discord.news_webhook'));
    }

    public static function validWebhook(string $url): bool
    {
        return (bool) preg_match('#^https://(?:(?:ptb|canary)\.)?discord(?:app)?\.com/api/(?:v\d+/)?webhooks/\d{5,25}/[\w-]{20,120}$#', $url);
    }

    /** Posts the message; returns its id. */
    public static function post(NewsPost $post): string
    {
        $response = Http::acceptJson()->asJson()->timeout(10)->connectTimeout(4)
            ->post(config('social.discord.news_webhook') . '?wait=true', self::message($post));
        if ($response->status() === 429) {
            throw new RetryLater(max(1, (int) ceil((float) $response->json('retry_after', 5))), 'Discord: too many messages, waiting');
        }
        if (!$response->successful()) {
            throw new \RuntimeException('Discord: HTTP ' . $response->status() . ' ' . mb_substr((string) $response->json('message', $response->body()), 0, 160));
        }

        return (string) $response->json('id');
    }

    /** @return array<string, mixed> */
    public static function message(NewsPost $post): array
    {
        $everyone = (bool) config('social.discord.news_everyone', true);

        // @everyone only while the setting is on; no other mention can ever ping
        return ($everyone ? ['content' => '@everyone'] : []) + [
            'username' => 'Genjutsu',
            'avatar_url' => asset('img/app/icon-192.png'),
            'allowed_mentions' => ['parse' => $everyone ? ['everyone'] : []],
            'embeds' => [[
                'title' => mb_substr($post->title, 0, 256),
                'url' => route('site.news.show', $post->slug),
                'description' => $post->discordText(),   // the whole post, not a teaser
                'color' => 0x8F2FD6,
                'image' => ['url' => $post->imageUrl()],
                'timestamp' => $post->published_at?->toIso8601String(),
                'footer' => ['text' => (string) config('genjutsu.domain')],
            ]],
        ];
    }
}
