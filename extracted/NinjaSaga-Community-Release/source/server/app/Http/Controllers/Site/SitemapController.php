<?php

namespace App\Http\Controllers\Site;

use App\Giveaways\TokenGiveaways;
use App\Http\Controllers\Controller;
use App\Models\NewsPost;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Route;

/** sitemap.xml and robots.txt for search engines: the public pages and every published news post. */
class SitemapController extends Controller
{
    /** Public pages: route => how often they change. */
    private const PAGES = [
        'site.home' => 'daily', 'site.news' => 'daily', 'site.events' => 'daily', 'site.download' => 'weekly',
        'site.pve' => 'daily', 'site.pvp' => 'daily', 'site.clans' => 'daily', 'site.clanwar' => 'daily',
        'site.giveaways' => 'daily', 'site.seasons' => 'weekly', 'site.bounty' => 'weekly', 'site.register' => 'monthly',
    ];

    public function sitemap(): Response
    {
        $xml = Cache::remember('site:sitemap', 3600, function () {
            $urls = [];
            foreach (self::PAGES as $name => $freq) {
                if (Route::has($name) && ($name !== 'site.giveaways' || TokenGiveaways::enabled())) {
                    $urls[] = ['loc' => route($name), 'changefreq' => $freq];
                }
            }
            foreach (NewsPost::published()->orderByDesc('published_at')->limit(2000)->get(['slug', 'published_at', 'updated_at']) as $p) {
                $urls[] = ['loc' => route('site.news.show', $p->slug), 'lastmod' => ($p->updated_at ?? $p->published_at)->toAtomString(), 'changefreq' => 'monthly'];
            }

            return view('site.sitemap', ['urls' => $urls])->render();
        });

        return response($xml, 200, ['Content-Type' => 'application/xml; charset=UTF-8']);
    }

    public function robots(): Response
    {
        return response("User-agent: *\nDisallow:\n\nSitemap: " . route('site.sitemap') . "\n", 200, ['Content-Type' => 'text/plain; charset=UTF-8']);
    }
}
