// Minimal AMF client that talks to the gateway like Flash's NetConnection.call:
// AMF0 envelope, every argument written as AMF3 (avmplus marker 0x11).
//   node call.mjs <Service.method> '<json args array>' [--url http://127.0.0.1:8080/amf/]
// Prints the decoded reply as JSON. Used for testing services without the client.

export function encodeRequest(target, args) {
  const parts = [];
  const u8 = (n) => parts.push(Buffer.from([n & 0xff]));
  const u16 = (n) => { const b = Buffer.alloc(2); b.writeUInt16BE(n); parts.push(b); };
  const u32 = (n) => { const b = Buffer.alloc(4); b.writeUInt32BE(n); parts.push(b); };
  const utf = (s) => { const b = Buffer.from(s, 'utf8'); u16(b.length); parts.push(b); };
  u16(3); u16(0); u16(1);           // version 3, no headers, 1 body
  utf(target); utf('/1');
  const body = Buffer.concat(args.map((a) => Buffer.concat([Buffer.from([0x11]), amf3(a)])));
  // strict array of args
  const head = Buffer.alloc(5); head[0] = 0x0a; head.writeUInt32BE(args.length, 1);
  const data = Buffer.concat([head, body]);
  u32(data.length); parts.push(data);
  return Buffer.concat(parts);
}

function u29(n) {
  if (n < 0x80) return Buffer.from([n]);
  if (n < 0x4000) return Buffer.from([(n >> 7) | 0x80, n & 0x7f]);
  if (n < 0x200000) return Buffer.from([(n >> 14) | 0x80, ((n >> 7) & 0x7f) | 0x80, n & 0x7f]);
  return Buffer.from([(n >> 22) | 0x80, ((n >> 15) & 0x7f) | 0x80, ((n >> 8) & 0x7f) | 0x80, n & 0xff]);
}
function str3(s) { const b = Buffer.from(s, 'utf8'); return Buffer.concat([u29((b.length << 1) | 1), b]); }
function amf3(v) {
  if (v === null || v === undefined) return Buffer.from([0x01]);
  if (v === false) return Buffer.from([0x02]);
  if (v === true) return Buffer.from([0x03]);
  if (Number.isInteger(v) && v >= -(2 ** 28) && v < 2 ** 28) return Buffer.concat([Buffer.from([0x04]), u29(v & 0x1fffffff)]);
  if (typeof v === 'number') { const b = Buffer.alloc(9); b[0] = 0x05; b.writeDoubleBE(v, 1); return b; }
  if (typeof v === 'string') return Buffer.concat([Buffer.from([0x06]), str3(v)]);
  if (Array.isArray(v)) return Buffer.concat([Buffer.from([0x09]), u29((v.length << 1) | 1), Buffer.from([0x01]), ...v.map(amf3)]);
  // dynamic anonymous object
  const parts = [Buffer.from([0x0a, 0x0b, 0x01])];
  for (const [k, x] of Object.entries(v)) parts.push(str3(k), amf3(x));
  parts.push(Buffer.from([0x01]));
  return Buffer.concat(parts);
}

// ---- decoding (AMF0 envelope + AMF3 payloads) ----
export function decodeResponse(buf) {
  let p = 0;
  const r16 = () => { const v = buf.readUInt16BE(p); p += 2; return v; };
  const r32 = () => { const v = buf.readUInt32BE(p); p += 4; return v; };
  const rutf = () => { const n = r16(); const s = buf.toString('utf8', p, p + n); p += n; return s; };
  const version = r16();
  const nh = r16();
  for (let i = 0; i < nh; i++) { rutf(); p++; r32(); amf0(); }
  const nb = r16();
  const bodies = [];
  for (let i = 0; i < nb; i++) { const target = rutf(); const response = rutf(); r32(); bodies.push({ target, response, data: amf0() }); }
  return { version, bodies };

  function amf0() {
    const m = buf[p++];
    switch (m) {
      case 0x00: { const v = buf.readDoubleBE(p); p += 8; return v; }
      case 0x01: return buf[p++] !== 0;
      case 0x02: return rutf();
      case 0x03: { const o = {}; for (;;) { const k = rutf(); if (k === '' && buf[p] === 0x09) { p++; return o; } o[k] = amf0(); } }
      case 0x05: case 0x06: return null;
      case 0x08: { r32(); const o = {}; for (;;) { const k = rutf(); if (k === '' && buf[p] === 0x09) { p++; return o; } o[k] = amf0(); } }
      case 0x0a: { const n = r32(); const a = []; for (let i = 0; i < n; i++) a.push(amf0()); return a; }
      case 0x11: return amf3d({ s: [], o: [], t: [] });
      default: throw new Error(`AMF0 marker ${m} at ${p - 1}`);
    }
  }
  function ru29() {
    let n = 0;
    for (let i = 0; i < 4; i++) { const b = buf[p++]; if (i === 3) return (n << 8) | b; n = (n << 7) | (b & 0x7f); if (!(b & 0x80)) return n; }
    return n;
  }
  function rstr3(t) { const h = ru29(); if (!(h & 1)) return t.s[h >> 1]; const n = h >> 1; const s = buf.toString('utf8', p, p + n); p += n; if (n) t.s.push(s); return s; }
  function amf3d(t) {
    const m = buf[p++];
    switch (m) {
      case 0x00: return undefined;
      case 0x01: return null;
      case 0x02: return false;
      case 0x03: return true;
      case 0x04: { let v = ru29(); if (v & 0x10000000) v -= 0x20000000; return v; }
      case 0x05: { const v = buf.readDoubleBE(p); p += 8; return v; }
      case 0x06: return rstr3(t);
      case 0x09: {
        const h = ru29(); if (!(h & 1)) return t.o[h >> 1];
        const a = []; t.o.push(a); let assoc = null;
        for (;;) { const k = rstr3(t); if (k === '') break; assoc ??= {}; assoc[k] = amf3d(t); }
        for (let i = 0; i < h >> 1; i++) a.push(amf3d(t));
        return assoc ? Object.assign(assoc, { __list: a }) : a;
      }
      case 0x0a: {
        const h = ru29(); if (!(h & 1)) return t.o[h >> 1];
        let traits;
        if (!(h & 2)) traits = t.t[h >> 2];
        else { traits = { ext: !!(h & 4), dyn: !!(h & 8), cls: rstr3(t), props: [] }; const n = h >> 4; for (let i = 0; i < n; i++) traits.props.push(rstr3(t)); t.t.push(traits); }
        const o = {}; t.o.push(o);
        for (const k of traits.props) o[k] = amf3d(t);
        if (traits.dyn) for (;;) { const k = rstr3(t); if (k === '') break; o[k] = amf3d(t); }
        return o;
      }
      default: throw new Error(`AMF3 marker ${m} at ${p - 1}`);
    }
  }
}

if (process.argv[1] && import.meta.url === (await import('node:url')).pathToFileURL(process.argv[1]).href) {
  const [target, json = '[]'] = process.argv.slice(2);
  const urlIdx = process.argv.indexOf('--url');
  const url = urlIdx > 0 ? process.argv[urlIdx + 1] : 'http://127.0.0.1:8080/amf/';
  const res = await fetch(url, { method: 'POST', headers: { 'Content-Type': 'application/x-amf' }, body: encodeRequest(target, JSON.parse(json)) });
  const buf = Buffer.from(await res.arrayBuffer());
  if (process.argv.includes('--hex')) console.log(buf.toString('hex'));
  console.log(JSON.stringify(decodeResponse(buf), null, 1));
}
