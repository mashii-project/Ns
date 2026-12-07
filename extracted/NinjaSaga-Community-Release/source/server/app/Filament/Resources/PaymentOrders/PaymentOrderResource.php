<?php

namespace App\Filament\Resources\PaymentOrders;

use App\Filament\Concerns\StaffResource;
use App\Models\PaymentOrder;
use App\Models\TokenPackage;
use App\Models\User;
use App\Payments\CardGateway;
use App\Payments\CardMethods;
use App\Payments\Fulfillment;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\HtmlString;

class PaymentOrderResource extends Resource
{
    use StaffResource;

    protected static ?string $model = PaymentOrder::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBanknotes;

    protected static string|\UnitEnum|null $navigationGroup = 'Payments';

    protected static ?string $navigationLabel = 'Orders';

    protected static ?string $modelLabel = 'order';

    protected static ?int $navigationSort = 1;

    public static function canCreate(): bool
    {
        return false; // orders only come from the Store
    }

    public static function canEdit(\Illuminate\Database\Eloquent\Model $record): bool
    {
        return false; // changed only through the actions below
    }

    /** Paid too little, paid in an odd coin, or stuck confirming for an hour. */
    public static function needsAttention(Builder $query): Builder
    {
        return $query->where(fn (Builder $query) => $query->where('status', PaymentOrder::STATUS_PARTIAL)
            ->orWhere(fn (Builder $query) => $query->where('status', PaymentOrder::STATUS_CONFIRMING)->where('updated_at', '<', now()->subHour())));
    }

    public static function getNavigationBadge(): ?string
    {
        $waiting = self::needsAttention(PaymentOrder::query())->count();

        return $waiting > 0 ? (string) $waiting : null;
    }

    public static function getNavigationBadgeColor(): ?string
    {
        return 'warning';
    }

    public static function getNavigationBadgeTooltip(): ?string
    {
        return 'Orders that need a look';
    }

    private static function statusColor(string $status): string
    {
        return match ($status) {
            PaymentOrder::STATUS_COMPLETED => 'success',
            PaymentOrder::STATUS_PARTIAL => 'warning',
            PaymentOrder::STATUS_PENDING, PaymentOrder::STATUS_CONFIRMING => 'info',
            PaymentOrder::STATUS_CANCELLED => 'gray',
            default => 'danger',
        };
    }

    private static function providerName(?string $provider): string
    {
        return match ($provider) {
            null, '' => '-',
            'nowpayments' => 'NOWPayments',
            default => in_array($provider, CardGateway::NAMES, true) ? CardGateway::get($provider)->label() : $provider,
        };
    }

    private static function details(PaymentOrder $o): HtmlString
    {
        $callback = (array) ($o->provider_payload['callback'] ?? []);
        $rows = [
            'Order' => $o->public_id,
            'Player' => ($o->user?->username ?? '?') . ' (#' . $o->user_id . ', ' . ($o->user?->email ?? '') . ')',
            'Description' => $o->description(),
            'Package' => $o->package_name,
            'Delivers' => $o->contents(),
            'Bonus items' => $o->bonus_rewards ? implode(', ', $o->bonus_rewards) : '-',
            'Free package' => $o->monthlyPackageName() ? $o->monthlyPackageName() . '. ' . $o->monthlyPackageState() : '-',
            'Items go to' => $o->character ? $o->character->name . ' (#' . $o->character_id . ')' : 'first character',
            'Price' => $o->price(),
            'Method' => $o->methodLabel(),
            'Provider' => self::providerName($o->provider),
            'Status' => $o->statusLabel() . ($o->provider_status ? ' (provider: ' . $o->provider_status . ')' : ''),
            'Paid' => $o->actually_paid ? $o->actually_paid . ' ' . strtoupper((string) $o->pay_currency) : '-',
            'Payment id' => $o->provider_payment_id ?: '-',
            'Receiving address' => $o->isCard() ? ($o->provider_ref ?: '-') : ($o->pay_address ?: '-'),
            'Transaction' => $o->provider_txid ?: '-',
            'Payout transaction' => $callback['txid_out'] ?? '-',
            'Country' => $o->country ?: '-',
            'Staff note' => $o->staff_note ?: '-',
            'Handled by' => $o->reviewer ? $o->reviewer->username . ' at ' . $o->reviewed_at?->format('d M Y H:i') : '-',
            'Delivered' => $o->credited_at?->format('d M Y H:i') ?? '-',
            'IP' => $o->ip ?: '-',
            'Created' => $o->created_at->format('d M Y H:i'),
        ];

        $html = '<dl style="display:grid;grid-template-columns:max-content 1fr;gap:6px 18px;font-size:14px">';
        foreach ($rows as $k => $v) {
            $html .= '<dt style="opacity:.65">' . e($k) . '</dt><dd style="margin:0;word-break:break-word">' . e($v) . '</dd>';
        }

        return new HtmlString($html . '</dl>');
    }

    private static function superadmin(): bool
    {
        return auth()->user()?->hasRoleAtLeast(User::ROLE_SUPERADMIN) ?? false;
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('created_at', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with(['user:id,username,email', 'character:id,name', 'reviewer:id,username']))
            ->columns([
                Tables\Columns\TextColumn::make('public_id')->label('Order')->searchable()->copyable()->weight('bold')
                    ->description(fn (PaymentOrder $r) => $r->created_at->format('d M Y H:i')),
                Tables\Columns\TextColumn::make('user.username')->label('Player')->searchable(),
                Tables\Columns\TextColumn::make('package_name')->label('Package')->limit(30),
                Tables\Columns\TextColumn::make('price_cents')->label('Price')->sortable()
                    ->formatStateUsing(fn ($state, PaymentOrder $r) => TokenPackage::money((int) $state) . ' ' . strtoupper($r->currency)),
                Tables\Columns\TextColumn::make('method')->badge()
                    ->formatStateUsing(fn (string $state, PaymentOrder $r) => $r->methodLabel())
                    ->color(fn (string $state) => $state === PaymentOrder::METHOD_CRYPTO ? 'info' : 'primary')
                    ->description(fn (PaymentOrder $r) => self::providerName($r->provider)),
                Tables\Columns\TextColumn::make('status')->badge()
                    ->formatStateUsing(fn (string $state, PaymentOrder $r) => $r->statusLabel())
                    ->color(fn (string $state) => self::statusColor($state)),
                Tables\Columns\TextColumn::make('credited_at')->label('Delivered')->dateTime('d M Y H:i')->placeholder('-')->sortable()->toggleable(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('status')->options([
                    PaymentOrder::STATUS_PENDING => 'Waiting for payment',
                    PaymentOrder::STATUS_CONFIRMING => 'Confirming',
                    PaymentOrder::STATUS_PARTIAL => 'Partially paid',
                    PaymentOrder::STATUS_COMPLETED => 'Delivered',
                    PaymentOrder::STATUS_REJECTED => 'Rejected',
                    PaymentOrder::STATUS_EXPIRED => 'Expired',
                    PaymentOrder::STATUS_FAILED => 'Failed',
                    PaymentOrder::STATUS_REFUNDED => 'Refunded',
                    PaymentOrder::STATUS_CANCELLED => 'Cancelled by the player',
                ]),
                Tables\Filters\SelectFilter::make('method')->options([
                    PaymentOrder::METHOD_CARD => 'Card and wallets',
                    PaymentOrder::METHOD_CRYPTO => 'Crypto',
                ]),
                Tables\Filters\SelectFilter::make('provider')->options(
                    ['nowpayments' => 'NOWPayments'] + collect(CardGateway::NAMES)->mapWithKeys(fn ($n) => [$n => CardGateway::get($n)->label()])->all()
                ),
                Tables\Filters\SelectFilter::make('pay_method')->label('Card method')
                    ->options(collect(CardMethods::ALL)->map(fn ($m) => $m['label'])->all()),
            ])
            ->recordActions([
                Action::make('details')
                    ->label('Details')
                    ->icon(Heroicon::OutlinedEye)
                    ->color('gray')
                    ->modalHeading(fn (PaymentOrder $r) => 'Order ' . $r->public_id)
                    ->modalContent(fn (PaymentOrder $r) => self::details($r))
                    ->modalSubmitAction(false)
                    ->modalCancelActionLabel('Close'),

                Action::make('deliver')
                    ->label('Deliver')
                    ->icon(Heroicon::OutlinedGift)
                    ->color('warning')
                    ->visible(fn (PaymentOrder $r) => in_array($r->method, [PaymentOrder::METHOD_CRYPTO, PaymentOrder::METHOD_CARD], true)
                        && $r->credited_at === null && !in_array($r->status, [PaymentOrder::STATUS_REFUNDED, PaymentOrder::STATUS_REJECTED], true)
                        && self::superadmin())
                    ->requiresConfirmation()
                    ->modalDescription('Only after checking that the money arrived (NOWPayments dashboard, or the USDC payout in your wallet for cards), for example a partial payment that was topped up.')
                    ->form([Forms\Components\TextInput::make('note')->label('Why (saved in the ledger)')->required()->maxLength(200)])
                    ->action(function (PaymentOrder $record, array $data): void {
                        $done = Fulfillment::complete($record, auth()->user(), 'manual: ' . $data['note']);
                        Notification::make()->title($done ? 'Delivered' : 'This order was already delivered')->{$done ? 'success' : 'warning'}()->send();
                    }),

                Action::make('reject')
                    ->label('Reject')
                    ->icon(Heroicon::OutlinedXCircle)
                    ->color('danger')
                    ->visible(fn (PaymentOrder $r) => in_array($r->status, [PaymentOrder::STATUS_PARTIAL, PaymentOrder::STATUS_CONFIRMING], true) && self::superadmin())
                    ->form([
                        Forms\Components\TextInput::make('reason')->label('Reason shown to the player')->required()->maxLength(300)
                            ->placeholder('e.g. The payment was refunded by the provider.'),
                    ])
                    ->action(function (PaymentOrder $record, array $data): void {
                        $done = Fulfillment::reject($record, auth()->user(), trim((string) $data['reason']));
                        Notification::make()->title($done ? 'Order rejected' : 'This order was already handled')->{$done ? 'success' : 'warning'}()->send();
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListPaymentOrders::route('/'),
        ];
    }
}
