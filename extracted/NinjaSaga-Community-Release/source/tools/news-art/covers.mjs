// Renders the news covers and Event Menu banners from covers.json and the art of art.py:
//   server/public/img/news/<key>.jpg   1200 x 630, the website news (NewsPost::imageUrl)
//   client/gj/ns/banners/<key>.jpg     1178 x 790, the Event Menu seasonal picture (entries with "banner")
//   client/gj/ns/menus/<key>.jpg       1920 x 1080 season menu picture, and <key>_bg.jpg its scene alone ("menu")
//   server/public/img/news/index.json  the keys of both, for the server
//   node tools/news-art/covers.mjs [key ...]
// Needs Edge (puppeteer-core from tools/e2e) and internet for the Baloo 2 font.
import { createRequire } from 'node:module';
import { copyFileSync, existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const puppeteer = createRequire(join(root, 'tools', 'e2e', 'package.json'))('puppeteer-core');
const EDGE = process.env.EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const covers = JSON.parse(readFileSync(join(here, 'covers.json'), 'utf8'));
const only = process.argv.slice(2);
const outCover = join(root, 'server', 'public', 'img', 'news');
const outBanner = join(root, 'client', 'gj', 'ns', 'banners');
const outMenu = join(root, 'client', 'gj', 'ns', 'menus');
mkdirSync(outCover, { recursive: true });
mkdirSync(outBanner, { recursive: true });
mkdirSync(outMenu, { recursive: true });
copyFileSync(join(root, 'client', 'gj', 'brand', 'logo.png'), join(here, 'logo.png'));

const browser = await puppeteer.launch({ executablePath: EDGE, headless: true });
try {
  const page = await browser.newPage();
  await page.goto(pathToFileURL(join(here, 'template.html')).href, { waitUntil: 'networkidle0' });
  for (const [key, spec] of Object.entries(covers)) {
    if (key.startsWith('_') || (only.length && !only.includes(key))) continue;
    const jobs = [['cover', 1200, 630, join(outCover, key + '.jpg')]];
    if (spec.banner) jobs.push(['banner', 1178, 790, join(outBanner, key + '.jpg')]);
    // season events without a Ninja Sage menu of their own: the background of the one they borrow
    if (spec.menu) jobs.push(['menu', 1920, 1080, join(outMenu, key.replace(/^gj\./, '') + '.jpg')]);
    // ... and its scene alone, behind the bosses of the battle pages
    if (spec.menu) jobs.push(['scene', 1280, 720, join(outMenu, key.replace(/^gj\./, '') + '_bg.jpg')]);
    for (const [mode, W, H, file] of jobs) {
      await page.setViewport({ width: W, height: H, deviceScaleFactor: 1 });
      await page.evaluate((s, m, w, h) => window.draw(s, m, w, h), spec, mode, W, H);
      const el = await page.$('#stage');
      await el.screenshot({ path: file, type: 'jpeg', quality: 86 });
      console.log(mode, key);
    }
  }
} finally {
  await browser.close();
}

// what exists, for the server (App\Support\NewsArt)
const keys = Object.keys(covers).filter((k) => !k.startsWith('_'));
writeFileSync(join(outCover, 'index.json'), JSON.stringify({
  v: Date.now().toString(36), // cache buster for the picture URLs
  covers: keys.filter((k) => existsSync(join(outCover, k + '.jpg'))),
  banners: keys.filter((k) => covers[k].banner && existsSync(join(outBanner, k + '.jpg'))),
}, null, 1) + '\n');
