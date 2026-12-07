@extends('site.layout')

@section('title', $post->title)
@section('description', $post->excerpt(155))
@section('image', $post->imageUrl())

@section('content')
<article class="box post">
    <img class="post-img" src="{{ $post->imageUrl() }}" alt="" width="1200" height="630" loading="eager">
    <time class="post-date" datetime="{{ $post->published_at->toAtomString() }}">{{ $post->published_at->format('d M Y') }}@if($post->serverLabel()) · <b class="srv">{{ $post->serverLabel() }} server</b>@endif</time>
    <h1 class="post-title">{{ $post->title }}</h1>
    <div class="post-body">{!! $post->bodyHtml() !!}</div>

    <nav class="post-nav" aria-label="More news">
        @if($older)<a href="{{ route('site.news.show', $older->slug) }}"><small>Older</small>{{ $older->title }}</a>@else<span></span>@endif
        <a class="all" href="{{ route('site.news', $post->server !== 'all' ? ['server' => $post->server] : []) }}">All news</a>
        @if($newer)<a class="nx" href="{{ route('site.news.show', $newer->slug) }}"><small>Newer</small>{{ $newer->title }}</a>@else<span></span>@endif
    </nav>
</article>
@endsection
