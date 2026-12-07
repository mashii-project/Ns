{{-- One form field. $name, $label, $type (text|email|password), $placeholder, $autocomplete --}}
@php($id = 'f-' . $name . (isset($suffix) ? '-' . $suffix : ''))
<div class="field">
    <label for="{{ $id }}">{{ $label }}</label>
    <div class="input-wrap">
        <input id="{{ $id }}" name="{{ $name }}" type="{{ $type ?? 'text' }}" placeholder="{{ $placeholder ?? $label }}"
               @if (($type ?? 'text') !== 'password') value="{{ old($name, $value ?? '') }}" @endif
               autocomplete="{{ $autocomplete ?? 'off' }}" @if (!empty($required)) required @endif
               @if (!empty($maxlength)) maxlength="{{ $maxlength }}" @endif
               @error($name) aria-invalid="true" aria-describedby="{{ $id }}-err" @enderror>
        @if (($type ?? 'text') === 'password')
            <button class="toggle-pw" type="button" data-toggle-pw="{{ $id }}" aria-label="Show password">
                <svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/></svg>
            </button>
        @endif
    </div>
    @error($name)<p class="err" id="{{ $id }}-err">{{ $message }}</p>@enderror
</div>
