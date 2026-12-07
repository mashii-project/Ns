@extends('site.layout')

@section('title', 'Home')

@section('content')
@if(config('genjutsu.site_design') === 'v2')
@php
    $feed = \App\Support\HomeFeed::get();
    $live = collect($feed['events'])->firstWhere('running', true);
    $art = collect($feed['news'])->firstWhere('image', '!=', null)['image'] ?? asset('img/news/gj.ev_christmas.jpg');
    $left = function ($end) {
        if (!$end) return null;
        $s = max(0, $end->getTimestamp() - time());
        return $s >= 86400 ? intdiv($s, 86400) . 'd ' . intdiv($s % 86400, 3600) . 'h' : intdiv($s, 3600) . 'h ' . intdiv($s % 3600, 60) . 'm';
    };
    $playUrl = auth()->check() ? route('site.play') : route('site.register');
@endphp
<div class="home">
    <section class="home-hero">
        <div class="pan home-banner" style="--art: url('{{ $art }}')">
            @if($live)
                <span class="chip">{{ $live['name'] }}@if($left($live['end'])) <b>ends in {{ $left($live['end']) }}</b>@endif</span>
            @endif
            <h1>The village is waiting</h1>
            <p>Classic ninja battles in your browser, on Windows and on Android. A new Arena season, clan wars and events every week.</p>
            <div class="home-acts">
                <a class="cta" href="{{ $playUrl }}">{{ auth()->check() ? 'Play now' : 'Create your ninja' }}</a>
                @guest<a class="home-link" href="{{ route('site.login') }}">I have an account</a>@endguest
            </div>
        </div>
        <div class="home-side">
            <div class="pan card">
                <h2 class="card-h">Arena top 5 <a href="{{ route('site.pvp') }}">All</a></h2>
                @if($feed['arena'])
                    <ol class="rank">
                        @foreach($feed['arena'] as $row)
                            <li><span>{{ $row['name'] }}</span><b class="tnum">{{ number_format($row['points']) }}</b></li>
                        @endforeach
                    </ol>
                @else
                    <p class="muted">The new season has just begun. Win a rated match to be first.</p>
                @endif
            </div>
            <div class="pan card">
                <h2 class="card-h">Play on</h2>
                <div class="ways">
                    <a href="{{ $playUrl }}">Browser<small>no install</small></a>
                    <a href="{{ route('site.download') }}">Windows<small>launcher</small></a>
                    <a href="{{ route('site.download') }}">Android<small>app</small></a>
                </div>
            </div>
        </div>
    </section>

    <section class="home-grid">
        <div class="pan card">
            <h2 class="card-h">Latest news <a href="{{ route('site.news') }}">All</a></h2>
            <div class="home-news">
                @forelse($feed['news'] as $n)
                    <a href="{{ $n['url'] }}">
                        <span class="stamp stamp-{{ strtolower($n['tag']) }}">{{ $n['tag'] }}</span>
                        <span class="home-news-t"><strong>{{ $n['title'] }}</strong>@if($n['summary'])<span>{{ \Illuminate\Support\Str::limit($n['summary'], 110) }}</span>@endif</span>
                        <time datetime="{{ $n['date']?->toAtomString() }}">{{ $n['date']?->format('j M') }}</time>
                    </a>
                @empty
                    <p class="muted">No news yet.</p>
                @endforelse
            </div>
        </div>
        <div class="pan card">
            <h2 class="card-h">Event calendar <a href="{{ route('site.events') }}">Full</a></h2>
            <ul class="home-cal">
                @forelse($feed['events'] as $e)
                    <li>
                        <div class="home-cal-row"><span>{{ $e['name'] }}</span><small>{{ $e['start']->format('j M') }}@if($e['end']) · {{ $e['end']->format('j M') }}@endif</small></div>
                        <div class="track" aria-hidden="true"><i style="width: {{ $e['running'] ? max(3, $e['done']) : 0 }}%"></i></div>
                        <small class="home-cal-state">{{ $e['running'] ? ($left($e['end']) ? 'Ends in ' . $left($e['end']) : 'Running') : 'Starts ' . $e['start']->format('j M, H:i') }}</small>
                    </li>
                @empty
                    <li class="muted">Nothing on the calendar right now.</li>
                @endforelse
            </ul>
        </div>
    </section>
</div>
@else
<section class="box">
    <h1 class="box-title">Enter the World of Genjutsu!</h1>
    <hr class="box-rule">
    <div class="prose">
        <p>Genjutsu is a fan-driven PvP server that brings back the classic ninja adventure many players grew up with. Inspired by the spirit of Ninja Saga, it lets you walk the path of a ninja again in a familiar world, now with fresh seasons and fierce competition.</p>
        <p>Create your own ninja, master powerful jutsu and test yourself against other players. Climb the PvP ladder each season, fight alongside your clan in clan wars, take on PvE seasons and events, and leave your mark on the ninja world of Genjutsu.</p>
    </div>
    <div class="center" style="margin-top:32px">
        <a class="cta" href="{{ auth()->check() ? route('site.play') : route('site.login') }}">Play Now!</a>
    </div>
</section>
@endif
@endsection
