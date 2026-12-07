<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Support\State;
use App\Models\Character;
use App\Models\CharacterFriend;
use Illuminate\Support\Facades\DB;

/**
 * The in-game friend bar. The original game read Facebook friends; here the
 * friends are the character's friends from the Genjutsu friend system (added on
 * the website). The client's "uid" of a friend is the friend's character id.
 * (Calls keep their original FacebookService.* names.)
 */
class FriendService
{
    public const MAX_LISTED = 500;

    /** FacebookService.getFriendList(key) -> { me, friend_list: [{id, name, pic}] }  (client patch SNS) */
    public function getFriendList(Context $ctx): array
    {
        $c = $ctx->character();
        $friends = Character::whereIn('id', CharacterFriend::where('character_id', $c->id)->limit(self::MAX_LISTED)->pluck('friend_id'))
            ->notBanned()
            ->get(['id', 'name']);

        return [
            'status' => 1,
            'me' => ['id' => (string) $c->id, 'name' => (string) $c->name, 'pic' => ''],
            'friend_list' => $friends->map(fn ($f) => ['id' => (string) $f->id, 'name' => (string) $f->name, 'pic' => ''])->values()->all(),
        ];
    }

    /** FacebookService.getFriendsData(key, "'12','40',...") -> result: character rows for the friend bar */
    public function getFriendsData(Context $ctx): array
    {
        $c = $ctx->character();
        preg_match_all("/'(\\d{1,12})'/", $ctx->str(1, 20000), $m);
        $ids = array_slice(array_unique(array_map('intval', $m[1])), 0, self::MAX_LISTED + 1);
        $allowed = CharacterFriend::where('character_id', $c->id)->whereIn('friend_id', $ids)->pluck('friend_id')->all();
        $allowed[] = (int) $c->id;

        return ['status' => 1, 'result' => self::rows($c, $allowed)];
    }

    /** FacebookService.getRecruitRecord(key, "'12','40',...") -> result: friends for the Mission Room party list */
    public function getRecruitRecord(Context $ctx): array
    {
        $c = $ctx->character();
        preg_match_all("/'(\d{1,12})'/", $ctx->str(1, 20000), $m);
        $ids = array_slice(array_unique(array_map('intval', $m[1])), 0, self::MAX_LISTED);
        $friends = CharacterFriend::where('character_id', $c->id)->whereIn('friend_id', $ids)->pluck('friend_id')->all();

        return ['status' => 1, 'result' => self::rows($c, $friends)];
    }

    /** Friend bar rows (Rank.updateFrdList). */
    public static function rows(Character $me, array $characterIds): array
    {
        $recruited = State::get($me->id, 'recruit.today', []);
        $challenged = State::get($me->id, 'challenge.rewarded', []);
        $today = now(config('genjutsu.game_timezone'))->toDateString();
        if (($recruited['date'] ?? null) !== $today) {
            $recruited = ['date' => $today, 'ids' => []];
        }

        return Character::with('user:id,account_type,emblem_expires_at')
            ->whereIn('id', $characterIds)->get()
            ->map(fn (Character $f) => [
                'source_id' => (string) $f->id,
                'character_id' => (int) $f->id,
                'character_name' => (string) $f->name,
                'character_level' => (int) $f->level,
                'character_xp' => (int) $f->xp,
                'character_gender' => (int) $f->gender,
                'character_rank' => (int) $f->rank,
                'account_type' => $f->user?->gameAccountType() ?? 1,
                'recruit_last_time' => in_array((int) $f->id, $recruited['ids'], true) ? time() : null,
                'challenge_last_time' => $challenged[(int) $f->id] ?? 0,
                'server_time' => time(),
            ])->values()->all();
    }
}
