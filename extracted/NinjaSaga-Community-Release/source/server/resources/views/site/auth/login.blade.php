@extends('site.layout')

@section('title', 'Login')

@section('content')
<section class="form">
    @include('site.auth.partials.tabs', ['active' => 'login'])

    @if($ban = session('ban'))
        <div class="alert alert-err ban-notice" role="alert">
            <b>This account is banned{{ $ban['until'] ? ' until ' . $ban['until'] : ' permanently' }}.</b>
            @if($ban['reason'])<p>{{ $ban['reason'] }}</p>@endif
            <p>
                @if($ban['status'] === null)
                    <a href="{{ $ban['appeal'] }}">Appeal this ban</a>
                @else
                    <a href="{{ $ban['appeal'] }}">Your appeal: {{ $ban['status'] }}</a>
                @endif
            </p>
        </div>
    @endif

    <form method="POST" action="{{ route('site.login.submit') }}" novalidate>
        @csrf
        @include('site.auth.partials.field', ['name' => 'username', 'label' => 'Username', 'autocomplete' => 'username', 'required' => true, 'maxlength' => 120])
        @include('site.auth.partials.field', ['name' => 'password', 'label' => 'Password', 'type' => 'password', 'autocomplete' => 'current-password', 'required' => true])

        <label class="check"><input type="checkbox" name="remember" value="1" @checked(old('remember'))> Remember me</label>

        <button class="cta" type="submit">Login</button>
    </form>

    <div class="form-links">
        <a href="{{ route('site.register') }}">Don't have an account? Register</a>
        <a href="{{ route('site.password.request') }}">Forgot password?</a>
    </div>
</section>
@endsection
