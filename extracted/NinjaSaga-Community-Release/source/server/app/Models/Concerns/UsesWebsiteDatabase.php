<?php

namespace App\Models\Concerns;

/**
 * Website data (accounts, payments, news, support) lives on the default connection,
 * shared by every game server. The connection is named explicitly so relations from
 * game models (Character->user on the classic connection) still reach this database.
 */
trait UsesWebsiteDatabase
{
    public function getConnectionName(): ?string
    {
        return $this->connection ?? config('database.default');
    }
}
