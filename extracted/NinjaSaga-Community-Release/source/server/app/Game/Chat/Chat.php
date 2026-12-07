<?php

namespace App\Game\Chat;

use App\Game\Support\GameDb;
use App\Models\Character;
use App\Models\CharacterFriend;
use App\Models\FriendRequest;
use App\Support\Friends;
use Illuminate\Support\Collection;

/**
 * In-game chat (Global / Clan / Friends PM). pvp-server carries the messages live; this
 * side answers who a player is, keeps every message for history and moderation, and
 * handles friend requests sent from the chat.
 */
class Chat
{
    public const CHANNELS = ['global', 'clan', 'pm'];

    public static function cfg(): array
    {
        return (array) config('game.chat', []);
    }

    /** What the chat needs about a signed-in character. */
    public static function profile(Character $c): array
    {
        $user = $c->user;
        $clan = GameDb::table('clan_members as m')->join('clans as c', 'c.id', '=', 'm.clan_id')
            ->where('m.character_id', $c->id)->first(['c.id', 'c.name']);

        return [
            'id' => (int) $c->id,
            'name' => (string) $c->name,
            'level' => (int) $c->level,
            'rank' => (int) $c->rank,
            'premium' => (bool) $user?->isPremium(),
            'staff' => (bool) $user?->isStaff(),
            'clanId' => $clan ? (int) $clan->id : 0,
            'clanName' => $clan ? (string) $clan->name : '',
            'mutedUntil' => $user?->isChatMuted() ? $user->chat_muted_until->getTimestamp() : 0,
            'friends' => self::friendIds($c->id),
        ];
    }

    /** @return int[] */
    public static function friendIds(int $characterId): array
    {
        return CharacterFriend::where('character_id', $characterId)->pluck('friend_id')->map(fn ($v) => (int) $v)->all();
    }

    /** The friend list as the chat shows it: [{id, name, level}] (online flags are pvp-server's). */
    public static function friends(int $characterId): array
    {
        $ids = self::friendIds($characterId);

        return Character::whereIn('id', $ids)->notBanned()->orderByDesc('level')->limit(200)->get(['id', 'name', 'level'])
            ->map(fn ($f) => ['id' => (int) $f->id, 'name' => (string) $f->name, 'level' => (int) $f->level])->values()->all();
    }

    /**
     * Stores messages sent through pvp-server; returns their ids in the same order.
     *
     * @param  array<int, array{channel: string, from: int, to?: int, clanId?: int, text: string}>  $messages
     * @return int[]
     */
    public static function log(array $messages): array
    {
        $ids = [];
        foreach (array_slice($messages, 0, 50) as $m) {
            $channel = (string) ($m['channel'] ?? '');
            $text = mb_substr(trim((string) ($m['text'] ?? '')), 0, 200);
            if (!in_array($channel, self::CHANNELS, true) || $text === '' || (int) ($m['from'] ?? 0) <= 0) {
                $ids[] = 0;
                continue;
            }
            $ids[] = (int) GameDb::table('chat_messages')->insertGetId([
                'channel' => $channel,
                'clan_id' => $channel === 'clan' ? (int) ($m['clanId'] ?? 0) : null,
                'from_character_id' => (int) $m['from'],
                'to_character_id' => $channel === 'pm' ? (int) ($m['to'] ?? 0) : null,
                'text' => $text,
                'created_at' => now(),
            ]);
        }

        return $ids;
    }

    /**
     * The last messages of a channel, oldest first: global, a clan's, or the private talk
     * between two characters.
     */
    public static function history(string $channel, int $a = 0, int $b = 0, int $limit = 30): array
    {
        $q = GameDb::table('chat_messages as m')->join('characters as c', 'c.id', '=', 'm.from_character_id')
            ->whereNull('m.deleted_at')->where('m.channel', $channel);
        if ($channel === 'clan') {
            $q->where('m.clan_id', $a);
        } elseif ($channel === 'pm') {
            $q->where(fn ($w) => $w->where(fn ($x) => $x->where('m.from_character_id', $a)->where('m.to_character_id', $b))
                ->orWhere(fn ($x) => $x->where('m.from_character_id', $b)->where('m.to_character_id', $a)));
        }
        $rows = $q->orderByDesc('m.id')->limit(max(1, min(100, $limit)))
            ->get(['m.id', 'm.channel', 'm.clan_id', 'm.from_character_id', 'm.to_character_id', 'm.text', 'm.created_at', 'c.name', 'c.level']);

        return self::present($rows->reverse()->values());
    }

    private static function present(Collection $rows): array
    {
        return $rows->map(fn ($r) => [
            'id' => (int) $r->id,
            'channel' => (string) $r->channel,
            'from' => ['id' => (int) $r->from_character_id, 'name' => (string) $r->name, 'level' => (int) $r->level],
            'to' => $r->to_character_id ? (int) $r->to_character_id : 0,
            'text' => (string) $r->text,
            'time' => strtotime((string) $r->created_at),
        ])->all();
    }

    /** A friend request from the chat: same rules as the website's. @return array{0: bool, 1: string} */
    public static function friendRequest(int $fromId, int $toId): array
    {
        $me = Character::with('user')->find($fromId);
        if (!$me) {
            return [false, 'Player not found.'];
        }

        return Friends::request($me, $toId);
    }

    /** Whether the target already asked the sender (so a "+" accepts). */
    public static function hasRequestFrom(int $me, int $other): bool
    {
        return FriendRequest::where('to_character_id', $me)->where('from_character_id', $other)->exists();
    }

    /** Staff removed a message (admin panel). */
    public static function delete(int $id, ?int $staffUserId = null): bool
    {
        return GameDb::table('chat_messages')->where('id', $id)->whereNull('deleted_at')
            ->update(['deleted_at' => now(), 'deleted_by' => $staffUserId]) > 0;
    }

    /** Tells pvp-server (same machine) about a moderation action, so it applies at once. */
    public static function notifyServer(string $action, array $body): void
    {
        $cfg = (array) config('game.chat');
        $url = rtrim((string) ($cfg['server_url'] ?? 'http://127.0.0.1:3000'), '/') . '/internal/chat/' . $action;
        try {
            \Illuminate\Support\Facades\Http::timeout(3)
                ->withHeaders(['X-Internal-Secret' => (string) config('game.pvp.internal_secret')])
                ->post($url, $body);
        } catch (\Throwable $e) {
            report($e);
        }
    }
}
