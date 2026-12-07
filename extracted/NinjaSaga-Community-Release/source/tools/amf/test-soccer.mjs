// Soccer Fever (Football2018.*): guesses by stage, closing, results, prize tiers, results news.
//   node test-soccer.mjs
import { session, check, done, php, testAccount, serverNow, dropTestNews } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const testStart = serverNow();
const backup = php(String.raw`$f = tempnam(sys_get_temp_dir(), "gj-sf"); file_put_contents($f, json_encode(App\Game\Support\GameDb::table("game_events")->where("key", "soccer_fever")->first())); echo $f;`).trim();
// The run started six days ago; its length puts "now" at the given part of it.
const start = php(String.raw`echo now(config("genjutsu.game_timezone"))->subDays(6)->startOfMinute()->toDateTimeString();`).trim();
const at = (part) => php(String.raw`$s = Carbon\Carbon::parse("${start}", config("genjutsu.game_timezone"));
  App\Game\Support\GameDb::table("game_events")->where("key", "soccer_fever")->update(["enabled" => 1, "recurrence" => "once",
  "starts_at" => $s->toDateTimeString(), "ends_at" => $s->copy()->addSeconds((int) round(6 * 86400 / ${part}))->toDateTimeString()]); App\Game\Events\Calendar::forget();`);
const data = () => s.call('Football2018.getFootballData');
const buy = (c1, c2, price, hash) => s.call('Football2018.buyFootballCard', String(c1), String(c2), price, hash ?? s.hash(`${c1}${c2}${price}`));
const hashOf = (r) => s.hash(r.available_country.join(',') + r.price + r.selected_combination.join(',') + (r.winner_1 && r.winner_2 ? `${r.winner_1}${r.winner_2}` : '') + r.event_end);
const setCards = (cards) => php(String.raw`App\Game\Support\State::put(${id}, "soccer_fever.cards", ["run" => substr("${start}", 0, 10), "cards" => ${JSON.stringify(cards)}, "claimed" => false]);`);

try {
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000])->save(); App\Game\Support\State::forget(${id}, "soccer_fever.cards");`);
  const ranking = php(String.raw`echo json_encode(App\Game\Events\SoccerFever::ranking(Carbon\CarbonImmutable::parse("${start}", config("genjutsu.game_timezone"))));`);
  const [w1, w2] = JSON.parse(ranking);
  const loser = JSON.parse(ranking)[20];

  // Group stage: every team, 20 tokens.
  at(0.01);
  let r = await data();
  check(r.status === 1 && r.price === 20 && r.available_country.length === 32 && r.event_end === 0 && r.claim === 0, 'group stage: 32 teams, 20 tokens', JSON.stringify(r).slice(0, 200));
  check(r.hash === hashOf(r), 'data hash as the panel checks it');
  const t0 = tokens();
  r = await buy(loser, w2, 20);
  check(r.status === 1 && tokens() === t0 - 20, 'guess for 20 tokens', r.error || '');
  check((await buy(loser, w2, 20)).status !== 1, 'same combination once');
  check((await buy(w1, w1, 20)).status !== 1, 'two different teams');
  check((await buy(w1, w2, 20, s.hash('x'))).status !== 1, 'bad hash refused');
  check((await buy(w1, w2, 150)).status !== 1, 'wrong price refused');
  check((await data()).selected_combination.includes(`${loser},${w2}`), 'guess listed');

  // Quarter-finals: 8 teams, 150 tokens.
  at(0.6);
  r = await data();
  check(r.price === 150 && r.available_country.length === 8 && r.available_country.includes(w1) && !r.available_country.includes(loser), 'quarter-finals: 8 teams, 150 tokens');
  check(JSON.stringify(r.available_country) === JSON.stringify([...r.available_country].sort((a, b) => a - b)), 'teams sorted (ranking stays secret)');
  check((await buy(loser, w1, 150)).status !== 1, 'knocked-out team refused');
  const t1 = tokens();
  check((await buy(w1, w2, 150)).status === 1 && tokens() === t1 - 150, 'guess for 150 tokens');

  // Semi-finals, then guessing closes.
  at(0.75);
  r = await data();
  check(r.price === 800 && r.available_country.length === 4, 'semi-finals: 4 teams, 800 tokens');
  at(0.82);
  r = await data();
  check(r.event_end === 1 && !r.winner_1 && r.claim === 0, 'guessing closed, no results yet');
  check((await buy(w2, w1, 800)).status !== 1, 'no guesses after closing');
  check((await s.call('Football2018.claimCard')).status !== 1, 'nothing to claim before the results');

  // Results: champion and runner-up guessed -> First Prize.
  at(0.9);
  r = await data();
  check(r.winner_1 === w1 && r.winner_2 === w2 && r.claim === 1 && r.hash === hashOf(r), 'results out: First Prize to claim');
  check((await s.call('CharacterDAO.getExtraData', '', '')).result.football_2018_claim === 1, 'extraData football_2018_claim');
  const h = await s.call('Football2018.getFootballCardHistory');
  check(h.card_data.length === 2 && h.card_data[1].COST === '150' && h.card_data[1].COUNTRY_1ST === String(w1), 'guess history', JSON.stringify(h.card_data));
  r = await s.call('Football2018.claimCard');
  const set = Number(php(String.raw`echo App\Models\Character::find(${id})->gender;`)) === 1 ? 'set1287' : 'set1286';
  check(r.status === 1 && ['skill868', 'wpn1587', set, 'gold100000'].every((x) => r.update_inventory.add_item_id.includes(x)), 'First Prize given', JSON.stringify(r.update_inventory?.add_item_id));
  check((await s.call('Football2018.claimCard')).status !== 1 && (await data()).claim === 0, 'claimed once');

  setCards([[w1, loser, 20, 'x']]);
  check((await data()).claim === 2, 'champion only: Second Prize');
  setCards([[loser, w1, 20, 'x']]);
  check((await data()).claim === 3, 'took part: Golden Football');
  r = await s.call('Football2018.claimCard');
  check(r.status === 1 && JSON.stringify(r.update_inventory.add_item_id) === '["wpn1587"]', 'participation prize', JSON.stringify(r.update_inventory?.add_item_id));

  // Results news, once.
  const news = php(String.raw`$p = App\Game\Events\SoccerFever::announce(); echo $p ? $p->title : "-"; echo "|"; echo App\Game\Events\SoccerFever::announce() ? "again" : "once";`).trim();
  const champ = php(String.raw`echo App\Game\Events\SoccerFever::teamName(${w1});`).trim();
  check(news === `${champ} win the Genjutsu Cup!|once`, 'results news posted once', news);
} finally {
  php(String.raw`$f = "${backup.replaceAll('\\', '/')}"; $row = json_decode(file_get_contents($f), true);
    App\Game\Support\GameDb::table("game_events")->where("id", $row["id"])->update(array_diff_key($row, ["id" => 1])); @unlink($f); App\Game\Events\Calendar::forget();
    App\Game\Support\State::forget(${id}, "soccer_fever.cards");
    $i = App\Models\Character::find(${id})->inventory(); foreach ([["weapon", 1587], ["set", 1286], ["set", 1287], ["skill", 868]] as [$k, $n]) { while ($i->has($k, $n)) { $i->remove($k, $n); } }`);
  dropTestNews('soccer_fever', testStart);
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000])->save();`);
}
done();
