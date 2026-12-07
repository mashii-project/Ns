<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Models\NewsPost;
use App\Support\GameServers;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\View\View;

class NewsController extends Controller
{
    /** Items in the RSS feed. */
    public const RSS_ITEMS = 20;

    /**
     * The news as RSS 2.0: the posts that are shared (the post's "share" box and Site Settings,
     * Community, Sharing news), the same ones the Discord news channel gets. Zapier reads it and posts
     * each new item on the Facebook Page; Facebook takes the picture from the news page.
     */
    public function rss(): Response
    {
        $posts = config('social.share.enabled', true)
            ? NewsPost::published()->where('share', true)
                ->when(!config('social.share.auto_posts', true), fn ($q) => $q->whereNull('source_key'))
                ->orderByDesc('published_at')->orderByDesc('id')->limit(self::RSS_ITEMS)->get()
            : collect();
        $x = fn (string $text): string => htmlspecialchars($text, ENT_XML1 | ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
        $name = (string) config('app.name');

        $xml = '<?xml version="1.0" encoding="UTF-8"?>' . "\n"
            . '<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom"><channel>'
            . '<title>' . $x($name . ' News') . '</title>'
            . '<link>' . $x(route('site.news')) . '</link>'
            . '<description>' . $x('Events, sales and updates of ' . $name . '.') . '</description>'
            . '<language>en</language>'
            . '<atom:link href="' . $x(route('site.news.rss')) . '" rel="self" type="application/rss+xml"/>'
            . ($posts->isNotEmpty() ? '<lastBuildDate>' . $posts->first()->published_at->toRfc2822String() . '</lastBuildDate>' : '');
        foreach ($posts as $post) {
            $url = route('site.news.show', $post->slug);
            $image = $post->imageUrl();
            $type = match (strtolower(pathinfo((string) parse_url($image, PHP_URL_PATH), PATHINFO_EXTENSION))) {
                'png' => 'image/png',
                'webp' => 'image/webp',
                'gif' => 'image/gif',
                default => 'image/jpeg',
            };
            $xml .= '<item>'
                . '<title>' . $x($post->title) . '</title>'
                . '<link>' . $x($url) . '</link>'
                . '<guid isPermaLink="true">' . $x($url) . '</guid>'
                . '<pubDate>' . $post->published_at->toRfc2822String() . '</pubDate>'
                . '<description>' . $x($post->plainText()) . '</description>'   // the whole post: Zapier posts it on Facebook
                . '<enclosure url="' . $x($image) . '" length="0" type="' . $type . '"/>'
                . '</item>';
        }
        $xml .= '</channel></rss>';

        return response($xml, 200, [
            'Content-Type' => 'application/rss+xml; charset=UTF-8',
            'X-Content-Type-Options' => 'nosniff',
            'Cache-Control' => 'public, max-age=300',
        ]);
    }

    /** News of the chosen game server (and the posts for every server). */
    public function index(Request $request): View
    {
        $server = GameServers::resolve($request);
        $posts = NewsPost::published()->forServer($server)
            ->orderByDesc('is_pinned')->orderByDesc('published_at')
            ->paginate(10, ['id', 'title', 'slug', 'server', 'summary', 'body', 'image_path', 'source_key', 'is_pinned', 'published_at'])
            ->withQueryString();

        return view('site.news.index', ['posts' => $posts, 'server' => $server, 'servers' => GameServers::enabled()]);
    }

    public function show(string $slug): View|\Illuminate\Http\RedirectResponse
    {
        $post = NewsPost::published()->where('slug', $slug)->first();
        if ($post === null) {
            // a post that was replaced keeps its old link (shared on Discord, in mails): config genjutsu.news_moved
            $to = ((array) config('genjutsu.news_moved', []))[$slug] ?? null;
            abort_if($to === null, 404);
            $live = NewsPost::published()->where('slug', $to)->exists();

            return redirect($live ? route('site.news.show', $to) : route('site.news'), $live ? 301 : 302);
        }
        $scope = fn ($q) => $post->server === 'all' ? $q : $q->forServer($post->server);

        $newer = $scope(NewsPost::published())->where('published_at', '>', $post->published_at)->orderBy('published_at')->first(['title', 'slug']);
        $older = $scope(NewsPost::published())->where('published_at', '<', $post->published_at)->orderByDesc('published_at')->first(['title', 'slug']);

        return view('site.news.show', compact('post', 'newer', 'older'));
    }
}
