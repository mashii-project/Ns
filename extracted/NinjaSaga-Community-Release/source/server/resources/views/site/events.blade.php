@extends('site.layout')

@section('title', 'Event Calendar')
@section('description', 'Every Genjutsu event and season: what runs now, what is coming and what ran, in server time and UTC.')

@section('content')
@php
    $tzl = $clock['label'];
    $type = ['event' => 'Event', 'weekly' => 'Weekly', 'sale' => 'Sale', 'season' => 'Season'];
@endphp
<section class="box">
    <h1 class="box-title">Event Calendar</h1>
    <hr class="box-rule">
    <nav class="seg" aria-label="Calendar">
        <a href="{{ route('site.events') }}" @class(['active' => $tab === 'upcoming']) @if($tab === 'upcoming') aria-current="page" @endif>Now and next</a>
        <a href="{{ route('site.events', ['tab' => 'past']) }}" @class(['active' => $tab === 'past']) @if($tab === 'past') aria-current="page" @endif>Past events</a>
    </nav>

    @if($tab === 'upcoming')
        <h2 class="cal-h">Running now</h2>
        @if(!$running)
            <p class="empty">Nothing is running right now.</p>
        @else
            <ul class="cal-list">
                @foreach($running as $e)
                    <li @class(['cal-item', 'is-closing' => $e['state'] === 'closing'])>
                        <div class="cal-main">
                            <div class="cal-name">{{ $e['name'] }} <span class="pill">{{ $type[$e['kind']] }}</span>@if($e['state'] === 'closing') <span class="pill wait">Ends soon</span>@endif</div>
                            @if($e['end'])
                                @php([$g, $u] = \App\Support\EventTimes::both($e['end']->subSecond()))
                                <div class="cal-when">Until {{ $g }} {{ $tzl }} <span aria-hidden="true">·</span> {{ $u }} UTC</div>
                            @else
                                <div class="cal-when">No end date</div>
                            @endif
                        </div>
                        <div class="cal-side">
                            @if($e['end'])<span class="cal-left" data-left="{{ $e['end']->timestamp }}" data-done="Ended">{{ \App\Support\EventTimes::left($e['end']) }}</span>@endif
                            @if($e['news'])<a href="{{ route('site.news.show', $e['news']) }}">News</a>@endif
                        </div>
                    </li>
                @endforeach
            </ul>
        @endif

        <h2 class="cal-h">Coming up</h2>
        @if(!$coming)
            <p class="empty">Nothing new in the next {{ \App\Game\Events\EventRuns::AHEAD }} days.</p>
        @else
            <ul class="cal-list">
                @foreach($coming as $e)
                    @php([$g, $u] = \App\Support\EventTimes::both($e['start']))
                    <li class="cal-item">
                        <div class="cal-main">
                            <div class="cal-name">{{ $e['name'] }} <span class="pill">{{ $type[$e['kind']] }}</span></div>
                            <div class="cal-when">Starts {{ $g }} {{ $tzl }} <span aria-hidden="true">·</span> {{ $u }} UTC</div>
                        </div>
                        <div class="cal-side"><span class="cal-left" data-left="{{ $e['start']->timestamp }}" data-done="Started">{{ \App\Support\EventTimes::left($e['start']) }}</span></div>
                    </li>
                @endforeach
            </ul>
        @endif

        @if($weekly)
            <h2 class="cal-h">Every week</h2>
            <ul class="cal-week">
                @foreach($weekly as $w)
                    <li><b>{{ $w['name'] }}</b><span class="muted">{{ $w['when'] }}</span></li>
                @endforeach
            </ul>
        @endif

        @if($always)
            <h2 class="cal-h">Always open</h2>
            <p class="cal-always">{{ implode(', ', $always) }}</p>
        @endif
        <p class="note muted center">Times are server time ({{ $tzl }}) and UTC.</p>
    @else
        @if($past->isEmpty())
            <p class="empty">Finished events and seasons show up here.</p>
        @else
            <ul class="cal-list">
                @foreach($past as $e)
                    <li class="cal-item">
                        <div class="cal-main">
                            <div class="cal-name">{{ $e['name'] }} <span class="pill">{{ $type[$e['kind']] }}</span>
                                @if($e['kind'] === 'season')
                                    @if($e['state'] !== 'rewarded')<span class="pill wait">Rewards on the way</span>@elseif($e['top'])<span class="pill ok">Rewards sent {{ $e['rewarded_at']->format('j M') }}</span>@endif
                                @endif
                            </div>
                            <div class="cal-when">{{ \App\Support\EventTimes::range($e['start'], $e['end']) }}</div>
                            @if($e['top'])
                                <ol class="cal-top">
                                    @foreach($e['top'] as $t)
                                        <li><b>{{ $t['name'] }}</b> <span class="muted">{{ implode(', ', array_filter([$t['note'] ?? null, $t['score'] ?? null])) }}</span></li>
                                    @endforeach
                                </ol>
                            @endif
                        </div>
                        @if($e['news'] || $e['kind'] === 'season')
                            <div class="cal-side">
                                @if($e['kind'] === 'season')<a href="{{ route('site.seasons') }}">Season Check</a>@endif
                                @if($e['news'])<a href="{{ route('site.news.show', $e['news']) }}">News</a>@endif
                            </div>
                        @endif
                    </li>
                @endforeach
            </ul>
            @if($past->hasPages())
                <nav class="pager" aria-label="Past event pages">
                    @if($past->onFirstPage())<span class="dis">‹ Newer</span>@else<a href="{{ $past->previousPageUrl() }}">‹ Newer</a>@endif
                    <span class="cur">Page {{ $past->currentPage() }} of {{ $past->lastPage() }}</span>
                    @if($past->hasMorePages())<a href="{{ $past->nextPageUrl() }}">Older ›</a>@else<span class="dis">Older ›</span>@endif
                </nav>
            @endif
        @endif
    @endif
</section>
@endsection
