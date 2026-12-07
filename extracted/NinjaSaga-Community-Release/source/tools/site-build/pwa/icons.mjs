// Renders the PWA / home-screen icons into server/public/img/app/ from pwa/icon.html.
//   node tools/site-build/pwa/icons.mjs        (needs Edge and tools/e2e's puppeteer-core)
import { createRequire } from 'node:module';
import { mkdirSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const puppeteer = createRequire(resolve(here, '..', '..', 'e2e', 'package.json'))('puppeteer-core');
const out = resolve(here, '..', '..', '..', 'server', 'public', 'img', 'app');
mkdirSync(out, { recursive: true });
const EDGE = process.env.EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const page = pathToFileURL(join(here, 'icon.html')).href;

const icons = [
  ['icon-512.png', 512, false], ['icon-192.png', 192, false], ['apple-touch-icon.png', 180, false],
  ['icon-maskable-512.png', 512, true], ['icon-maskable-192.png', 192, true],
];
const browser = await puppeteer.launch({ executablePath: EDGE, headless: true });
try {
  for (const [name, size, pad] of icons) {
    const p = await browser.newPage();
    await p.setViewport({ width: 512, height: 512, deviceScaleFactor: size / 512 });
    await p.goto(page + (pad ? '?pad=1' : ''), { waitUntil: 'load' });
    await (await p.$('#icon')).screenshot({ path: join(out, name) });
    await p.close();
    console.log('img/app/' + name);
  }
} finally {
  await browser.close();
}
