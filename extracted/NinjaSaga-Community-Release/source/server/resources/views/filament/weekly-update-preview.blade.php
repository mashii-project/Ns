{{-- The news post a Weekly Update makes (Weekly updates: Preview), as the website shows it. HTML in the text is removed, as on the news page. --}}
<div class="gj-weekly-preview" style="display:grid;gap:10px;font-size:14px;line-height:1.55">
    <style>
        .gj-weekly-preview ul { list-style: disc; padding-left: 22px; margin: 6px 0; }
        .gj-weekly-preview p { margin: 8px 0; }
        .gj-weekly-preview a { text-decoration: underline; text-underline-offset: 3px; }
    </style>
    @foreach($problems as $p)
        <div style="padding:8px 10px;border-radius:8px;border:1px solid rgba(239,68,68,.55);color:#ef4444">{{ $p }}</div>
    @endforeach
    <div style="font-size:17px;font-weight:700">{{ $news['title'] }}</div>
    <div style="opacity:.75">{{ $news['summary'] }}</div>
    <div style="padding:10px 12px;border-radius:8px;border:1px solid rgba(127,127,127,.25)">
        {!! \Illuminate\Support\Str::markdown($news['body'], ['html_input' => 'strip', 'allow_unsafe_links' => false]) !!}
    </div>
    <p style="opacity:.6;font-size:12.5px">The same text goes to Discord, the Facebook Page (RSS) and the daily news e-mail.</p>
</div>
