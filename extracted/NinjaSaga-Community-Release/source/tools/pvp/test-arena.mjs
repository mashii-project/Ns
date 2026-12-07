// Arena AMF calls around live PvP: season ranking, my ranking, tournament tickets,
// tournament rewards and the tournament queue (needs a ticket).
//   node test-arena.mjs
import { session, check, done, php, ensureFriend, testAccount } from '../amf/lib.mjs';
import { PvpClient } from './client.mjs';
import { randomUUID } from 'node:crypto';

const s = await session();
const me = Number(s.charId);
const friend = ensureFriend(me, 10);
const { user } = testAccount();
const friendKey = php(String.raw`$f = App\Models\Character::find(${friend}); $u = App\Models\User::find($f->user_id);
  $g = App\Models\GameSession::open($u, "127.0.0.1"); $g->forceFill(["character_id" => $f->id])->save(); echo $g->session_key;`).trim();

// level 10 (Live PvP opens there), clean slate for both characters
php(String.raw`foreach ([${me}, ${friend}] as $id) App\Models\Character::find($id)->forceFill(["level" => 10, "xp" => App\Game\Support\Leveling::xpForLevel(10)])->save();`);
php(String.raw`$db = App\Game\Support\GameDb::class;
  $db::table("character_pvp")->whereIn("character_id", [${me}, ${friend}])->delete();
  foreach ($db::table("pvp_battles")->get(["id", "team_a", "team_b"]) as $r) {
    if (array_intersect([${me}, ${friend}], array_merge(json_decode($r->team_a, true), json_decode($r->team_b, true)))) $db::table("pvp_battles")->where("id", $r->id)->delete();
  }
  App\Models\Character::whereIn("id", [${me}, ${friend}])->update(["pvp_point" => 0]);
  App\Models\User::where("username", "${user}")->update(["tokens" => 100]);`);
const record = (type, winner, seconds = 40) => php(String.raw`echo json_encode(App\Game\Support\PvpRecords::record(["matchKey" => "${randomUUID()}", "type" => "${type}", "mode" => 1,
  "teams" => ["a" => [${me}], "b" => [${friend}]], "winners" => [${winner}], "left" => [], "seconds" => ${seconds}]));`).trim();
const pvp = async () => (await s.call('CharacterDAO.getExtraData', '', '')).result.pvp_record;
let r;

r = await s.call('PVPService.getMyRanking', String(me));
check(r.status === 1 && r.my_ranking_num === -1, 'not ranked before a rated match');

check(record('quick', me) === 'true', 'quick match recorded');
r = await s.call('PVPService.getRankingList', 1);
check(r.status === 1 && r.size >= 2, 'ranking has both players', `size ${r.size}`);
const mine = r.ranking_list.find((x) => x.id === String(me));
const theirs = r.ranking_list.find((x) => x.id === String(friend));
check(mine && mine.pvp_points === 10 && mine.name && mine.level > 0, 'winner has 10 points', JSON.stringify(mine));
check(theirs && theirs.pvp_points === 0, 'loser stays at 0 (never below)', JSON.stringify(theirs));
check(r.ranking_list.indexOf(mine) < r.ranking_list.indexOf(theirs), 'winner ranked above loser');
r = await s.call('PVPService.getMyRanking', String(me));
check(r.my_ranking_num >= 1, 'my ranking is known', String(r.my_ranking_num));
check((await pvp()).pvp_point === 5, 'win gives 5 shop points');

check(record('quick', me, 5) === 'true' && (await pvp()).win === 2, 'short match counts as played');
r = await s.call('PVPService.getRankingList', 1);
check(r.ranking_list.find((x) => x.id === String(me)).pvp_points === 10, 'but gives no rating');

// tickets
r = await s.call('PVPService.buyTournamentTicket', 2);
check(r.status === 1 && r.update_inventory.token === 80, 'two tickets for 20 tokens', JSON.stringify(r));
check((await pvp()).pvp_ticket === 2, 'tickets shown in the arena');
r = await s.call('PVPService.buyTournamentTicket', 11);
check(r.status !== 1, 'at most 10 tickets at once');
php(String.raw`App\Models\User::where("username", "${user}")->update(["tokens" => 5]);`);
r = await s.call('PVPService.buyTournamentTicket', 1);
check(r.status !== 1 && (await pvp()).pvp_ticket === 2, 'no ticket without tokens');

// tournament queue needs a ticket on both sides
const A = await PvpClient.connect();
const B = await PvpClient.connect();
await A.auth(s.key);
await B.auth(friendKey);
A.send({ event: 'enqueueTournament', mode: 1, charRank: 1 });
B.send({ event: 'enqueueTournament', mode: 1, charRank: 1 });
let joined = await A.next('battle_msg', 'join', 4000).then(() => true, () => false);
check(!joined, 'no tournament match when the opponent has no ticket');
php(String.raw`App\Game\Support\PvpRecords::addTickets(${friend}, 1);`);
B.send({ event: 'enqueueTournament', mode: 1, charRank: 1 });
joined = await A.next('battle_msg', 'join', 6000).then(() => true, () => false);
check(joined, 'tournament match once both have a ticket');
A.close(); B.close();
await new Promise((res) => setTimeout(res, 500));
check((await pvp()).pvp_ticket === 2, 'a match called off keeps the ticket');

// tournament result: double rating and shop points, one ticket used
const before = await pvp();
check(record('tournament', me) === 'true', 'tournament match recorded');
const after = await pvp();
r = await s.call('PVPService.getRankingList', 1);
check(r.ranking_list.find((x) => x.id === String(me)).pvp_points === 30, 'tournament win: +20 rating');
check(after.pvp_point === before.pvp_point + 10 && after.pvp_ticket === 1, 'tournament win: +10 shop points, one ticket used');

// the client's own AI-match report changes nothing
r = await s.call('PVPService.pvpFinishRecord', JSON.stringify({ chars: [{ char_id: me, team_id: 1 }], battle: { team: [{ team_id: 1, win: 1 }] } }), 0);
check(r.status === 1 && r.result.data.currency_gain_list[String(me)] === 0, 'AI match report accepted');
check((await pvp()).win === after.win, 'and gives nothing');

// jutsu check before live PvP
const skills = String((await s.reload()).character_equipped_skills || '').split(',').filter(Boolean);
r = await s.call('CharacterValidation.validateSkill', s.hash('CharacterValidation.validateSkill' + skills.join(',')), skills);
check(r.status === 1 && r.signature === s.hash('CharacterValidation.validateSkill' + r.equipped_skill.join(',') + '1'), 'jutsu list validated and signed');
r = await s.call('CharacterValidation.validateSkill', 'x', skills);
check(r.status !== 1, 'unsigned jutsu list refused');

r = await s.call('PVPService.getRankingList', 99);
check(r.status !== 1 || r.ranking_list.length === 0, 'pages beyond the list are empty');
done();
