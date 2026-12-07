@extends('site.layout')

@section('title', 'PvE Leaderboard')

@section('content')
<section class="box">
    <h1 class="box-title">PvE Leaderboard</h1>
    <hr class="box-rule">

    @include('site.partials.server-tabs')

    <p class="season">Strongest Ninjas</p>
    <p class="center muted season-sub">Ranked by level, then experience.</p>
    <div class="table-wrap">
        <table class="table">
            <thead><tr><th>#</th><th>Character</th><th>Rank</th><th class="r">Level</th><th class="r">XP</th></tr></thead>
            <tbody>
            @forelse($rows as $i => $row)
                <tr>
                    <td class="rank">{{ $i + 1 }}</td>
                    <td class="name">{{ $row['name'] }}</td>
                    <td>{{ $row['rank'] }}</td>
                    <td class="r score">{{ $row['level'] }}</td>
                    <td class="r">{{ number_format($row['xp']) }}</td>
                </tr>
            @empty
                <tr><td colspan="5" class="empty">No ninjas yet. Be the first!</td></tr>
            @endforelse
            </tbody>
        </table>
    </div>
    <p class="center muted note">Updated every minute.</p>
</section>
@endsection
