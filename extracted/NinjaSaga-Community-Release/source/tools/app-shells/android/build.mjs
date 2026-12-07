// Builds Genjutsu for Android (one universal APK: no native code, so it runs on 32 and 64-bit
// phones alike) with the Android SDK's own tools, no Gradle:
//   aapt2 (resources) -> javac -> d8 (dex) -> zip -> zipalign -> apksigner
//
//   node build.mjs                                   https://genjutsu.cc, version 1.0.0
//   node build.mjs --base http://127.0.0.1:8080 --version 1.0.0   (a test build: adb reverse tcp:8080)
//
// Output: tools/app-shells/out/Genjutsu-android-<version>.apk; upload it in the admin panel
// (Site Settings, Downloads). The release keystore is made on first use in devenv/secrets
// (android-release.jks + android-release.txt): KEEP IT SAFE, an update must be signed with it.
// The release key's public half (server/storage/app/private/client-release.pem, php artisan
// client:key) goes into the app for the signed version check.
import { spawnSync } from 'node:child_process';
import { createPublicKey, randomBytes } from 'node:crypto';
import { cpSync, existsSync, mkdirSync, readdirSync, readFileSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..', '..');
const args = { base: 'https://genjutsu.cc', version: '1.0.0' };
for (let i = 2; i < process.argv.length; i += 2) {
  const k = process.argv[i].replace(/^--/, '');
  if (!(k in args)) throw new Error(`Unknown option --${k}`);
  args[k] = process.argv[i + 1];
}
const base = args.base.replace(/\/+$/, '');
const url = new URL(base);
if (!/^\d{1,4}\.\d{1,4}\.\d{1,4}$/.test(args.version)) throw new Error('--version must look like 1.0.0');
const [maj, min, pat] = args.version.split('.').map(Number);
const versionCode = maj * 1000000 + min * 1000 + pat;

// --- tools -------------------------------------------------------------------------------
const sdk = process.env.ANDROID_HOME || join(process.env.LOCALAPPDATA || '', 'Android', 'Sdk');
const latest = (dir) => readdirSync(dir).sort((a, b) => a.localeCompare(b, undefined, { numeric: true })).pop();
const buildTools = join(sdk, 'build-tools', latest(join(sdk, 'build-tools')));
const platform = join(sdk, 'platforms', latest(join(sdk, 'platforms')));
const androidJar = join(platform, 'android.jar');
const javaHome = process.env.JAVA_HOME || (() => {
  const d = 'C:/Program Files/Eclipse Adoptium';
  return existsSync(d) ? join(d, latest(d)) : '';
})();
const exe = (name) => (process.platform === 'win32' ? name + '.exe' : name);
const bat = (name) => (process.platform === 'win32' ? name + '.bat' : name);
const env = { ...process.env, JAVA_HOME: javaHome, PATH: join(javaHome, 'bin') + (process.platform === 'win32' ? ';' : ':') + process.env.PATH };

function run(cmd, list, what) {
  // a .bat runs through cmd.exe: one command line, every part quoted
  const q = (s) => `"${String(s).replace(/"/g, '""')}"`;
  const r = cmd.endsWith('.bat')
    ? spawnSync('cmd.exe', ['/d', '/s', '/c', `"${[cmd, ...list].map(q).join(' ')}"`], { encoding: 'utf8', env, windowsVerbatimArguments: true })
    : spawnSync(cmd, list, { encoding: 'utf8', env });
  if (r.status !== 0) throw new Error(`${what} failed:\n${r.stdout || ''}${r.stderr || ''}${r.error || ''}`);
  return r.stdout;
}

// --- work folders ------------------------------------------------------------------------
const work = join(here, '..', 'out', 'android-work');
rmSync(work, { recursive: true, force: true });
for (const d of ['gen', 'obj', 'dex', 'res', 'src']) mkdirSync(join(work, d), { recursive: true });
cpSync(join(here, 'res'), join(work, 'res'), { recursive: true });
cpSync(join(here, 'src'), join(work, 'src'), { recursive: true });

// cleartext http only for a local test build, and only to this computer
const local = url.protocol === 'http:';
mkdirSync(join(work, 'res', 'xml'), { recursive: true });
writeFileSync(join(work, 'res', 'xml', 'network_security_config.xml'), `<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <base-config cleartextTrafficPermitted="false" />${local ? `
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="false">127.0.0.1</domain>
        <domain includeSubdomains="false">localhost</domain>
    </domain-config>` : ''}
</network-security-config>
`);

// the release key's public half (X.509 DER, base64)
const pem = join(root, 'server', 'storage', 'app', 'private', 'client-release.pem');
if (!existsSync(pem)) throw new Error('No release key: run "php artisan client:key" in server/ first.');
const publicKey = createPublicKey(readFileSync(pem)).export({ type: 'spki', format: 'der' }).toString('base64');
writeFileSync(join(work, 'src', 'cc', 'genjutsu', 'app', 'Config.java'), `package cc.genjutsu.app;

/** Written by build.mjs. */
final class Config {
    static final String BASE = ${JSON.stringify(base)};
    static final String HOST = ${JSON.stringify(url.hostname)};
    static final String VERSION = ${JSON.stringify(args.version)};
    static final String PUBLIC_KEY = ${JSON.stringify(publicKey)};

    private Config() {
    }
}
`);

// --- resources, code, dex ----------------------------------------------------------------
const aapt2 = join(buildTools, exe('aapt2'));
run(aapt2, ['compile', '--dir', join(work, 'res'), '-o', join(work, 'res.zip')], 'aapt2 compile');
const unsigned = join(work, 'unsigned.apk');
run(aapt2, ['link', '-o', unsigned, '-I', androidJar, '--manifest', join(here, 'AndroidManifest.xml'),
  '--java', join(work, 'gen'), '--min-sdk-version', '24', '--target-sdk-version', '35',
  '--version-code', String(versionCode), '--version-name', args.version, join(work, 'res.zip')], 'aapt2 link');

const sources = [];
const walk = (d) => { for (const e of readdirSync(d)) { const p = join(d, e); if (statSync(p).isDirectory()) walk(p); else if (p.endsWith('.java')) sources.push(p); } };
walk(join(work, 'src'));
walk(join(work, 'gen'));
run(join(javaHome, 'bin', exe('javac')), ['--release', '11', '-nowarn', '-encoding', 'UTF-8', '-cp', androidJar, '-d', join(work, 'obj'), ...sources], 'javac');
const classes = [];
const walkClass = (d) => { for (const e of readdirSync(d)) { const p = join(d, e); if (statSync(p).isDirectory()) walkClass(p); else if (p.endsWith('.class')) classes.push(p); } };
walkClass(join(work, 'obj'));
run(join(buildTools, bat('d8')), ['--release', '--min-api', '24', '--lib', androidJar, '--output', join(work, 'dex'), ...classes], 'd8');

// classes.dex into the APK (jar: no manifest of its own), then align and sign
run(join(javaHome, 'bin', exe('jar')), ['--update', '--no-manifest', '--file', unsigned, '-C', join(work, 'dex'), 'classes.dex'], 'jar (add dex)');
const aligned = join(work, 'aligned.apk');
run(join(buildTools, exe('zipalign')), ['-p', '-f', '4', unsigned, aligned], 'zipalign');

const secrets = join(root, 'devenv', 'secrets');
const ks = join(secrets, 'android-release.jks');
const ksInfo = join(secrets, 'android-release.txt');
if (!existsSync(ks)) {
  const pass = randomBytes(18).toString('base64url');
  run(join(javaHome, 'bin', exe('keytool')), ['-genkeypair', '-keystore', ks, '-storetype', 'PKCS12', '-alias', 'genjutsu',
    '-keyalg', 'RSA', '-keysize', '4096', '-validity', '10000', '-storepass', pass, '-keypass', pass,
    '-dname', 'CN=Genjutsu, O=Genjutsu'], 'keytool');
  writeFileSync(ksInfo, `keystore: android-release.jks\nalias: genjutsu\npassword: ${pass}\n`);
  console.log('made the release keystore devenv/secrets/android-release.jks: back it up, every update must be signed with it');
}
const pass = /password: (\S+)/.exec(readFileSync(ksInfo, 'utf8'))[1];
const out = join(here, '..', 'out', `Genjutsu-android-${args.version}${local ? '-local' : ''}.apk`);
run(join(buildTools, bat('apksigner')), ['sign', '--ks', ks, '--ks-key-alias', 'genjutsu', '--ks-pass', `pass:${pass}`,
  '--key-pass', `pass:${pass}`, '--out', out, aligned], 'apksigner');
run(join(buildTools, bat('apksigner')), ['verify', out], 'apksigner verify');
rmSync(out + '.idsig', { force: true });
console.log(`done -> ${out} (${(statSync(out).size / 1024).toFixed(0)} KB, version ${args.version} / code ${versionCode}, ${base})`);
