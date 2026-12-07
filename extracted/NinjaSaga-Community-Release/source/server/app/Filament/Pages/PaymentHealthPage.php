<?php

namespace App\Filament\Pages;

use App\Models\PaymentHealth;
use App\Models\PaymentOrder;
use App\Models\User;
use App\Payments\CardGateway;
use App\Payments\CardMethods;
use App\Payments\CardPayments;
use App\Payments\NowPayments;
use App\Payments\PaymentUpkeep;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Facades\Cache;

/**
 * How each payment provider is doing (PayGate.to, Card2Crypto, NOWPayments) and which card
 * methods players can use right now, so staff can act before players notice. The numbers
 * come from every real call and from the check that runs every five minutes.
 */
class PaymentHealthPage extends Page
{
    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedSignal;

    protected static ?string $navigationLabel = 'Payment health';

    protected static string|\UnitEnum|null $navigationGroup = 'Payments';

    protected static ?int $navigationSort = 2;

    protected static ?string $title = 'Payment health';

    protected static ?string $slug = 'payment-health';

    protected string $view = 'filament.pages.payment-health';

    public static function canAccess(): bool
    {
        return auth()->user()?->hasRoleAtLeast(User::ROLE_ADMIN) ?? false;
    }

    protected function getHeaderActions(): array
    {
        return [
            Action::make('check')
                ->label('Check now')
                ->icon(Heroicon::OutlinedArrowPath)
                ->action(function (): void {
                    Notification::make()->title('Checked')->body(implode("\n", PaymentUpkeep::health()) ?: 'No provider is set up yet.')->success()->send();
                }),
        ];
    }

    protected function getViewData(): array
    {
        $gateways = collect(CardGateway::NAMES)->map(fn (string $n) => CardGateway::get($n));

        $providers = $gateways->map(fn (CardGateway $g, int $i) => [
            'label' => $g->label(),
            'role' => $i === 0 ? 'Cards and wallets, tried first' : 'Cards and wallets, when the first does not answer',
            'setUp' => $g->isReady(),
            'off' => !config('payments.card.enabled') ? 'Card payments are switched off.' : null,
            'health' => PaymentHealth::summary($g->name),
        ])->push([
            'label' => 'NOWPayments',
            'role' => 'Crypto',
            'setUp' => NowPayments::enabled(),
            'off' => !config('payments.nowpayments.enabled') ? 'Crypto payments are switched off.' : null,
            'health' => PaymentHealth::summary('nowpayments'),
        ])->all();

        // Each method at each gateway, from the gateways' own lists.
        $lists = $gateways->mapWithKeys(fn (CardGateway $g) => [$g->name => $g->isReady() ? $g->providers() : null]);
        $disabled = (array) config('payments.card.disabled_methods', []);
        $methods = [];
        foreach (CardMethods::ALL as $key => $m) {
            $at = [];
            foreach ($gateways as $g) {
                $list = $lists[$g->name];
                $at[$g->name] = match (true) {
                    !$g->isReady() => 'not set up',
                    $m['provider'] === null => 'own page',
                    $list === null => 'unknown',
                    !isset($list[$m['provider']]) => 'not offered',
                    default => $list[$m['provider']]['status'],
                };
            }
            $methods[] = [
                'key' => $key,
                'label' => $m['label'],
                'where' => isset($m['countries']) ? implode(', ', count($m['countries']) > 6 ? ['Europe (EEA)', 'GB'] : $m['countries']) : (isset($m['not_in']) ? 'All but ' . implode(', ', $m['not_in']) : 'Everywhere'),
                'min' => $m['min'][0] . ' ' . $m['min'][1],
                'off' => in_array($key, $disabled, true),
                'at' => $at,
            ];
        }

        $today = PaymentOrder::where('created_at', '>=', now()->startOfDay());

        return [
            'providers' => $providers,
            'gatewayNames' => $gateways->mapWithKeys(fn (CardGateway $g) => [$g->name => $g->label()])->all(),
            'methods' => $methods,
            'notice' => CardPayments::notice(),
            'paused' => (bool) config('payments.card.paused'),
            'coins' => count((array) (Cache::get('crypto-coins') ?? Cache::get('crypto-coins:last', []))),
            'today' => [
                'orders' => (clone $today)->count(),
                'delivered' => (clone $today)->where('status', PaymentOrder::STATUS_COMPLETED)->count(),
                'failed' => (clone $today)->where('status', PaymentOrder::STATUS_FAILED)->count(),
                'card' => (clone $today)->where('method', PaymentOrder::METHOD_CARD)->count(),
                'crypto' => (clone $today)->where('method', PaymentOrder::METHOD_CRYPTO)->count(),
            ],
        ];
    }
}
