// Shared by transpile.mjs and pets.mjs.

/** FFDec leaves stack ops (§§push/§§pop) in some catch blocks; they carry no logic. */
export function sanitize(src) {
  return src.split(/\r?\n/).filter((l) => !/§§(push|pop)/.test(l)).join('\n');
}

/** Classes the runtime provides (R.X) instead of porting them. */
export const KNOWN = new Set(['Central', 'Main', 'Battle', 'Mission', 'Out', 'GF', 'NumberUtil', 'Account', 'Toolkit', 'Item', 'HashMap', 'AssetLoader', 'Skill', 'Panel', 'Map', 'SNS', 'Clan', 'StateInventory', 'MovieClip', 'Sprite', 'DisplayObject', 'Event', 'MouseEvent', 'TimerEvent', 'Timer', 'TextField', 'ColorMatrixFilter', 'GlowFilter', 'TweenLite', 'TweenMax', 'Data', 'AppData', 'Sha1Encrypt', 'StaticVariables', 'AchievementData', 'ButtonData', 'InventoryData', 'MissionData', 'ClanData', 'TooltipData', 'CreateFilter', 'Dictionary', 'ByteArray', 'Point', 'Rectangle', 'Matrix', 'BitmapData', 'Bitmap', 'Shape', 'Graphics', 'Sound', 'SoundChannel', 'SoundTransform', 'TextFormat', 'Loader', 'URLRequest', 'Capabilities', 'getDefinitionByName', 'SecureNumber', 'AMFData', 'DailyTaskData', 'SNSData', 'PvPData', 'NPCData', 'registerClassAlias', 'PetData', 'PetBase']);
