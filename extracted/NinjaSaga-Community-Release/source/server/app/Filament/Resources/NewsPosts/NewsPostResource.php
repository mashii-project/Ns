<?php

namespace App\Filament\Resources\NewsPosts;

use App\Filament\Concerns\StaffResource;
use App\Models\NewsPost;
use App\Models\SocialShare;
use App\Models\User;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Components\Utilities\Set;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

class NewsPostResource extends Resource
{
    use StaffResource;

    protected static ?string $model = NewsPost::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedNewspaper;

    protected static string|\UnitEnum|null $navigationGroup = 'Website';

    protected static ?string $navigationLabel = 'News';

    protected static ?string $modelLabel = 'news post';

    protected static ?int $navigationSort = 1;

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

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(3)->components([
            Section::make('Post')->columnSpan(2)->schema([
                Forms\Components\TextInput::make('title')
                    ->required()->maxLength(150)
                    ->live(onBlur: true)
                    ->afterStateUpdated(function (?string $state, Get $get, Set $set, string $operation) {
                        if ($operation === 'create' && blank($get('slug'))) {
                            $set('slug', NewsPost::uniqueSlug((string) $state));
                        }
                    }),
                Forms\Components\TextInput::make('slug')
                    ->label('Link')
                    ->prefix(url('/news') . '/')
                    ->maxLength(170)
                    ->regex('/^[a-z0-9]+(?:-[a-z0-9]+)*$/')
                    ->unique(NewsPost::class, 'slug', ignoreRecord: true)
                    ->helperText('Lowercase letters, numbers and dashes. Leave empty to create it from the title.'),
                Forms\Components\Textarea::make('summary')
                    ->rows(2)->maxLength(300)
                    ->helperText('Shown in the news list. Leave empty to use the start of the post.'),
                Forms\Components\MarkdownEditor::make('body')
                    ->required()
                    ->maxLength(60000)
                    ->toolbarButtons([
                        ['bold', 'italic', 'strike', 'link'],
                        ['heading', 'blockquote', 'bulletList', 'orderedList', 'table'],
                        ['attachFiles'],
                        ['undo', 'redo'],
                    ])
                    ->fileAttachmentsDisk('public')
                    ->fileAttachmentsDirectory('news/inline')
                    ->fileAttachmentsAcceptedFileTypes(['image/png', 'image/jpeg', 'image/webp', 'image/gif'])
                    ->fileAttachmentsMaxSize(4096)
                    ->helperText('Markdown. HTML is not allowed and is removed when the post is shown.'),
            ]),
            Section::make('Publishing')->columnSpan(1)->schema([
                Forms\Components\FileUpload::make('image_path')
                    ->label('Cover image')
                    ->image()
                    ->disk('public')
                    ->directory('news')
                    ->visibility('public')
                    ->acceptedFileTypes(['image/png', 'image/jpeg', 'image/webp'])
                    ->maxSize(4096)
                    ->helperText('Optional. Left empty, the post gets a cover made from the game art that fits its title. PNG, JPG or WebP, up to 4 MB, 1200 x 630 looks best.'),
                Forms\Components\Select::make('server')
                    ->label('Game server')
                    ->options(['all' => 'All servers'] + collect(config('genjutsu.servers'))->map(fn ($s) => $s['name'] . ' (' . $s['version'] . ')')->all())
                    ->default('all')->required()
                    ->helperText('The news page shows each server its own posts and the ones for all servers.'),
                Forms\Components\DateTimePicker::make('published_at')
                    ->label('Publish at')
                    ->seconds(false)
                    ->helperText('Empty = draft. A future date schedules the post.'),
                Forms\Components\Toggle::make('is_pinned')
                    ->label('Pin to the top of the news list'),
                Forms\Components\Toggle::make('share')
                    ->label('Share on Discord and Facebook')
                    ->default(true)
                    ->helperText('Posted to the Discord news channel when it is published and listed in the news RSS feed, which Zapier posts on the Facebook Page (Site Settings, Community).'),
                Forms\Components\Select::make('mail')
                    ->label('News e-mail')
                    ->options(['digest' => 'In the daily e-mail', 'now' => 'E-mail right away', 'none' => 'Do not e-mail'])
                    ->default('digest')->required()
                    ->disabled(fn (?NewsPost $record) => $record?->mailed_at !== null)
                    ->helperText(fn (?NewsPost $record) => $record?->mailed_at !== null
                        ? 'Already e-mailed.'
                        : 'Goes to players who turned on news e-mails. The daily e-mail goes out at ' . sprintf('%02d:00', (int) config('mailing.newsletter.hour', 18)) . ' server time.'),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('published_at', 'desc')
            ->modifyQueryUsing(fn ($query) => $query->with('shares'))
            ->columns([
                Tables\Columns\ImageColumn::make('cover')->label('')->state(fn (NewsPost $record): string => $record->imageUrl())->imageWidth(84)->imageHeight(44),
                Tables\Columns\TextColumn::make('title')->searchable()->limit(60)->weight('bold'),
                Tables\Columns\TextColumn::make('status')
                    ->state(fn (NewsPost $r): string => $r->published_at === null ? 'Draft' : ($r->published_at->isFuture() ? 'Scheduled' : 'Published'))
                    ->badge()
                    ->color(fn (string $state): string => match ($state) {
                        'Published' => 'success',
                        'Scheduled' => 'warning',
                        default => 'gray',
                    }),
                Tables\Columns\TextColumn::make('server')->label('Server')->badge()->color('gray')
                    ->formatStateUsing(fn (string $state): string => $state === 'all' ? 'All' : (string) config("genjutsu.servers.$state.name", $state)),
                Tables\Columns\IconColumn::make('source_key')->label('Auto')->boolean()->state(fn (NewsPost $r): bool => $r->source_key !== null)
                    ->tooltip('Posted automatically (event start, sale...)')->toggleable(),
                Tables\Columns\IconColumn::make('is_pinned')->label('Pinned')->boolean(),
                Tables\Columns\TextColumn::make('shared')->label('Shared')->badge()
                    ->state(fn (NewsPost $r): array => $r->shares->map(fn (SocialShare $s) => SocialShare::PLATFORMS[$s->platform] . ': ' . $s->status)->all())
                    ->color(fn (string $state): string => str_ends_with($state, 'sent') ? 'success' : (str_ends_with($state, 'failed') ? 'danger' : 'gray'))
                    ->placeholder('-')->toggleable(),
                Tables\Columns\TextColumn::make('published_at')->label('Publish date')->dateTime('d M Y H:i')->sortable()->placeholder('-'),
                Tables\Columns\TextColumn::make('author.username')->label('Author')->placeholder('-')->toggleable(),
            ])
            ->recordActions([
                Action::make('open')
                    ->label('Open')
                    ->icon(Heroicon::OutlinedArrowTopRightOnSquare)
                    ->url(fn (NewsPost $r): string => route('site.news.show', $r->slug), shouldOpenInNewTab: true)
                    ->visible(fn (NewsPost $r): bool => $r->isPublished()),
                Action::make('shareAgain')
                    ->label('Share again')
                    ->icon(Heroicon::OutlinedArrowPath)
                    ->color('warning')
                    ->visible(fn (NewsPost $r): bool => $r->shares->contains('status', 'failed'))
                    ->action(function (NewsPost $r): void {
                        $n = \App\Social\Social::retry($r->id);
                        \Filament\Notifications\Notification::make()->title("$n share(s) will be tried again within a minute")->success()->send();
                    }),
                EditAction::make(),
                DeleteAction::make(),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListNewsPosts::route('/'),
            'create' => Pages\CreateNewsPost::route('/create'),
            'edit' => Pages\EditNewsPost::route('/{record}/edit'),
        ];
    }
}
