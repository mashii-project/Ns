// Gift codes (Anni4th.claimStickerGift, the "Claim Code" box): rewards once per account, limits.
//   node test-giftcode.mjs
import { session, check, done, php, testAccount } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const gold = () => Number(php(String.raw`echo App\Models\Character::find(${id})->gold;`));
const make = (attrs) => php(String.raw`$c = App\Models\GiftCode::create(array_merge(["name" => "amf-test", "code1" => App\Models\GiftCode::randomPart(8),
  "code2" => App\Models\GiftCode::randomPart(16), "rewards" => ["gold_5000", "token_7"], "enabled" => true], json_decode('${JSON.stringify(attrs)}', true)));
  echo $c->code1, " ", $c->code2;`).trim().split(' ');
const claim = (c1, c2) => s.call('Anni4th.claimStickerGift', c1, c2);
const clear = () => php(String.raw`Illuminate\Support\Facades\RateLimiter::clear("giftcode:${userId}");`);

try {
  clear();
  php(String.raw`App\Models\Character::find(${id})->forceFill(["level" => 10, "xp" => App\Game\Support\Leveling::xpForLevel(10), "gold" => 0])->save();`);
  const [a1, a2] = make({});
  const t0 = tokens();
  let r = await claim(a1.toLowerCase(), a2.slice(0, 8) + ' ' + a2.slice(8));
  check(r.status === 1 && /accepted/.test(r.message) && gold() === 5000 && tokens() === t0 + 7
    && r.update_inventory.add_item_id.includes('gold5000'), 'code accepted (case and spaces ignored)', JSON.stringify(r));
  check((await claim(a1, a2)).status !== 1, 'once per account');

  const [b1, b2] = make({ max_uses: 1 });
  php(String.raw`$g = App\Models\GiftCode::where("code1", "${b1}")->first(); $g->forceFill(["uses" => 1])->save();`);
  check((await claim(b1, b2)).status !== 1, 'used up');
  const [c1, c2] = make({ expires_at: '2020-01-01 00:00:00' });
  check(/expired/.test((await claim(c1, c2)).error || ''), 'expired');
  const [d1, d2] = make({ min_level: 30 });
  check(/level 30/.test((await claim(d1, d2)).error || ''), 'level limit');
  const [e1, e2] = make({ rewards: ['set1286|set1287'] });
  r = await claim(e1, e2);
  const gender = Number(php(String.raw`echo App\Models\Character::find(${id})->gender;`));
  check(r.status === 1 && r.update_inventory.add_item_id.includes(gender === 1 ? 'set1287' : 'set1286'), 'clothing for the right gender', JSON.stringify(r.update_inventory?.add_item_id));

  // Wrong codes are limited.
  for (let i = 0; i < 10; i++) await claim('WRONG000', 'WRONGWRONGWRONG0');
  r = await claim(a1, a2);
  check(/Too many/.test(r.error || ''), 'too many wrong codes: locked for a while', r.error || '');
} finally {
  clear();
  php(String.raw`$ids = App\Models\GiftCode::where("name", "amf-test")->pluck("id"); App\Game\Support\GameDb::table("gift_code_claims")->whereIn("gift_code_id", $ids)->delete();
    App\Models\GiftCode::whereIn("id", $ids)->delete(); App\Models\User::find(${userId})->forceFill(["tokens" => 5000])->save();`);
}
done();
