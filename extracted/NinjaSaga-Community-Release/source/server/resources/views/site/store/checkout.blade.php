@extends('site.layout')

@section('title', 'Checkout')

@php
    $currency = strtoupper(config('payments.currency'));
    $usable = $cardRefusal ? collect() : collect($cards)->where('ok', true)->keys();
    $default = old('pay', $usable->isNotEmpty() ? 'card:' . $usable->first() : ($coins ? 'crypto' : ($offers->isNotEmpty() ? 'reseller' : '')));
    $coinCodes = array_keys($coins);
@endphp

@section('content')
<section class="box">
    <h1 class="box-title">Checkout</h1>
    <hr class="box-rule">

    <div class="order-sum">
        @include('site.store._icons', ['icon' => $package->grants_emblem ? 'emblem' : 'token', 'iconId' => 'co'])
        <div>
            <b class="order-name">{{ $package->name }}</b>
            <span class="muted">
                {{ collect([$quote['tokens'] > 0 ? number_format($quote['tokens']) . ' tokens' : null, $package->grants_emblem ? 'Ninja Emblem' : null, $package->hasBonusItems() ? 'bonus items in your in-game mail' : null, $picker ? 'a free package of your choice' : null])->filter()->join(' + ') }}
            </span>
            @if($quote['promotion'])<span class="order-promo">{{ $quote['promotion'] }}</span>@endif
            <span class="muted small">For the <b>{{ $serverInfo['name'] }}</b> server @if(filled($serverInfo['version']))({{ $serverInfo['version'] }})@endif</span>
        </div>
        <div class="order-price tnum">
            @if($quote['list_price_cents'])<s>{{ \App\Models\TokenPackage::money($quote['list_price_cents']) }}</s>@endif
            {{ \App\Models\TokenPackage::money($quote['price_cents']) }} <small>{{ $currency }}</small>
        </div>
    </div>

    @if(!$coins && !$cards && !$cardNotice && $offers->isEmpty())
        <div class="alert alert-err">Payments are not switched on yet. Please come back later.</div>
    @else
    <form class="form" method="post" action="{{ route('site.store.purchase', $package) }}" data-checkout data-no-pjax>
        @csrf
        <input type="hidden" name="server" value="{{ $server }}">

        @if($picker)
            <div data-not-for="reseller">
                @include('site.store._package_pick', ['picker' => $picker, 'always' => $package->hasBonusItems()])
            </div>
        @endif

        @if($cardNotice)<div class="pay-notice" role="status">{{ $cardNotice }}</div>@endif

        <fieldset class="paylist">
            <legend class="field-label">Payment method</legend>
            @foreach($cards as $key => $m)
                @php($off = !$m['ok'] || $cardRefusal)
                <label @class(['paym', 'is-off' => $off])>
                    <input type="radio" name="pay" value="card:{{ $key }}" @checked($default === "card:$key") @disabled($off)>
                    <span class="paym-box">
                        <img class="paym-logo" src="{{ asset("img/pay/$key.svg") }}" alt="" width="64" height="40">
                        <b>{{ $m['label'] }}</b>
                        @if(!$m['ok'])<small>From {{ \App\Models\TokenPackage::money($m['min_cents']) }} {{ $currency }}</small>@endif
                    </span>
                </label>
            @endforeach
            @if($coins)
                <label class="paym">
                    <input type="radio" name="pay" value="crypto" @checked($default === 'crypto')>
                    <span class="paym-box">
                        <span class="paym-coins" aria-hidden="true">
                            @foreach(array_slice($coinCodes, 0, 3) as $code)<img src="{{ route('site.store.coin', $code) }}" alt="" width="22" height="22">@endforeach
                        </span>
                        <b>Crypto</b>
                        <small>{{ count($coins) }} coins</small>
                    </span>
                </label>
            @endif
            @if($offers->isNotEmpty())
                <label class="paym">
                    <input type="radio" name="pay" value="reseller" @checked($default === 'reseller')>
                    <span class="paym-box">
                        <span class="paym-coins" aria-hidden="true">
                            @foreach($offers->pluck('countries')->flatten()->unique()->take(3) as $cc)<img class="flag-round" src="{{ \App\Resellers\Countries::flag($cc) }}" alt="" width="22" height="22">@endforeach
                        </span>
                        <b>Local reseller</b>
                        <small>{{ $offers->count() }} {{ $offers->count() === 1 ? 'reseller' : 'resellers' }}, pay your own way</small>
                    </span>
                </label>
            @endif
            @error('pay')<p class="err">{{ $message }}</p>@enderror
        </fieldset>
        @if($cardRefusal && $cards)<p class="pay-limit">{{ $cardRefusal }}</p>@endif

        @if($coins)
            <div class="coin-pick" data-method-panel="crypto" data-coin-pick>
                <div class="coin-tools">
                    <span class="field-label">Pay with</span>
                    <input type="search" class="coin-search" placeholder="Search {{ count($coins) }} coins" aria-label="Search coins" data-coin-search>
                </div>
                <div class="coin-grid" data-coin-grid>
                    @foreach($coins as $code => $c)
                        <label @class(['coin', 'is-more' => $loop->index >= 12 && old('coin') !== $code]) data-coin="{{ strtolower($c['ticker'] . ' ' . $c['name'] . ' ' . ($c['network'] ?? '') . ' ' . $code) }}">
                            <input type="radio" name="coin" value="{{ $code }}" @checked(old('coin', $coinCodes[0] ?? null) === $code)>
                            <span class="coin-box">
                                <img src="{{ route('site.store.coin', $code) }}" alt="" width="28" height="28" loading="lazy">
                                <b>{{ $c['ticker'] }}</b>
                                <small>{{ $c['network'] ?? $c['name'] }}</small>
                            </span>
                        </label>
                    @endforeach
                </div>
                @if(count($coins) > 12)<button type="button" class="coin-more" data-coin-more>Show all {{ count($coins) }} coins</button>@endif
                @error('coin')<p class="err">{{ $message }}</p>@enderror
            </div>
        @endif

        @if($package->hasBonusItems() && !$picker)
            <div class="field">
                <label for="character_id">Send bonus items to</label>
                @if($characters->isEmpty())
                    <p class="muted small">You have no ninja yet. Items will go to the first ninja you create; staff can resend them from your order.</p>
                @else
                    <select id="character_id" name="character_id">
                        @foreach($characters as $c)
                            <option value="{{ $c->id }}" @selected((int) old('character_id') === $c->id)>{{ $c->name }} (Lv. {{ $c->level }})</option>
                        @endforeach
                    </select>
                @endif
                @error('character_id')<p class="err">{{ $message }}</p>@enderror
            </div>
        @endif

        <div data-not-for="reseller">
            <label class="check">
                <input type="checkbox" name="agree" value="1" @checked(old('agree'))>
                <span>I have read the <a href="{{ route('site.terms') }}" target="_blank">Terms of Service</a>. Tokens have no cash value and purchases are final once delivered.</span>
            </label>
            @error('agree')<p class="err">{{ $message }}</p>@enderror

            <button class="cta" type="submit">Continue to payment</button>
            <p class="pay-safe">Card and wallet payments open on the secure page of the method you pick. Crypto is paid right here.</p>
        </div>
    </form>

    @if($offers->isNotEmpty())
        <div class="rs-offers" data-method-panel="reseller" hidden>
            <ol class="rs-steps">
                <li><b>Pick a reseller</b> and contact them.</li>
                <li><b>Pay them</b> in your currency with one of their payment methods.</li>
                <li><b>Get a gift card</b> code for the {{ $package->name }}.</li>
                <li><b>Redeem it</b> on <a href="{{ route('site.redeem') }}">Redeem Code</a>: it arrives in your ninja's mail.</li>
            </ol>
            <ul class="rs-list">
                @foreach($offers as $r)
                    <li class="rs-card">
                        <div class="rs-card-head">
                            <img class="avatar" src="{{ $r->user?->avatarUrl() }}" alt="" width="48" height="48" loading="lazy">
                            <div class="rs-card-name">
                                <b>{{ $r->display_name }}</b>
                                <span class="rs-flags">@foreach((array) $r->countries as $cc)<img class="flag" src="{{ \App\Resellers\Countries::flag($cc) }}" alt="{{ \App\Resellers\Countries::name($cc) }}" title="{{ \App\Resellers\Countries::name($cc) }}" width="18" height="13">@endforeach</span>
                            </div>
                            <div class="rs-card-tags">
                                @if($r->local)<span class="pill ok">Sells in your country</span>@endif
                                @if($r->in_stock)<span class="pill ok">Has this card now</span>@endif
                                <span class="pill">{{ number_format((int) $r->sales_count) }} sold</span>
                            </div>
                        </div>
                        @if($r->about)<p class="rs-card-about">{{ $r->about }}</p>@endif
                        <dl class="rs-card-info">
                            <dt>Contact</dt><dd>{!! nl2br(e($r->public_contact)) !!}</dd>
                            <dt>Payment methods</dt><dd>{!! nl2br(e((string) $r->payment_info)) !!}</dd>
                        </dl>
                    </li>
                @endforeach
            </ul>
            <p class="muted small rs-safe">Resellers are independent sellers approved by us. Only redeem codes on this website, never share your password, and report a reseller who does not deliver on our Discord.</p>
        </div>
    @endif
    <div class="form-links"><a href="{{ route('site.store', ['server' => $server]) }}">← Back to the Store</a></div>
    @endif
</section>
@endsection
