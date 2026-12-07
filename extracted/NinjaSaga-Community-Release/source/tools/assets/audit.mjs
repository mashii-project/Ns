// Checklist row 15 (asset audit): every item, jutsu, pet, enemy, NPC, mission and background the
// game data names has its SWF in the BUILT client, and each SWF holds the classes the 3.3 client
// asks it for (GF.getAsset / getDefinition by name: a missing class draws nothing). Also: every
// reward id in the server config and the Ninja Sage data exists, every panel the server opens
// is in the build, every static "gj/..." path of the patched client code is in the build.
//
//   node tools/assets/audit.mjs          -> summary on stdout, every finding in tools/assets/audit.json
//
// Run it only while no client build is running: build.mjs swaps the folder this reads, and an
// open file in it makes that swap fail on Windows.
import { existsSync, readdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { inflateSync } from 'node:zlib';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
const BUILD = '3.3.00810';
const live = join(root, 'client', 'build', 'cdn', 'swf', BUILD);
const swfDir = join(live, 'swf');
const data = join(root, 'server', 'storage', 'app', 'gamedata');
const cfgDir = join(root, 'server', 'config');
const panelAs = join(root, 'tools', 'client-build', 'patches', 'code_library', 'ninjasaga', 'Panel.as');
const mainAs = join(root, 'sources', 'decompiled', 'ns33', 'code_library', 'scripts', 'ninjasaga', 'Main.as');
if (!existsSync(swfDir)) throw new Error('no built client at ' + swfDir);
if (existsSync(live + '.next')) console.warn('note: a client build is staged or running (' + BUILD + '.next exists)');

// ---------------------------------------------------------------------------- SWF reading
const swfCache = new Map();
/** {names:Set of SymbolClass/ExportAssets names, abc:[Buffer]} or {error} */
function readSwf(file) {
  if (swfCache.has(file)) return swfCache.get(file);
  let out;
  try {
    const buf = readFileSync(file);
    if (buf.length < 8) throw new Error('empty file');
    const sig = buf.toString('latin1', 0, 3);
    let body;
    if (sig === 'FWS') body = buf.subarray(8);
    else if (sig === 'CWS') body = inflateSync(buf.subarray(8));
    else if (sig === 'ZWS') throw new Error('LZMA-compressed (ZWS), not read by this audit');
    else throw new Error('not a SWF (' + JSON.stringify(sig) + ')');
    const nbits = body[0] >> 3;
    let pos = Math.ceil((5 + 4 * nbits) / 8) + 4;
    const names = new Set();
    const abc = [];
    while (pos + 2 <= body.length) {
      const h = body.readUInt16LE(pos); pos += 2;
      const code = h >> 6;
      let len = h & 0x3f;
      if (len === 0x3f) { len = body.readUInt32LE(pos); pos += 4; }
      if (code === 0) break;
      if (code === 76 || code === 56) {
        let p = pos;
        const n = body.readUInt16LE(p); p += 2;
        for (let i = 0; i < n; i++) {
          p += 2;
          const e = body.indexOf(0, p);
          names.add(body.toString('utf8', p, e));
          p = e + 1;
        }
      } else if (code === 82 || code === 72) {
        abc.push(abcOf(body.subarray(pos, pos + len), code));
      }
      pos += len;
    }
    out = { names, abc, size: buf.length };
  } catch (e) {
    out = { error: e.message };
  }
  swfCache.set(file, out);
  return out;
}
/** a class the client looks up by name: linked to a symbol, or at least defined in the file's code */
function hasClass(swf, cls) {
  if (swf.names.has(cls)) return true;
  const needle = Buffer.from(cls, 'utf8');
  return swf.abc.some((b) => b.indexOf(needle) >= 0) ? 'code' : false;
}

// ---------------------------------------------------------------------------- ABC reading
// AVM2 operand layouts (u = u30, b = u8, s = s24); every opcode not listed has none
const OPS = {};
for (const op of [0x04, 0x05, 0x06, 0x08, 0x25, 0x2c, 0x2d, 0x2e, 0x2f, 0x31, 0x40, 0x41, 0x42, 0x49, 0x53, 0x55, 0x56, 0x58, 0x59, 0x5a, 0x5d, 0x5e, 0x5f,
  0x60, 0x61, 0x62, 0x63, 0x66, 0x68, 0x6a, 0x6c, 0x6d, 0x6e, 0x6f, 0x80, 0x86, 0x92, 0x94, 0xb2, 0xc2, 0xc3, 0xf0, 0xf1]) OPS[op] = 'u';
for (const op of [0x32, 0x43, 0x44, 0x45, 0x46, 0x4a, 0x4c, 0x4e, 0x4f]) OPS[op] = 'uu';
for (let op = 0x0c; op <= 0x1a; op++) OPS[op] = 's';
OPS[0x24] = 'b'; OPS[0x65] = 'b'; OPS[0xef] = 'bubu';
/** a method body's instructions: [{op, args}] (lookupswitch's targets are skipped) */
function decode(code) {
  const out = [];
  let p = 0;
  const u = () => { let v = 0, shift = 0; for (let q = 0; q < 5; q++) { const b = code[p++]; v += (b & 0x7f) * 2 ** shift; if (!(b & 0x80)) break; shift += 7; } return v; };
  while (p < code.length) {
    const op = code[p++];
    const args = [];
    if (op === 0x1b) { p += 3; const n = u(); p += 3 * (n + 1); }
    else for (const f of OPS[op] || '') {
      if (f === 'u') args.push(u());
      else if (f === 'b') args.push(code[p++]);
      else { args.push(code.readIntLE(p, 3)); p += 3; }
    }
    out.push({ op, args });
  }
  return out;
}
/** The strings each method body pushes (pushstring) and the EnemyData.getByPos(n) positions it asks for. */
function pushedStrings(abcBuf) {
  let pos = 0;
  const u8 = () => abcBuf[pos++];
  const vu = () => {
    let result = 0, shift = 0;
    for (let i = 0; i < 5; i++) { const b = u8(); result += (b & 0x7f) * 2 ** shift; if (!(b & 0x80)) break; shift += 7; }
    return result;
  };
  pos += 4;
  const ints = [0];
  for (let i = 1, n = vu(); i < n; i++) ints.push(vu() | 0);
  for (let i = 1, n = vu(); i < n; i++) vu();
  { const n = vu(); pos += Math.max(0, n - 1) * 8; }
  const strings = [null];
  for (let i = 1, n = vu(); i < n; i++) { const len = vu(); strings.push(abcBuf.toString('utf8', pos, pos + len)); pos += len; }
  for (let i = 1, n = vu(); i < n; i++) { u8(); vu(); }
  for (let i = 1, n = vu(); i < n; i++) { const m = vu(); for (let j = 0; j < m; j++) vu(); }
  const mnNames = [null];
  for (let i = 1, n = vu(); i < n; i++) {
    const kind = u8();
    let name = null;
    if (kind === 0x07 || kind === 0x0d) { vu(); name = strings[vu()]; }
    else if (kind === 0x09 || kind === 0x0e) { name = strings[vu()]; vu(); }
    else if (kind === 0x0f || kind === 0x10) name = strings[vu()];
    else if (kind === 0x1b || kind === 0x1c) vu();
    else if (kind === 0x1d) { vu(); const m = vu(); for (let j = 0; j < m; j++) vu(); }
    else if (kind !== 0x11 && kind !== 0x12) throw new Error('multiname kind ' + kind);
    mnNames.push(name);
  }
  for (let i = 0, n = vu(); i < n; i++) {
    const params = vu(); vu();
    for (let j = 0; j < params; j++) vu();
    vu();
    const flags = u8();
    if (flags & 0x08) { const m = vu(); for (let j = 0; j < m; j++) { vu(); u8(); } }
    if (flags & 0x80) for (let j = 0; j < params; j++) vu();
  }
  for (let i = 0, n = vu(); i < n; i++) { vu(); const m = vu(); for (let j = 0; j < 2 * m; j++) vu(); }
  const traits = () => {
    for (let i = 0, n = vu(); i < n; i++) {
      vu();
      const kb = u8(), kind = kb & 0x0f;
      if (kind === 0 || kind === 6) { vu(); vu(); if (vu()) u8(); } else { vu(); vu(); }
      if (kb & 0x40) { const m = vu(); for (let j = 0; j < m; j++) vu(); }
    }
  };
  const nClasses = vu();
  for (let i = 0; i < nClasses; i++) {
    vu(); vu();
    const flags = u8();
    if (flags & 0x08) vu();
    for (let j = 0, m = vu(); j < m; j++) vu();
    vu(); traits();
  }
  for (let i = 0; i < nClasses; i++) { vu(); traits(); }
  for (let i = 0, n = vu(); i < n; i++) { vu(); traits(); }
  const bodies = [];
  for (let i = 0, n = vu(); i < n; i++) {
    vu(); vu(); vu(); vu(); vu();
    const len = vu();
    const code = abcBuf.subarray(pos, pos + len);
    pos += len;
    for (let j = 0, m = vu(); j < m; j++) { vu(); vu(); vu(); vu(); vu(); }
    traits();
    const ins = decode(code);
    const pushed = new Set();
    const byPos = new Set();
    const nameOf = (x) => (x && (x.op === 0x60 || x.op === 0x5d || x.op === 0x66) ? mnNames[x.args[0]] : null);
    for (let k = 0; k < ins.length; k++) {
      const x = ins[k];
      if (x.op === 0x2c) pushed.add(strings[x.args[0]]);
      // EnemyData.getInstance().getByPos(n): getlex EnemyData, callproperty getInstance 0, push n, callproperty getByPos 1
      if ((x.op === 0x46 || x.op === 0x4f || x.op === 0x4c) && mnNames[x.args[0]] === 'getByPos' && x.args[1] === 1 && k >= 3) {
        const n = ins[k - 1], gi = ins[k - 2];
        if (!(gi.op === 0x46 && mnNames[gi.args[0]] === 'getInstance' && nameOf(ins[k - 3]) === 'EnemyData')) continue;
        if (n.op === 0x24) byPos.add(n.args[0] << 24 >> 24);
        else if (n.op === 0x25) byPos.add(n.args[0]);
        else if (n.op === 0x2d) byPos.add(ints[n.args[0]]);
      }
    }
    bodies.push({ pushed, byPos });
  }
  return bodies;
}
/** ABC buffers of a DoABC tag (82 has flags + a name before the bytecode) */
const abcOf = (tagBody, code) => (code === 72 ? tagBody : tagBody.subarray(tagBody.indexOf(0, 4) + 1));

// ---------------------------------------------------------------------------- findings
const findings = [];
const counts = {};
function finding(kind, id, name, file, problem) {
  findings.push({ kind, id, name: name ?? '', file, problem });
}
function count(kind, ok) {
  counts[kind] ??= { checked: 0, ok: 0 };
  counts[kind].checked++;
  if (ok) counts[kind].ok++;
}
/** checks one SWF: exists, readable, classes; optional classes only reported when missing */
function checkSwf(kind, id, name, rel, required = [], optional = []) {
  const file = join(swfDir, rel);
  if (!existsSync(file) || statSync(file).size === 0) {
    finding(kind, id, name, rel, 'missing file');
    count(kind, false);
    return null;
  }
  const swf = readSwf(file);
  if (swf.error) {
    finding(kind, id, name, rel, swf.error);
    count(kind, false);
    return null;
  }
  const missing = required.filter((c) => !hasClass(swf, c));
  if (missing.length) finding(kind, id, name, rel, 'no class ' + missing.join(', '));
  const soft = optional.filter((c) => !hasClass(swf, c));
  if (soft.length) finding(kind + ' (optional part)', id, name, rel, 'no class ' + soft.join(', '));
  count(kind, missing.length === 0);
  return swf;
}

// ---------------------------------------------------------------------------- data
const J = (p) => JSON.parse(readFileSync(p, 'utf8'));
const g = (n) => (existsSync(join(data, n + '.json')) ? J(join(data, n + '.json')) : {});
const ns = (n) => (existsSync(join(data, 'ns', n + '.json')) ? J(join(data, 'ns', n + '.json')) : {});
const vals = (o) => (Array.isArray(o) ? o : Object.values(o));
const byId = (...lists) => {
  const m = new Map();
  for (const l of lists) for (const v of vals(l)) if (v && v.id !== undefined) m.set(String(v.id), v);
  return m;
};
const client = J(join(root, 'client', 'ns-port', 'data', 'items.json'));

const weapons = byId(g('weapons'), ns('weapons'));
const backs = byId(g('back_items'), ns('back_items'));
const accs = byId(g('accessories'), ns('accessories'));
const setsBoy = byId(g('body_sets_boy'), ns('body_sets_boy'));
const setsGirl = byId(g('body_sets_girl'), ns('body_sets_girl'));
const hairs = byId(g('hairs'), ns('hairs'));
const skills = byId(g('skills'), ns('skills'));
const pets = byId(g('pets'), ns('pets'));
const enemies = byId(g('enemies'), ns('enemies'));
const items = byId(g('items'), ns('items'));
const missions = byId(g('missions'));
const enemyList = vals(g('enemy_list'));

// the client and the server must know the same Ninja Sage items
const pairs = { weapon: 'weapons', back_item: 'back_items', accessory: 'accessories', body_set_boy: 'body_sets_boy',
  body_set_girl: 'body_sets_girl', hair: 'hairs', skill: 'skills', pet: 'pets', enemy: 'enemies', item: 'items' };
for (const [ck, sk] of Object.entries(pairs)) {
  const c = new Set(vals(client[ck] || {}).map((v) => String(v.id)));
  const s = new Set(vals(ns(sk)).map((v) => String(v.id)));
  for (const id of c) if (!s.has(id)) finding('data', id, '', 'client/ns-port/data/items.json ' + ck, 'only the client knows it (server gamedata ns/' + sk + '.json lacks it)');
  for (const id of s) if (!c.has(id)) finding('data', id, '', 'gamedata/ns/' + sk + '.json', 'only the server knows it (client items.json ' + ck + ' lacks it)');
}

// ---------------------------------------------------------------------------- gear
const PARTS = ['upper_body', 'lower_body', 'left_upper_arm', 'left_lower_arm', 'left_hand', 'left_upper_leg', 'left_lower_leg',
  'left_shoe', 'right_upper_arm', 'right_lower_arm', 'right_hand', 'right_upper_leg', 'right_lower_leg', 'right_shoe'];
for (const [id, w] of weapons) checkSwf('weapon', id, w.name, `items/${w.swfName}.swf`, ['weapon', 'icon']);
for (const [id, b] of backs) checkSwf('back item', id, b.name, `items/${b.swfName}.swf`, ['back_item', 'icon']);
for (const [id, a] of accs) checkSwf('accessory', id, a.name, `items/${a.swfName}.swf`, ['icon'], ['accessory']);
for (const [id, s] of setsBoy) checkSwf('costume', id, s.name, `items/${s.swfName}.swf`, ['icon', ...PARTS]);
for (const [id, s] of setsGirl) checkSwf('costume', id, s.name, `items/${s.swfName}.swf`, ['icon', ...PARTS]);
for (const [id, h] of hairs) checkSwf('hair', id, h.name, `items/hair_${h.swfName}.swf`, ['hair']);

// ---------------------------------------------------------------------------- jutsu
const cap = (s) => s.charAt(0).toUpperCase() + s.slice(1);
/** library/icons/skill_icon_<A>-<B>.swf, class = the jutsu's swf name (Item.getSkillIcon) */
function skillIconRel(swf) {
  const n = parseInt(String(swf).slice(6), 10);
  const b = n % 10 === 0 ? n : (Math.floor(n / 10) + 1) * 10;
  return `library/icons/skill_icon_${b - 9}-${b}.swf`;
}
// a passive bloodline / senjutsu jutsu (bloodline_type / senjutsu_type false: always on, no CP, no
// cooldown) is never cast: it has an icon and no animation file
const allSkills = [];
for (const [id, s] of skills) allSkills.push([id, s.name, s.swfName, false]);
for (const s of vals(g('bloodline_skills'))) allSkills.push([s.skill_id, s.name, s.swf_name, s.bloodline_type === false]);
for (const s of vals(g('senjutsu_skills'))) allSkills.push([s.skill_id, s.name, s.swf_name, s.senjutsu_type === false]);
for (const [id, name, swf, passive] of allSkills) {
  if (!swf) { finding('jutsu', id, name, '', 'no swf name in the data'); continue; }
  if (!passive) checkSwf('jutsu', id, name, `skills/${swf}.swf`, [cap(swf)], ['icon']);
  checkSwf('jutsu icon', id, name, skillIconRel(swf), [swf]);
}

// ---------------------------------------------------------------------------- pets, enemies, NPCs
for (const [id, p] of pets) checkSwf('pet', id, p.name, `pets/${p.swfName}.swf`, [p.clsName, 'StaticFullBody', 'icon'].filter(Boolean));
for (const [id, e] of enemies) if (e.swfName) checkSwf('enemy', id, e.name, `enemies/${e.swfName}.swf`, [e.clsName].filter(Boolean));
const seenEne = new Set([...enemies.values()].map((e) => e.swfName));
for (const e of vals(g('enemy_list'))) {
  if (!e.swfName || seenEne.has(e.swfName)) continue;
  seenEne.add(e.swfName);
  checkSwf('enemy', e.name, e.name, `enemies/${e.swfName}.swf`, [e.clsName].filter(Boolean));
}
const npcs = new Map();
for (const n of vals(g('npcs'))) npcs.set(n.swfName, n.clsName);
for (const m of readFileSync(mainAs, 'utf8').matchAll(/"swfName":"(npc_\d+)",\s*"clsName":"(Npc_\d+)"/g)) npcs.set(m[1], m[2]);
for (const [swf, cls] of npcs) checkSwf('NPC', swf, swf, `npc/${swf}.swf`, [cls]);
// the Encyclopedia's NPCs: 3.3's (swf/npc/...) and Ninja Sage's cut into gj/ns/npc/...
for (const n of ns('encyclopedia').npcs || []) {
  const rel = String(n.swf || '');
  if (rel.startsWith('swf/')) checkSwf('NPC', n.id, n.name, rel.slice(4), [n.cls].filter(Boolean));
  else {
    const swf = existsSync(join(live, rel)) ? readSwf(join(live, rel)) : { error: 'missing file' };
    const ok = !swf.error && (!n.cls || hasClass(swf, n.cls));
    if (!ok) finding('NPC', n.id, n.name, rel, swf.error || 'no class ' + n.cls);
    count('NPC', ok);
  }
}

// ---------------------------------------------------------------------------- items (icon libraries)
/** library/item_icons/item_icon_<A>-<B>.swf (before 801: item_icon_before_801), class = swfName (Item.getItemIcon) */
function itemIconRel(n) {
  if (n < 801) return 'library/item_icons/item_icon_before_801.swf';
  const b = n % 50 === 0 ? n : (Math.floor(n / 50) + 1) * 50;
  return `library/item_icons/item_icon_${b - 49}-${b}.swf`;
}
for (const [id, it] of items) {
  const n = parseInt(id.replace(/^\D+/, ''), 10);
  checkSwf('item icon', id, it.name, itemIconRel(n), [it.swfName]);
}

// ---------------------------------------------------------------------------- missions and backgrounds
// a mission's battles name their enemies in its own code (getData); most mission files also carry
// an old copy of the data library's enemy list, a body that pushes dozens of them: left out
const missionEnemies = new Map();   // enemy swf name -> missions
for (const [id, m] of missions) {
  if (!m.swfName) continue;
  const swf = checkSwf('mission', id, m.name, `mission/${m.swfName}.swf`);
  if (!swf) continue;
  for (const abcBuf of swf.abc) {
    let bodies;
    try { bodies = pushedStrings(abcBuf); } catch (e) { finding('mission', id, m.name, `mission/${m.swfName}.swf`, 'code not readable: ' + e.message); continue; }
    for (const { pushed, byPos } of bodies) {
      // "ene_45" (file), "Ene_45" (class), "enemy45" (data id, ENEMY_DATA.find) or
      // EnemyData.getByPos(n) (the data library's enemy list, gamedata enemy_list.json)
      // ("enemyN" that is no data id is a timeline name, e.g. the shooting games' "enemy6" targets)
      const enes = [...new Set([...pushed].map((s) => s.match(/^(ene_|Ene_|enemy)(\d+)$/)).filter(Boolean)
        .map((m) => (m[1] === 'enemy' ? enemies.get('enemy' + m[2])?.swfName : 'ene_' + m[2])).filter(Boolean)
        .concat([...byPos].map((n) => enemyList[n]?.swfName ?? 'enemy list #' + n)))];
      if (enes.length > 25) continue;
      for (const e of enes) {
        const list = missionEnemies.get(e) ?? missionEnemies.set(e, []).get(e);
        if (!list.includes(id)) list.push(id);
      }
    }
  }
}
for (const [ene, ids] of missionEnemies) {
  const cls = cap(ene);
  checkSwf('mission enemy', ene, 'in ' + ids.slice(0, 4).join(', ') + (ids.length > 4 ? ' +' + (ids.length - 4) : ''), `enemies/${ene}.swf`, [cls]);
}
const bgs = new Set();
for (const ev of vals(ns('events'))) for (const b of ev.bosses || []) for (const x of String(b.bg || '').split(',')) if (x) bgs.add(x);
for (const x of ns('encyclopedia').background || []) bgs.add(x);
for (const x of bgs) {
  const rel = `gj/ns/bg/${x}.swf`;
  const ok = existsSync(join(live, rel)) && statSync(join(live, rel)).size > 0;
  if (!ok) finding('background', x, '', rel, 'missing file');
  count('background', ok);
}
for (const map of ['9th_map_2018', 'map_1']) checkSwf('village map', map, map, `maps/${map}.swf`);

// ---------------------------------------------------------------------------- reward ids in config and Ninja Sage data
const known = {
  wpn: weapons, back: backs, acsy: accs, hair: hairs, skill: new Map(allSkills.map((s) => [String(s[0]), 1])), item: items, enemy: enemies,
  set: new Map([...setsBoy, ...setsGirl]),
  pet: new Map([...pets.values()].map((p) => ['pet' + p.id, p])),
};
const idRe = /^(wpn|back|acsy|set|hair|skill|pet|item|enemy)(\d+)(?:[_:x]\d+)?$/;
function scanIds(text, where) {
  for (const q of text.matchAll(/'([^'\n]{2,200})'|"([^"\n]{2,200})"/g)) {
    for (const piece of (q[1] ?? q[2]).split(/[|,\s]+/)) {
      const m = piece.match(idRe);
      if (!m) continue;
      const id = m[1] + m[2];
      const table = known[m[1]];
      const ok = m[1] === 'pet' ? table.has(id) : table.has(id);
      count('reward id', ok);
      if (!ok) finding('reward id', id, '', where, 'no such ' + m[1] + ' in the game data');
    }
  }
}
for (const f of readdirSync(cfgDir).filter((f) => f.endsWith('.php'))) scanIds(readFileSync(join(cfgDir, f), 'utf8'), 'server/config/' + f);
for (const f of ['events', 'packages', 'dragon', 'crew', 'blacksmith']) {
  const p = join(data, 'ns', f + '.json');
  if (existsSync(p)) scanIds(readFileSync(p, 'utf8'), 'gamedata/ns/' + f + '.json');
}

// ---------------------------------------------------------------------------- panels and static paths
const panelSrc = readFileSync(panelAs, 'utf8');
const panels = new Set();
for (const f of readdirSync(cfgDir).filter((f) => f.endsWith('.php'))) {
  for (const m of readFileSync(join(cfgDir, f), 'utf8').matchAll(/'side:([A-Za-z0-9_]+)'/g)) panels.add(m[1]);
}
const alias = panelSrc.match(/GJ_PANEL_ALIAS[^=]*=\s*\{([\s\S]*?)\};/);
if (alias) for (const m of alias[1].matchAll(/"([A-Za-z0-9_]+)"\s*:\s*"([A-Za-z0-9_]+)"/g)) panels.add(m[2]);
for (const p of panels) checkSwf('panel', p, p, `panels/${p}.swf`);
const statics = new Set();
for (const m of panelSrc.matchAll(/"((?:gj|swf)\/[A-Za-z0-9_\/.-]+\.(?:swf|png|jpg|mp3))"/g)) statics.add(m[1]);
for (const rel of statics) {
  const ok = existsSync(join(live, rel));
  count('client code path', ok);
  if (!ok) finding('client code path', rel, '', 'tools/client-build/patches/code_library/ninjasaga/Panel.as', 'missing ' + rel);
}

// ---------------------------------------------------------------------------- what no player can meet
// A finding is "explained" (kept in the report, not counted as open) when the entry cannot be met
// in the game:
//   - a placeholder of the data library: no name of its own ("wpn_695", "", "Coming Soon"); the
//     game's lists leave these out (Panel.gjEncyNoEntry)
//   - an entry on the Encyclopedia's HIDDEN list (App\Game\Ui\Panels\Encyclopedia): its file is
//     in no client source and no web archive, nothing gives it, the lists leave it out
//   - an old event's currency no config and no Ninja Sage data names: nothing gives or shows it
//   - an accessory without a part to wear (a bracelet, a charm): it is its icon only
const encyPhp = readFileSync(join(root, 'server', 'app', 'Game', 'Ui', 'Panels', 'Encyclopedia.php'), 'utf8');
const hidden = new Set([...(encyPhp.match(/const HIDDEN = \[([\s\S]*?)\];/)?.[1] ?? '').matchAll(/'([a-z]+\d+)'/g)].map((m) => m[1]));
const named = new Set();   // every id the server config and the Ninja Sage data name
const nameIds = (text) => { for (const m of text.matchAll(/\b(?:wpn|back|acsy|set|hair|skill|pet|item|enemy)\d+\b/g)) named.add(m[0]); };
for (const f of readdirSync(cfgDir).filter((f) => f.endsWith('.php'))) nameIds(readFileSync(join(cfgDir, f), 'utf8'));
for (const f of readdirSync(join(data, 'ns')).filter((f) => f.endsWith('.json'))) nameIds(readFileSync(join(data, 'ns', f), 'utf8'));
const rowOf = (id) => weapons.get(id) ?? backs.get(id) ?? accs.get(id) ?? setsBoy.get(id) ?? setsGirl.get(id) ?? skills.get(id) ?? items.get(id) ?? enemies.get(id);
const placeholder = (name, swf, id) => {
  const n = String(name ?? '').trim().toLowerCase();
  return n === '' || n === String(swf ?? '').toLowerCase() || n === String(id).toLowerCase() || n === 'coming soon' || n === 'coming coon';
};
const usedHidden = new Set();
for (const f of findings) {
  const row = rowOf(String(f.id));
  if (hidden.has(String(f.id))) { f.explained = 'not in the game: no file in any source, left out of the lists (Encyclopedia::HIDDEN)'; usedHidden.add(String(f.id)); }
  else if (['weapon', 'back item', 'costume', 'jutsu', 'jutsu icon', 'enemy', 'item icon'].includes(f.kind) && placeholder(row ? row.name : f.name, row?.swfName, f.id)) f.explained = 'a placeholder of the data library (no name of its own)';
  else if (f.kind === 'item icon' && row?.animation === 'currency' && !named.has(String(f.id))) f.explained = "an old event's currency: nothing gives or shows it";
  else if (f.kind === 'accessory (optional part)') f.explained = 'an accessory without a part to wear: its icon only';
}
for (const id of hidden) if (!usedHidden.has(id)) finding('hidden list', id, rowOf(id)?.name, 'server/app/Game/Ui/Panels/Encyclopedia.php', 'on the HIDDEN list, but its files are all there: take it off the list');
for (const id of hidden) if (named.has(id)) finding('hidden list', id, rowOf(id)?.name, 'server/app/Game/Ui/Panels/Encyclopedia.php', 'on the HIDDEN list, but a config or the Ninja Sage data gives it');

// ---------------------------------------------------------------------------- report
const out = join(root, 'tools', 'assets', 'audit.json');
writeFileSync(out, JSON.stringify({ build: BUILD, counts, findings, missionEnemies: Object.fromEntries(missionEnemies) }, null, 1));
console.log('kind'.padEnd(18), 'checked'.padStart(8), 'ok'.padStart(8));
for (const [k, c] of Object.entries(counts)) console.log(k.padEnd(18), String(c.checked).padStart(8), String(c.ok).padStart(8));
const open = findings.filter((f) => !f.explained);
const group = (list, key) => {
  const by = {};
  for (const f of list) (by[key(f)] ??= []).push(f);
  for (const [k, l] of Object.entries(by).sort((a, b) => b[1].length - a[1].length)) {
    console.log(String(l.length).padStart(6), k, '  e.g.', l.slice(0, 3).map((f) => f.id + (f.file ? ' (' + f.file + ')' : '')).join('; '));
  }
};
console.log('\nopen findings:', open.length);
group(open, (f) => f.kind + ': ' + f.problem.replace(/class .*/, 'class ...'));
console.log('\nexplained (no player can meet them):', findings.length - open.length);
group(findings.filter((f) => f.explained), (f) => f.explained);
console.log('\ndetails:', out);
process.exitCode = open.length ? 1 : 0;
