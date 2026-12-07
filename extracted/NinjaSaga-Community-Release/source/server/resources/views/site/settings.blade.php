@extends('site.layout')

@section('title', 'Settings')

@section('content')
<section class="box" id="account">
    <h1 class="box-title">Account Settings</h1>
    <hr class="box-rule">
    <p class="center who">Logged in as: <b>{{ $user->username }}</b></p>
    <dl class="order-dl acct-dl">
        <dt>E-mail</dt><dd>{{ $user->email }}</dd>
        <dt>Membership</dt><dd>@if($user->onEmblemTrial())Free Ninja Emblem until {{ $user->emblem_expires_at->copy()->setTimezone(config('genjutsu.game_timezone'))->format('j M Y, H:i') }} (<a href="{{ route('site.store') }}">get it for good</a>)@elseif($user->isPremium())Ninja Emblem @if($user->emblem_expires_at)until {{ $user->emblem_expires_at->copy()->setTimezone(config('genjutsu.game_timezone'))->format('j M Y') }}@endif @else Free @endif</dd>
        <dt>Tokens</dt><dd class="tnum">{{ number_format((int) $user->tokens) }}</dd>
        @include('site.partials.free-tokens', ['user' => $user, 'as' => 'dl'])
        <dt>Secure code</dt><dd>{{ $user->hasSecureCode() ? 'Set' : 'Not set' }}</dd>
        <dt>Two-step sign-in</dt><dd>@if($twoFactor)<span class="pill ok">On</span>@else<span class="pill">Off</span>@endif</dd>
        <dt>Member since</dt><dd>{{ $user->created_at?->format('d M Y') }}</dd>
    </dl>
</section>

{{-- profile photo --}}
<section class="box" id="avatar">
    <h2 class="box-title sm">Profile Photo</h2>
    <hr class="box-rule">
    @if(session('avatar_status'))<div class="alert alert-ok">{{ session('avatar_status') }}</div>@endif
    <div class="avatar-edit">
        <img class="avatar avatar-lg" src="{{ $user->avatarUrl() }}" alt="Your profile photo" width="96" height="96">
        <div>
            <form method="POST" action="{{ route('site.settings.avatar') }}" enctype="multipart/form-data" data-no-pjax>
                @csrf
                <input type="file" name="photo" accept="image/jpeg,image/png,image/webp" required aria-label="Profile photo">
                <button class="cta cta-sm" type="submit">Upload</button>
            </form>
            @error('photo')<p class="err">{{ $message }}</p>@enderror
            <p class="muted small">JPEG, PNG or WebP, up to 2 MB. It is cut to a square.</p>
            @if($user->avatar)
                <form method="POST" action="{{ route('site.settings.avatar.remove') }}" data-no-pjax data-confirm="Remove your profile photo?">@csrf<button class="btn-ghost" type="submit">Remove photo</button></form>
            @endif
        </div>
    </div>
</section>

{{-- password --}}
<section class="box" id="password">
    <h2 class="box-title sm">Change Password</h2>
    <hr class="box-rule">
    @if(session('ok_password'))<div class="alert alert-ok" role="status">{{ session('ok_password') }}</div>@endif
    <form class="form" method="POST" action="{{ route('site.settings.password') }}" novalidate>
        @csrf
        @include('site.settings._field', ['bag' => 'password', 'name' => 'current_password', 'label' => 'Current password', 'type' => 'password', 'autocomplete' => 'current-password', 'suffix' => 'pw'])
        @include('site.settings._field', ['bag' => 'password', 'name' => 'password', 'label' => 'New password', 'type' => 'password', 'autocomplete' => 'new-password', 'placeholder' => 'At least 8 characters with letters and numbers'])
        @include('site.settings._field', ['bag' => 'password', 'name' => 'password_confirmation', 'label' => 'Confirm new password', 'type' => 'password', 'autocomplete' => 'new-password'])
        <p class="muted small form-note">Changing your password also signs you out of the game and of other devices.</p>
        <button class="cta" type="submit">Change Password</button>
    </form>
</section>

{{-- e-mail --}}
<section class="box" id="email">
    <h2 class="box-title sm">Change E-mail Address</h2>
    <hr class="box-rule">
    @if(session('ok_email'))<div class="alert alert-ok" role="status">{{ session('ok_email') }}</div>@endif
    <p class="center muted">Current e-mail: <b class="ink">{{ $user->email }}</b></p>
    <form class="form" method="POST" action="{{ route('site.settings.email') }}" novalidate>
        @csrf
        @include('site.settings._field', ['bag' => 'email', 'name' => 'email', 'label' => 'New e-mail address', 'type' => 'email', 'autocomplete' => 'email'])
        @include('site.settings._field', ['bag' => 'email', 'name' => 'current_password', 'label' => 'Current password', 'type' => 'password', 'autocomplete' => 'current-password', 'suffix' => 'em'])
        <p class="muted small form-note">We send a confirmation link to the new address. Your e-mail changes when you open it.</p>
        <button class="cta" type="submit">Change E-mail</button>
    </form>
</section>

{{-- news e-mails --}}
<section class="box" id="news-mail">
    <h2 class="box-title sm">News E-mails</h2>
    <hr class="box-rule">
    @if(session('ok_newsletter'))<div class="alert alert-ok" role="status">{{ session('ok_newsletter') }}</div>@endif
    @if($user->mail_bounced_at)
        <div class="alert alert-err" role="alert">E-mails to {{ $user->email }} could not be delivered. Change your e-mail address above to get news e-mails again.</div>
    @endif
    <form class="form" method="POST" action="{{ route('site.settings.newsletter') }}" novalidate>
        @csrf
        <label class="check"><input type="checkbox" name="newsletter" value="1" @checked($user->newsletter) @disabled($user->mail_bounced_at)> E-mail me about new events, sales and updates</label>
        <p class="muted small form-note">At most one e-mail a day, unless there is big news. Account e-mails (sign-in, password) always arrive.</p>
        <button class="cta" type="submit" @disabled($user->mail_bounced_at)>Save</button>
    </form>
</section>

{{-- discord --}}
@if($discordReady)
<section class="box" id="discord">
    <h2 class="box-title sm">Discord</h2>
    <hr class="box-rule">
    @if(session('ok_discord'))<div class="alert alert-ok" role="status">{{ session('ok_discord') }}</div>@endif
    @error('discord')<div class="alert alert-err" role="alert">{{ $message }}</div>@enderror
    @if($discord)
        <p class="center">Linked to <b class="ink">{{ $discord->discord_name }}</b> on the Genjutsu Discord.</p>
        <div class="discord-actions">
            @if(filled(config('social.discord.daily_reward')))
                <form method="POST" action="{{ route('site.discord.daily') }}">@csrf<button class="cta cta-sm" type="submit" @disabled(!$discordDaily)>{{ $discordDaily ? 'Get daily reward' : 'Daily reward taken' }}</button></form>
            @endif
            <form method="POST" action="{{ route('site.discord.unlink') }}" data-confirm="Unlink Discord? The reward for linking is not given again.">@csrf<button class="btn-ghost" type="submit">Unlink</button></form>
        </div>
        <p class="center muted small">In Discord: /daily, /status, /top, /events, /support.</p>
    @else
        <p class="center">Link your account to join the Genjutsu Discord{{ filled(config('social.discord.link_reward')) ? ' and get a reward in your game mail' : '' }}{{ filled(config('social.discord.daily_reward')) ? ', then a reward every day' : '' }}.</p>
        <p class="center"><a class="cta" href="{{ route('site.discord.link') }}" data-no-pjax>Link Discord</a></p>
    @endif
</section>
@endif

{{-- secure code --}}
<section class="box" id="secure-code">
    <h2 class="box-title sm">Secure Code</h2>
    <hr class="box-rule">
    @if(session('ok_securecode'))<div class="alert alert-ok" role="status">{{ session('ok_securecode') }}</div>@endif
    <p class="center muted">Status: <b @class(['ink' => $user->hasSecureCode(), 'warn' => !$user->hasSecureCode()])>{{ $user->hasSecureCode() ? 'Set' : 'Not set' }}</b>. Once set, deleting a character in the game asks for this code instead of your password.</p>
    <form class="form" method="POST" action="{{ route('site.settings.secure-code') }}" novalidate>
        @csrf
        @include('site.settings._field', ['bag' => 'securecode', 'name' => 'current_password', 'label' => 'Account password', 'type' => 'password', 'autocomplete' => 'current-password', 'suffix' => 'sc'])
        @include('site.settings._field', ['bag' => 'securecode', 'name' => 'secure_code', 'label' => $user->hasSecureCode() ? 'New secure code' : 'Secure code', 'type' => 'password', 'autocomplete' => 'off', 'placeholder' => '4–20 letters or numbers'])
        @include('site.settings._field', ['bag' => 'securecode', 'name' => 'secure_code_confirmation', 'label' => 'Repeat secure code', 'type' => 'password', 'autocomplete' => 'off'])
        <button class="cta" type="submit">{{ $user->hasSecureCode() ? 'Change Secure Code' : 'Set Secure Code' }}</button>
    </form>
</section>

{{-- two-step sign-in --}}
<section class="box" id="sign-ins">
    <h2 class="box-title sm">Recent Sign-Ins</h2>
    <hr class="box-rule">
    @if($logins->isEmpty())
        <p class="center muted">No sign-ins yet.</p>
    @else
        <ul class="sign-ins">
            @foreach($logins as $l)
                <li>
                    <b>{{ \App\Support\AccountSecurity::browser((string) $l->agent) }}</b>
                    <span class="muted">{{ \App\Support\AccountSecurity::maskIp((string) $l->ip) }}</span>
                    <span class="muted">{{ $l->created_at->setTimezone(config('genjutsu.game_timezone'))->format('j M Y, H:i') }}</span>
                </li>
            @endforeach
        </ul>
        <p class="center muted small">Not you? Change your password above and turn on two-step sign-in.</p>
    @endif
</section>

<section class="box" id="two-factor">
    <h2 class="box-title sm">Two-Step Sign-In (Authenticator)</h2>
    <hr class="box-rule">
    @if(session('ok_twofactor'))<div class="alert alert-ok" role="status">{{ session('ok_twofactor') }}</div>@endif

    @if(session('recovery_codes'))
        <div class="recovery">
            <b>Your recovery codes</b>
            <p>Save these somewhere safe (a note, a password manager or on paper). If you lose your phone, each code lets you login once. They are shown only now.</p>
            <ul class="recovery-list">
                @foreach(session('recovery_codes') as $c)<li><code>{{ $c }}</code></li>@endforeach
            </ul>
            <button class="cta cta-sm cta-alt" type="button" data-copy="{{ implode("\n", session('recovery_codes')) }}">Copy codes</button>
        </div>
    @endif

    @if($twoFactor)
        <p class="center tf-state"><span class="pill ok">On</span> When you login on the website, you also enter a code from your authenticator app. Recovery codes left: <b>{{ $recoveryLeft }}</b>.</p>

        <form class="form tf-reset" method="POST" action="{{ route('site.settings.reset-method') }}" novalidate>
            @csrf
            <h3>Password reset</h3>
            <p class="muted small">How you can get a new password if you forget it.</p>
            <div class="tf-choices">
                @foreach(['email' => 'E-mail link', 'code' => 'Authenticator code', 'both' => 'Both (e-mail link, then a code)'] as $value => $label)
                    <label class="check"><input type="radio" name="reset_method" value="{{ $value }}" @checked(old('reset_method', $user->reset_method) === $value)> {{ $label }}</label>
                @endforeach
            </div>
            @include('site.settings._field', ['bag' => 'twofactor', 'name' => 'current_password', 'label' => 'Current password', 'type' => 'password', 'autocomplete' => 'current-password', 'suffix' => 'rm'])
            <button class="cta cta-sm cta-alt" type="submit">Save</button>
        </form>

        <div class="tf-grid">
            <form class="form tf-card" method="POST" action="{{ route('site.settings.two-factor.recovery') }}" novalidate>
                @csrf
                <h3>New recovery codes</h3>
                <p class="muted small">Creates 8 new codes. The old codes stop working.</p>
                @include('site.settings._field', ['bag' => 'twofactor', 'name' => 'current_password', 'label' => 'Current password', 'type' => 'password', 'autocomplete' => 'current-password', 'suffix' => 'rc'])
                <button class="cta cta-sm cta-alt" type="submit">Create new codes</button>
            </form>

            <form class="form tf-card" method="POST" action="{{ route('site.settings.two-factor.disable') }}" novalidate>
                @csrf
                <h3>Turn off</h3>
                <p class="muted small">Your account will only be protected by its password.</p>
                @include('site.settings._field', ['bag' => 'twofactor', 'name' => 'current_password', 'label' => 'Current password', 'type' => 'password', 'autocomplete' => 'current-password', 'suffix' => 'off'])
                @include('site.settings._field', ['bag' => 'twofactor', 'name' => 'code', 'label' => 'Code from your app (or a recovery code)', 'autocomplete' => 'one-time-code', 'placeholder' => '000000', 'inputmode' => 'numeric'])
                <button class="cta cta-sm cta-danger" type="submit">Turn off</button>
            </form>
        </div>
    @elseif($setupSecret)
        <ol class="tf-steps">
            <li>Install an authenticator app on your phone: Google Authenticator, Microsoft Authenticator, Authy or 2FAS.</li>
            <li>In the app, add an account and scan this QR code.</li>
            <li>Type the 6-digit code the app shows.</li>
        </ol>
        <div class="tf-setup">
            <img class="tf-qr" src="{{ $setupQr }}" alt="QR code for your authenticator app" width="220" height="220">
            <div class="tf-key">
                <span class="muted small">Can't scan? Enter this key by hand:</span>
                <code data-copy-text>{{ \App\Support\TwoFactor::readable($setupSecret) }}</code>
            </div>
        </div>
        <form class="form form-narrow" method="POST" action="{{ route('site.settings.two-factor.confirm') }}" novalidate>
            @csrf
            @include('site.settings._field', ['bag' => 'twofactor', 'name' => 'code', 'label' => 'Code from your app', 'autocomplete' => 'one-time-code', 'placeholder' => '000000', 'inputmode' => 'numeric', 'class' => 'otp-input'])
            <button class="cta" type="submit">Turn On</button>
        </form>
        <form method="POST" action="{{ route('site.settings.two-factor.cancel') }}" class="center">
            @csrf
            <button type="submit" class="linkish">Cancel</button>
        </form>
    @else
        <p class="center muted tf-state">Protect your account with a code from your phone in addition to your password. Even if someone learns your password, they cannot login to the website without your phone.</p>
        <form class="form form-narrow" method="POST" action="{{ route('site.settings.two-factor.start') }}" novalidate>
            @csrf
            @include('site.settings._field', ['bag' => 'twofactor', 'name' => 'current_password', 'label' => 'Current password', 'type' => 'password', 'autocomplete' => 'current-password', 'suffix' => 'on'])
            <button class="cta" type="submit">Set Up Authenticator</button>
        </form>
    @endif
</section>
@endsection
