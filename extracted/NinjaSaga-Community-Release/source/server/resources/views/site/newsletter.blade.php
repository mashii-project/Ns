@extends('site.layout')

@section('title', 'News E-mails')

@section('content')
<section class="box news-mail-box">
    <h1 class="box-title sm">News E-mails</h1>
    <hr class="box-rule">
    @if($on)
        <p class="center">News e-mails are on again for <b class="ink">{{ $account->username }}</b>.</p>
    @else
        <p class="center">You will not get news e-mails for <b class="ink">{{ $account->username }}</b> anymore.</p>
        @if($account->mail_bounced_at === null)
            <form class="center" method="POST" action="{{ route('site.newsletter.on', ['user' => $account->id, 'token' => $token]) }}">
                @csrf
                <button class="cta cta-sm cta-alt" type="submit">Turn them back on</button>
            </form>
        @else
            <p class="center muted small">E-mails to this address could not be delivered. Change your e-mail address in your settings to get them again.</p>
        @endif
    @endif
    <p class="center muted small">Account e-mails (sign-in, password, security) still arrive.</p>
</section>
@endsection
