<x-filament-panels::page>
    @php
        $color = ['ok' => 'success', 'warn' => 'warning', 'bad' => 'danger', 'unknown' => 'gray'];
        $word = ['ok' => 'OK', 'warn' => 'Check', 'bad' => 'Problem', 'unknown' => 'Waiting'];
        $cell = 'padding:7px 9px;vertical-align:top';
    @endphp

    <div wire:poll.10s style="display:grid;gap:1rem">
        @if($paused)
            <x-filament::section>
                <x-slot name="heading">All jobs are paused</x-slot>
                <p style="margin:0">No job runs until a super-admin resumes them (button at the top). The watchdog still checks the services.</p>
            </x-filament::section>
        @endif

        <x-filament::section>
            <x-slot name="heading">Services</x-slot>
            <x-slot name="description">What the game and the website need to work. Checked every minute.</x-slot>
            <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:10px">
                @foreach($services as $s)
                    <div style="padding:10px 12px;border-radius:10px;border:1px solid rgba(127,127,127,.25)">
                        <div style="display:flex;align-items:center;justify-content:space-between;gap:8px">
                            <b style="font-size:14px">{{ $s['name'] }}</b>
                            <x-filament::badge :color="$s['ok'] === null ? 'gray' : ($s['ok'] ? 'success' : 'danger')">{{ $s['ok'] === null ? 'Not set' : ($s['ok'] ? 'OK' : 'Down') }}</x-filament::badge>
                        </div>
                        <p style="margin:6px 0 0;font-size:13px;opacity:.8">{{ $s['text'] }}</p>
                    </div>
                @endforeach
            </div>
        </x-filament::section>

        <x-filament::section>
            <x-slot name="heading">Jobs that run by themselves</x-slot>
            <x-slot name="description">A failed job is tried three times; after that it shows under Dead letters. A late job is run again by the watchdog.</x-slot>
            <div style="overflow-x:auto">
                <table style="width:100%;border-collapse:collapse;font-size:14px">
                    <thead>
                        <tr style="text-align:left;opacity:.7">
                            <th style="{{ $cell }}">Job</th><th style="{{ $cell }}">State</th><th style="{{ $cell }}">Last run</th>
                            <th style="{{ $cell }}">Next run</th><th style="{{ $cell }}">24 hours</th><th style="{{ $cell }}"></th>
                        </tr>
                    </thead>
                    <tbody>
                        @foreach($jobs as $j)
                            @php($s = $j['s'])
                            <tr style="border-top:1px solid rgba(127,127,127,.2)">
                                <td style="{{ $cell }}"><b>{{ $j['label'] }}</b><br><span style="font-size:12.5px;opacity:.7">{{ $j['what'] }}</span></td>
                                <td style="{{ $cell }}">
                                    <x-filament::badge :color="$color[$s['state']]" style="display:inline-flex">{{ $word[$s['state']] }}</x-filament::badge>
                                    @if($s['state'] !== 'ok')<div style="font-size:12.5px;opacity:.75;margin-top:3px">{{ $s['why'] }}</div>@endif
                                </td>
                                <td style="{{ $cell }};white-space:nowrap">
                                    @if($s['last'])
                                        {{ $s['last']->started_at->diffForHumans() }}<br>
                                        <span style="font-size:12.5px;opacity:.75" title="{{ $s['last']->error ?? $s['last']->output }}">{{ $s['last']->status }}{{ $s['last']->duration_ms !== null ? ', ' . $s['last']->duration_ms . ' ms' : '' }}</span>
                                    @else
                                        <span style="opacity:.6">never</span>
                                    @endif
                                </td>
                                <td style="{{ $cell }};white-space:nowrap">{{ $j['paused'] ? 'paused' : $s['next']->diffForHumans() }}</td>
                                <td style="{{ $cell }};white-space:nowrap">{{ $s['runs'] }} runs, {{ $s['errors'] }} failed<br><span style="font-size:12.5px;opacity:.75">{{ $s['avg'] !== null ? 'avg ' . $s['avg'] . ' ms' : '' }}</span></td>
                                <td style="{{ $cell }};white-space:nowrap;text-align:right">
                                    <x-filament::button size="xs" color="gray" wire:click="runJob('{{ $j['key'] }}')" wire:loading.attr="disabled">Run now</x-filament::button>
                                    @if($super && $j['key'] !== 'watchdog')
                                        <x-filament::button size="xs" :color="in_array($j['key'], (array) config('automation.paused_modules', []), true) ? 'success' : 'warning'" wire:click="togglePause('{{ $j['key'] }}')">
                                            {{ in_array($j['key'], (array) config('automation.paused_modules', []), true) ? 'Resume' : 'Pause' }}
                                        </x-filament::button>
                                    @endif
                                </td>
                            </tr>
                        @endforeach
                    </tbody>
                </table>
            </div>
        </x-filament::section>

        <x-filament::section>
            <x-slot name="heading">Dead letters</x-slot>
            <x-slot name="description">Jobs that failed three times, and services that went down. A service closes its letter by itself when it is back.</x-slot>
            @if($letters->isEmpty())
                <p style="margin:0;opacity:.75">Nothing to look at.</p>
            @else
                <div style="display:grid;gap:8px">
                    @foreach($letters as $l)
                        <div style="display:flex;flex-wrap:wrap;gap:10px;align-items:flex-start;justify-content:space-between;padding:10px 12px;border-radius:10px;border:1px solid rgba(239,68,68,.45)">
                            <div style="min-width:0;flex:1">
                                <b>{{ $labels[$l->module] ?? $l->module }}</b>
                                <span style="font-size:12.5px;opacity:.7">· since {{ $l->created_at->diffForHumans() }}, last {{ $l->updated_at->diffForHumans() }}, {{ $l->attempts }} tries</span>
                                <div style="font-size:13px;margin-top:4px;word-break:break-word">{{ $l->error }}</div>
                            </div>
                            <div style="display:flex;gap:6px">
                                <x-filament::button size="xs" color="gray" wire:click="retryLetter({{ $l->id }})">{{ str_starts_with($l->module, 'service:') ? 'Check again' : 'Run again' }}</x-filament::button>
                                <x-filament::button size="xs" color="danger" wire:click="dismissLetter({{ $l->id }})">Dismiss</x-filament::button>
                            </div>
                        </div>
                    @endforeach
                </div>
            @endif
        </x-filament::section>
    </div>
</x-filament-panels::page>
