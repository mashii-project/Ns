<?php

namespace App\Game\Amf;

use App\Game\Support\ClientHash;
use App\Models\Character;
use App\Models\GameSession;
use App\Models\User;

/**
 * Everything one AMF call knows about its caller: the raw arguments, the
 * session (when the call is authenticated), the account and the active character.
 */
final class Context
{
    public ?GameSession $session = null;
    public ?User $user = null;
    public ?Character $character = null;

    public function __construct(
        public readonly string $target,
        public readonly array $args,
        public readonly ?string $ip,
    ) {
    }

    public function sessionKey(): string
    {
        return (string) $this->session?->session_key;
    }

    public function hash(string $data): string
    {
        return ClientHash::make($this->sessionKey(), $data);
    }

    /**
     * Is $given the client's checksum of $data? A wrong one comes from a forged or changed request:
     * an anti-cheat signal (a flag only when the data has non-ASCII text the hashes may disagree on).
     */
    public function signed(string $data, mixed $given): bool
    {
        if (hash_equals($this->hash($data), (string) $given)) {
            return true;
        }
        if ($this->user !== null) {
            \App\Support\AntiCheat::signal((int) $this->user->id, $this->character?->id, 'bad_checksum',
                preg_match('/[^\x00-\x7F]/', $data) ? 0 : 1, ['call' => mb_substr($this->target, 0, 60)]);
        }

        return false;
    }

    public function user(): User
    {
        return $this->user ?? throw new GameError('Session expired.');
    }

    public function character(): Character
    {
        return $this->character ?? throw new GameError('No character selected.');
    }

    // ---- argument helpers (arguments come straight from the client: validate everything) ----

    public function arg(int $i, mixed $default = null): mixed
    {
        return $this->args[$i] ?? $default;
    }

    public function int(int $i, int $min = PHP_INT_MIN, int $max = PHP_INT_MAX): int
    {
        $v = $this->args[$i] ?? null;
        if (is_string($v) && preg_match('/^-?\d{1,18}$/', $v)) {
            $v = (int) $v;
        } elseif (is_float($v) && floor($v) == $v) {
            $v = (int) $v;
        }
        if (!is_int($v) || $v < $min || $v > $max) {
            throw new GameError('Invalid request.');
        }

        return $v;
    }

    public function str(int $i, int $maxLength = 255, ?string $pattern = null): string
    {
        $v = $this->args[$i] ?? null;
        if (is_int($v) || is_float($v)) {
            $v = ClientHash::str($v);
        }
        if (!is_string($v) || mb_strlen($v) > $maxLength || ($pattern !== null && !preg_match($pattern, $v))) {
            throw new GameError('Invalid request.');
        }

        return $v;
    }

    public function list(int $i, int $maxItems = 100): array
    {
        $v = $this->args[$i] ?? null;
        if ($v instanceof \stdClass) {
            $v = (array) $v;
        }
        if (!is_array($v) || count($v) > $maxItems) {
            throw new GameError('Invalid request.');
        }

        return array_values($v);
    }

    /** An AMF object argument (decoded as stdClass) as an array; [] when it is not one. */
    public function object(int $i): array
    {
        $v = $this->args[$i] ?? null;
        if ($v instanceof \stdClass) {
            $v = (array) $v;
        }

        return is_array($v) ? $v : [];
    }

    public function bool(int $i): bool
    {
        return (bool) ($this->args[$i] ?? false);
    }
}
