<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Model;

/**
 * One news e-mail to the players who turned them on (App\Mailing\Newsletter): the daily e-mail,
 * a post sent right away, or one sent by staff. Sent in user id order; last_user_id is how far it got.
 */
class NewsMailing extends Model
{
    use UsesWebsiteDatabase;

    public const KINDS = ['digest' => 'Daily e-mail', 'post' => 'Right away', 'manual' => 'Sent by staff'];

    protected $fillable = ['kind', 'day', 'subject', 'post_ids', 'status', 'recipients', 'sent', 'failed', 'last_user_id', 'retries', 'last_error', 'created_by', 'finished_at'];

    protected function casts(): array
    {
        return ['post_ids' => 'array', 'day' => 'date', 'finished_at' => 'datetime'];
    }

    /** Its posts in the mailing's order (posts removed since are left out). */
    public function posts(): Collection
    {
        $ids = array_map('intval', (array) $this->post_ids);
        $posts = NewsPost::whereIn('id', $ids)->get()->keyBy('id');

        return new Collection(array_values(array_filter(array_map(fn (int $id) => $posts[$id] ?? null, $ids))));
    }
}
