// The year on Christmas's New Year Gift (Ninja Sage drew "2025" into ChristmasMenu, shape 388):
// the same light-blue script figures for the years to come -> client/gj/ns/newyear/<year>.png,
// which the client puts in its place (Panel.gjNsSeasonNewYearB, data new_year.year).
//   node tools/news-art/years.mjs [from] [to]        (default 2026..2040)
// Needs Edge (puppeteer-core from tools/e2e) and internet for the Lobster font.
import { createRequire } from 'node:module';
import { spawnSync } from 'node:child_process';
import { mkdirSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const puppeteer = createRequire(join(root, 'tools', 'e2e', 'package.json'))('puppeteer-core');
const EDGE = process.env.EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const out = join(root, 'client', 'gj', 'ns', 'newyear');
const from = Number(process.argv[2] || 2026);
const to = Number(process.argv[3] || 2040);
mkdirSync(out, { recursive: true });

const html = `<!doctype html><html><head>
<link href="https://fonts.googleapis.com/css2?family=Lobster&display=block" rel="stylesheet">
<style>
  html, body { margin: 0; background: transparent; }
  #y { display: inline-block; padding: 6px 18px 14px; font: 260px/1 'Lobster', cursive; letter-spacing: 6px;
       background: repeating-linear-gradient(100deg, #6fd3e6 0, #c6f6fc 60px, #8fe0ee 120px, #5fcbe2 170px);
       -webkit-background-clip: text; background-clip: text; color: transparent; }
</style></head><body><span id="y">2025</span></body></html>`;

const browser = await puppeteer.launch({ executablePath: EDGE, headless: true });
try {
  const page = await browser.newPage();
  await page.setViewport({ width: 1200, height: 400, deviceScaleFactor: 1 });
  await page.setContent(html, { waitUntil: 'networkidle0' });
  await page.evaluate(() => document.fonts.ready);
  for (let y = from; y <= to; y++) {
    await page.evaluate((t) => { document.getElementById('y').textContent = String(t); }, y);
    const el = await page.$('#y');
    await el.screenshot({ path: join(out, `${y}.png`), omitBackground: true });
    console.log('year', y);
  }
} finally {
  await browser.close();
}
// cut to the figures, so they fill the place of Ninja Sage's as tightly
spawnSync('python', ['-c', `import sys, os
from PIL import Image
d = sys.argv[1]
for f in os.listdir(d):
    p = os.path.join(d, f)
    im = Image.open(p)
    im.crop(im.getbbox()).save(p, optimize=True)`, out], { stdio: 'inherit' });
