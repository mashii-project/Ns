<?php

namespace App\Filament\Resources\ActivityPosts;

use App\Filament\Concerns\StaffResource;
use App\Models\ActivityPost;
use App\Models\User;
use BackedEnum;
use Filament\Actions\BulkActionGroup;
use Filament\Actions\DeleteAction;
use Filament\Actions\DeleteBulkAction;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Model;

/** Moderation of the website Activity feed. Posts are created by the game. */
class ActivityPostResource extends Resource
{
    use StaffResource;

    protected static ?string $model = ActivityPost::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedRss;

    protected static string|\UnitEnum|null $navigationGroup = 'Website';

    protected static ?string $navigationLabel = 'Activity feed';

    protected static ?string $modelLabel = 'activity post';

    protected static ?int $navigationSort = 2;

    protected static function viewRole(): string
    {
        return User::ROLE_MODERATOR;
    }

    protected static function deleteRole(): string
    {
        return User::ROLE_MODERATOR;
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function canEdit(Model $record): bool
    {
        return false;
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                Tables\Columns\TextColumn::make('created_at')->label('When')->since()->sortable(),
                Tables\Columns\TextColumn::make('character.name')->label('Character')->searchable(),
                Tables\Columns\TextColumn::make('type')->badge(),
                Tables\Columns\TextColumn::make('message')->wrap()->limit(90)->searchable(),
                Tables\Columns\TextColumn::make('reward')->placeholder('-'),
                Tables\Columns\TextColumn::make('claims')->formatStateUsing(fn ($state, ActivityPost $r) => $state . '/' . $r->max_claims),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('type')->options(ActivityPost::TYPES),
            ])
            ->recordActions([DeleteAction::make()])
            ->toolbarActions([BulkActionGroup::make([DeleteBulkAction::make()])]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListActivityPosts::route('/'),
        ];
    }
}
