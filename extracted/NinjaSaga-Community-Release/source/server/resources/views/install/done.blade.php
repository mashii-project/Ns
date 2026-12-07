@extends('install.layout')

@section('title', $ok ? 'Installed' : 'Install stopped')

@php
    $site = $data['site'];
    $panel = rtrim($site['url'], '/') . '/' . $site['admin_path'];
@endphp

@section('content')
<div class="install-card">
    <h1>{{ $ok ? 'Genjutsu is installed' : 'The install stopped' }}</h1>
    <p class="lead">{{ $ok ? 'This page is shown once: copy what you need below.' : 'Nothing is locked yet. Fix the red row, then try again: finished parts are kept.' }}</p>

    <ul class="checks">
        @foreach ($log as $row)
            <li class="{{ $row['ok'] ? 'ok' : 'bad' }}">
                <span class="mark" aria-hidden="true">{{ $row['ok'] ? '✓' : '✕' }}</span>
                <span>{{ $row['step'] }}<small>{{ $row['detail'] }}</small></span>
            </li>
        @endforeach
    </ul>

    @if ($ok)
        <h2>1. Background jobs</h2>
        <p class="note">Events, seasons, rewards and mail run from the scheduler. Add this line to the crontab of the web server's user:</p>
        <pre class="snippet">* * * * * cd {{ base_path() }} && php artisan schedule:run >> /dev/null 2>&1</pre>

        <h2>2. Arena server and socket tunnel</h2>
        <p class="note">Run <code>node index.js</code> in <code>pvp-server</code> and in <code>socket-proxy</code> as services that restart on a crash or reboot (systemd). Their .env files are written; if the log says otherwise, use:</p>
        <details>
            <summary>pvp-server/.env</summary>
            <pre class="snippet">PVP_HOST=127.0.0.1
PVP_PORT=3000
API_URL={{ $data['services']['api_url'] }}
PVP_INTERNAL_SECRET={{ $secrets['PVP_INTERNAL_SECRET'] }}</pre>
        </details>

        <h2>3. Game files only for signed-in players</h2>
        <p class="note">In the nginx site configuration: the two map lines in the <code>http</code> block, the rest inside <code>location ^~ /cdn/</code>, then reload nginx. Also send the files with <code>Cache-Control: private</code> so Cloudflare never keeps a copy.</p>
        <pre class="snippet">map $cookie_gj_cdn $gj_cdn_exp { default ""; "~^(?&lt;gj_e&gt;[0-9]+)\." $gj_e; }
map $cookie_gj_cdn $gj_cdn_sig { default ""; "~^[0-9]+\.(?&lt;gj_s&gt;[A-Za-z0-9_-]+)$" $gj_s; }

secure_link $gj_cdn_sig,$gj_cdn_exp;
secure_link_md5 "$secure_link_expires {{ $secrets['CDN_PASS_SECRET'] }}";
if ($secure_link = "") { return 403; }
if ($secure_link = "0") { return 403; }
if ($http_sec_fetch_dest = "document") { return 403; }</pre>

        <h2>4. Cloudflare</h2>
        <p class="note">Add the website's A record as proxied (orange cloud). Let ports 80 and 443 in only from Cloudflare's addresses and keep SSH closed to everyone else.</p>

        <h2>5. Admin panel</h2>
        <p class="note">Sign in on the website as {{ $data['admin']['username'] }} and turn on two-step sign-in in <a href="{{ rtrim($site['url'], '/') }}/settings#two-factor">Settings</a> first. Then open the panel.</p>
        <a class="cta" href="{{ $panel }}">Open the panel</a>
    @else
        <form class="form" method="POST" action="{{ route('install.run') }}">
            @csrf
            <button class="cta" type="submit">Try again</button>
        </form>
        <div class="install-nav"><a href="{{ route('install.step', 'check') }}">Back to the answers</a><span></span></div>
    @endif
</div>
@endsection
