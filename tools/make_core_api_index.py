#!/usr/bin/env python3
"""docs/CORE-API-INDEX.md: every exported K* global of core/ and the interiors kit, and every Godot class of godot/krator/,
with its public method signatures, the file that defines it and one file that uses it (HANDOFF-SKILLS-AND-EFFICIENCY-2026-12-12.md E2).

    python tools/make_core_api_index.py            # write docs/CORE-API-INDEX.md
    python tools/make_core_api_index.py --check    # exit 1 if the file is out of date (writes nothing)
    python tools/make_core_api_index.py --stdout   # print it instead of writing it
    python tools/make_core_api_index.py --self-test

A static scan: no node, no network, nothing is run. It reads
  core/**/*.js and kits/interiors/src/*.js  (test-*.js, tests/, example/, dist/, *demo/ and lab/ define nothing; they
                                            still count as users)
  godot/krator/**/*.gd
Comments, strings and regex literals are blanked first (a regex-based lexer, about 6 s for the whole scan); brackets are
then matched on what is left.

JS: a global is a name K[A-Z]... (or Krator...) made by `root|global|globalThis|window|self|this.KFOO = ...`, or by a
`var|let|const KFOO =`, `function KFOO(` or `class KFOO` at column 0 (fragments are concatenated into one page script).
Its methods are the function members of the value: an object literal (`name: localFn` resolved to the file's own
`function localFn(...)`, `name(a, b) {`, arrows, shorthand), an IIFE's or a factory's last `return`, Object.assign/freeze
arguments, a local object (`root.KAUDIO = api`) with every `api.name = fn` made on it, and every `KFOO.name = ...` /
`alias.name = ...` where the file bound `alias = [root.]KFOO` (or an IIFE parameter: `(function (IX) {...})(KratorInteriors)`).
An alias holds only when its name is bound once in the file. Globals with no function at all (data tables, constants) are
left out; so is the UMD factory form (`(function (root, factory) {...})(this, function () {...})`).
GDScript: `class_name` and every column-0 `func` / `static func` not starting with `_` (inner classes are not read).

Signatures are parameter names only: defaults and types are dropped (`p?` marks a parameter with a default), a destructured
parameter longer than 24 characters is shown as `{...}`, and `...` at the end means the body reads `arguments`.
The user of a global (or a Godot script) is the first file, in sort order, outside the defining files that names it
(git grep over the repo's *.js / *.gd / *.tscn sources, dist/ and tex/ excluded), non-test files first and core/,
kits/interiors/src/ and godot/krator/ before the rest of the repo. One user per global or script, not per method: a user per
method made the file twice as large. The output is sorted and carries no date, so two runs give the same bytes.
"""
import os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = 'docs/CORE-API-INDEX.md'
JS_SPECS = ['core/*.js', 'kits/interiors/src/*.js']
GD_SPECS = ['godot/krator/*.gd']
# where users are looked for (git pathspecs); built bundles and texture packs are not sources
USE_SPECS = ['*.js', '*.gd', '*.tscn', ':!**/dist/**', ':!**/tex/**', ':!**/node_modules/**', ':!**/vendor/**', ':!archive/**']
SCOPES = r'(?:root|global|globalThis|window|self|this)'
KNAME = r'K(?:[A-Z]|rator)[\w$]*'
# node entry points, tools, demo and lab pages, tests and examples use the globals; they do not define them
NOT_DEFINER = re.compile(r'(^|/)(test-[^/]*|test_[^/]*|(?:tests?|example|dist|underground|\w*demo|lab)/.*)$')
TEST_FILE = re.compile(r'(^|/)(tests?/|test[-_])')
SCAN_ROOTS = ('core/', 'kits/interiors/src/', 'godot/krator/')

# ---------------------------------------------------------------- JS: strip comments, strings and regex literals

_STRIP = re.compile(r'''
   (?P<lc>//[^\n]*)
 | (?P<bc>/\*.*?\*/)
 | (?P<s>"(?:[^"\\\n]|\\.)*"|'(?:[^'\\\n]|\\.)*')
 | (?P<t>`(?:[^`\\]|\\.)*`)
 | (?P<re>(?:(?<=[=(,:;!&|?{}\[~+\-*%<>^\n])|(?<=\breturn)|(?<=\btypeof))[ \t]*/(?![*/])(?:[^\\/\[\n]|\\.|\[(?:[^\]\\\n]|\\.)*\])+/[a-z]*)
''', re.S | re.X)
_KEYLIKE = re.compile(r'^[\w$.\-]{1,40}$')


def strip_js(text):
    """The code of `text` with comments blanked, strings reduced to "" (or kept when they look like a key) and regexes to 0."""
    def sub(m):
        k = m.lastgroup
        if k == 'lc':
            return ' '
        if k == 'bc':
            return '\n' * m.group().count('\n') or ' '
        if k == 's':
            body = m.group()[1:-1]
            return '"%s"' % body if _KEYLIKE.match(body) else '""'
        if k == 't':
            return '""'
        return ' 0'
    return _STRIP.sub(sub, text)


_OPEN = {'(': ')', '[': ']', '{': '}'}
_BRK = re.compile(r'[()\[\]{}]')


class Src:
    """A stripped JS file with lazy bracket matching."""

    def __init__(self, path, text):
        self.path, self.t = path, text
        self._match = None

    def close(self, i):
        """Index of the bracket matching the opening bracket at i (len(text) when unbalanced)."""
        if self._match is None:
            m, st = {}, []
            for b in _BRK.finditer(self.t):
                c, p = b.group(), b.start()
                if c in _OPEN:
                    st.append(p)
                elif st:
                    m[st.pop()] = p
            self._match = m
        return self._match.get(i, len(self.t))


def split_top(s):
    """Split s at its top-level commas."""
    out, depth, start = [], 0, 0
    for i, c in enumerate(s):
        if c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
        elif c == ',' and depth == 0:
            out.append(s[start:i])
            start = i + 1
    out.append(s[start:])
    return [x.strip() for x in out if x.strip()]


def norm_params(raw, gd=False):
    """'a, b = 3, {x, y}' -> 'a,b?,{x,y}'; GDScript types dropped."""
    out = []
    if gd:
        raw = re.sub(r'#[^\n]*', '', raw)
    for p in split_top(raw.replace('\n', ' ')):
        opt = False
        if gd:
            p = p.split('#')[0].strip()
            if ':=' in p:
                p, opt = p.split(':=')[0], True
            elif '=' in p:
                p, opt = p.split('=')[0], True
            p = p.split(':')[0].strip()
        else:
            depth, cut = 0, None
            for i, c in enumerate(p):
                if c in '([{':
                    depth += 1
                elif c in ')]}':
                    depth -= 1
                elif c == '=' and depth == 0 and p[i + 1:i + 2] != '>' and p[i - 1:i] not in '=!<>':
                    cut = i
                    break
            if cut is not None:
                p, opt = p[:cut], True
            p = re.sub(r'\s+', '', p)
            if p[:1] in '{[' and len(p) > 24:
                p = p[0] + '...' + ('}' if p[0] == '{' else ']')
        if p:
            out.append(p + ('?' if opt else ''))
    return ','.join(out)


_FUNC_AT = re.compile(r'\s*(?:async\s+)?function\b\s*\*?\s*[\w$]*\s*\(')
_ARROW1 = re.compile(r'\s*(?:async\s+)?([\w$]+)\s*=>')
_ARGS = re.compile(r'\barguments\b')


def func_at(S, i):
    """If a function expression starts at i: (params, body_start, body_end) else None."""
    t = S.t
    m = _FUNC_AT.match(t, i)
    if m:
        po = m.end() - 1
        pc = S.close(po)
        bo = t.find('{', pc)
        return norm_params(t[po + 1:pc]), bo, (S.close(bo) if bo >= 0 else pc)
    m = re.compile(r'\s*(?:async\s*)?\(').match(t, i)
    if m:
        po = m.end() - 1
        pc = S.close(po)
        a = re.compile(r'\s*=>\s*').match(t, pc + 1)
        if a:
            b = a.end()
            be = S.close(b) if t[b:b + 1] == '{' else b
            return norm_params(t[po + 1:pc]), b, be
        return None
    m = _ARROW1.match(t, i)
    if m:
        b = m.end()
        return m.group(1), b, (S.close(b) if t[b:b + 1] == '{' else b)
    return None


def sig(S, params, bo, be):
    if bo is not None and be > bo and _ARGS.search(S.t, bo, be):
        params = (params + ',...') if params else '...'
    return params


class JsFile:
    def __init__(self, path, raw):
        self.S = S = Src(path, strip_js(raw))
        t = S.t
        self.funcs, self.fbody, self.objs, self.aliases = {}, {}, {}, {}
        lines_at = lambda p: p - t.rfind('\n', 0, p)
        cand = {}
        for m in re.finditer(r'\bfunction\s*\*?\s*([\w$]+)\s*\(', t):
            cand.setdefault(m.group(1), []).append((lines_at(m.start()), m.start(), m.start()))
        for m in re.finditer(r'(?<![\w$.])([\w$]+)\s*=\s*(?=(?:async\s+)?(?:function\b|\(|[\w$]+\s*=>))', t):
            cand.setdefault(m.group(1), []).append((lines_at(m.start()), m.start(), m.end()))
        for name, lst in cand.items():
            for _, _, at in sorted(lst):
                f = func_at(S, at) if not t.startswith('function', at) else None
                if t.startswith('function', at):
                    po = t.index('(', at)
                    pc = S.close(po)
                    bo = t.find('{', pc)
                    f = (norm_params(t[po + 1:pc]), bo, S.close(bo) if bo >= 0 else pc)
                if f:
                    self.funcs[name] = sig(S, *f)
                    self.fbody[name] = (f[1], f[2])
                    break
        for m in re.finditer(r'(?<![\w$.])(?:var|let|const)\s+([\w$]+)\s*=\s*\{', t):
            self.objs.setdefault(m.group(1), m.end() - 1)
        decls = {}
        for m in re.finditer(r'(?<![\w$.])(?:(?:var|let|const)\s+|,\s*)([\w$]+)\s*=(?![=>])', t):
            decls[m.group(1)] = decls.get(m.group(1), 0) + 1
        al = {}
        for m in re.finditer(r'(?<![\w$.])(?:(?:var|let|const)\s+|,\s*)([\w$]+)\s*=\s*\(?\s*(?:%s\s*\.\s*)?(%s)\s*([;,)|=}\n]|&&)' % (SCOPES, KNAME), t):
            if m.group(1) != m.group(2) and not t.startswith('==', m.end() - 1):
                al.setdefault(m.group(1), set()).add(m.group(2))
        # the local object a global is made from: var K = {...}; ... root.KHOOK = K;  (K.add = ... are KHOOK's)
        for m in re.finditer(r'(?<![\w$.])%s\s*\.\s*(%s)\s*=\s*([\w$]+)\s*[;,)}\n]' % (SCOPES, KNAME), t):
            if m.group(2) != m.group(1):
                al.setdefault(m.group(2), set()).add(m.group(1))
        # an IIFE's parameter: (function (IX) { IX.normRoom = function ... })(KratorInteriors);
        for m in re.finditer(r'\(\s*(?:function\b\s*[\w$]*\s*\(([^)]*)\)|\(([^)]*)\)\s*=>)\s*\{', t):
            bo = m.end() - 1
            a = re.compile(r'\s*\)?\s*\(([^()]*)\)').match(t, S.close(bo) + 1)
            if not a:
                continue
            params = [p.strip() for p in (m.group(1) if m.group(1) is not None else m.group(2)).split(',')]
            for p, arg in zip(params, split_top(a.group(1))):
                k = re.fullmatch(r'(?:%s\s*\.\s*)?(%s)' % (SCOPES, KNAME), arg)
                if k and re.fullmatch(r'[\w$]+', p) and p != k.group(1):
                    al.setdefault(p, set()).add(k.group(1))
        # an alias holds only when its name is bound once in the file (a `var K` in two functions is two names)
        for a, ns in al.items():
            if len(ns) == 1 and decls.get(a, 0) <= 1:
                self.aliases[a] = next(iter(ns))

    # -- value of an assignment
    def value(self, i, depth=0, rec=0, lo=0, hi=None):
        """('fn', sig) | ('obj', {name: sig}) | ('ns', None) | None for the expression at i.
        depth: nesting of object members (0 = the global itself); rec: recursion guard; lo..hi: the scope a local name is
        looked up in (an IIFE's or a factory's body; the whole file by default)."""
        S, t = self.S, self.S.t
        if rec > 10:
            return None
        hi = len(t) if hi is None else hi
        m = re.compile(r'\s*(?:%s\s*\.\s*)?%s\s*=(?![=>])' % (SCOPES, KNAME)).match(t, i)
        while m:   # chained: root.KA = root.KA || {}; var KH = root.KH = {...}
            i = m.end()
            m = re.compile(r'\s*(?:%s\s*\.\s*)?%s\s*=(?![=>])' % (SCOPES, KNAME)).match(t, i)
        j = i + (len(t[i:i + 400]) - len(t[i:i + 400].lstrip()))
        c = t[j:j + 1]
        if t.startswith('class', j):
            bo = t.find('{', j)
            return ('obj', self.class_body(bo))
        f = func_at(S, j)
        if f:
            return ('fn', sig(S, *f))
        if c == '{':
            return ('obj', self.object(j, depth, rec, lo, hi))
        if c == '(':
            iife = re.compile(r'\(\s*(?:function\b\s*[\w$]*\s*\([^)]*\)|\([^)]*\)\s*=>)\s*\{').match(t, j)
            if iife:
                bo = iife.end() - 1
                return self.ret_value(bo, S.close(bo), depth, rec + 1) or ('ns', None)
            return self.value(j + 1, depth, rec + 1, lo, hi)
        m = re.compile(r'Object\s*\.\s*(?:assign|freeze)\s*\(').match(t, j)
        if m:
            po = m.end() - 1
            res = {}
            for a in split_top(t[po + 1:S.close(po)]):
                k = t.find(a, po)
                v = self.value(k, depth, rec + 1, lo, hi) if k >= 0 else None
                if v and v[0] == 'obj':
                    res.update(v[1])
            return ('obj', res)
        m = re.compile(r'([\w$]+)\s*\(').match(t, j)
        if m and m.group(1) in self.fbody and not re.fullmatch(KNAME, m.group(1)):   # a factory: var D = create();
            bo, be = self.fbody[m.group(1)]
            return self.ret_value(bo, be, depth, rec + 1)
        m = re.compile(r'(?:%s\s*\.\s*)?([\w$]+)\s*(?![\w$.(\[])' % SCOPES).match(t, j)
        if m:
            name = m.group(1)
            if name in self.funcs:
                return ('fn', self.funcs[name])
            # a local object (root.KAUDIO = api; root.KHAZ = KHAZ with the file's own `var KHAZ = {...}`)
            mem = self.local_members(name, depth, rec + 1, lo, hi, j)
            if mem:
                return ('obj', mem)
            if re.fullmatch(KNAME, name) or name in self.aliases:
                return ('ns', None)
        return None

    def local_members(self, name, depth, rec, lo, hi, at=None):
        """Function members of the local object `name` within lo..hi: its declaration's value, every later
        `name.m = fn`, and Object.assign(name, {...})."""
        t = self.S.t
        if rec > 10:
            return {}
        at = hi if at is None else at
        res = {}
        n = re.escape(name)
        ds = list(re.compile(r'(?<![\w$.])(?:var|let|const)\s+%s\s*=(?![=>])' % n).finditer(t, lo, hi))
        before = [d for d in ds if d.start() < at]
        m = before[-1] if before else (ds[0] if ds else None)   # the declaration nearest before the use
        if m:
            v = self.value(m.end(), depth, rec + 1, lo, hi)
            if v and v[0] == 'obj':
                res.update(v[1])
        for m in re.compile(r'(?<![\w$.])%s\s*\.\s*([\w$]+)\s*=(?![=>])' % n).finditer(t, lo, hi):
            v = self.value(m.end(), depth + 1, rec + 1, lo, hi) if depth < 2 else None
            if v and v[0] == 'fn':
                res[m.group(1)] = v[1]
            elif v and v[0] == 'obj' and depth == 0:
                for k, s in v[1].items():
                    if '.' not in k:
                        res[m.group(1) + '.' + k] = s
        for m in re.compile(r'Object\s*\.\s*assign\s*\(\s*%s\s*,' % n).finditer(t, lo, hi):
            po = t.index('(', m.start())
            for a in split_top(t[po + 1:self.S.close(po)])[1:]:
                k = t.find(a, po)
                v = self.value(k, depth, rec + 1, lo, hi) if k >= 0 else None
                if v and v[0] == 'obj':
                    res.update(v[1])
        return res

    def object(self, o, depth=0, rec=0, lo=0, hi=None):
        """{member: sig} of the function members of the object literal at o (one level of nesting as 'a.b')."""
        S, t = self.S, self.S.t
        e = S.close(o)
        res = {}
        pos = o + 1
        for part in split_top(t[o + 1:e]):
            k = t.find(part, pos)
            if k < 0:
                continue
            pos = k + len(part)
            m = re.match(r'(?:async\s+)?\*?\s*([\w$]+|"[\w$.\-]+")\s*\(', part)
            if m and not re.match(r'(?:get|set)\s', part):
                name = m.group(1).strip('"')
                po = k + m.end() - 1
                pc = S.close(po)
                bo = t.find('{', pc)
                res[name] = sig(S, norm_params(t[po + 1:pc]), bo, S.close(bo) if bo >= 0 else pc)
                continue
            m = re.match(r'([\w$]+|"[\w$.\-]+")\s*:', part)
            if m:
                name = m.group(1).strip('"')
                v = self.value(k + m.end(), depth + 1, rec + 1, lo, hi) if depth < 2 else None
                if v and v[0] == 'fn':
                    res[name] = v[1]
                elif v and v[0] == 'obj' and depth == 0:
                    for sub, s in v[1].items():
                        if '.' not in sub:
                            res[name + '.' + sub] = s
                continue
            m = re.fullmatch(r'([\w$]+)', part)
            if m and m.group(1) in self.funcs:
                res[m.group(1)] = self.funcs[m.group(1)]
        return res

    def class_body(self, o):
        S, t = self.S, self.S.t
        e = S.close(o)
        res, i = {}, o + 1
        rx = re.compile(r'\s*(?:static\s+)?(?:async\s+)?\*?\s*([\w$]+)\s*\(')
        while i < e:
            m = rx.match(t, i)
            if m and m.group(1) not in ('if', 'for', 'while', 'switch', 'get', 'set'):
                po = m.end() - 1
                pc = S.close(po)
                bo = t.find('{', pc)
                be = S.close(bo) if bo >= 0 else pc
                name = 'new' if m.group(1) == 'constructor' else m.group(1)
                res[name] = sig(S, norm_params(t[po + 1:pc]), bo, be)
                i = be + 1
                continue
            nxt = [p for p in (t.find(';', i), t.find('{', i), t.find('\n', i)) if p >= 0]
            p = min(nxt) if nxt else e
            i = (S.close(p) + 1) if t[p:p + 1] == '{' else p + 1
        return res

    def ret_value(self, bo, be, depth, rec):
        """The value a function body (bo..be, its braces) returns: its last top-level `return` that gives an object or
        a function (an early `if (!x) return null;` is skipped). Local names resolve within the body."""
        S, t = self.S, self.S.t
        if bo < 0 or t[bo:bo + 1] != '{':
            return None
        rets, i = [], bo + 1
        rx = re.compile(r'[(\[{]|\breturn\b')
        while i < be:
            m = rx.search(t, i, be)
            if not m:
                break
            if m.group() == 'return':
                rets.append(m.end())
                i = m.end()
            else:
                i = S.close(m.start()) + 1
        for r in reversed(rets):
            v = self.value(r, depth, rec + 1, bo, be)
            if v and v[0] in ('obj', 'fn'):
                return v
        return None

    # -- the file's definitions
    def scan(self, nsdefs):
        """Fill nsdefs[name] -> {path: {member: sig}} plus '' -> callable sig."""
        t = self.S.t
        path = self.S.path

        def put(name, member, s):
            d = nsdefs.setdefault(name, {}).setdefault(path, {})
            if member is None:
                return
            d[member] = s

        def define(name, at):
            v = self.value(at)
            put(name, None, None)
            if not v:
                return
            if v[0] == 'fn':
                put(name, '()', v[1])
            elif v[0] == 'obj':
                for k, s in v[1].items():
                    put(name, k, s)

        for m in re.finditer(r'(?<![\w$.])%s\s*\.\s*(%s)\s*=(?![=>])' % (SCOPES, KNAME), t):
            define(m.group(1), m.end())
        for m in re.finditer(r'^(?:var|let|const)\s+(%s)\s*=(?![=>])' % KNAME, t, re.M):
            v = re.compile(r'\s*\(?\s*(?:%s\s*\.\s*)?%s\s*[;,)\n]' % (SCOPES, KNAME)).match(t, m.end())
            if not v:   # `const KR = root.KRAND;` is an alias, not a definition
                define(m.group(1), m.end())
        for m in re.finditer(r'^(%s)\s*=(?![=>])' % KNAME, t, re.M):
            define(m.group(1), m.end())
        for m in re.finditer(r'^(?:async\s+)?function\s+(%s)\s*\(' % KNAME, t, re.M):
            put(m.group(1), '()', self.funcs.get(m.group(1), ''))
        for m in re.finditer(r'^class\s+(%s)\b[^{]*\{' % KNAME, t, re.M):
            put(m.group(1), None, None)
            for k, s in self.class_body(m.end() - 1).items():
                put(m.group(1), k, s)
        # members added later: KFOO.name = ..., root.KFOO.name = ..., alias.name = ...
        rx = re.compile(r'(?<![\w$.])(?:%s\s*\.\s*)?([\w$]+)\s*\.\s*([\w$]+)\s*=(?![=>])' % SCOPES)
        for m in rx.finditer(t):
            base, member = m.group(1), m.group(2)
            ns = self.aliases.get(base) or (base if re.fullmatch(KNAME, base) else None)
            if not ns or member == 'prototype':
                continue
            v = self.value(m.end())
            if v and v[0] == 'fn':
                put(ns, member, v[1])
            elif v and v[0] == 'obj':
                for k, s in v[1].items():
                    if '.' not in k:
                        put(ns, member + '.' + k, s)
        for m in re.finditer(r'Object\s*\.\s*assign\s*\(\s*(?:%s\s*\.\s*)?([\w$]+)\s*,' % SCOPES, t):
            base = m.group(1)
            ns = self.aliases.get(base) or (base if re.fullmatch(KNAME, base) else None)
            if not ns:
                continue
            po = t.index('(', m.start())
            for a in split_top(t[po + 1:self.S.close(po)])[1:]:
                k = t.find(a, po)
                v = self.value(k) if k >= 0 else None
                if v and v[0] == 'obj':
                    for kk, s in v[1].items():
                        put(ns, kk, s)


# ---------------------------------------------------------------- GDScript

_GD_FUNC = re.compile(r'^(static\s+)?func\s+([A-Za-z]\w*)\s*\(', re.M)


def scan_gd(path, text):
    """(class_name or None, {name: (sig, static)})"""
    cn = re.search(r'^class_name\s+(\w+)', text, re.M)
    funcs = {}
    for m in _GD_FUNC.finditer(text):
        name = m.group(2)
        po = m.end() - 1
        depth, i = 0, po
        while i < len(text):
            c = text[i]
            if c == '(':
                depth += 1
            elif c == ')':
                depth -= 1
                if depth == 0:
                    break
            elif c == '#':
                i = text.find('\n', i) - 1 if text.find('\n', i) >= 0 else len(text)
            i += 1
        funcs.setdefault(name, (norm_params(text[po + 1:i], gd=True), bool(m.group(1))))
    return (cn.group(1) if cn else None), funcs


# ---------------------------------------------------------------- users

def git(*args):
    r = subprocess.run(['git'] + list(args), cwd=ROOT, capture_output=True, text=True, encoding='utf-8', errors='replace')
    if r.returncode not in (0, 1):
        raise SystemExit('git %s failed: %s' % (' '.join(args[:2]), r.stderr.strip()))
    return r.stdout


def rank(p):
    """Sort key of a candidate user: non-test before test, the scanned roots before the rest, then the path."""
    return (bool(TEST_FILE.search(p)), not p.startswith(SCAN_ROOTS), p)


def grep_pairs(pattern, specs=USE_SPECS):
    """{path: set(match)} for a git grep -o -E over the working tree."""
    out = {}
    for line in git('grep', '-o', '-I', '-E', pattern, '--', *specs).splitlines():
        p, _, m = line.partition(':')
        out.setdefault(p, set()).add(m)
    return out


def first_user(paths, exclude):
    c = [p for p in paths if p not in exclude]
    return min(c, key=rank) if c else None


# ---------------------------------------------------------------- build the index

def ls(specs):
    return sorted(p for p in git('ls-files', '--', *specs).splitlines() if p)


def read(p):
    with open(os.path.join(ROOT, p), 'rb') as fh:
        b = fh.read()
    if b.startswith(b'version https://git-lfs'):
        return ''
    return b.decode('utf-8', errors='replace')


def collect():
    nsdefs, files = {}, {}
    for p in ls(JS_SPECS):
        if NOT_DEFINER.search(p) or not os.path.isfile(os.path.join(ROOT, p)):
            continue
        jf = JsFile(p, read(p))
        files[p] = jf
        jf.scan(nsdefs)
    # drop globals with no function anywhere (data tables, constants)
    nsdefs = {n: d for n, d in nsdefs.items() if any(d[p] for p in d)}
    gd = {}
    for p in ls(GD_SPECS):
        if os.path.isfile(os.path.join(ROOT, p)):
            cn, funcs = scan_gd(p, read(p))
            funcs = {k: v for k, v in funcs.items() if not k.startswith('_')}
            if funcs or cn:
                gd[p] = (cn, funcs)
    return nsdefs, files, gd


def js_users(nsdefs):
    """{global: its first user outside its own files}"""
    names = sorted(nsdefs)
    by_ns = {}
    for p, ms in grep_pairs(r'\b(%s)\b' % '|'.join(re.escape(n) for n in names)).items():
        for m in ms:
            by_ns.setdefault(m, set()).add(p)
    return {n: first_user(by_ns.get(n, ()), set(nsdefs[n])) for n in names}


def gd_users(gd):
    """{script: its first user}: a file that names its class_name or its res:// path (scenes and resources included)"""
    classes = sorted(re.escape(cn) for cn, _ in gd.values() if cn)
    paths = sorted(re.escape(p[len('godot/'):]) for p in gd)
    mention = {}
    rx = r'\b(%s)\b|(%s)' % ('|'.join(classes), '|'.join(paths))
    for p, ms in grep_pairs(rx, ['*.gd', '*.tscn', '*.tres', '*.cfg', ':!**/addons/**']).items():
        for m in ms:
            mention.setdefault(m, set()).add(p)
    out = {}
    for p, (cn, _) in gd.items():
        users = set(mention.get(p[len('godot/'):], ()))
        if cn:
            users |= mention.get(cn, set())
        out[p] = first_user(users, {p})
    return out


def items_line(prefix, items):
    return ('- ' + prefix + ', '.join(items)) if items else None


def render(nsdefs, ns_user, gd, gd_user):
    L = []
    nm = sum(len(m) for d in nsdefs.values() for m in d.values())
    ngf = sum(len(f) for _, f in gd.values())
    L.append('# Core API index')
    L.append('')
    L.append('Generated by `python tools/make_core_api_index.py`; do not edit by hand (`--check` says whether it is current). '
             'Scanned: `core/**/*.js` and `kits/interiors/src/*.js` (%d K* globals, %d methods), `godot/krator/**/*.gd` '
             '(%d scripts, %d public funcs).' % (len(nsdefs), nm, len(gd), ngf))
    L.append('')
    L.append('Grep it by name (`grep -A3 "^### KRAND" docs/CORE-API-INDEX.md`) rather than reading it whole: it holds every '
             'signature (%d), so it is larger than the ~25 KB first aimed at.' % (nm + ngf))
    L.append('')
    L.append('Each `### NAME <- user` heading gives one file that uses NAME: the first in sort order outside the files that '
             'define it, non-tests and core/, kits/interiors/src/, godot/krator/ first (`-` = none found). Each `- file:` line '
             'lists what that file defines. Signatures are parameter NAMES as the source spells them: `p?` = has a default, '
             '`...` = the body reads `arguments`, `{...}` = a destructured parameter over 24 chars, `a.b(...)` = a method of '
             'a member object, `KFOO(...)` = the global is itself a function.')
    L.append('')
    L.append('Omitted, to stay small: parameter defaults and types, return types, `_private` names, getters, globals that '
             'hold no function (data tables, constants), members nested deeper than `a.b`, non-K globals (`BIO`, `SIM`, ...), '
             'and a user per method (one user per global or script). Arity traps read as written: `KRAND.fbm(x,y,z,o,seed)` '
             'against `KRAND.gfbm(x,z,o,seed)`.')
    L.append('')
    L.append('## JavaScript globals')
    for n in sorted(nsdefs):
        d = nsdefs[n]
        L.append('')
        L.append('### %s <- %s' % (n, ns_user.get(n) or '-'))
        for p in sorted(d):
            mem = d[p]
            items = []
            if '()' in mem:
                items.append('%s(%s)' % (n, mem['()']))
            items += ['%s(%s)' % (k, mem[k]) for k in sorted(m for m in mem if m != '()' and not m.split('.')[-1].startswith('_'))]
            line = items_line('%s: ' % p, items)
            if line:
                L.append(line)
    L.append('')
    L.append('## Godot classes and scripts (paths under godot/, as res:// sees them)')
    L.append('')
    L.append('A script without `class_name` is headed by its path (it is preloaded). `static:` lists the static funcs.')
    g = lambda p: p[len('godot/'):] if p and p.startswith('godot/') else (p or '-')
    for p in sorted(gd):
        cn, funcs = gd[p]
        L.append('')
        L.append('### %s <- %s' % (('%s %s' % (cn, g(p))) if cn else g(p), g(gd_user.get(p))))
        for static, prefix in ((True, 'static: '), (False, '')):
            line = items_line(prefix, ['%s(%s)' % (f, funcs[f][0]) for f in sorted(funcs) if funcs[f][1] == static])
            if line:
                L.append(line)
    return '\n'.join(L) + '\n'


def build():
    nsdefs, _, gd = collect()
    return render(nsdefs, js_users(nsdefs), gd, gd_users(gd))


# ---------------------------------------------------------------- self-test

def self_test():
    src = r'''
(function(root){
  function fbm(x,y,z,o,seed){var s='}{';return /[}{]/.test(s)?o:0;}   // a } in a comment
  function gfbm(x,z,o,seed){o=o==null?3:o;return 0;}
  var u01 = function (seed, i, salt) { return 0; };
  function hash(seed){return arguments.length;}
  root.KTEST={version:1,fbm:fbm,gfbm:gfbm,hash:hash,u01:u01,inline:function(a,{b,c}=d){},arrow:(p,q=2)=>p,
    one:v=>v,short(a,b){return a;},_hidden:function(){},sub:{deep:function(k){}}};
})(this);
(function(root){ var KS=root.KTEST; KS.added=function(m,n){}; KS.via=fbm2; function fbm2(a){} })(this);
var KOTHER = (function(){ function go(a){} return { go: go, stop: function(){} }; })();
var KDATA = { a: 1, b: [1, 2] };
'''
    nsdefs = {}
    jf = JsFile('core/x/01-test.js', src)
    jf.scan(nsdefs)
    got = nsdefs['KTEST']['core/x/01-test.js']
    want = {'fbm': 'x,y,z,o,seed', 'gfbm': 'x,z,o,seed', 'hash': 'seed,...', 'u01': 'seed,i,salt', 'inline': 'a,{b,c}?',
            'arrow': 'p,q?', 'one': 'v', 'short': 'a,b', 'added': 'm,n', 'via': 'a', 'sub.deep': 'k', '_hidden': ''}
    bad = {k: (got.get(k), v) for k, v in want.items() if got.get(k) != v}
    assert not bad, bad
    assert nsdefs['KOTHER']['core/x/01-test.js'] == {'go': 'a', 'stop': ''}, nsdefs['KOTHER']
    assert not any(nsdefs['KDATA'].values())
    cn, funcs = scan_gd('x.gd', 'class_name Foo\nstatic func bar(a: int, b := 2, c: float = 1.0) -> void:\n\tpass\n'
                                'func _priv():\n\tpass\nfunc baz(\n\tx: Vector3,  # the point\n\ty\n) -> int:\n\treturn 0\n')
    assert cn == 'Foo' and funcs['bar'] == ('a,b?,c?', True) and funcs['baz'] == ('x,y', False), funcs
    print('make_core_api_index self-test: ok')


def main(argv):
    if '--self-test' in argv:
        self_test()
        return 0
    text = build()
    data = text.encode('utf-8')
    path = os.path.join(ROOT, OUT)
    if '--stdout' in argv:
        sys.stdout.buffer.write(data)
        return 0
    if '--check' in argv:
        try:
            with open(path, 'rb') as fh:
                cur = fh.read()
        except OSError:
            cur = None
        if cur != data:
            print('%s is out of date: run python tools/make_core_api_index.py' % OUT)
            return 1
        print('%s is current (%d bytes)' % (OUT, len(data)))
        return 0
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as fh:
        fh.write(data)
    print('wrote %s (%d bytes)' % (OUT, len(data)))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
