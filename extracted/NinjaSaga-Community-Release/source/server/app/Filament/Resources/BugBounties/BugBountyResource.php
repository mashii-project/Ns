<?php

namespace App\Filament\Resources\BugBounties;

use App\Filament\Concerns\StaffResource;
use App\Models\BugBounty;
use App\Models\User;
use App\Support\BugBounties;
use App\Support\WeeklyUpdates;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\EditRecord;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Components\Utilities\Set;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * Bug bounties (App\Support\BugBounties): staff write down a confirmed bug report with its reward by
 * severity, and an admin pays it once with "Pay now" (Tokens, a thank-you mail in the game and a
 * Discord DM). Paid ones are the record: they are not changed or removed, and the website's Bug
 * Hunters list (/bug-bounty) shows them.
 */
class BugBountyResource extends Resource
{
    use StaffResource;

    protected static ?string $model = BugBounty::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBugAnt;

    protected static string|\UnitEnum|null $navigationGroup = 'Website';

    protected static ?string $navigationLabel = 'Bug bounties';

    protected static ?string $modelLabel = 'bug bounty';

    protected static ?string $pluralModelLabel = 'bug bounties';

    protected static ?int $navigationSort = 4;

    public const STATE_COLORS = ['pending' => 'warning', 'paid' => 'success'];

    protected static function viewRole(): string
    {
        return User::ROLE_MODERATOR;
    }

    protected static function editRole(): string
    {
        return User::ROLE_MODERATOR;
    }

    protected static function deleteRole(): string
    {
        return User::ROLE_ADMIN;
    }

    public static function canEdit(Model $record): bool
    {
        return !$record->isPaid() && static::staffCan(static::editRole());
    }

    public static function canDelete(Model $record): bool
    {
        return !$record->isPaid() && static::staffCan(static::deleteRole());
    }

    public static function canDeleteAny(): bool
    {
        return false;
    }

    /** Paying moves Tokens: admins, as for Give Tokens. */
    public static function canPay(BugBounty $record): bool
    {
        return !$record->isPaid() && static::staffCan(User::ROLE_ADMIN);
    }

    public static function form(Schema $schema): Schema
    {
        [$min, $max] = BugBounties::range();

        return $schema->columns(2)->components([
            Section::make('Player')->columnSpan(1)->schema([
                Forms\Components\Select::make('user_id')
                    ->label('Player')
                    ->required()
                    ->searchable()
                    ->getSearchResultsUsing(fn (string $search): array => BugBounties::searchPlayers($search))
                    ->getOptionLabelUsing(fn ($value): ?string => BugBounties::labels([(int) $value])[(int) $value] ?? null)
                    ->live()
                    ->afterStateUpdated(function ($state, Set $set): void {
                        $set('character_id', BugBounties::strongestNinja((int) $state));
                        $set('discord_name', BugBounties::discordName((int) $state));
                    })
                    ->helperText('Search by account name, ninja name or linked Discord name.'),
                Forms\Components\Select::make('character_id')
                    ->label('Ninja')
                    ->options(fn (Get $get): array => BugBounties::ninjaOptions((int) $get('user_id')))
                    ->helperText('The name on the Bug Hunters list. Empty: the strongest ninja. The thank-you mail goes to the strongest ninja.'),
                Forms\Components\TextInput::make('discord_name')
                    ->label('Discord name')
                    ->maxLength(64)
                    ->helperText('Filled in from the linked Discord account. Staff only.'),
                Forms\Components\TextInput::make('source')
                    ->label('Source')
                    ->maxLength(255)
                    ->placeholder('Ticket #123 or a Discord message link')
                    ->helperText('Where the report came from. Staff only.'),
            ]),
            Section::make('Bug and reward')->columnSpan(1)->schema([
                Forms\Components\TextInput::make('title')
                    ->label('Bug')
                    ->required()
                    ->maxLength(150)
                    ->rules([fn (): \Closure => function (string $attribute, $value, \Closure $fail): void {
                        if (WeeklyUpdates::hasDash((string) $value)) {
                            $fail('Write it without a dash sentence (use a comma or a full stop).');
                        }
                    }])
                    ->helperText('Public: shown on the Bug Hunters list of the website. Never describe how an exploit works.'),
                Forms\Components\Select::make('severity')
                    ->required()
                    ->options(BugBounties::options())
                    ->live()
                    ->afterStateUpdated(fn (?string $state, Set $set) => $set('tokens', BugBounties::tokensFor($state))),
                Forms\Components\TextInput::make('tokens')
                    ->label('Tokens')
                    ->required()
                    ->numeric()
                    ->integer()
                    ->minValue($min)
                    ->maxValue($max)
                    ->helperText('Filled in from the severity. It can be changed between ' . number_format($min) . ' and ' . number_format($max) . '.'),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        $tz = (string) config('genjutsu.game_timezone');

        return $table
            ->defaultSort('id', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with(['user:id,username', 'payer:id,username', 'weeklyUpdate:id,number']))
            ->columns([
                Tables\Columns\TextColumn::make('id')->label('#')->sortable(),
                Tables\Columns\TextColumn::make('user.username')->label('Player')->searchable()
                    ->description(fn (BugBounty $r): ?string => self::ninjaName($r)),
                Tables\Columns\TextColumn::make('title')->label('Bug')->searchable()->limit(60)->wrap(),
                Tables\Columns\TextColumn::make('severity')->badge()->color('gray')
                    ->formatStateUsing(fn (string $state): string => BugBounties::LEVELS[$state][0] ?? $state),
                Tables\Columns\TextColumn::make('tokens')->numeric()->sortable(),
                Tables\Columns\TextColumn::make('state')->badge()
                    ->formatStateUsing(fn (string $state): string => BugBounty::STATES[$state] ?? $state)
                    ->color(fn (string $state): string => self::STATE_COLORS[$state] ?? 'gray'),
                Tables\Columns\TextColumn::make('weeklyUpdate.number')->label('Update')->placeholder('-')
                    ->formatStateUsing(fn ($state): string => '#' . $state),
                Tables\Columns\TextColumn::make('paid_at')->label('Paid')->dateTime('d M Y H:i', $tz)->sortable()->placeholder('-')
                    ->description(fn (BugBounty $r): ?string => $r->payer?->username),
                Tables\Columns\TextColumn::make('source')->placeholder('-')->limit(40)->toggleable(isToggledHiddenByDefault: true),
                Tables\Columns\TextColumn::make('created_at')->label('Written')->dateTime('d M Y H:i', $tz)->sortable()->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('state')->options(BugBounty::STATES),
                Tables\Filters\SelectFilter::make('severity')->options(array_map(fn (array $l) => $l[0], BugBounties::LEVELS)),
            ])
            ->recordActions([self::payAction(), EditAction::make(), self::deleteAction()]);
    }

    /** Pending ones only (Filament's DeleteAction asks a model policy, not canDelete(), so it is told here). */
    public static function deleteAction(): DeleteAction
    {
        return DeleteAction::make()->authorize(fn (BugBounty $record): bool => static::canDelete($record));
    }

    /** "Pay now": the Tokens once (BugBounties::pay locks the row), for the table and the edit page. */
    public static function payAction(): Action
    {
        return Action::make('pay')
            ->label('Pay now')
            ->icon(Heroicon::OutlinedBanknotes)
            ->color('success')
            ->visible(fn (BugBounty $record): bool => self::canPay($record))
            ->requiresConfirmation()
            ->modalHeading(fn (BugBounty $record): string => 'Pay ' . number_format((int) $record->tokens) . ' Tokens?')
            ->modalDescription(fn (BugBounty $record): string => 'To ' . (BugBounties::labels([(int) $record->user_id])[(int) $record->user_id] ?? 'this player')
                . ' for "' . $record->title . '". The Tokens are on the account at once, with a thank-you mail in the game and a Discord message when Discord is linked. A bounty is paid only once.')
            ->modalSubmitActionLabel('Pay')
            ->action(function (BugBounty $record, $livewire): void {
                abort_unless(static::staffCan(User::ROLE_ADMIN), 403);
                try {
                    $paid = BugBounties::pay($record, auth()->id());
                } catch (\RuntimeException $e) {
                    Notification::make()->title('Not paid')->body($e->getMessage())->danger()->send();

                    return;
                }
                $record->refresh();
                $paid
                    ? Notification::make()->title(number_format((int) $record->tokens) . ' Tokens paid')->success()->send()
                    : Notification::make()->title('It was paid already')->warning()->send();
                if ($livewire instanceof EditRecord) {
                    $livewire->redirect(self::getUrl('index'));   // a paid bounty is not edited anymore
                }
            });
    }

    /** The ninja named on the Bug Hunters list (the reporting one, else the strongest). */
    private static function ninjaName(BugBounty $r): ?string
    {
        $name = BugBounties::names([$r])[(int) $r->id] ?? null;

        return $name === 'A ninja' ? null : $name;
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListBugBounties::route('/'),
            'create' => Pages\CreateBugBounty::route('/create'),
            'edit' => Pages\EditBugBounty::route('/{record}/edit'),
        ];
    }
}
