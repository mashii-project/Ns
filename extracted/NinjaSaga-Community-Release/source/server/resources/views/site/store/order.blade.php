@extends('site.layout')

@section('title', 'Order ' . $order->public_id)

@php
    $ticker = $coin['ticker'] ?? strtoupper((string) $order->pay_currency);
    $network = $coin['network'] ?? null;
@endphp

@section('content')
<section class="box" @if($order->isOpen()) data-pay-watch="{{ route('site.store.order.status', $order->public_id) }}" data-status="{{ $order->status }}" @endif>
    <h1 class="box-title">Order {{ $order->public_id }}</h1>
    <hr class="box-rule">

    @if(session('status'))<div class="alert alert-ok">{{ session('status') }}</div>@endif
    @if($errors->has('store'))<div class="alert alert-err">{{ $errors->first('store') }}</div>@endif
    @error('coin')<div class="alert alert-err">{{ $message }}</div>@enderror

    @if($paying)
        <div class="paybox">
            <div class="paybox-head">
                <img src="{{ route('site.store.coin', $order->pay_currency) }}" alt="" width="44" height="44">
                <div class="paybox-title">
                    <b>Pay with {{ $ticker }}</b>
                    <small>{{ $network ? 'On the ' . $network . ' network' : ($coin['name'] ?? '') }}</small>
                </div>
                @if($order->expires_at)
                    <div class="paybox-timer" data-expires="{{ $order->expires_at->timestamp }}"><small>Time left</small><b class="tnum">--:--</b></div>
                @endif
            </div>

            <div class="paybox-body">
                <div class="paybox-qr"><img src="{{ $qr }}" alt="QR code of the payment address" width="176" height="176"></div>
                <dl class="paybox-dl">
                    <dt>Send exactly</dt>
                    <dd><span class="mono tnum">{{ $order->pay_amount }} {{ $ticker }}</span><button type="button" class="copy" data-copy="{{ $order->pay_amount }}">Copy</button></dd>
                    <dt>To this address</dt>
                    <dd><span class="mono break">{{ $order->pay_address }}</span><button type="button" class="copy" data-copy="{{ $order->pay_address }}">Copy</button></dd>
                    @if($order->pay_extra_id)
                        <dt>Memo / Tag</dt>
                        <dd><span class="mono">{{ $order->pay_extra_id }}</span><button type="button" class="copy" data-copy="{{ $order->pay_extra_id }}">Copy</button>
                            <small class="paybox-warn">Add this memo to your payment, or it cannot be matched to your order.</small></dd>
                    @endif
                </dl>
            </div>

            <p class="paybox-note">Send the exact amount in one payment{{ $network ? ' on the ' . $network . ' network' : '' }}. Your tokens arrive by themselves once the network confirms it. This page updates live.</p>
            <div class="paybox-live"><span class="dot" aria-hidden="true"></span> Waiting for your payment</div>
            <div class="paybox-expired" data-when-expired hidden>
                <b>The price lock has ended.</b> If you already sent the payment, keep this page open: it will still be credited. Otherwise get a new price below.
            </div>
        </div>
    @else
        <div class="order-state {{ $order->isCompleted() ? 'ok' : ($order->isOpen() ? 'wait' : 'bad') }}">
            <span class="dot" aria-hidden="true"></span>
            <div>
                <b>{{ $order->statusLabel() }}</b>
                <p>
                    @switch($order->status)
                        @case('pending') Finish the payment on the payment page. This page updates by itself once the payment arrives. @break
                        @case('confirming') Your payment was seen and is being confirmed. This usually takes a few minutes. @break
                        @case('partial') Less than the full price arrived. Contact Support with your order number and we will sort it out. @break
                        @case('completed') Delivered {{ $order->credited_at?->format('d M Y H:i') }}. Enjoy! @break
                        @case('rejected') {{ $order->staff_note ?: 'This order could not be accepted.' }} @break
                        @case('expired') The payment window closed before a payment arrived. Nothing was charged. @break
                        @case('refunded') This payment was refunded. @break
                        @case('cancelled') You cancelled this order. Nothing was charged. @break
                        @default Nothing was charged. You can start a new order from the Store.
                    @endswitch
                </p>
            </div>
        </div>
    @endif

    <dl class="order-dl">
        <dt>Package</dt><dd>{{ $order->package_name }}</dd>
        <dt>You receive</dt><dd>{{ $order->contents() }}</dd>
        @if($state = $order->monthlyPackageState())
            <dt>Free package</dt><dd>{{ $order->monthlyPackageName() }}. {{ $state }}@if($order->isCompleted() && !\App\Game\Support\MonthlyPackage::pickOfOrder($order->id)) <a href="{{ route('site.store.package') }}">Choose now</a>@endif</dd>
        @endif
        <dt>Price</dt><dd class="tnum">{{ $order->price() }}</dd>
        <dt>Method</dt><dd>{{ $order->methodLabel() }}</dd>
        <dt>Created</dt><dd>{{ $order->created_at->format('d M Y H:i') }}</dd>
    </dl>

    @if($coins)
        <form class="coin-switch" method="post" action="{{ route('site.store.order.coin', $order->public_id) }}" data-no-pjax>
            @csrf
            <label for="coin-switch">{{ $paying ? 'Pay with another coin' : 'Pay again with' }}</label>
            <select id="coin-switch" name="coin">
                @foreach($coins as $code => $c)
                    <option value="{{ $code }}" @selected($code === $order->pay_currency)>{{ $c['ticker'] }}{{ $c['network'] ? ' (' . $c['network'] . ')' : '' }}</option>
                @endforeach
            </select>
            <button class="cta cta-sm" type="submit">{{ $paying ? 'Change coin' : 'Get a new price' }}</button>
        </form>
    @endif

    <div class="center order-actions">
        @if($order->isCard() && $order->status === 'pending' && $order->invoice_url)
            <a class="cta" href="{{ $order->invoice_url }}" rel="noopener noreferrer">Continue to payment</a>
        @endif
        <a class="cta cta-sm cta-alt" href="{{ route('site.store') }}">Back to the Store</a>
        @include('site.store.cancel', ['order' => $order, 'class' => 'cta cta-sm cta-alt', 'label' => 'Cancel order'])
    </div>
</section>
@endsection
