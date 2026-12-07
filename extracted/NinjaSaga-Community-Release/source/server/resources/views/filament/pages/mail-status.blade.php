<x-filament-panels::page>
    @php
        $color = ['working' => 'success', 'waiting' => 'gray', 'problems' => 'warning', 'resting' => 'danger', 'off' => 'gray', 'unset' => 'gray'];
        $word = ['working' => 'Working', 'waiting' => 'Not used yet', 'problems' => 'Problems', 'resting' => 'Resting', 'off' => 'Off', 'unset' => 'Keys missing'];
        $status = ['sending' => 'info', 'paused' => 'warning', 'sent' => 'success', 'cancelled' => 'gray'];
        $cell = 'padding:7px 9px;vertical-align:top';
        $tz = config('genjutsu.game_timezone');
    @endphp

    <div wire:poll.15s style="display:grid;gap:1rem">
        <x-filament::section>
            <x-slot name="heading">Providers</x-slot>
            <x-slot name="description">
                @if($default === 'providers')
                    Mail goes through the providers that are on, in this order. Keys and limits: Site Settings, Email.
                @else
                    No provider is on: mail goes through the "{{ $default }}" mailer of the server settings. Turn providers on in Site Settings, Email.
                @endif
            </x-slot>
            <div style="overflow-x:auto">
                <table style="width:100%;border-collapse:collapse;font-size:14px">
                    <thead>
                        <tr style="text-align:left;opacity:.7">
                            <th style="{{ $cell }}">Provider</th><th style="{{ $cell }}">State</th><th style="{{ $cell }}">Today</th>
                            <th style="{{ $cell }}">Last sent</th><th style="{{ $cell }}">Last error</th><th style="{{ $cell }}"></th>
                        </tr>
                    </thead>
                    <tbody>
                        @foreach(collect($providers)->sortBy(fn ($p) => [$p['state'] === 'off' || $p['state'] === 'unset', $p['order']]) as $p)
                            <tr style="border-top:1px solid rgba(127,127,127,.2)">
                                <td style="{{ $cell }}"><b>{{ $p['label'] }}</b><br><span style="font-size:12.5px;opacity:.7">Order {{ $p['order'] }}</span></td>
                                <td style="{{ $cell }}">
                                    <x-filament::badge :color="$color[$p['state']]" style="display:inline-flex">{{ $word[$p['state']] }}</x-filament::badge>
                                    @if($p['state'] === 'resting' && $p['until'])<div style="font-size:12.5px;opacity:.75;margin-top:3px">until {{ $p['until']->format('H:i') }}</div>@endif
                                </td>
                                <td style="{{ $cell }};white-space:nowrap">{{ $p['sent'] }} sent{{ $p['limit'] > 0 ? ' of ' . $p['limit'] : '' }}<br><span style="font-size:12.5px;opacity:.75">{{ $p['failed'] }} failed</span></td>
                                <td style="{{ $cell }};white-space:nowrap">{{ $p['lastOk'] ? $p['lastOk']->diffForHumans() : 'never' }}</td>
                                <td style="{{ $cell }};max-width:340px">
                                    @if($p['error'])
                                        <span style="font-size:12.5px">{{ $p['error'] }}</span><br><span style="font-size:12px;opacity:.65">{{ $p['lastError']?->diffForHumans() }}</span>
                                    @else
                                        <span style="opacity:.6">none</span>
                                    @endif
                                </td>
                                <td style="{{ $cell }};white-space:nowrap;text-align:right">
                                    @if(!in_array($p['state'], ['off', 'unset'], true))
                                        <x-filament::button size="xs" color="gray" wire:click="checkProvider('{{ $p['name'] }}')" wire:loading.attr="disabled">Check keys</x-filament::button>
                                        <x-filament::button size="xs" color="gray" wire:click="testProvider('{{ $p['name'] }}')" wire:loading.attr="disabled">Send test</x-filament::button>
                                        @if($p['state'] === 'resting')
                                            <x-filament::button size="xs" color="warning" wire:click="wakeProvider('{{ $p['name'] }}')">Try again now</x-filament::button>
                                        @endif
                                    @endif
                                </td>
                            </tr>
                        @endforeach
                    </tbody>
                </table>
            </div>
        </x-filament::section>

        <x-filament::section collapsible collapsed>
            <x-slot name="heading">Bounce and spam reports</x-slot>
            <x-slot name="description">Paste these addresses in the providers' webhook settings. Addresses that bounce or report spam then stop getting news e-mails.</x-slot>
            <div style="display:grid;gap:10px">
                @foreach($webhooks as $w)
                    <div>
                        <b style="font-size:14px">{{ $w['label'] }}</b>
                        <code style="display:block;margin-top:4px;padding:8px 10px;border-radius:8px;border:1px solid rgba(127,127,127,.25);font-size:12.5px;word-break:break-all">{{ $w['url'] }}</code>
                    </div>
                @endforeach
                <p style="margin:0;font-size:13px;opacity:.8">Brevo: Transactional, Settings, Webhooks: hard bounce, spam, unsubscribed, blocked, invalid e-mail. Mailjet: Account settings, Event notifications: bounce, spam, unsub, blocked. Resend: Webhooks: email.bounced, email.complained. SendPulse sends account e-mails only, so it needs none.</p>
            </div>
        </x-filament::section>

        <x-filament::section>
            <x-slot name="heading">News e-mails</x-slot>
            <x-slot name="description">
                {{ $on ? 'On.' : 'Off (Site Settings, Email).' }} {{ $subscribers }} player(s) get them, {{ $bounced }} address(es) bounced.
                {{ $waiting }} post(s) wait for the daily e-mail at {{ $hour }} server time.
            </x-slot>
            @if($mailings->isEmpty())
                <p style="margin:0;opacity:.7">No news e-mail was sent yet.</p>
            @else
                <div style="overflow-x:auto">
                    <table style="width:100%;border-collapse:collapse;font-size:14px">
                        <thead>
                            <tr style="text-align:left;opacity:.7">
                                <th style="{{ $cell }}">E-mail</th><th style="{{ $cell }}">State</th><th style="{{ $cell }}">Sent</th>
                                <th style="{{ $cell }}">Started</th><th style="{{ $cell }}"></th>
                            </tr>
                        </thead>
                        <tbody>
                            @foreach($mailings as $m)
                                <tr style="border-top:1px solid rgba(127,127,127,.2)">
                                    <td style="{{ $cell }}"><b>{{ $m->subject }}</b><br><span style="font-size:12.5px;opacity:.7">{{ \App\Models\NewsMailing::KINDS[$m->kind] ?? $m->kind }}</span></td>
                                    <td style="{{ $cell }}">
                                        <x-filament::badge :color="$status[$m->status] ?? 'gray'" style="display:inline-flex">{{ ucfirst($m->status) }}</x-filament::badge>
                                        @if($m->last_error && $m->status !== 'sent')<div style="font-size:12px;opacity:.75;margin-top:3px;max-width:320px">{{ $m->last_error }}</div>@endif
                                    </td>
                                    <td style="{{ $cell }};white-space:nowrap">{{ $m->sent }} of {{ $m->recipients }}<br><span style="font-size:12.5px;opacity:.75">{{ $m->failed }} failed</span></td>
                                    <td style="{{ $cell }};white-space:nowrap">{{ $m->created_at->setTimezone($tz)->format('j M, H:i') }}<br><span style="font-size:12.5px;opacity:.75">{{ $m->finished_at ? 'done ' . $m->finished_at->setTimezone($tz)->format('H:i') : '' }}</span></td>
                                    <td style="{{ $cell }};white-space:nowrap;text-align:right">
                                        @if($m->status === 'sending')
                                            <x-filament::button size="xs" color="warning" wire:click="setMailing({{ $m->id }}, 'paused')">Pause</x-filament::button>
                                        @elseif($m->status === 'paused')
                                            <x-filament::button size="xs" color="success" wire:click="setMailing({{ $m->id }}, 'sending')">Resume</x-filament::button>
                                        @endif
                                        @if(in_array($m->status, ['sending', 'paused'], true))
                                            <x-filament::button size="xs" color="gray" wire:click="setMailing({{ $m->id }}, 'cancelled')" wire:confirm="Stop this e-mail? Players who did not get it yet will not.">Cancel</x-filament::button>
                                        @endif
                                    </td>
                                </tr>
                            @endforeach
                        </tbody>
                    </table>
                </div>
            @endif
        </x-filament::section>
    </div>
</x-filament-panels::page>
