<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\BattleGuard;
use App\Game\Support\CharacterPresenter;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\CharacterFriend;
use App\Models\CharacterPet;

/**
 * Mission Room party: hired NPCs, recruited friends and character profiles
 * (also used by "challenge friend" and the rank/profile views).
 *
 * A hired NPC stays in the party (characters.active_npc) until the next mission
 * is finished, the same as the client's Mission.removePartyNpc().
 */
class RecruitService
{
    public const PARTY_SIZE = 2;

    /** CharacterDAO.recruitNpc(key, npcId, clientBalance) -> {npc_id, signature} */
    public function recruitNpc(Context $ctx): array
    {
        $c = $ctx->character();
        $npcId = $ctx->int(1, 1, 99);
        $balance = $ctx->int(2, 0);
        $npc = GameData::get('npcs')[(string) $npcId] ?? throw new GameError('Unknown ninja.');
        if ((int) $npc['level'] > self::npcTier((int) $c->level)) {
            throw new GameError('Your level is too low to hire this ninja.');
        }
        // 3.3 shows every error reply as a lost connection (Main.onError locks the game), so a party
        // the client no longer shows must never answer with an error. The client empties its party
        // after a won boss battle (Battle.as: Main.removePartyNpc) and on reloads only restores
        // character_npc: a ninja still hired here is the same hire again, free, and old_recruit
        // tells Main.setNpcParty not to take the price off the client's token figure.
        $party = self::activeNpcs($c);
        if (in_array($npcId, $party, true)) {
            return ['status' => 1, 'npc_id' => $npcId, 'old_recruit' => true, 'signature' => $ctx->hash((string) (1 + $npcId + $balance))];
        }
        if (count($party) >= self::PARTY_SIZE) {
            // ninjas the client no longer shows: the oldest make room for the new hire
            $party = array_slice($party, count($party) - self::PARTY_SIZE + 1);
        }

        GameDb::transaction(function () use ($c, $npc, $npcId, $party) {
            Wallet::spend($c, 0, (int) $npc['token'], 'npc.hire.' . $npcId);
            $party[] = $npcId;
            $c->forceFill(['active_npc' => implode(',', $party)])->save();
        });

        // Main.setNpcParty: getHash(status + npc_id + balance) — numbers, so the client adds them.
        return ['status' => 1, 'npc_id' => $npcId, 'signature' => $ctx->hash((string) (1 + $npcId + $balance))];
    }

    /**
     * The highest NPC level a character may hire (RecruitFriends_2: up to level 20 the level-20
     * ninjas, then 40, 60 and 80 by brackets), not the character's own level.
     */
    public static function npcTier(int $level): int
    {
        return match (true) {
            $level <= 20 => 20,
            $level <= 40 => 40,
            $level <= 60 => 60,
            default => 80,
        };
    }

    /**
     * FacebookService.payToRecruit(key, friendCharacterId)
     * Price from Main.recruitFriendPrice: gold for friends up to your level, tokens above it.
     * Free accounts can recruit each friend once per game day.
     */
    public function payToRecruit(Context $ctx): array
    {
        $c = $ctx->character();
        $friendId = $ctx->int(1, 1);
        $friend = $this->friend($c, $friendId);
        $premium = $ctx->user()->isPremium();
        $today = now(config('genjutsu.game_timezone'))->toDateString();

        $reply = ['status' => 1];
        GameDb::transaction(function () use ($c, $friend, $premium, $today, &$reply) {
            $recruited = State::get($c->id, 'recruit.today', []);
            if (($recruited['date'] ?? null) !== $today) {
                $recruited = ['date' => $today, 'ids' => []];
            }
            if (!$premium && in_array((int) $friend->id, $recruited['ids'], true)) {
                $reply['failreason'] = 'resting';

                return;
            }
            [$gold, $tokens] = self::recruitPrice((int) $c->level, (int) $friend->level);
            Wallet::spend($c, $gold, $tokens, 'recruit.friend');
            $recruited['ids'][] = (int) $friend->id;
            $recruited['ids'] = array_values(array_unique($recruited['ids']));
            State::put($c->id, 'recruit.today', $recruited);
            DailyTaskService::progress($c, DailyTaskService::RECRUIT);
        });

        return $reply;
    }

    /** FacebookService.saveRecruitRecord(key, sourceId, characterId, level) — already recorded by payToRecruit. */
    public function saveRecruitRecord(Context $ctx): array
    {
        $ctx->character();

        return ['status' => 1];
    }

    /**
     * CharacterDAO.getCharacterProfileById(key, characterId, skipHash) -> result: raw character, pet_data
     * Used for recruited friends, friend challenges, profiles and "fight yourself" missions.
     */
    public function getCharacterProfileById(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->int(1, 1);
        $target = (int) $c->id === $id ? $c : Character::whereKey($id)->notBanned()->first();
        if (!$target) {
            throw new GameError('Character not found.');
        }
        $pet = CharacterPet::where('character_id', $target->id)->where('equipped', true)->first();
        // ChallengeFriend asks without the third argument: the friend battle starts now.
        // A clan battle loads its defenders the same way; that must not replace the clan battle.
        if ($ctx->arg(2) === null && $target !== $c && $this->isFriend($c, (int) $target->id) && !$this->isClanDefender($c, (int) $target->id)) {
            BattleGuard::start($c, 'challenge', $target->id . ':' . (int) $target->level);
        }

        return [
            'status' => 1,
            'result' => CharacterPresenter::raw($target, $ctx->sessionKey(), false),
            'pet_data' => $pet ? CharacterPresenter::pet($pet) : null,
        ];
    }

    /** FacebookService.getChallengeRecord(key, "'12','40',...") -> result: friends with challenge_last_time */
    public function getChallengeRecord(Context $ctx): array
    {
        return app(FriendService::class)->getRecruitRecord($ctx);
    }

    /** FacebookService.saveChallengeRecord(key, friendUid, enemyCharacterId, "win"|"lose"|"run") */
    public function saveChallengeRecord(Context $ctx): array
    {
        $c = $ctx->character();
        $enemy = $ctx->int(2, 1);
        $battle = BattleGuard::peek($c);
        if ($battle && $battle['kind'] === 'challenge' && (int) $battle['ref'] === $enemy && empty($battle['counted'])) {
            BattleGuard::tag($c, 'counted');
            DailyTaskService::progress($c, DailyTaskService::CHALLENGE);
        }

        return ['status' => 1];
    }

    // ---------------------------------------------------------------------

    /** [gold, tokens] — Main.recruitFriendPrice. */
    public static function recruitPrice(int $myLevel, int $friendLevel): array
    {
        $diff = abs($friendLevel - $myLevel);
        if ($friendLevel <= $myLevel) {
            return [(int) ceil(1 / (1 + $diff) * 5 * pow($myLevel, 1.68363)), 0];
        }

        return [0, (int) ceil($diff * sqrt($friendLevel) / 4)];
    }

    /** @return int[] */
    public static function activeNpcs(Character $c): array
    {
        return array_values(array_filter(array_map('intval', explode(',', (string) $c->active_npc))));
    }

    /** The mission is over: hired NPCs leave the party. */
    public static function endParty(Character $c): void
    {
        if ((string) $c->active_npc !== '') {
            $c->forceFill(['active_npc' => ''])->save();
        }
    }

    private function isFriend(Character $c, int $friendId): bool
    {
        return CharacterFriend::where('character_id', $c->id)->where('friend_id', $friendId)->exists();
    }

    /** Is $id a defender in the clan battle $c is fighting right now? */
    private function isClanDefender(Character $c, int $id): bool
    {
        $live = BattleGuard::peek($c);
        if (!$live || $live['kind'] !== 'clan') {
            return false;
        }
        $defenders = GameDb::table('clan_battles')->where(['id' => (int) $live['ref'], 'character_id' => $c->id, 'result' => -1])->value('defenders');

        return in_array($id, array_map('intval', explode(',', (string) $defenders)), true);
    }

    private function friend(Character $c, int $friendId): Character
    {
        $friend = $this->isFriend($c, $friendId) ? Character::whereKey($friendId)->notBanned()->first() : null;

        return $friend ?? throw new GameError('This ninja is not on your friend list.');
    }
}
