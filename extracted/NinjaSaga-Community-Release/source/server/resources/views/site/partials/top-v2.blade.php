{{-- v2 header: a thin strip (server time, theme, socials) and one bar with the logo and the menu.
     The menu keeps the v1 classes (.menu, [data-drop], .drop-btn, .drop-list, .active): site.js drives it.
     On phones the menu is a drawer opened by the menu button (site.js menuDrops, [data-menu-toggle]). --}}
@php($r = request()->route()?->getName())
<div class="v2-strip">
    <div class="v2-clocks">
        <span class="sr-only">Server time</span>
        <span class="clock tnum" data-server-time data-tz-offset="{{ $gameClock['offset'] }}" data-tz-label="{{ $gameClock['label'] }}">--:--:--</span>
        @if($gameClock['offset'] !== 0)
            <span class="clock tnum" data-server-time data-tz-offset="0" data-tz-label="UTC">--:--:--</span>
        @endif
    </div>
    <div class="socials">
        <button class="theme-btn" type="button" data-theme-toggle aria-label="Switch colour theme">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8Z"/></svg>
            <span data-theme-label>Dark</span>
        </button>
        @if(filled(config('genjutsu.social.discord')))
        <a class="soc" href="{{ config('genjutsu.social.discord') }}" target="_blank" rel="noopener" aria-label="Discord">
            <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M20.3 4.4A19.6 19.6 0 0 0 15.4 3l-.6 1.3a18 18 0 0 0-5.6 0L8.6 3a19.5 19.5 0 0 0-4.9 1.4C.6 9 -.3 13.5.1 18a19.8 19.8 0 0 0 6 3l1.3-2.1a12.7 12.7 0 0 1-2-1l.5-.4a14 14 0 0 0 12.2 0l.5.4c-.6.4-1.3.7-2 1l1.3 2.1a19.7 19.7 0 0 0 6-3c.5-5.2-.8-9.7-3.6-13.6ZM8.5 15.3c-1.2 0-2.1-1.1-2.1-2.4s.9-2.4 2.1-2.4 2.2 1.1 2.1 2.4c0 1.3-.9 2.4-2.1 2.4Zm7 0c-1.2 0-2.1-1.1-2.1-2.4s.9-2.4 2.1-2.4 2.2 1.1 2.1 2.4c0 1.3-.9 2.4-2.1 2.4Z"/></svg>
        </a>
        @endif
        @if(filled(config('genjutsu.social.facebook')))
        <a class="soc" href="{{ config('genjutsu.social.facebook') }}" target="_blank" rel="noopener" aria-label="Facebook">
            <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M14 8.5V6.6c0-.9.6-1.1 1-1.1h2.6V1.5L14 1.5c-4 0-4.9 3-4.9 4.9v2.1H6.8v4h2.3V22.5H14V12.5h3.3l.4-4Z"/></svg>
        </a>
        @endif
        @if(filled(config('genjutsu.social.group')))
        <a class="soc" href="{{ config('genjutsu.social.group') }}" target="_blank" rel="noopener" aria-label="Community group">
            <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M8.5 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7Zm7.5 0a3 3 0 1 0 0-6 3 3 0 0 0 0 6ZM1.5 19.5C1.5 15.9 4.6 13 8.5 13s7 2.9 7 6.5V21h-14v-1.5Zm15.5 1.5v-1.5c0-1.9-.7-3.6-1.9-4.9a6 6 0 0 1 7.4 4.9V21H17Z"/></svg>
        </a>
        @endif
    </div>
</div>

<header class="v2-bar">
    <a class="v2-logo" href="{{ route('site.home') }}" aria-label="Genjutsu home">
        <img src="{{ asset('img/brand/loader-logo.webp') }}" alt="Genjutsu" width="640" height="462">
    </a>
    <button class="v2-burger" type="button" data-menu-toggle aria-controls="gj-nav" aria-expanded="false" aria-label="Menu">
        <span></span><span></span><span></span>
    </button>
    <nav class="menu" id="gj-nav" aria-label="Main">
        <ul>
            @auth
                <li><a href="{{ route('site.play') }}" @class(['menu-play', 'active' => in_array($r, ['site.play', 'site.play.server'], true)])>Play</a></li>
                @if(\App\Support\ClientReleases::offered(request()))<li><a href="{{ route('site.download') }}" @class(['active' => $r === 'site.download'])>Download</a></li>@endif
                <li class="drop" data-drop>
                    <button type="button" class="drop-btn @if(in_array($r, ['site.store', 'site.store.checkout', 'site.store.order', 'site.redeem', 'site.resellers', 'site.resellers.panel'], true)) active @endif" aria-haspopup="true" aria-expanded="false">Store<span class="caret" aria-hidden="true"></span></button>
                    <ul class="drop-list">
                        <li><a href="{{ route('site.store') }}" @class(['active' => $r === 'site.store'])>Token Store</a></li>
                        <li><a href="{{ route('site.redeem') }}" @class(['active' => $r === 'site.redeem'])>Redeem Code</a></li>
                        @if(config('resellers.enabled'))<li><a href="{{ route('site.resellers') }}" @class(['active' => in_array($r, ['site.resellers', 'site.resellers.panel'], true)])>Resellers</a></li>@endif
                    </ul>
                </li>
            @else
                <li><a href="{{ route('site.home') }}" @class(['active' => $r === 'site.home'])>Home</a></li>
                @if(\App\Support\ClientReleases::offered(request()))<li><a href="{{ route('site.download') }}" @class(['active' => $r === 'site.download'])>Download</a></li>@endif
            @endauth
            <li class="drop" data-drop>
                <button type="button" class="drop-btn @if(str_starts_with((string) $r, 'site.news') || $r === 'site.events' || str_starts_with((string) $r, 'site.giveaways') || $r === 'site.bounty') active @endif" aria-haspopup="true" aria-expanded="false">News<span class="caret" aria-hidden="true"></span></button>
                <ul class="drop-list">
                    <li><a href="{{ route('site.news') }}" @class(['active' => str_starts_with((string) $r, 'site.news')])>Latest News</a></li>
                    <li><a href="{{ route('site.events') }}" @class(['active' => $r === 'site.events'])>Event Calendar</a></li>
                    @if(\App\Giveaways\TokenGiveaways::enabled())<li><a href="{{ route('site.giveaways') }}" @class(['active' => str_starts_with((string) $r, 'site.giveaways')])>Giveaways</a></li>@endif
                    <li><a href="{{ route('site.bounty') }}" @class(['active' => $r === 'site.bounty'])>Bug Bounty</a></li>
                </ul>
            </li>
            <li class="drop" data-drop>
                <button type="button" class="drop-btn @if(in_array($r, ['site.pve', 'site.pvp', 'site.seasons'], true)) active @endif" aria-haspopup="true" aria-expanded="false">Leaderboard<span class="caret" aria-hidden="true"></span></button>
                <ul class="drop-list">
                    <li><a href="{{ route('site.pve') }}" @class(['active' => $r === 'site.pve'])>PvE Leaderboard</a></li>
                    <li><a href="{{ route('site.pvp') }}" @class(['active' => $r === 'site.pvp'])>PvP Leaderboard</a></li>
                    <li><a href="{{ route('site.seasons') }}" @class(['active' => $r === 'site.seasons'])>Season Check</a></li>
                </ul>
            </li>
            <li class="drop" data-drop>
                <button type="button" class="drop-btn @if(in_array($r, ['site.clans', 'site.clanwar'], true)) active @endif" aria-haspopup="true" aria-expanded="false">Clan<span class="caret" aria-hidden="true"></span></button>
                <ul class="drop-list">
                    <li><a href="{{ route('site.clans') }}" @class(['active' => $r === 'site.clans'])>Clan Ranking</a></li>
                    <li><a href="{{ route('site.clanwar') }}" @class(['active' => $r === 'site.clanwar'])>Clan War Result</a></li>
                </ul>
            </li>
            @auth
                <li><a href="{{ route('site.support') }}" @class(['active' => $r === 'site.support'])>Support</a></li>
                <li class="drop drop-end" data-drop>
                    <button type="button" class="drop-btn @if(in_array($r, ['site.activity', 'site.friends', 'site.settings'], true) || request()->is(config('genjutsu.admin_path'), config('genjutsu.admin_path') . '/*')) active @endif" aria-haspopup="true" aria-expanded="false">{{ \Illuminate\Support\Str::limit(auth()->user()->username ?: (auth()->user()->name ?: 'Account'), 14) }}<span class="caret" aria-hidden="true"></span></button>
                    <ul class="drop-list">
                        <li><a href="{{ route('site.activity') }}" @class(['active' => $r === 'site.activity'])>Activity</a></li>
                        <li><a href="{{ route('site.friends') }}" @class(['active' => $r === 'site.friends'])>Friends</a></li>
                        <li><a href="{{ route('site.settings') }}" @class(['active' => $r === 'site.settings'])>Settings</a></li>
                        @if (auth()->user()->isStaff())
                            <li><a href="{{ url(config('genjutsu.admin_path')) }}" data-no-pjax @class(['admin-link', 'active' => request()->is(config('genjutsu.admin_path'), config('genjutsu.admin_path') . '/*')])>Admin Panel</a></li>
                        @endif
                        <li><form method="POST" action="{{ route('site.logout') }}" data-no-pjax>@csrf<button type="submit" class="drop-logout">Logout</button></form></li>
                    </ul>
                </li>
            @else
                <li><a href="{{ route('site.login') }}" @class(['menu-play', 'active' => in_array($r, ['site.login', 'site.register'])])>Login / Register</a></li>
            @endauth
        </ul>
    </nav>
</header>
