@extends('site.layout')

@section('title', 'Season Check')
@section('description', 'Every season is checked before its rewards go out: your own report, what was found and the final standings.')

@section('content')
@php $tzl = $clock['label']; @endphp
<section class="box">
    <h1 class="box-title">Season Check</h1>
    <hr class="box-rule">
    <p class="box-intro center muted">When a season ends we check it for {{ (int) config('game.season_audit.review_hours', 24) }} hours, then the rewards go out by in-game mail. Points won against your own accounts, or by banned accounts, do not count. You can appeal your report.</p>

    @if(session('ok'))<div class="alert alert-ok">{{ session('ok') }}</div>@endif
    @if($errors->any())<div class="alert alert-err">{{ $errors->first() }}</div>@endif

    @auth
        <h2 class="cal-h">Your reports</h2>
        @forelse($mine as $e)
            @php
                $a = $e->audit;
                $unit = $units[$a->kind];
                $active = $e->findings->where('status', 'active');
                $appeal = $e->appeals->first();
            @endphp
            <article class="report" id="report-{{ $e->id }}">
                <header class="report-head">
                    <div><b>{{ $e->subject_type === 'clan' ? 'Your clan ' . $e->name : $e->name }}</b> <span class="muted">{{ $a->name }}</span></div>
                    @if($a->status === 'checking')
                        <span class="pill wait">Checking</span>
                    @else
                        <span class="pill ok">Rewards sent</span>
                    @endif
                </header>
                <dl class="report-stats">
                    <div><dt>{{ ucfirst($unit) }}</dt><dd>{{ number_format($e->points) }}</dd></div>
                    <div><dt>Removed</dt><dd @class(['bad' => $e->deducted > 0])>{{ $e->deducted > 0 ? '−' . number_format($e->deducted) : 'None' }}</dd></div>
                    <div><dt>Rank</dt><dd>{{ $e->final_rank ?? 'Left out' }}@if($e->final_rank !== null && $e->final_rank !== $e->frozen_rank) <small class="muted">was {{ $e->frozen_rank }}</small>@endif</dd></div>
                    <div><dt>{{ $a->status === 'checking' ? 'Reward' : 'Sent' }}</dt><dd>{{ $e->expected ? \App\Game\Seasons\Audit::rewardText($e->expected) : 'None' }}</dd></div>
                </dl>
                @if($e->findings->isEmpty())
                    <p class="report-ok">No suspicious cases.</p>
                @else
                    <ul class="report-findings">
                        @foreach($e->findings as $f)
                            @php($items = (array) ($f->evidence['items'] ?? []))
                            <li @class(['off' => $f->status !== 'active'])>
                                <div><b>{{ \App\Game\Seasons\Audit::ruleTitle($f->rule) }}</b>
                                    @if($f->points > 0)<span class="bad">−{{ number_format($f->points) }}</span>@endif
                                    @if($f->status !== 'active')<span class="pill ok">Overturned</span>@endif
                                </div>
                                @if($items)
                                    <small class="muted">
                                        @foreach(array_slice($items, 0, 3) as $i)
                                            {{ \Carbon\CarbonImmutable::parse($i['at'], config('app.timezone'))->setTimezone(config('genjutsu.game_timezone'))->format('j M H:i') }} {{ $tzl }}@if(!empty($i['opponent'])) against {{ $i['opponent'] }}@endif @if(!empty($i['member'])) by {{ $i['member'] }}@endif @if(!$loop->last) · @endif
                                        @endforeach
                                        @if(($f->evidence['count'] ?? 0) > 3) and {{ $f->evidence['count'] - 3 }} more @endif
                                    </small>
                                @endif
                            </li>
                        @endforeach
                    </ul>
                @endif
                @if($appeal)
                    <div class="report-appeal">
                        <span @class(['pill', 'wait' => $appeal->status === 'open', 'ok' => $appeal->status === 'accepted', 'bad' => $appeal->status === 'rejected'])>Appeal {{ $appeal->status }}</span>
                        @if($appeal->reply)<p>{{ $appeal->reply }}</p>@endif
                    </div>
                @elseif($active->isNotEmpty() && $a->appealsOpen())
                    <details class="report-appeal">
                        <summary>Appeal this report</summary>
                        <form method="POST" action="{{ route('site.seasons.appeal', $e->id) }}" class="ticket-reply">
                            @csrf
                            <label for="appeal-{{ $e->id }}" class="sr-only">Why is this wrong?</label>
                            <textarea id="appeal-{{ $e->id }}" name="message" rows="3" minlength="10" maxlength="1000" placeholder="Tell us why this is wrong (for example: two people play on one computer)." required></textarea>
                            <button class="cta cta-sm" type="submit">Send appeal</button>
                        </form>
                    </details>
                @endif
            </article>
        @empty
            <p class="empty">No report yet. Play a season of the Arena, Cooperative Hunting or clan wars.</p>
        @endforelse
    @else
        <p class="center"><a class="cta cta-sm" href="{{ route('site.login') }}">Log in to see your report</a></p>
    @endauth

    <h2 class="cal-h">Seasons</h2>
    @forelse($audits as $a)
        @php($s = (array) $a->summary)
        <details class="report season-row">
            <summary>
                <span><b>{{ $a->name }}</b>
                    <small class="muted">{{ number_format((int) ($s['entries'] ?? 0)) }} checked · {{ (int) ($s['cases'] ?? 0) ?: 'no' }} {{ (int) ($s['cases'] ?? 0) === 1 ? 'case' : 'cases' }} found</small></span>
                @if($a->status === 'checking')
                    @php([$g, $u] = \App\Support\EventTimes::both($a->review_until))
                    <span class="pill wait">Rewards {{ $g }} {{ $tzl }}</span>
                @else
                    <span class="pill ok">Sent {{ $a->paid_at->setTimezone(config('genjutsu.game_timezone'))->format('j M') }}</span>
                @endif
            </summary>
            @if(($standings[$a->id] ?? collect())->isEmpty())
                <p class="empty">Nobody played this season.</p>
            @else
                <div class="table-wrap">
                    <table class="table">
                        <thead><tr><th>#</th><th>{{ $a->kind === 'clan' ? 'Clan' : 'Ninja' }}</th><th class="r">{{ ucfirst($units[$a->kind]) }}</th></tr></thead>
                        <tbody>
                            @foreach($standings[$a->id] as $row)
                                <tr><td class="rank">{{ $row->final_rank }}</td><td class="name">{{ $row->name }}</td><td class="r">{{ number_format($row->finalPoints()) }}</td></tr>
                            @endforeach
                        </tbody>
                    </table>
                </div>
            @endif
        </details>
    @empty
        <p class="empty">No season has ended yet.</p>
    @endforelse
</section>
@endsection
