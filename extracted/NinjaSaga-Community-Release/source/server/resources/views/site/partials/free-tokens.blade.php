{{-- The owner's Free Tokens (App\Support\FreeTokens) and their next end. $as: wallet (Store) | dl (Settings) --}}
@php
    $ft = \App\Support\FreeTokens::summary((int) $user->id);
    $ftEnd = $ft['ends'] ? \App\Support\EventTimes::both($ft['ends']) : null;
    $ftTz = \App\Support\GameClock::forView()['label'];
    $ftNote = $ftEnd ? "For the game's shops, used before tokens. " . number_format($ft['ending']) . ' end on ' . $ftEnd[0] . ' ' . $ftTz . ' (' . $ftEnd[1] . ' UTC).' : null;
@endphp
@if($ft['balance'] > 0)
    @if(($as ?? 'wallet') === 'dl')
        <dt>Free Tokens</dt><dd><span class="tnum">{{ number_format($ft['balance']) }}</span>@if($ftNote)<br><small class="muted">{{ $ftNote }}</small>@endif</dd>
    @else
        <div class="wallet-bal">@include('site.store._icons', ['icon' => 'free', 'iconId' => 'free']) <b class="tnum">{{ number_format($ft['balance']) }}</b> <span class="muted">Free Tokens</span></div>
        @if($ftNote)<div class="muted" style="flex-basis:100%;text-align:center;font-size:13px">{{ $ftNote }}</div>@endif
    @endif
@endif
