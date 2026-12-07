<x-filament-panels::page>
    <div style="display:grid;grid-template-columns:minmax(0,1fr) 300px;gap:24px;align-items:start">
        <div style="display:flex;flex-direction:column;gap:14px">
            @foreach($ticket->messages as $m)
                <div style="padding:14px 16px;border-radius:12px;border:1px solid {{ $m->is_staff ? 'rgba(168,85,247,.45)' : 'rgba(255,255,255,.1)' }};background:{{ $m->is_staff ? 'rgba(168,85,247,.10)' : 'rgba(255,255,255,.03)' }};{{ $m->is_staff ? 'margin-left:40px' : 'margin-right:40px' }}">
                    <div style="display:flex;justify-content:space-between;gap:12px;font-size:13px;margin-bottom:6px;opacity:.8">
                        <b>{{ $m->is_staff ? 'Staff · ' . ($m->author?->username ?? 'removed') : ($m->author?->username ?? 'Player') }}</b>
                        <span>{{ $m->created_at->format('d M Y H:i') }}</span>
                    </div>
                    <div style="white-space:pre-wrap;word-break:break-word;font-size:14.5px;line-height:1.6">{{ $m->body }}</div>
                </div>
            @endforeach
            @if($ticket->isClosed())
                <p style="text-align:center;opacity:.6;font-size:13px">Closed {{ $ticket->closed_at?->format('d M Y H:i') }}</p>
            @endif
        </div>

        <aside style="display:flex;flex-direction:column;gap:14px;font-size:14px">
            <div style="padding:14px 16px;border-radius:12px;border:1px solid rgba(255,255,255,.1)">
                <div style="opacity:.6;font-size:12px;text-transform:uppercase;letter-spacing:.06em;margin-bottom:8px">Ticket</div>
                <div>Status: <b>{{ $ticket->statusLabel() }}</b></div>
                <div>Category: {{ $ticket->categoryLabel() }}</div>
                <div>Opened: {{ $ticket->created_at->format('d M Y H:i') }}</div>
            </div>
            @if($player)
                <div style="padding:14px 16px;border-radius:12px;border:1px solid rgba(255,255,255,.1)">
                    <div style="opacity:.6;font-size:12px;text-transform:uppercase;letter-spacing:.06em;margin-bottom:8px">Player</div>
                    <div><b>{{ $player->username }}</b> (#{{ $player->id }})</div>
                    <div style="word-break:break-all">{{ $player->email }}</div>
                    <div>Tokens: {{ number_format((int) $player->tokens) }}</div>
                    @php($ft = \App\Support\FreeTokens::summary((int) $player->id))
                    @if($ft['balance'] > 0)<div>Free Tokens: {{ number_format($ft['balance']) }} <span style="opacity:.6">(next end {{ \App\Support\FreeTokens::date($ft['ends']) }})</span></div>@endif
                    <div>Registered: {{ $player->created_at?->format('d M Y') }}</div>
                    @if($player->isBanned())<div style="color:#f87171"><b>Banned</b>{{ $player->ban_reason ? ': ' . $player->ban_reason : '' }}</div>@endif
                    @if($characters->isNotEmpty())
                        <div style="margin-top:8px;opacity:.6;font-size:12px">Characters</div>
                        @foreach($characters as $c)<div>{{ $c->name }} · Lv. {{ $c->level }} <span style="opacity:.5">#{{ $c->id }}</span></div>@endforeach
                    @endif
                </div>
            @endif
            @if($orders->isNotEmpty())
                <div style="padding:14px 16px;border-radius:12px;border:1px solid rgba(255,255,255,.1)">
                    <div style="opacity:.6;font-size:12px;text-transform:uppercase;letter-spacing:.06em;margin-bottom:8px">Recent orders</div>
                    @foreach($orders as $o)
                        <div>{{ $o->public_id }} · {{ $o->price() }} · {{ $o->statusLabel() }}</div>
                    @endforeach
                </div>
            @endif
        </aside>
    </div>
</x-filament-panels::page>
