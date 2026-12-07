<?php

namespace App\Payments;

use RuntimeException;

/** A provider turned a payment down for a reason the player can fix (the message says how). */
class PaymentRefused extends RuntimeException
{
}
