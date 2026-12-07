@extends('site.layout')

@section('title', 'Giveaways')
@section('description', 'Token and Ninja Emblem giveaways on the Genjutsu Discord: the running ones, how to join and past winners.')

@section('content')
@php($tzl = $clock['label'])
<section class="box">
    <h1 class="box-title">Discord Giveaways</h1>
    <hr class="box-rule">

    @if($open)
        <h2 class="cal-h">Running now</h2>
        <ul class="cal-list">
            @foreach($opens as $o)
                @php([$g, $u] = \App\Support\EventTimes::both($o->ends_at))
                <li class="cal-item">
                    <div class="cal-main">
                        <div class="cal-name">{{ $o->title }} <span class="pill ok">Open</span></div>
                        <div class="cal-when">{{ $o->prizeLine() }}@if($o->isEmblem()) <span aria-hidden="true">·</span> not for players who have the Emblem for good @endif</div>
                        <div class="cal-when">Ends {{ $g }} {{ $tzl }} <span aria-hidden="true">·</span> {{ $u }} UTC <span aria-hidden="true">·</span> {{ number_format($o->entries) }} {{ $o->entries === 1 ? 'participant' : 'participants' }}</div>
                    </div>
                    <div class="cal-side">
                        <span class="cal-left" data-left="{{ $o->ends_at->timestamp }}" data-done="Drawing">{{ \App\Support\EventTimes::left($o->ends_at) }}</span>
                        <a href="{{ route('site.giveaways.show', $o->id) }}">Participants</a>
                    </div>
                </li>
            @endforeach
        </ul>
        <h2 class="cal-h">How to join</h2>
        <ol class="cal-top">
            <li>Link your game account to Discord in <a href="{{ route('site.settings') }}#discord">Settings</a>.</li>
            <li>Press <b>Join</b> on the giveaway message in @if($discord)<a href="{{ $discord }}" target="_blank" rel="noopener">our Discord</a>@else our Discord @endif.</li>
        </ol>
    @else
        <p class="empty">No giveaway is running right now.</p>
    @endif

    @if($next)
        @php([$g, $u] = \App\Support\EventTimes::both($next->starts_at))
        <h2 class="cal-h">Coming up</h2>
        <ul class="cal-list">
            <li class="cal-item">
                <div class="cal-main">
                    <div class="cal-name">{{ $next->title }}</div>
                    <div class="cal-when">{{ $next->prizeLine() }}</div>
                    <div class="cal-when">Starts {{ $g }} {{ $tzl }} <span aria-hidden="true">·</span> {{ $u }} UTC</div>
                </div>
                <div class="cal-side"><span class="cal-left" data-left="{{ $next->starts_at->timestamp }}" data-done="Started">{{ \App\Support\EventTimes::left($next->starts_at) }}</span></div>
            </li>
        </ul>
    @endif

    <h2 class="cal-h">Past giveaways</h2>
    @if($past->isEmpty())
        <p class="empty">Finished giveaways and their winners show up here.</p>
    @else
        <ul class="cal-list">
            @foreach($past as $p)
                <li class="cal-item">
                    <div class="cal-main">
                        <div class="cal-name">{{ $p->title }}</div>
                        <div class="cal-when">{{ \App\Support\EventTimes::range($p->starts_at, $p->ends_at) }} <span aria-hidden="true">·</span> {{ $p->prizeLine() }}</div>
                        @php($names = $winners[$p->id] ?? [])
                        <div class="cal-when">@if($names)Winners: <b>{{ implode(', ', $names) }}</b>@else No winners this time. @endif</div>
                    </div>
                    <div class="cal-side"><a href="{{ route('site.giveaways.show', $p->id) }}">Participants</a></div>
                </li>
            @endforeach
        </ul>
        @if($past->hasPages())
            <nav class="pager" aria-label="Past giveaway pages">
                @if($past->onFirstPage())<span class="dis">‹ Newer</span>@else<a href="{{ $past->previousPageUrl() }}">‹ Newer</a>@endif
                <span class="cur">Page {{ $past->currentPage() }} of {{ $past->lastPage() }}</span>
                @if($past->hasMorePages())<a href="{{ $past->nextPageUrl() }}">Older ›</a>@else<span class="dis">Older ›</span>@endif
            </nav>
        @endif
    @endif

    @include('site.giveaways.rules')
</section>
@endsection
