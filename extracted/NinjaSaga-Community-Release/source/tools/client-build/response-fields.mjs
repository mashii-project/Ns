// For each amfClient.service("X.y", [...], this.cb) in a decompiled .as file, prints the
// call's arguments and the fields its callback reads from the response object.
//   node response-fields.mjs <File.as> [more.as ...]
import { readFileSync } from 'node:fs';

for (const file of process.argv.slice(2)) {
  const src = readFileSync(file, 'utf8');
  const calls = [...src.matchAll(/amfClient\.service\("([\w.]+)",\[(.*?)\],(?:this\.)?(\w+)/g)];
  console.log(`# ${file}`);
  const seen = new Set();
  for (const [, target, args, cb] of calls) {
    const key = target + '>' + cb;
    if (seen.has(key)) continue;
    seen.add(key);
    // the callback's body: from "function cb(" to the next "\n      }\n" at method depth
    const start = src.search(new RegExp(`function ${cb}\\(`));
    let fields = [];
    if (start >= 0) {
      const head = src.slice(start, src.indexOf(')', start) + 1);
      const param = (/\((\w+)/.exec(head) || [])[1] || 'param1';
      const end = src.indexOf('\n      }\n', start);
      const body = src.slice(start, end > 0 ? end : start + 8000);
      const re = new RegExp(`\\b${param}((?:\\.\\w+|\\[\\d+\\])+)`, 'g');
      fields = [...new Set([...body.matchAll(re)].map((m) => m[1]))];
    }
    console.log(`${target}(${args.slice(0, 160)})\n   -> ${cb}: ${fields.join(' ') || '(none)'}`);
  }
}
