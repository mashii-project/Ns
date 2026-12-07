# Turns a Ninja Sage skill SWF into a 3.3 skill SWF. Ninja Sage plays a skill clip and adds frame
# scripts at run time from its skill data ("anims": hit frames, flying objects, shadow clones,
# full-screen effect); 3.3 expects the clip as class Skill_<n> extending ninjasaga.base.SkillBase,
# with those calls compiled in (stop on frame 1, onAttackHit, playFlyingObject, onActionFinish).
# The generated class carries the same calls on the same frames. SkillBase comes with the file
# (the compiled code of a 3.3 skill SWF), so the skill also works when the game has not loaded it.
#   python tools/ninjasage/skill_convert.py <in.swf> <out.swf> <ninja sage skill id> <new swfName>
import json
import os
import struct
import sys
import zlib

sys.path.insert(0, os.path.dirname(__file__))
from abc_builder import Abc, NS_PACKAGE, NS_PROTECTED, push_int, push_string, u30  # noqa: E402
from art_prints import body  # noqa: E402
from swf_convert import header_len, tag  # noqa: E402
from swf_parts import root_names, tags  # noqa: E402

DONOR = os.environ.get('GJ_SKILL_DONOR', os.path.join(os.path.dirname(__file__), '..', '..', 'client', 'source',
                                                      '3.3.00810', 'swf', 'skills', 'skill_01.swf'))


def sprite_frames(b, cid):
    for code, data in tags(b):
        if code == 39 and struct.unpack('<H', data[:2])[0] == cid:
            return struct.unpack('<H', data[2:4])[0]
    return None


def frame_actions(anims, frames):
    """{frame index: [action, ...]} like Ninja Sage's SkillHandlerBase.setFrameScript."""
    acts = {}

    def add(i, a):
        i = max(0, min(frames - 1, int(i)))
        acts.setdefault(i, []).append(a)

    add(0, ('stop',))
    for h in anims.get('hit') or []:
        add(h, ('hit',))
    for e in anims.get('effects') or []:
        add(e.get('add', 0), ('fly', str(e.get('name'))))
    for i, f in enumerate(anims.get('bunshin') or []):
        add(f, ('clone', 'shandow' + str(i + 1)))
    fs = anims.get('fullscreen')
    if isinstance(fs, dict) and 'add' in fs:
        add(fs['add'], ('fullscreen', int(fs.get('scale', 2))))
    add(frames - 1, ('finish',))
    return acts


def skill_abc(class_name, acts, extra_classes):
    abc = Abc()
    pub = abc.ns(NS_PACKAGE, '')
    prot = abc.ns(NS_PROTECTED, 'ninjasaga.base:SkillBase')
    access = abc.ns_set(pub, prot)
    mn = lambda n: abc.multiname(n, access)   # noqa: E731  this.<name>, public or SkillBase-protected
    base = abc.qname('ninjasaga.base', 'SkillBase')
    movieclip = abc.qname('flash.display', 'MovieClip')

    frame_methods = []
    for i in sorted(acts):
        code = bytearray(b'\xd0\x30')
        stack = 1
        for a in acts[i]:
            if a[0] == 'stop':
                code += b'\xd0\x4f' + u30(mn('stop')) + b'\x00'
            elif a[0] == 'hit':
                code += b'\xd0\x4f' + u30(mn('onAttackHit')) + b'\x00'
            elif a[0] == 'fly':
                code += b'\xd0\xd0\x66' + u30(mn(a[1])) + b'\x4f' + u30(mn('playFlyingObject')) + b'\x01'
                stack = max(stack, 2)
            elif a[0] == 'clone':
                code += b'\xd0' + push_string(abc, a[1]) + b'\x4f' + u30(mn('initShandowCharacter')) + b'\x01'
                stack = max(stack, 2)
            elif a[0] == 'fullscreen':
                code += b'\xd0\x66' + u30(mn('fullScreenEffect'))           # this.fullScreenEffect
                for prop, val in (('x', 0), ('y', 0), ('scaleX', a[1])):
                    code += b'\x2a' + push_int(val) + b'\x61' + u30(mn(prop))   # dup; push; setproperty
                code += push_int(a[1]) + b'\x61' + u30(mn('scaleY'))
                stack = max(stack, 3)
            elif a[0] == 'finish':
                code += b'\xd0\x4f' + u30(mn('onActionFinish')) + b'\x00'
                code += b'\xd0' + push_int(1) + b'\x4f' + u30(mn('gotoAndStop')) + b'\x01'
                stack = max(stack, 2)
        code += b'\x47'
        m = abc.method(bytes(code), stack + 1)
        frame_methods.append((abc.qname('', f'gjFrame{i}'), m, i))

    u = u30
    iinit = bytearray(b'\xd0\x30\xd0\x49\x00\xd0')
    for name_mn, _, i in frame_methods:
        iinit += push_int(i) + b'\xd0\x66' + u30(name_mn)
    iinit += b'\x4f' + u30(mn('addFrameScript')) + u30(len(frame_methods) * 2) + b'\x47'
    ctor = abc.method(bytes(iinit), 2 + len(frame_methods) * 2)

    defs = []
    cname = abc.qname('', class_name)
    ci = abc.add_class(cname, base, ctor, [(n, m) for n, m, _ in frame_methods])
    defs.append((ci, cname, base))
    for name in extra_classes:   # icon and other named clips: plain dynamic MovieClips
        n = abc.qname('', name)
        ctor2 = abc.method(b'\xd0\x30\xd0\x49\x00\x47', 1)
        defs.append((abc.add_class(n, movieclip, ctor2), n, movieclip))
    return abc.build(defs)


def donor_abc_tags():
    b = body(open(DONOR, 'rb').read())
    return [(code, data) for code, data in tags(b) if code in (72, 82)]


def convert_skill(src, dst, ns_id, swf_name, anims):
    b = body(open(src, 'rb').read())
    names = root_names(b)
    if ns_id not in names:
        raise ValueError(f'{ns_id}: no skill clip on the root timeline')
    clip = names[ns_id]
    frames = sprite_frames(b, clip)
    if not frames:
        raise ValueError(f'{ns_id}: skill clip is not a sprite')
    class_name = swf_name[:1].upper() + swf_name[1:]
    others = sorted(n for n in names if n != ns_id and '.' not in n)
    acts = frame_actions(anims or {}, frames)
    our_abc = skill_abc(class_name, acts, others)

    out = bytearray(b[:header_len(b)])
    inserted = False
    for code, data in tags(b):
        if code in (72, 76, 82):
            continue
        if code == 69:
            data = bytes([data[0] | 0x08]) + data[1:]
        if code == 1 and not inserted:
            for dcode, ddata in donor_abc_tags():
                out += tag(dcode, ddata)
            out += tag(82, struct.pack('<I', 1) + b'gj_skill\x00' + our_abc)
            links = [(clip, class_name)] + [(names[n], n) for n in others]
            sc = struct.pack('<H', len(links)) + b''.join(struct.pack('<H', c) + n.encode() + b'\x00' for c, n in links)
            out += tag(76, sc)
            inserted = True
        if code == 0:
            out += tag(0, b'')
            break
        out += tag(code, data)
    raw_ver = open(src, 'rb').read()[3]
    total = 8 + len(out)
    os.makedirs(os.path.dirname(dst) or '.', exist_ok=True)
    with open(dst, 'wb') as f:
        f.write(b'CWS' + bytes([max(raw_ver, 10)]) + struct.pack('<I', total) + zlib.compress(bytes(out), 9))
    return {'class': class_name, 'frames': frames, 'scripts': {k: v for k, v in sorted(acts.items())}, 'others': others}


if __name__ == '__main__':
    src, dst, ns_id, swf_name = sys.argv[1:5]
    data_dir = os.environ.get('NS_DATA', 'C:/Genjutsu/sources/ninja-sage/game_data/56')
    skills = {x['id']: x for x in json.load(open(os.path.join(data_dir, 'skills.json'), encoding='utf-8'))}
    print(convert_skill(src, dst, ns_id, swf_name, skills[ns_id].get('anims')))
