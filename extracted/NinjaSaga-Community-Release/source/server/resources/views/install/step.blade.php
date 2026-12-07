@extends('install.layout')

@section('title', $steps[$step])

@php
    $keys = array_keys($steps);
    $at = array_search($step, $keys, true);
    $prev = $at > 0 ? $keys[$at - 1] : null;
    $v = fn (string $k, $d = '') => $values[$k] ?? $d;
@endphp

@section('content')
<ol class="install-steps" aria-label="Steps">
    @foreach ($steps as $key => $title)
        <li class="{{ $key === $step ? 'is-on' : (isset($data[$key]) ? 'is-done' : '') }}">{{ $loop->iteration }}. {{ $title }}</li>
    @endforeach
</ol>

<div class="install-card">
    <h1>{{ $steps[$step] }}</h1>

    @if ($step === 'review')
        <p class="lead">Check the answers, then install. Keys and passwords are not shown.</p>
        @php
            $site = $data['site'];
            $db = $data['database'];
            $mail = $data['mail'] ?? [];
            $pay = $data['payments'] ?? [];
        @endphp
        <dl class="summary">
            <dt>Website</dt><dd>{{ $site['name'] }}, {{ $site['url'] }}</dd>
            <dt>Admin panel</dt><dd>{{ $site['url'] }}/{{ $site['admin_path'] }}</dd>
            <dt>Cloudflare</dt><dd>{{ $site['cloudflare'] ? 'Yes: only its addresses are trusted' : 'No' }}</dd>
            <dt>Season 1</dt><dd>Starts {{ \Carbon\CarbonImmutable::parse($site['season_start'] ?? 'today')->format('j F Y') }} (clans, crews, Arena, Hunting)</dd>
            <dt>Databases</dt><dd>{{ $db['site_db'] }} and {{ $db['game_db'] }} on {{ $db['host'] }}:{{ $db['port'] }}</dd>
            <dt>Redis</dt><dd>{{ $db['redis'] ? $db['redis']['host'] . ':' . $db['redis']['port'] : 'No (files and the database instead)' }}</dd>
            <dt>Super-admin</dt><dd>{{ $data['admin']['username'] }} ({{ $data['admin']['email'] }})</dd>
            <dt>Arena server calls</dt><dd>{{ $data['services']['api_url'] }}</dd>
            <dt>Mail</dt><dd>{{ collect(['brevo' => 'Brevo', 'mailjet' => 'Mailjet', 'resend' => 'Resend'])->filter(fn ($n, $k) => !empty($mail[$k . '_key']))->implode(', ') ?: 'Later, in Site Settings' }}</dd>
            <dt>Payments</dt><dd>{{ collect(['nowpayments_key' => 'NOWPayments', 'card_wallet' => 'Card gateways'])->filter(fn ($n, $k) => !empty($pay[$k]))->implode(', ') ?: 'Later, in Site Settings' }}</dd>
            <dt>Captcha</dt><dd>{{ ['turnstile' => 'Cloudflare Turnstile', 'recaptcha' => 'Google reCAPTCHA', 'none' => 'None'][$data['security']['captcha_provider']] }}</dd>
        </dl>
        <form class="form" method="POST" action="{{ route('install.run') }}">
            @csrf
            <button class="cta" type="submit">Install Genjutsu</button>
        </form>
        <p class="note" style="margin-top:12px">This writes .env, creates the tables and the admin account. It can take a minute.</p>
    @else
        <form class="form" method="POST" action="{{ route('install.save', $step) }}" novalidate>
            @csrf
            @switch($step)
                @case('check')
                    <p class="lead">What this server has. Red rows must be fixed; yellow ones are advice.</p>
                    @error('check')<div class="alert alert-err" role="alert">{{ $message }}</div>@enderror
                    <ul class="checks">
                        @foreach ($checks as $c)
                            <li class="{{ $c['ok'] ? 'ok' : ($c['blocking'] ? 'bad' : 'warn') }}">
                                <span class="mark" aria-hidden="true">{{ $c['ok'] ? '✓' : ($c['blocking'] ? '✕' : '!') }}</span>
                                <span>{{ $c['name'] }}<small>{{ $c['detail'] }}</small></span>
                            </li>
                        @endforeach
                    </ul>
                    @break

                @case('site')
                    <p class="lead">The address players open and where the staff panel lives.</p>
                    @include('site.auth.partials.field', ['name' => 'name', 'label' => 'Server name', 'value' => $v('name'), 'required' => true, 'maxlength' => 40])
                    @include('site.auth.partials.field', ['name' => 'url', 'label' => 'Website address', 'value' => $v('url'), 'placeholder' => 'https://genjutsu.cc', 'required' => true])
                    @include('site.auth.partials.field', ['name' => 'admin_path', 'label' => 'Admin panel path', 'value' => $v('admin_path'), 'required' => true, 'maxlength' => 40])
                    <p class="note">The panel opens at the website address followed by this path. Keep it secret.</p>
                    @include('site.auth.partials.field', ['name' => 'season_start', 'label' => 'Launch day (season 1 starts)', 'type' => 'date', 'value' => $v('season_start'), 'required' => true])
                    <label class="check"><input type="hidden" name="cloudflare" value="0"><input type="checkbox" name="cloudflare" value="1" @checked(old('cloudflare', $v('cloudflare', true)))> Behind Cloudflare (recommended: the server's address stays hidden)</label>
                    @break

                @case('database')
                    <p class="lead">One MySQL account for both databases. Empty databases are created when the account may.</p>
                    <div class="row2">
                        @include('site.auth.partials.field', ['name' => 'host', 'label' => 'MySQL host', 'value' => $v('host'), 'required' => true])
                        @include('site.auth.partials.field', ['name' => 'port', 'label' => 'Port', 'value' => $v('port'), 'required' => true])
                    </div>
                    <div class="row2">
                        @include('site.auth.partials.field', ['name' => 'username', 'label' => 'MySQL user', 'value' => $v('username'), 'required' => true, 'autocomplete' => 'off'])
                        @include('site.auth.partials.field', ['name' => 'password', 'label' => 'MySQL password', 'type' => 'password', 'autocomplete' => 'new-password'])
                    </div>
                    <div class="row2">
                        @include('site.auth.partials.field', ['name' => 'site_db', 'label' => 'Website database', 'value' => $v('site_db'), 'required' => true])
                        @include('site.auth.partials.field', ['name' => 'game_db', 'label' => 'Game database', 'value' => $v('game_db'), 'required' => true])
                    </div>
                    <label class="check"><input type="hidden" name="use_redis" value="0"><input type="checkbox" name="use_redis" value="1" @checked(old('use_redis', $v('use_redis', false)))> Use Redis for sessions, cache and queues (recommended)</label>
                    <div class="row2">
                        @include('site.auth.partials.field', ['name' => 'redis_host', 'label' => 'Redis host', 'value' => $v('redis_host')])
                        @include('site.auth.partials.field', ['name' => 'redis_port', 'label' => 'Redis port', 'value' => $v('redis_port')])
                    </div>
                    @include('site.auth.partials.field', ['name' => 'redis_password', 'label' => 'Redis password (if any)', 'type' => 'password', 'autocomplete' => 'new-password'])
                    @break

                @case('admin')
                    <p class="lead">The first super-admin. Right after its first sign-in, turn on two-step sign-in in its Settings.</p>
                    @include('site.auth.partials.field', ['name' => 'username', 'label' => 'Username', 'value' => $v('username'), 'required' => true, 'maxlength' => 20, 'autocomplete' => 'username'])
                    @include('site.auth.partials.field', ['name' => 'email', 'label' => 'E-mail', 'type' => 'email', 'value' => $v('email'), 'required' => true, 'autocomplete' => 'email'])
                    @include('site.auth.partials.field', ['name' => 'password', 'label' => 'Password (12 or more characters)', 'type' => 'password', 'required' => true, 'autocomplete' => 'new-password'])
                    @include('site.auth.partials.field', ['name' => 'password_confirmation', 'label' => 'Password again', 'type' => 'password', 'required' => true, 'autocomplete' => 'new-password'])
                    @break

                @case('services')
                    <p class="lead">How the Arena and chat server reaches this website. Players reach the Arena through the website itself.</p>
                    @include('site.auth.partials.field', ['name' => 'api_url', 'label' => 'This website, as the Arena server reaches it', 'value' => $v('api_url'), 'required' => true])
                    <p class="note">The Arena server runs on this machine: keep it a local address (http://127.0.0.1).</p>
                    @break

                @case('mail')
                    <p class="lead">Optional. Mail leaves through these providers, never through this server, so its address stays hidden. More providers in Site Settings later.</p>
                    @include('site.auth.partials.field', ['name' => 'from_address', 'label' => 'Sender address', 'type' => 'email', 'value' => $v('from_address')])
                    @include('site.auth.partials.field', ['name' => 'brevo_key', 'label' => 'Brevo API key', 'type' => 'password', 'autocomplete' => 'off'])
                    <div class="row2">
                        @include('site.auth.partials.field', ['name' => 'mailjet_key', 'label' => 'Mailjet API key', 'type' => 'password', 'autocomplete' => 'off'])
                        @include('site.auth.partials.field', ['name' => 'mailjet_secret', 'label' => 'Mailjet secret key', 'type' => 'password', 'autocomplete' => 'off'])
                    </div>
                    @include('site.auth.partials.field', ['name' => 'resend_key', 'label' => 'Resend API key', 'type' => 'password', 'autocomplete' => 'off'])
                    @break

                @case('payments')
                    <p class="lead">Optional. Token purchases with crypto (NOWPayments) and cards (PayGate.to, Card2Crypto). Also in Site Settings later.</p>
                    @include('site.auth.partials.field', ['name' => 'nowpayments_key', 'label' => 'NOWPayments API key', 'type' => 'password', 'autocomplete' => 'off'])
                    @include('site.auth.partials.field', ['name' => 'nowpayments_ipn', 'label' => 'NOWPayments IPN secret', 'type' => 'password', 'autocomplete' => 'off'])
                    @include('site.auth.partials.field', ['name' => 'card_wallet', 'label' => 'Card payments: your USDC wallet on Polygon (0x...)', 'value' => $v('card_wallet')])
                    @break

                @case('security')
                    <p class="lead">A captcha on sign-up, password reset and support stops bots.</p>
                    <div class="field">
                        <label for="f-captcha_provider">Captcha</label>
                        <select id="f-captcha_provider" name="captcha_provider">
                            @foreach (['turnstile' => 'Cloudflare Turnstile (recommended)', 'recaptcha' => 'Google reCAPTCHA', 'none' => 'None'] as $key => $label)
                                <option value="{{ $key }}" @selected(old('captcha_provider', $v('captcha_provider')) === $key)>{{ $label }}</option>
                            @endforeach
                        </select>
                    </div>
                    @include('site.auth.partials.field', ['name' => 'captcha_site_key', 'label' => 'Site key', 'value' => $v('captcha_site_key')])
                    @include('site.auth.partials.field', ['name' => 'captcha_secret', 'label' => 'Secret key', 'type' => 'password', 'autocomplete' => 'off'])
                    @break
            @endswitch

            <button class="cta" type="submit">Continue</button>
        </form>
    @endif

    <div class="install-nav">
        @if ($prev)<a href="{{ route('install.step', $prev) }}">Back</a>@else<span></span>@endif
        @if ($step === 'check')<a href="{{ route('install.step', 'check') }}">Check again</a>@endif
    </div>
</div>
@endsection
