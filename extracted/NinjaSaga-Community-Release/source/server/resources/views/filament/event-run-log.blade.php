{{-- Log of an event run (Event history): each state change, when it happened by the calendar and when it was written down. --}}
<div style="display:grid;gap:8px;font-size:14px">
    @if($run->summary['top'] ?? null)
        <div style="padding:8px 10px;border-radius:8px;border:1px solid rgba(127,127,127,.25)">
            <b>Top 3</b>
            @foreach($run->summary['top'] as $i => $t)
                <div>{{ $i + 1 }}. {{ $t['name'] }} <span style="opacity:.7">{{ implode(', ', array_filter([$t['note'] ?? null, $t['score'] ?? null])) }}</span></div>
            @endforeach
        </div>
    @endif
    @foreach($run->transitions as $t)
        <div style="display:flex;flex-wrap:wrap;gap:4px 10px;align-items:baseline;padding:7px 10px;border-radius:8px;border:1px solid rgba(127,127,127,.2)">
            <b style="min-width:150px">{{ $t->from ? $t->from . ' > ' . $t->to : $t->to }}</b>
            <span>{{ $t->at?->setTimezone($tz)->format('d M Y H:i') }}</span>
            @if($t->note)<span style="opacity:.8">{{ $t->note }}</span>@endif
            @if($t->created_at && $t->at && abs($t->created_at->getTimestamp() - $t->at->getTimestamp()) > 600)
                <span style="opacity:.6;font-size:12.5px">written {{ $t->created_at->setTimezone($tz)->format('d M Y H:i') }}</span>
            @endif
        </div>
    @endforeach
</div>
