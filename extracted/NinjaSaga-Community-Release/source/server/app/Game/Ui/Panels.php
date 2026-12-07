<?php

namespace App\Game\Ui;

use App\Game\Amf\GameError;
use App\Models\Character;
use App\Models\User;

/** The server-drawn windows (config gjui.panels). */
final class Panels
{
    /** @return array<string, Panel> */
    public static function all(Character $c, User $user): array
    {
        $out = [];
        foreach ((array) config('gjui.panels') as $key => $class) {
            $out[$key] = new $class($c, $user);
            $out[$key]->key = (string) $key;
        }

        return $out;
    }

    public static function get(string $key, Character $c, User $user): Panel
    {
        $class = config("gjui.panels.$key") ?? throw new GameError('This feature is not available yet.');

        $panel = new $class($c, $user);
        $panel->key = $key;

        return $panel;
    }
}
