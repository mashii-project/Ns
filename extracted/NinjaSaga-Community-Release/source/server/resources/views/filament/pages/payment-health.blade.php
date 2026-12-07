<x-filament-panels::page>
    @php
        $stateText = ['ok' => 'Working', 'problems' => 'Problems', 'down' => 'Down', 'unknown' => 'No checks yet'];
        $stateColor = ['ok' => 'success', 'problems' => 'warning', 'down' => 'danger', 'unknown' => 'gray'];
        $methodColor = ['active' => 'success', 'own page' => 'success', 'unknown' => 'gray', 'not set up' => 'gray', 'not offered' => 'gray'];
    @endphp

    @if($notice)
        <x-filament::section>
            <x-slot name="heading">Players see this notice instead of card methods</x-slot>
            <p style="margin:0">{{ $notice }}</p>
            <p style="margin:.5rem 0 0;opacity:.7;font-size:13px">{{ $paused ? 'Card payments are paused in Site Settings → Payments.' : 'No card gateway answers right now. The notice goes away by itself when one does.' }}</p>
        </x-filament::section>
    @endif

    <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:1rem">
        @foreach($providers as $p)
            @php($h = $p['health'])
            <x-filament::section>
                <x-slot name="heading">{{ $p['label'] }}</x-slot>
                <x-slot name="description">{{ $p['role'] }}</x-slot>
                <div style="display:flex;gap:.5rem;flex-wrap:wrap;margin-bottom:.75rem">
                    @if(!$p['setUp'])
                        <x-filament::badge color="gray">Not set up</x-filament::badge>
                    @else
                        <x-filament::badge :color="$stateColor[$h['state']]">{{ $stateText[$h['state']] }}</x-filament::badge>
                    @endif
                    @if($p['off'])<x-filament::badge color="gray">{{ $p['off'] }}</x-filament::badge>@endif
                </div>
                <dl style="display:grid;grid-template-columns:max-content 1fr;gap:4px 14px;font-size:14px;margin:0">
                    <dt style="opacity:.65">Last check</dt><dd style="margin:0">{{ $h['last'] ? $h['last']->created_at->diffForHumans() . ($h['last']->ok ? ', fine' : ', failed') : 'never' }}</dd>
                    <dt style="opacity:.65">Last 24 hours</dt><dd style="margin:0">{{ $h['calls'] ? $h['rate'] . '% of ' . $h['calls'] . ' calls worked' : 'no calls' }}</dd>
                    <dt style="opacity:.65">Answer time</dt><dd style="margin:0">{{ $h['latency'] !== null ? $h['latency'] . ' ms on average' : '-' }}</dd>
                    <dt style="opacity:.65">Last error</dt><dd style="margin:0;word-break:break-word">{{ $h['error'] ? $h['error']->created_at->format('d M H:i') . ': ' . $h['error']->message : 'none' }}</dd>
                </dl>
            </x-filament::section>
        @endforeach
    </div>

    <x-filament::section>
        <x-slot name="heading">Card and wallet methods</x-slot>
        <x-slot name="description">Each method shows to players only in its countries, from its minimum price, and while a gateway lists it as active. Lists are refreshed every five minutes.</x-slot>
        <div style="overflow-x:auto">
            <table style="width:100%;border-collapse:collapse;font-size:14px">
                <thead>
                    <tr style="text-align:left;opacity:.7">
                        <th style="padding:6px 8px">Method</th><th style="padding:6px 8px">Countries</th><th style="padding:6px 8px">Minimum</th>
                        @foreach($gatewayNames as $label)<th style="padding:6px 8px">{{ $label }}</th>@endforeach
                    </tr>
                </thead>
                <tbody>
                    @foreach($methods as $m)
                        <tr style="border-top:1px solid rgba(127,127,127,.2)">
                            <td style="padding:6px 8px;white-space:nowrap">
                                <img src="{{ asset('img/pay/' . $m['key'] . '.svg') }}" alt="" width="32" height="20" style="display:inline;vertical-align:middle;margin-right:6px">
                                {{ $m['label'] }} @if($m['off'])<x-filament::badge color="gray" style="display:inline-flex">switched off</x-filament::badge>@endif
                            </td>
                            <td style="padding:6px 8px">{{ $m['where'] }}</td>
                            <td style="padding:6px 8px;white-space:nowrap">{{ $m['min'] }}</td>
                            @foreach($m['at'] as $state)
                                <td style="padding:6px 8px"><x-filament::badge :color="$methodColor[$state] ?? 'warning'" style="display:inline-flex">{{ $state }}</x-filament::badge></td>
                            @endforeach
                        </tr>
                    @endforeach
                </tbody>
            </table>
        </div>
    </x-filament::section>

    <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:1rem">
        <x-filament::section>
            <x-slot name="heading">Crypto coins</x-slot>
            <p style="margin:0">{{ $coins ? $coins . ' coins offered to players.' : 'No coin list yet (crypto switched off, or NOWPayments has not answered).' }}</p>
        </x-filament::section>
        <x-filament::section>
            <x-slot name="heading">Today</x-slot>
            <p style="margin:0">{{ $today['orders'] }} orders ({{ $today['card'] }} card, {{ $today['crypto'] }} crypto), {{ $today['delivered'] }} delivered, {{ $today['failed'] }} failed to start.</p>
        </x-filament::section>
    </div>
</x-filament-panels::page>
