@extends('site.layout')

@section('title', 'Resellers')

@section('content')
<section class="box">
    <h1 class="box-title">Become a Reseller</h1>
    <hr class="box-rule">

    @if(session('status') && $reseller?->status !== 'rejected')<div class="alert alert-ok">{{ session('status') }}</div>@endif

    @if($reseller && !$canApply)
        <div class="order-state {{ $reseller->isApproved() ? 'ok' : ($reseller->status === 'pending' ? 'wait' : 'bad') }}">
            <span class="dot" aria-hidden="true"></span>
            <div>
                <b>{{ $reseller->statusLabel() }}</b>
                <p>
                    @switch($reseller->status)
                        @case('approved') You are a reseller as <b>{{ $reseller->display_name }}</b>. @break
                        @case('pending') We are checking your application. You will see the answer here. @break
                        @case('rejected')
                            @if(str_starts_with((string) $reseller->staff_note, 'Decided automatically'))
                                {{ \App\Http\Controllers\Site\ResellerController::autoRejected() }}
                                @if(filled(config('genjutsu.social.discord')))<a href="{{ config('genjutsu.social.discord') }}" target="_blank" rel="noopener">Open our Discord</a>.@endif
                            @else
                                Your application was not approved this time.
                            @endif
                            You can apply again {{ $reseller->reviewed_at?->copy()->addDays((int) config('resellers.reapply_days', 30))->diffForHumans() }}.
                            @break
                        @default Your reseller account is closed.
                    @endswitch
                </p>
            </div>
        </div>
        @if($reseller->isApproved())
            <div class="center"><a class="cta" href="{{ route('site.resellers.panel') }}">Open the Reseller Panel</a></div>
        @endif
    @endif

    <div class="rs-rules">
        <h2>How it works</h2>
        <ol>
            <li>Apply below. Some applications get an answer at once, others from our staff.</li>
            <li>Buy Store packages as <b>gift cards</b> with a cart, as many as you like, by card or crypto.</li>
            <li>Your discount grows with your sales: @foreach($tiers as $from => $p){{ $loop->first ? '' : ', ' }}{{ $from === 0 ? 'from the start' : "$from sold" }} {{ $p }}% @endforeach (at most {{ $maxDiscount }}%).</li>
            <li>Sell the codes your own way and at your own price. Players find you in the Store with your contact and payment methods.</li>
            <li>The buyer redeems the code on the Redeem Code page. A card counts as sold then.</li>
        </ol>

        <h2>Rules</h2>
        <ul>
            <li>Give each code to one buyer only, and only after they paid you. Keeping a buyer's money means a ban.</li>
            <li>Never redeem your cards on your own or your other accounts. Side accounts mean a permanent ban for every account involved, and your unsold cards are taken back without a refund.</li>
            <li>Limited-time packages are not sold to resellers. Cards are not refundable.</li>
            <li>Staff check reports from buyers. Prices, discounts and these rules can change; changes are announced in the news.</li>
        </ul>
    </div>
</section>

@if($canApply)
<section class="box">
    <h2 class="box-title sm">Apply</h2>
    <hr class="box-rule">
    <form class="form form-narrow rs-apply" method="post" action="{{ route('site.resellers.apply') }}" data-no-pjax>
        @csrf
        <div class="field">
            <label for="display_name">Reseller name</label>
            <input id="display_name" name="display_name" type="text" value="{{ old('display_name') }}" maxlength="40" required>
            <p class="muted small">Buyers see this name.</p>
            @error('display_name')<p class="err">{{ $message }}</p>@enderror
        </div>
        <div class="field">
            <label for="countries">Countries you sell in</label>
            <select id="countries" name="countries[]" multiple size="8" required>
                @foreach($countries as $code => $name)
                    <option value="{{ $code }}" @selected(in_array($code, (array) old('countries', []), true))>{{ $name }}</option>
                @endforeach
            </select>
            <p class="muted small">Hold Ctrl (Cmd on Mac) to pick more than one. Up to 10.</p>
            @error('countries')<p class="err">{{ $message }}</p>@enderror
        </div>
        <div class="field">
            <label for="public_contact">How buyers contact you</label>
            <textarea id="public_contact" name="public_contact" rows="2" maxlength="500" required placeholder="e.g. WhatsApp +62 812..., Discord name, Facebook page">{{ old('public_contact') }}</textarea>
            <p class="muted small">Shown to buyers in the Store.</p>
            @error('public_contact')<p class="err">{{ $message }}</p>@enderror
        </div>
        <div class="field">
            <label for="payment_info">Payment methods</label>
            <textarea id="payment_info" name="payment_info" rows="2" maxlength="1000" required placeholder="e.g. DANA, OVO, GoPay, bank transfer">{{ old('payment_info') }}</textarea>
            <p class="muted small">Shown to buyers in the Store.</p>
            @error('payment_info')<p class="err">{{ $message }}</p>@enderror
        </div>
        <div class="field">
            <label for="contact">How staff can reach you</label>
            <input id="contact" name="contact" type="text" value="{{ old('contact') }}" maxlength="500" required>
            <p class="muted small">Only staff see this.</p>
            @error('contact')<p class="err">{{ $message }}</p>@enderror
        </div>
        <div class="field">
            <label for="plan">How will you sell?</label>
            <textarea id="plan" name="plan" rows="4" maxlength="1000" required>{{ old('plan') }}</textarea>
            <p class="muted small">Your community or shop and how many cards you expect to sell.</p>
            @error('plan')<p class="err">{{ $message }}</p>@enderror
        </div>
        <div class="field">
            <label for="about">About you (public, optional)</label>
            <textarea id="about" name="about" rows="2" maxlength="500">{{ old('about') }}</textarea>
        </div>
        <label class="check">
            <input type="checkbox" name="rules" value="1" @checked(old('rules'))>
            <span>I have read the reseller rules above and accept them.</span>
        </label>
        @error('rules')<p class="err">{{ $message }}</p>@enderror
        <button class="cta" type="submit">Send application</button>
    </form>
</section>
@endif
@endsection
