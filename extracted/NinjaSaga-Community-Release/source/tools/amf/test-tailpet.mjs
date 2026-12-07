// Tailed Beast pet shop (Anni5th.getTailPet / buyPet) during the offer.tailed_beasts event.
//   node test-tailpet.mjs
import { session, check, done, php, testAccount, serverNow, dropTestNews } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const testStart = serverNow();
const backup = php(String.raw`$f = tempnam(sys_get_temp_dir(), "gj-tp"); file_put_contents($f, json_encode(App\Game\Support\GameDb::table("game_events")->where("key", "offer.tailed_beasts")->first())); echo $f;`).trim();
const open = (yes) => php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "offer.tailed_beasts")->update(["enabled" => 1, "recurrence" => "once",
  "starts_at" => now()->subHour()->toDateTimeString(), "ends_at" => ${yes ? 'now()->addDay()' : 'now()->subMinute()'}->toDateTimeString()]); App\Game\Events\Calendar::forget();`);
try {
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 20000, "account_type" => 1, "emblem_expires_at" => null])->save();
    App\Models\CharacterPet::where("character_id", ${id})->delete();`);
  open(false);
  let r = await s.call('Anni5th.getTailPet');
  check(r.status === 1 && r.active_tail_number.length === 0, 'shop closed outside the event');
  check((await s.call('Anni5th.buyPet', '65', 'Kyubi', 'en')).status !== 1, 'no buying while closed');
  open(true);
  r = await s.call('Anni5th.getTailPet');
  check(r.active_tail_number.length === 9 && r.owned_tail_number.length === 0, 'nine beasts on sale');
  const t0 = tokens();
  r = await s.call('Anni5th.buyPet', '65', 'Kyubi', 'en');
  check(r.status === 1 && r.result.petId === 65 && r.result.hash && tokens() === t0 - 6500, 'Kyubi for 6,500 tokens', r.error || '');
  check((await s.call('Anni5th.getTailPet')).owned_tail_number.includes(9), 'Kyubi shown as owned');
  check((await s.call('Anni5th.buyPet', '65', 'Kyubi', 'en')).status !== 1, 'owned once');
  check((await s.call('Anni5th.buyPet', '1', 'Dog', 'en')).status !== 1, 'only the Bijuu');
} finally {
  php(String.raw`$f = "${backup.replaceAll('\\', '/')}"; $row = json_decode(file_get_contents($f), true);
    App\Game\Support\GameDb::table("game_events")->where("id", $row["id"])->update(array_diff_key($row, ["id" => 1])); @unlink($f); App\Game\Events\Calendar::forget();`);
  dropTestNews('offer.tailed_beasts', testStart);
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000])->save(); App\Models\CharacterPet::where("character_id", ${id})->delete();`);
}
done();
