<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\BattleGuard;
use App\Game\Support\Clans;
use App\Game\Support\GameDb;
use App\Models\Character;

/**
 * Clan battles (clan_panel ClanWar.*, Battle ClanWar.generateBattleResult).
 *
 * The attacker spends 10 stamina, may bring up to two clan mates (AI partners) and
 * fights up to three members of the other clan: by hand (a local battle the client
 * reports, bound to the started battle) or quick (decided here from both teams'
 * strength). A win gives the attacker's clan reputation and the attacker prestige;
 * a loss gives a little prestige. A clan with no member able to defend loses at once.
 */
class ClanWarService
{
    /** ClanWar.searchClan(key, hash(id), id) -> 0 not found / 1 war_list [clan] / 2 cannot attack (own clan) */
    public function searchClan(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->int(2, 0);
        $this->check($ctx, (string) $ctx->arg(2), 1);
        $member = Clans::member($c);
        if (!$member) {
            return ['status' => 1, 'quit_clan' => true];
        }
        $clan = $id > 0 ? Clans::clan($id) : null;
        if (!$clan) {
            return ['status' => 1, 'result' => 0];
        }
        if ((int) $clan->id === (int) $member->clan_id) {
            return ['status' => 1, 'result' => 2, 'clan_id' => (int) $clan->id, 'clan_name' => $clan->name];
        }

        return ['status' => 1, 'result' => 1, 'war_list' => [Clans::listRow($clan)]];
    }

    /** ClanWar.getMemberList(key) -> clan_members {id: {id, name, level, stamina, reputation_gain}} (who can help) */
    public function getMemberList(Context $ctx): array
    {
        $c = $ctx->character();
        $member = Clans::member($c);
        if (!$member) {
            return ['status' => 1, 'quit_clan' => true];
        }
        $out = [];
        foreach (ClanService::members((int) $member->clan_id) as $id => $m) {
            if ((int) $id !== (int) $c->id && $m['level'] >= (int) Clans::cfg('min_level')) {
                $out[$id] = ['id' => $m['id'], 'name' => $m['name'], 'level' => $m['level'], 'stamina' => $m['stamina'], 'reputation_gain' => $m['reputation_gain']];
            }
        }

        return $out ? ['status' => 1, 'result' => 1, 'clan_members' => $out] : ['status' => 1, 'result' => 0];
    }

    /**
     * ClanWar.getBattleDefender(key, seq, hash(clanId + members + key), clanId, clanName, "id,id",
     *   quick, latency, sig, version, chain, getclanKey, x, y, x, y, noMembers, moveTrack)
     * -> result 0 no defender (win) / 1 battle {battle_id, defenders, building_data} / 2 quick {battle_result}
     */
    public function getBattleDefender(Context $ctx): array
    {
        $c = $ctx->character();
        $targetId = $ctx->int(3, 1);
        $recruitStr = trim((string) $ctx->arg(5, ''));
        if (!$ctx->signed($targetId . $recruitStr . $ctx->sessionKey(), (string) $ctx->arg(2))) {
            throw new GameError('Invalid request.');
        }
        $quick = filter_var($ctx->arg(6), FILTER_VALIDATE_BOOLEAN);
        $member = Clans::member($c);
        if (!$member) {
            return ['status' => 1, 'quit_clan' => true];
        }
        if ((int) $c->level < (int) Clans::cfg('min_level')) {
            throw new GameError('You have to reach LEVEL ' . Clans::cfg('min_level') . ' first.');
        }
        $own = Clans::clan((int) $member->clan_id);
        $target = Clans::clan($targetId);
        if (!$target) {
            return ['status' => 1, 'defender_dismiss' => true];
        }
        if ((int) $target->id === (int) $own->id) {
            throw new GameError('You cannot attack your own clan.');
        }

        // recruited clan mates
        $recruits = array_values(array_unique(array_filter(array_map('intval', explode(',', $recruitStr)))));
        if (count($recruits) > (int) Clans::cfg('max_recruits') || in_array((int) $c->id, $recruits, true)) {
            throw new GameError('You can only recruit up to two members to assist you.');
        }
        foreach ($recruits as $rid) {
            if (!GameDb::table('clan_members')->where(['character_id' => $rid, 'clan_id' => $own->id])->exists()) {
                return ['status' => 1, 'recruiter_quit' => true];
            }
        }

        $cost = (int) Clans::cfg('battle_stamina');
        $ok = GameDb::table('clan_members')->where('character_id', $c->id)->where('stamina', '>=', $cost)->decrement('stamina', $cost);
        if ($ok !== 1) {
            throw new GameError("You don't have enough stamina to attack another clan!");
        }

        $defenders = $this->pickDefenders($target, (int) $c->level);
        $battle = [
            'character_id' => $c->id, 'clan_id' => $own->id, 'target_clan_id' => $target->id,
            'defenders' => implode(',', $defenders), 'recruits' => implode(',', $recruits),
            'quick' => $quick, 'season' => Clans::season(), 'created_at' => now(),
        ];

        if (!$defenders) {   // nobody can defend: the clan loses at once
            $battleId = GameDb::table('clan_battles')->insertGetId($battle);
            [$rep, $prestige] = $this->win($c, $own, $target, $battleId, []);

            return ['status' => 1, 'result' => 0, 'rep_gain' => $rep, 'prestige_gain' => $prestige];
        }

        if ($quick) {
            $battleId = GameDb::table('clan_battles')->insertGetId($battle);
            $won = $this->quickWins($c, $recruits, $defenders);
            if ($won) {
                [$rep, $prestige] = $this->win($c, $own, $target, $battleId, $defenders);

                return ['status' => 1, 'result' => 2, 'battle_result' => 1, 'rep_gain' => $rep, 'prestige_gain' => $prestige];
            }
            $prestige = $this->lose($c, $own, $target, $battleId, $defenders);

            return ['status' => 1, 'result' => 2, 'battle_result' => 2, 'rep_gain' => 0, 'prestige_gain' => $prestige];
        }

        $battleId = GameDb::table('clan_battles')->insertGetId($battle);
        $guardId = BattleGuard::start($c, 'clan', (string) $battleId);
        GameDb::table('clan_battles')->where('id', $battleId)->update(['defenders' => implode(',', $defenders)]);

        return [
            'status' => 1, 'result' => 1, 'battle_id' => $guardId,
            'defenders' => array_map('strval', $defenders),
            'building_data' => Clans::buildings($target),
        ];
    }

    /**
     * ClanWar.generateBattleResult(key, seq, "1"|"0", battleLog, signature, logVer, battleId, flowLog, hash)
     * -> result (reputation gained), prestige_gain
     */
    public function generateBattleResult(Context $ctx): array
    {
        $c = $ctx->character();
        $won = (string) $ctx->arg(2) === '1';
        $log = (string) $ctx->arg(3, '');
        if (!$ctx->signed(($won ? '1' : '0') . $log . $ctx->sessionKey(), (string) $ctx->arg(4))) {
            throw new GameError('Invalid request.');
        }
        $started = BattleGuard::peek($c);
        if (!$started || ($started['kind'] ?? '') !== 'clan') {
            throw new GameError('This battle is over.');
        }
        $battleId = (int) $started['ref'];
        $battle = GameDb::table('clan_battles')->where(['id' => $battleId, 'character_id' => $c->id, 'result' => -1])->first();
        if (!$battle) {
            throw new GameError('This battle is over.');
        }
        $valid = BattleGuard::finish($c, 'clan', (string) $battleId, $ctx->arg(6), $won ? 6.0 : 0)
            && (!$won || \App\Game\Support\BattleAudit::check($ctx, $c, 'clan', (string) $battleId, 5));
        $member = Clans::member($c);
        if (!$member) {
            return ['status' => 1, 'quit_clan' => true];
        }
        $own = Clans::clan((int) $member->clan_id);
        $target = Clans::clan((int) $battle->target_clan_id);
        $defenders = array_filter(array_map('intval', explode(',', (string) $battle->defenders)));
        if ($won && $valid && $target) {
            [$rep, $prestige] = $this->win($c, $own, $target, $battleId, $defenders);

            return ['status' => 1, 'result' => $rep, 'prestige_gain' => $prestige];
        }
        $prestige = $target ? $this->lose($c, $own, $target, $battleId, $defenders) : 0;

        return ['status' => 1, 'result' => 0, 'prestige_gain' => $prestige];
    }

    // ---------------------------------------------------------------------

    /** Up to three members of the clan (level 10+), those closest to the attacker's level first. */
    private function pickDefenders(object $clan, int $level): array
    {
        $min = (int) Clans::cfg('min_level');
        $ids = GameDb::table('clan_members')->where('clan_id', $clan->id)->pluck('character_id');
        $pool = Character::whereIn('id', $ids)->where('level', '>=', $min)->notBanned()->get(['id', 'level'])
            ->sortBy(fn ($ch) => abs((int) $ch->level - $level) + random_int(0, 6))->values();

        return $pool->take((int) Clans::cfg('defenders'))->pluck('id')->map(fn ($id) => (int) $id)->all();
    }

    /** Quick battle: the stronger team usually wins (level-weighted strength, 10%-90%). */
    private function quickWins(Character $c, array $recruits, array $defenders): bool
    {
        $power = fn (array $ids) => Character::whereIn('id', $ids)->get(['level', 'rank'])
            ->sum(fn ($ch) => ((int) $ch->level ** 1.3) * (1 + 0.05 * (int) $ch->rank));
        $att = $power([(int) $c->id]) + 0.6 * $power($recruits);
        $def = $power($defenders);
        $chance = max(0.1, min(0.9, $att / max(1, $att + $def)));

        return random_int(1, 1000) <= (int) round($chance * 1000);
    }

    /** @return array{0: int, 1: int} [clan reputation, prestige] */
    private function win(Character $c, object $own, object $target, int $battleId, array $defenders): array
    {
        $avg = $defenders ? (int) round(Character::whereIn('id', $defenders)->avg('level')) : (int) $c->level;
        $rep = (int) Clans::cfg('rep_base') + (int) Clans::cfg('rep_per_level') * $avg;
        if ((int) $target->reputation > (int) $own->reputation) {
            $rep += intdiv($rep * (int) Clans::cfg('rep_upset_bonus'), 100);
        }
        $prestige = $rep;
        GameDb::transaction(function () use ($c, $own, $target, $battleId, $rep, $prestige) {
            $bonus = Clans::addReputation($own, (int) $c->id, $rep);
            GameDb::table('characters')->where('id', $c->id)->increment('prestige', $prestige);
            GameDb::table('clan_battles')->where('id', $battleId)->update(['result' => 1, 'reputation' => $rep, 'prestige' => $prestige, 'finished_at' => now()]);
            Clans::history((int) $own->id, 2, "{$c->name}:{$target->name}:{$target->id}:{$rep}");
            Clans::history((int) $target->id, 2, "{$c->name}:{$own->name}:{$own->id}:-1");
            if ($bonus > 0) {
                Clans::history((int) $own->id, 1000, "Daily target reached! Your clan got {$bonus} bonus reputation.<br><br>");
            }
        });

        return [$rep, $prestige];
    }

    /** A lost battle still pays a little prestige. */
    private function lose(Character $c, object $own, object $target, int $battleId, array $defenders): int
    {
        $avg = $defenders ? (int) round(Character::whereIn('id', $defenders)->avg('level')) : (int) $c->level;
        $prestige = intdiv(((int) Clans::cfg('rep_base') + (int) Clans::cfg('rep_per_level') * $avg) * (int) Clans::cfg('lose_prestige_percent'), 100);
        GameDb::transaction(function () use ($c, $own, $target, $battleId, $prestige) {
            GameDb::table('characters')->where('id', $c->id)->increment('prestige', $prestige);
            GameDb::table('clan_battles')->where('id', $battleId)->update(['result' => 0, 'prestige' => $prestige, 'finished_at' => now()]);
            Clans::history((int) $own->id, 0, "1:{$c->name}:{$target->name}:{$target->id}");
            Clans::history((int) $target->id, 0, "2:{$c->name}:{$own->name}:{$own->id}");
        });

        return $prestige;
    }

    private function check(Context $ctx, string $data, int $arg): void
    {
        if (!$ctx->signed($data, (string) $ctx->arg($arg))) {
            throw new GameError('Invalid request.');
        }
    }
}
