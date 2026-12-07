{{-- Page functions the game client calls (friend picker, store, clans...): public/js/game-bridge.js --}}
<script src="/js/game-bridge.js?v={{ @filemtime(public_path('js/game-bridge.js')) }}"
        data-friends="{{ route('site.play.friends') }}" data-requests="{{ route('site.play.requests') }}"
        data-store="{{ route('site.store', ['server' => 'classic']) }}" data-store-buy="{{ route('site.store.checkout', ['package' => 0, 'server' => 'classic']) }}"
        data-clans="{{ route('site.clans', ['server' => 'classic']) }}"
        data-invite="{{ route('site.friends') }}" data-register="{{ route('site.register') }}"
        data-discord="{{ route('site.settings') }}#discord"></script>
