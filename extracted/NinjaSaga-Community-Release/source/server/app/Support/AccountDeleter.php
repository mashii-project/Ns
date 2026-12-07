<?php

namespace App\Support;

use App\Game\Support\Clans;
use App\Game\Support\GameDb;
use App\Models\AccountBan;
use App\Models\CheatSignal;
use App\Models\LoginEvent;
use App\Models\User;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Schema;

/**
 * Removes an account with its ninjas and everything that belongs to them in the game database
 * (items, pets, mails, friends, requests, chat, states, ledger). Past season results and battle
 * history stay: they are the season's record. A clan one of its ninjas led goes to the member who
 * won it the most reputation, or closes when nobody else is in it.
 */
final class AccountDeleter
{
    /** Game tables kept as they are (history of seasons and battles). */
    private const KEEP = ['characters', 'season_audits', 'season_entries', 'season_entry_users', 'season_findings', 'season_appeals',
        'pvp_season_results', 'clan_season_results', 'pvp_battles', 'clan_battles', 'pve_battles', 'event_runs', 'event_transitions'];

    /** Columns that hold a character id. */
    private const CHARACTER_COLUMNS = ['character_id', 'friend_id', 'from_character_id', 'to_character_id', 'sender_id', 'receiver_id'];

    /** @return array{characters: int, rows: int} */
    public static function delete(User $user): array
    {
        $chars = GameDb::table('characters')->where('user_id', $user->id)->pluck('id')->map(fn ($id) => (int) $id)->all();
        $rows = 0;
        GameDb::transaction(function () use ($user, $chars, &$rows) {
            if ($chars) {
                foreach (GameDb::table('clans')->whereIn('master_id', $chars)->get() as $clan) {
                    self::handOver($clan, $chars);
                }
            }
            $schema = Schema::connection('classic');
            foreach ($schema->getTables() as $t) {
                $table = (string) $t['name'];
                if (in_array($table, self::KEEP, true) || str_starts_with($table, 'sqlite_')) {
                    continue;
                }
                $cols = $schema->getColumnListing($table);
                foreach (self::CHARACTER_COLUMNS as $col) {
                    if ($chars && in_array($col, $cols, true)) {
                        $rows += GameDb::table($table)->whereIn($col, $chars)->delete();
                    }
                }
                if (in_array('user_id', $cols, true)) {
                    $rows += GameDb::table($table)->where('user_id', $user->id)->delete();
                }
            }
            $rows += GameDb::table('characters')->where('user_id', $user->id)->delete();
        });
        foreach ([CheatSignal::class, AccountBan::class, LoginEvent::class] as $model) {
            $model::where('user_id', $user->id)->delete();
        }
        $user->delete();   // its foreign keys remove the rest of its website records
        Log::notice('account removed', ['user' => $user->id, 'characters' => count($chars), 'rows' => $rows]);

        return ['characters' => count($chars), 'rows' => $rows];
    }

    /** The clan of a leaving master: to the member with the most reputation, or closed. */
    private static function handOver(object $clan, array $leaving): void
    {
        $next = GameDb::table('clan_members')->where('clan_id', $clan->id)->whereNotIn('character_id', $leaving)
            ->orderByDesc('reputation_gain')->orderBy('joined_at')->value('character_id');
        if ($next !== null) {
            GameDb::table('clans')->where('id', $clan->id)->update(['master_id' => $next]);
            Clans::history((int) $clan->id, 1000, 'The clan master left the game. The new clan master is ' . GameDb::table('characters')->where('id', $next)->value('name') . '.<br><br>');

            return;
        }
        foreach (['clan_members', 'clan_requests', 'clan_history'] as $table) {
            GameDb::table($table)->where('clan_id', $clan->id)->delete();
        }
        GameDb::table('clans')->where('id', $clan->id)->delete();
    }
}
