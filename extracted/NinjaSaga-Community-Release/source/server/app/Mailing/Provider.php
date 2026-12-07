<?php

namespace App\Mailing;

use Symfony\Component\Mime\Email;

/** One outside mail provider (App\Mailing\Providers keeps them in order). */
interface Provider
{
    /**
     * Sends one e-mail and returns the provider's message id (or null). Throws MessageRejected when
     * the provider refuses this message (a bad address, say) and anything else when the provider
     * itself fails (keys, limits, outage): only those count against it.
     */
    public function send(Email $email): ?string;

    /** Checks the keys without sending anything; returns what the provider said, throws when it fails. */
    public function check(): string;
}
