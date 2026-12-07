@extends('site.layout')

@section('title', 'Friends')

@section('content')
<div class="split">
    <section class="box split-main">
        <div class="panel-head">
            <h1 class="panel-title">Players</h1>
            @if($characters->count() > 1)
                <form method="get" action="{{ route('site.friends') }}" class="season-pick" data-autosubmit>
                    <input type="hidden" name="tab" value="{{ $tab }}">
                    <label for="char-pick" class="sr-only">Character</label>
                    <select id="char-pick" name="char">
                        @foreach($characters as $c)<option value="{{ $c->id }}" @selected($me && $me->id === $c->id)>{{ $c->name }} (Lv. {{ $c->level }})</option>@endforeach
                    </select>
                    <button type="submit" class="pick-go">Show</button>
                </form>
            @endif
        </div>

        @if(session('status'))<div class="alert alert-ok" role="status">{{ session('status') }}</div>@endif
        @if(session('error'))<div class="alert alert-err" role="alert">{{ session('error') }}</div>@endif

        @if(!$me)
            <p class="empty">Create your ninja in the game first. Your friends list will appear here.</p>
        @else
            <nav class="seg seg-left" aria-label="Friends">
                <a href="{{ route('site.friends') }}" @class(['active' => $tab === 'players'])>Recommended</a>
                <a href="{{ route('site.friends', ['tab' => 'friends']) }}" @class(['active' => $tab === 'friends'])>Friends <small>{{ $counts['friends'] }}/{{ $limit }}</small></a>
                <a href="{{ route('site.friends', ['tab' => 'requests']) }}" @class(['active' => $tab === 'requests'])>Requests @if($counts['requests'])<small class="dot-count">{{ $counts['requests'] }}</small>@endif</a>
            </nav>

            @if($tab === 'players')
                <form method="get" action="{{ route('site.friends') }}" class="search-row">
                    <label for="f-q" class="sr-only">Search players</label>
                    <input id="f-q" type="search" name="q" value="{{ $query }}" maxlength="30" placeholder="Search by name or ID…">
                    <button type="submit" class="cta cta-sm">Search</button>
                </form>
            @endif

            <ul class="people">
                @forelse($list as $p)
                    @php($rel = $relations[$p->id] ?? null)
                    <li class="person">
                        <span class="person-av" aria-hidden="true">{{ mb_strtoupper(mb_substr($p->name, 0, 1)) }}</span>
                        <span class="person-txt">
                            <b>{{ $p->name }}</b>
                            <small class="muted">Lv. {{ $p->level }} · {{ \App\Models\Character::rankName((int) $p->rank) }} · ID {{ $p->id }}</small>
                        </span>
                        <span class="person-act">
                            @if($tab === 'requests' || $rel === 'received')
                                <form method="POST" action="{{ route('site.friends.accept') }}">@csrf<input type="hidden" name="char" value="{{ $me->id }}"><input type="hidden" name="target" value="{{ $p->id }}"><button class="btn-ok" type="submit">Accept</button></form>
                                <form method="POST" action="{{ route('site.friends.decline') }}">@csrf<input type="hidden" name="char" value="{{ $me->id }}"><input type="hidden" name="target" value="{{ $p->id }}"><button class="btn-ghost" type="submit">Decline</button></form>
                            @elseif($tab === 'friends' || $rel === 'friend')
                                @if($tab === 'friends')
                                    <form method="POST" action="{{ route('site.friends.remove') }}" data-confirm="Remove {{ $p->name }} from your friends?">@csrf<input type="hidden" name="char" value="{{ $me->id }}"><input type="hidden" name="target" value="{{ $p->id }}"><button class="btn-ghost" type="submit">Remove</button></form>
                                @else
                                    <span class="pill ok">Friend</span>
                                @endif
                            @elseif($rel === 'sent')
                                <span class="pill wait">Request sent</span>
                            @else
                                <form method="POST" action="{{ route('site.friends.add') }}">@csrf<input type="hidden" name="char" value="{{ $me->id }}"><input type="hidden" name="target" value="{{ $p->id }}"><button class="btn-ok" type="submit">Add Friend</button></form>
                            @endif
                        </span>
                    </li>
                @empty
                    <li class="empty">
                        @if($tab === 'friends') No friends yet. Add players from the Recommended tab.
                        @elseif($tab === 'requests') No friend requests right now.
                        @elseif($query !== '') Nobody found for “{{ $query }}”.
                        @else No players to recommend right now. Try searching by name.
                        @endif
                    </li>
                @endforelse
            </ul>
        @endif
    </section>

    <aside class="box split-side">
        <h2 class="panel-title">Invite Friends</h2>
        <p class="side-txt">Share your invite link.
            @if($rewardTokens > 0) When a friend you invited reaches <b class="gold">level {{ $requiredLevel }}</b>, you both get <b class="gold">{{ number_format($rewardTokens) }} Tokens</b>.
            @elseif($kunai > 0) When a friend you invited reaches <b class="gold">level {{ $requiredLevel }}</b>, you get a <b class="gold">Friendship Kunai</b>.
            @endif
            @if($sharePercent > 0) You also get <b class="gold">{{ $sharePercent }}%</b> of every token they buy in the Store.@endif</p>
        <div class="invite-box">
            <label for="invite-url" class="small muted">Your invite link</label>
            <div class="invite-row">
                <input id="invite-url" type="text" value="{{ $inviteUrl }}" readonly>
                <button type="button" class="btn-copy" data-copy="{{ $inviteUrl }}">Copy</button>
            </div>
        </div>
        <div class="stat-pair">
            <div><b class="tnum">{{ $invites['invited'] }}</b><span>Invited</span></div>
            <div><b class="tnum">{{ $invites['reached'] }}</b><span>Reached level {{ $requiredLevel }}</span></div>
        </div>
        <div class="stat-one">
            <span>Rewards earned</span>
            <b class="tnum">{{ $invites['rewarded'] }}</b>
            <small>{{ $holdHours > 0 ? "Paid after a {$holdHours}-hour fair-play check." : 'Paid after a fair-play check.' }}</small>
        </div>
        @if($sharePercent > 0 || $invites['share'] > 0)
            <div class="stat-one">
                <span>Tokens from their purchases</span>
                <b class="tnum">{{ number_format($invites['share']) }}</b>
                <small>Already on your account.</small>
            </div>
        @endif
        @if($invitees)
            <p class="side-txt"><b>Players you invited</b></p>
            <ul class="cal-list">
                @foreach($invitees as $f)
                    <li class="cal-item">
                        <div>
                            <div class="cal-name">{{ $f['name'] }}</div>
                            @if($f['note'])<div class="cal-when">{{ $f['note'] }}</div>@endif
                        </div>
                        <span @class(['pill', $f['tone'] => $f['tone'] !== ''])>{{ $f['status'] }}</span>
                    </li>
                @endforeach
            </ul>
            @if($invites['invited'] > count($invitees))
                <p class="small muted">And {{ $invites['invited'] - count($invitees) }} more.</p>
            @endif
        @endif
    </aside>
</div>
@endsection
