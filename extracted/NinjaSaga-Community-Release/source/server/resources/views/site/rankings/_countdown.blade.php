{{-- Season heading with a live countdown. Expects $label and $endsAt (Carbon|null). --}}
<p class="season">{{ $label }}</p>
@if($endsAt && $endsAt->isFuture())
    @php($left = (int) now()->diffInSeconds($endsAt, true))
    <div class="countdown" data-countdown="{{ $endsAt->timestamp }}" role="timer" aria-label="Time left in the season">
        <div class="u"><b>{{ intdiv($left, 86400) }}</b><span>Days</span></div>
        <div class="u"><b>{{ sprintf('%02d', intdiv($left % 86400, 3600)) }}</b><span>Hours</span></div>
        <div class="u"><b>{{ sprintf('%02d', intdiv($left % 3600, 60)) }}</b><span>Minutes</span></div>
        <div class="u"><b>{{ sprintf('%02d', $left % 60) }}</b><span>Seconds</span></div>
    </div>
@elseif($endsAt)
    <p class="center muted season-sub">Season ended. Final standings are being saved.</p>
@endif
