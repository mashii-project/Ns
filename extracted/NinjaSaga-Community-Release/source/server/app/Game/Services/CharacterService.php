<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameData;
use App\Game\Support\Inventory;
use App\Game\Support\Leveling;
use App\Game\Support\Ledger;
use App\Game\Support\MissionRewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\CharacterPet;
use App\Game\Support\GameDb;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/** Missions and the first skill. */
class CharacterService
{
    /** The five element skills offered in the tutorial (mission_01: water, fire, earth, lightning, wind). */
    public const STARTER_SKILLS = ['skill9', 'skill10', 'skill12', 'skill1', 'skill13'];

    /** Items the tutorial shows as its reward (Character.updateDB for msn0). */
    public const TUTORIAL_REWARD = ['item1', 'item2', 'item3'];

    /** CharacterService.startMission(key, missionId, hash) -> { startBattleId } */
    public function startMission(Context $ctx): array
    {
        $c = $ctx->character();
        $missionId = $ctx->str(1, 20, '/^msn\d+$/');
        $mission = $this->playableMission($c, $missionId);

        return ['status' => 1, 'startBattleId' => BattleGuard::start($c, 'mission', $mission['id'])];
    }

    /**
     * CharacterDAO.startMission(key, id, hash) — the Ninja Tutor mission SWFs announce themselves as they
     * load (before their id is set). The mission itself is started by CharacterService.startMission.
     */
    public function announceMission(Context $ctx): array
    {
        $ctx->character();

        return ['status' => 1];
    }

    /**
     * CharacterService.updateCharacter(key, charId, level, xp, gold, itemsUsed, petId, petLevel,
     *   missionId, hash, seq, failed, stateHash, logVer, startBattleId, battleLog, logHash)
     * Mission finished (or failed). xp/gold are capped by MissionRewards.
     */
    public function updateCharacter(Context $ctx): array
    {
        $c = $ctx->character();
        if ($ctx->int(1) !== (int) $c->id) {
            throw new GameError('Invalid character.');
        }
        $xpClaim = max(0, $ctx->int(3, 0));
        $goldClaim = max(0, $ctx->int(4, 0));
        $itemsUsed = $ctx->list(5, 200);
        $missionArg = $ctx->arg(8);
        if ($missionArg === null || $missionArg === '') {
            return $this->finishFreeBattle($ctx, $c, $xpClaim, $goldClaim, $itemsUsed, (int) $ctx->arg(11, 0));
        }
        $missionId = $ctx->str(8, 20, '/^msn\d+$/');
        $failed = (int) $ctx->arg(11, 0) === 1;
        $battleId = $ctx->arg(14);

        $mission = GameData::mission($missionId) ?? throw new GameError('Unknown mission.');
        if ((int) $mission['sp'] > 0 || ($mission['grade'] ?? '') === 'S') {
            throw new GameError('Invalid mission.');
        }

        $inv = $c->inventory();
        $used = self::consumeItems($c, $inv, $itemsUsed);

        if ($failed) {
            BattleGuard::finish($c, 'mission', $missionId, $battleId, 0); // drop the start either way
            $this->recordMission($c, $mission, false);
            return ['status' => 1, 'reward_items' => [], 'update_inventory' => $this->sync($c)];
        }

        $tutorial = $missionId === 'msn0';
        if ($tutorial) {
            if (GameDb::table('character_missions')->where(['character_id' => $c->id, 'mission_id' => 0])->where('success', '>', 0)->exists()) {
                throw new GameError('Tutorial already finished.');
            }
        } elseif (!BattleGuard::finish($c, 'mission', $missionId, $battleId)
            || !\App\Game\Support\BattleAudit::check($ctx, $c, 'mission', $missionId, 13)) {
            return ['status' => 1, 'reward_items' => [], 'update_inventory' => $this->sync($c)];
        }

        ['xp' => $xp, 'gold' => $gold] = MissionRewards::paid($c, $mission, $xpClaim, $goldClaim);

        // the Divine Tree's XP & Gold bonus of battles
        $xp = \App\Game\Ui\Panels\DivineTree::boost($c, $xp);
        $gold = \App\Game\Ui\Panels\DivineTree::boost($c, $gold);
        $rewardItems = [];
        GameDb::transaction(function () use ($c, $mission, $xp, $gold, $tutorial, $inv, &$rewardItems, $used) {
            if ($gold > 0) {
                GameDb::table('characters')->where('id', $c->id)->increment('gold', $gold);
            }
            Leveling::addXp($c, $xp);   // the pet's 20% share comes with it
            $this->recordMission($c, $mission, true);
            RecruitService::endParty($c);
            DailyTaskService::progress($c, DailyTaskService::MISSION);
            \App\Game\Ui\Panels\MissionSpin::missionWon($c);   // spins of the Mission Spin window
            ExamService::missionWon($c, (int) $mission['dbid']);
            if ($tutorial) {
                foreach (self::TUTORIAL_REWARD as $item) {
                    [$cat, $num] = Inventory::parse($item);
                    $inv->add($cat, $num);
                }
                $rewardItems = self::TUTORIAL_REWARD;
            }
            Ledger::record($c, 'mission.' . $mission['id'], $gold, 0, $used);
        });

        $out = ['status' => 1, 'reward_items' => $rewardItems, 'update_inventory' => $this->sync($c)];
        if (EmblemService::useXpBonus($c)) {
            $out['reduce_xp_bonus_time'] = true;   // one of the new emblem's 30 boosted missions
        }

        return $out;
    }

    /**
     * CharacterService.selectFreeSkill(key, skillId) — the element picked in the tutorial.
     * New accounts call this before the character exists on the server; that call is ignored.
     */
    public function selectFreeSkill(Context $ctx): array
    {
        $c = $ctx->character;
        $skillId = $ctx->str(1, 20);
        if ($c === null || !in_array($skillId, self::STARTER_SKILLS, true)) {
            return ['status' => 1];
        }
        $inv = $c->inventory();
        if ($inv->all()['skill']) {
            return ['status' => 1]; // already has skills: the free one was taken
        }
        [, $num] = Inventory::parse($skillId);
        $inv->add('skill', $num);
        $c->forceFill(['equipped_skills' => (string) $num])->save();

        return ['status' => 1];
    }

    // ---------------------------------------------------------------------

    /** Mission the character may start now: level, earlier missions, emblem. */
    private function playableMission(Character $c, string $missionId): array
    {
        $mission = GameData::mission($missionId) ?? throw new GameError('Unknown mission.');
        ExamService::checkMission($c, (int) $mission['dbid']);
        if ((int) $c->level < (int) $mission['level']) {
            throw new GameError('Your level is too low for this mission.');
        }
        if (!empty($mission['premium']) && !$c->user->isPremium()) {
            throw new GameError('This mission needs a Ninja Emblem.');
        }
        if (!empty($mission['daily'])) {
            $record = GameDb::table('character_missions')->where(['character_id' => $c->id, 'mission_id' => (int) $mission['dbid']])->first();
            $dayStart = now(config('genjutsu.game_timezone'))->startOfDay()->getTimestamp();
            if ($record && (int) $record->success > 0 && (int) $record->last_time >= $dayStart) {
                throw new GameError('You have done this daily mission today. Come back tomorrow!');
            }
        }
        $needed = $mission['requirements']['quests'] ?? [];
        if ($needed) {
            $done = GameDb::table('character_missions')->where('character_id', $c->id)->where('success', '>', 0)
                ->pluck('mission_id')->map(fn ($id) => 'msn' . $id)->all();
            if (array_diff($needed, $done)) {
                throw new GameError('Finish the earlier missions first.');
            }
        }

        return $mission;
    }

    /**
     * updateCharacter without a mission: battles outside missions report the items
     * they used, and a won friend challenge pays the client's AICharacter reward
     * (gold level*10, xp level*5) for the friend that was started on the server.
     * Free accounts are paid once per friend per day (ChallengeFriend cooldown).
     */
    private function finishFreeBattle(Context $ctx, Character $c, int $xpClaim, int $goldClaim, array $itemsUsed, int $result): array
    {
        $used = self::consumeItems($c, $c->inventory(), $itemsUsed);
        $reply = fn () => ['status' => 1, 'reward_items' => [], 'update_inventory' => $this->sync($c)];
        if ($used) {
            Ledger::record($c, 'battle.items', 0, 0, $used);
        }
        if ($result !== 0 || ($xpClaim <= 0 && $goldClaim <= 0)) {
            return $reply();
        }
        $ref = BattleGuard::finishAny($c, 'challenge');
        if ($ref === null) {
            return $reply();
        }
        [$friendId, $level] = array_map('intval', explode(':', $ref) + [1 => 1]);
        $paid = State::get($c->id, 'challenge.rewarded', []);
        if (!$ctx->user()->isPremium() && ($paid[$friendId] ?? 0) > time() - 86400) {
            return $reply();
        }
        $xp = (int) $c->rank >= 8 ? 0 : min($xpClaim, $level <= 1 ? 10 : $level * 5);
        $gold = min($goldClaim, $level < 3 ? 25 : $level * 10);
        // the Divine Tree's XP & Gold bonus of battles
        $xp = \App\Game\Ui\Panels\DivineTree::boost($c, $xp);
        $gold = \App\Game\Ui\Panels\DivineTree::boost($c, $gold);

        GameDb::transaction(function () use ($c, $xp, $gold, $friendId, $paid) {
            Wallet::addGold($c, $gold, 'challenge.' . $friendId);
            Leveling::addXp($c, $xp);
            $paid = array_filter($paid, fn ($t) => $t > time() - 86400);
            $paid[$friendId] = time();
            State::put($c->id, 'challenge.rewarded', $paid);
        });

        return $reply();
    }

    private function recordMission(Character $c, array $mission, bool $success): void
    {
        GameDb::statement(
            'INSERT INTO character_missions (character_id, mission_id, success, fail, last_time) VALUES (?, ?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE success = success + VALUES(success), fail = fail + VALUES(fail), last_time = IF(VALUES(success) > 0, VALUES(last_time), last_time)',
            [$c->id, (int) $mission['dbid'], $success ? 1 : 0, $success ? 0 : 1, time()]
        );
    }

    /** Remove consumables used in battle; unknown or missing ones are ignored (logged). */
    public static function consumeItems(Character $c, Inventory $inv, array $items): array
    {
        $used = [];
        foreach ($items as $raw) {
            $p = is_string($raw) ? Inventory::parse($raw) : null;
            if ($p === null || $p[0] !== 'item') {
                continue;
            }
            if ($inv->has($p[0], $p[1])) {
                $inv->remove($p[0], $p[1]);
                $used[] = $raw;
            } else {
                Log::channel('game')->notice('battle item not owned', ['char' => $c->id, 'item' => $raw]);
            }
        }

        return $used;
    }

    /** Authoritative gold/xp for the client (validateAmfResponse update_inventory). */
    private function sync(Character $c): array
    {
        $c->refresh();
        $out = ['add_item_id' => [], 'gold' => (int) $c->gold, 'xp' => (int) $c->xp];
        $pet = CharacterPet::where('character_id', $c->id)->where('equipped', true)->first();
        if ($pet) {
            $out['pet_xp'] = (int) $pet->xp;
        }

        return $out;
    }
}
