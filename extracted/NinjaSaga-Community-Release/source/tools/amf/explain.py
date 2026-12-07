"""Show how the decompiled client calls an AMF service and handles the reply.

    python explain.py <Service.method> [--ctx 25] [--src <decompiled root>]

Prints each distinct call site (args) and the body of the result callback.
"""
import os, re, sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')

args = sys.argv[1:]
svc = args[0]
ctx = int(args[args.index('--ctx') + 1]) if '--ctx' in args else 25
root = args[args.index('--src') + 1] if '--src' in args else os.environ.get('NS_DECOMPILED', '')
seen_bodies = set()

def func_body(text, name):
    m = re.search(r'function ' + re.escape(name) + r'\s*\(', text)
    if not m:
        return None
    i = text.index('{', m.end())
    depth = 0
    for j in range(i, len(text)):
        if text[j] == '{': depth += 1
        elif text[j] == '}':
            depth -= 1
            if depth == 0:
                return text[m.start():j + 1]
    return None

for dp, dn, fn in os.walk(root):
    for f in fn:
        if not f.endswith('.as'): continue
        p = os.path.join(dp, f)
        try: t = open(p, encoding='utf-8', errors='replace').read()
        except Exception: continue
        if svc not in t: continue
        for m in re.finditer(r'service\(\s*"' + re.escape(svc) + r'"\s*,(\[.*?\]),\s*([\w.]+)', t, re.S):
            cb = m.group(2).split('.')[-1]
            key = (f, cb)
            if key in seen_bodies: continue
            seen_bodies.add(key)
            rel = os.path.relpath(p, root)
            line = t[:m.start()].count('\n') + 1
            print(f'==== {rel}:{line}\nARGS {m.group(1)[:400]}\nCALLBACK {cb}')
            body = func_body(t, cb)
            if body:
                lines = body.splitlines()
                print('\n'.join(lines[:ctx * 4]))
            print()
