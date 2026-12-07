<?php

namespace App\Game\Amf;

use RuntimeException;

/**
 * A refused game action. The gateway turns it into the client's error reply:
 * { status: 0, error: <code or message> } unless a custom payload is given.
 */
class GameError extends RuntimeException
{
    public function __construct(string $message = 'Request failed.', public readonly ?array $payload = null)
    {
        parent::__construct($message);
    }

    /** Reply with an arbitrary payload (some screens expect their own error shape). */
    public static function reply(array $payload): self
    {
        return new self((string) ($payload['error'] ?? 'Request failed.'), $payload);
    }

    public function toPayload(): array
    {
        return $this->payload ?? ['status' => 0, 'error' => $this->getMessage()];
    }
}
