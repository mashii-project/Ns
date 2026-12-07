<!doctype html>
<html lang="en" data-theme="dark">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
    <meta name="robots" content="noindex, nofollow">
    <meta name="color-scheme" content="dark">
    <title>@yield('title') · Install Genjutsu</title>
    <link rel="icon" type="image/png" sizes="192x192" href="{{ asset('img/app/icon-192.png') }}">
    <link rel="stylesheet" href="{{ \App\Support\SiteAsset::url('site.css') }}">
    <style>
        .install { max-width: 660px; margin: 32px auto 60px; padding: 0 16px; }
        .install-logo { display: block; width: 210px; max-width: 60%; height: auto; margin: 0 auto 18px; }
        .install-steps { display: flex; flex-wrap: wrap; gap: 6px; list-style: none; padding: 0; margin: 0 0 18px; font-size: 12px; }
        .install-steps li { padding: 4px 10px; border-radius: 999px; border: 1px solid rgba(255,255,255,.12); color: var(--ink-3); }
        .install-steps li.is-done { color: var(--ink-2); border-color: rgba(95,211,141,.45); }
        .install-steps li.is-on { color: #fff; border-color: var(--accent); background: rgba(194,123,255,.18); }
        .install-card { background: rgba(20,12,32,.86); border: 1px solid rgba(255,255,255,.08); border-radius: 8px; padding: 24px; }
        .install-card h1 { font-size: 26px; line-height: 1.2; margin: 0 0 6px; }
        .install-card h2 { font-size: 18px; margin: 22px 0 8px; }
        .install-card .lead { color: var(--ink-2); margin: 0 0 18px; font-size: 14px; }
        .install-card code { font-size: 13px; background: rgba(0,0,0,.35); padding: 1px 5px; border-radius: 4px; }
        .checks { list-style: none; padding: 0; margin: 0 0 18px; }
        .checks li { display: flex; gap: 10px; padding: 8px 0; border-bottom: 1px solid rgba(255,255,255,.06); font-size: 14px; }
        .checks .mark { width: 18px; flex: none; font-weight: 700; text-align: center; }
        .checks .ok .mark { color: #5fd38d; }
        .checks .bad .mark { color: var(--red); }
        .checks .warn .mark { color: #f2c14e; }
        .checks small { display: block; color: var(--ink-3); }
        .row2 { display: grid; grid-template-columns: 1fr 1fr; gap: 0 14px; }
        @media (max-width: 560px) { .row2 { grid-template-columns: 1fr; } }
        .summary { display: grid; grid-template-columns: max-content 1fr; gap: 6px 16px; margin: 0 0 20px; font-size: 14px; }
        .summary dt { color: var(--ink-3); }
        .summary dd { margin: 0; word-break: break-word; }
        pre.snippet { white-space: pre-wrap; word-break: break-all; background: rgba(0,0,0,.4); padding: 12px; border-radius: 6px; font-size: 12px; margin: 0 0 14px; }
        .install-nav { display: flex; justify-content: space-between; align-items: center; margin-top: 16px; font-size: 14px; }
        .install-nav a { color: var(--ink-2); }
        .note { font-size: 13px; color: var(--ink-3); margin: -6px 0 16px; }
    </style>
</head>
<body>
<main class="install" id="main">
    <img class="install-logo" src="{{ asset('img/brand/loader-logo.webp') }}" alt="Genjutsu" width="640" height="462">
    @yield('content')
</main>
<script>
document.addEventListener('click', function (e) {
    var b = e.target.closest && e.target.closest('[data-toggle-pw]');
    if (!b) return;
    var i = document.getElementById(b.getAttribute('data-toggle-pw'));
    if (i) i.type = i.type === 'password' ? 'text' : 'password';
});
</script>
</body>
</html>
