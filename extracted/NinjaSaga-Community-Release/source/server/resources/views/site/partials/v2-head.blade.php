{{-- v2 design: its fonts and stylesheet, after site.css (layout and the admin panel head). --}}
@if(config('genjutsu.site_design') === 'v2')
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Chakra+Petch:wght@500;600;700&family=Barlow:wght@400;500;600;700&display=swap">
<link rel="stylesheet" href="{{ \App\Support\SiteAsset::url('site-v2.css') }}">
@endif
