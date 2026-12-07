<svg class="mark" viewBox="0 0 32 32" fill="none" aria-hidden="true">
    <defs>
        <linearGradient id="gm-{{ $markId ?? 'a' }}" x1="4" y1="4" x2="28" y2="28" gradientUnits="userSpaceOnUse">
            <stop offset="0" stop-color="#8b5cf6"/>
            <stop offset=".55" stop-color="#b55cf6"/>
            <stop offset="1" stop-color="#f0324e"/>
        </linearGradient>
    </defs>
    <circle cx="16" cy="16" r="14" stroke="url(#gm-{{ $markId ?? 'a' }})" stroke-width="1.6" opacity=".55"/>
    <circle cx="16" cy="16" r="9.5" stroke="url(#gm-{{ $markId ?? 'a' }})" stroke-width="1.6" opacity=".8"/>
    <circle cx="16" cy="16" r="4.6" fill="url(#gm-{{ $markId ?? 'a' }})"/>
    <path d="M5 27 L27 5" stroke="#07060b" stroke-width="3.2" stroke-linecap="round"/>
    <path d="M6.2 25.8 L25.8 6.2" stroke="#f0324e" stroke-width="1.2" stroke-linecap="round"/>
</svg>
