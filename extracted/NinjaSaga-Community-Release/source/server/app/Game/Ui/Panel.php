<?php

namespace App\Game\Ui;

use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\Rewards;
use App\Models\Character;
use App\Models\User;

/**
 * A window of the patched client drawn from data (Panel.as gjUi*): the server sends what to show,
 * the client draws it and sends the button presses back (GjUi.open / GjUi.act). Ninja Sage
 * systems the 3.3 client has no panel for are written as one of these.
 *
 * view(): [
 *   'title' => 'Daily Gacha', 'info' => 'one line under the title', 'ends' => seconds left (0 none),
 *   'stats' => 'line on the right of the title',
 *   'tabs' => [['id' => 'prizes', 'label' => 'Prizes'], ...], 'tab' => current tab id,
 *   'cols' => cards per row (two rows a page; the client pages the rest),
 *   'cards' => [card(...)], 'actions' => [button(...)]   (bottom row)
 * ]
 */
abstract class Panel
{
    /** The panel's key in config gjui.panels (one class may serve several keys). */
    public string $key = '';

    public function __construct(protected Character $c, protected User $user) {}

    abstract public function title(): string;

    /** Can this character open it now (event running, level, ...)? */
    public function available(): bool
    {
        return true;
    }

    /** The panel's card in the Events window, or null to stay out of it. */
    public function hubCard(): ?array
    {
        return null;
    }

    abstract public function view(string $tab): array;

    /**
     * A button press. Returns ['granted' => Rewards::grant() result] for rewards, ['spent' => true]
     * after a payment without rewards, and/or ['message' => text shown to the player].
     */
    public function act(string $action, string $arg): array
    {
        throw new GameError('Invalid request.');
    }

    /** Free text for an action (a name, an announcement: GjUi.say); the panel checks and cleans it. */
    public function say(string $action, string $text): array
    {
        throw new GameError('Invalid request.');
    }

    // ---- helpers for views ---------------------------------------------------

    /** Icons of rewards: [{code, n}], code as the client's Toolkit.getDisplayData takes it. */
    protected function icons(array $rewards): array
    {
        return array_map(fn ($r) => self::icon((string) $r, (int) $this->c->gender), array_values($rewards));
    }

    public static function icon(string $r, int $gender): array
    {
        if (preg_match('/^(gold|tokens|token|xp|tp|sp)_?(\d+)$/', $r, $m)) {
            return ['code' => ($m[1] === 'tokens' ? 'token' : $m[1]) . $m[2], 'n' => 1];
        }
        [$id, $n] = Rewards::splitCount($r);
        if (str_starts_with($id, 'set') || str_starts_with($id, 'hair')) {
            $id = GameData::forGender($id, $gender) ?? $id;
        }

        return ['code' => $id, 'n' => $n];
    }

    protected function card(array $rewards, string $title, string $text = '', ?array $button = null, string $badge = ''): array
    {
        return ['items' => $this->icons($rewards), 'title' => $title, 'text' => $text, 'button' => $button, 'badge' => $badge];
    }

    /** color: green | gold | grey | blue; a grey button cannot be pressed. */
    protected function button(string $label, string $action = '', string $arg = '', string $confirm = '', string $color = 'green'): array
    {
        return ['label' => $label, 'action' => $action, 'arg' => $arg, 'confirm' => $confirm, 'color' => $action === '' ? 'grey' : $color];
    }

    /** A button that first asks the player for a number ($min..$max); it is sent as "arg-number" (or the number alone). */
    protected function askButton(string $label, string $action, string $arg, string $text, int $min, int $max, int $value = 0): array
    {
        $max = max($min, $max);

        return $this->button($label, $action, $arg) + ['ask' => ['text' => $text, 'min' => $min, 'max' => $max, 'value' => max($min, min($max, $value ?: $min))]];
    }

    protected function premium(): bool
    {
        return $this->user->isPremium();
    }

    /** Reward name for messages ("Ninja Assassin Clothing", "5,000 Gold"). */
    public static function rewardName(string $r, int $gender = 0): string
    {
        if (isset(\App\Game\Ui\Panels\Giveaway::MYSTERY[$r])) {
            return \App\Game\Ui\Panels\Giveaway::MYSTERY[$r][0];
        }
        if (preg_match('/^(gold|tokens|token|xp|tp|sp)_?(\d+)$/', $r, $m)) {
            return number_format((int) $m[2]) . ' ' . ['gold' => 'Gold', 'tokens' => 'Tokens', 'token' => 'Tokens', 'xp' => 'XP', 'tp' => 'TP', 'sp' => 'SS'][$m[1]];
        }
        [$id, $n] = Rewards::splitCount($r);
        if (str_starts_with($id, 'set') || str_starts_with($id, 'hair')) {
            $id = GameData::forGender($id, $gender) ?? $id;
        }
        $data = match (true) {
            str_starts_with($id, 'wpn') => GameData::weapon($id),
            str_starts_with($id, 'back') => GameData::backItem($id),
            str_starts_with($id, 'acsy') => GameData::accessory($id),
            str_starts_with($id, 'set') => GameData::bodySet($id, $gender),
            str_starts_with($id, 'hair') => GameData::hair($id),
            str_starts_with($id, 'skill') => GameData::skill($id),
            str_starts_with($id, 'item') => GameData::item($id),
            str_starts_with($id, 'pet') => GameData::pet($id),
            default => null,
        };
        $name = (string) ($data['name'] ?? $id);

        return $n > 1 ? "$name x$n" : $name;
    }

    /** Is a once-owned reward (gear but weapons, hair, skills) already owned? */
    protected function owns(string $r): bool
    {
        [$id] = Rewards::splitCount($r);
        if (preg_match('/^pet(\d+)$/', $id, $m)) {   // a pet the ninja already has
            return \App\Models\CharacterPet::where(['character_id' => $this->c->id, 'pet_id' => (int) $m[1]])->exists();
        }
        if (str_starts_with($id, 'set') || str_starts_with($id, 'hair')) {
            $id = GameData::forGender($id, (int) $this->c->gender) ?? $id;
        }
        $parsed = \App\Game\Support\Inventory::parse($id);

        return $parsed !== null && in_array($parsed[0], ['back', 'accessory', 'set', 'hair', 'skill'], true)
            && $this->c->inventory()->has($parsed[0], $parsed[1]);
    }

    /** Seconds until a timestamp (never negative). */
    protected static function left(?\DateTimeInterface $end): int
    {
        return $end ? max(0, $end->getTimestamp() - time()) : 0;
    }
}
