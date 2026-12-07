<?php

namespace App\Filament\Resources\Users\Schemas;

use App\Models\User;
use Filament\Forms\Components\DateTimePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Illuminate\Validation\Rules\Unique;

class UserForm
{
    /** An old Free Token balance, if any is left (Free Tokens were retired on 2026-11-22). */
    private static function freeTokens(?User $record): string
    {
        if ($record === null) {
            return '';
        }
        $s = \App\Support\FreeTokens::summary((int) $record->id);
        if ($s['balance'] <= 0) {
            return '';   // retired 2026-11-22
        }

        return ' Free Tokens: ' . number_format($s['balance'])
            . ($s['ends'] ? ' (next end ' . \App\Support\FreeTokens::date($s['ends']) . ' game time)' : '') . '.';
    }

    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                TextInput::make('username')
                    ->required()->maxLength(30)->regex('/^[A-Za-z0-9_.]{3,30}$/')
                    ->unique(ignoreRecord: true, modifyRuleUsing: fn (Unique $rule) => $rule)
                    ->helperText('Letters, numbers, dot and underscore (the game login name).'),
                TextInput::make('name')
                    ->required()->maxLength(80),
                TextInput::make('email')
                    ->label('Email address')
                    ->email()->required()->maxLength(190)
                    ->unique(ignoreRecord: true),
                Select::make('account_type')
                    ->label('Account')
                    ->options([
                        User::TYPE_FREE => 'Free user',
                        User::TYPE_EMBLEM => 'Ninja Emblem',
                    ])
                    ->required()->live()
                    ->default(User::TYPE_FREE),
                DateTimePicker::make('emblem_expires_at')
                    ->label('Ninja Emblem until')->seconds(false)
                    ->visible(fn (Get $get): bool => (int) $get('account_type') === User::TYPE_EMBLEM)
                    ->helperText(fn (?User $record): string => 'Empty = never expires.'
                        . ($record?->emblem_trial_at ? ' Free trial taken ' . $record->emblem_trial_at->format('j M Y') . '.' : '')),
                TextInput::make('tokens')
                    ->required()->numeric()->integer()->minValue(0)->maxValue(100000000)
                    ->default(0)
                    ->helperText(fn (?User $record): string => 'Changes are written to the token ledger.' . self::freeTokens($record)),
                DateTimePicker::make('email_verified_at')
                    ->label('E-mail verified at')
                    ->helperText('Empty = not verified (the player cannot sign in).'),
                Select::make('role')
                    ->label('Staff role')
                    ->options([
                        User::ROLE_PLAYER => 'Player',
                        User::ROLE_SUPPORT => 'Support (answers tickets)',
                        User::ROLE_MODERATOR => 'Moderator (chat, bans, news)',
                        User::ROLE_ADMIN => 'Admin (game settings, items, players)',
                        User::ROLE_SUPERADMIN => 'Super admin (everything, site settings)',
                    ])
                    ->helperText('Two-step sign-in is optional; each member can turn it on in the site Settings page.')
                    ->visibleOn('edit')
                    ->visible(fn (): bool => auth()->user()?->hasRoleAtLeast(User::ROLE_SUPERADMIN) ?? false)
                    ->disabled(fn (?User $record): bool => $record !== null && auth()->user()?->is($record))
                    ->dehydrated(fn (?User $record): bool => !($record !== null && auth()->user()?->is($record))),
                TextInput::make('password')
                    ->label(fn (string $operation): string => $operation === 'edit' ? 'New password' : 'Password')
                    ->password()->revealable()->minLength(8)->maxLength(200)
                    ->required(fn (string $operation): bool => $operation === 'create')
                    ->dehydrated(fn (?string $state): bool => filled($state))
                    ->helperText(fn (string $operation): ?string => $operation === 'edit' ? 'Leave empty to keep the current password.' : null),
            ]);
    }
}
