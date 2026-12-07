@extends('site.layout')

@section('title', 'Reseller Panel')

@php
    $currency = strtoupper(config('payments.currency'));
    $room = max(0, $limit - $heldTotal);
@endphp

@section('content')
<section class="box">
    <h1 class="box-title">Reseller Panel</h1>
    <hr class="box-rule">
    @if(session('status'))<div class="alert alert-ok">{{ session('status') }}</div>@endif

    <div class="rs-stats">
        <div><b class="tnum">{{ $discount }}%</b><span>your discount</span></div>
        <div><b class="tnum">{{ number_format((int) $reseller->sales_count) }}</b><span>cards sold</span></div>
        <div><b class="tnum">{{ $heldTotal }} / {{ $limit }}</b><span>unsold cards</span></div>
    </div>
    @if($next)
        <p class="center muted small">Sell {{ $next[0] - (int) $reseller->sales_count }} more {{ $next[0] - (int) $reseller->sales_count === 1 ? 'card' : 'cards' }} for {{ $next[1] }}% off. A card counts as sold when a player redeems it.</p>
    @endif
</section>

<section class="box" id="buy">
    <h2 class="box-title sm">Buy gift cards</h2>
    <hr class="box-rule">
    @if(!$coins && !$cards)
        <p class="muted center">Payments are not available right now. Please try again later.</p>
    @elseif($room < 1)
        <p class="muted center">You hold {{ $heldTotal }} unsold cards, your limit for now. Sell some first; the limit grows with your sales.</p>
    @else
        <form class="form rs-cart" method="post" action="{{ route('site.resellers.stock') }}" data-no-pjax data-rs-cart data-off="{{ $discount }}" data-currency="{{ $currency }}" data-room="{{ $room }}">
            @csrf
            <div class="rs-cart-grid">
                @foreach($packages as $p)
                    <label class="rs-pack">
                        <span class="rs-pack-name">{{ $p->name }}</span>
                        <span class="rs-pack-what">
                            @if($p->tokens > 0){{ number_format((int) $p->tokens) }} Tokens @endif
                            @if($p->grants_emblem) Ninja Emblem @endif
                            @if($p->hasBonusItems()) + items @endif
                        </span>
                        <span class="rs-pack-price tnum">{{ \App\Models\TokenPackage::money($p->price_cents) }} {{ $currency }}</span>
                        @if(($held[$p->id] ?? 0) > 0)<small class="muted">{{ (int) $held[$p->id] }} unsold</small>@endif
                        <span class="rs-qty">
                            <button type="button" class="rs-qty-btn" data-step="-1" aria-label="One less">-</button>
                            <input type="number" name="qty[{{ $p->id }}]" min="0" max="{{ $room }}" value="{{ (int) old("qty.$p->id", 0) }}" data-cents="{{ $p->price_cents }}" inputmode="numeric" aria-label="How many {{ $p->name }}">
                            <button type="button" class="rs-qty-btn" data-step="1" aria-label="One more">+</button>
                        </span>
                    </label>
                @endforeach
            </div>
            @error('qty')<p class="err center">{{ $message }}</p>@enderror

            <div class="rs-cart-foot">
                <div class="rs-cart-sum" data-rs-sum aria-live="polite">Your cart is empty.</div>
                <div class="rs-cart-pay">
                    <div class="field">
                        <label for="pay">Pay with</label>
                        <select id="pay" name="pay" required>
                            @if($cards)<optgroup label="Card and wallets">
                                @foreach($cards as $key => $m)<option value="card:{{ $key }}" @selected(old('pay') === "card:$key")>{{ $m['label'] }}</option>@endforeach
                            </optgroup>@endif
                            @if($coins)<optgroup label="Crypto">
                                @foreach($coins as $code => $c)<option value="crypto:{{ $code }}" @selected(old('pay') === "crypto:$code")>{{ $c['ticker'] }}{{ $c['network'] ? ' (' . $c['network'] . ')' : '' }}</option>@endforeach
                            </optgroup>@endif
                        </select>
                        @error('pay')<p class="err">{{ $message }}</p>@enderror
                    </div>
                    <div class="field">
                        <label for="discount_code">Discount code</label>
                        <input id="discount_code" name="discount_code" type="text" maxlength="40" autocomplete="off" value="{{ old('discount_code') }}" placeholder="Optional">
                        @error('discount_code')<p class="err">{{ $message }}</p>@enderror
                    </div>
                </div>
                <button class="cta" type="submit">Continue to payment</button>
                <p class="muted small">Your cards appear below as soon as the payment is confirmed. Cards are not refundable. Limited-time packages are not sold to resellers.</p>
            </div>
        </form>
    @endif

    @if($orders->isNotEmpty())
        <h3 class="rs-sub">Your orders</h3>
        <ul class="rs-orders">
            @foreach($orders as $o)
                <li><a href="{{ route('site.store.order', $o->public_id) }}">{{ $o->public_id }}</a> {{ $o->package_name }} · {{ $o->price() }} · <span @class(['pill', 'ok' => $o->isCompleted(), 'wait' => $o->isOpen(), 'bad' => !$o->isOpen() && !$o->isCompleted()])>{{ $o->statusLabel() }}</span>@include('site.store.cancel', ['order' => $o])</li>
            @endforeach
        </ul>
    @endif
</section>

<section class="box" id="cards">
    <h2 class="box-title sm">Your gift cards</h2>
    <hr class="box-rule">
    <div class="rs-tabs" role="tablist">
        <a role="tab" @class(['chip', 'is-on' => $tab === 'unused']) href="{{ route('site.resellers.panel') }}#cards">Unsold ({{ $heldTotal }})</a>
        <a role="tab" @class(['chip', 'is-on' => $tab === 'sold']) href="{{ route('site.resellers.panel', ['cards' => 'sold']) }}#cards">Sold ({{ number_format((int) $sold->sum()) }})</a>
        @if($tab === 'unused' && $heldTotal > 0)<a class="chip" href="{{ route('site.resellers.export') }}" download data-no-pjax>Download all unsold (.txt)</a>@endif
    </div>
    @if($giftCards->isEmpty())
        <p class="empty">{{ $tab === 'sold' ? 'No card has been redeemed yet.' : 'No unsold cards. Buy some above.' }}</p>
    @else
        <div class="table-wrap">
            <table class="table rs-codes">
                <thead><tr><th>Card</th><th>Code</th><th>{{ $tab === 'sold' ? 'Redeemed' : 'Bought' }}</th></tr></thead>
                <tbody>
                @foreach($giftCards as $card)
                    <tr>
                        <td>{{ $card->package?->name ?? 'Gift card' }}</td>
                        <td>
                            <span class="rs-code" data-rs-code="{{ route('site.resellers.reveal', $card->id) }}">
                                <code>••••••••-••••••••••••••••</code>
                                <button type="button" class="chip" data-rs-show>Show</button>
                                <button type="button" class="chip" data-rs-copy hidden>Copy</button>
                            </span>
                        </td>
                        <td class="muted small">{{ ($tab === 'sold' ? $card->redeemed_at : $card->created_at)?->setTimezone(config('genjutsu.game_timezone'))->format('j M Y, H:i') }}</td>
                    </tr>
                @endforeach
                </tbody>
            </table>
        </div>
        {{ $giftCards->fragment('cards')->links() }}
    @endif
    <p class="muted small">Give each code to one buyer only. A buyer redeems it on the Redeem Code page; you cannot redeem your own cards.</p>
</section>

<section class="box" id="profile">
    <h2 class="box-title sm">Your page in the Store</h2>
    <hr class="box-rule">
    <p class="muted small center">Buyers see this at the Store checkout under "Local reseller".</p>
    <form class="form form-narrow" method="post" action="{{ route('site.resellers.profile') }}" data-no-pjax>
        @csrf
        <div class="field">
            <label for="rp-name">Reseller name</label>
            <input id="rp-name" name="display_name" type="text" maxlength="40" value="{{ old('display_name', $reseller->display_name) }}" required>
            @error('display_name')<p class="err">{{ $message }}</p>@enderror
        </div>
        <div class="field">
            <label for="rp-contact">How buyers contact you</label>
            <textarea id="rp-contact" name="public_contact" rows="2" maxlength="500" required placeholder="e.g. WhatsApp +62 812..., Discord name, Facebook page">{{ old('public_contact', $reseller->public_contact) }}</textarea>
            @error('public_contact')<p class="err">{{ $message }}</p>@enderror
        </div>
        <div class="field">
            <label for="rp-pay">Payment methods</label>
            <textarea id="rp-pay" name="payment_info" rows="3" maxlength="1000" required placeholder="e.g. DANA, OVO, GoPay, bank transfer">{{ old('payment_info', $reseller->payment_info) }}</textarea>
            @error('payment_info')<p class="err">{{ $message }}</p>@enderror
        </div>
        <div class="field">
            <label for="rp-about">About you (optional)</label>
            <textarea id="rp-about" name="about" rows="2" maxlength="500">{{ old('about', $reseller->about) }}</textarea>
        </div>
        <div class="field">
            <label for="rp-countries">Countries you sell in</label>
            <select id="rp-countries" name="countries[]" multiple size="6" required>
                @foreach($countries as $code => $name)<option value="{{ $code }}" @selected(in_array($code, (array) old('countries', $reseller->countries), true))>{{ $name }}</option>@endforeach
            </select>
            @error('countries')<p class="err">{{ $message }}</p>@enderror
        </div>
        <p class="muted small">Your profile photo comes from your <a href="{{ route('site.settings') }}#avatar">Settings</a>.</p>
        <button class="cta cta-sm" type="submit">Save</button>
    </form>
</section>
@endsection
