<?php

namespace App\Filament\Resources\ResellerRequests;

use App\Filament\Concerns\StaffResource;
use App\Models\ResellerAudit;
use App\Models\ResellerRequest;
use App\Models\User;
use App\Resellers\Chat;
use App\Resellers\Requests;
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

/**
 * Buyers' requests to resellers. Staff read any chat without the players knowing (ghost mode);
 * joining a chat adds a red "Staff joined to review" line. Requests on hold (shared network) or
 * disputed wait here; staff can deliver from the reseller's stock or cancel.
 */
class ResellerRequestResource extends Resource
{
    use StaffResource;

    protected static ?string $model = ResellerRequest::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedChatBubbleLeftRight;

    protected static string|\UnitEnum|null $navigationGroup = 'Resellers';

    protected static ?string $navigationLabel = 'Requests';

    protected static ?string $modelLabel = 'request';

    protected static ?int $navigationSort = 2;

    /** The request chat was retired on 2026-11-22 (resellers sell gift cards their own way); kept for the record. */
    protected static bool $shouldRegisterNavigation = false;

    public static function canCreate(): bool
    {
        return false;
    }

    public static function canEdit(\Illuminate\Database\Eloquent\Model $record): bool
    {
        return false;
    }

    public static function getNavigationBadge(): ?string
    {
        $n = ResellerRequest::whereIn('status', [ResellerRequest::HOLD, ResellerRequest::DISPUTED])->count();

        return $n ? (string) $n : null;
    }

    public static function getNavigationBadgeColor(): ?string
    {
        return 'danger';
    }

    public static function getNavigationBadgeTooltip(): ?string
    {
        return 'Requests waiting for staff';
    }

    private static function chat(ResellerRequest $rq): HtmlString
    {
        $head = '<p style="font-size:14px;margin:0 0 10px">' . e($rq->package_name . ' · ' . $rq->price() . ' · ' . $rq->country . ' · buyer ' . ($rq->buyer?->username ?? '?') . ' · reseller ' . ($rq->reseller?->display_name ?? '?') . ' · ' . $rq->statusLabel()) . '</p>';
        if ($rq->hold_reason) {
            $head .= '<p style="font-size:13px;color:#f59e0b;margin:0 0 10px">On hold: ' . e($rq->hold_reason) . '</p>';
        }
        $html = '<div style="display:grid;gap:6px;max-height:420px;overflow:auto;font-size:14px">';
        foreach ($rq->messages()->with('sender:id,username')->orderBy('id')->get() as $m) {
            $who = match ($m->role) { 'system' => 'System', 'staff' => 'Staff ' . ($m->sender?->username ?? ''), 'reseller' => 'Reseller ' . ($m->sender?->username ?? ''), default => 'Buyer ' . ($m->sender?->username ?? '') };
            $color = $m->role === 'staff' ? '#f87171' : ($m->role === 'system' ? '#9ca3af' : 'inherit');
            $html .= '<div style="color:' . $color . '"><b>' . e($who) . '</b> <small style="opacity:.6">' . e($m->created_at->format('d M H:i')) . '</small><br>' . e($m->body) . '</div>';
        }

        return new HtmlString($head . $html . '</div>');
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('updated_at', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with(['buyer:id,username', 'reseller:id,display_name,user_id']))
            ->columns([
                Tables\Columns\TextColumn::make('public_id')->label('Request')->searchable()->weight('bold')
                    ->description(fn (ResellerRequest $r) => $r->created_at->format('d M Y H:i')),
                Tables\Columns\TextColumn::make('reseller.display_name')->label('Reseller'),
                Tables\Columns\TextColumn::make('buyer.username')->label('Buyer')->searchable(),
                Tables\Columns\TextColumn::make('package_name')->label('Package')->limit(28),
                Tables\Columns\TextColumn::make('amount')->label('Price')->formatStateUsing(fn ($state, ResellerRequest $r) => $r->price()),
                Tables\Columns\TextColumn::make('status')->badge()
                    ->formatStateUsing(fn (string $state, ResellerRequest $r) => $r->statusLabel())
                    ->color(fn (string $state) => match ($state) { 'delivered' => 'success', 'open' => 'info', 'cancelled' => 'gray', default => 'danger' }),
                Tables\Columns\TextColumn::make('updated_at')->label('Last activity')->since()->sortable(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('status')->options([
                    'open' => 'Open', 'hold' => 'Waiting for a staff check', 'disputed' => 'Under review', 'delivered' => 'Delivered', 'cancelled' => 'Cancelled',
                ]),
            ])
            ->recordActions([
                Action::make('chat')->label('Read chat')->icon(Heroicon::OutlinedEye)->color('gray')
                    ->modalHeading(fn (ResellerRequest $r) => 'Request ' . $r->public_id)
                    ->modalDescription('Reading does not show you in the chat.')
                    ->modalContent(fn (ResellerRequest $r) => self::chat($r))
                    ->modalSubmitAction(false)->modalCancelActionLabel('Close'),

                Action::make('join')->label('Join chat')->icon(Heroicon::OutlinedShieldCheck)->color('warning')
                    ->visible(fn (ResellerRequest $r) => $r->staff_joined_at === null && $r->status !== ResellerRequest::CANCELLED)
                    ->requiresConfirmation()->modalDescription('Both players see a line that staff joined to review this request.')
                    ->action(function (ResellerRequest $record): void {
                        $record->forceFill(['staff_id' => auth()->id(), 'staff_joined_at' => now()])->save();
                        \App\Models\ResellerMessage::create(['request_id' => $record->id, 'sender_id' => auth()->id(), 'role' => 'staff', 'body' => 'Staff joined to review this request.']);
                        ResellerAudit::log('staff_joined', ['reseller_id' => $record->reseller_id, 'request_id' => $record->id]);
                        Notification::make()->title('You joined the chat')->success()->send();
                    }),

                Action::make('message')->label('Write')->icon(Heroicon::OutlinedPencilSquare)->color('gray')
                    ->visible(fn (ResellerRequest $r) => $r->staff_joined_at !== null && $r->status !== ResellerRequest::CANCELLED)
                    ->form([Forms\Components\Textarea::make('body')->label('Message as staff')->required()->maxLength(1000)->rows(3)])
                    ->action(function (ResellerRequest $record, array $data): void {
                        Chat::post($record, auth()->user(), 'staff', $data['body']);
                        Notification::make()->title('Sent')->success()->send();
                    }),

                Action::make('release')->label('Allow delivery')->icon(Heroicon::OutlinedLockOpen)->color('success')
                    ->visible(fn (ResellerRequest $r) => in_array($r->status, [ResellerRequest::HOLD, ResellerRequest::DISPUTED], true))
                    ->requiresConfirmation()->modalDescription('The reseller can deliver again, as in an open request.')
                    ->action(function (ResellerRequest $record): void {
                        $record->forceFill(['status' => ResellerRequest::OPEN, 'hold_reason' => null])->save();
                        Requests::system($record, 'Staff checked this request. The reseller can deliver now.');
                        ResellerAudit::log('released', ['reseller_id' => $record->reseller_id, 'request_id' => $record->id]);
                        Notification::make()->title('Released')->success()->send();
                    }),

                Action::make('deliver')->label('Deliver from stock')->icon(Heroicon::OutlinedGift)->color('warning')
                    ->visible(fn (ResellerRequest $r) => $r->isActive() && (auth()->user()?->hasRoleAtLeast(User::ROLE_ADMIN) ?? false))
                    ->requiresConfirmation()->modalDescription('Takes one code from the reseller\'s stock and delivers it to the buyer, for example when the buyer proved the payment.')
                    ->action(function (ResellerRequest $record): void {
                        try {
                            Requests::deliver($record, auth()->user(), true);
                            Notification::make()->title('Delivered to ' . $record->buyer?->username)->success()->send();
                        } catch (\RuntimeException $e) {
                            Notification::make()->title($e->getMessage())->danger()->send();
                        }
                    }),

                Action::make('cancel')->label('Cancel')->icon(Heroicon::OutlinedXCircle)->color('danger')
                    ->visible(fn (ResellerRequest $r) => $r->isActive())
                    ->requiresConfirmation()
                    ->action(function (ResellerRequest $record): void {
                        Requests::cancel($record, 'staff', auth()->user());
                        Notification::make()->title('Cancelled')->success()->send();
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListResellerRequests::route('/')];
    }
}
