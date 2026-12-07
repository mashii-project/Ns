<?php

namespace App\Support;

use App\Game\Support\GameDb;
use App\Models\Character;
use App\Models\CharacterFriend;
use App\Models\FriendRequest;
use App\Models\User;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;

/**
 * Friends on the website. Same rules and tables as the in-game friend list
 * (friends are per character; requests wait until the other side accepts).
 */
class Friends
{
    /** Characters that can be shown to other players (not banned, not staff test chars). */
    private static function visible(): Builder
    {
        return Character::query()->notBanned();
    }

    /** @return array{0: bool, 1: string} [ok, message] */
    public static function request(Character $me, int $targetId): array
    {
        if ($me->id === $targetId) {
            return [false, 'You cannot add yourself.'];
        }

        $target = self::visible()->find($targetId);
        if (!$target) {
            return [false, 'Player not found.'];
        }
        if ($target->user_id === $me->user_id) {
            return [false, 'That is one of your own characters.'];
        }
        if (CharacterFriend::where('character_id', $me->id)->where('friend_id', $target->id)->exists()) {
            return [false, 'You are already friends.'];
        }
        if (CharacterFriend::where('character_id', $me->id)->count() >= self::limit($me->user)) {
            return [false, 'Your friend list is full.'];
        }

        // They already asked us: accept straight away.
        if (FriendRequest::where('to_character_id', $me->id)->where('from_character_id', $target->id)->exists()) {
            return self::accept($me, $target->id);
        }
        if (FriendRequest::where('to_character_id', $target->id)->where('from_character_id', $me->id)->exists()) {
            return [false, 'Friend request already sent.'];
        }

        FriendRequest::create(['to_character_id' => $target->id, 'from_character_id' => $me->id]);

        return [true, 'Friend request sent to ' . $target->name . '.'];
    }

    /** @return array{0: bool, 1: string} */
    public static function accept(Character $me, int $requesterId): array
    {
        $request = FriendRequest::where('to_character_id', $me->id)->where('from_character_id', $requesterId)->first();
        if (!$request) {
            return [false, 'Friend request not found.'];
        }
        if (CharacterFriend::where('character_id', $me->id)->count() >= self::limit($me->user)) {
            return [false, 'Your friend list is full.'];
        }

        GameDb::transaction(function () use ($me, $requesterId, $request) {
            CharacterFriend::firstOrCreate(['character_id' => $me->id, 'friend_id' => $requesterId]);
            CharacterFriend::firstOrCreate(['character_id' => $requesterId, 'friend_id' => $me->id]);
            $request->delete();
        });

        $name = Character::whereKey($requesterId)->value('name');

        return [true, 'You and ' . $name . ' are now friends.'];
    }

    public static function decline(Character $me, int $requesterId): void
    {
        FriendRequest::where('to_character_id', $me->id)->where('from_character_id', $requesterId)->delete();
    }

    public static function remove(Character $me, int $friendId): void
    {
        GameDb::transaction(function () use ($me, $friendId) {
            CharacterFriend::where('character_id', $me->id)->where('friend_id', $friendId)->delete();
            CharacterFriend::where('character_id', $friendId)->where('friend_id', $me->id)->delete();
        });
    }

    public static function friends(Character $me): Collection
    {
        $ids = CharacterFriend::where('character_id', $me->id)->pluck('friend_id');

        return Character::whereIn('id', $ids)->orderByDesc('level')->get(['id', 'name', 'level', 'rank', 'updated_at']);
    }

    public static function requests(Character $me): Collection
    {
        $ids = FriendRequest::where('to_character_id', $me->id)->latest()->pluck('from_character_id');

        return Character::whereIn('id', $ids)->get(['id', 'name', 'level', 'rank']);
    }

    /** @return array<int> ids that should not be suggested */
    private static function excluded(Character $me): array
    {
        return array_unique(array_merge(
            Character::where('user_id', $me->user_id)->pluck('id')->all(),
            CharacterFriend::where('character_id', $me->id)->pluck('friend_id')->all(),
            FriendRequest::where('from_character_id', $me->id)->pluck('to_character_id')->all(),
            FriendRequest::where('to_character_id', $me->id)->pluck('from_character_id')->all(),
        ));
    }

    /** Recently active players close to my level. */
    public static function recommendations(Character $me, int $limit = 12): Collection
    {
        return self::visible()
            ->whereNotIn('id', self::excluded($me))
            ->whereBetween('level', [max(1, $me->level - 15), $me->level + 15])
            ->orderByDesc('updated_at')
            ->limit($limit)
            ->get(['id', 'name', 'level', 'rank']);
    }

    /** Search by character name or id. */
    public static function search(Character $me, string $query, int $limit = 20): Collection
    {
        $query = trim($query);
        if ($query === '') {
            return collect();
        }

        $q = self::visible()->whereKeyNot($me->id);
        if (ctype_digit($query)) {
            $q->where(fn ($w) => $w->whereKey((int) $query)->orWhere('name', 'like', addcslashes($query, '%_\\') . '%'));
        } else {
            $q->where('name', 'like', '%' . addcslashes($query, '%_\\') . '%');
        }

        return $q->orderByDesc('level')->limit($limit)->get(['id', 'name', 'level', 'rank']);
    }

    /** Relationship of $me to each id: friend | sent | received | null */
    public static function relations(Character $me, Collection $ids): array
    {
        $ids = $ids->all();
        $out = [];
        foreach (CharacterFriend::where('character_id', $me->id)->whereIn('friend_id', $ids)->pluck('friend_id') as $id) {
            $out[$id] = 'friend';
        }
        foreach (FriendRequest::where('from_character_id', $me->id)->whereIn('to_character_id', $ids)->pluck('to_character_id') as $id) {
            $out[$id] ??= 'sent';
        }
        foreach (FriendRequest::where('to_character_id', $me->id)->whereIn('from_character_id', $ids)->pluck('from_character_id') as $id) {
            $out[$id] ??= 'received';
        }

        return $out;
    }

    public static function limit(User $user): int
    {
        return (int) (config('game.friends.limit')[$user->isPremium() ? 1 : 0] ?? 100);
    }
}
