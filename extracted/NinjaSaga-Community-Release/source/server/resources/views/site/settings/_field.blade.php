{{-- Settings form field with its own error bag. $bag, $name, $label, $type, $placeholder, $autocomplete, $suffix, $inputmode, $class --}}
@php
    $id = 'f-' . $bag . '-' . $name . (isset($suffix) ? '-' . $suffix : '');
    $errs = $errors->getBag($bag);
    $type = $type ?? 'text';
@endphp
<div class="field">
    <label for="{{ $id }}">{{ $label }}</label>
    <div class="input-wrap">
        <input id="{{ $id }}" name="{{ $name }}" type="{{ $type }}" placeholder="{{ $placeholder ?? $label }}"
               @if ($type !== 'password') value="{{ $name === 'code' ? '' : old($name) }}" @endif
               autocomplete="{{ $autocomplete ?? 'off' }}" required
               @isset($inputmode) inputmode="{{ $inputmode }}" @endisset
               @isset($class) class="{{ $class }}" @endisset
               @if ($errs->has($name)) aria-invalid="true" aria-describedby="{{ $id }}-err" @endif>
        @if ($type === 'password')
            <button class="toggle-pw" type="button" data-toggle-pw="{{ $id }}" aria-label="Show password">
                <svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/></svg>
            </button>
        @endif
    </div>
    @if ($errs->has($name))<p class="err" id="{{ $id }}-err">{{ $errs->first($name) }}</p>@endif
</div>
