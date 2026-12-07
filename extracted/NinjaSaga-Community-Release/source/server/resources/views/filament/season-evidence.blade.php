{{-- Evidence of a season finding (Season findings): the records the rule found, newest last. --}}
<div style="display:grid;gap:6px;font-size:14px">
    <div style="opacity:.75">{{ (int) ($finding->evidence['count'] ?? 0) }} records, {{ number_format((int) $finding->points) }} points removed, weight {{ $finding->weight }}@if($finding->note) · {{ $finding->note }}@endif</div>
    @foreach((array) ($finding->evidence['items'] ?? []) as $i)
        <div style="display:flex;flex-wrap:wrap;gap:4px 12px;padding:6px 10px;border-radius:8px;border:1px solid rgba(127,127,127,.2)">
            <span>{{ \Carbon\CarbonImmutable::parse($i['at'], config('app.timezone'))->setTimezone($tz)->format('d M Y H:i') }}</span>
            @if(!empty($i['battle']))<span style="opacity:.7">battle #{{ $i['battle'] }}</span>@endif
            @if(!empty($i['member']))<span>by {{ $i['member'] }}</span>@endif
            @if(!empty($i['opponent']))<span>against {{ $i['opponent'] }}</span>@endif
            @if(isset($i['points']))<b>{{ number_format((int) $i['points']) }}</b>@endif
        </div>
    @endforeach
</div>
