// Renders Genjutsu's in-game brand pictures into client/gj/brand (served next to the client):
//   logo.png     the Genjutsu logo (transparent), replacing every "Ninja Saga" logo in the game
//   node tools/client-build/brand/render.mjs
// Needs Edge (puppeteer-core from tools/e2e) and internet for the Baloo 2 font.
import { createRequire } from 'node:module';
import { mkdirSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const puppeteer = createRequire(resolve(here, '..', '..', 'e2e', 'package.json'))('puppeteer-core');
const out = resolve(here, '..', '..', '..', 'client', 'gj', 'brand');
mkdirSync(out, { recursive: true });
const EDGE = process.env.EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';

const browser = await puppeteer.launch({ executablePath: EDGE, headless: true, defaultViewport: { width: 760, height: 410, deviceScaleFactor: 1 } });
try {
  const page = await browser.newPage();
  await page.goto(pathToFileURL(join(here, 'logo.html')).href, { waitUntil: 'networkidle0' });
  await page.evaluate(() => document.fonts.ready);
  const el = await page.$('#logo');
  await el.screenshot({ path: join(out, 'logo.png'), omitBackground: true });
  console.log('brand/logo.png');
} finally {
  await browser.close();
}
