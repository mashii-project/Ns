@extends('site.layout')

@section('title', 'Register')

@section('content')
<section class="form">
    @include('site.auth.partials.tabs', ['active' => 'register'])

    @if(!empty($inviter))
        @php($inviteTokens = \App\Support\Referrals::rewardTokens())
        <div class="alert alert-ok" role="status">You were invited by <b>{{ $inviter }}</b>.
            @if($inviteTokens > 0) When your ninja reaches level {{ \App\Support\Referrals::requiredLevel() }}, you both get <b>{{ number_format($inviteTokens) }} Tokens</b>.@else Welcome to Genjutsu!@endif</div>
    @endif

    <form method="POST" action="{{ route('site.register.submit') }}" novalidate>
        @csrf
        {!! \App\Support\AccountSecurity::guardFields() !!}
        @error('form')<div class="alert alert-err">{{ $message }}</div>@enderror
        @include('site.auth.partials.field', ['name' => 'username', 'label' => 'Username', 'autocomplete' => 'username', 'required' => true, 'maxlength' => 16])
        @include('site.auth.partials.field', ['name' => 'email', 'label' => 'Email Address', 'type' => 'email', 'autocomplete' => 'email', 'required' => true, 'maxlength' => 120])
        @include('site.auth.partials.field', ['name' => 'password', 'label' => 'Password', 'type' => 'password', 'autocomplete' => 'new-password', 'required' => true])
        @include('site.auth.partials.field', ['name' => 'password_confirmation', 'label' => 'Confirm Password', 'type' => 'password', 'autocomplete' => 'new-password', 'required' => true])
        <p class="muted" style="font-size:13px;margin:-6px 0 16px">At least 8 characters with letters and numbers. You will use the same username and password in the game.</p>

        @include('site.auth.partials.captcha')

        <label class="check"><input type="checkbox" name="terms" value="1" @checked(old('terms'))> I agree to the&nbsp;<a href="{{ route('site.terms') }}" target="_blank" rel="noopener">Terms of Service</a></label>
        @error('terms')<p class="err" style="margin:-10px 0 14px">{{ $message }}</p>@enderror
        <label class="check"><input type="checkbox" name="newsletter" value="1" @checked(old('newsletter'))> E-mail me about new events, sales and updates</label>

        <button class="cta" type="submit">Create Account</button>
        @if((int) config('genjutsu.accounts.inactive_days', 90) > 0)
            <p class="muted center small" style="margin-top:12px">Accounts nobody uses for {{ (int) round(config('genjutsu.accounts.inactive_days', 90) / 30) }} months are removed.</p>
        @endif
    </form>

    <div class="form-links">
        <a href="{{ route('site.login') }}">Already have an account? Login</a>
    </div>
</section>
@endsection
