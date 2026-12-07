@extends('site.layout')

@section('title', 'Redeem Code')

@section('content')
<section class="box">
    <h1 class="box-title">Redeem Code</h1>
    <hr class="box-rule">
    @if(session('status'))<div class="alert alert-ok" role="status">{{ session('status') }}</div>@endif
    @if(session('error'))<div class="alert alert-err" role="alert">{{ session('error') }}</div>@endif

    <p class="center muted box-intro">Got a gift code from an event, a giveaway or our community? Enter it here and the reward
        goes straight to your ninja's mailbox in the game. Each code works once per account.</p>

    @if($characters->isEmpty())
        <p class="center">Create your ninja in the game first, then come back to redeem your code.</p>
        <div class="center"><a class="cta" href="{{ route('site.play') }}">Play now</a></div>
    @else
        <form class="form form-mid" method="POST" action="{{ route('site.redeem.store') }}" novalidate>
            @csrf
            <div class="field">
                <label for="f-code">Gift code</label>
                <input id="f-code" name="code" type="text" maxlength="40" autocomplete="off" spellcheck="false" autocapitalize="characters"
                       value="{{ old('code') }}" placeholder="ABCD2345-EFGH6789JKMN2345" required @error('code') aria-invalid="true" @enderror>
                @error('code')<p class="err">{{ $message }}</p>@enderror
            </div>
            <div class="field">
                <label for="f-char">Send the reward to</label>
                <select id="f-char" name="char" required @error('char') aria-invalid="true" @enderror>
                    @foreach($characters as $ch)
                        <option value="{{ $ch->id }}" @selected((int) old('char', $receiver?->id) === $ch->id)>{{ $ch->name }} (Lv {{ $ch->level }})</option>
                    @endforeach
                </select>
                @error('char')<p class="err">{{ $message }}</p>@enderror
            </div>
            <p class="muted small form-note">Open the mailbox in the village to collect it. Clothing comes in your ninja's style.</p>
            <div class="center"><button class="cta" type="submit">Redeem</button></div>
        </form>
    @endif
</section>
@endsection
