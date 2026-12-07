@extends('site.layout')

@section('title', 'Choose a Server')

@section('content')
<section class="box">
    <h1 class="box-title">Choose Your Server</h1>
    <hr class="box-rule">
    <p class="center muted season-sub">Two worlds, one Genjutsu account. Characters, rankings, events and the store are separate on each server.</p>
    @if($errors->has('play'))<div class="alert alert-err">{{ $errors->first('play') }}</div>@endif

    <div class="servers">
        @foreach($servers as $key => $s)
            <article @class(['server-card', 'is-off' => !$s['enabled'], 'is-last' => $s['enabled'] && $key === $last])>
                <header>
                    <h2>{{ $s['name'] }}</h2>
                    @if(filled($s['version']))<span class="server-ver">{{ $s['version'] }}</span>@endif
                    @if($s['enabled'] && $key === $last)<span class="server-last">Last played</span>@endif
                </header>
                <p class="server-tag">{{ $s['tagline'] }}</p>
                <p class="server-desc">{{ $s['description'] }}</p>
                @if(!empty($s['features']))
                    <ul class="server-feats">
                        @foreach($s['features'] as $f)<li>{{ $f }}</li>@endforeach
                    </ul>
                @endif
                <footer>
                    @if($s['enabled'])
                        <span class="server-online"><i aria-hidden="true"></i>{{ number_format($s['online']) }} online</span>
                        <a class="cta cta-sm" href="{{ route('site.play.server', $key) }}">Play {{ $s['name'] }}</a>
                    @else
                        <span class="server-online off">Opening soon</span>
                        <span class="cta cta-sm is-off" aria-disabled="true">Coming soon</span>
                    @endif
                </footer>
            </article>
        @endforeach
    </div>
</section>
@endsection
