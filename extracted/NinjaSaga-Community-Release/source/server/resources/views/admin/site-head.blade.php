{{-- Admin panel inside the website: the site's fonts and styles (AdminPanelProvider HEAD_END). --}}
<meta name="darkreader-lock">
<link rel="icon" type="image/svg+xml" href="{{ asset('img/genjutsu-mark.svg') }}">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Baloo+2:wght@600;700;800&family=Open+Sans:wght@400;600;700&family=Teko:wght@500;600&display=swap">
<link rel="stylesheet" href="{{ \App\Support\SiteAsset::url('site.css') }}">
<link rel="stylesheet" href="{{ \App\Support\SiteAsset::url('admin.css') }}">
@include('site.partials.v2-head')
