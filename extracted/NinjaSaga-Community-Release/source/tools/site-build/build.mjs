// Builds the public website's CSS and JS.
//   source:  server/resources/site/{css,js}
//   output:  server/public/assets/<name>.<hash>.<ext> + manifest.json
// Minified, comments stripped, no source maps; file names change with every
// content change so browsers never use a stale copy.
//
//   node build.mjs           one-off production build
//   node build.mjs --watch   rebuild on change (development)

import * as esbuild from 'esbuild';
import { mkdirSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { basename, dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const server = resolve(here, '../../server');
const src = join(server, 'resources/site');
const outdir = join(server, 'public/assets');
const watch = process.argv.includes('--watch');

const entries = {
  'site.css': join(src, 'css/site.css'),
  'site-v2.css': join(src, 'css/site-v2.css'),   // the v2 design (config genjutsu.site_design)
  'admin.css': join(src, 'css/admin.css'),   // the admin panel inside the site (AdminPanelProvider)
  'site.js': join(src, 'js/site.js'),
};

function writeManifest(metafile) {
  const manifest = {};
  for (const [out, info] of Object.entries(metafile.outputs)) {
    if (!info.entryPoint) continue;
    const entry = Object.keys(entries).find((k) => resolve(entries[k]) === resolve(info.entryPoint));
    if (entry) manifest[entry] = basename(out);
  }
  writeFileSync(join(outdir, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n');
  return manifest;
}

// The old files go only once the new ones and their manifest are written: a page loading during
// a build still finds its CSS and JS.
function cleanOutdir(keep) {
  for (const f of readdirSync(outdir)) if (!keep.has(f)) rmSync(join(outdir, f), { force: true });
}

const options = {
  entryPoints: Object.values(entries),
  outdir,
  entryNames: '[name].[hash]',
  bundle: true,
  minify: true,
  sourcemap: false,
  legalComments: 'none',
  target: ['chrome90', 'firefox90', 'safari14', 'edge90'],
  external: ['/img/*', '/fonts/*'],
  metafile: true,
  logLevel: 'warning',
  plugins: [{
    name: 'manifest',
    setup(build) {
      build.onStart(() => { mkdirSync(outdir, { recursive: true }); });
      build.onEnd((result) => {
        if (result.errors.length || !result.metafile) return;
        const m = writeManifest(result.metafile);
        cleanOutdir(new Set([...Object.keys(result.metafile.outputs).map((p) => basename(p)), 'manifest.json']));
        console.log('[site-build]', Object.values(m).join(', '));
      });
    },
  }],
};

if (watch) {
  const ctx = await esbuild.context(options);
  await ctx.watch();
  console.log('[site-build] watching', src);
} else {
  await esbuild.build(options);
}
