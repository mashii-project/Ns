{{-- A crew's members (Crews > Members): role, crew war role, stamina and this season's stats. --}}
<div style="display:grid;gap:6px;font-size:14px">
    @forelse($members as $m)
        <div style="display:flex;flex-wrap:wrap;gap:4px 12px;align-items:baseline;padding:7px 10px;border-radius:8px;border:1px solid rgba(127,127,127,.2)">
            <b style="min-width:170px">[{{ $m['char_id'] }}] {{ $m['name'] }}</b>
            <span>Lv {{ $m['level'] }}</span>
            <span>{{ [1 => 'Master', 2 => 'Elder', 3 => 'Member'][$m['role']] ?? 'Member' }}, {{ (int) $m['battle_role'] === 1 ? 'defender' : 'attacker' }}</span>
            <span style="opacity:.8">stamina {{ $m['stamina'] }}</span>
            <span style="opacity:.8">damage {{ number_format($m['damage']) }}, boss kills {{ $m['boss_kill'] }}</span>
            <span style="opacity:.8">donated {{ number_format($m['gold_donated']) }} gold, {{ number_format($m['token_donated']) }} tokens</span>
        </div>
    @empty
        <div style="opacity:.7">No members.</div>
    @endforelse
</div>
