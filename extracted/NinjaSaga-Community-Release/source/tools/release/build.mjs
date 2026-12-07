// Builds the release package: what goes on the server, and nothing else (no sources, tools, tests,
// .env or development data). Default output: Desktop/Compiled Genjutsu, for https://genjutsu.cc.
//
//   node build.mjs
//   node build.mjs --base http://127.0.0.1:8091 --out <folder>   (a test package for this computer)
//   --apps 1.0.0      the version of the Windows launcher and Android app it builds
//   --client keep     reuse the game client already in the package (a quicker rebuild of the rest)
//
// The folders sit side by side on the server (/var/www/genjutsu), as the server expects them:
//   server/        website and game server (Laravel, vendor without dev packages, game data,
//                  the apps' release key in storage/app/private)
//   client/build/  the protected game client for --base (cdn/) and its seal key (seal.json, never served)
//   ruffle/        the Flash player for browsers
//   pvp-server/    Arena and chat server (Node)
//   socket-proxy/  the browsers' socket tunnel to the Arena server (Node)
//   deploy/        nginx, systemd and cron files, INSTALL.md
//   apps/          the Windows launcher and the Android app (Site Settings > Downloads)
import { spawnSync } from 'node:child_process';
import { copyFileSync, cpSync, existsSync, mkdirSync, readdirSync, readFileSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { basename, dirname, join, relative, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const args = { base: 'https://genjutsu.cc', out: join(homedir(), 'Desktop', 'Compiled Genjutsu'), apps: '1.0.0', client: 'build' };
for (let i = 2; i < process.argv.length; i += 2) {
  const k = process.argv[i].replace(/^--/, '');
  if (!(k in args)) throw new Error(`Unknown option --${k}`);
  args[k] = process.argv[i + 1];
}
const base = args.base.replace(/\/+$/, '');
const local = new URL(base).protocol === 'http:';
const out = resolve(args.out);
const MARK = 'PACKAGE.txt';
const started = Date.now();
const step = (s) => console.log(`\n== ${s} (${Math.round((Date.now() - started) / 1000)} s)`);

// --- tools ---------------------------------------------------------------------------------
const newest = (dir, re) => (existsSync(dir) ? readdirSync(dir).filter((d) => re.test(d)).sort((a, b) => a.localeCompare(b, undefined, { numeric: true })).pop() : null);
const laragonPhp = newest('C:/laragon/bin/php', /^php-\d/);
const php = process.env.PHP || (laragonPhp ? join('C:/laragon/bin/php', laragonPhp, 'php.exe') : 'php');
const composer = process.env.COMPOSER_PHAR || 'C:/laragon/bin/composer/composer.phar';

function run(cmd, list, opts = {}) {
  const r = spawnSync(cmd, list, { encoding: 'utf8', cwd: opts.cwd, shell: opts.shell || false, stdio: opts.show ? 'inherit' : 'pipe', maxBuffer: 1 << 28 });
  if (r.status !== 0) throw new Error(`${basename(cmd)} ${list.join(' ')} failed (${r.status}):\n${r.stdout || ''}${r.stderr || ''}${r.error || ''}`);
  return r.stdout || '';
}

// --- the output folder: never wipe anything that is not a package of ours -------------------
if (out === root || out.startsWith(root + sep) || root.startsWith(out + sep)) throw new Error('--out must be outside the source folder');
if (existsSync(out) && readdirSync(out).length > 0 && !existsSync(join(out, MARK))) throw new Error(`${out} exists and is not a Genjutsu package: pick an empty folder`);
mkdirSync(out, { recursive: true });
// The game client's seal key stays from package to package (client-build reuses client/build/seal.json
// for the same host). A new key would stop every game open on the live site from opening the files of
// an update until the player reloads. Put the live server's seal.json here to build an update for it.
const sealPath = join(out, 'client', 'build', 'seal.json');
const keptSeal = existsSync(sealPath) ? readFileSync(sealPath) : null;
for (const e of readdirSync(out)) {
  if (e === 'client' && args.client === 'keep') continue;
  rmSync(join(out, e), { recursive: true, force: true });
}
writeFileSync(join(out, MARK), 'Genjutsu release package: being built (an unfinished build if this line stays).\n');
const releaseKey = join(root, 'server', 'storage', 'app', 'private', 'client-release.pem');
if (!existsSync(releaseKey)) throw new Error('No release key: run "php artisan client:key" in server/ first.');

// --- server --------------------------------------------------------------------------------
step('server');
const serverSrc = join(root, 'server');
const serverOut = join(out, 'server');
const dropTop = new Set(['tests', 'node_modules', 'vendor', 'storage', 'phpunit.xml', '.phpunit.result.cache', '.phpunit.cache',
  'vite.config.js', 'package.json', 'package-lock.json', '.editorconfig', '.gitattributes', '.gitignore', 'README.md']);
cpSync(serverSrc, serverOut, {
  recursive: true,
  filter: (src) => {
    const rel = relative(serverSrc, src).split(sep).join('/');
    if (rel === '') return true;
    const top = rel.split('/')[0];
    if (dropTop.has(top)) return false;
    if (/^\.env(\.|$)/.test(top) && top !== '.env.example') return false;           // never a real .env
    if (rel.split('/').some((part) => part.toLowerCase() === 'tests')) return false;   // bundled libraries' tests too
    if (/^resources\/(site|css|js)(\/|$)/.test(rel)) return false;                     // sources of the built site assets
    if (/^bootstrap\/cache\/.+\.php$/.test(rel)) return false;                         // caches of this computer
    if (rel === 'public/storage' || rel === 'public/hot') return false;                // the wizard links storage itself
    return !/\.log$/.test(rel);
  },
});
for (const d of ['app/public', 'app/private', 'framework/cache/data', 'framework/sessions', 'framework/views', 'logs']) {
  mkdirSync(join(serverOut, 'storage', d), { recursive: true });
}
// the game data (its compiled PHP copies are made again on the server) and the apps' release key
cpSync(join(serverSrc, 'storage', 'app', 'gamedata'), join(serverOut, 'storage', 'app', 'gamedata'), {
  recursive: true, filter: (src) => !relative(join(serverSrc, 'storage', 'app', 'gamedata'), src).split(sep).join('/').startsWith('php'),
});
copyFileSync(releaseKey, join(serverOut, 'storage', 'app', 'private', 'client-release.pem'));
step('composer install --no-dev');
run(php, [composer, 'install', '--no-dev', '--optimize-autoloader', '--no-interaction', '--no-progress'], { cwd: serverOut });
const version = run(php, ['artisan', '--version'], { cwd: serverOut }).trim();
// Starting without a .env, the server writes a starting .env (with an APP_KEY) and the install
// code for its wizard; composer's artisan calls just did that here. The server makes its own on
// its first request, so neither goes into the package, nor do this computer's caches and logs.
rmSync(join(serverOut, '.env'), { force: true });
rmSync(join(serverOut, 'storage', 'app', 'install'), { recursive: true, force: true });
for (const d of ['framework/cache/data', 'framework/sessions', 'framework/views', 'logs']) {
  const dir = join(serverOut, 'storage', d);
  for (const e of readdirSync(dir)) rmSync(join(dir, e), { recursive: true, force: true });
}
for (const f of readdirSync(join(serverOut, 'bootstrap', 'cache'))) if (f.endsWith('.php') && !['packages.php', 'services.php'].includes(f)) rmSync(join(serverOut, 'bootstrap', 'cache', f));

// --- game client ---------------------------------------------------------------------------
const cdn = join(out, 'client', 'build', 'cdn');
if (args.client !== 'keep' || !existsSync(join(cdn, 'build.json'))) {
  step(`game client for ${base} (protected)`);
  rmSync(join(out, 'client'), { recursive: true, force: true });
  if (keptSeal) {
    mkdirSync(dirname(sealPath), { recursive: true });
    writeFileSync(sealPath, keptSeal);
  }
  run(process.execPath, [join(root, 'tools', 'client-build', 'build.mjs'), '--base', base, '--protect', 'on', '--links', 'off', '--out', cdn], { show: true });
}
// the build's work folders stay out of the package
for (const e of readdirSync(cdn)) if (e.startsWith('.')) rmSync(join(cdn, e), { recursive: true, force: true });
for (const e of readdirSync(join(cdn, 'swf'))) if (/\.(next|old)$/.test(e)) rmSync(join(cdn, 'swf', e), { recursive: true, force: true });

// --- Ruffle, the Node services, the server files ----------------------------------------------
step('ruffle, pvp-server, socket-proxy, deploy');
cpSync(join(root, 'devenv', 'runtime', 'ruffle'), join(out, 'ruffle'), { recursive: true, filter: (src) => !/\.(map|md)$/i.test(src) });
cpSync(join(root, 'pvp-server'), join(out, 'pvp-server'), {
  recursive: true, filter: (src) => !['.env', 'node_modules'].includes(basename(src)) && !src.endsWith('.log'),
});
const proxyOut = join(out, 'socket-proxy');
mkdirSync(proxyOut, { recursive: true });
for (const f of ['index.js', 'package.json', 'package-lock.json', '.env.example']) copyFileSync(join(root, 'socket-proxy', f), join(proxyOut, f));
run('npm ci --omit=dev --no-audit --no-fund', [], { cwd: proxyOut, shell: true });
cpSync(join(here, 'deploy'), join(out, 'deploy'), { recursive: true });
copyFileSync(join(root, 'devenv', 'nginx', 'cloudflare-realip.conf'), join(out, 'deploy', 'cloudflare-realip.conf'));

// --- the apps --------------------------------------------------------------------------------
step(`apps ${args.apps}`);
const apps = join(out, 'apps');
mkdirSync(apps, { recursive: true });
const shells = join(root, 'tools', 'app-shells');
for (const [platform, ext] of [['windows', 'exe'], ['android', 'apk']]) {
  run(process.execPath, [join(shells, platform, 'build.mjs'), '--base', base, '--version', args.apps]);
  const file = `Genjutsu-${platform}-${args.apps}${local ? '-local' : ''}.${ext}`;
  copyFileSync(join(shells, 'out', file), join(apps, file));
}

// --- checks ------------------------------------------------------------------------------------
step('checks');
const problems = [];
const must = ['server/artisan', 'server/.env.example', 'server/composer.lock', 'server/vendor/autoload.php', 'server/public/index.php',
  'server/public/assets/manifest.json', 'server/storage/app/private/client-release.pem', 'server/storage/app/gamedata/items.json',
  'client/build/cdn/build.json', 'client/build/cdn/crossdomain.xml', 'client/build/seal.json', 'ruffle/ruffle.js',
  'pvp-server/index.js', 'pvp-server/.env.example', 'socket-proxy/index.js', 'socket-proxy/node_modules/ws/package.json',
  'deploy/nginx-genjutsu.conf', 'deploy/INSTALL.md'];
for (const f of must) if (!existsSync(join(out, f))) problems.push('missing ' + f);
let files = 0;
let bytes = 0;
(function walk(dir) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    const p = join(dir, e.name);
    const rel = relative(out, p).split(sep).join('/');
    const inVendor = /^(server\/vendor|socket-proxy\/node_modules)\//.test(rel);
    if (e.isDirectory()) {
      if (e.name === '.git' || (!inVendor && ['tests', 'node_modules', 'devenv', 'sources'].includes(e.name) && rel !== 'socket-proxy/node_modules')) problems.push('not for the server: ' + rel);
      walk(p);
    } else {
      files++;
      bytes += statSync(p).size;
      if (/^\.env(\.|$)/.test(e.name) && e.name !== '.env.example') problems.push('a .env file: ' + rel);
      if (rel.startsWith('ruffle/') && rel.endsWith('.map')) problems.push('source map: ' + rel);
    }
  }
})(out);
if (!/Laravel Framework/.test(version)) problems.push('artisan does not start: ' + version);
if (existsSync(join(serverOut, 'storage', 'app', 'install'))) problems.push('an install code made on this computer: server/storage/app/install');
for (const svc of ['pvp-server', 'socket-proxy']) run(process.execPath, ['--check', join(out, svc, 'index.js')]);
if (problems.length) throw new Error('The package is not right:\n  ' + problems.join('\n  '));

// --- what this is ----------------------------------------------------------------------------
const commit = run('git', ['-C', root, 'rev-parse', '--short', 'HEAD']).trim();
const dirty = run('git', ['-C', root, 'status', '--porcelain']).trim() ? ' (with uncommitted changes)' : '';
writeFileSync(join(out, MARK), [
  'Genjutsu release package',
  `Built ${new Date().toISOString().slice(0, 16).replace('T', ' ')} UTC from commit ${commit}${dirty}, for ${base}.`,
  `Apps: Windows launcher and Android app ${args.apps} (apps/, upload them in Site Settings > Downloads).`,
  '',
  'Upload the whole folder to /var/www/genjutsu; deploy/INSTALL.md has the order.',
  'It holds two secrets, so never share it: server/storage/app/private/client-release.pem (the apps',
  'trust only this key) and client/build/seal.json (opens the protected game files).',
  '',
].join('\n'));
console.log(`\ndone -> ${out}\n${files} files, ${(bytes / 1048576).toFixed(0)} MB, ${version}, ${Math.round((Date.now() - started) / 1000)} s`);
