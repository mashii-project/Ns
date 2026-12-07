// Arena League (Events window + pvp:season): leagues by season rating, frozen standings, rewards by mail.
//   node test-league.mjs
import { session, check, done, php } from './lib.mjs';

const s = await session({ fresh: true });
const id = s.charId;
const season = Number(php(String.raw`echo App\Game\Support\Seasons::current("pvp")["number"];`));
const FAKE = 9990 + Math.floor(Math.random() * 9);
const clean = () => php(String.raw`App\Game\Support\GameDb::table("pvp_seasons")->where("season", ${FAKE})->delete();
  App\Game\Support\GameDb::table("pvp_season_results")->where("season", ${FAKE})->delete();
  foreach (App\Models\SeasonAudit::where("kind", "pvp")->where("ref", "${FAKE}")->get() as $a) {
    App\Models\SeasonFinding::where("audit_id", $a->id)->delete(); App\Models\SeasonAppeal::where("audit_id", $a->id)->delete();
    App\Models\SeasonEntry::where("audit_id", $a->id)->delete(); $a->delete(); }
  App\Models\NewsPost::where("source_key", "like", "classic:season:pvp:${FAKE}:%")->delete();
  App\Models\CharacterMail::where("character_id", ${id})->where("title", "like", "Arena season ${FAKE}%")->delete();`);
clean();
const setRow = (seasonNo, points, win, lose) => php(String.raw`App\Game\Support\GameDb::table("character_pvp")->updateOrInsert(["character_id" => ${id}],
  ["season" => ${seasonNo}, "season_points" => ${points}, "season_win" => ${win}, "season_lose" => ${lose}, "updated_at" => now()]);`);

setRow(season, 320, 40, 16);
let r = await s.call('GjUi.open', 'hub', '');
check(r.status === 1 && r.panel.cards.some((c) => c.title === 'Arena League' && /Gold League · 320 points/.test(c.text)), 'the Events window shows the league', JSON.stringify(r.panel?.cards?.find((c) => c.title === 'Arena League')));
r = await s.call('GjUi.open', 'league', 'league');
const cards = r.panel?.cards || [];
const leagues = Number(php(String.raw`echo count(config("game.pvp.league.leagues"));`));
check(r.status === 1 && leagues === 8 && cards.length === leagues + 3 && cards[2].badge === 'new' && /you are here/.test(cards[2].text), 'eight leagues and three top-rank rewards; the player is in Gold', cards.map((c) => c.title + ':' + c.badge).join(' | '));
check(/Gold · 320 pts · 40W 16L/.test(r.panel.stats), 'season stats', r.panel.stats);
check(cards[5].items.length >= 2 && cards[5].items.some((x) => /^set\d+$/.test(x.code)), 'the Master League gives a costume', JSON.stringify(cards[5].items));
r = await s.call('GjUi.open', 'league', 'top');
check(r.status === 1 && r.panel.cards.some((c) => c.badge === 'new' && c.title.endsWith(s.char.character_name)), 'the player is in the top 10', r.panel.cards.map((c) => c.title).join(' | '));

// a season ends: the season check (App\Game\Seasons\Audit) freezes the standings, the rewards come
// after the check window, each once. A season number of its own, so only this ninja stands in it.
const freeze = () => php(String.raw`(new ReflectionMethod(App\Game\Seasons\Audit::class, "freeze"))->invoke(null, App\Game\Seasons\Kinds\Kind::for("pvp"), "${FAKE}", Carbon\CarbonImmutable::now());`);
const audit = String.raw`App\Models\SeasonAudit::where("kind", "pvp")->where("ref", "${FAKE}")->first()`;
setRow(FAKE, 1600, 130, 5);   // Master: 1501 to 2000
freeze();
check(php(String.raw`echo ${audit}?->status;`).trim() === 'checking', 'an ended season freezes for the fair check');
const res = JSON.parse(php(String.raw`echo json_encode(App\Game\Support\GameDb::table("pvp_season_results")->where(["season" => ${FAKE}, "character_id" => ${id}])->first());`));
const rewards = JSON.parse(res.rewards);
check(res.rank === 1 && res.league === 'Master' && rewards.includes('token300') && rewards.includes('token500') && rewards.some((x) => /^pet\d+$/.test(x)), 'rank 1 Master: league rewards plus the top-1 extras', res.rewards);
check(php(String.raw`echo App\Models\NewsPost::where("source_key", App\Game\Seasons\Audit::newsKey(${audit}, "check"))->exists() ? "y" : "n";`).trim() === 'y', 'a news post says the fair check runs');
r = await s.call('GjUi.open', 'league', 'last');
check(r.status === 1 && /Master League/.test(r.panel.cards[0]?.title) && /after the fair check/.test(r.panel.cards[0]?.text), 'Last Season shows the frozen result', JSON.stringify(r.panel?.cards?.[0]));
const mailCount = () => Number(php(String.raw`echo App\Models\CharacterMail::where("character_id", ${id})->where("title", "Arena season ${FAKE} rewards")->count();`));
check(mailCount() === 0, 'no reward before the check is over');
check(php(String.raw`echo App\Game\Seasons\Audit::finalize(${audit}) ? "y" : "n";`).trim() === 'y', 'the check ends: the season is paid');
check(mailCount() === 1, 'the rewards arrive by mail, once');
check(php(String.raw`echo App\Game\Seasons\Audit::finalize(${audit}) ? "y" : "n";`).trim() === 'n' && mailCount() === 1, 'a season is paid once');
r = await s.call('GjUi.open', 'league', 'last');
check(/rewards sent by mail/.test(r.panel.cards[0]?.text) && r.panel.cards[0]?.badge === 'done', 'Last Season says the rewards were sent', JSON.stringify(r.panel?.cards?.[0]));
// too few battles: no rewards
clean();
setRow(FAKE, 10, 1, 0);
freeze();
check(php(String.raw`echo App\Game\Support\GameDb::table("pvp_season_results")->where(["season" => ${FAKE}, "character_id" => ${id}])->value("rewards");`).trim() === '[]', 'fewer than 5 battles: no rewards');

clean();
setRow(season, 0, 0, 0);
done();
