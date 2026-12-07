@extends('site.layout')

@section('title', 'Choose your package')

@section('content')
<section class="box">
    <h1 class="box-title">Choose your package</h1>
    <hr class="box-rule">
    @if(session('status'))<div class="alert alert-ok">{{ session('status') }}</div>@endif
    <p class="center muted">You have {{ $count }} free {{ $count === 1 ? 'package' : 'packages' }} to choose.</p>

    <form class="form" method="post" action="{{ route('site.store.package.choose') }}" data-no-pjax>
        @csrf
        @include('site.store._package_pick', ['picker' => $picker])
        <button class="cta" type="submit">Get my package</button>
    </form>
    <div class="form-links"><a href="{{ route('site.store') }}">← Back to the Store</a></div>
</section>
@endsection
