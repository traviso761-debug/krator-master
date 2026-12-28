#!/usr/bin/env python3
"""GDScript lambdas that change a local of the function round them: the change is lost.

    python3 tools/check_gd_lambdas.py                   # fail on a finding not in tools/check_gd_lambdas_baseline.json
    python3 tools/check_gd_lambdas.py --list            # every finding, baselined or not, with its lines
    python3 tools/check_gd_lambdas.py --write-baseline  # lock in today's findings (after fixes)

A lambda has its own copy of each local it uses. `n += 1` in one changes the copy: the function never sees it, the next
call starts from the old value again, and a headless run says nothing. Six places had it on 2026-12-24: every person drawn
at Oidong's monastery had one seed (so had Esper's and Battered Port's crowds), the Hall of Decree's eight pillar colours
came out as one, and two test checks could not fail. An Array or a Dictionary is shared, so keep the value in one:

    var n := {"v": 0}
    var next := func() -> int:
        n["v"] += 1
        return n["v"]

or count on a list's own length. For a value the lambda only needs for itself, declare another local inside it.

A finding is, in a lambda, an assignment (= += -= ...) to a local, a parameter or a loop variable of a function or a lambda
round it, or to a part of one (`v.x = 1`, `v[0] = 1`) whose declaration starts with a value type (`: Vector3`, `:= Color(`).
Not seen: a part of a local whose declaration does not name its type (`var p := node.position`). Members are not captured,
so they are left alone. Godot 4.7 has the same rule as an editor warning (CONFUSABLE_CAPTURE_REASSIGNMENT).

It reads every .gd file in the repo (no engine, a few seconds). Key: '<file>: <local> in <function>()', so a line that moves
does not read as new. The ratchet is tools/ratchet.py: the known ones stay until they are fixed, a new one fails.
"""
import bisect, os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ratchet  # noqa: E402

ROOT = ratchet.ROOT
SKIP_DIRS = ('dist', 'shots', 'node_modules', 'archive')   # and every folder whose name starts with a dot

# `skip`: blanks, comments, and a line a backslash joins to the next. A string may run over lines
TOK = re.compile(r'''(?P<skip>[ \t\r\f\ufeff]+ | \#[^\n]* | \\[ \t]*\r?\n)
 | (?P<nl>\n)
 | (?P<str>r?(?: """(?:\\.|[^\\])*?""" | \'\'\'(?:\\.|[^\\])*?\'\'\' | "(?:\\.|[^"\\])*" | '(?:\\.|[^'\\])*' ))
 | (?P<name>[^\W\d]\w*)
 | (?P<num>\d[\w.]*)
 | (?P<op>\*\*= | <<= | >>= | [-+*/%&|^:=!<>]= | -> | .)''', re.X | re.S)
FUNC, FUNCTION = re.compile(r'\bfunc\b'), re.compile(r'^(?:static[ \t]+)?func[ \t]+\w', re.M)
ASSIGN = frozenset(('=', '+=', '-=', '*=', '/=', '%=', '**=', '&=', '|=', '^=', '<<=', '>>='))
OPEN, CLOSE = frozenset('([{'), frozenset(')]}')
VALUES = frozenset(('Vector2', 'Vector2i', 'Vector3', 'Vector3i', 'Vector4', 'Vector4i', 'Color', 'Rect2', 'Rect2i', 'AABB',
                    'Plane', 'Quaternion', 'Basis', 'Transform2D', 'Transform3D', 'Projection'))
END_OF_STATEMENT = frozenset(('\n', ';', ',', ':'))
END_OF_DECLARATION = frozenset(('\n', ';', ','))


class Reader:
    """One file, read by its blocks: which local belongs to which function is all it works out."""

    def __init__(self, text):
        self.text = text
        self.t = [(m.lastgroup, m.group(), m.start()) for m in TOK.finditer(text) if m.lastgroup != 'skip']
        self.t.append(('end', '', len(text)))
        self.t.append(('end', '', len(text)))   # (so looking one token ahead never runs off the list)
        self.nl = [m.start() for m in re.finditer('\n', text)]
        self.i = 0          # the cursor
        self.base = 0       # the indent of the block the cursor is in
        self.level = -1     # 0 in a function, 1 in a lambda in it, 2 in a lambda in that one
        self.scopes = []    # the open scopes, outermost first: (level, {local: (offset, is a value type)})
        self.fn = ''        # the function the cursor is in
        self.found = []     # [(line, local, function, line of its declaration)]

    def line_of(self, pos):
        return bisect.bisect_left(self.nl, pos) + 1

    def col(self, i):
        p = self.t[i][2]
        return p - (self.text.rfind('\n', 0, p) + 1)

    def bracket(self, i):
        """The index after the bracket that opens at i."""
        d = 0
        while self.t[i][0] != 'end':
            v = self.t[i][1]
            d += (v in OPEN) - (v in CLOSE)
            i += 1
            if d == 0:
                break
        return i

    def chain(self, i):
        """The index after the `.name` and `[...]` that start at i."""
        while self.t[i][1] in ('.', '['):
            i = self.bracket(i) if self.t[i][1] == '[' else i + 2
        return i

    def read(self):
        """The class level, line by line at any indent: functions, a property's set and get, and members whose value may
        hold a lambda."""
        t = self.t
        while t[self.i][0] != 'end':
            if t[self.i][0] == 'nl':
                self.i += 1
                continue
            self.base = self.col(self.i)
            self.annotations()
            if t[self.i][1] == 'static':
                self.i += 1
            v, after = t[self.i][1], t[self.i + 1][1]
            if v == 'func' or (v in ('set', 'get') and after in ('(', ':')):
                self.func()
            self.walk(('\n',))
            if t[self.i][0] not in ('nl', 'end'):
                self.i += 1       # a stray closing bracket: go on after it
        return self.found

    def annotations(self):
        while self.t[self.i][1] == '@':
            self.i += 2
            if self.t[self.i][1] == '(':
                self.i = self.bracket(self.i)

    def walk(self, stops):
        """Over one expression with its brackets and lambdas, to a token of `stops`, the bracket that closes round it or the end."""
        t = self.t
        while True:
            k, v, _ = t[self.i]
            if v in stops or v in CLOSE or k == 'end':
                return
            if v in OPEN:
                self.i += 1
                self.walk(())      # in brackets a new line, a comma and a colon end nothing
                self.i += t[self.i][0] != 'end'
            elif v == 'func':
                self.func()
            else:
                self.i += 1

    def func(self):
        """A function, a lambda, a set or a get, from its first word to the end of its body."""
        t = self.t
        name = t[self.i][1]
        self.i += 1
        if name == 'func':
            name = ''
            if t[self.i][0] == 'name':
                name = t[self.i][1]
                self.i += 1
        names = {}
        if t[self.i][1] == '(':
            self.i += 1
            while t[self.i][1] not in CLOSE and t[self.i][0] != 'end':
                if t[self.i][0] == 'name':
                    self.declare(names)
                    self.walk((',',))
                else:
                    self.i += 1    # a comma, a new line, the dots of `...rest`
            self.i += t[self.i][0] != 'end'
        if t[self.i][1] == '->':
            self.i = self.chain(self.i + 2)
        if t[self.i][1] != ':':
            return                 # an abstract function has no body
        self.i += 1
        self.level += 1
        if self.level == 0:
            self.fn = name or 'lambda'
        self.suite(names)
        self.level -= 1

    def declare(self, names):
        """The local whose name is at the cursor, into `names`; the cursor is left after the name."""
        _, name, pos = self.t[self.i]
        self.i += 1
        j = self.i
        if self.t[j][1] in (':', ':=', '='):
            j += 1
            while self.t[j][1] in ('-', '('):
                j += 1
        names[name] = (pos, j > self.i and self.t[j][1] in VALUES)

    def suite(self, names, match=False):
        """The block after a `:`, on the same line or indented under it, in a scope that starts with `names`. A lambda's
        block also ends at the comma or the bracket that ends the argument it is."""
        t = self.t
        self.scopes.append((self.level, names))
        outer, indent = self.base, None
        if t[self.i][0] != 'nl':
            self.line(match)
        else:
            while t[self.i][0] == 'nl':
                j = self.i
                while t[j][0] == 'nl':
                    j += 1
                c = self.col(j)
                if t[j][0] == 'end' or c < (outer + 1 if indent is None else indent):
                    break          # the cursor stays on the new line, which ends the statement round the block too
                if indent is None:
                    indent = self.base = c
                self.i = j
                self.line(match)
        self.base = outer
        self.scopes.pop()

    def line(self, match):
        """The statements of one line."""
        while True:
            self.annotations()
            self.branch() if match else self.statement()
            if self.t[self.i][1] != ';':
                return
            self.i += 1

    def branch(self):
        """A branch of a `match`: its patterns, the locals they bind (`var x`), its block."""
        start = self.i
        self.walk(('\n', ';', ':'))
        names = {self.t[j + 1][1]: (self.t[j + 1][2], False) for j in range(start, self.i) if self.t[j][1] == 'var'}
        if self.t[self.i][1] == ':':
            self.i += 1
            self.suite(names)

    def statement(self):
        t = self.t
        v = t[self.i][1]
        if v in ('var', 'const'):
            self.i += 1
            names = {}
            self.declare(names)
            self.walk(END_OF_DECLARATION)
            self.scopes[-1][1].update(names)    # known from the next statement on
            return
        names = {}
        if v == 'for':
            self.i += 1
            self.declare(names)
            while t[self.i][1] != 'in' and t[self.i][0] not in ('nl', 'end'):
                self.i += 1        # : its type
        else:
            self.assigned()
        self.walk(END_OF_STATEMENT)
        if t[self.i][1] == ':':
            self.i += 1
            self.suite(names, match=v == 'match')

    def assigned(self):
        """What the statement at the cursor assigns, when that is a local of a function round this lambda."""
        t = self.t
        kind, name, pos = t[self.i]
        if kind != 'name' or self.level < 1:
            return
        j = self.chain(self.i + 1)
        if t[j][1] not in ASSIGN:
            return
        for level, names in reversed(self.scopes):
            if name in names:
                at, value = names[name]
                if level != self.level and (value or j == self.i + 1):
                    self.found.append((self.line_of(pos), name, self.fn, self.line_of(at)))
                return


def lint(text):
    """[(line, local, function, line of the local's declaration)] for one file's text. A file whose every `func` opens a
    function at the margin (two in three) holds no lambda and is not read closely."""
    return Reader(text).read() if len(FUNC.findall(text)) > len(FUNCTION.findall(text)) else []


def sources():
    out = []
    for d, dirs, files in os.walk(ROOT):
        dirs[:] = [x for x in dirs if not x.startswith('.') and x not in SKIP_DIRS]
        out += [os.path.relpath(os.path.join(d, f), ROOT).replace(os.sep, '/') for f in files if f.endswith('.gd')]
    return sorted(out)


def main(argv):
    files = sources()
    findings, detail = {}, {}
    for f in files:
        with open(os.path.join(ROOT, f), encoding='utf-8', errors='replace') as fh:
            text = fh.read()
        found = lint(text)
        lines = text.split('\n') if found else ()
        for ln, name, fn, at in found:
            k = '%s: %s in %s()' % (f, name, fn)
            findings[k] = findings.get(k, 0) + 1
            detail.setdefault(k, []).append('line %d: %s   (declared on line %d)' % (ln, lines[ln - 1].strip()[:110], at))
    print('check_gd_lambdas: %d files' % len(files))
    code = ratchet.main('check_gd_lambdas', findings, argv, detail)
    if code:
        print('A lambda changes its own copy of a local, and the change is lost: keep the value in a Dictionary or an Array '
              '(the note at the top of tools/check_gd_lambdas.py)')
    return code


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
