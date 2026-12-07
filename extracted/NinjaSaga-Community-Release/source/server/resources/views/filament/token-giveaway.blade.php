{{-- One Free Token giveaway (admin): state, winners with delivery, entries with the draw's skip reason (staff only). --}}
@php
    $box = 'padding:14px 16px;border-radius:12px;border:1px solid rgba(127,127,127,.25)';
    $head = 'opacity:.6;font-size:12px;text-transform:uppercase;letter-spacing:.06em;margin-bottom:8px';
    $at = fn ($t) => $t ? $t->setTimezone($tz)->format('d M Y H:i') : '-';
@endphp
<x-filament-panels::page>
    <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:16px;font-size:14px">
        <div style="{{ $box }}">
            <div style="{{ $head }}">Giveaway</div>
            <div>Status: <b>{{ \App\Models\TokenGiveaway::STATUSES[$g->status] ?? $g->status }}</b></div>
            <div>{{ $g->prizeLine() }}</div>
            <div>Starts {{ $at($g->starts_at) }}, ends {{ $at($g->ends_at) }} (game time)</div>
            <div>Entries: {{ number_format($total) }}</div>
            <div>{{ $g->series ? 'Weekly automatic (' . $g->series . ')' : 'Made by staff' }}</div>
        </div>
        <div style="{{ $box }}">
            <div style="{{ $head }}">Discord</div>
            @if($notReady)<div style="color:#f87171"><b>Cannot open:</b> {{ $notReady }}</div>@endif
            @if($g->error)<div style="color:#fbbf24"><b>Last problem:</b> {{ $g->error }}</div>@endif
            <div>Message: @if($discord)<a href="{{ $discord }}" target="_blank" rel="noopener" style="text-decoration:underline">open on Discord</a>@else not posted @endif</div>
            <div>Drawn: {{ $at($g->drawn_at) }}</div>
            <div>Winners named on Discord: {{ $at($g->announced_at) }}</div>
            @if($g->news_post_id)<div>News post #{{ $g->news_post_id }}</div>@endif
            <div><a href="{{ route('site.giveaways.show', $g->id) }}" target="_blank" rel="noopener" style="text-decoration:underline">Public participants page</a></div>
        </div>
    </div>

    <div style="{{ $box }};font-size:14px">
        <div style="{{ $head }}">Winners ({{ $winners->count() }})</div>
        @forelse($winners as $w)
            <div>{{ $names[(int) $w->user_id] ?? '(no ninja)' }} · <b>{{ number_format((int) ($w->prize ?? $g->prize)) }} Free Tokens</b> · {{ $users[(int) $w->user_id] ?? 'removed' }} <span style="opacity:.6">#{{ $w->user_id }} · Discord {{ $w->discord_id }}</span>
                · @if($w->delivered_at)<span style="color:#4ade80">delivered {{ $at($w->delivered_at) }}</span>@if($w->grant_id) <span style="opacity:.6">(grant #{{ $w->grant_id }})</span>@endif @else<span style="color:#fbbf24">waiting for delivery</span>@endif
            </div>
        @empty
            <div style="opacity:.7">{{ $g->status === 'ended' ? 'Nobody won.' : 'Not drawn yet.' }}</div>
        @endforelse
    </div>

    <div style="{{ $box }};font-size:14px">
        <div style="{{ $head }}">Entries{{ $total > $entries->count() ? ' (first ' . $entries->count() . ' of ' . $total . ')' : '' }}</div>
        <div style="opacity:.7;font-size:12.5px;margin-bottom:8px">Why the draw left an entry out is for staff only; players are never told.</div>
        @forelse($entries as $e)
            <div style="display:flex;flex-wrap:wrap;gap:4px 10px;padding:4px 0;border-top:1px solid rgba(127,127,127,.12)">
                <b style="min-width:140px">{{ $names[(int) $e->user_id] ?? '(no ninja)' }}</b>
                <span>{{ $users[(int) $e->user_id] ?? 'removed' }} <span style="opacity:.6">#{{ $e->user_id }}</span></span>
                <span style="opacity:.6">Discord {{ $e->discord_id }}</span>
                <span style="opacity:.6">joined {{ $at($e->created_at) }}</span>
                @if($e->won)<span style="color:#4ade80"><b>Won</b></span>@endif
                @if($e->skipped)<span style="color:#fbbf24">Left out: {{ \App\Giveaways\TokenGiveaways::SKIPPED[$e->skipped] ?? $e->skipped }}</span>@endif
            </div>
        @empty
            <div style="opacity:.7">Nobody joined yet.</div>
        @endforelse
    </div>
</x-filament-panels::page>
