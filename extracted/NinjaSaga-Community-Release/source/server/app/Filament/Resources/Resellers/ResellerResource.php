<?php

namespace App\Filament\Resources\Resellers;

use App\Filament\Concerns\StaffResource;
use App\Models\Reseller;
use App\Models\ResellerAudit;
use App\Models\ResellerCode;
use App\Models\User;
use App\Models\UserTrace;
use App\Resellers\Countries;
use App\Resellers\Stock;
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

class ResellerResource extends Resource
{
    use StaffResource;

    protected static ?string $model = Reseller::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBuildingStorefront;

    protected static string|\UnitEnum|null $navigationGroup = 'Resellers';

    protected static ?string $navigationLabel = 'Resellers';

    protected static ?int $navigationSort = 1;

    public static function canCreate(): bool
    {
        return false; // players apply on the website
    }

    public static function canEdit(\Illuminate\Database\Eloquent\Model $record): bool
    {
        return false;
    }

    public static function getNavigationBadge(): ?string
    {
        $n = Reseller::where('status', Reseller::PENDING)->count();

        return $n ? (string) $n : null;
    }

    public static function getNavigationBadgeTooltip(): ?string
    {
        return 'Applications waiting for review';
    }

    private static function superadmin(): bool
    {
        return auth()->user()?->hasRoleAtLeast(User::ROLE_SUPERADMIN) ?? false;
    }

    /** Accounts that redeemed this reseller's codes. @return \Illuminate\Support\Collection<int, User> */
    public static function redeemers(Reseller $r): \Illuminate\Support\Collection
    {
        $ids = ResellerCode::where('reseller_id', $r->id)->whereNotNull('redeemed_at')->distinct()->pluck('buyer_id');

        return User::whereIn('id', $ids)->get(['id', 'username', 'email', 'banned_at']);
    }

    private static function details(Reseller $r): HtmlString
    {
        $held = ResellerCode::where('reseller_id', $r->id)->where('status', ResellerCode::STOCK)->count();
        $ips = UserTrace::where('user_id', $r->user_id)->pluck('ip')->unique();
        $shared = $ips->isEmpty() ? 0 : UserTrace::whereIn('ip', $ips)->where('user_id', '!=', $r->user_id)->distinct()->count('user_id');
        $rows = [
            'Player' => ($r->user?->username ?? '?') . ' (#' . $r->user_id . ', ' . ($r->user?->email ?? '') . ')',
            'Status' => $r->statusLabel(),
            'Countries' => collect((array) $r->countries)->map(fn ($c) => Countries::name($c))->join(', '),
            'Contact (staff only)' => (string) $r->contact,
            'How they sell' => (string) $r->plan,
            'About (public)' => $r->about ?: '-',
            'Shown in the Store' => $r->listed ? 'Yes' : 'No (hidden by staff)',
            'Contact for buyers (public)' => $r->public_contact ?: '-',
            'Payment methods (public)' => $r->payment_info ?: '-',
            'Discount now' => Stock::discount($r) . '%',
            'Pre-check score' => $r->score . '/100: ' . collect((array) $r->score_notes)->map(fn ($v, $k) => "$k $v")->join('; '),
            'Unsold cards' => "$held, limit " . Stock::limit($r) . ((int) $r->stock_limit > 0 ? ' (set by staff)' : ' (automatic)'),
            'Sold' => (string) $r->sales_count,
            'Rating' => $r->rating_count ? number_format((float) $r->rating, 2) . " ({$r->rating_count})" : '-',
            'Other accounts on its networks' => (string) $shared,
            'Staff note' => $r->staff_note ?: '-',
            'Reviewed' => $r->reviewer ? $r->reviewer->username . ' at ' . $r->reviewed_at?->format('d M Y H:i') : ($r->reviewed_at?->format('d M Y H:i') ?? '-'),
        ];
        $html = '<dl style="display:grid;grid-template-columns:max-content 1fr;gap:6px 18px;font-size:14px">';
        foreach ($rows as $k => $v) {
            $html .= '<dt style="opacity:.65">' . e($k) . '</dt><dd style="margin:0;white-space:pre-wrap;word-break:break-word">' . e($v) . '</dd>';
        }
        $html .= '</dl><h4 style="margin:14px 0 6px;font-weight:700">Recent log</h4><ul style="font-size:13px;display:grid;gap:3px">';
        foreach (ResellerAudit::where('reseller_id', $r->id)->latest('id')->limit(12)->get() as $a) {
            $html .= '<li>' . e($a->created_at->format('d M H:i') . ' ' . $a->event . ' ' . json_encode($a->data)) . '</li>';
        }

        return new HtmlString($html . '</ul>');
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('created_at', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with(['user:id,username,email', 'reviewer:id,username']))
            ->columns([
                Tables\Columns\TextColumn::make('display_name')->label('Reseller')->searchable()->weight('bold')
                    ->description(fn (Reseller $r) => $r->user?->username),
                Tables\Columns\TextColumn::make('status')->badge()
                    ->formatStateUsing(fn (string $state, Reseller $r) => $r->statusLabel())
                    ->color(fn (string $state) => match ($state) { Reseller::APPROVED => 'success', Reseller::PENDING => 'warning', default => 'danger' }),
                Tables\Columns\TextColumn::make('score')->label('Score')->sortable(),
                Tables\Columns\TextColumn::make('countries')->label('Countries')->formatStateUsing(fn ($state, Reseller $r) => implode(', ', (array) $r->countries)),
                Tables\Columns\IconColumn::make('listed')->label('In Store')->boolean(),
                Tables\Columns\TextColumn::make('held')->label('Unsold')
                    ->state(fn (Reseller $r) => ResellerCode::where('reseller_id', $r->id)->where('status', ResellerCode::STOCK)->count()),
                Tables\Columns\TextColumn::make('sales_count')->label('Sold')->sortable(),
                Tables\Columns\TextColumn::make('rating')->label('Rating')->formatStateUsing(fn ($state, Reseller $r) => $r->rating_count ? number_format((float) $state, 1) . " ({$r->rating_count})" : '-'),
                Tables\Columns\TextColumn::make('created_at')->label('Applied')->dateTime('d M Y')->sortable(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('status')->options([
                    Reseller::PENDING => 'Waiting for review', Reseller::APPROVED => 'Approved', Reseller::REJECTED => 'Not approved', Reseller::BANNED => 'Banned',
                ]),
            ])
            ->recordActions([
                Action::make('details')->label('Details')->icon(Heroicon::OutlinedEye)->color('gray')
                    ->modalHeading(fn (Reseller $r) => $r->display_name)
                    ->modalContent(fn (Reseller $r) => self::details($r))
                    ->modalSubmitAction(false)->modalCancelActionLabel('Close'),

                Action::make('approve')->label('Approve')->icon(Heroicon::OutlinedCheckCircle)->color('success')
                    ->visible(fn (Reseller $r) => in_array($r->status, [Reseller::PENDING, Reseller::REJECTED], true))
                    ->requiresConfirmation()
                    ->action(function (Reseller $record): void {
                        $record->forceFill(['status' => Reseller::APPROVED, 'approved_at' => now(), 'reviewed_by' => auth()->id(), 'reviewed_at' => now()])->save();
                        ResellerAudit::log('approved', ['reseller_id' => $record->id]);
                        Notification::make()->title($record->display_name . ' is now a reseller')->success()->send();
                    }),

                Action::make('reject')->label('Reject')->icon(Heroicon::OutlinedXCircle)->color('danger')
                    ->visible(fn (Reseller $r) => $r->status === Reseller::PENDING)
                    ->form([Forms\Components\TextInput::make('note')->label('Reason (staff only)')->required()->maxLength(300)])
                    ->action(function (Reseller $record, array $data): void {
                        $record->forceFill(['status' => Reseller::REJECTED, 'staff_note' => $data['note'], 'reviewed_by' => auth()->id(), 'reviewed_at' => now()])->save();
                        ResellerAudit::log('rejected', ['reseller_id' => $record->id], ['note' => $data['note']]);
                        Notification::make()->title('Application rejected')->success()->send();
                    }),

                Action::make('listed')->label(fn (Reseller $r) => $r->listed ? 'Hide from the Store' : 'Show in the Store')
                    ->icon(fn (Reseller $r) => $r->listed ? Heroicon::OutlinedEyeSlash : Heroicon::OutlinedEye)->color('gray')
                    ->visible(fn (Reseller $r) => $r->isApproved())
                    ->requiresConfirmation()
                    ->modalDescription(fn (Reseller $r) => $r->listed
                        ? 'Buyers will not see this reseller in the Store any more (for test or paused accounts). The panel keeps working.'
                        : 'Buyers will see this reseller in the Store again.')
                    ->action(function (Reseller $record): void {
                        $record->forceFill(['listed' => !$record->listed])->save();
                        ResellerAudit::log($record->listed ? 'listed' : 'hidden', ['reseller_id' => $record->id, 'actor_id' => auth()->id()]);
                        Notification::make()->title($record->listed ? 'Shown in the Store' : 'Hidden from the Store')->success()->send();
                    }),

                Action::make('limit')->label('Card limit')->icon(Heroicon::OutlinedAdjustmentsHorizontal)->color('gray')
                    ->visible(fn (Reseller $r) => $r->isApproved())
                    ->fillForm(fn (Reseller $r) => ['limit' => (int) $r->stock_limit])
                    ->form([Forms\Components\TextInput::make('limit')->label('Unsold cards it may hold at once (0 = grows with sales)')->numeric()->integer()->minValue(0)->maxValue(100000)->required()])
                    ->action(function (Reseller $record, array $data): void {
                        $record->forceFill(['stock_limit' => (int) $data['limit']])->save();
                        ResellerAudit::log('limit_changed', ['reseller_id' => $record->id], ['limit' => (int) $data['limit']]);
                        Notification::make()->title('Card limit saved')->success()->send();
                    }),

                Action::make('ban')->label('Ban and revoke')->icon(Heroicon::OutlinedNoSymbol)->color('danger')
                    ->visible(fn (Reseller $r) => $r->status !== Reseller::BANNED && self::superadmin())
                    ->modalHeading(fn (Reseller $r) => 'Ban ' . $r->display_name)
                    ->modalDescription('Closes the reseller account, takes back every code still in stock (no refund) and cancels its open requests. Use "Redeemers" afterwards to see who redeemed its codes.')
                    ->form([
                        Forms\Components\TextInput::make('reason')->label('Reason')->required()->maxLength(255),
                        Forms\Components\Toggle::make('account')->label('Also ban the player account')->default(true),
                    ])
                    ->action(function (Reseller $record, array $data): void {
                        $record->forceFill(['status' => Reseller::BANNED, 'banned_at' => now(), 'staff_note' => $data['reason'], 'reviewed_by' => auth()->id(), 'reviewed_at' => now()])->save();
                        $revoked = Stock::revokeUnsold($record, auth()->user());
                        foreach ($record->requests()->active()->get() as $rq) {
                            \App\Resellers\Requests::cancel($rq, 'staff', auth()->user());
                        }
                        if ($data['account'] ?? false) {
                            $record->user?->ban('Reseller banned: ' . $data['reason']);
                        }
                        ResellerAudit::log('banned', ['reseller_id' => $record->id], ['reason' => $data['reason'], 'revoked' => $revoked, 'account' => (bool) ($data['account'] ?? false)]);
                        Notification::make()->title('Banned; ' . $revoked . ' code(s) revoked')->success()->send();
                    }),

                Action::make('redeemers')->label('Redeemers')->icon(Heroicon::OutlinedUsers)->color('gray')
                    ->visible(fn (Reseller $r) => self::superadmin())
                    ->modalHeading('Accounts that redeemed its codes')
                    ->modalContent(fn (Reseller $r) => new HtmlString('<ul style="display:grid;gap:4px;font-size:14px">'
                        . (self::redeemers($r)->map(fn (User $u) => '<li>' . e($u->username . ' (#' . $u->id . ', ' . $u->email . ')' . ($u->banned_at ? ', banned' : '')) . '</li>')->join('') ?: '<li>Nobody yet.</li>') . '</ul>'))
                    ->modalSubmitActionLabel('Ban them all')
                    ->requiresConfirmation()
                    ->action(function (Reseller $record): void {
                        $n = 0;
                        foreach (self::redeemers($record) as $u) {
                            if (!$u->isBanned() && !$u->hasRoleAtLeast(User::ROLE_SUPPORT)) {
                                $u->ban('Redeemed codes of banned reseller ' . $record->display_name . '.');
                                $n++;
                            }
                        }
                        ResellerAudit::log('redeemers_banned', ['reseller_id' => $record->id], ['accounts' => $n]);
                        Notification::make()->title("$n account(s) banned")->success()->send();
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListResellers::route('/')];
    }
}
