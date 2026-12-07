<!doctype html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}" data-theme="dark"@if(config('genjutsu.site_design') === 'v2') class="v2"@endif>
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
    <title>@yield('title', 'Home') · Genjutsu</title>
    <meta name="description" content="@yield('description', 'Genjutsu is a Ninja Saga style PvP server with seasonal PvP and PvE leaderboards, clan wars and events. Play in your browser on PC, Android and iPhone.')">
    @hasSection('image')
    <meta property="og:title" content="@yield('title')">
    <meta property="og:description" content="@yield('description')">
    <meta property="og:image" content="@yield('image')">
    <meta name="twitter:card" content="summary_large_image">
    @endif
    <meta name="theme-color" content="#1a0f26">
    <meta name="color-scheme" content="dark light">
    <meta name="darkreader-lock">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <link rel="icon" type="image/png" sizes="192x192" href="{{ asset('img/app/icon-192.png') }}">
    {{-- installable app (PWA): home screen icon, full screen, offline page (public/sw.js) --}}
    <link rel="manifest" href="/manifest.webmanifest">
    <link rel="apple-touch-icon" href="{{ asset('img/app/apple-touch-icon.png') }}">
    <link rel="alternate" type="application/rss+xml" title="{{ config('app.name') }} News" href="{{ route('site.news.rss') }}">
    <meta name="mobile-web-app-capable" content="yes">
    <meta name="apple-mobile-web-app-capable" content="yes">
    <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
    <meta name="apple-mobile-web-app-title" content="Genjutsu">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Baloo+2:wght@600;700;800&family=Open+Sans:wght@400;600;700&family=Teko:wght@500;600&display=swap">
    <link rel="stylesheet" href="{{ \App\Support\SiteAsset::url('site.css') }}">
    @include('site.partials.v2-head')
    <script>(function(d){var h=d.documentElement,s,t;try{t=localStorage.getItem('gj-theme');if(t)h.setAttribute('data-theme',t);s=sessionStorage.getItem('gj-seen');}catch(e){s='1';}var m=window.matchMedia&&matchMedia('(prefers-reduced-motion: reduce)').matches;if(!s&&!m)h.classList.add('gj-first');else if(!('onpagereveal' in window)&&!m)h.classList.add('gj-enter');})(document);</script>
    @stack('head')
</head>
@php($gjSeason = \App\Support\Season::theme())
<body data-admin="/{{ trim(config('genjutsu.admin_path'), '/') }}"@if($gjSeason) class="season-{{ $gjSeason }}"@endif>
<div class="gj-loader" aria-hidden="true">
    @php($loaderLogo = asset('img/brand/loader-logo.webp'))
    <div class="gj-loader-core" style="--logo: url('{{ $loaderLogo }}')">
        <div class="gj-loader-seal">
            <div class="ld-glow"></div>
            <svg viewBox="0 0 200 200" fill="none">
                {{-- 72 ticks, a long one every 30 degrees (the dashes of two circles) --}}
                <circle cx="100" cy="100" r="92" stroke-width="5" stroke-dasharray="1 7.03"/>
                <circle cx="100" cy="100" r="91" stroke-width="9" stroke-dasharray="2 45.65" stroke-opacity=".9"/>
                <circle cx="100" cy="100" r="84" stroke-width=".8" stroke-opacity=".45"/>
            </svg>
            <div class="ld-comet"></div>
            <div class="ld-comet-head"></div>
        </div>
        <img class="gj-loader-ghost a" src="{{ $loaderLogo }}" alt="" width="640" height="462">
        <img class="gj-loader-ghost b" src="{{ $loaderLogo }}" alt="" width="640" height="462">
        <img class="gj-loader-logo" src="{{ $loaderLogo }}" alt="" width="640" height="462" fetchpriority="high">
        <div class="gj-loader-shine"></div>
    </div>
</div>
<div class="gj-progress" aria-hidden="true"></div>
<div class="page">
    @include('site.partials.top')

    @auth
        {{-- The game stays here while the player browses other pages (site.js keeps it running off screen). --}}
        <div class="game-host" id="gj-game" data-parked aria-label="Game window"></div>
    @endauth

    <main class="content" id="main" tabindex="-1">
        @yield('content')
    </main>

    @include('site.partials.foot')
</div>

@auth
@include('site.partials.game-bridge')
@endauth
<script src="{{ \App\Support\SiteAsset::url('site.js') }}" defer></script>
@stack('scripts')
</body>
</html>
