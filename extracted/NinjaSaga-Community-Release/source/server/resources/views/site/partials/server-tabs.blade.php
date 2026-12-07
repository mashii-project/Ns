{{-- Game server switcher (news, rankings, store). Hidden while only one server is open. --}}
@if(count($servers) > 1)
<nav class="tabs server-tabs" aria-label="Game server" style="grid-template-columns: repeat({{ count($servers) }}, 1fr)">
    @foreach($servers as $key => $s)
        <a href="{{ request()->fullUrlWithQuery(['server' => $key, 'page' => null]) }}" @class(['active' => $key === $server]) @if($key === $server) aria-current="page" @endif>
            {{ $s['name'] }}@if(filled($s['version'])) <small>{{ $s['version'] }}</small>@endif
        </a>
    @endforeach
</nav>
@endif
