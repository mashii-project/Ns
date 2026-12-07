@extends('site.layout')

@section('title', 'Clan War Result')

@section('content')
<section class="box">
    <h1 class="box-title">Clan War Result</h1>
    <hr class="box-rule">
    @include('site.partials.server-tabs')

    @if(!$selected)
        <p class="empty">The first clan season is still running. Its final standings will be shown here when it ends.</p>
        <div class="center"><a class="cta cta-sm" href="{{ route('site.clans', ['server' => $server]) }}">See the live Clan Ranking</a></div>
    @else
        <div class="result-head">
            <div>
                <h2 class="result-title">Season {{ $selected }}: Top 10</h2>
            </div>
            @if(count($seasons) > 1)
                <form method="get" action="{{ route('site.clanwar') }}" class="season-pick" data-autosubmit>
                    <input type="hidden" name="server" value="{{ $server }}">
                    <label for="season-pick" class="sr-only">Season</label>
                    <select id="season-pick" name="season">
                        @foreach($seasons as $s)
                            <option value="{{ $s }}" @selected($s === $selected)>Season {{ $s }}</option>
                        @endforeach
                    </select>
                    <button type="submit" class="pick-go">Show</button>
                </form>
            @endif
        </div>

        <div class="table-wrap">
            <table class="table">
                <thead><tr><th>#</th><th>Clan</th><th class="r">Members</th><th class="r">Reputation</th></tr></thead>
                <tbody>
                @foreach($results as $row)
                    <tr @class(['podium' => $row->rank <= 3])>
                        <td class="rank">{{ $row->rank }}</td>
                        <td class="name">{{ $row->name }}</td>
                        <td class="r">{{ $row->members }}</td>
                        <td class="r rep">{{ number_format($row->reputation) }}</td>
                    </tr>
                @endforeach
                </tbody>
            </table>
        </div>
    @endif
</section>
@endsection
