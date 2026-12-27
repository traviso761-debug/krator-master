extends RefCounted
## THE LONG PASSAGE (2026-12-24): a hundred and twenty metres between the guests' rooms and the Sultan's own. It is all of one stuff, polished lime, floor and wall and
## vault, and nothing hangs in it. At the garden end it is the colour of bone, under a window of alabaster; at the other it is all but black, and there somebody has
## left the door open on the Chasm. It takes a person in no hurry two minutes, and in that time it gets dark; where, nobody can say, though everybody has tried.
## The lamps at the dark end burn by day. Axes: the zone's own (0, 4.5, 165.5).
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
## what the masons mixed: how far along, and the colour
const TONE := [[0.0, "ead9c2"], [0.16, "e2c3a4"], [0.33, "cda18b"], [0.50, "a8705f"], [0.65, "834339"], [0.80, "5f2a24"], [0.92, "421a1b"], [1.0, "321214"]]
const Y := 4.2            # where the vault springs
const A := 2.4            # half its width
const ZC := 0.1           # its middle
const DAY := Color(1.0, 0.97, 0.91)
const WARM := Color(1.0, 0.70, 0.40)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func far(x: float) -> float:
	return clampf((x + 61.0) / 122.0, 0.0, 1.0)


## the lime's colour at x, and `f` times as much of it
static func tone(x: float, f := 1.0) -> String:
	var t := far(x)
	var c := Color(str(TONE[-1][1]))
	for i in TONE.size() - 1:
		if t <= float(TONE[i + 1][0]):
			c = Color(str(TONE[i][1])).lerp(Color(str(TONE[i + 1][1])), (t - float(TONE[i][0])) / (float(TONE[i + 1][0]) - float(TONE[i][0])))
			break
	return "ta.#" + Color(c.r * f, c.g * f, c.b * f).to_html(false)


static func build(z: Node3D) -> void:
	var W: Array = []
	for j in 21:
		W.append(-61.0 + 40.8 * j / 20.0)
	var M: Array = [-2.5, 2.5]
	for j in 8:
		M.append(2.5 + 16.5 * (j + 1) / 8.0)
		M.append(-2.5 - 16.5 * (j + 1) / 8.0)
	M.sort()
	var E: Array = []
	for j in 21:
		E.append(20.2 + 40.8 * j / 20.0)
	_part(z, "spine.west", W, 0)
	_part(z, "spine.mid", M, 1)
	_part(z, "spine.east", E, 2)
	for x: float in [-19.6, 19.6]:      # (under the arches between the parts the floor goes from wall to wall: their jambs do not stand on all of it)
		(z.k as Cd).flat(tone(x, 0.60), Cd.rect2(x - 0.62, ZC - 2.4, x + 0.62, ZC + 2.4), -0.004, true)
	for x: float in [-47.4, -26.0, 0.0, 26.0, 47.4]:
		z.probe(Vector3(x, 3.3, ZC), Vector3(24.5, 6.9, 5.4), {"box": true, "interior": true, "off": Vector3(0, -1.2, 0)})
	z.bounce(Vector3(-40.6, 3.2, ZC), Vector3(41.6, 7.2, 6.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(0.0, 3.2, ZC), Vector3(39.6, 7.2, 6.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(40.6, 3.2, ZC), Vector3(41.6, 7.2, 6.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("start", [Vector3(-58.0, 0.05, 0.1), 90.0])


static func _part(z: Node3D, rid: String, xs: Array, which: int) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, rid)
	var P: PackedVector2Array = r["poly"]
	var n := xs.size() - 1
	# what is in the way of a pilaster or a niche on each side
	var taken := {1.0: [], -1.0: []}      # (1: the north side)
	var at := {}
	for l: Dictionary in r["links"]:
		var p: Vector2 = l["p"]
		if absf(p.y - ZC) > 2.4:
			(taken[1.0 if p.y < ZC else -1.0] as Array).append(v2(p.x - float(l["w"]) * 0.5 - 0.40, p.x + float(l["w"]) * 0.5 + 0.40))
	var clear := func(s: float, a: float, b: float) -> bool:
		for q: Vector2 in taken[s]:
			if a < q.y and b > q.x:
				return false
		return true
	# every door in the lime of its own place, a hand deep, with one line of gold
	for l: Dictionary in r["links"]:
		var x := clampf((l["p"] as Vector2).x, float(xs[0]), float(xs[-1]))
		at[str(l["to"])] = {"head": "persian", "orders": [[0.17, 0.05, tone(x, 0.72)], [0.028, 0.03, "gilt"]], "rev": tone(x, 0.86), "sill": tone(x, 0.62)}
	if at.has("divan.lattice"):      # (one that is not there)
		at["divan.lattice"] = {"head": "flat", "orders": [], "rev": tone(-56.0, 0.9), "deep": 0.42, "sill": tone(-56.0, 0.62)}
	if at.has("chasm.hill"):
		(at["chasm.hill"] as Dictionary).merge({"h": 3.6, "head": "persian", "deep": 0.68}, true)
	var st := {"door": {}, "at": at}
	# the floor, a slab to a bay
	k.sol_floor(P, 0.0)
	for j in n:
		var a: float = xs[j]
		var b: float = xs[j + 1]
		k.flat(tone((a + b) * 0.5, 0.60), Cd.rect2(a, P[0].y, b, P[2].y), 0.0, true)
	# the two long walls
	var hollow: Array = []      # (where something may stand in the wall: [x, side])
	for e: int in [0, 2]:
		var s := 1.0 if e == 0 else -1.0
		var fr := Cd.wall_frame(P[e], P[(e + 1) % 4], r["c"], 0.0)
		var L := P[e].distance_to(P[(e + 1) % 4])
		var ops: Array = Rooms.doors(r, P[e], P[(e + 1) % 4], st)
		var way: float = fr.basis.x.x
		var from := fr.origin.x
		for op: Dictionary in ops:
			if str(op["link"]["kind"]) == "secret":
				var m := from + float(op["s"]) * way
				op["bands"] = [[0.0, 0.26, tone(m, 0.55), 0.03], [0.26, Y, tone(m)]]
		for j in n:
			var m := (float(xs[j]) + float(xs[j + 1])) * 0.5
			if (j + which + (0 if s > 0.0 else 1)) % 2 or float(xs[j + 1]) - float(xs[j]) > 4.0 or not clear.call(s, float(xs[j]) + 0.28, float(xs[j + 1]) - 0.28):
				continue
			ops.append({"s": (m - from) * way, "y": 1.02, "w": 0.70, "h": 1.42, "head": "persian", "orders": [[0.022, -0.012, "gilt"]], "rev": tone(m, 0.86), "deep": 0.36, "fill": tone(m, 0.74), "fill_d": 0.35, "sill": tone(m, 0.70), "blind": true})
			hollow.append([m, s])
		var holes: Array = []
		for op: Dictionary in ops:
			holes.append(Cd.hole(op))
		var gaps: Array = []
		for i in ops.size():
			if not (ops[i] as Dictionary).has("blind"):
				var h: PackedVector2Array = holes[i]
				var lo := INF
				var hi := -INF
				for p in h:
					if p.y < 0.3:
						lo = minf(lo, p.x)
						hi = maxf(hi, p.x)
				gaps.append(v2(lo, hi))
		k.push(fr)
		for j in n:
			var m := (float(xs[j]) + float(xs[j + 1])) * 0.5
			var s0 := (float(xs[j]) - from) * way
			var s1 := (float(xs[j + 1]) - from) * way
			k.skin(tone(m, 0.55), minf(s0, s1), maxf(s0, s1), 0.0, 0.26, holes, 0.03)
			k.skin(tone(m), minf(s0, s1), maxf(s0, s1), 0.26, Y, holes)
			var cuts: Array = [v2(minf(s0, s1), maxf(s0, s1))]      # the foot's ledge, between the doors
			for q: Vector2 in gaps:
				var rest: Array = []
				for c: Vector2 in cuts:
					if q.x > c.x:
						rest.append(v2(c.x, minf(c.y, q.x)))
					if q.y < c.y:
						rest.append(v2(maxf(c.x, q.y), c.y))
				cuts = rest.filter(func(c: Vector2) -> bool: return c.y - c.x > 0.001)
			for c: Vector2 in cuts:
				k.quad(tone(m, 0.55), Vector3(c.x, 0.26, 0.03), Vector3(c.y, 0.26, 0.03), Vector3(c.y, 0.26, -0.01), Vector3(c.x, 0.26, -0.01), Vector3.UP)
		for op: Dictionary in ops:
			k.opening(op)
		k.walls_solid(L, 0.0, 6.0, ops.filter(func(o: Dictionary) -> bool: return not o.has("blind")), 0.5)
		k.pop()
		Rooms._shade(z, L, 6.5, fr, ops.filter(func(o: Dictionary) -> bool: return not o.has("blind")))
	# the ends go up into the vault
	var line := Cd._vault_line("persian", A, Y, 8)
	for e: int in [1, 3]:
		var ops := Rooms.doors(r, P[e], P[(e + 1) % 4], st)
		var x := P[1].x if e == 1 else P[0].x
		if e == 3 and which == 0:
			ops.append({"s": 2.4, "y": 1.1, "w": 2.7, "h": 4.35, "head": "persian", "orders": [[0.03, -0.015, "gilt"], [0.22, 0.10, tone(x, 0.86)]], "rev": tone(x), "deep": 0.42, "fill": "gl.alab", "fill_d": 0.30, "sill": tone(x, 0.8), "window": true, "lamp": [Color(1.0, 0.90, 0.74), 0.80, 26.0, 0.8]})
		var fr := Cd.wall_frame(P[e], P[(e + 1) % 4], r["c"], 0.0)
		k.push(fr)
		var out := PackedVector2Array([v2(0, 0)])
		for p in line:
			out.append(v2(p.x + A, p.y))
		out.append(v2(A * 2.0, 0))
		var holes: Array = []
		for op: Dictionary in ops:
			holes.append(Cd.hole(op))
			k.opening(op)
			if op.has("lamp"):
				Rooms._window(z, fr, op)
		_lunette(k, tone(x), out, holes)
		k.walls_solid(A * 2.0, 0.0, 6.5, ops, 0.5)
		k.pop()
		Rooms._shade(z, A * 2.0, 6.5, fr, ops)
	Rooms.shade_top(z, P, Y + Cd.rise_of("persian", A * 2.0) + 0.5)
	# the vault and its arches: a thread of gold on each, and at the dark end that is all one has
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, ZC)))      # (local z runs east, local x north to the plus)
	for j in n:
		k.barrel(tone((float(xs[j]) + float(xs[j + 1])) * 0.5), "persian", A, Y, xs[j], xs[j + 1])
	for j in xs.size():
		var x := clampf(float(xs[j]), float(xs[0]) + 0.21, float(xs[-1]) - 0.21)
		_arch(k, line, x, [clear.call(1.0, x - 0.22, x + 0.22), clear.call(-1.0, x - 0.22, x + 0.22)])
	k.pop()
	# light: eyes in the crown, fewer and smaller as one goes; then none
	for j in n:
		var a: float = xs[j]
		var b: float = xs[j + 1]
		var m := (a + b) * 0.5
		var t := far(m)
		if b - a > 4.0:
			_eye(z, m, 0.95, 4.2)
		elif j % 3 == 1 and t < 0.68:
			_eye(z, m, lerpf(0.52, 0.22, t / 0.68), lerpf(5.0, 9.0, t / 0.68))
	# and in the hollows, a vessel of alabaster each: past the middle they are lit
	for q: Array in hollow:
		var m: float = q[0]
		var s: float = q[1]
		var on := m > 6.0
		var p := Vector3(m, 1.02, ZC - s * (A + 0.17))
		k.put(_urn(k, on), Transform3D(Basis.IDENTITY, p))
		var i := roundi((m + 61.0) / 2.04)
		if on and i % 4 < 2:
			z.omni(p + Vector3(0, 0.62, s * 0.42), WARM, 2.1, 8.0, {"gi": 1.6, "fog": 0.4, "flick": 0.25, "spec": 0.5})
		elif not on and i % 4 < 2:
			z.omni(p + Vector3(0, 0.62, s * 0.42), WARM, 0.75, 6.5, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4})
	_sitting(z, k, xs, which, clear)
	if which == 0:
		z.thing({"id": "spine.window", "p": Vector3(-60.4, 2.0, ZC), "kind": "look", "reach": 3.2})
	if which == 1:
		z.thing({"id": "spine.crossing", "p": Vector3(0.0, 0.4, ZC), "kind": "look"})
		var last: Array = []
		for q: Array in hollow:
			if float(q[0]) <= 6.0 and (last.is_empty() or float(q[0]) > float(last[0])):
				last = q
		var u := Vector3(last[0], 1.02, ZC - float(last[1]) * (A + 0.17))
		k.tube("wick", PackedVector3Array([u + Vector3(-0.020, 0.488, 0.0), u + Vector3(0.030, 0.500, 0.012), u + Vector3(0.072, 0.532, 0.018), u + Vector3(0.096, 0.549, 0.020), u + Vector3(0.106, 0.520, 0.021), u + Vector3(0.108, 0.470, 0.022)]), 0.0052, 6, true)
		z.thing({"id": "spine.urn", "p": u + Vector3(0.0, 0.42, float(last[1]) * 0.12), "kind": "look"})
	if which == 2:
		z.thing({"id": "spine.dark", "p": Vector3(40.4, 1.6, ZC - 2.0), "kind": "look"})


## somewhere to sit every ten metres, under a Sultan: five of them, and each has been hung a little further into the dark than the last
static func _sitting(z: Node3D, k: Cd, xs: Array, which: int, clear: Callable) -> void:
	var P: Array = ["po.pensive", "po.poet", "po.sitar", "po.staff", "po.triumph"]
	var q := 0
	for j in xs.size() - 1:
		var m := (float(xs[j]) + float(xs[j + 1])) * 0.5
		var s := 1.0 if j % 4 == 1 - which % 2 else -1.0
		if j % 2 == which % 2 or float(xs[j + 1]) - float(xs[j]) > 4.0 or (j + which + (0 if s > 0.0 else 1)) % 2 == 0 or not clear.call(s, float(xs[j]) + 0.28, float(xs[j + 1]) - 0.28):
			continue
		var turn := 0.0 if s > 0.0 else PI
		k.push(Transform3D(Basis(Vector3.UP, turn), Vector3(m, 0.0, ZC - s * A)))
		k.bx(tone(m, 0.55), -0.74, 0.0, 0.0, 0.74, 0.44, 0.40, 0.03, "bn")
		k.sol_box(-0.74, 0.0, 0.0, 0.74, 0.44, 0.40)
		k.bx("le.#2a1512", -0.70, 0.44, 0.04, 0.70, 0.49, 0.38, 0.022, "b")
		if which == 1 and q < 5:
			var l := Cd.moved(Cd.outline("flat", 0.94, 1.41, 2), v2(0.0, 1.22))
			k.plate(z.mats.call("pic", P[q], 0.94, 1.41), l, 0.018, {"pic": true})
			k.mould("wal", l, Cd.prof_flat(0.0, 0.075, 0.05, 0.012), false)
			k.mould("gilt", l, Cd.prof_flat(-0.004, 0.012, 0.030, 0.002), false)
			if q == 2:
				z.thing({"id": "spine.sultans", "p": Vector3(m, 1.9, ZC - s * (A - 0.3)), "kind": "look"})
			q += 1
		k.pop()


## a wall with a vault's outline and openings in it
static func _lunette(k: Cd, key: String, out: PackedVector2Array, holes: Array) -> void:
	var hs: Array = []
	for h: PackedVector2Array in holes:
		var q := h.duplicate()
		if q[0].y < 0.01:      # a door: down through the floor's line
			q[0].y = -0.05
			q[-1].y = -0.05
		hs.append(q)
	for q: PackedVector2Array in Rooms.cut(out, hs):
		k.plate(key, q, 0.0)


static func _arch(k: Cd, line: PackedVector2Array, x: float, free: Array) -> void:
	var pts := PackedVector3Array()
	var nr := PackedVector3Array()
	for i in line.size():
		pts.append(Vector3(line[i].x, line[i].y, x))
		nr.append(Cd.on_vault(line, line[i].x)[1])
	var a := tone(x, 0.80)
	k.strap(a, pts, nr, 0.42, 0.15)
	k.strap("gilt", pts, nr, 0.030, 0.158)
	for q in 2:
		var s := 1.0 if q == 0 else -1.0
		var x0 := s * A
		var x1 := s * (A - 0.15)
		if free[q]:
			k.bx(a, minf(x0, x1), 0.0, x - 0.21, maxf(x0, x1), Y, x + 0.21, 0.012, "tb")
			k.bx("gilt", minf(x0, s * (A - 0.158)), 0.30, x - 0.015, maxf(x0, s * (A - 0.158)), Y, x + 0.015, 0.0, "tb")
			k.bx(tone(x, 0.50), minf(x0, s * (A - 0.19)), 0.0, x - 0.25, maxf(x0, s * (A - 0.19)), 0.26, x + 0.25, 0.014, "b")
			k.sol_box(minf(x0, x1), 0.0, x - 0.21, maxf(x0, x1), 3.0, x + 0.21)
		else:      # (over a door it dies into the wall)
			k.taper(a, Cd.rect2(minf(x0, s * (A - 0.01)), x - 0.05, maxf(x0, s * (A - 0.01)), x + 0.05), Y - 0.46, Cd.rect2(minf(x0, x1), x - 0.21, maxf(x0, x1), x + 0.21), Y, {"top": false})


## a round hole in the crown, and alabaster in it
static func _eye(z: Node3D, x: float, R: float, e: float) -> void:
	var k: Cd = z.k
	var line := Cd._vault_line("persian", A, Y, 16)
	var y := float(Cd.on_vault(line, R + 0.06)[0])
	k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0, ZC)))
	k.lathe(tone(x, 0.80), PackedVector2Array([v2(R + 0.16, y + 0.24), v2(R + 0.13, y - 0.05), v2(R + 0.04, y - 0.07), v2(R, y - 0.03), v2(R, y + 0.16)]), 44)
	k.lathe("gilt", PackedVector2Array([v2(R + 0.045, y - 0.066), v2(R + 0.03, y - 0.082), v2(R + 0.012, y - 0.05)]), 44)
	k.pop()
	k.flat("gl.alab", Cd.ring(40, R, v2(x, ZC)), y + 0.05, false)
	(z.panes as Array).append({"p": z.transform * Vector3(x, y, ZC), "n": Vector3.ZERO, "w": R * 2.0, "h": 0.0, "head": "eye", "fill": "gl.alab"})
	z.area(Vector3(x, y - 0.02, ZC), Vector3(0, -1, 0), R * 1.7, R * 1.7, Color(1.0, 0.94, 0.85), e, 10.0, {"role": "day", "gi": 1.6, "fog": 0.6, "spec": 0.5})


static func _urn(k: Cd, on: bool) -> String:
	var nm := "spine_urn_%d" % int(on)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	var glass := "sy.#ffb469" if on else "ln.#ffc383"
	p.lathe("brass", PackedVector2Array([v2(0.0, 0.0), v2(0.085, 0.0), v2(0.085, 0.018), v2(0.05, 0.030)]), 24)
	p.lathe(glass, PackedVector2Array([v2(0.048, 0.028), v2(0.110, 0.115), v2(0.150, 0.240), v2(0.146, 0.360), v2(0.105, 0.455), v2(0.080, 0.500), v2(0.094, 0.545)]), 28)
	p.lathe("cal", PackedVector2Array([v2(0.094, 0.545), v2(0.088, 0.548), v2(0.074, 0.505), v2(0.0, 0.47)]), 28)
	return nm
