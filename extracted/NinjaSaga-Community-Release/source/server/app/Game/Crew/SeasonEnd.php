<?php

namespace App\Game\Crew;

use App\Game\Services\MailService;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Models\Character;
use Illuminate\Support\Facades\Log;

/**
 * The end of a crew season (automation "crew", once, when the results phase starts):
 *  - the top 10 crews (Ranking: castles held, then season merit) share the token pool by Ninja Sage's
 *    shares (1st 45%, 2nd 20%, 3rd 13%, 4th 8%, 5th 4%, 6th to 10th 2%), split evenly among their members;
 *  - each member of a ranked crew gets the rank's merit (Ninja Sage's table);
 *  - every member of a crew that holds a castle at the end gets that castle's item (Ninja Sage: castle
 *    i -> rewards.phase_2[i], Castles::rewards), one for each castle held;
 *  - everyone who fought a Phase 1 boss gets the Phase 1 item.
 * Rewards go by in-game mail; merit straight to the ninja's crew war state. The season row keeps a
 * summary (standings, castles, pool) and rewarded_at, so it never pays twice.
 */
final class SeasonEnd
{
    private const SHARE_KEYS = [1 => '1', 2 => '2', 3 => '3', 4 => '4', 5 => '5'];

    /** Pays season $season when it is over and not paid yet; true when it paid now. */
    public static function finalize(?int $season = null): bool
    {
        $now = CrewSeason::now();
        $season ??= $now['phase'] === CrewSeason::RESULTS ? $now['number'] : $now['number'] - 1;
        if ($season < 1 || ($season === $now['number'] && $now['phase'] !== CrewSeason::RESULTS)) {
            return false;
        }
        Castles::assign($season);   // a season whose Phase 2 nobody opened still gives out its castles

        return GameDb::transaction(function () use ($season) {
            GameDb::table(Pool::TABLE)->insertOrIgnore(['season' => $season, 'spent' => 0, 'created_at' => now(), 'updated_at' => now()]);
            $row = GameDb::table(Pool::TABLE)->where('season', $season)->lockForUpdate()->first();
            if ($row->rewarded_at) {
                return false;
            }
            $pool = Pool::total($season);
            $table = (array) Crews::data()['token_pool'];
            $prizes = Castles::rewards();
            // the castles at the end: each one's item for every member of its owner crew
            $held = [];
            $castles = [];
            $ownerNames = [];
            foreach (GameDb::table(Castles::TABLE)->where('season', $season)->orderBy('slot')->get() as $castle) {
                $owner = $castle->owner_crew_id ? (int) $castle->owner_crew_id : 0;
                $prize = (string) ($prizes[(int) $castle->slot] ?? '');
                if ($owner > 0 && $prize !== '') {
                    $held[$owner][] = $prize;
                }
                $ownerNames[$owner] ??= $owner > 0 ? (string) (Crews::crew($owner)->name ?? '') : '';
                $castles[] = ['name' => (string) $castle->name, 'owner' => $ownerNames[$owner], 'reward' => $prize];
            }
            $standings = [];
            $paid = [];
            $rank = 0;
            foreach (Ranking::scores($season) as $crewId => $score) {
                if (++$rank > 10) {
                    break;
                }
                $crew = Crews::crew((int) $crewId);
                $members = self::memberIds((int) $crewId);
                $share = (array) ($table[self::SHARE_KEYS[$rank] ?? '6-10'] ?? ['token' => 0, 'merit' => 0]);
                $crewTokens = intdiv($pool * (int) $share['token'], 100);
                $each = $members ? intdiv($crewTokens, count($members)) : 0;
                $items = $held[(int) $crewId] ?? [];
                foreach ($members as $charId) {
                    $c = Character::find($charId);
                    if (!$c) {
                        continue;
                    }
                    $rewards = array_merge($each > 0 ? ['tokens_' . $each] : [], self::forGender($items, (int) $c->gender));
                    MailService::send($c, "Crew War Season $season: rank $rank",
                        "Your crew {$crew->name} finished rank $rank. Your share: " . number_format($each) . ' tokens, '
                        . number_format((int) $share['merit']) . ' merit (already in your Crew Shop balance)'
                        . ($items ? ' and the rewards of the castles your crew holds.' : '.'), $rewards);
                    Crews::addMerit($c, (int) $share['merit']);
                }
                $paid[(int) $crewId] = true;
                $standings[] = ['rank' => $rank, 'crew_id' => (int) $crewId, 'name' => (string) ($crew->name ?? '?'), 'castles' => $score['castles'],
                    'merit' => $score['merit'], 'tokens' => $crewTokens, 'members' => count($members)];
            }
            // a castle holder outside the top 10 (only when more than 10 crews hold castles): its castles' items
            foreach ($held as $crewId => $items) {
                if (isset($paid[$crewId]) || !($crew = Crews::crew($crewId))) {
                    continue;
                }
                foreach (self::memberIds($crewId) as $charId) {
                    if ($c = Character::find($charId)) {
                        MailService::send($c, "Crew War Season $season: castle rewards", "Your crew {$crew->name} holds castles at the end of the season.",
                            self::forGender($items, (int) $c->gender));
                    }
                }
            }
            // everyone who fought a Phase 1 boss: the Phase 1 item
            $phase1 = (array) (Crews::data()['rewards']['phase_1'] ?? []);
            $fighters = GameDb::table(Castles::BATTLES)->where(['season' => $season, 'phase' => 1])->distinct()->pluck('character_id');
            foreach ($fighters as $charId) {
                $c = Character::find((int) $charId);
                if ($c && $phase1) {
                    MailService::send($c, "Crew War Season $season: Phase 1", 'For fighting the castle bosses in Phase 1.', self::forGender($phase1, (int) $c->gender));
                }
            }
            GameDb::table(Pool::TABLE)->where('season', $season)->update(['rewarded_at' => now(), 'updated_at' => now(),
                'summary' => json_encode(['pool' => $pool, 'standings' => $standings, 'castles' => $castles, 'phase1' => $phase1,
                    'phase1_fighters' => count($fighters)])]);
            Log::channel('game')->info('crew season paid', ['season' => $season, 'pool' => $pool, 'crews' => count($standings)]);

            return true;
        });
    }

    /** @return int[] */
    private static function memberIds(int $crewId): array
    {
        return GameDb::table(Crews::MEMBERS)->where('crew_id', $crewId)->pluck('character_id')->map(fn ($id) => (int) $id)->all();
    }

    /** Clothing and hair in the ninja's own version. */
    private static function forGender(array $items, int $gender): array
    {
        return array_map(fn ($id) => preg_match('/^(set|hair)\d+$/', $id) ? (GameData::forGender($id, $gender) ?? $id) : $id, $items);
    }

    /** The last paid season's standings (season/previous). */
    public static function previous(): array
    {
        $row = GameDb::table(Pool::TABLE)->whereNotNull('rewarded_at')->orderByDesc('season')->first();

        return $row ? ['season' => (int) $row->season] + (array) json_decode((string) $row->summary, true) : [];
    }
}
