<?php

namespace App\Mailing;

use Symfony\Component\Mailer\Exception\TransportException;

/** The provider works but refused this one e-mail (bad address, bad content): not held against it. */
final class MessageRejected extends TransportException
{
}
