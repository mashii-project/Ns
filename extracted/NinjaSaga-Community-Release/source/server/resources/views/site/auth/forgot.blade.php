@extends('site.layout')

@section('title', 'Forgot Password')

@section('content')
<section class="form">
    <h1 class="box-title sm" style="font-size:26px">Forgot Password</h1>
    <p class="center muted" style="margin:10px 0 24px">Enter your email address and we'll send you a link to reset your password.</p>
    @if (session('status'))<div class="alert alert-ok" role="status">{{ session('status') }}</div>@endif

    @error('form')<div class="alert alert-err">{{ $message }}</div>@enderror
    <form method="POST" action="{{ route('site.password.email') }}" novalidate>
        @csrf
        {!! \App\Support\AccountSecurity::guardFields() !!}
        @include('site.auth.partials.field', ['name' => 'email', 'label' => 'Email Address', 'type' => 'email', 'autocomplete' => 'email', 'required' => true, 'maxlength' => 120])
        @include('site.auth.partials.captcha')
        <button class="cta" type="submit">Send Reset Link</button>
    </form>

    <details class="code-reset" @if($errors->has('code') || old('username')) open @endif>
        <summary>Use my authenticator app instead</summary>
        <p class="muted small">For accounts that chose "Authenticator code" for password reset in their settings.</p>
        <form method="POST" action="{{ route('site.password.code') }}" novalidate>
            @csrf
            {!! \App\Support\AccountSecurity::guardFields() !!}
            @include('site.auth.partials.field', ['name' => 'username', 'label' => 'Username', 'autocomplete' => 'username', 'required' => true, 'maxlength' => 120])
            @include('site.auth.partials.field', ['name' => 'code', 'label' => 'Code from your app (or a recovery code)', 'autocomplete' => 'one-time-code', 'required' => true, 'maxlength' => 40])
            @include('site.auth.partials.field', ['name' => 'password', 'label' => 'New Password', 'type' => 'password', 'autocomplete' => 'new-password', 'required' => true])
            @include('site.auth.partials.field', ['name' => 'password_confirmation', 'label' => 'Confirm New Password', 'type' => 'password', 'autocomplete' => 'new-password', 'required' => true])
            <button class="cta" type="submit">Change Password</button>
        </form>
    </details>

    <div class="form-links"><a href="{{ route('site.login') }}">Back to Login</a></div>
</section>
@endsection
