{{-- Site header for every page and the admin panel: v1 (classic) or v2 (new design), config genjutsu.site_design. --}}
@include(config('genjutsu.site_design') === 'v2' ? 'site.partials.top-v2' : 'site.partials.top-v1')
