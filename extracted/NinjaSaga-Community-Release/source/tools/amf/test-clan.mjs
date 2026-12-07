// Classic clans: create, members, donations, buildings, clan battles, clan shop,
// invitations, stamina, season rewards, dismiss.
//   node test-clan.mjs
import { session, check, done, php, testAccount, ensureFriend, sessionFor, extraCharacter } from './lib.mjs';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const s = await session({ fresh: true });
const { user } = testAccount();
const me = s.charId;
const friendId = ensureFriend(me, 12);
const rivalId = extraCharacter('tester_rival', 'RivalMaster', 14);
const F = sessionFor(friendId);
const R = sessionFor(rivalId);
const db = (code) => php(String.raw`$db = App\Game\Support\GameDb::class; ` + code).trim();
// clean slate: no clans for the three test characters
db(String.raw`foreach ($db::table("clan_members")->whereIn("character_id", [${me}, ${friendId}, ${rivalId}])->pluck("clan_id") as $cid) {
  $db::table("clan_members")->where("clan_id", $cid)->delete(); $db::table("clans")->where("id", $cid)->delete(); }
  $db::table("clans")->whereIn("name", ["Genjutsu Testers", "Rival Clan", "Renamed Clan"])->delete();
  $db::table("clan_requests")->whereIn("character_id", [${me}, ${friendId}, ${rivalId}])->delete();
  App\Models\CharacterMail::whereIn("character_id", [${me}, ${friendId}, ${rivalId}])->delete();
  App\Models\Character::whereIn("id", [${me}, ${friendId}, ${rivalId}])->update(["prestige" => 0]);`);
php(String.raw`App\Models\Character::find(${me})->forceFill(["level" => 15, "xp" => App\Game\Support\Leveling::xpForLevel(15), "rank" => 2, "gold" => 50000])->save();
  App\Models\User::where("username", "${user}")->update(["tokens" => 3000, "secure_code" => null]);`);
let r;

r = await s.call('ClanService.getClanStatus');
check(r.clan_status === 0 && r.result.account_locked === false, 'clan building open');
r = await s.call('ClanService.getClan');
check(r.status === 1 && r.result === 0 && r.remaining_time > 0 && r.clan_lang.length === 2, 'no clan yet');

// --- create -------------------------------------------------------------------
const bal = '3000';
r = await s.call('ClanManagement.createClan', '1', s.hash(bal), 'Genjutsu Testers', bal);
check(r.status === 1 && r.result === 0 && r.clan_data.name === 'Genjutsu Testers' && r.clan_data.member_slots === 20, 'clan created', JSON.stringify(r.clan_data));
const clanId = r.clan_data.id;
check(Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("tokens");`)) === 2600, 'creating costs 400 tokens');
check((await s.call('ClanManagement.createClan', '1', s.hash(bal), 'Another', bal)).result === 2, 'one clan per character');
r = await R.call('ClanManagement.createClan', '1', R.hash('0'), 'Genjutsu Testers', '0');
check(r.result === 1, 'clan names are unique');
r = await s.call('ClanService.getClan');
check(r.result === 1 && r.clan_data.master_id === String(me) && r.clan_data.character_stamina === 100 && Array.isArray(r.building_data), 'clan base data');

// --- members -------------------------------------------------------------------
r = await F.call('ClanService.requestMembership', F.hash(String(clanId)), String(clanId));
check(r.status === 1 && r.result === 1, 'friend asks to join');
r = await s.call('ClanService.getMemberRequest');
check(r.result === 1 && r.request_list.some((q) => q.id === String(friendId)), 'master sees the request');
r = await s.call('ClanManagement.acceptMemberRequest', s.hash(String(friendId)), String(friendId));
check(r.result === 0 && r.accept_member[String(friendId)], 'request accepted');
r = await s.call('ClanService.getMemberList');
check(r.member_number === 2 && r.result[String(friendId)].level === 12, 'two members');
check((await F.call('ClanManagement.removeMember', F.hash(String(me)), String(me))).status !== 1, 'members cannot remove');

// --- donations, buildings, announcement ------------------------------------------
r = await s.call('ClanManagement.donateGold', '1', s.hash('20000'), '20000');
check(r.result === 20000, 'gold donated');
const code = 'abc123';
r = await s.call('ClanManagement.donateToken', s.hash(code), '1', s.hash('500'), '500', '11', s.hash('11'));
check(r.msg === 'not_registered', 'token donation needs a secure code');
php(String.raw`App\Models\User::where("username", "${user}")->first()->forceFill(["secure_code" => "${code}"])->save();`);
r = await s.call('ClanManagement.donateToken', s.hash('wrong'), '1', s.hash('500'), '500', '11', s.hash('11'));
check(r.msg === 'wrong_password', 'wrong secure code refused');
r = await s.call('ClanManagement.donateToken', s.hash(code), '1', s.hash('2550'), '2550', '11', s.hash('11'));
check(r.status !== 1, 'members keep 100 tokens');
r = await s.call('ClanManagement.donateToken', s.hash(code), '1', s.hash('1500'), '1500', '11', s.hash('11'));
check(r.result === 1500, 'tokens donated with the secure code');
r = await s.call('ClanService.getClanHallData');
check(r.result.clan_gold === 20000 && r.result.clan_token === 1500, 'treasury');
check((await s.call('ClanManagement.constructBuilding', s.hash('1'), '1')).status !== 1, 'building needs 1,000,000 clan gold');
db(String.raw`$db::table("clans")->where("id", ${clanId})->update(["gold" => 1000000]);`);
r = await s.call('ClanManagement.constructBuilding', s.hash('1'), '1');
check(r.status === 1 && r.building_data.level === 1, 'Ramen built');
check((await F.call('ClanManagement.constructBuilding', F.hash('2'), '2')).status !== 1, 'only the master builds');
r = await s.call('ClanManagement.saveAnnouncement', 'Fight every day!', s.hash('Fight every day!'));
check(r.result === 'Fight every day!', 'announcement saved');
r = await s.call('ClanManagement.buyMemberSlot');
check(r.member_slots === 30, '+10 slots for 300 clan tokens');

// --- rival clan and battles -------------------------------------------------------
r = await R.call('ClanManagement.createClan', '1', R.hash('0'), 'Rival Clan', '0');
check(r.status !== 1, 'creating needs 400 tokens');
const rivalClan = Number(db(String.raw`$id = $db::table("clans")->insertGetId(["name" => "Rival Clan", "master_id" => ${rivalId}, "season" => App\Game\Support\Clans::season(), "member_slots" => 20, "buildings" => "{}", "reputation" => 5000, "created_at" => now(), "updated_at" => now()]);
  App\Game\Support\Clans::addMember($id, ${rivalId}); echo $id;`));
r = await s.call('ClanService.getWarList');
check(r.result === 1 && r.war_list.some((c) => c.id === rivalClan) && !r.war_list.some((c) => c.id === clanId), 'war list shows other clans');
r = await s.call('ClanWar.searchClan', s.hash(String(clanId)), String(clanId));
check(r.result === 2, 'own clan cannot be attacked');
r = await s.call('ClanWar.getMemberList');
check(r.result === 1 && r.clan_members[String(friendId)], 'clan mates can help');

const defend = (members, quick) => s.call('ClanWar.getBattleDefender', '1', s.hash(rivalClan + members + s.key), rivalClan, 'Rival Clan', members, quick,
  0, '', '11', '', '', -1, -1, -1, -1, members ? 0 : 1, '');
const prest0 = Number(db(String.raw`echo App\Models\Character::find(${me})->prestige;`));
r = await defend(String(friendId), true);
check(r.status === 1 && r.result === 2 && [1, 2].includes(r.battle_result), 'quick battle decided by the server', JSON.stringify(r));
let staminaLeft = (await s.call('ClanService.getClan')).clan_data.character_stamina;
check(staminaLeft === 90, 'a battle costs 10 stamina');
r = await defend('', false);
check(r.result === 1 && r.defenders.includes(String(rivalId)) && r.battle_id, 'manual battle: defenders to fight', JSON.stringify(r));
r = await s.call('ClanWar.generateBattleResult', '1', '1', '', s.hash('1' + '' + s.key), '1', 'not-the-battle', '[]', '');
check(r.status === 1 && r.result === 0, 'a result needs the started battle id (and the time a battle takes)');
r = await defend('', false);
// The client loads each defender's profile when the battle opens (a friend here).
db(String.raw`App\Models\CharacterFriend::firstOrCreate(["character_id" => ${me}, "friend_id" => ${rivalId}]);`);
check((await s.call('CharacterDAO.getCharacterProfileById', String(rivalId))).status === 1, 'defender profile loaded');
await sleep(6500);
r = await s.call('ClanWar.generateBattleResult', '1', '1', '', s.hash('1' + '' + s.key), '1', String(r.battle_id), '[]', '');
check(r.status === 1 && r.result > 0 && r.prestige_gain === r.result, 'manual win: reputation and prestige', JSON.stringify(r));
const repWin = r.result;
r = await s.call('ClanService.getHistory', s.hash(String(clanId)), String(clanId));
check(r.result === 1 && r.clan_history.some((h) => h.type === 2 && h.type_data.endsWith(':' + repWin)), 'history has the win');
r = await R.call('ClanService.getHistory', R.hash(String(rivalClan)), String(rivalClan));
check(r.result === 1 && r.clan_history.some((h) => h.type === 2 && h.type_data.endsWith(':-1')), 'defender clan sees the lost defence');
const prest1 = Number(db(String.raw`echo App\Models\Character::find(${me})->prestige;`));
check(prest1 > prest0, 'prestige earned', `${prest0} -> ${prest1}`);
check(String((await s.call('CharacterDAO.getExtraData', '', '')).result.prestige) === String(prest1), 'prestige shown in the clan shop');

// --- clan shop (prestige) -----------------------------------------------------------
db(String.raw`App\Models\Character::where("id", ${me})->update(["prestige" => 600]);`);
r = await s.call('CharacterDAO.buyItemWithPrestige', 'item824', 1);
check(r.status === 1 && Number(db(String.raw`echo App\Models\Character::find(${me})->prestige;`)) === 100, 'Stamina Roll for 500 prestige');
check((await s.call('CharacterDAO.buyItemWithPrestige', 'item824', 1)).status !== 1, 'not enough prestige');

// --- stamina ------------------------------------------------------------------------
staminaLeft = (await s.call('ClanService.getClan')).clan_data.character_stamina;
r = await s.call('ClanService.buyStamina');
let st = (await s.call('ClanService.getClan')).clan_data;
check(r.status === 1 && st.character_stamina === Math.min(100, staminaLeft + 50) && (await s.call('ClanService.getClan')).stamina_item === 0, 'Stamina Roll used first (+50)');
r = await s.call('ClanService.upgradeStamina');
st = (await s.call('ClanService.getClan')).clan_data;
check(r.max_stamina === 150 && st.character_stamina === 150 && st.character_max_stamina === 150, 'max stamina +50 for 500 tokens');
db(String.raw`$db::table("clan_members")->where("character_id", ${me})->update(["stamina" => 0, "stamina_at" => (intdiv(time(), 1800) - 2) * 1800 + 1]);`);   // exactly two :00/:30 refills ago
st = (await s.call('ClanService.getClan')).clan_data;
check(st.character_stamina === 2 * (30 + 10), 'stamina refills each half hour (+30, +10 Ramen)', String(st.character_stamina));

// --- invitations, quitting ---------------------------------------------------------------
r = await F.call('ClanManagement.quitClan');
check(r.status === 1 && (await s.call('ClanService.getMemberList')).member_number === 1, 'friend quits');
r = await s.call('MailService.sendClanInviteById', s.hash(String(friendId)), String(friendId));
check(r.result === 1 && r.char_name === 'TestFriend', 'invitation mailed');
check((await s.call('MailService.sendClanInviteById', s.hash(String(rivalId)), String(rivalId))).result === 2, 'cannot invite a member of another clan');
const mails = (await F.call('MailService.getMail')).result;
const invite = mails.find((m) => m.type === 1);
check(!!invite, 'friend got the invitation mail');
r = await F.call('ClanManagement.acceptClanInvite', F.hash(invite.id + '1'), invite.id);
check(r.result === 0 && r.clan_data.id === clanId, 'invitation accepted');
r = await s.call('ClanManagement.removeMember', s.hash(String(friendId)), String(friendId));
check(r.result === String(friendId), 'master removes a member');

// --- season end: the season check freezes the standings, the rewards come after it ---------
// A season number of its own, so only our clan stands in it and no other player gets mail.
const SEASON = 9001;
const dropSeason = () => db(String.raw`foreach (App\Models\SeasonAudit::where("kind", "clan")->where("ref", "${SEASON}")->get() as $a) {
    $ids = App\Models\SeasonEntry::where("audit_id", $a->id)->pluck("id");
    $db::table("season_entry_users")->whereIn("entry_id", $ids)->delete();
    App\Models\SeasonFinding::where("audit_id", $a->id)->delete(); App\Models\SeasonAppeal::where("audit_id", $a->id)->delete();
    App\Models\SeasonEntry::where("audit_id", $a->id)->delete(); $a->delete(); }
  $db::table("clan_season_results")->where("season", ${SEASON})->delete();
  App\Models\NewsPost::where("source_key", "like", "classic:season:clan:${SEASON}:%")->delete();`);
dropSeason();
db(String.raw`$db::table("clans")->where("id", ${clanId})->update(["season" => ${SEASON}, "reputation" => 999999]);
  $db::table("clan_members")->where("clan_id", ${clanId})->where("character_id", ${me})->update(["season" => ${SEASON}, "reputation_gain" => 500]);`);
const mailCount = () => Number(db(String.raw`echo App\Models\CharacterMail::where("character_id", ${me})->where("type", 9)->count();`));
const before = mailCount();
try {
  db(String.raw`(new ReflectionMethod(App\Game\Seasons\Audit::class, "freeze"))->invoke(null, App\Game\Seasons\Kinds\Kind::for("clan"), "${SEASON}", Carbon\CarbonImmutable::now());`);
  const audit = JSON.parse(db(String.raw`$a = App\Models\SeasonAudit::where("kind", "clan")->where("ref", "${SEASON}")->first();
    echo json_encode(["status" => $a?->status, "first" => App\Models\SeasonEntry::where("audit_id", $a?->id)->where("final_rank", 1)->value("subject_id")]);`));
  check(audit.status === 'checking' && audit.first === clanId, 'season frozen for the fair check (our clan first)', JSON.stringify(audit));
  check(mailCount() === before, 'no reward before the check is over');
  db(String.raw`App\Game\Seasons\Audit::finalize(App\Models\SeasonAudit::where("kind", "clan")->where("ref", "${SEASON}")->first());`);
  const top = JSON.parse(db(String.raw`echo json_encode($db::table("clan_season_results")->where("season", ${SEASON})->where("rank", 1)->first());`));
  check(top && top.clan_id === clanId, 'season standings kept (our clan first)');
  check(mailCount() === before + 1, 'top clan member got the season reward mail');
} finally {
  dropSeason();
}

// --- dismiss -------------------------------------------------------------------------------
r = await s.call('ClanManagement.dismissClan', s.hash('nope'), '11', s.hash('11'));
check(r.msg === 'wrong_password', 'dismissing needs the secure code');
r = await s.call('ClanManagement.dismissClan', s.hash(code), '11', s.hash('11'));
check(r.status === 1 && (await s.call('ClanService.getClan')).result === 0, 'clan dismissed');
php(String.raw`App\Models\User::where("username", "${user}")->update(["secure_code" => null]);`);
db(String.raw`$db::table("clan_members")->where("clan_id", ${rivalClan})->delete(); $db::table("clans")->where("id", ${rivalClan})->delete();`);
done();
