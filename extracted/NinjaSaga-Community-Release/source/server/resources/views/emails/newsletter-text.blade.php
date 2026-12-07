{{-- Plain text: nothing is HTML-escaped here. --}}
Hi {!! $username !!}, {{ count($posts) > 1 ? 'here is what is new on Genjutsu.' : 'there is news on Genjutsu.' }}

@foreach($posts as $post)
{!! $post['title'] !!}
@if($post['excerpt'] !== '')
{!! $post['excerpt'] !!}
@endif
Read more: {!! $post['url'] !!}

@endforeach
@if($more > 0)
{{ $more }} more {{ $more === 1 ? 'post' : 'posts' }} on the news page: {!! $newsUrl !!}

@endif
You get news e-mails because you turned them on for {!! $username !!} on {!! config('genjutsu.domain') !!}.
Unsubscribe: {!! $unsubscribeUrl !!}
