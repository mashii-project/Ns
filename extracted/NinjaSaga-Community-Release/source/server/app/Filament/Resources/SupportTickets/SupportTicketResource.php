<?php

namespace App\Filament\Resources\SupportTickets;

use App\Filament\Concerns\StaffResource;
use App\Models\SupportTicket;
use App\Models\User;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

class SupportTicketResource extends Resource
{
    use StaffResource;

    protected static ?string $model = SupportTicket::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedLifebuoy;

    protected static string|\UnitEnum|null $navigationGroup = 'Website';

    protected static ?string $navigationLabel = 'Support tickets';

    protected static ?string $modelLabel = 'ticket';

    protected static ?int $navigationSort = 0;

    /** Every staff member (support and up) answers tickets. */
    protected static function viewRole(): string
    {
        return User::ROLE_SUPPORT;
    }

    protected static function editRole(): string
    {
        return User::ROLE_SUPPORT;
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function canEdit(Model $record): bool
    {
        return false;
    }

    public static function getNavigationBadge(): ?string
    {
        $open = SupportTicket::where('status', SupportTicket::STATUS_OPEN)->count();

        return $open > 0 ? (string) $open : null;
    }

    public static function getNavigationBadgeColor(): ?string
    {
        return 'warning';
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('last_reply_at', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with(['user:id,username', 'assignee:id,username'])->withCount('messages'))
            ->columns([
                Tables\Columns\TextColumn::make('id')->label('#')->sortable(),
                Tables\Columns\TextColumn::make('subject')->searchable()->limit(50)->weight('bold')
                    ->description(fn (SupportTicket $r) => $r->categoryLabel()),
                Tables\Columns\TextColumn::make('user.username')->label('Player')->searchable(),
                Tables\Columns\TextColumn::make('status')->badge()
                    ->formatStateUsing(fn (string $state, SupportTicket $r) => $r->statusLabel())
                    ->color(fn (string $state) => match ($state) {
                        SupportTicket::STATUS_OPEN => 'warning',
                        SupportTicket::STATUS_ANSWERED => 'success',
                        default => 'gray',
                    }),
                Tables\Columns\TextColumn::make('messages_count')->label('Messages'),
                Tables\Columns\TextColumn::make('assignee.username')->label('Handled by')->placeholder('-')->toggleable(),
                Tables\Columns\TextColumn::make('last_reply_at')->label('Last activity')->since()->sortable(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('status')->options([
                    SupportTicket::STATUS_OPEN => 'Open (waiting for staff)',
                    SupportTicket::STATUS_ANSWERED => 'Answered',
                    SupportTicket::STATUS_CLOSED => 'Closed',
                ])->default(SupportTicket::STATUS_OPEN),
                Tables\Filters\SelectFilter::make('category')->options(SupportTicket::CATEGORIES),
            ])
            ->recordUrl(fn (SupportTicket $r) => static::getUrl('view', ['record' => $r]))
            ->recordActions([
                Action::make('open')->label('Open')->icon(Heroicon::OutlinedChatBubbleLeftRight)
                    ->url(fn (SupportTicket $r) => static::getUrl('view', ['record' => $r])),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListSupportTickets::route('/'),
            'view' => Pages\ViewSupportTicket::route('/{record}'),
        ];
    }
}
