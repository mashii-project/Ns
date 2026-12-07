@extends('site.layout')

@section('title', 'Two-step sign-in')

@section('content')
<section class="box">
    <h1 class="box-title">Two-Step Sign-In</h1>
    <hr class="box-rule">

    <form class="form form-narrow" method="POST" action="{{ route('site.login.two-factor.submit') }}" novalidate>
        @csrf
        <p class="center muted otp-hint">Open your authenticator app and enter the 6-digit code shown for <b>Genjutsu</b>.</p>

        <div class="field">
            <label for="f-code">Authentication code</label>
            <input id="f-code" class="otp-input" name="code" type="text" inputmode="numeric" autocomplete="one-time-code"
                   maxlength="40" placeholder="000000" autofocus required spellcheck="false"
                   @error('code') aria-invalid="true" aria-describedby="f-code-err" @enderror>
            @error('code')<p class="err" id="f-code-err">{{ $message }}</p>@enderror
        </div>

        <button class="cta" type="submit">Verify</button>

        <details class="otp-help">
            <summary>Lost your phone?</summary>
            <p>Type one of the recovery codes you saved when you turned on two-step sign-in (it looks like <code>ab3cd-9ef0g</code>). Each code works once.</p>
        </details>
    </form>

    <div class="form-links"><a href="{{ route('site.login') }}">← Back to Login</a></div>
</section>
@endsection
