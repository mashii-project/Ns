{{-- Header banner. Drop a finished key-art image at public/img/banner.jpg (2000x680) to replace the drawn scene. --}}
@if (file_exists(public_path('img/banner.jpg')))
    <img class="banner-img" src="{{ asset('img/banner.jpg') }}" alt="Genjutsu" width="1000" height="340">
@else
<svg class="banner-svg" viewBox="0 0 1000 340" role="img" aria-label="Genjutsu" preserveAspectRatio="xMidYMid slice">
    <defs>
        <linearGradient id="bn-sky" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0" stop-color="#140a22"/>
            <stop offset=".55" stop-color="#2a1340"/>
            <stop offset="1" stop-color="#0b0710"/>
        </linearGradient>
        <radialGradient id="bn-moon" cx=".45" cy=".4" r=".6">
            <stop offset="0" stop-color="#f3c8ff"/>
            <stop offset=".45" stop-color="#c46cf0"/>
            <stop offset="1" stop-color="#7a2bb8"/>
        </radialGradient>
        <radialGradient id="bn-halo" cx=".5" cy=".5" r=".5">
            <stop offset="0" stop-color="#c46cf0" stop-opacity=".55"/>
            <stop offset="1" stop-color="#c46cf0" stop-opacity="0"/>
        </radialGradient>
        <linearGradient id="bn-mist" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0" stop-color="#5b2a86" stop-opacity="0"/>
            <stop offset="1" stop-color="#5b2a86" stop-opacity=".55"/>
        </linearGradient>
        <linearGradient id="bn-logo" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0" stop-color="#ffffff"/>
            <stop offset=".45" stop-color="#e9d6ff"/>
            <stop offset=".55" stop-color="#9d6ad8"/>
            <stop offset="1" stop-color="#e6ccff"/>
        </linearGradient>
        <filter id="bn-glow" x="-30%" y="-30%" width="160%" height="160%">
            <feGaussianBlur stdDeviation="6" result="b"/>
            <feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge>
        </filter>
        <filter id="bn-soft"><feGaussianBlur stdDeviation="3"/></filter>
        <g id="bn-lantern">
            <circle r="14" fill="#c46cf0" opacity=".35" filter="url(#bn-soft)"/>
            <rect x="-5" y="-8" width="10" height="16" rx="3" fill="#e6a6ff"/>
            <rect x="-6" y="-9" width="12" height="2" fill="#2a1340"/>
            <rect x="-6" y="7" width="12" height="2" fill="#2a1340"/>
        </g>
        <g id="bn-pagoda">
            <path d="M0 340 V250 h120 V340 Z"/>
            <path d="M-20 252 Q60 226 140 252 L120 262 H0 Z"/>
            <path d="M10 228 V200 h100 v28 Z"/>
            <path d="M-8 202 Q60 176 128 202 L110 210 H10 Z"/>
            <path d="M24 180 V156 h72 v24 Z"/>
            <path d="M8 158 Q60 134 112 158 L96 165 H24 Z"/>
            <path d="M56 136 V112 h8 v24 Z"/>
        </g>
    </defs>

    <rect width="1000" height="340" fill="url(#bn-sky)"/>
    <!-- stars -->
    <g fill="#e9d6ff" opacity=".7">
        <circle cx="90" cy="40" r="1.2"/><circle cx="210" cy="78" r="1"/><circle cx="330" cy="30" r="1.4"/>
        <circle cx="690" cy="44" r="1.1"/><circle cx="820" cy="22" r="1.3"/><circle cx="930" cy="70" r="1"/>
        <circle cx="560" cy="18" r="1"/><circle cx="150" cy="120" r=".9"/><circle cx="870" cy="130" r=".9"/>
    </g>
    <!-- moon -->
    <circle cx="500" cy="150" r="210" fill="url(#bn-halo)"/>
    <circle cx="500" cy="150" r="118" fill="url(#bn-moon)"/>
    <g fill="#7a2bb8" opacity=".35">
        <circle cx="462" cy="118" r="16"/><circle cx="540" cy="176" r="22"/><circle cx="520" cy="102" r="9"/><circle cx="470" cy="194" r="11"/>
    </g>
    <!-- illusion ripples around the moon -->
    <g fill="none" stroke="#d48cff" stroke-width="1.4" opacity=".35">
        <circle cx="500" cy="150" r="140"/><circle cx="500" cy="150" r="168" opacity=".7"/><circle cx="500" cy="150" r="200" opacity=".45"/>
    </g>
    <!-- far skyline -->
    <g fill="#1d1030" opacity=".9">
        <path d="M0 340 V270 l40-14 30 10 40-22 34 18 30-8 46 20 V340 Z"/>
        <path d="M770 340 V262 l40-16 34 14 40-20 36 16 40-10 40 18 V340 Z"/>
    </g>
    <!-- pagodas -->
    <g fill="#0e0816">
        <use href="#bn-pagoda" transform="translate(60 0)"/>
        <use href="#bn-pagoda" transform="translate(818 6) scale(.95 1)"/>
        <use href="#bn-pagoda" transform="translate(208 40) scale(.72)"/>
        <use href="#bn-pagoda" transform="translate(700 46) scale(.7)"/>
    </g>
    <!-- lanterns -->
    <g filter="url(#bn-glow)">
        <use href="#bn-lantern" transform="translate(46 262)"/>
        <use href="#bn-lantern" transform="translate(196 268)"/>
        <use href="#bn-lantern" transform="translate(806 266)"/>
        <use href="#bn-lantern" transform="translate(952 260)"/>
        <use href="#bn-lantern" transform="translate(300 286) scale(.7)"/>
        <use href="#bn-lantern" transform="translate(708 288) scale(.7)"/>
    </g>
    <!-- mist -->
    <rect y="230" width="1000" height="110" fill="url(#bn-mist)"/>

    <!-- crossed kunai behind the logo -->
    <g transform="translate(500 176)" opacity=".9">
        <g transform="rotate(-28)"><path d="M-150 0 L150 -5 L176 0 L150 5 Z" fill="#2b1844" stroke="#b47bff" stroke-width="2"/><circle cx="-160" r="9" fill="none" stroke="#b47bff" stroke-width="3"/></g>
        <g transform="rotate(28)"><path d="M-150 0 L150 -5 L176 0 L150 5 Z" fill="#2b1844" stroke="#b47bff" stroke-width="2"/><circle cx="-160" r="9" fill="none" stroke="#b47bff" stroke-width="3"/></g>
    </g>

    <!-- logo -->
    <g text-anchor="middle" font-family="'Baloo 2', 'Segoe UI', sans-serif" font-weight="800">
        <text x="500" y="212" font-size="108" letter-spacing="2" fill="#1a0b2b" stroke="#1a0b2b" stroke-width="16" stroke-linejoin="round">GENJUTSU</text>
        <text x="500" y="212" font-size="108" letter-spacing="2" fill="url(#bn-logo)" stroke="#b47bff" stroke-width="2.5" filter="url(#bn-glow)">GENJUTSU</text>
    </g>
</svg>
@endif
