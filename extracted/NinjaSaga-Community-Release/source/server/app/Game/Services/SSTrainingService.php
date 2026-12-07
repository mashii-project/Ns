<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Leveling;
use App\Game\Support\Ledger;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;

/**
 * SSTraining.* — Sage training (Mission Room grade "SS"): 5 Sage Stamps open the five
 * sage missions (missions with sp > 0); each can be won once per opening and gives its
 * xp, gold and Senjutsu Spirit. The client starts these missions without the server.
 */
class SSTrainingService
{
    private const STATE = 'sstraining';   // {open: bool, done: [missionId...]}
    private const STAMP = 'item825';
    private const STAMPS = 5;

    /** SSTraining.getMissionStatus(key) -> result {status: 0 open / 1 closed, mission: [{id, status}]} */
    public function getMissionStatus(Context $ctx): array
    {
        return ['status' => 1, 'result' => $this->status($ctx->character())];
    }

    /** SSTraining.refreshMission(key) — 5 Sage Stamps open the training. */
    public function refreshMission(Context $ctx): array
    {
        $c = $ctx->character();
        if ((int) $c->level < $this->minLevel()) {
            throw new GameError('Sage training opens at level ' . $this->minLevel() . '.');
        }
        GameDb::transaction(function () use ($c) {
            if ($this->status($c)['status'] === 0) {
                throw new GameError('Your sage training is already open.');
            }
            [$cat, $num] = \App\Game\Support\Inventory::parse(self::STAMP);
            if (!$c->inventory()->has($cat, $num, self::STAMPS)) {
                throw new GameError('You need ' . self::STAMPS . ' Sage Stamps.');
            }
            $c->inventory()->remove($cat, $num, self::STAMPS);
            State::put($c->id, self::STATE, ['open' => true, 'done' => []]);
            Ledger::record($c, 'sstraining.open', 0, 0, [self::STAMP . '_-' . self::STAMPS]);
        });

        return ['status' => 1, 'result' => $this->status($c), 'update_inventory' => ['remove_item_id' => [self::STAMP . '_' . self::STAMPS]]];
    }

    /**
     * SSTraining.startSSMission(key, id) — the sage mission SWFs announce themselves as they load (before
     * their id is set). Nothing to start: finishSSMission checks the training and pays.
     */
    public function startSSMission(Context $ctx): array
    {
        $ctx->character();

        return ['status' => 1];
    }

    /** SSTraining.finishSSMission(key, missionId, itemsUsed, 0 win / 1 lose, hash(id + result)) */
    public function finishSSMission(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->str(1, 20, '/^msn\d+$/');
        $result = $ctx->int(3, 0, 1);
        if (!$ctx->signed($id . $result, (string) $ctx->arg(4, ''))) {
            throw new GameError('Invalid request.');
        }
        $mission = GameData::mission($id);
        if (!$mission || (int) ($mission['sp'] ?? 0) <= 0) {
            throw new GameError('This is not a sage mission.');
        }
        $used = CharacterService::consumeItems($c, $c->inventory(), $ctx->list(2, 200));
        $reply = fn () => ['status' => 1, 'update_inventory' => Rewards::updateBlock($c->fresh(), ['add_item_id' => [], 'pets' => [], 'xp' => 0]) + ['xp' => (int) $c->fresh()->xp]];
        if ($result !== 0) {
            return $reply();
        }

        GameDb::transaction(function () use ($c, $id, $mission, $used) {
            $s = (array) State::get($c->id, self::STATE, []);
            if (empty($s['open']) || in_array($id, (array) ($s['done'] ?? []), true) || (int) $c->level < (int) $mission['level']) {
                Ledger::record($c, 'sstraining.refused.' . $id, 0, 0, $used);

                return;
            }
            $s['done'][] = $id;
            if (count($s['done']) >= count($this->missions())) {
                $s['open'] = false;   // all five won: closed until the next stamps
            }
            State::put($c->id, self::STATE, $s);
            $xp = (int) $c->rank >= Character::RANK_TUTOR ? 0 : \App\Game\Support\MissionRewards::battleXp((int) $mission['xp']);   // with the weekend Double XP
            Wallet::addGold($c, (int) $mission['gold'], 'sstraining.' . $id);
            Leveling::addXp($c, $xp);
            GameDb::table('characters')->where('id', $c->id)->increment('senjutsu_spirit', (int) $mission['sp']);
            Ledger::record($c, 'sstraining.win.' . $id, (int) $mission['gold'], 0, array_merge(['ss_' . (int) $mission['sp']], $used));
        });

        return $reply();
    }

    // ---------------------------------------------------------------------

    /** @return string[] the sage missions (sp > 0) */
    private function missions(): array
    {
        return array_keys(array_filter(GameData::get('missions'), fn ($m) => (int) ($m['sp'] ?? 0) > 0));
    }

    private function minLevel(): int
    {
        return (int) min(array_map(fn ($id) => (int) GameData::mission($id)['level'], $this->missions()) ?: [80]);
    }

    private function status(Character $c): array
    {
        $s = (array) State::get($c->id, self::STATE, []);
        $done = (array) ($s['done'] ?? []);

        return [
            'status' => empty($s['open']) ? 1 : 0,
            'mission' => array_map(fn ($id) => ['id' => $id, 'status' => in_array($id, $done, true) ? 1 : 0], $this->missions()),
        ];
    }
}
