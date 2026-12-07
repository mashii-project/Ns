# A small ActionScript 3 bytecode (ABC) builder: constant pools, methods with code, classes with
# method traits and a script that defines them. Enough to generate timeline classes such as a
# skill animation that calls stop() / onAttackHit() on chosen frames.
import struct

NS_PRIVATE, NS_PACKAGE, NS_INTERNAL, NS_PROTECTED = 0x05, 0x16, 0x17, 0x18


def u30(v):
    out = bytearray()
    while True:
        b = v & 0x7f
        v >>= 7
        if v:
            out.append(b | 0x80)
        else:
            out.append(b)
            return bytes(out)


def s24(v):
    return struct.pack('<i', v)[:3]


class Abc:
    def __init__(self):
        self.ints, self.strings, self.namespaces, self.ns_sets, self.multinames = [], [], [], [], []
        self.methods, self.bodies, self.instances, self.classes = [], [], [], []
        self.script_traits = []

    # ---- constant pool -------------------------------------------------------------------
    def string(self, s):
        if s not in self.strings:
            self.strings.append(s)
        return self.strings.index(s) + 1

    def ns(self, kind, name):
        key = (kind, self.string(name))
        if key not in self.namespaces:
            self.namespaces.append(key)
        return self.namespaces.index(key) + 1

    def ns_set(self, *nss):
        key = tuple(nss)
        if key not in self.ns_sets:
            self.ns_sets.append(key)
        return self.ns_sets.index(key) + 1

    def qname(self, pkg, name, kind=NS_PACKAGE):
        key = (0x07, self.ns(kind, pkg), self.string(name))
        if key not in self.multinames:
            self.multinames.append(key)
        return self.multinames.index(key) + 1

    def multiname(self, name, ns_set):
        key = (0x09, self.string(name), ns_set)
        if key not in self.multinames:
            self.multinames.append(key)
        return self.multinames.index(key) + 1

    # ---- methods ------------------------------------------------------------------------
    def method(self, code, max_stack, locals_=1, init_scope=1, max_scope=2, params=0):
        idx = len(self.methods)
        self.methods.append(u30(params) + u30(0) + b''.join(u30(0) for _ in range(params)) + u30(0) + b'\x00')
        self.bodies.append(u30(idx) + u30(max_stack) + u30(locals_ + params) + u30(init_scope) + u30(max_scope)
                           + u30(len(code)) + bytes(code) + u30(0) + u30(0))
        return idx

    def add_class(self, name_mn, super_mn, iinit, methods=(), sealed=False):
        """methods: [(name multiname, method index)] as instance method traits."""
        traits = b''
        for i, (mn, m) in enumerate(methods):
            traits += u30(mn) + b'\x01' + u30(0) + u30(m)    # Trait_Method, disp_id 0
        flags = 0x01 if sealed else 0x00
        self.instances.append(u30(name_mn) + u30(super_mn) + bytes([flags]) + u30(0) + u30(iinit)
                              + u30(len(methods)) + traits)
        cinit = self.method(b'\xd0\x30\x47', 1)
        self.classes.append(u30(cinit) + u30(0))
        return len(self.classes) - 1

    # ---- output -------------------------------------------------------------------------
    def build(self, class_defs):
        """class_defs: [(class index, class name multiname, super multiname)] in definition order."""
        init = bytearray(b'\xd0\x30')
        for ci, name_mn, super_mn in class_defs:
            init += b'\x65\x00' + b'\x60' + u30(super_mn) + b'\x58' + u30(ci) + b'\x68' + u30(name_mn)
        init += b'\x47'
        script_init = self.method(bytes(init), 2, 1, 0, 1)
        straits = b''.join(u30(name_mn) + b'\x04' + u30(i + 1) + u30(ci) for i, (ci, name_mn, _) in enumerate(class_defs))

        def pool(entries):
            return u30(len(entries) + 1 if entries else 0) + b''.join(entries)

        def strenc(s):
            b = s.encode('utf-8')
            return u30(len(b)) + b

        out = bytearray(struct.pack('<HH', 16, 46))
        out += pool([u30(i & 0xffffffff) for i in self.ints]) + pool([]) + pool([])
        out += pool([strenc(s) for s in self.strings])
        out += pool([bytes([k]) + u30(n) for k, n in self.namespaces])
        out += pool([u30(len(s)) + b''.join(u30(n) for n in s) for s in self.ns_sets])
        mns = []
        for m in self.multinames:
            if m[0] == 0x07:
                mns.append(b'\x07' + u30(m[1]) + u30(m[2]))
            else:
                mns.append(b'\x09' + u30(m[1]) + u30(m[2]))
        out += pool(mns)
        out += u30(len(self.methods)) + b''.join(self.methods)
        out += u30(0)
        out += u30(len(self.instances)) + b''.join(self.instances) + b''.join(self.classes)
        out += u30(1) + u30(script_init) + u30(len(class_defs)) + straits
        out += u30(len(self.bodies)) + b''.join(self.bodies)
        return bytes(out)


# ---- small code helpers ---------------------------------------------------------------------
def push_int(v):
    if -128 <= v <= 127:
        return b'\x24' + struct.pack('<b', v)          # pushbyte
    return b'\x25' + u30(v & 0xffff)                    # pushshort (u30, sign-extended 16 bit)


def push_string(abc, s):
    return b'\x2c' + u30(abc.string(s))
