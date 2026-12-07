{{-- A crew war season's result (Crew seasons > Result): the ranked crews and the castles' final owners. --}}
<div style="display:grid;gap:10px;font-size:14px">
    @php($sum = $season->summary ?? [])
    <div>Token pool: <b>{{ number_format($sum['pool'] ?? 0) }}</b>, Phase 1 fighters: {{ $sum['phase1_fighters'] ?? 0 }}</div>
    <div style="display:grid;gap:5px">
        <b>Crews</b>
        @forelse($sum['standings'] ?? [] as $s)
            <div style="padding:6px 10px;border-radius:8px;border:1px solid rgba(127,127,127,.2)">
                {{ $s['rank'] }}. <b>{{ $s['name'] }}</b>
                <span style="opacity:.8">{{ $s['castles'] }} castle(s), {{ number_format($s['merit']) }} merit, {{ number_format($s['tokens']) }} tokens for {{ $s['members'] }} member(s)</span>
            </div>
        @empty
            <div style="opacity:.7">No crew fought this season.</div>
        @endforelse
    </div>
    @if(!empty($sum['castles']))
        <div style="display:grid;gap:5px">
            <b>Castles</b>
            @foreach($sum['castles'] as $c)
                <div style="padding:6px 10px;border-radius:8px;border:1px solid rgba(127,127,127,.2)">
                    {{ $c['name'] }}: <b>{{ $c['owner'] !== '' ? $c['owner'] : 'no owner' }}</b> <span style="opacity:.8">{{ $c['reward'] }}</span>
                </div>
            @endforeach
        </div>
    @endif
</div>
