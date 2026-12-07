<?php

namespace App\Social;

/** The platform asked us to slow down: try again after $seconds, without using up a try. */
final class RetryLater extends \RuntimeException
{
    public function __construct(public readonly int $seconds, string $message)
    {
        parent::__construct($message);
    }
}
