@extends('install.layout')

@section('title', 'Install code')

@section('content')
<div class="install-card">
    <h1>Install Genjutsu</h1>
    <p class="lead">Enter this server's install code. It is in <code>storage/app/install/code.txt</code>, or run <code>php artisan install:code</code> on the server.</p>
    <form class="form" method="POST" action="{{ route('install.unlock') }}" novalidate>
        @csrf
        @include('site.auth.partials.field', ['name' => 'code', 'label' => 'Install code', 'placeholder' => 'XXXX XXXX XXXX XXXX XXXX', 'required' => true, 'maxlength' => 64])
        <button class="cta" type="submit">Continue</button>
    </form>
</div>
@endsection
