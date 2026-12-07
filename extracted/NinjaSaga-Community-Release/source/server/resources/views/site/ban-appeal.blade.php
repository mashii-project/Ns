@extends('site.layout')

@section('title', 'Ban Appeal')

@section('content')
<section class="box ban-box">
    <h1 class="box-title sm">Ban Appeal</h1>
    <hr class="box-rule">
    @if(session('ok'))<div class="alert alert-ok">{{ session('ok') }}</div>@endif

    <dl class="report-stats">
        <div><dt>Length</dt><dd>{{ $ban->length() }}</dd></div>
        <div><dt>Ends</dt><dd>{{ $until ? $until[0] . ' ' . $clock['label'] : 'Never' }}@if($until)<small class="muted"> {{ $until[1] }} UTC</small>@endif</dd></div>
    </dl>
    @if($ban->reason)<p class="ban-reason">{{ $ban->reason }}</p>@endif

    @if($ban->appeal_status === null)
        <form class="ticket-reply ban-form" method="POST" action="{{ request()->fullUrl() }}">
            @csrf
            <label for="appeal-msg">Why should the ban be lifted?</label>
            <textarea id="appeal-msg" name="message" rows="5" minlength="20" maxlength="1000" required>{{ old('message') }}</textarea>
            @error('message')<p class="err">{{ $message }}</p>@enderror
            <button class="cta cta-sm" type="submit">Send appeal</button>
        </form>
    @else
        <div class="report-appeal">
            <span @class(['pill', 'wait' => $ban->appeal_status === 'open', 'ok' => $ban->appeal_status === 'accepted', 'bad' => $ban->appeal_status === 'rejected'])>Appeal {{ $ban->appeal_status }}</span>
            <p class="muted">{{ $ban->appeal }}</p>
            @if($ban->appeal_reply)<p><b>Staff:</b> {{ $ban->appeal_reply }}</p>@endif
        </div>
    @endif
</section>
@endsection
