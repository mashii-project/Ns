{{-- The free monthly package: which one, and how it arrives. $picker = StoreController::picker();
     $always = the ninja select always shows (the order also mails bonus items). --}}
@php
    $chars = $picker['characters'];
    $pickedKey = old('monthly_package', $picker['packages'][0]['key'] ?? '');
    $way = $chars->isEmpty() ? 'game' : old('monthly_delivery', 'game');
    $always = $always ?? false;
@endphp
<fieldset class="pkgpick" data-pkg-pick data-owned-all="{{ implode(',', $picker['ownedAll']) }}">
    <legend class="field-label">Your free package</legend>
    <div class="pkg-grid">
        @foreach($picker['packages'] as $p)
            <label class="pkg" data-pkg="{{ $p['key'] }}">
                <input type="radio" name="monthly_package" value="{{ $p['key'] }}" @checked($pickedKey === $p['key'])>
                <span class="pkg-box">
                    @if($p['featured'])<em class="pkg-tag">This month</em>@endif
                    <span class="pkg-art">
                        @if($p['art'])<img src="{{ asset('img/packages/' . $p['key'] . '.webp') }}" alt="">@endif
                    </span>
                    <b>{{ $p['name'] }}</b>
                    <span class="pkg-items" aria-hidden="true">
                        @foreach(['wpn', 'back', 'skill'] as $part)
                            @if(is_file(public_path("img/packages/{$p['key']}-$part.webp")))
                                <img src="{{ asset("img/packages/{$p['key']}-$part.webp") }}" alt="" width="34" height="34">
                            @endif
                        @endforeach
                    </span>
                    <small class="pkg-owned" hidden>Owned</small>
                </span>
            </label>
        @endforeach
    </div>
    <p class="pkg-note">Each package has an outfit, hairstyle, weapon, back item, skill and pet.</p>
    @error('monthly_package')<p class="err">{{ $message }}</p>@enderror

    <div class="pkg-ways">
        <span class="field-label">How do you want it?</span>
        <label class="pkg-way">
            <input type="radio" name="monthly_delivery" value="game" @checked($way !== 'mail')>
            <span><b>Claim it in the game</b><small>The Package button in the left menu opens it.</small></span>
        </label>
        <label @class(['pkg-way', 'is-off' => $chars->isEmpty()])>
            <input type="radio" name="monthly_delivery" value="mail" @checked($way === 'mail') @disabled($chars->isEmpty())>
            <span><b>Send it by in-game mail</b><small>{{ $chars->isEmpty() ? 'Create a ninja first.' : 'It waits in the mailbox of your ninja.' }}</small></span>
        </label>
    </div>

    @if($chars->isNotEmpty())
        <div class="field" data-pkg-to @if($always) data-always @endif @if(!$always && $way !== 'mail') hidden @endif>
            <label for="character_id">Send to</label>
            <select id="character_id" name="character_id">
                @foreach($chars as $c)
                    <option value="{{ $c->id }}" data-owned="{{ implode(',', $picker['owned'][$c->id] ?? []) }}" @selected((int) old('character_id') === $c->id)>{{ $c->name }} (Lv. {{ $c->level }})</option>
                @endforeach
            </select>
            @error('character_id')<p class="err">{{ $message }}</p>@enderror
        </div>
    @elseif($always)
        <p class="muted small">You have no ninja yet. Bonus items will go to the first ninja you create; staff can resend them from your order.</p>
    @endif
</fieldset>
