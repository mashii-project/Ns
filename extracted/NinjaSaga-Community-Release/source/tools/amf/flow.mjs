// End-to-end check of the login flow against a running server, with the same
// checksum tests the client does (Account.setupAccount, parseRawCharacter,
// parseCharacterData). Uses the local test account (devenv/secrets/test-player.txt).
//
//   node flow.mjs [--url http://127.0.0.1:8080/amf/] [--create Name]
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { encodeRequest, decodeResponse } from './call.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const SALT = 'Vmn34aAciYK00Hen26nT01';
const argv = process.argv.slice(2);
const opt = (k, d) => (argv.indexOf(k) >= 0 ? argv[argv.indexOf(k) + 1] : d);
const URL_ = opt('--url', 'http://127.0.0.1:8080/amf/');
const secrets = readFileSync(join(here, '..', '..', 'devenv', 'secrets', 'test-player.txt'), 'utf8');
const user = /username: (\S+)/.exec(secrets)[1];
const pass = /password: (\S+)/.exec(secrets)[1];

let key = '';
const getHash = (s) => createHash('sha1').update(s + SALT + key, 'latin1').digest('hex').substr(parseInt(key[1], 16), 12);
const S = (v) => (v === null ? 'null' : v === undefined ? 'undefined' : Array.isArray(v) ? v.map(S).join(',') : String(v));

async function call(target, args) {
  const res = await fetch(URL_, { method: 'POST', headers: { 'Content-Type': 'application/x-amf' }, body: encodeRequest(target, args) });
  const data = decodeResponse(Buffer.from(await res.arrayBuffer())).bodies[0].data;
  return data;
}
let failures = 0;
const check = (ok, what) => { console.log(`${ok ? 'ok  ' : 'FAIL'} ${what}`); if (!ok) failures++; };

const login = await call('SystemService.login', [user, pass, '3.3.00809']);
check(login.status === 1, `login (${login.error || 'status 1'})`);
if (login.status !== 1) process.exit(1);
const [id, type, balance, sk] = login.result;
key = sk;
check(getHash(`${id}|${type}|${balance}`) === login.signature, 'account signature');
check(Array.isArray(login.swf_versions) && login.swf_versions.some((v) => v.type === 'data'), 'swf_versions has data');

let list = await call('CharacterDAO.getCharactersList', [key]);
check(list.status === 1, `character list (${list.result?.length ?? 0})`);
let charId = list.result?.[0]?.[0];
const createName = opt('--create', charId ? null : 'Tester' + Math.floor(Math.random() * 1000));
if (createName) {
  const created = await call('CharacterDAO.createCharacter', [key, createName, 0, 0, 0, '01_0', '01_0']);
  check(created.status === 1 && created.character_id > 0, `create character ${createName} (${created.error || created.character_id})`);
  charId = created.character_id;
}

const got = await call('CharacterDAO.getCharacterById', [key, charId]);
check(got.status === 1, `select character ${charId} (${got.error || 'ok'})`);
const r = got.result;
const str = S(r.character_id) + S(r.character_level) + S(r.character_xp) + S(r.character_rank) + S(r.character_gold) + S(r.character_armor)
  + S(r.character_equipped_skills) + S(r.character_equipped_weapon) + S(r.character_equipped_body_set) + S(r.character_body_set)
  + S(r.character_item) + S(r.character_weapon) + S(r.character_skill) + S(r.character_magatama) + S(r.character_npc)
  + S(r.character_equipped_back_item) + S(r.character_back_item) + S(r.character_equipped_accessory) + S(r.character_accessory)
  + S(r.character_hair_color) + S(r.character_gender) + S(r.character_skin_color) + S(r.character_face) + S(r.character_hair)
  + S(r.character_fire) + S(r.character_water) + S(r.character_wind) + S(r.character_earth) + S(r.character_lightning)
  + S(r.character_taijutsu) + S(r.character_genjutsu) + S(r.character_summon) + S(r.character_control) + S(r.character_bloodline)
  + S(r.character_mission) + S(r.character_ninja_essence) + S(r.character_material) + S(r.character_inv_hair)
  + (r.daily ? S(r.daily.total) + S(r.daily.amount) + S(r.daily.completeTime) + S(r.daily.type) : '');
check(getHash(str) === r.character_hash, 'character_hash');
const pre = [r.character_level, r.character_xp, r.character_rank, r.character_equipped_skills, r.character_fire, r.character_water, r.character_earth, r.character_lightning].map(S).join(',');
check(getHash(pre) === r.character_pre_hash, 'character_pre_hash');
const e = r.expiry_data;
check(e && getHash(e.remove_inv_arr.join(',') + e.add_inv_arr.join(',') + e.equip_arr.join(',') + e.current_expiry_arr.join(',') + e.remove_equip_arr.join(',')) === e.expiry_hash, 'expiry_hash');
for (const k of ['weapon', 'body_set', 'item', 'essence', 'material', 'back', 'pet']) {
  if (typeof r.character_inv_slots?.[k] !== 'number') check(false, `inv_slots.${k}`);
}

const sys = await call('SystemData.get', [key, false]);
check(sys.status === 1 && typeof sys.result?.server_time === 'number', 'SystemData.get');

const extra = await call('CharacterDAO.getExtraData', [key, getHash(String(r.character_xp)), '']);
check(extra.status === 1, `getExtraData (${extra.error || 'ok'})`);
const x = extra.result;
const pvp = x.pvp_record ? [x.pvp_record.play, x.pvp_record.win, x.pvp_record.lose, x.pvp_record.disconnect, x.pvp_record.avg_level_diff].map(S).join(',') : '';
const training = x.training_skill ? S(x.training_skill.id) + ',' + S(x.training_skill.time) : '';
const pets = (x.player_pet || []).map((p) => `${p.id},${p.swfName},${p.clsName},${p.level},${p.xp},${p.equipped ? '1' : '0'},${p.skills ? S(p.skills) : ''}`).join(',');
const hashStr = `${pvp},${training},${pets},${S(x.consecutive_days)},${x.roulette_allowed ? '1' : '0'},${x.is_fan ? '1' : '0'}`;
check(getHash(hashStr) === x.extra_data_hash, 'extra_data_hash');
check(Array.isArray(x.bloodline) && Array.isArray(x.player_pet), 'extra arrays present');

console.log(failures ? `\n${failures} check(s) failed` : '\nall checks passed');
process.exit(failures ? 1 : 0);
