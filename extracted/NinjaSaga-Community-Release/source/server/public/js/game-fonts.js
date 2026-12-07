// Device fonts for the Flash client (Ruffle draws device text with the browser's fonts).
//
// The SWFs ask for fonts by the names Flash looked up on Windows: families (Verdana,
// Arial, Tahoma...) but also face names ("Verdana Bold", "Arial Bold") and Chinese /
// Japanese names. Face names are not CSS families, so they get @font-face aliases that
// point at the real face; families missing on this device (phones, Linux, Mac) get the
// closest metric match instead, so text keeps its place. The list comes from
// tools/client-build/list-fonts.mjs.
window.GenjutsuFonts = (() => {
  const sans = ['Liberation Sans', 'Arimo', 'Helvetica Neue', 'Helvetica', 'Roboto', 'Noto Sans', 'DejaVu Sans'];
  const wide = ['DejaVu Sans', 'Bitstream Vera Sans', 'Verdana', 'Roboto', 'Noto Sans', 'Helvetica'];
  const serif = ['Liberation Serif', 'Tinos', 'Times', 'Noto Serif', 'DejaVu Serif'];
  const mono = ['Consolas', 'Menlo', 'DejaVu Sans Mono', 'Liberation Mono', 'Courier New'];
  const cjk = ['Microsoft YaHei', 'PingFang SC', 'Noto Sans CJK SC', 'Noto Sans SC', 'SimHei', 'Hiragino Sans GB'];
  const jp = ['MS PGothic', 'Meiryo', 'Hiragino Kaku Gothic Pro', 'Noto Sans CJK JP', 'Noto Sans JP'];

  // family -> fallback families when it is not installed
  const families = {
    Verdana: wide, Arial: sans, Tahoma: ['DejaVu Sans Condensed', 'Segoe UI', ...sans], 'Times New Roman': serif,
    Consolas: mono, 'Trebuchet MS': ['Fira Sans', ...sans], 'Arial Black': ['Arial Black', 'Arial Bold', ...sans],
    'Microsoft YaHei': cjk, SimSun: ['SimSun', 'Songti SC', 'Noto Serif CJK SC', ...cjk], SimHei: cjk,
    PMingLiU: ['PMingLiU', 'MingLiU', 'PingFang TC', 'Noto Sans CJK TC', ...cjk], 'MS PGothic': jp,
  };
  // name the SWF uses -> [family, weight, style]
  const aliases = {
    'Verdana Bold': ['Verdana', 'bold', 'normal'], 'Verdana Italic': ['Verdana', 'normal', 'italic'],
    'Verdana Bold Italic': ['Verdana', 'bold', 'italic'], 'Arial Bold': ['Arial', 'bold', 'normal'],
    '微软雅黑': ['Microsoft YaHei', 'normal', 'normal'], '微软雅黑 Bold': ['Microsoft YaHei', 'bold', 'normal'],
    'ＭＳ Ｐゴシック': ['MS PGothic', 'normal', 'normal'],
  };
  // Names here are the same fonts under another name (face names, Chinese/Japanese names).
  // Fonts players did not have in Flash either ("Arnold 2.1", "Cooper Std Black") are left
  // alone: they fall back the way Flash did.

  const probe = document.createElement('canvas').getContext('2d');
  const width = (font) => { probe.font = font; return probe.measureText('mmmmmmwwwwlliiI 0123456789').width; };
  /** True when the browser has the family (it measures differently from both generic fallbacks). */
  const installed = (family) => ['monospace', 'serif'].some((g) => width(`32px "${family}", ${g}`) !== width(`32px ${g}`));

  /** Local face names a family is known by, for a weight/style. */
  const faceNames = (family, bold, italic) => {
    const ps = family.replace(/\s+/g, '');
    if (!bold && !italic) return [family, ps, ps + '-Regular', family + ' Regular', ps + 'MT'];
    const word = bold && italic ? 'Bold Italic' : bold ? 'Bold' : 'Italic';
    const psWord = bold && italic ? 'BoldItalic' : bold ? 'Bold' : 'Italic';
    const obl = bold && italic ? 'Bold Oblique' : bold ? 'Bold' : 'Oblique';
    return [`${family} ${word}`, `${ps}-${psWord}`, `${ps}-${psWord}MT`, `${family} ${obl}`];
  };
  const src = (list, bold, italic) => list.flatMap((f) => faceNames(f, bold, italic)).map((n) => `local("${n}")`).join(', ');
  const chain = (family) => (installed(family) ? [family] : []).concat(families[family] || sans);

  let css = '';
  const loads = [];
  const face = (name, list, bold, italic, declaredStyle, weights = '1 1000') => {
    css += `@font-face{font-family:"${name}";src:${src(list, bold, italic)};font-weight:${weights};font-style:${declaredStyle};}\n`;
    loads.push(`${declaredStyle} ${bold ? 700 : 400} 16px "${name}"`);
  };
  for (const [family] of Object.entries(families)) {
    if (installed(family)) continue;              // the real font is here: Flash used it too
    for (const [bold, italic] of [[false, false], [true, false], [false, true], [true, true]]) {
      face(family, families[family], bold, italic, italic ? 'italic' : 'normal', bold ? '600 1000' : '1 599');
    }
  }
  for (const [name, [family, weight, style]] of Object.entries(aliases)) {
    const bold = weight === 'bold', italic = style === 'italic';
    face(name, chain(family), bold, italic, 'normal');
    face(name, chain(family), bold, italic, 'italic');
  }
  const el = document.createElement('style');
  el.textContent = css;
  document.head.appendChild(el);

  /** Resolves once the faces are loaded (or after a short wait). */
  return {
    ready: () => Promise.race([
      Promise.all(loads.map((f) => document.fonts.load(f).catch(() => null))),
      new Promise((r) => setTimeout(r, 1500)),
    ]),
  };
})();
