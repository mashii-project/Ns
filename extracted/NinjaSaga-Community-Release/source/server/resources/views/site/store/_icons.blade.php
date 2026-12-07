{{-- Small inline icons for the store. $icon: token | free (Free Tokens) | emblem --}}
@if(($icon ?? 'token') === 'emblem')
<svg class="shop-ico" viewBox="0 0 32 32" aria-hidden="true">
    <defs><linearGradient id="em-{{ $iconId ?? 'x' }}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#ffe08a"/><stop offset="1" stop-color="#c98a1c"/></linearGradient></defs>
    <path d="M16 2 28 7v8c0 7.2-5 12.6-12 15-7-2.4-12-7.8-12-15V7z" fill="url(#em-{{ $iconId ?? 'x' }})" stroke="#6b3d07" stroke-width="1.5"/>
    <path d="M16 8.5c-3 2.4-4.6 5-4.6 7.6a4.6 4.6 0 0 0 9.2 0c0-1.5-.7-2.9-1.8-4-.1 1.5-.9 2.6-2 3 .8-2.2.4-4.5-.8-6.6Z" fill="#7a35c4"/>
</svg>
@elseif($icon === 'free')
<svg class="shop-ico" viewBox="0 0 32 32" aria-hidden="true">
    <defs><linearGradient id="ft-{{ $iconId ?? 'x' }}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#9af5c4"/><stop offset="1" stop-color="#1f9d68"/></linearGradient></defs>
    <circle cx="16" cy="16" r="13" fill="url(#ft-{{ $iconId ?? 'x' }})" stroke="#0c3a28" stroke-width="1.6"/>
    <circle cx="16" cy="16" r="9.2" fill="none" stroke="#fff" stroke-opacity=".55" stroke-width="1.2"/>
    <path d="M12.2 10.5h8.2v2.6h-5.4v2.4h4.6V18H15v4h-2.8z" fill="#fff"/>
</svg>
@else
<svg class="shop-ico" viewBox="0 0 32 32" aria-hidden="true">
    <defs><linearGradient id="tk-{{ $iconId ?? 'x' }}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#e6c2ff"/><stop offset="1" stop-color="#7a35c4"/></linearGradient></defs>
    <circle cx="16" cy="16" r="13" fill="url(#tk-{{ $iconId ?? 'x' }})" stroke="#2f1052" stroke-width="1.6"/>
    <circle cx="16" cy="16" r="9.2" fill="none" stroke="#fff" stroke-opacity=".55" stroke-width="1.2"/>
    <path d="M11 11.5h10v2.6h-3.6V22h-2.8v-7.9H11z" fill="#fff"/>
</svg>
@endif
