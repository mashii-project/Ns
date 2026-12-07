@extends('site.layout')

@section('title', 'Play')

@section('content')
{{-- The game itself lives in the persistent #gj-game area of the layout; this slot
     tells site.js to show it here (and to start it the first time). --}}
<section class="game-shell" aria-label="Game"
         data-game-slot
         @if($client) data-game-config='@json($client)' @endif>
    @unless($client)
        <div class="game-frame">
            <div class="game-wait">
                @if(!empty($maintenance))
                <p><b>Maintenance</b></p>
                <p>{{ $maintenance }}</p>
                @else
                <p>The web client is not installed on this server yet.</p>
                @endif
                @if(auth()->user()?->isStaff())<p class="muted small">Build it with <code>node tools/client-build/build.mjs --target web</code>.</p>@endif
            </div>
        </div>
    @endunless

    <p class="game-rotate" role="note">Turn your phone sideways and tap <b>Fullscreen</b>.</p>
    <div class="game-bar" role="toolbar" aria-label="Game settings">
        <div class="game-opts">
            <span class="lbl">Quality</span>
            <button type="button" class="chip is-on" data-quality="high">High</button>
            <button type="button" class="chip" data-quality="medium">Medium</button>
            <button type="button" class="chip" data-quality="low">Low</button>
            <span class="sep" aria-hidden="true"></span>
            <span class="lbl">Renderer</span>
            <button type="button" class="chip is-on" data-renderer="wgpu">WGPU</button>
            <button type="button" class="chip" data-renderer="webgl">WebGL</button>
            <button type="button" class="chip" data-renderer="webgpu">WebGPU</button>
            <button type="button" class="chip" data-renderer="canvas">Canvas</button>
            <span class="sep" aria-hidden="true"></span>
            <button type="button" class="chip" data-game-action="fullscreen">Fullscreen</button>
            <button type="button" class="chip" data-game-action="restart">Restart</button>
        </div>
    </div>
    <p class="game-server">
        <span>Server: <b>{{ $server['name'] }}</b>@if(filled($server['version'])) · {{ $server['version'] }}@endif</span>
        @if(count(\App\Support\GameServers::enabled()) > 1)
            <a href="{{ route('site.play') }}">Change server</a>
        @endif
    </p>
    <p class="game-note muted small" data-game-note hidden>Quality and renderer apply when the game restarts.</p>
</section>
@endsection
