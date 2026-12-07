@extends('site.layout')

@section('title', 'PvP Leaderboard')

@section('content')
<section class="box">
    <h1 class="box-title">PvP Leaderboard</h1>
    <hr class="box-rule">
    @include('site.partials.server-tabs')
    @include('site.rankings._countdown', ['label' => 'Arena · Season ' . $season['number'], 'endsAt' => $season['end']])
    <p class="center muted season-sub">Ranked by the points won in rated Arena battles this season.</p>

    <div class="table-wrap">
        <table class="table">
            <thead><tr><th>#</th><th>Character</th><th class="r">Level</th><th class="r">Points</th><th class="r">Win / Lose</th></tr></thead>
            <tbody>
            @forelse($rows as $i => $row)
                <tr>
                    <td class="rank">{{ $i + 1 }}</td>
                    <td class="name">{{ $row['name'] }}</td>
                    <td class="r">{{ $row['level'] }}</td>
                    <td class="r rep">{{ number_format($row['points']) }}</td>
                    <td class="r"><span class="w">{{ number_format($row['won']) }}</span> / <span class="l">{{ number_format($row['lost']) }}</span></td>
                </tr>
            @empty
                <tr><td colspan="5" class="empty">No rated battles this season yet. The arena is waiting.</td></tr>
            @endforelse
            </tbody>
        </table>
    </div>
    <p class="center muted note">Updated every minute.</p>
</section>
@endsection
