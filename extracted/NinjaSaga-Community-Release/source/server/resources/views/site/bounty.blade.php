@extends('site.layout')

@section('title', 'Bug Bounty')
@section('description', 'Found a bug in Genjutsu? Report it and earn up to ' . number_format(max($rewards)) . ' Tokens. The rules, the rewards and the Bug Hunters.')

@section('content')
<section class="box">
    <h1 class="box-title">Bug Bounty</h1>
    <hr class="box-rule">

    <div class="prose legal">
        <p>Found a bug? Report it and earn up to {{ number_format(max($rewards)) }} Tokens once staff confirm it.</p>
        <ul>
            <li>Report it in @if(filled($discord))<a href="{{ $discord }}" target="_blank" rel="noopener">our Discord</a>@else our Discord @endif in <b>#bug-reports</b>, or in <a href="{{ route('site.support') }}">Support</a> with the category <b>Bug report</b>.</li>
            <li>Exploits that give items, Tokens or an unfair edge: report them privately through Support, never in public.</li>
            <li>Using a bug without reporting it is a reason for a ban.</li>
        </ul>

        <h2>Rewards</h2>
        <div class="table-wrap">
            <table class="table">
                <thead><tr><th>Severity</th><th>For example</th><th class="r">Reward</th></tr></thead>
                <tbody>
                @foreach($levels as $key => [$label, $what])
                    <tr>
                        <td class="name">{{ $label }}</td>
                        <td>{{ $what }}</td>
                        <td class="r score">{{ number_format($rewards[$key]) }} Tokens</td>
                    </tr>
                @endforeach
                </tbody>
            </table>
        </div>

        <h2 id="hunters">Bug Hunters</h2>
        <div class="table-wrap">
            <table class="table">
                <thead><tr><th>Ninja</th><th>Bug</th><th class="r">Tokens</th><th class="r">Date</th></tr></thead>
                <tbody>
                @forelse($hunters as $b)
                    <tr>
                        <td class="name">{{ $names[$b->id] ?? 'A ninja' }}</td>
                        <td>{{ $b->title }}</td>
                        <td class="r score">{{ number_format($b->tokens) }}</td>
                        <td class="r">{{ $b->paid_at?->copy()->setTimezone($tz)->format('j M Y') }}</td>
                    </tr>
                @empty
                    <tr><td colspan="4" class="empty">No bug hunters yet. Be the first!</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
    </div>

    @if($hunters->hasPages())
        <nav class="pager" aria-label="Bug Hunters pages">
            @if($hunters->onFirstPage())<span class="dis">‹ Newer</span>@else<a href="{{ $hunters->previousPageUrl() }}#hunters">‹ Newer</a>@endif
            <span class="cur">Page {{ $hunters->currentPage() }} of {{ $hunters->lastPage() }}</span>
            @if($hunters->hasMorePages())<a href="{{ $hunters->nextPageUrl() }}#hunters">Older ›</a>@else<span class="dis">Older ›</span>@endif
        </nav>
    @endif
</section>
@endsection
