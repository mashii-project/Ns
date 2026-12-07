<?php

namespace App\Filament\Resources\GameEvents;

use App\Filament\Concerns\StaffResource;
use App\Game\Events\SideButtons;
use App\Models\GameEvent;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/**
 * Classic server (3.3) event calendar: when each event runs, its map button and the
 * news post published when it starts. Gameplay settings live in config/events.php.
 */
class GameEventResource extends Resource
{
    use StaffResource;

    protected static ?string $model = GameEvent::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCalendarDays;

    protected static string|\UnitEnum|null $navigationGroup = 'Classic server (3.3)';

    protected static ?string $navigationLabel = 'Event calendar';

    protected static ?string $modelLabel = 'event';

    protected static ?int $navigationSort = 1;

    private const DAYS = [1 => 'Monday', 2 => 'Tuesday', 3 => 'Wednesday', 4 => 'Thursday', 5 => 'Friday', 6 => 'Saturday', 0 => 'Sunday'];

    public static function form(Schema $schema): Schema
    {
        $is = fn (string ...$r) => fn (Get $get): bool => in_array($get('recurrence'), $r, true);
        $monthDay = fn (string $field, string $label) => Forms\Components\TextInput::make($field)->label($label)
            ->placeholder('MM-DD')->regex('/^(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])$/')->required()->visible($is('yearly'));

        return $schema->columns(3)->components([
            Section::make('Event')->columnSpan(2)->schema([
                Forms\Components\TextInput::make('name')->required()->maxLength(100),
                Forms\Components\TextInput::make('key')
                    ->required()->maxLength(60)->regex('/^[a-z0-9_.]+$/')
                    ->disabledOn('edit')
                    ->helperText('What the event switches on in the game (halloween2016, double_xp, hunting_drop ...). Cannot change later.'),
                Forms\Components\Select::make('recurrence')->required()->live()->options([
                    'once' => 'Once (from start to end)',
                    'weekly' => 'Every week on chosen days',
                    'yearly' => 'Every year between two dates',
                    'monthly' => 'Every month on chosen days',
                    'easter' => 'Every year around Easter',
                    'ramadan' => 'Every year in Ramadan (to Eid al-Fitr)',
                ])->default('yearly'),
                Forms\Components\CheckboxList::make('rule.days')->label('Days')->options(self::DAYS)->columns(4)->required()->visible($is('weekly')),
                Forms\Components\TextInput::make('rule.from')->label('From day of month')->numeric()->minValue(1)->maxValue(31)->required()->visible($is('monthly')),
                Forms\Components\TextInput::make('rule.to')->label('To day of month (included)')->numeric()->minValue(1)->maxValue(31)->required()->visible($is('monthly')),
                $monthDay('rule.from', 'From (month-day)'),
                $monthDay('rule.to', 'To (month-day, included)'),
                Forms\Components\TextInput::make('rule.before')->label('Days before Easter')->numeric()->minValue(0)->maxValue(60)->default(7)->visible($is('easter')),
                Forms\Components\TextInput::make('rule.after')->label('Days after Easter')->numeric()->minValue(0)->maxValue(60)->default(7)->visible($is('easter')),
                Forms\Components\TextInput::make('rule.before')->label('Days before Ramadan')->numeric()->minValue(0)->maxValue(30)->default(0)->visible($is('ramadan')),
                Forms\Components\TextInput::make('rule.after')->label('Days after Eid al-Fitr')->numeric()->minValue(0)->maxValue(30)->default(3)->visible($is('ramadan')),
                Forms\Components\DateTimePicker::make('starts_at')->label('Starts')->seconds(false)->required($is('once'))
                    ->helperText('Once: when it starts. Recurring: optional first day it may run.'),
                Forms\Components\DateTimePicker::make('ends_at')->label('Ends')->seconds(false)->after('starts_at')
                    ->helperText('Once: when it ends. Recurring: optional last day it may run.'),
                Forms\Components\Toggle::make('enabled')->default(true)->helperText('Off = never runs, whatever the dates say.'),
            ]),
            Section::make('Map button')->columnSpan(1)->schema([
                Forms\Components\Select::make('params.button')->label('Side bar button')
                    ->options(array_combine(SideButtons::BUTTONS, SideButtons::BUTTONS))
                    ->placeholder('None')
                    ->helperText('event2017_icon is the "Events" button.'),
                Forms\Components\TextInput::make('params.panel')->label('Panel it opens')->maxLength(60)
                    ->regex('/^[A-Za-z0-9_]+$/')->helperText('e.g. Halloween_2016'),
                Forms\Components\TextInput::make('params.tip')->label('Tooltip')->maxLength(60),
                Forms\Components\TextInput::make('params.icon')->label('Custom icon')->maxLength(80)
                    ->regex('/^gj\/icons\/[A-Za-z0-9_-]+\.png$/')
                    ->helperText('Optional picture instead of the button art, e.g. gj/icons/soccer.png (client/gj/icons).'),
                Forms\Components\TextInput::make('params.level')->label('From level')->numeric()->minValue(1)->maxValue(100)->default(5),
                Forms\Components\Toggle::make('params.popup')->label('Popup panel')->live()
                    ->helperText('Popups (e.g. limited_package_store_2018) open over the map and need their class.'),
                Forms\Components\TextInput::make('params.cls')->label('Popup class')->maxLength(80)
                    ->regex('/^[A-Za-z0-9_.]+$/')->visible(fn (Get $get): bool => (bool) $get('params.popup'))
                    ->helperText('e.g. ninjasaga.linkage.LimitSkill2018'),
            ]),
            Section::make('Mysterious Merchant stock')->columnSpan(3)
                ->visible(fn (Get $get): bool => $get('key') === 'offer.merchant')
                ->description('One package per run of the event, in turn. A package is one jutsu or an upgrade line of 2-4 jutsu (each step needs and replaces the one before). Empty = the default list.')
                ->schema([
                    Forms\Components\Repeater::make('params.stock')->label('Packages')->collapsible()->defaultItems(0)
                        ->schema([
                            Forms\Components\Repeater::make('items')->label('Jutsu')->minItems(1)->maxItems(4)->columns(3)
                                ->schema([
                                    Forms\Components\TextInput::make('skill')->required()->regex('/^skill\d+$/')
                                        ->rule(fn () => function (string $attribute, $value, \Closure $fail) {
                                            if (!\App\Game\Support\GameData::skill((string) $value)) {
                                                $fail('Unknown jutsu.');
                                            }
                                        })->helperText('e.g. skill378'),
                                    Forms\Components\TextInput::make('free')->label('Tokens (free account)')->numeric()->required()->minValue(1),
                                    Forms\Components\TextInput::make('emblem')->label('Tokens (Ninja Emblem)')->numeric()->required()->minValue(1),
                                ]),
                        ]),
                ]),
            Section::make('Special Deals')->columnSpan(3)
                ->visible(fn (Get $get): bool => $get('key') === \App\Game\Support\Deals::KEY)
                ->description("Token deals shown in the game's Special Deals window (side button). Reward ids from Item Catalog; clothing and hair go to each ninja in its own gender's version.")
                ->schema([
                    Forms\Components\Repeater::make('params.deals')->label('Deals')->collapsible()->defaultItems(0)->columns(4)
                        ->itemLabel(fn (array $state): ?string => $state['title'] ?? null)
                        ->schema([
                            Forms\Components\TextInput::make('title')->required()->maxLength(40)->columnSpan(4),
                            Forms\Components\TagsInput::make('items')->label('Items (max 4)')->required()->columnSpan(4)->splitKeys(['Tab', ','])
                                ->rule(fn () => function (string $attribute, $value, \Closure $fail) {
                                    if (count((array) $value) > \App\Game\Support\Deals::MAX_ITEMS) {
                                        $fail('At most ' . \App\Game\Support\Deals::MAX_ITEMS . ' items.');
                                    }
                                    foreach ((array) $value as $r) {
                                        if (!\App\Game\Support\Rewards::isValid(trim((string) $r))) {
                                            $fail("Unknown reward: $r");
                                        }
                                    }
                                })->helperText('e.g. set24802, hair24722, wpn24008'),
                            Forms\Components\TextInput::make('free')->label('Tokens (free account)')->numeric()->required()->minValue(1),
                            Forms\Components\TextInput::make('emblem')->label('Tokens (Ninja Emblem)')->numeric()->required()->minValue(1),
                            Forms\Components\TextInput::make('limit')->label('Per account')->numeric()->required()->minValue(0)->default(1)
                                ->helperText('0 = no limit'),
                        ]),
                ]),
            Section::make('Store sale')->columnSpan(3)
                ->visible(fn (Get $get): bool => str_starts_with((string) $get('key'), 'store_sale.'))
                ->description('Keys starting with "store_sale." are Store promotions for this server. The best running sale applies.')
                ->columns(3)->schema([
                    Forms\Components\TextInput::make('params.bonus_percent')->label('Bonus tokens (%)')->numeric()->minValue(0)->maxValue(\App\Support\StoreOffers::MAX_PERCENT),
                    Forms\Components\TextInput::make('params.discount_percent')->label('Price discount (%)')->numeric()->minValue(0)->maxValue(\App\Support\StoreOffers::MAX_PERCENT),
                    Forms\Components\Select::make('params.packages')->label('Only these packages')->multiple()
                        ->options(fn () => \App\Models\TokenPackage::orderBy('sort')->pluck('name', 'id')->all())
                        ->helperText('Empty = every package.'),
                ]),
            Section::make('News when it starts')->columnSpan(3)->collapsible()->schema([
                Forms\Components\TextInput::make('params.news.title')->label('Title')->maxLength(150)
                    ->helperText('Empty = no news post. Posted once per run of the event (website news, Classic server).'),
                Forms\Components\Textarea::make('params.news.summary')->label('Summary')->rows(2)->maxLength(300),
                Forms\Components\MarkdownEditor::make('params.news.body')->label('Post')->maxLength(20000)
                    ->toolbarButtons([['bold', 'italic', 'link'], ['heading', 'bulletList', 'orderedList'], ['undo', 'redo']]),
                Forms\Components\FileUpload::make('params.news.image')->label('Cover image')->image()->disk('public')->directory('news')
                    ->visibility('public')->acceptedFileTypes(['image/png', 'image/jpeg', 'image/webp'])->maxSize(4096)
                    ->helperText('Optional: the event already has a cover made from the game art.'),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('name')
            ->columns([
                Tables\Columns\TextColumn::make('name')->searchable()->weight('bold'),
                Tables\Columns\TextColumn::make('key')->color('gray')->searchable(),
                Tables\Columns\TextColumn::make('schedule')->state(fn (GameEvent $r): string => self::schedule($r)),
                Tables\Columns\TextColumn::make('status')
                    ->state(fn (GameEvent $r): string => $r->statusText())
                    ->badge()
                    ->color(fn (string $state): string => str_starts_with($state, 'Running') ? 'success' : ($state === 'Off' ? 'gray' : 'warning')),
                Tables\Columns\ToggleColumn::make('enabled'),
            ])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    private static function schedule(GameEvent $r): string
    {
        $rule = (array) $r->rule;

        return match ($r->recurrence) {
            'weekly' => 'Weekly: ' . implode(', ', array_map(fn ($d) => substr(self::DAYS[(int) $d] ?? '?', 0, 3), (array) ($rule['days'] ?? []))),
            'yearly' => 'Yearly: ' . ($rule['from'] ?? '?') . ' → ' . ($rule['to'] ?? '?'),
            'monthly' => 'Monthly: day ' . ($rule['from'] ?? '?') . ' → ' . ($rule['to'] ?? '?'),
            'easter' => 'Easter −' . ($rule['before'] ?? 7) . ' / +' . ($rule['after'] ?? 7) . ' days',
            default => ($r->starts_at?->format('d M Y H:i') ?? '?') . ' → ' . ($r->ends_at?->format('d M Y H:i') ?? 'open'),
        };
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListGameEvents::route('/'),
            'create' => Pages\CreateGameEvent::route('/create'),
            'edit' => Pages\EditGameEvent::route('/{record}/edit'),
        ];
    }
}
