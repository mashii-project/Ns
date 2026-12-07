{{-- Accounts seen on the same browser mark or IP as this one (Users: Linked accounts). One device can be a family computer. --}}
<div style="display:grid;gap:6px;font-size:14px">
    @forelse($links as $id => $l)
        @php($u = $users[$id] ?? null)
        <div style="display:flex;flex-wrap:wrap;gap:4px 12px;align-items:baseline;padding:7px 10px;border-radius:8px;border:1px solid rgba(127,127,127,.2)">
            <b>{{ $u?->username ?? '#' . $id }}</b>
            @if(($l['devices'] ?? 0) > 0)<span style="color:#e2a03f">same browser</span>@endif
            @if(($l['ips'] ?? 0) > 0)<span style="opacity:.75">same IP</span>@endif
            @if($u?->isBanned())<span style="color:#ef4444">banned</span>@endif
            <span style="opacity:.6">joined {{ $u?->created_at?->format('d M Y') }}</span>
        </div>
    @empty
        <p style="opacity:.75">No other account was seen on this account's browsers or IPs.</p>
    @endforelse
</div>
