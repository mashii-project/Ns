@extends('site.layout')

@section('title', 'News & Updates')

@section('content')
<section class="box">
    <h1 class="box-title">News &amp; Updates</h1>
    <hr class="box-rule">
    @include('site.partials.server-tabs')

    @if($posts->isEmpty())
        <p class="empty">No news yet. Check back soon.</p>
    @else
        <div class="news-list">
            @foreach($posts as $post)
                <a class="news-item" href="{{ route('site.news.show', $post->slug) }}">
                    <span class="thumb" style="background-image:url('{{ $post->imageUrl() }}')"></span>
                    <span class="txt">
                        <time datetime="{{ $post->published_at->toAtomString() }}">
                            @if($post->is_pinned)<b class="pin">Pinned</b> · @endif{{ $post->published_at->format('d M Y') }}@if($post->serverLabel()) · <b class="srv">{{ $post->serverLabel() }}</b>@endif
                        </time>
                        <h3>{{ $post->title }}</h3>
                        <p>{{ $post->excerpt() }}</p>
                    </span>
                </a>
            @endforeach
        </div>

        @if($posts->hasPages())
            <nav class="pager" aria-label="News pages">
                @if($posts->onFirstPage())<span class="dis">‹ Newer</span>@else<a href="{{ $posts->previousPageUrl() }}">‹ Newer</a>@endif
                <span class="cur">Page {{ $posts->currentPage() }} of {{ $posts->lastPage() }}</span>
                @if($posts->hasMorePages())<a href="{{ $posts->nextPageUrl() }}">Older ›</a>@else<span class="dis">Older ›</span>@endif
            </nav>
        @endif
    @endif
</section>
@endsection
