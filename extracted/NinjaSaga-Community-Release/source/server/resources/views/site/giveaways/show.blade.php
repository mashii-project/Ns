@extends('site.layout')

@section('title', $g->title . ': participants')
@section('description', 'Who joined the ' . $g->title . ' on the Genjutsu Discord.')

@section('content')
@php
    $tzl = $clock['label'];
    [$sg, $su] = \App\Support\EventTimes::both($g->starts_at);
    [$eg, $eu] = \App\Support\EventTimes::both($g->ends_at);
    $state = ['scheduled' => ['Coming up', ''], 'open' => ['Open', 'ok'], 'ended' => ['Ended', ''], 'cancelled' => ['Cancelled', 'bad']][$g->status] ?? ['', ''];
@endphp
<section class="box">
    <h1 class="box-title sm">{{ $g->title }}</h1>
    <hr class="box-rule">
    <ul class="cal-list">
        <li class="cal-item">
            <div class="cal-main">
                <div class="cal-name">{{ $g->prizeLine() }} <span class="pill {{ $state[1] }}">{{ $state[0] }}</span></div>
                <div class="cal-when">Starts {{ $sg }} {{ $tzl }} <span aria-hidden="true">·</span> {{ $su }} UTC</div>
                <div class="cal-when">Ends {{ $eg }} {{ $tzl }} <span aria-hidden="true">·</span> {{ $eu }} UTC</div>
            </div>
            <div class="cal-side">
                @if($g->isOpen())
                    <span class="cal-left" data-left="{{ $g->ends_at->timestamp }}" data-done="Drawing">{{ \App\Support\EventTimes::left($g->ends_at) }}</span>
                    @if($discord)<a href="{{ $discord }}" target="_blank" rel="noopener">Join on Discord</a>@endif
                @endif
                <a href="{{ route('site.giveaways') }}">All giveaways</a>
            </div>
        </li>
    </ul>

    <h2 class="cal-h">Participants ({{ number_format($entries->total()) }})</h2>
    @if($entries->isEmpty())
        <p class="empty">Nobody has joined yet.</p>
    @else
        <ol class="cal-top" start="{{ $entries->firstItem() }}">
            @foreach($entries as $e)
                <li><b>{{ $names[(int) $e->user_id] ?? 'A ninja' }}</b>@if($drawn && $e->won) <span class="pill ok">Winner</span> <b>@if($g->isEmblem()) {{ $g->emblemLine() }} @else {{ number_format((int) ($prizes[(int) $e->user_id] ?? $g->prize)) }} Tokens @endif</b>@endif <span class="muted">joined {{ $e->created_at?->setTimezone(config('genjutsu.game_timezone'))->format('j M, H:i') }} {{ $tzl }}</span></li>
            @endforeach
        </ol>
        @if($entries->hasPages())
            <nav class="pager" aria-label="Participant pages">
                @if($entries->onFirstPage())<span class="dis">‹ Back</span>@else<a href="{{ $entries->previousPageUrl() }}">‹ Back</a>@endif
                <span class="cur">Page {{ $entries->currentPage() }} of {{ $entries->lastPage() }}</span>
                @if($entries->hasMorePages())<a href="{{ $entries->nextPageUrl() }}">More ›</a>@else<span class="dis">More ›</span>@endif
            </nav>
        @endif
    @endif

    @include('site.giveaways.rules')
</section>
@endsection
