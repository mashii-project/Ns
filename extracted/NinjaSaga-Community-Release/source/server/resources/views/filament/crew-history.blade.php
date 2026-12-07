{{-- A crew's history (Crews > History): Crews::historyText, newest first; each line is escaped there. --}}
<div style="font-size:14px;line-height:1.7">
    @if($html !== '')
        {!! $html !!}
    @else
        <span style="opacity:.7">Nothing yet.</span>
    @endif
</div>
