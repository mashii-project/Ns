@if (\App\Support\Captcha::enabled())
    {{-- data-full-reload: the captcha script must load with the page, so in-site navigation does a full page load here --}}
    <div class="field" data-full-reload>
        @if (\App\Support\Captcha::provider() === 'recaptcha')
            <div class="g-recaptcha" data-sitekey="{{ \App\Support\Captcha::siteKey() }}" data-theme="dark"></div>
        @else
            <div class="cf-turnstile" data-sitekey="{{ \App\Support\Captcha::siteKey() }}" data-theme="dark"></div>
        @endif
        @error('captcha')<p class="err">{{ $message }}</p>@enderror
    </div>
    @once
        @push('scripts')
            <script src="{{ \App\Support\Captcha::scriptUrl() }}" async defer></script>
        @endpush
    @endonce
@endif
