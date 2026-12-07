<?php

namespace App\Filament\Resources\WeeklyUpdates;

use App\Filament\Concerns\StaffResource;
use App\Filament\Resources\WeeklyUpdates\Pages\EditWeeklyUpdate;
use App\Models\User;
use App\Models\WeeklyUpdate;
use App\Support\WeeklyGifts;
use App\Support\WeeklyUpdates;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * Weekly updates (App\Support\WeeklyUpdates): the weekly news post of fixes and new content with the
 * week's bug hunters, and the thank-you gift for every active player (App\Support\WeeklyGifts).
 * Admins write drafts; Preview shows the news text; the owner (super-admin) publishes, after a
 * dialog that says how many accounts the gift reaches. Published ones are not changed anymore.
 */
class WeeklyUpdateResource extends Resource
{
    use StaffResource;

    protected static ?string $model = WeeklyUpdate::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedMegaphone;

    protected static string|\UnitEnum|null $navigationGroup = 'Website';

    protected static ?string $navigationLabel = 'Weekly updates';

    protected static ?string $modelLabel = 'weekly update';

    protected static ?int $navigationSort = 3;

    public static function canEdit(Model $record): bool
    {
        return !$record->isPublished() && static::staffCan(static::editRole());
    }

    public static function canDelete(Model $record): bool
    {
        return !$record->isPublished() && static::staffCan(static::editRole());
    }

    public static function canDeleteAny(): bool
    {
        return false;
    }

    /** Publishing posts the news and gives every active player Tokens: the owner's call. */
    public static function canPublish(WeeklyUpdate $record): bool
    {
        return !$record->isPublished() && static::staffCan(User::ROLE_SUPERADMIN);
    }

    /** A text field's rule: no dash sentences in player texts. */
    private static function noDash(): \Closure
    {
        return function (string $attribute, $value, \Closure $fail): void {
            if (WeeklyUpdates::hasDash(is_string($value) ? $value : null)) {
                $fail('Write it without a dash sentence (use a comma or a full stop).');
            }
        };
    }

    public static function form(Schema $schema): Schema
    {
        [$min, $max] = WeeklyUpdates::giftRange();
        $days = (int) config('bounty.gift.active_days', 14);

        return $schema->columns(3)->components([
            Section::make('News')->columnSpan(2)->schema([
                Forms\Components\TextInput::make('title')
                    ->required()
                    ->maxLength(120)
                    ->rules([fn (): \Closure => self::noDash()])
                    ->helperText('The news title is "Weekly Update #N: this title".'),
                Forms\Components\Repeater::make('lines')
                    ->label('Changes')
                    ->simple(Forms\Components\TextInput::make('line')->required()->maxLength(300)->rules([fn (): \Closure => self::noDash()]))
                    ->required()
                    ->minItems(1)
                    ->maxItems(40)
                    ->reorderable()
                    ->defaultItems(1)
                    ->addActionLabel('Add a line')
                    ->helperText('One short English line each: a fix or new content. Never write how an exploit worked.'),
            ]),
            Section::make('Gift and bug hunters')->columnSpan(1)->schema([
                Forms\Components\TextInput::make('number')
                    ->label('Number')
                    ->required()
                    ->numeric()
                    ->integer()
                    ->minValue(1)
                    ->maxValue(99999)
                    ->unique(WeeklyUpdate::class, 'number', ignoreRecord: true)
                    ->default(fn (): int => WeeklyUpdates::nextNumber()),
                Forms\Components\TextInput::make('gift_tokens')
                    ->label('Gift (Tokens)')
                    ->required()
                    ->numeric()
                    ->integer()
                    ->minValue($min)
                    ->maxValue($max)
                    ->default(WeeklyUpdates::defaultGift())
                    ->helperText("Every active player gets this: seen in the last $days days, one account per device, no staff. " . number_format($min) . ' to ' . number_format($max) . '.'),
                Forms\Components\Select::make('bounty_ids')
                    ->label('Bug bounties')
                    ->multiple()
                    ->options(fn (?WeeklyUpdate $record): array => WeeklyUpdates::bountyOptions($record))
                    ->default(fn (): array => WeeklyUpdates::thisWeek())
                    ->helperText('Paid ones are named in the news as the bug hunters. Pending ones move on to the next update when this one is published.'),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        $tz = (string) config('genjutsu.game_timezone');

        return $table
            ->defaultSort('number', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with('newsPost:id,slug,published_at')->withCount(['bounties', 'gifts'])->withSum('gifts', 'tokens'))
            ->columns([
                Tables\Columns\TextColumn::make('number')->label('#')->sortable(),
                Tables\Columns\TextColumn::make('title')->searchable()->limit(60)->weight('bold'),
                Tables\Columns\TextColumn::make('status')->badge()
                    ->state(fn (WeeklyUpdate $r): string => $r->isPublished() ? 'Published' : 'Draft')
                    ->color(fn (string $state): string => $state === 'Published' ? 'success' : 'gray'),
                Tables\Columns\TextColumn::make('gift_tokens')->label('Gift')->numeric()->suffix(' Tokens'),
                Tables\Columns\TextColumn::make('bounties_count')->label('Bounties')->numeric(),
                Tables\Columns\TextColumn::make('gift_state')->label('Gift given')->badge()
                    ->formatStateUsing(fn (string $state): string => WeeklyUpdate::GIFT_STATES[$state] ?? $state)
                    ->color(fn (string $state): string => match ($state) { 'running' => 'warning', 'done' => 'success', default => 'gray' })
                    ->description(fn (WeeklyUpdate $r): ?string => $r->gifts_count > 0
                        ? number_format((int) $r->gifts_count) . ' accounts, ' . number_format((int) $r->gifts_sum_tokens) . ' Tokens' : null),
                Tables\Columns\TextColumn::make('published_at')->label('Published')->dateTime('d M Y H:i', $tz)->sortable()->placeholder('-'),
            ])
            ->recordActions([...self::actions(), EditAction::make(), self::deleteAction()]);
    }

    /** Drafts only (Filament's DeleteAction asks a model policy, not canDelete(), so it is told here). */
    public static function deleteAction(): DeleteAction
    {
        return DeleteAction::make()->authorize(fn (WeeklyUpdate $record): bool => static::canDelete($record));
    }

    /** Preview, Publish and Open news (table rows and the edit page). @return list<Action> */
    public static function actions(): array
    {
        return [
            Action::make('preview')
                ->label('Preview')
                ->icon(Heroicon::OutlinedEye)
                ->color('gray')
                ->visible(fn (WeeklyUpdate $record): bool => !$record->isPublished())
                ->modalHeading('Preview of the news post')
                ->modalContent(function (WeeklyUpdate $record, $livewire) {
                    // on the edit page: the form as it is now, saved or not
                    [$u, $bounties] = $livewire instanceof EditWeeklyUpdate && is_array($livewire->data ?? null)
                        ? WeeklyUpdates::draft($record, $livewire->data)
                        : [$record, null];

                    return view('filament.weekly-update-preview', [
                        'news' => WeeklyUpdates::news($u, $bounties),
                        'problems' => array_values(array_diff(WeeklyUpdates::problems($u), ['It is published already.'])),
                    ]);
                })
                ->modalSubmitAction(false)
                ->modalCancelActionLabel('Close'),
            Action::make('publish')
                ->label('Publish')
                ->icon(Heroicon::OutlinedPaperAirplane)
                ->color('success')
                ->visible(fn (WeeklyUpdate $record): bool => self::canPublish($record))
                ->requiresConfirmation()
                ->modalHeading(fn (WeeklyUpdate $record): string => 'Publish Weekly Update #' . $record->number . '?')
                ->modalDescription(fn (WeeklyUpdate $record): string => self::publishText($record))
                ->modalSubmitActionLabel('Publish')
                ->action(function (WeeklyUpdate $record, $livewire): void {
                    abort_unless(static::staffCan(User::ROLE_SUPERADMIN), 403);
                    try {
                        WeeklyUpdates::publish($record, auth()->id());
                    } catch (\RuntimeException $e) {
                        Notification::make()->title('Not published')->body($e->getMessage())->danger()->persistent()->send();

                        return;
                    }
                    Notification::make()->title('Weekly Update #' . $record->number . ' is published')
                        ->body('The news is on the website and goes to Discord within a minute. The gift goes out over the next minutes.')->success()->send();
                    if ($livewire instanceof EditWeeklyUpdate) {
                        $livewire->redirect(self::getUrl('index'));   // a published update is not edited anymore
                    }
                }),
            Action::make('openNews')
                ->label('Open news')
                ->icon(Heroicon::OutlinedArrowTopRightOnSquare)
                ->color('gray')
                ->visible(fn (WeeklyUpdate $record): bool => $record->isPublished() && $record->newsPost !== null)
                ->url(fn (WeeklyUpdate $record): ?string => $record->newsPost ? route('site.news.show', $record->newsPost->slug) : null, shouldOpenInNewTab: true),
        ];
    }

    /** The confirm dialog: where the news goes and how far the gift reaches (WeeklyGifts::preview, writes nothing). */
    private static function publishText(WeeklyUpdate $record): string
    {
        $problems = WeeklyUpdates::problems($record);
        if ($problems !== []) {
            return 'It cannot be published yet: ' . implode(' ', $problems);
        }
        $p = WeeklyGifts::preview($record);
        $pending = $record->bounties()->where('state', '!=', 'paid')->count();
        $paid = $record->bounties()->where('state', 'paid')->count();

        return 'The saved version goes out now: the website news, Discord, Facebook and the daily news e-mail. '
            . 'Then ' . number_format($p['accounts']) . ' ' . ($p['accounts'] === 1 ? 'account gets ' : 'accounts get ') . number_format($p['each']) . ' Tokens each ('
            . number_format($p['tokens']) . ' Tokens in all), about ' . number_format(max(1, (int) config('bounty.gift.batch', 100))) . ' a minute. '
            . ($paid > 0 ? number_format($paid) . ' paid ' . ($paid === 1 ? 'bounty is' : 'bounties are') . ' named. ' : 'No bug hunters are named. ')
            . ($pending > 0 ? number_format($pending) . ' pending ' . ($pending === 1 ? 'bounty moves' : 'bounties move') . ' on to the next update.' : '');
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListWeeklyUpdates::route('/'),
            'create' => Pages\CreateWeeklyUpdate::route('/create'),
            'edit' => Pages\EditWeeklyUpdate::route('/{record}/edit'),
        ];
    }
}
