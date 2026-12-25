#!/usr/bin/env python3
"""tools/check_gd_lambdas.py against the shapes a GDScript lambda takes: every line marked LOST is found, and no other.

The marks are Godot 4.7.2's own: with its warning CONFUSABLE_CAPTURE_REASSIGNMENT made an error it names these lines and no
others (2026-12-25; it also agreed with the check on a fault planted in each of 2,384 lambdas in the project's scripts).
`LOST-1` marks the line before its own (a comment cannot follow a backslash, and a statement counts at its first line).
"""
import io, os, re, shutil, sys, tempfile
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import check_gd_lambdas as C, ratchet  # noqa: E402

fails = []


def ok(name, cond, extra=''):
    print('%s  %s%s' % ('pass' if cond else 'FAIL', name, '' if cond or not extra else '  ' + str(extra)))
    if not cond:
        fails.append(name)


SHAPES = r'''extends RefCounted

signal done(n: int)
enum Kind { A = 1, B = 2 }
var member := 0
var spot := Vector3.ZERO
var hook := func() -> void: member += 1
var hooks := {
	"a": func() -> void: member += 1,
	"b": func() -> void:
		var out := 0
		var deep := func() -> void: out += 1   # LOST
		deep.call(),
}
var prop := 10:
	set(value):
		prop = value
		var fix := func() -> void:
			value = 0   # LOST
		fix.call()
	get:
		var g := 1
		var keep := func() -> void: g += 1   # LOST
		keep.call()
		return prop


class Inner:
	var total := 0

	func add(times: int) -> void:
		var n := 0
		for i in times:
			var f := func() -> void: n += 1   # LOST
			f.call()
		total += n


func run(f: Callable, _more = null, _again = null) -> Variant:
	return f.call()


func plain(limit: int, seen := false) -> Array[int]:
	var n := 0
	var text := """
not code, and one " in it:
func() -> void: n += 1
"""
	var one := func() -> void: n += 1   # LOST
	var block := func(a: int) -> Array[int]:
		n += a   # LOST
		var own := 0
		own += a
		if a > 2:
			own = 3
			n = own   # LOST
		elif a < 0: limit = 0   # LOST
		else:
			seen = not seen   # LOST
		return [own]
	one.call()
	n += 1
	block.call(n)
	return [n, limit, int(seen), text.length()]


func ops() -> int:
	var n := 1
	var f := func() -> void:
		n -= 1   # LOST
		n *= 2   # LOST
		n /= 2   # LOST
		n %= 7   # LOST
		n **= 2   # LOST
		n <<= 1   # LOST
		n >>= 1   # LOST
		n &= 7   # LOST
		n |= 8   # LOST
		n ^= 1   # LOST
		n = 3; n = 4   # LOST LOST
	var g := func() -> bool:
		return n == 1 or n <= 2 or n >= 3 or n != 4
	f.call()
	g.call()
	return n


func in_calls() -> int:
	var n := 0
	run(func() -> void: n += 1)   # LOST
	run(func() -> void: n += 1, 3)   # LOST
	run(func() -> void: n += 1, func() -> void: n += 2)   # LOST LOST
	run(func(member: int) -> int: return member, func() -> void: member = 2)
	run(func() -> void:
		n += 1   # LOST
	)
	run(func() -> void:
		n += 1   # LOST
		, 4)
	run(
		func() -> Array:
			n += 1   # LOST
			return [n, n],
		n)
	run(func() -> int:
			n += 1   # LOST
			return n, 5)
	run(func() -> void:
		run(func() -> void:
			n += 1))   # LOST
	n += 1
	var ops_by := {
		"a": func() -> void: n += 1,   # LOST
		"b": func() -> int:
			n += 1   # LOST
			return n,
		"c": 3,
	}
	var lua := {a = func() -> void: n = 1, b = 2}   # LOST
	n += ops_by.size() + lua.size()
	if [1, 2].any(func(x: int) -> bool: return x > n):
		n += 1
	for x: int in [3, 1].map(func(y: int) -> int: return y + n):
		n += x
	return n


func nested() -> int:
	var n := 0
	var f := func() -> int:
		var m := 0
		m += 1
		var g := func() -> void:
			m += 1   # LOST
			n += 1   # LOST
			var k := 0
			k += 1
		g.call()
		m += 1
		return m
	n += f.call()
	return n


func blocks(list: Array) -> int:
	var n := 0
	var f := func(kind: Variant) -> void:
		match kind:
			0: n += 1   # LOST
			1, 2:
				n += 2   # LOST
			"a", "b": n += 3   # LOST
			[var a, var b]:
				print(b)
				n = a   # LOST
			{"k": var v}: n = v   # LOST
			var other when other > 3:
				n = other   # LOST
			_:
				pass
		for i in 3: n += i   # LOST
		for i in 3:
			if i == 1: n += i   # LOST
			i += 1
		while n < 3: n += 1   # LOST
		while n < 6:
			n += 1   # LOST
	for item in list:
		f.call(item)
		var g := func() -> void:
			item = 0   # LOST
			list = []   # LOST
		g.call()
	return n


func layout(first: int,
		second: Array[int] = [1, 2],
		third := Vector3(1, 2, 3)) -> int:
	var n := 0; var m := 1
	var f := func(
			a := 1,
			b := [1, 2]) -> void:
# a comment at the margin ends nothing
		n += \
			a   # LOST-1
		m = (a +
	b.size())   # LOST-1
		var list := [
1, 2,
		]
		n = list.size()   # LOST
		first = 1   # LOST
		second = []   # LOST
		third = Vector3.ZERO   # LOST
	f.call()

	var h := func() -> void:

		n += 1   # LOST
		# the last line is a comment
	h.call()
	var s := "it's # not a comment"; var c := func() -> void: n += 1   # LOST
	var q := 'say "x"'
	var raw := r"\d+"
	c.call()
	return n + m + s.length() + q.length() + raw.length()


func parts(at: Vector3) -> float:
	var v := Vector3.ZERO
	var typed: Color = Color.RED
	var turned := -Vector2(1, 2)
	var xf := Transform3D()
	var d := {"v": Vector3.ZERO, "n": 0}
	var a := [0, Vector3.ZERO]
	var o := RefCounted.new()
	var who := Node3D.new()
	var f := func() -> void:
		v.x = 1.0   # LOST
		v[1] += 1.0   # LOST
		typed.r = 0.5   # LOST
		turned.x += 1.0   # LOST
		xf.origin.y += 1.0   # LOST
		xf.basis.x.z = 2.0   # LOST
		at.z -= 1.0   # LOST
		d["n"] += 1
		d.n += 1
		d["v"].x = 1.0
		a[0] += 1
		a[1].x = 2.0
		who.position.x = 3.0
		who.name = "x"
		spot.x += 1.0
		member += 1
		self.member += 1
		o = null   # LOST
		var w := Vector3.ZERO
		w.x += 1.0
	f.call()
	who.free()
	return v.x


func own_names(p: int) -> int:
	if p > 1:
		var late := 1
		late += 1
	var f := func(p2: int, count := 0) -> int:
		p2 += 1
		count += 1
		for i in 3:
			i += 1
		return p2 + count
	return f.call(p)


func named() -> int:
	var n := 0
	var f := func counter(by: int) -> void:
		n += by   # LOST
	f.call(2)
	done.connect(func(k: int) -> void: n = k, CONNECT_ONE_SHOT)   # LOST
	done.emit(3)
	return n


static func fixed() -> int:
	var n := 0
	var f := func() -> void:
		@warning_ignore("unused_variable")
		var unused := 1
		n += 1   # LOST
	f.call()
	return n


func one_line() -> Callable: var n := 0; return func() -> void: n += 1   # LOST
'''


# ---- every shape, line by line
L = SHAPES.split('\n')
want = Counter()
for i, ln in enumerate(L, 1):
    for back in re.findall(r'LOST(-\d)?', ln.partition('#')[2]):
        want[i + int(back or 0)] += 1
got = Counter(line for line, _, _, _ in C.lint(SHAPES))
for i in sorted(set(want) | set(got)):
    if want[i] != got[i]:
        ok('line %d of the shapes: %s' % (i, L[i - 1].strip()[:80]), False, 'marked %d, found %d' % (want[i], got[i]))
ok('the shapes: %d lost assignments found, and nothing else' % sum(want.values()), want == got)

# ---- the faults of 2026-12-24, each with its fix
SEEDS = """
func pool() -> void:
	var specs: Array[Dictionary] = []
	var sd := 9100
	var mk := func(id: String) -> Dictionary:
		%s
		return {"id": id, "seed": %s}
	specs.append(mk.call("a"))
"""
ok('the seeds counted in the lambda', C.lint(SEEDS % ('sd += 41', 'sd')) == [(6, 'sd', 'pool', 4)], C.lint(SEEDS % ('sd += 41', 'sd')))
ok('...and counted on the list', C.lint(SEEDS % ('pass', '9100 + 41 * (specs.size() + 1)')) == [])
FLAG = """
func test() -> bool:
	var finite %s
	run(func(q: Quaternion) -> void:
		%s = %s and q.is_finite())
	return %s
"""
ok('a flag noted in the lambda', [x[:2] for x in C.lint(FLAG % (':= true', 'finite', 'finite', 'finite'))] == [(5, 'finite')])
ok('...and kept in a Dictionary', C.lint(FLAG % (':= {"ok": true}', 'finite["ok"]', 'finite["ok"]', 'finite["ok"]')) == [])
ok('a part of an untyped vector', [x[1] for x in C.lint('func f():\n\tvar v = Vector3()\n\tvar g = func(): v.x = 1.0\n')] == ['v'])
ok('a text cut off in the middle ends the reading', all(isinstance(C.lint(SHAPES[:n]), list) for n in range(0, len(SHAPES), 97)))
ok('...and in a signature inside a signature', C.lint('func a(b := func(') == [])

# ---- the run: a new one fails, a known one does not, a fixed one can leave the baseline
FAULT = 'func a() -> void:\n\tvar n := 0\n\tvar f := func() -> void: n += 1\n\tf.call()\n'
tmp, old = tempfile.mkdtemp(prefix='krator-lambdas-'), (C.ROOT, ratchet.ROOT)


def put(rel, text):
    os.makedirs(os.path.dirname(os.path.join(tmp, rel)), exist_ok=True)
    with open(os.path.join(tmp, rel), 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(text)


def run(*argv):
    out, sys.stdout = sys.stdout, io.StringIO()
    try:
        return C.main(list(argv)), sys.stdout.getvalue()
    finally:
        sys.stdout = out


try:
    C.ROOT = ratchet.ROOT = tmp
    put('tools/readme.txt', '')
    put('godot/town/a.gd', FAULT)
    put('godot/.godot/cache.gd', FAULT)
    code, out = run()
    ok('a new fault fails, by file, local, function and line', code == 1 and 'godot/town/a.gd: n in a()' in out and 'line 3: ' in out, out)
    ok('...and says what to do', 'a Dictionary or an Array' in out)
    ok("the engine's own folder is not read", '1 files' in out and '.godot' not in out, out)
    run('--write-baseline')
    ok('a known one passes', run()[0] == 0)
    put('godot/town/a.gd', '\n\n' + FAULT)
    ok('...and still does when its line moves', run()[0] == 0)
    put('core/b.gd', FAULT)
    code, out = run()
    ok('a second one in another file fails', code == 1 and 'FAIL  core/b.gd: n in a()' in out and 'FAIL  godot' not in out, out)
    put('core/b.gd', FAULT.replace('n := 0', 'n := {"v": 0}').replace('n += 1', 'n["v"] += 1'))
    put('godot/town/a.gd', 'func a() -> void:\n\tpass\n')
    code, out = run()
    ok('both fixed: passes, and says the baseline can shrink', code == 0 and '1 keys shrank' in out, out)
finally:
    C.ROOT, ratchet.ROOT = old
    shutil.rmtree(tmp, ignore_errors=True)

print('%d failed' % len(fails))
sys.exit(1 if fails else 0)
