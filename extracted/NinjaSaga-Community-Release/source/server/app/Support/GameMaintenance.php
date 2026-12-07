<?php

namespace App\Support;

use App\Models\GameSession;

/**
 * Game maintenance: while it is on, the game pages show a notice, the game client's calls are
 * refused with the notice and live game sessions end (players are sent out of the game). The
 * website keeps working. Accounts on the allow list (staff testing) still play.
 * State: storage/app/game-maintenance.json {on, message, since, allow: [user ids]}.
 */
class GameMaintenance
{
    public const DEFAULT_MESSAGE = 'Genjutsu is under bug-fix maintenance. Your account and ninjas are safe. Please come back soon and watch the news for the update.';

    private static ?array $state = null;

    private static function file(): string
    {
        return storage_path('app/game-maintenance.json');
    }

    public static function state(): array
    {
        if (self::$state === null) {
            $raw = is_file(self::file()) ? json_decode((string) file_get_contents(self::file()), true) : null;
            self::$state = is_array($raw) ? $raw : ['on' => false];
        }

        return self::$state;
    }

    public static function on(): bool
    {
        return !empty(self::state()['on']);
    }

    /** Is the game closed for this account? */
    public static function blocks(?int $userId): bool
    {
        return self::on() && !in_array((int) $userId, array_map('intval', (array) (self::state()['allow'] ?? [])), true);
    }

    public static function message(): string
    {
        return (string) (self::state()['message'] ?? '') ?: self::DEFAULT_MESSAGE;
    }

    /** Turn on: ends every game session but the allowed accounts'. Returns the ended session count. */
    public static function start(?string $message = null, array $allow = []): int
    {
        self::write(['on' => true, 'message' => $message ?: self::DEFAULT_MESSAGE, 'since' => now()->toIso8601String(),
            'allow' => array_values(array_map('intval', $allow))]);

        return GameSession::when($allow, fn ($q) => $q->whereNotIn('user_id', $allow))->delete();
    }

    public static function stop(): void
    {
        self::write(['on' => false]);
    }

    private static function write(array $state): void
    {
        file_put_contents(self::file(), json_encode($state, JSON_PRETTY_PRINT), LOCK_EX);
        self::$state = $state;
    }
}
