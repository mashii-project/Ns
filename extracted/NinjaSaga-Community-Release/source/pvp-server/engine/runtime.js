// Runtime for the ported battle engine (engine/gen): AS3 semantics, the few Flash
// classes it touches, and the game-data tables the client builds in DataParser.
// createEngine() returns a fresh registry R per battle, so class statics
// (BattleProcessor.instance, Battle arrays...) never leak between matches.
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { randomInt } from 'node:crypto';
import * as gen from './gen/index.js';
import * as pets from './gen/pets/index.js';
import * as enemies from './gen/enemies/index.js';

// ---- AS3 Error extras (catch blocks log e.getStackTrace()) ----------------------
if (!Error.prototype.getStackTrace) {
  Object.defineProperty(Error.prototype, 'getStackTrace', {
    value: function getStackTrace() { return String(this.stack || this.message); },
    writable: true, configurable: true,
  });
}

// ninjasaga.StateInventory: per-character on/off states of items (e.g. wpn1596 charges).
function stateInventory() {
  const dict = {};
  return {
    setStateDictionary(charId, item, str) {
      (dict[charId] ??= {})[item] = String(str).split(',').map((x) => parseInt(x, 10));
    },
    getStateDictionary(charId, type, item) {
      const states = dict[charId]?.[item];
      if (!states) return null;
      const o = {};
      states.forEach((v, i) => { o['stateObj' + (i + 1)] = v + 1; });
      return o;
    },
    getStateOnCount(charId, type, item) {
      const states = dict[charId]?.[item];
      return states ? states.filter((v) => v === 1).length : -1;
    },
  };
}

// ---- AS3 Array extras ---------------------------------------------------------
const SORT = { CASEINSENSITIVE: 1, DESCENDING: 2, UNIQUESORT: 4, RETURNINDEXEDARRAY: 8, NUMERIC: 16 };
for (const [k, v] of Object.entries(SORT)) if (!(k in Array)) Object.defineProperty(Array, k, { value: v });
if (!Array.prototype.sortOn) {
  Object.defineProperty(Array.prototype, 'sortOn', {
    value: function sortOn(names, options) {
      const fields = Array.isArray(names) ? names : [names];
      const opts = Array.isArray(options) ? options : fields.map(() => options || 0);
      const cmp = (a, b) => {
        for (let i = 0; i < fields.length; i++) {
          const o = opts[i] || 0;
          let x = a?.[fields[i]], y = b?.[fields[i]];
          let r;
          if (o & SORT.NUMERIC) { x = Number(x); y = Number(y); r = x - y; } else {
            x = String(x); y = String(y);
            if (o & SORT.CASEINSENSITIVE) { x = x.toLowerCase(); y = y.toLowerCase(); }
            r = x < y ? -1 : x > y ? 1 : 0;
          }
          if (o & SORT.DESCENDING) r = -r;
          if (r) return r;
        }
        return 0;
      };
      return this.sort(cmp);
    },
    writable: true, configurable: true,
  });
}

// ---- small Flash/library classes ------------------------------------------------
export class HashMap {
  constructor() { this.m = new Map(); }
  insert(k, v) { this.m.set(String(k), v); return true; }
  find(k) { return this.m.get(String(k)) ?? null; }
  remove(k) { const v = this.m.get(String(k)); this.m.delete(String(k)); return v ?? null; }
  containsKey(k) { return this.m.has(String(k)); }
  contains(v) { return [...this.m.values()].includes(v); }
  toArray() { return [...this.m.values()]; }
  getKeySet() { return [...this.m.keys()]; }
  get size() { return this.m.size; }
  isEmpty() { return this.m.size === 0; }
  clear() { this.m.clear(); }
  dump() { return `HashMap(${this.m.size})`; }
}

class PM_PRNG {
  nextDouble() { return randomInt(0, 2 ** 31 - 1) / (2 ** 31 - 1); }
  nextDoubleRange(a, b) { return a + (b - a) * this.nextDouble(); }
  nextInt() { return randomInt(1, 2 ** 31 - 1); }
  nextIntRange(a, b) { a -= 0.4999; b += 0.4999; return Math.round(a + (b - a) * this.nextDouble()); }
}

/** Display classes: every method is a no-op; properties are plain fields. */
const nativeCache = new Map();
function nativeClass(name) {
  if (nativeCache.has(name)) return nativeCache.get(name);
  const C = class {
    constructor() {
      return new Proxy(this, {
        get(t, p, r) {
          if (p in t) return Reflect.get(t, p, r);
          if (typeof p === 'symbol') return undefined;
          return NOOP;
        },
      });
    }
  };
  Object.defineProperty(C, 'name', { value: name });
  nativeCache.set(name, C);
  return C;
}
const NOOP = Object.assign(() => undefined, {});

// ---- game data (same tables as DataParser.parseSystemData) ------------------------
let dataCache = null;
function loadData(dir) {
  if (dataCache) return dataCache;
  // 3.3 data plus the items ported from Ninja Sage (gamedata/ns, tools/ninjasage/port_items.py)
  const j = (f) => {
    const base = JSON.parse(readFileSync(join(dir, f + '.json'), 'utf8'));
    const ported = join(dir, 'ns', f + '.json');
    if (existsSync(ported)) for (const [k, v] of Object.entries(JSON.parse(readFileSync(ported, 'utf8')))) base[k] ??= v;
    return base;
  };
  dataCache = {
    skills: j('skills'), weapons: j('weapons'), backItems: j('back_items'), accessories: j('accessories'),
    items: j('items'), gearSets: j('gear_sets'), bodySetsBoy: j('body_sets_boy'), bodySetsGirl: j('body_sets_girl'),
    bloodlines: j('bloodlines'), bloodlineSkills: j('bloodline_skills'), senjutsu: j('senjutsu'), senjutsuSkills: j('senjutsu_skills'),
    pets: j('pets'), enemies: j('enemies'), hairs: j('hairs'),
  };
  return dataCache;
}

const toMap = (obj) => { const m = new HashMap(); for (const k of Object.keys(obj)) m.insert(k, obj[k]); return m; };

/**
 * A fresh engine: R with every ported class, Central/Main/Battle shims and data.
 * opts.dataDir: server/storage/app/gamedata
 */
export function createEngine({ dataDir, log = () => {} } = {}) {
  const data = loadData(dataDir);
  const R = {};
  R.$int = (v) => { v = Number(v); return Number.isFinite(v) ? v | 0 : 0; };
  R.$uint = (v) => { v = Number(v); return Number.isFinite(v) ? v >>> 0 : 0; };
  R.$num = (v) => (v === null ? 0 : v === undefined ? NaN : typeof v === 'number' ? v : Number(v));
  R.$bool = (v) => !!v;
  R.$str = (v) => (v === null || v === undefined ? null : String(v));
  R.$cast = (v) => v;
  R.$intT = { MAX_VALUE: 2147483647, MIN_VALUE: -2147483648 };
  R.$uintT = { MAX_VALUE: 4294967295, MIN_VALUE: 0 };
  R.$is = (v, T) => {
    if (v === null || v === undefined) return false;
    if (T === Object) return true;
    if (T === Array) return Array.isArray(v);
    if (T === String) return typeof v === 'string';
    if (T === Number) return typeof v === 'number';
    if (T === Boolean) return typeof v === 'boolean';
    if (T === R.$intT) return Number.isInteger(v);
    if (T === R.$uintT) return Number.isInteger(v) && v >= 0;
    return typeof T === 'function' && v instanceof T;
  };
  R.$each = (v) => (v == null ? [] : Array.isArray(v) ? v : v instanceof HashMap ? v.toArray() : Object.values(v));
  R.native = (name) => nativeClass(name);
  R.trace = () => {};
  R.getTimer = () => Math.round(performance.now());
  R.getQualifiedClassName = (o) => o?.constructor?.name ?? 'Object';
  R.setTimeout = () => 0;
  R.clearTimeout = () => {};
  R.registerClassAlias = () => {};
  R.$g = new Proxy({}, { get: (t, p) => { log(`unresolved global ${String(p)}`); return undefined; } });
  R.HashMap = HashMap;
  R.PM_PRNG = PM_PRNG;
  R.LinkedQueue = class { enqueue() {} dequeue() {} get size() { return 0; } clear() {} };
  R.PetDataLang = class { PetDataLang_Process() {} };   // display names only
  for (const n of ['MovieClip', 'Sprite', 'DisplayObject', 'TextField', 'Timer', 'Shape', 'Bitmap', 'BitmapData', 'Loader',
    'ColorMatrixFilter', 'GlowFilter', 'TextFormat', 'Sound', 'SoundChannel', 'SoundTransform', 'Point', 'Rectangle', 'Matrix',
    'Graphics', 'URLRequest', 'ByteArray', 'Dictionary', 'AssetLoader', 'FBUser', 'Class']) R[n] = nativeClass(n);
  R.Event = { ENTER_FRAME: 'enterFrame', COMPLETE: 'complete' };
  R.MouseEvent = { CLICK: 'click', MOUSE_OVER: 'mouseOver', MOUSE_OUT: 'mouseOut' };
  R.TimerEvent = { TIMER: 'timer', TIMER_COMPLETE: 'timerComplete' };
  R.Capabilities = { version: 'WIN 32,0,0,0', playerType: 'PlugIn', os: 'Windows' };
  R.TweenLite = { to: () => null, from: () => null, killTweensOf: () => {} };
  R.TweenMax = R.TweenLite;
  R.CreateFilter = { getGlowFilter: () => null, getSaturationFilter: () => null, getBrightnessFilter: () => null };
  R.TooltipData = new Proxy({}, { get: () => () => '' });

  // classes
  for (const m of gen.modules) m.define(R);
  for (const m of pets.modules) m.define(R);
  for (const m of enemies.modules) m.define(R);
  R.Out = { debug() {}, error(...a) { log('engine error: ' + a.map(String).join(' ')); }, data() {}, info() {}, warn() {} };
  for (const m of gen.modules) m.init(R);
  for (const m of pets.modules) m.init(R);
  for (const m of enemies.modules) m.init(R);
  R.Out = { debug() {}, error(...a) { log('engine error: ' + a.map(String).join(' ')); }, data() {}, info() {}, warn() {} };
  // debug text only; walking battle objects recurses through cycles
  R.GF.printObject = () => '';
  // numbers floating over a character's head: display only (no character clip on the server)
  R.CharacterDisplay.prototype.showOverheadNumber = function showOverheadNumber() {};

  // Main / Central.main: a dynamic object (the client sets many fields on Main).
  const lang = new Proxy({}, { get: (t, p) => (p === 'get' || p === 'titleTxt' || p === 'btnTxt' || p === 'petDataTxt' || p === 'skillDataTxt' ? () => '' : undefined) });
  const main = {
    langLib: lang,
    SKILL_DATA: data.skills,
    SKILL_DATA_ARR: Object.values(data.skills),
    BLOODLINE_DATA: data.bloodlines,
    BLOODLINE_SKILL_DATA: data.bloodlineSkills,
    BLOODLINE_SKILL_DATA_ARR: Object.values(data.bloodlineSkills),
    SENJUTSU_DATA: data.senjutsu,
    SENJUTSU_SKILL_DATA: data.senjutsuSkills,
    SENJUTSU_SKILL_DATA_ARR: Object.values(data.senjutsuSkills),
    BODY_SET_BOY: data.bodySetsBoy,
    BODY_SET_GIRL: data.bodySetsGirl,
    WEAPON_DATA: toMap(data.weapons),
    BACK_ITEM_DATA: toMap(data.backItems),
    ACCESSORY_DATA: toMap(data.accessories),
    GEAR_SET_DATA: toMap(data.gearSets),
    ENEMY_DATA: toMap(data.enemies),
    PET_DATA: toMap(data.pets),
    HAIR_DATA: toMap(data.hairs),
    ITEM_DATA: toMap(Object.fromEntries(Object.entries(data.items).filter(([, v]) => !['material', 'essence', 'currency'].includes(v.animation)))),
    MATERIAL_DATA: toMap(Object.fromEntries(Object.entries(data.items).filter(([, v]) => v.animation === 'material'))),
    ESSENCE_DATA: toMap(Object.fromEntries(Object.entries(data.items).filter(([, v]) => v.animation === 'essence'))),
    CURRENCY_DATA: toMap(Object.fromEntries(Object.entries(data.items).filter(([, v]) => v.animation === 'currency'))),
    battleRuleArr: [],
    battleround: 0,
    battleFlowLog: { battles: [] },
    battleFlowLogver: '',
    battleFlowLogenemy: [],
    startBattleId: '',
    stateInventory: stateInventory(),
    get formula() { return R.Formula; },    // Main.formula is the Formula class
    petExtraDmg: false,
    petExtraDmgAmount: 0,
    battleModeSpecial: false,
    tutorialMsnStep: 0,
    serverTime: Math.floor(Date.now() / 1000),
    activeNpc: null,
    coreData: { PET_MAX_DAMAGE_BONUS: 99, PET_MAX_DAMAGE_PER_LEVEL: 1e9, PET_DAMAGE_ERROR: '', ADMIN_CHARACTERS: [] },
    Features: new Proxy({}, { get: () => true }),
    achievement: { updateBattleStat() {}, updateCharStat() {}, checkSpecialAchievement() {} },
    achievementData: new Proxy({}, { get: (t, p) => String(p) }),
    tracking: new Proxy({}, { get: () => () => {} }),
    mainChar: null,
    getMainChar() { return this.mainChar; },
    getPartyNpc() { return null; },
    getHash: () => 'srv',              // DataParser checks hashes of raw data; the server trusts its own data
    getArrayHash: () => '',
    updateSequence: () => '',
    showInfo() {}, onError(...a) { log('engine onError ' + a.join(' ')); }, updateMenu() {}, showAmfLoading() {}, hideAmfLoading() {},
    checkGameStatus: () => 'battle',
    validateAmfResponse: () => true,
    amfClient: { service() {} },
    saveLog() {}, submitData() {}, submitLogDump() {},
    getLib: () => new (nativeClass('MovieClip'))(),
    loadSwf(list, cb) { if (cb) cb({}); },
  };
  R.Main = main;
  const mission = { curMissionID: null, isSpecialActionOfEnemy: false, onMission: () => null, updateDailyTask() {}, getCurrentMap: () => null };
  R.Mission = mission;
  R.Account = { getAccountSessionKey: () => '', getAccountType: () => 1, FREE: 1, PREMIUM: 2, getAccountBalance: () => 0 };
  R.Skill = { hasSkill: () => true, getSkill: () => null, setSkill() {}, hasClassSkill: () => true, getClassSkill: () => null, setClassSkill() {}, getSenjutsu: () => null, getBloodline: () => null };
  R.Item = { getItem: () => null, setItem() {}, hasItem: () => true };
  R.Toolkit = { getIDBySubData: () => null };
  R.SNS = { publishFeed() {} };
  R.Central = { main, mission, skill: R.Skill, client: { getInstance: () => ({ updateCharacterAgility() {}, sendData() {} }) } };
  return R;
}
