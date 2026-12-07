<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use Illuminate\Support\Facades\Log;

/**
 * Smaller character calls of the 3.3 client: the Special Jounin class change, the seal
 * reel of special-HP battles, the damage check report, notices and option saves.
 */
class CharacterExtraService
{
    /** Popup_Class_Change prices: Ninja Emblem / free accounts. */
    public const CLASS_CHANGE_TOKENS = [1000, 2000];

    /** The Sensor Division quiz of the Special Jounin exam (hard msn203, easy msn230) and its Tip price (guestSkill.paymentCost). */
    public const QUIZ_MISSIONS = [203, 230];
    public const QUIZ_TIP_TOKENS = 30;

    /**
     * Every token buy inside a mission mini game (CharacterDAO.payMinigame): the id the client sends
     * => [the mission it runs in, the tokens its SWF takes off the balance]. Read off the mission SWFs:
     * Chunin quiz msn55; Special Jounin photo hunt 200/226, Medical Division 201/234 (Heal all targets
     * and a single heal), path 202/228, quiz 203/230, shooting 204/232; shooting 240 and 246 (5 tokens);
     * Ninja Tutor chakra 247/270, focus 248/268, board 249/267, libra 250/266, steam machine 251/269,
     * whose options send the mission id followed by 001, 002 or 003.
     */
    public const MINIGAME_BUYS = [
        '55' => [55, 30],
        '200' => [200, 30], '226' => [226, 30],
        '201' => [201, 30], '234' => [234, 30],
        '202' => [202, 30], '228' => [228, 30],
        '203' => [203, 30], '230' => [230, 30],
        '204' => [204, 30], '232' => [232, 30],
        '240' => [240, 30],
        '246' => [246, 5],
        '247' => [247, 30], '270' => [270, 30],
        '248001' => [248, 30], '248002' => [248, 30], '268001' => [268, 30], '268002' => [268, 30],
        '249001' => [249, 30], '249002' => [249, 30], '249003' => [249, 30],
        '267001' => [267, 30], '267002' => [267, 30], '267003' => [267, 30],
        '250001' => [250, 30], '250002' => [250, 30], '266001' => [266, 30], '266002' => [266, 30],
        '251001' => [251, 30], '251002' => [251, 30], '251003' => [251, 30],
        '269001' => [269, 30], '269002' => [269, 30], '269003' => [269, 30],
    ];

    /** CharacterDAO.SJClassChange(key, classId 1-5) — tokens; the client then loads the class skill. */
    public function changeClass(Context $ctx): array
    {
        $c = $ctx->character();
        $class = $ctx->int(1, 1, count(ExamService::CLASS_SKILLS));
        if ((int) $c->rank < Character::RANK_SPECIAL_JOUNIN || (int) $c->control === 0) {
            throw new GameError('Only Special Jounin with a class can change it.');
        }
        if ((int) $c->control === $class) {
            throw new GameError('You already have this class.');
        }
        $price = self::CLASS_CHANGE_TOKENS[$ctx->user()->isPremium() ? 0 : 1];
        GameDb::transaction(function () use ($c, $class, $price) {
            Wallet::spend($c, 0, $price, 'class.change.' . $class);
            $c->forceFill(['control' => $class])->save();
        });

        return ['status' => 1];
    }

    /**
     * CharacterDAO.payMinigame(key, 774) — a Seal Reel bought with tokens in a special-HP
     * battle (ConfirmationDoc "buy"); the client uses it at once.
     * CharacterDAO.payMinigame(key, id) — a token buy inside a mission mini game (MINIGAME_BUYS):
     * a Tip, more time, Heal all targets... The client has already taken the tokens off its own balance.
     */
    public function payMinigame(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->int(1, 1, 999999);
        if ($buy = self::MINIGAME_BUYS[(string) $id] ?? null) {
            [$mission, $price] = $buy;
            $started = BattleGuard::peek($c);
            if (($started['kind'] ?? '') !== 'mission' || ($started['ref'] ?? '') !== "msn$mission") {
                throw new GameError('You are not in this mission.');
            }
            Wallet::spend($c, 0, $price, in_array($mission, self::QUIZ_MISSIONS, true) ? 'exam.quiz_tip' : "minigame.msn$mission");

            return ['status' => 1];
        }
        $item = 'item' . $id;
        if ($item !== 'item774') {
            throw new GameError('This cannot be bought here.');
        }
        if (!BattleGuard::peek($c)) {
            throw new GameError('You are not in a battle.');
        }
        $price = (int) (GameData::item($item)['crystal'] ?? 0);
        if ($price <= 0) {
            throw new GameError('This cannot be bought here.');
        }
        Wallet::spend($c, 0, $price, 'battle.seal_reel');
        BattleGuard::tag($c, 'seal');   // bought and used at once (Dragon Hunt: the seal counts)

        return ['status' => 1];
    }

    /** The Jounin exam's Ninja Mind hint (msn134, and msn171 that reuses it): [gold, tokens] by buy type. */
    public const MIND_HINT_MISSIONS = ['msn134', 'msn171'];
    public const MIND_HINT_PRICES = ['gold' => [5000, 0], 'token' => [0, 5]];

    /**
     * CharacterDAO.payMissiongame(key, missionId, "gold" | "token", hash(missionId + "," + type)) — a hint
     * in the Jounin exam's Ninja Mind game. The client takes the price off its own balance on success.
     */
    public function payMissiongame(Context $ctx): array
    {
        $c = $ctx->character();
        $mission = (string) $ctx->arg(1, '');
        $type = (string) $ctx->arg(2, '');
        $price = self::MIND_HINT_PRICES[$type] ?? null;
        if ($price === null || !in_array($mission, self::MIND_HINT_MISSIONS, true)
            || !$ctx->signed($mission . ',' . $type, (string) $ctx->arg(3, ''))) {
            throw new GameError('Invalid request.');
        }
        $started = BattleGuard::peek($c);
        if (($started['kind'] ?? '') !== 'mission' || ($started['ref'] ?? '') !== $mission) {
            throw new GameError('You are not in this mission.');
        }
        Wallet::spend($c, $price[0], $price[1], "minigame.$mission.hint");

        return ['status' => 1];
    }

    /**
     * CharacterDAO.checkMiniGameTimeKick(key, gameTime, seconds, missionId, hash) — a Ninja Tutor mini game
     * that ran far longer than its clock allows; the client ends the game itself. Logged for staff.
     */
    public function miniGameTimeKick(Context $ctx): array
    {
        $c = $ctx->character();
        Log::channel('game')->warning('mini game time kick', [
            'char' => $c->id, 'mission' => mb_substr((string) $ctx->arg(3, ''), 0, 20),
            'game_time' => (int) $ctx->arg(1, 0), 'seconds' => (int) $ctx->arg(2, 0),
        ]);

        return ['status' => 1];
    }

    /** EasterFestival.sendBattleEvent(key, "774", hash) — a Seal Reel from the bag used in a special-HP battle. */
    public function useSealReel(Context $ctx): array
    {
        $c = $ctx->character();
        $item = (string) $ctx->arg(1, '');
        if ($item !== '774' || !$ctx->signed($ctx->sessionKey() . ',' . $item, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        if (!BattleGuard::peek($c)) {
            throw new GameError('You are not in a battle.');
        }
        [$cat, $num] = Inventory::parse('item774');
        GameDb::transaction(function () use ($c, $cat, $num) {
            $c->inventory()->remove($cat, $num, 1);
            Ledger::record($c, 'battle.seal_reel', 0, 0, ['item774']);
        });
        BattleGuard::tag($c, 'seal');

        return ['status' => 1];
    }

    /**
     * CharacterDAO.makeBattleBetter(key, round, missionId, damage, members, defenderId, defenderMaxHp, hash)
     * — the client's own report of a hit stronger than it should be (BattleProcessor.checkDmgHack).
     * Logged for staff; rewards are capped on the server anyway.
     */
    public function damageReport(Context $ctx): array
    {
        $c = $ctx->character();
        $round = (string) $ctx->arg(1, '');
        $mission = (string) $ctx->arg(2, '');
        $damage = (string) $ctx->arg(3, '');
        $members = (string) $ctx->arg(4, '');
        $defender = (string) $ctx->arg(5, '');
        $maxHp = (string) $ctx->arg(6, '');
        $valid = hash_equals($ctx->hash($round . $mission . $damage . $members . $defender . $maxHp), (string) $ctx->arg(7, ''));
        Log::channel('game')->warning('damage check report', [
            'char' => $c->id, 'valid' => $valid, 'round' => $round, 'mission' => mb_substr($mission, 0, 20),
            'damage' => (int) $damage, 'defender' => mb_substr($defender, 0, 30), 'max_hp' => (int) $maxHp,
        ]);
        State::update($c->id, 'anticheat.damage_reports', fn ($n) => (int) $n + 1, 0);
        if ($valid) {
            \App\Support\AntiCheat::signal((int) $c->user_id, (int) $c->id, 'damage_alarm', 0,
                ['damage' => (int) $damage, 'max_hp' => (int) $maxHp, 'defender' => mb_substr($defender, 0, 30)]);
        }

        return ['status' => 1];
    }

    /** CharacterDAO.AccRegTutNoticeRead(key) — the account registration notice was read. */
    public function noticeRead(Context $ctx): array
    {
        State::userPut($ctx->user()->id, 'notice.account_registration', time());

        return ['status' => 1];
    }

    /** OptionData.setOption(key, music, musicVolume, soundVolume) — remembered per character. */
    public function setOption(Context $ctx): array
    {
        $c = $ctx->character();
        State::put($c->id, 'options', [
            'music' => max(0, min(20, (int) $ctx->arg(1, 0))),
            'music_volume' => max(0, min(1, (float) $ctx->arg(2, 1))),
            'sound_volume' => max(0, min(1, (float) $ctx->arg(3, 1))),
            'at' => time(),   // a pick made during a season keeps beating the season's theme (SeasonMusic::options)
        ]);

        return ['status' => 1];
    }

    /**
     * CharacterManagement.recoverCharacter(key, characterId) — the error screen's "recover"
     * button. Characters are never left half-saved here, so there is nothing to repair.
     */
    public function recoverCharacter(Context $ctx): array
    {
        $ctx->user();

        return ['status' => 1];
    }
}
