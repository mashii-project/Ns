// Extracts the game data that ships inside the client (data_library_en.swf) into
// JSON files the server reads. The client trusts this data for prices, levels and
// rewards it shows, so the server must use exactly the same numbers.
//
//   node extract.mjs [--swf <data_library_en.swf>] [--out <dir>]
//
// The SWF is decompiled with FFDec into a temp folder; the ActionScript object
// literals are then read with a small literal-only parser (no code is evaluated).
import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const args = {
  swf: join(root, 'client', 'source', '3.3.00810', 'swf', 'language', 'data_library_en.swf'),
  lang: join(root, 'client', 'source', '3.3.00810', 'swf', 'language', 'en.swf'),
  library: join(root, 'client', 'source', '3.3.00810', 'swf', 'library', 'code_library.swf'),
  out: join(root, 'server', 'storage', 'app', 'gamedata'),
  ffdec: process.env.FFDEC || 'C:/Program Files (x86)/FFDec/ffdec-cli.exe',
};
for (let i = 2; i < process.argv.length; i += 2) {
  const k = process.argv[i].replace(/^--/, '');
  if (!(k in args)) throw new Error(`Unknown option --${k}`);
  args[k] = resolve(process.argv[i + 1]);
}

// ---------------------------------------------------------------------------
// Literal parser: objects, arrays, strings, numbers, true/false/null/undefined/NaN.
// Anything else (identifiers, calls) is an error, so nothing is ever executed.
function parseLiteral(src, start = 0) {
  let i = start;
  const ws = () => {
    for (;;) {
      while (i < src.length && /\s/.test(src[i])) i++;
      if (src.startsWith('//', i)) { while (i < src.length && src[i] !== '\n') i++; continue; }
      if (src.startsWith('/*', i)) { i = src.indexOf('*/', i + 2) + 2; continue; }
      return;
    }
  };
  const fail = (msg) => { throw new Error(`${msg} at ${i}: ${JSON.stringify(src.slice(i, i + 60))}`); };
  function str() {
    const q = src[i++];
    let out = '';
    while (i < src.length && src[i] !== q) {
      if (src[i] === '\\') {
        const c = src[i + 1];
        const map = { n: '\n', r: '\r', t: '\t', b: '\b', f: '\f', v: '\v', '0': '\0' };
        if (c === 'u') { out += String.fromCharCode(parseInt(src.substr(i + 2, 4), 16)); i += 6; continue; }
        if (c === 'x') { out += String.fromCharCode(parseInt(src.substr(i + 2, 2), 16)); i += 4; continue; }
        out += c in map ? map[c] : c;
        i += 2;
        continue;
      }
      out += src[i++];
    }
    if (src[i] !== q) fail('unterminated string');
    i++;
    return out;
  }
  function value() {
    ws();
    const c = src[i];
    if (c === '{') {
      i++;
      const obj = {};
      ws();
      if (src[i] === '}') { i++; return obj; }
      for (;;) {
        ws();
        let key;
        if (src[i] === '"' || src[i] === "'") key = str();
        else {
          const m = /^[A-Za-z0-9_$]+/.exec(src.slice(i, i + 200));
          if (!m) fail('bad key');
          key = m[0];
          i += key.length;
        }
        ws();
        if (src[i] !== ':') fail('expected :');
        i++;
        obj[key] = value();
        ws();
        if (src[i] === ',') { i++; ws(); if (src[i] === '}') { i++; return obj; } continue; }
        if (src[i] === '}') { i++; return obj; }
        fail('expected , or }');
      }
    }
    if (c === '[') {
      i++;
      const arr = [];
      ws();
      if (src[i] === ']') { i++; return arr; }
      for (;;) {
        arr.push(value());
        ws();
        if (src[i] === ',') { i++; ws(); if (src[i] === ']') { i++; return arr; } continue; }
        if (src[i] === ']') { i++; return arr; }
        fail('expected , or ]');
      }
    }
    if (c === '"' || c === "'") return str();
    const m = /^(-?(?:0x[0-9a-fA-F]+|\d+\.?\d*(?:[eE][+-]?\d+)?|\.\d+)|true|false|null|undefined|NaN|-?Infinity)/.exec(src.slice(i, i + 64));
    if (!m) fail('unexpected token');
    i += m[0].length;
    switch (m[0]) {
      case 'true': return true;
      case 'false': return false;
      case 'null': case 'undefined': return null;
      case 'NaN': return null;
      default: return Number(m[0]);
    }
  }
  const v = value();
  return { value: v, end: i };
}

// `public static const NAME:Type = <literal>;` -> { NAME: value }
function staticConsts(src) {
  const out = {};
  const re = /public static const ([A-Z_0-9]+):[A-Za-z*]+ = /g;
  let m;
  while ((m = re.exec(src))) {
    const at = m.index + m[0].length;
    if (!'{["\'-0123456789'.includes(src[at])) continue;
    const { value, end } = parseLiteral(src, at);
    out[m[1]] = value;
    re.lastIndex = end;
  }
  return out;
}

// Repeated `<target> = <literal>;` or `<target>(<literal>);` statements.
function collect(src, pattern) {
  const items = [];
  const re = new RegExp(pattern, 'g');
  let m;
  while ((m = re.exec(src))) {
    const { value, end } = parseLiteral(src, m.index + m[0].length);
    items.push({ key: m[1], value });
    re.lastIndex = end;
  }
  return items;
}

// ---------------------------------------------------------------------------
function decompile(swf, classes = null) {
  const dir = mkdtempSync(join(tmpdir(), 'gj-gamedata-'));
  const select = classes ? ['-selectclass', classes.join(',')] : [];
  const r = spawnSync(args.ffdec, [...select, '-export', 'script', dir, swf], { encoding: 'utf8' });
  if (r.status !== 0) throw new Error(`FFDec failed for ${swf}: ${r.stderr || r.stdout}`);
  return dir;
}

const read = (dir, rel) => readFileSync(join(dir, 'scripts', rel), 'utf8');
const save = (name, data) => {
  writeFileSync(join(args.out, `${name}.json`), JSON.stringify(data));
  const n = Array.isArray(data) ? data.length : Object.keys(data).length;
  console.log(`  ${name}.json  (${n})`);
};

if (!existsSync(args.swf)) throw new Error(`Missing ${args.swf}`);
mkdirSync(args.out, { recursive: true });
console.log(`Decompiling ${args.swf}`);
const dir = decompile(args.swf);
try {
  const system = staticConsts(read(dir, 'ninjasaga/language/SystemDataEN.as'));
  const files = {
    WEAPON: 'weapons', SKILL: 'skills', BODY_SET_BOY: 'body_sets_boy', BODY_SET_GIRL: 'body_sets_girl',
    ITEM: 'items', BACK_ITEM: 'back_items', ACCESSORY: 'accessories', HAIR: 'hairs',
    BLOODLINE: 'bloodlines', BLOODLINE_SKILL: 'bloodline_skills', SENJUTSU: 'senjutsu',
    SENJUTSU_SKILL: 'senjutsu_skills', ENEMY: 'enemies', WALLFEED: 'wallfeed', PET: 'pets', GEAR_SET: 'gear_sets',
  };
  for (const [k, name] of Object.entries(files)) {
    if (!(k in system)) throw new Error(`SystemDataEN.${k} not found`);
    save(name, system[k]);
  }

  const missions = {};
  for (const { key, value } of collect(read(dir, 'ninjasaga/data/MissionDetail.as'), String.raw`MISSION_DATA\["([^"]+)"\] = `)) missions[key] = value;
  save('missions', missions);

  save('enemy_list', collect(read(dir, 'ninjasaga/data/EnemyData.as'), String.raw`this\.enemyArr\.push\(()`).map((x) => x.value));
  save('achievements', staticConsts(read(dir, 'ninjasaga/language/AchievementDataEN.as')).ACHIEVEMENT_DATA);

  // Free hair styles per gender: all (barber) and the ones offered at character creation.
  const hair = read(dir, 'ninjasaga/data/HairData.as');
  const hairLists = { all: [[], []], create: [[], []] };
  for (const m of hair.matchAll(/hair(Create)?DataArr\[(\d)\]\.push\("([^"]+)"\)/g)) {
    hairLists[m[1] ? 'create' : 'all'][Number(m[2])].push(m[3]);
  }
  save('hair_lists', hairLists);
} finally {
  rmSync(dir, { recursive: true, force: true });
}

// Data that lives in the code library instead of the data library.
console.log(`Decompiling ${args.library} (data classes)`);
const lib = decompile(args.library, ['ninjasaga.data.NPCData']);
try {
  const npcs = {};
  for (const { key, value } of collect(read(lib, 'ninjasaga/data/NPCData.as'), String.raw`_npcData\[(\d+)\] = `)) npcs[key] = value;
  save('npcs', npcs);
} finally {
  rmSync(lib, { recursive: true, force: true });
}
console.log('Done.');
