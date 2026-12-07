@extends('site.layout')

@section('title', 'Download')

@php
    $icons = [
        'play' => '<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M8 5.5v13a1 1 0 0 0 1.5.86l10.4-6.5a1 1 0 0 0 0-1.72L9.5 4.64A1 1 0 0 0 8 5.5Z"/></svg>',
        'windows' => '<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M3 5.3 10.4 4.3v7.2H3V5.3Zm8.4-1.1L21 3v8.5h-9.6V4.2ZM3 12.5h7.4v7.2L3 18.7v-6.2Zm8.4 0H21V21l-9.6-1.3v-7.2Z"/></svg>',
        'android' => '<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M7.2 9h9.6a1 1 0 0 1 1 1v6.8a1 1 0 0 1-1 1h-.9V20a1.2 1.2 0 0 1-2.4 0v-2.2h-3V20a1.2 1.2 0 0 1-2.4 0v-2.2h-.9a1 1 0 0 1-1-1V10a1 1 0 0 1 1-1ZM4.4 9.2a1.2 1.2 0 0 1 1.2 1.2v4.8a1.2 1.2 0 0 1-2.4 0v-4.8a1.2 1.2 0 0 1 1.2-1.2Zm15.2 0a1.2 1.2 0 0 1 1.2 1.2v4.8a1.2 1.2 0 0 1-2.4 0v-4.8a1.2 1.2 0 0 1 1.2-1.2ZM8.3 3.2l1 1.6a6.2 6.2 0 0 1 5.4 0l1-1.6a.4.4 0 0 1 .7.4l-1 1.6A5.6 5.6 0 0 1 17.8 8H6.2a5.6 5.6 0 0 1 2.4-2.8l-1-1.6a.4.4 0 0 1 .7-.4ZM9.8 6.2a.7.7 0 1 0 0 1.4.7.7 0 0 0 0-1.4Zm4.4 0a.7.7 0 1 0 0 1.4.7.7 0 0 0 0-1.4Z"/></svg>',
        'phone' => '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><rect x="6" y="2.5" width="12" height="19" rx="2.5"/><path d="M10.5 18.5h3"/></svg>',
    ];
@endphp

@section('content')
<section class="box">
    <h1 class="box-title">Download</h1>
    <hr class="box-rule">
    <p class="center muted box-intro">Genjutsu plays in your browser. The apps open the same game in a window of its own, full screen and always up to date.</p>

    <div class="dl-list">
        <a class="cta dl-btn" href="{{ route('site.play') }}">{!! $icons['play'] !!}
            <span class="dl-txt"><span class="dl-label">Play in browser</span><span class="dl-sub">Nothing to install</span></span></a>
        @if($windows)
            <a @class(['cta', 'cta-alt', 'dl-btn', 'is-pick' => $pick === 'windows']) href="{{ $windows['url'] }}" download data-no-pjax>{!! $icons['windows'] !!}
                <span class="dl-txt"><span class="dl-label">Windows</span><span class="dl-sub">Version {{ $windows['version'] }}@if($windows['size']), {{ \App\Support\ClientReleases::size($windows['size']) }}@endif</span></span></a>
        @endif
        @if($android)
            <a @class(['cta', 'cta-alt', 'dl-btn', 'is-pick' => $pick === 'android']) href="{{ $android['url'] }}" download data-no-pjax>{!! $icons['android'] !!}
                <span class="dl-txt"><span class="dl-label">Android</span><span class="dl-sub">Version {{ $android['version'] }}@if($android['size']), {{ \App\Support\ClientReleases::size($android['size']) }}@endif</span></span></a>
        @endif
        @if($ios)
            <a @class(['cta', 'cta-alt', 'dl-btn', 'is-pick' => $pick === 'ios']) href="#ios">{!! $icons['phone'] !!}
                <span class="dl-txt"><span class="dl-label">iPhone and iPad</span><span class="dl-sub">Add it to your home screen</span></span></a>
        @endif
    </div>

    @if($windows || $android)
        <div class="dl-help">
            <h2 class="box-title">Before you install</h2>
            <ul>
                @if($windows)
                    <li><b>Windows 10 and 11:</b> if SmartScreen stops the launcher, choose More info, then Run anyway.@if($windows['notes']) New in {{ $windows['version'] }}: {{ $windows['notes'] }}@endif</li>
                @endif
                @if($android)
                    <li><b>Android:</b> let your browser install the app when it asks, then open the file. One app works on every phone and tablet.@if($android['notes']) New in {{ $android['version'] }}: {{ $android['notes'] }}@endif</li>
                @endif
                <li>Your account, ninjas and tokens are the same in the apps and the browser.</li>
                @foreach(array_filter(['Windows' => $windows, 'Android' => $android]) as $label => $r)
                    @if($r['sha256'])<li class="muted small">{{ $label }} SHA-256: <code>{{ $r['sha256'] }}</code></li>@endif
                @endforeach
            </ul>
        </div>
    @endif

    @if($ios)
        <div class="dl-help" id="ios">
            <h2 class="box-title">iPhone and iPad</h2>
            <ol>
                <li>Open {{ config('genjutsu.domain') }} in Safari.</li>
                <li>Tap Share, the square with an arrow.</li>
                <li>Tap Add to Home Screen, then Add.</li>
                <li>Start Genjutsu from the home screen: it opens full screen, like an app.</li>
            </ol>
        </div>
    @endif
</section>
@endsection
