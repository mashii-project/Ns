@extends('site.layout')

@section('title', 'Reset Password')

@section('content')
<section class="form">
    <h1 class="box-title sm" style="font-size:26px">Choose a New Password</h1>
    <div style="height:22px"></div>

    <form method="POST" action="{{ route('site.password.update') }}" novalidate>
        @csrf
        <input type="hidden" name="token" value="{{ $token }}">
        @include('site.auth.partials.field', ['name' => 'email', 'label' => 'Email Address', 'type' => 'email', 'autocomplete' => 'email', 'required' => true, 'value' => $email])
        @include('site.auth.partials.field', ['name' => 'password', 'label' => 'New Password', 'type' => 'password', 'autocomplete' => 'new-password', 'required' => true])
        @include('site.auth.partials.field', ['name' => 'password_confirmation', 'label' => 'Confirm New Password', 'type' => 'password', 'autocomplete' => 'new-password', 'required' => true])
        @if($needsCode ?? false)
            @include('site.auth.partials.field', ['name' => 'code', 'label' => 'Code from your authenticator app (or a recovery code)', 'autocomplete' => 'one-time-code', 'required' => true, 'maxlength' => 40])
        @endif
        <p class="muted" style="font-size:13px;margin:-6px 0 16px">At least 8 characters with letters and numbers. Changing it signs you out of the game everywhere.</p>
        <button class="cta" type="submit">Change Password</button>
    </form>
</section>
@endsection
