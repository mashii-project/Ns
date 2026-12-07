// Builds Genjutsu for Windows: ONE small Genjutsu.exe for .NET Framework 4.8 (part of Windows 10
// and 11, nothing else to install) that opens the live website in Edge WebView2. The WebView2
// libraries travel inside the file. The downloaded file installs itself for the player
// (%LOCALAPPDATA%\Programs\Genjutsu, shortcuts, Settings > Apps entry) and updates itself.
//
//   node build.mjs                                               https://genjutsu.cc, version 1.0.0
//   node build.mjs --base http://127.0.0.1:8080 --version 1.0.0  (a test build for this computer)
//
// Needs a .NET SDK (only its C# compiler is used) and the NuGet package Microsoft.Web.WebView2 in
// %USERPROFILE%\.nuget\packages (any "dotnet restore" that references it puts it there).
// Output: tools/app-shells/out/Genjutsu-windows-<version>.exe; upload it in the admin panel
// (Site Settings, Downloads). Unsigned, SmartScreen warns until it is signed with a code signing
// certificate (signtool). The release key's public half (server/storage/app/private/client-release.pem,
// php artisan client:key) goes into the launcher for the signed version check.
import { spawnSync } from 'node:child_process';
import { createHash, createPublicKey } from 'node:crypto';
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync, statSync, writeFileSync } from 'node:fs';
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
const local = url.protocol === 'http:';
if (local && !['127.0.0.1', 'localhost'].includes(url.hostname)) throw new Error('http only for a test build on this computer');

// --- tools -------------------------------------------------------------------------------
const latest = (dir) => readdirSync(dir).filter((d) => /^\d/.test(d)).sort((a, b) => a.localeCompare(b, undefined, { numeric: true })).pop();
const dotnetRoot = process.env.DOTNET_ROOT || 'C:/Program Files/dotnet';
const dotnet = join(dotnetRoot, 'dotnet.exe');
const sdk = existsSync(join(dotnetRoot, 'sdk')) ? latest(join(dotnetRoot, 'sdk')) : null;
const csc = sdk ? join(dotnetRoot, 'sdk', sdk, 'Roslyn', 'bincore', 'csc.dll') : '';
if (!existsSync(csc)) throw new Error('No .NET SDK C# compiler found (install a .NET SDK).');
const fw = join(process.env.WINDIR || 'C:/Windows', 'Microsoft.NET', 'Framework64', 'v4.0.30319');
const nuget = join(process.env.USERPROFILE || '', '.nuget', 'packages', 'microsoft.web.webview2');
if (!existsSync(nuget)) throw new Error('NuGet package Microsoft.Web.WebView2 not found in ' + nuget);
const wv = join(nuget, latest(nuget));

// --- the release key's public half (.NET RSAKeyValue) -------------------------------------
const pem = join(root, 'server', 'storage', 'app', 'private', 'client-release.pem');
if (!existsSync(pem)) throw new Error('No release key: run "php artisan client:key" in server/ first.');
const jwk = createPublicKey(readFileSync(pem)).export({ format: 'jwk' });
const b64 = (s) => Buffer.from(s, 'base64url').toString('base64');
const publicKey = `<RSAKeyValue><Modulus>${b64(jwk.n)}</Modulus><Exponent>${b64(jwk.e)}</Exponent></RSAKeyValue>`;

// --- Config.cs ---------------------------------------------------------------------------
const work = join(here, '..', 'out', 'windows-work');
rmSync(work, { recursive: true, force: true });
mkdirSync(work, { recursive: true });
const cs = (s) => JSON.stringify(s);   // a JSON string is a valid C# string here (no backslashes in these values)
writeFileSync(join(work, 'Config.cs'), `using System.Reflection;
using System.Runtime.Versioning;

[assembly: TargetFramework(".NETFramework,Version=v4.8", FrameworkDisplayName = ".NET Framework 4.8")]
[assembly: AssemblyTitle("Genjutsu")]
[assembly: AssemblyDescription("Genjutsu")]
[assembly: AssemblyProduct("Genjutsu")]
[assembly: AssemblyCompany("Genjutsu")]
[assembly: AssemblyCopyright("Genjutsu")]
[assembly: AssemblyVersion("${args.version}.0")]
[assembly: AssemblyFileVersion("${args.version}.0")]
[assembly: AssemblyInformationalVersion("${args.version}")]

namespace Genjutsu
{
    /// <summary>Written by build.mjs.</summary>
    internal static class Config
    {
        public const string Base = ${cs(base)};
        public const string Host = ${cs(url.hostname)};
        public const string Version = ${cs(args.version)};
        public const string PublicKey = ${cs(publicKey)};

        /// <summary>A test build for this computer (http): the WebView2 developer switches stay on.</summary>
        public static readonly bool Local = ${local};
    }
}
`);

// --- compile -------------------------------------------------------------------------------
const sources = readdirSync(join(here, 'src')).filter((f) => f.endsWith('.cs')).map((f) => join(here, 'src', f));
const refs = ['mscorlib', 'System', 'System.Core', 'System.Drawing', 'System.Windows.Forms', 'System.Net.Http', 'System.Web.Extensions']
  .map((n) => join(fw, n + '.dll'))
  .concat([join(wv, 'lib', 'net45', 'Microsoft.Web.WebView2.Core.dll'), join(wv, 'lib', 'net45', 'Microsoft.Web.WebView2.WinForms.dll')]);
const resources = [
  [join(wv, 'lib', 'net45', 'Microsoft.Web.WebView2.Core.dll'), 'Microsoft.Web.WebView2.Core.dll'],
  [join(wv, 'lib', 'net45', 'Microsoft.Web.WebView2.WinForms.dll'), 'Microsoft.Web.WebView2.WinForms.dll'],
  ...['x64', 'x86', 'arm64'].map((a) => [join(wv, 'runtimes', `win-${a}`, 'native', 'WebView2Loader.dll'), `WebView2Loader.${a}.dll`]),
];
for (const [file] of resources) if (!existsSync(file)) throw new Error('Missing ' + file);

const out = join(here, '..', 'out', `Genjutsu-windows-${args.version}${local ? '-local' : ''}.exe`);
const list = [
  csc, '-nologo', '-noconfig', '-nostdlib+', '-target:winexe', '-platform:anycpu', '-optimize+', '-debug-', '-deterministic',
  '-langversion:7.3', '-warn:4', '-warnaserror+',
  `-win32icon:${join(here, 'app.ico')}`, `-win32manifest:${join(here, 'app.manifest')}`, `-out:${out}`,
  ...refs.map((r) => `-reference:${r}`),
  ...resources.map(([file, name]) => `-resource:${file},${name}`),
  join(work, 'Config.cs'), ...sources,
];
const r = spawnSync(dotnet, list, { encoding: 'utf8' });
if (r.status !== 0) throw new Error(`C# compiler failed:\n${r.stdout || ''}${r.stderr || ''}${r.error || ''}`);

const bytes = readFileSync(out);
console.log(`done -> ${out} (${(statSync(out).size / 1024).toFixed(0)} KB, version ${args.version}, ${base})`);
console.log(`SHA-256 ${createHash('sha256').update(bytes).digest('hex')}`);
