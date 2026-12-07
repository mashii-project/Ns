@extends('site.layout')

@section('title', 'Terms of Service')

@section('content')
<section class="box">
    <h1 class="box-title">Terms of Service</h1>
    <hr class="box-rule">

    <div class="prose legal">
        <p class="muted">Last updated {{ \Illuminate\Support\Carbon::parse('2026-10-04')->format('d M Y') }}</p>

        <h2>1. About Genjutsu</h2>
        <p>Genjutsu ({{ config('genjutsu.domain') }}) is a free, fan-made private server. It is not affiliated with, endorsed by or connected to Emagist, Ninja Saga, Ninja Sage or their owners. All game names and characters belong to their respective owners.</p>

        <h2>2. Your account</h2>
        <ul>
            <li>You need a verified e-mail address to play. One person may own more than one account, but each account is your responsibility.</li>
            <li>Keep your password private. Staff will never ask for it.</li>
            <li>Accounts are personal. Selling, trading or sharing accounts is not allowed and the accounts involved may be closed.</li>
        </ul>

        <h2>3. Fair play</h2>
        <p>The following lead to a temporary or permanent ban, and to removal of anything gained from them:</p>
        <ul>
            <li>Using cheats, bots, macros, modified game files or any tool that changes how the game works.</li>
            <li>Abusing bugs instead of reporting them. Reports that help us fix a bug may be rewarded.</li>
            <li>Harassment, hate speech, threats, scams or impersonating staff.</li>
            <li>Attacking or overloading the servers, or trying to access other players' accounts.</li>
        </ul>

        <h2>4. Tokens and purchases</h2>
        <ul>
            <li>Tokens are a virtual in-game currency with no cash value. They cannot be exchanged back for money or transferred outside the game.</li>
            <li>Card, wallet and crypto payments are credited automatically once the payment is confirmed. Some payment methods are only offered in some countries or from a minimum price.</li>
            <li>Purchases are final once tokens have been delivered. If tokens were not delivered, contact us through Support with your order number.</li>
            <li>Chargebacks and payment fraud lead to removal of the tokens and may lead to a ban. To stop stolen cards, card payments can be limited for new accounts.</li>
            <li>Tokens given as gifts (welcome gift, giveaways, compensation) work like bought tokens. Gifts taken through side accounts or bugs are removed.</li>
        </ul>

        <h2>5. Service</h2>
        <p>We work to keep Genjutsu online and fair, but the service is provided as it is, without guarantees. Game balance, events, items and prices may change. We may reset seasons and leaderboards, and close the server if we have to; in that case we will announce it in the news first.</p>

        <h2 id="privacy">6. Privacy</h2>
        <ul>
            <li>We store your username, e-mail address, game progress, purchase records and the IP addresses used to sign in. We use them only to run the game, protect accounts and prevent abuse.</li>
            <li>If you link Discord, we store your Discord user ID to give your rewards and server roles. Unlinking stops both; a record of rewards already given stays, so they are never paid twice.</li>
            <li>Passwords are stored as one-way hashes; nobody can read them.</li>
            <li>We do not sell your data. Licensed payment providers handle your payment details; we never see card numbers or wallet keys.</li>
            <li>You can ask for your account to be deleted through Support.</li>
        </ul>

        <h2>7. Changes</h2>
        <p>We may update these terms. Important changes are announced in the news. By continuing to play after a change you accept the new terms.</p>

        <h2>8. Contact</h2>
        <p>Questions? Use <a href="{{ route('site.support') }}">Support</a> in your player panel, or reach us on our community channels.</p>
    </div>
</section>
@endsection
