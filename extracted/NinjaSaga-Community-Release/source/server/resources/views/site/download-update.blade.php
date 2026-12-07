@extends('site.layout')

@section('title', 'Update the app')

@section('content')
<section class="box">
    <h1 class="box-title">Update the app</h1>
    <hr class="box-rule">
    <p class="center muted box-intro">This {{ $name }} app ({{ $mine }}) is too old to play. Install version {{ $release['version'] }}: your account and ninjas stay as they are.</p>
    <div class="dl-list">
        <a class="cta dl-btn" href="{{ $release['url'] }}" download data-no-pjax>
            <span class="dl-txt"><span class="dl-label">Download {{ $release['version'] }}</span>
                <span class="dl-sub">{{ $name }}@if($release['size']), {{ \App\Support\ClientReleases::size($release['size']) }}@endif</span></span></a>
    </div>
    @if($release['notes'])<p class="center muted small">New: {{ $release['notes'] }}</p>@endif
</section>
@endsection
