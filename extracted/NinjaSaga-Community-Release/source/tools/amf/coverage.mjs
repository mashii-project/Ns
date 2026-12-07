// Which client AMF calls the server answers (server/app/Game/Amf/Registry.php)
// versus every call found in the decompiled client (docs/protocol/client-services.txt).
//   node coverage.mjs [--missing]
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..', '..');
// Calls of other platforms (RenRen, Minik, MOL, Facebook trial emblem) this client never makes.
const unreachable = new Map(readFileSync(join(root, 'docs/protocol/client-services-unreachable.txt'), 'utf8').split(/\r?\n/)
  .filter((l) => l && !l.startsWith('#')).map((l) => [l.split(/\s+/)[0], l.replace(/^\S+\s+/, '')]));
const client = readFileSync(join(root, 'docs/protocol/client-services.txt'), 'utf8').split(/\r?\n/).filter((s) => s && !unreachable.has(s));
const registry = readFileSync(join(root, 'server/app/Game/Amf/Registry.php'), 'utf8');
const served = new Set([...registry.matchAll(/'([A-Za-z0-9]+\.[a-zA-Z0-9_]+)'\s*=>/g)].map((m) => m[1]));
const groups = {};
for (const s of client) {
  const g = s.split('.')[0];
  (groups[g] ??= { done: [], todo: [] })[served.has(s) ? 'done' : 'todo'].push(s);
}
const total = client.length;
const done = client.filter((s) => served.has(s)).length;
console.log(`served ${done}/${total} client calls (${Math.round((done / total) * 100)}%)`);
for (const [g, v] of Object.entries(groups).sort((a, b) => b[1].todo.length - a[1].todo.length)) {
  const line = `${g.padEnd(22)} ${String(v.done.length).padStart(3)}/${String(v.done.length + v.todo.length).padEnd(3)}`;
  console.log(process.argv.includes('--missing') && v.todo.length ? `${line}  missing: ${v.todo.map((s) => s.split('.')[1]).join(', ')}` : line);
}
console.log(`(${unreachable.size} calls of other platforms left out: docs/protocol/client-services-unreachable.txt)`);
const extra = [...served].filter((s) => !client.includes(s));
if (extra.length) console.log('server-only:', extra.join(', '));
