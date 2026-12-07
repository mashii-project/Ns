@extends('site.layout')

@section('title', 'Store')

@php($anyMethod = in_array(true, $methods, true))

@section('content')
<section class="box">
    <h1 class="box-title">Store</h1>
    <hr class="box-rule">
    @include('site.partials.server-tabs')

    <div class="wallet">
        <div><span class="muted">Signed in as</span> <b>{{ $user->username }}</b></div>
        @if($server === 'classic')
            <div class="wallet-bal">@include('site.store._icons', ['icon' => 'token', 'iconId' => 'bal']) <b class="tnum">{{ number_format((int) $user->tokens) }}</b> <span class="muted">tokens</span></div>
            @include('site.partials.free-tokens', ['user' => $user, 'as' => 'wallet'])
            @if($user->onEmblemTrial())
                <div class="wallet-emblem">@include('site.store._icons', ['icon' => 'emblem', 'iconId' => 'bal']) Free Ninja Emblem until {{ $user->emblem_expires_at->copy()->setTimezone(config('genjutsu.game_timezone'))->format('j M') }}</div>
            @elseif($user->isPremium())
                <div class="wallet-emblem">@include('site.store._icons', ['icon' => 'emblem', 'iconId' => 'bal']) Ninja Emblem active</div>
            @endif
        @endif
    </div>

    @if(session('status'))<div class="alert alert-ok">{{ session('status') }}</div>@endif
    @if($errors->has('store'))<div class="alert alert-err">{{ $errors->first('store') }}</div>@endif
    @if(!$anyMethod)
        <div class="alert alert-err">The Store opens soon. Payments are not switched on yet.</div>
    @endif

    {{-- Promotions: running sale, first top-up bonus, this month's free in-game package --}}
    @if($sale || $firstBonus || $monthly)
        <div class="promos">
            @if($sale)
                <div class="promo promo-sale">
                    <b>{{ $sale['name'] }}</b>
                    <span>
                        @if($sale['discount'])<strong>{{ $sale['discount'] }}% off</strong>@endif
                        @if($sale['discount'] && $sale['bonus']) and @endif
                        @if($sale['bonus'])<strong>+{{ $sale['bonus'] }}% bonus tokens</strong>@endif
                        {{ $sale['packages'] ? 'on selected packages' : 'on every package' }}
                        @if($sale['end']) · {{ \App\Support\StoreOffers::endsText($sale['end']) }}@endif
                    </span>
                </div>
            @endif
            @if($firstBonus)
                <div class="promo promo-first">
                    <b>First top-up bonus</b>
                    <span>Your first purchase gets <strong>+{{ $firstBonus }}% tokens</strong>.@if($sale) A sale and this bonus give at most {{ \App\Support\StoreOffers::MAX_PERCENT }}% together.@endif</span>
                </div>
            @endif
            @if($monthly)
                <div class="promo promo-monthly">
                    <b>Free package of your choice</b>
                    <span>Every <strong>Ninja Emblem</strong> or <strong>{{ number_format($monthlyTokens) }}+ token</strong> purchase gives one free package: a full outfit, weapon, back item, skill and pet. Choose it at checkout and get it by <strong>in-game mail</strong> or claim it in the game.</span>
                    @if($monthlyArt)
                        <span class="promo-art" aria-hidden="true">
                            @foreach($monthlyArt as $k)<img src="{{ asset("img/packages/$k.webp") }}" alt="" height="56" loading="lazy">@endforeach
                        </span>
                    @endif
                    @if($monthlyToChoose > 0)
                        <span>You have <strong>{{ $monthlyToChoose }}</strong> free {{ $monthlyToChoose === 1 ? 'package' : 'packages' }} to choose. <a class="promo-go" href="{{ route('site.store.package') }}">Choose now</a></span>
                    @endif
                    @if($monthlyWaiting)
                        <span>Waiting in the game (Package button, left menu): <strong>{{ implode(', ', $monthlyWaiting) }}</strong></span>
                    @endif
                </div>
            @endif
        </div>
    @endif

    @if($emblems->isEmpty() && $tokens->isEmpty())
        <p class="empty">No packages are on sale right now.</p>
    @endif

    @foreach([['Ninja Emblem', $emblems, 'emblem'], ['Seasonal Pass', $passes, 'emblem'], ['Tokens', $tokens, 'token']] as [$heading, $list, $icon])
        @continue($list->isEmpty())
        <h2 class="shop-head">{{ $heading }}</h2>
        <ul class="shop-list">
            @foreach($list as $p)
                @php($q = $quotes[$p->id])
                @php($owned = $server === 'classic' && (($p->grants_emblem && $p->tokens === 0 && $user->hasLastingEmblem())
                    || (str_starts_with((string) $p->code, 'pass.plus.') && \App\Game\Pass\SeasonPass::hasPlus((int) $user->id))))
                @php($was = $q['list_price_cents'] ?? ($p->discountPercent() ? $p->compare_cents : null))
                @php($off = $was ? (int) round(100 - $q['price_cents'] / $was * 100) : 0)
                <li class="shop-row">
                    @include('site.store._icons', ['icon' => $icon, 'iconId' => 'p' . $p->id])
                    <div class="shop-main">
                        <div class="shop-name">
                            <span>{{ $p->name }}</span>
                            @if($p->badge)<em class="shop-badge">{{ $p->badge }}</em>@endif
                            @if($p->hasBonusItems())<em class="shop-badge alt">+Package</em>@endif
                            @if($p->grants_emblem && $p->tokens > 0)<span class="shop-plus">+ {{ number_format($q['tokens']) }} tokens</span>@endif
                        </div>
                        @if($q['bonus_tokens'])<p class="shop-bonus">+{{ number_format($q['bonus_tokens']) }} bonus tokens · you get {{ number_format($q['tokens']) }}</p>@endif
                        @if($p->description)<p class="shop-desc">{{ $p->description }}</p>@endif
                    </div>
                    @if($off > 0)<span class="shop-off" aria-label="{{ $off }} percent off">{{ $off }}%<small>off</small></span>@endif
                    <div class="shop-price">
                        @if($was)<s>{{ \App\Models\TokenPackage::money($was) }}</s>@endif
                        <b class="tnum">{{ \App\Models\TokenPackage::money($q['price_cents']) }}</b><small>{{ strtoupper(config('payments.currency')) }}</small>
                    </div>
                    @if($owned)
                        <span class="shop-buy is-owned">Owned</span>
                    @elseif($anyMethod)
                        <a class="shop-buy" href="{{ route('site.store.checkout', ['package' => $p, 'server' => $server]) }}">Buy</a>
                    @else
                        <span class="shop-buy is-off">Soon</span>
                    @endif
                </li>
            @endforeach
        </ul>
    @endforeach

    <div class="pay-notes">
        @if($methods['card'])<p><b>Card and wallets:</b> Visa, Mastercard, Apple Pay, Google Pay, PayPal and more, depending on your country.</p>@endif
        @if($methods['crypto'])<p><b>Crypto:</b> BTC, ETH, USDT, LTC and many more coins, paid right here on the site.</p>@endif
        @if($anyMethod)<p>Tokens arrive by themselves as soon as the payment is confirmed.</p>@endif
        @if(config('resellers.enabled'))<p><b>Local resellers:</b> pay in your own currency through an approved reseller at checkout. Want to sell? <a href="{{ route('site.resellers') }}">Become a reseller</a>.</p>@endif
    </div>
</section>



@if($orders->isNotEmpty())
<section class="box">
    <h2 class="box-title sm">Your Orders</h2>
    <hr class="box-rule">
    <div class="table-wrap">
        <table class="table">
            <thead><tr><th>Order</th><th>Package</th><th>Method</th><th class="r">Price</th><th>Status</th></tr></thead>
            <tbody>
            @foreach($orders as $o)
                <tr>
                    <td><a class="name" href="{{ route('site.store.order', $o->public_id) }}">{{ $o->public_id }}</a><br><small class="muted">{{ $o->created_at->format('d M Y H:i') }}</small></td>
                    <td>{{ $o->package_name }}@if(count($servers) > 1)<br><small class="muted">{{ config("genjutsu.servers.{$o->server}.name", $o->server) }} server</small>@endif</td>
                    <td>{{ $o->methodLabel() }}</td>
                    <td class="r">{{ $o->price() }}</td>
                    <td><span @class(['pill', 'ok' => $o->isCompleted(), 'wait' => $o->isOpen(), 'bad' => !$o->isOpen() && !$o->isCompleted()])>{{ $o->statusLabel() }}</span>@include('site.store.cancel', ['order' => $o])</td>
                </tr>
            @endforeach
            </tbody>
        </table>
    </div>
</section>
@endif
@endsection
