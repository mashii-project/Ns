@extends('site.layout')

@section('title', 'Activity')

@section('content')
<section class="box feed-box">
    <div class="feed-bar">
        <nav class="seg seg-left" aria-label="Activity type">
            <a href="{{ route('site.activity') }}" @class(['active' => !$type])>All</a>
            @foreach(\App\Models\ActivityPost::TYPES as $key => $label)
                <a href="{{ route('site.activity', ['type' => $key]) }}" @class(['active' => $type === $key])>{{ $label }}</a>
            @endforeach
        </nav>
        <span class="muted small">Rewards left today: <b class="ink">{{ $claimsLeft }}</b></span>
    </div>

    @if(session('status'))<div class="alert alert-ok" role="status">{{ session('status') }}</div>@endif
    @if(session('error'))<div class="alert alert-err" role="alert">{{ session('error') }}</div>@endif

    @if($characters->count() > 1 && $receiver)
        <p class="muted small feed-recv">Rewards go to <b class="ink">{{ $receiver->name }}</b>. Change it with the menu on any post.</p>
    @endif

    <ol class="feed">
        @forelse($posts as $post)
            @php($char = $post->character)
            @php($own = $char && $char->user_id === $userId)
            <li class="feed-item" id="post-{{ $post->id }}">
                <span class="feed-av" aria-hidden="true">{{ $char ? mb_strtoupper(mb_substr($char->name, 0, 1)) : '?' }}</span>
                <div class="feed-main">
                    <div class="feed-head">
                        <b>{{ $char->name ?? 'A ninja' }}</b>
                        @if($char)<span class="muted small">Lv. {{ $char->level }} · {{ \App\Models\Character::rankName((int) $char->rank) }}</span>@endif
                        <span class="feed-tag">{{ $post->typeLabel() }}</span>
                    </div>
                    <p class="feed-msg">{{ $post->message }}</p>
                    @if($post->reward && $enabled)
                        @if($claimed->has($post->id))
                            <span class="claim is-done">Claimed</span>
                        @elseif($own)
                            <span class="claim is-off">{{ $post->claims }}/{{ $post->max_claims }} friends rewarded</span>
                        @elseif(!$post->isClaimable())
                            <span class="claim is-off">All rewards claimed</span>
                        @elseif(!$receiver)
                            <span class="claim is-off">Create a ninja to claim</span>
                        @else
                            <form method="POST" action="{{ route('site.activity.claim', $post->id) }}" class="claim-form">
                                @csrf
                                @if($characters->count() > 1)
                                    <label class="sr-only" for="c-{{ $post->id }}">Character</label>
                                    <select id="c-{{ $post->id }}" name="char">
                                        @foreach($characters as $c)<option value="{{ $c->id }}" @selected($c->id === $receiver->id)>{{ $c->name }}</option>@endforeach
                                    </select>
                                @else
                                    <input type="hidden" name="char" value="{{ $receiver->id }}">
                                @endif
                                <button type="submit" class="claim" @disabled($claimsLeft <= 0)>
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M20 7h-2.2A3 3 0 0 0 12 4.4 3 3 0 0 0 6.2 7H4a1 1 0 0 0-1 1v3a1 1 0 0 0 1 1h1v7a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-7h1a1 1 0 0 0 1-1V8a1 1 0 0 0-1-1Zm-7-1a1 1 0 1 1 1 1h-1Zm-3 0a1 1 0 0 1 1 1h-1a1 1 0 0 1 0-2Zm1 15H7v-9h4Zm6 0h-4v-9h4Z"/></svg>
                                    Claim {{ \App\Support\ActivityFeed::rewardLabel($post->reward) }}
                                </button>
                                <small class="muted">{{ $post->max_claims - $post->claims }} left</small>
                            </form>
                        @endif
                    @endif
                    <time class="muted small" datetime="{{ $post->created_at->toAtomString() }}">{{ $post->created_at->diffForHumans() }}</time>
                </div>
            </li>
        @empty
            <li class="empty">No {{ $type ? strtolower(\App\Models\ActivityPost::TYPES[$type]) . ' ' : '' }}activity yet.</li>
        @endforelse
    </ol>

    @if($posts->hasMorePages())
        <div class="center"><a class="cta cta-sm cta-alt" href="{{ $posts->nextPageUrl() }}">Load More</a></div>
    @endif
</section>
@endsection
