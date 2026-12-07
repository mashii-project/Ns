@extends('site.layout')

@section('title', 'Support')

@section('content')
<section class="box">
    <h1 class="box-title">Support</h1>
    <hr class="box-rule">
    @if(session('status'))<div class="alert alert-ok" role="status">{{ session('status') }}</div>@endif

    <form class="form form-mid" method="POST" action="{{ route('site.support.store') }}" novalidate>
        @csrf
        {!! \App\Support\AccountSecurity::guardFields() !!}
        @error('form')<div class="alert alert-err">{{ $message }}</div>@enderror
        <div class="field">
            <label for="f-category">Category</label>
            <select id="f-category" name="category" required @error('category') aria-invalid="true" @enderror>
                <option value="">Select a category</option>
                @foreach($categories as $key => $label)
                    <option value="{{ $key }}" @selected(old('category') === $key)>{{ $label }}</option>
                @endforeach
            </select>
            @error('category')<p class="err">{{ $message }}</p>@enderror
        </div>
        <div class="field">
            <label for="f-subject">Subject</label>
            <input id="f-subject" name="subject" type="text" maxlength="120" value="{{ old('subject') }}" placeholder="Brief description of your issue" required @error('subject') aria-invalid="true" @enderror>
            @error('subject')<p class="err">{{ $message }}</p>@enderror
        </div>
        <div class="field">
            <label for="f-message">Message</label>
            <textarea id="f-message" name="message" rows="6" maxlength="5000" placeholder="Describe your issue in detail. For payments include your order number (GJ-…); for bugs tell us what you did and what happened." required @error('message') aria-invalid="true" @enderror>{{ old('message') }}</textarea>
            @error('message')<p class="err">{{ $message }}</p>@enderror
        </div>
        <p class="muted small form-note">Found a bug? A confirmed report earns up to {{ number_format(max(\App\Support\BugBounties::rewards())) }} Tokens: see the <a href="{{ route('site.bounty') }}">Bug Bounty</a>.</p>
        <p class="muted small form-note">Staff will never ask for your password or authenticator codes.</p>
        <div class="center"><button class="cta" type="submit">Submit Ticket</button></div>
    </form>
</section>

@if($tickets->isNotEmpty())
<section class="box">
    <h2 class="box-title sm">My Tickets</h2>
    <hr class="box-rule">
    <div class="tickets">
        @foreach($tickets as $t)
            <details class="ticket" id="ticket-{{ $t->id }}" @if(!$t->isClosed() && $loop->first) open @endif>
                <summary>
                    <span @class(['pill', 'wait' => $t->status === 'open', 'ok' => $t->status === 'answered'])>{{ $t->statusLabel() }}</span>
                    <span class="pill">{{ $t->categoryLabel() }}</span>
                    <b class="ticket-subj">#{{ $t->id }} · {{ $t->subject }}</b>
                    <time class="muted small" datetime="{{ $t->last_reply_at?->toAtomString() }}">{{ $t->last_reply_at?->diffForHumans() }}</time>
                </summary>
                <ol class="thread">
                    @foreach($t->messages as $m)
                        <li @class(['msg', 'staff' => $m->is_staff])>
                            <div class="msg-head"><b>{{ $m->is_staff ? 'Genjutsu Staff' : 'You' }}</b> <span class="muted small">{{ $m->created_at->format('d M Y H:i') }}</span></div>
                            <div class="msg-body">{!! nl2br(e($m->body)) !!}</div>
                        </li>
                    @endforeach
                </ol>
                @if($t->isClosed())
                    <p class="muted small center">This ticket is closed.</p>
                @else
                    @php($bag = $errors->getBag('reply' . $t->id))
                    <form class="ticket-reply" method="POST" action="{{ route('site.support.reply', $t->id) }}">
                        @csrf
                        <label for="r-{{ $t->id }}" class="sr-only">Your reply</label>
                        <textarea id="r-{{ $t->id }}" name="message" rows="3" maxlength="5000" placeholder="Write a reply…" required></textarea>
                        @if($bag->has('message'))<p class="err">{{ $bag->first('message') }}</p>@endif
                        <div class="ticket-actions">
                            <button class="cta cta-sm" type="submit">Send reply</button>
                            <button class="linkish" type="submit" formaction="{{ route('site.support.close', $t->id) }}" formnovalidate>Close ticket</button>
                        </div>
                    </form>
                @endif
            </details>
        @endforeach
    </div>
</section>
@endif
@endsection
