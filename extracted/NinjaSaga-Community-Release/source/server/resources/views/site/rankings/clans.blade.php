@extends('site.layout')

@section('title', 'Clan Ranking')

@section('content')
<section class="box">
    <h1 class="box-title">Clan Ranking</h1>
    <hr class="box-rule">

    @include('site.partials.server-tabs')
    @include('site.rankings._countdown', ['label' => 'Clan Season ' . $season['number'], 'endsAt' => $season['end']])

    <div class="table-wrap">
        <table class="table">
            <thead><tr><th>#</th><th>Clan</th><th>Master</th><th class="r">Members</th><th class="r">Reputation</th></tr></thead>
            <tbody>
            @forelse($rows as $i => $row)
                <tr>
                    <td class="rank">{{ $i + 1 }}</td>
                    <td class="name clan">{{ $row['name'] }}</td>
                    <td>{{ $row['master'] ?? '-' }}</td>
                    <td class="r">{{ $row['members'] }}/{{ $row['max'] }}</td>
                    <td class="r rep">{{ number_format($row['reputation']) }}</td>
                </tr>
            @empty
                <tr><td colspan="5" class="empty">No clans yet. Found one in the game!</td></tr>
            @endforelse
            </tbody>
        </table>
    </div>
    <p class="center muted note">Updated every minute. Final standings appear on <a href="{{ route('site.clanwar', ['server' => $server]) }}">Clan War Result</a> when the season ends.</p>
</section>
@endsection
