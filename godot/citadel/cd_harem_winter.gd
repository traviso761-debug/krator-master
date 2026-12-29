extends RefCounted
## THE WINTER GARDEN (2026-12-25, its second version; the first was a meadow as an ant sees it, and is gone). *A table for two at the bottom of a pond.*
## In the warm houses of the Vale grows a lily whose leaf carries a grown woman. What carries her is underneath: ribs that fork twice on their way out from the
## middle, webs between the ribs. The builder of this room turned a leaf over and copied it in bronze, twenty-four metres by twenty; between the webs lies opal
## glass; and as a leaf has a stalk, the roof has one: it comes down through the middle of the room, thorns and all, and stands in the water. The lily itself lies
## on that water, so that one has the same leaf over one and before one, and whoever sits down at the table round the stalk is sitting at the bottom of the pond,
## looking up. It is dim in here by day, warm, and it drips. One light: what comes through the leaf, gold about the stalk, green over most of the room and wine
## red along the walls (shaders/cd_lily.gdshader); at night two lamps on a white cloth. Up the plum-coloured walls go the stalks of all the other leaves.
## The consorts, whose maids do not speak, have a door each, a way each round the water, a line of stones each, and one table *(p)*. The lily opens white on its
## first night and red on its second; so along the first one's way everything flowers white, and along the second one's red.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const DAY := Color(0.84, 0.96, 0.93)
const WARM := Color(1.0, 0.80, 0.54)
const EVE := {"role": "eve", "by": 0.0}
const X0 := -21.0
const X1 := 3.0
const Z0 := -46.0
const Z1 := -26.0
const C := Vector2(-9.0, -36.0)         # the stalk
const POOL := 6.40                      # the water's edge
const WALK := 8.10                      # the outer edge of the way round it
const ISLE := 1.95
const STONES := 0.62                    # half as wide as the two lines of stones that lead to the table
const LEVEL := -0.075                   # the water
const BED := -0.12                      # ... and how deep it is, which nobody would think
const HUB := 0.78
const MAIN := 14                        # ribs at the stalk; 28 after the first fork, 56 after the second
const FORK := [3.4, 7.0]
const WEBS := [1.45, 2.20, 2.95, 3.85, 4.80, 5.85, 7.0, 8.25, 9.6, 11.05, 12.6, 14.2]
const WALL := "ta.#3a2240"
const STONE := "cu.#33322f"
const FAR_BIT := 18                     # (the layer its image in the water is drawn in: the Envoys' table has it too, seventy metres off)
const PALMS := [[-18.5, -43.5, 5.5, 13, 3.1], [-15.7, -44.4, 3.7, 10, 2.5], [0.6, -43.3, 5.3, 13, 3.0], [-2.4, -44.5, 3.4, 10, 2.4], [-19.0, -36.6, 4.9, 12, 3.0], [1.0, -36.0, 4.5, 12, 2.9], [-18.4, -29.2, 5.2, 13, 3.0], [-14.9, -27.9, 3.1, 9, 2.2]]
const FERNS := [[-12.6, -44.3, 2.5], [-6.3, -44.5, 2.1], [-19.3, -40.2, 2.2], [1.4, -39.9, 2.4], [1.5, -32.4, 2.0], [-18.9, -32.8, 2.3], [-12.1, -27.6, 1.9]]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ the leaf
## how high it hangs over the plan (the roof outside takes the same: cd_shell_harem.gd)
static func roof(x: float, z: float) -> float:
	return 10.30 - 2.70 * pow(v2(x, z).distance_to(C) / 15.62, 1.9)


## how far it is from the stalk to the walls, that way
static func reach(a: float) -> float:
	return minf(12.0 / maxf(absf(cos(a)), 1e-5), 10.0 / maxf(absf(sin(a)), 1e-5))


## the way of rib n (0..55) at the distance r: neighbours run in one until they fork
static func way(n: int, r: float) -> float:
	var a := TAU * ((n >> 2) + 0.5) / MAIN
	a += (1.0 if (n >> 1) & 1 else -1.0) * TAU / (MAIN * 4.0) * smoothstep(FORK[0], FORK[0] + 2.3, r)
	return a + (1.0 if n & 1 else -1.0) * TAU / (MAIN * 8.0) * smoothstep(FORK[1], FORK[1] + 2.6, r)


static func deep(r: float) -> float:
	return lerpf(0.46, 0.13, smoothstep(HUB, 12.0, r))


static func over(a: float, r: float, y: float) -> Vector3:
	var p := C + v2(cos(a), sin(a)) * r
	return Vector3(p.x, roof(p.x, p.y) + y, p.y)


## the panes, from below or (for the outside) from above
static func leaf(k: Cd, key: String, above: bool, lift := 0.0) -> void:
	var rows: Array = []
	for i in 15:
		var t := i / 14.0
		var row := PackedVector3Array()
		for j in 169:
			var a := TAU * j / 168.0
			row.append(over(a, lerpf(HUB - 0.05, reach(a) + (0.0 if above else 0.22), t), lift))
		rows.append(row)
	k.sheet(key, rows, true, 1.0 if above else -1.0)


## the ribs and webs that carry it. `up`: how far they stand out over the glass as well (outside one sees only their backs)
static func ribs(k: Cd, key: String, up := 0.0) -> void:
	for q: Array in [[4, HUB - 0.10, FORK[0]], [2, FORK[0], FORK[1]], [1, FORK[1], 99.0]]:
		var n: int = 0
		while n < MAIN * 4:
			var end := minf(q[2], reach(way(n, 13.0)) + 0.1)
			if end > float(q[1]) + 0.3:
				_rib(k, key, n, q[1], end, up)
			n += int(q[0])
	for i in WEBS.size():
		var r0: float = WEBS[i]
		var lobes := MAIN * (1 if r0 < FORK[0] else (2 if r0 < FORK[1] else 4))
		var run: Array = [[], [], [], []]
		var m := lobes * 6
		for j in m + 1:
			var a := TAU * j / m
			var r := r0 + (0.30 if lobes == MAIN else (0.26 if lobes == MAIN * 2 else 0.20)) * (absf(sin(a * lobes * 0.5)) - 0.5)      # (between two ribs a web hangs outward)
			var ok := r < reach(a) + 0.05
			if ok:
				var d := deep(r) * 0.55
				var w := 0.011
				(run[0] as Array).append(over(a, r - w, 0.004 if up <= 0.0 else up * 0.6))
				(run[1] as Array).append(over(a, r - w, -d))
				(run[2] as Array).append(over(a, r + w, -d))
				(run[3] as Array).append(over(a, r + w, 0.004 if up <= 0.0 else up * 0.6))
			if not ok or j == m:
				if (run[0] as Array).size() > 1:
					var L: Array = []
					for l: Array in run:
						L.append(PackedVector3Array(l))
					k.sheet(key, [L[0], L[1]], false, 1.0)
					k.sheet(key, [L[1], L[2]], false, 1.0)
					k.sheet(key, [L[2], L[3]], false, 1.0)
				run = [[], [], [], []]


static func _rib(k: Cd, key: String, n: int, r0: float, r1: float, up: float) -> void:
	var L: Array = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	var l0 := PackedVector3Array()
	var l1 := PackedVector3Array()
	var l2 := PackedVector3Array()
	var l3 := PackedVector3Array()
	var l4 := PackedVector3Array()
	var m := maxi(4, ceili((r1 - r0) / 0.42))
	for j in m + 1:
		var r := lerpf(r0, r1, float(j) / m)
		var a := way(n, r)
		var p := over(a, r, 0.0)
		var q := over(way(n, r + 0.05), r + 0.05, 0.0)
		var side := Vector3(p.z - q.z, 0, q.x - p.x).normalized()
		var w := lerpf(0.050, 0.020, smoothstep(HUB, 12.0, r))
		var d := deep(r) * (1.0 + 0.05 * sin(r * 5.0 + n))
		var t := Vector3(0, 0.004 if up <= 0.0 else up, 0)
		l0.append(p + side * w * 1.25 + t)
		l1.append(p + side * w * 0.62 - Vector3(0, d * 0.80, 0))
		l2.append(p - Vector3(0, d, 0))
		l3.append(p - side * w * 0.62 - Vector3(0, d * 0.80, 0))
		l4.append(p - side * w * 1.25 + t)
	for q: Array in [[l0, l1], [l1, l2], [l2, l3], [l3, l4]]:
		k.sheet(key, q, false, 1.0)


# ------------------------------------------------------------------ the room
static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var m: Cd = z.mirrored(LEVEL, FAR_BIT)      # what stands over the water is drawn in here, once the right way up and once the other
	_walls(z, k, m)
	leaf(m, "gl.lily", false)
	ribs(m, "bron")
	_stalk(z, k, m)
	_water(z, k)
	_table(z, k)
	_floats(z, m)
	_palms(z, k, m)
	_drops(z, k, m)
	_corner(z, k)
	_grow(z, k)
	z.probe(Vector3(-9.0, 4.6, C.y), Vector3(24.2, 11.0, 20.2), {"interior": true, "box": true, "off": Vector3(2.6, -2.6, 2.2)})
	# the day in here has the colours of the panes it has come through
	var l: Light3D = z.area(Vector3(-9.0, 9.0, C.y), Vector3.DOWN, 15.0, 12.0, Color(0.95, 1.0, 0.72), 0.34, 14.0, {"role": "day", "gi": 1.6, "fog": 0.5, "spec": 0.2})
	z.lamp_under(l, LEVEL, FAR_BIT)
	for q: Array in [[Vector3(X0 + 2.6, 7.7, C.y), 4.4, 19.0], [Vector3(X1 - 2.6, 7.7, C.y), 4.4, 19.0], [Vector3(-9.0, 8.1, Z0 + 2.4), 14.0, 4.0], [Vector3(-9.0, 8.1, Z1 - 2.4), 14.0, 4.0]]:
		var o: Light3D = z.area(q[0], Vector3.DOWN, q[1], q[2], Color(1.0, 0.76, 0.80), 0.34, 10.5, {"role": "day", "gi": 1.1, "fog": 0.25, "spec": 0.1})
		z.lamp_under(o, LEVEL, FAR_BIT)
	z.area(Vector3(-9.0, 8.9, C.y), Vector3.DOWN, 20.0, 15.0, Color(0.50, 0.72, 0.86), 0.022, 13.0, EVE.merged({"gi": 1.0, "fog": 0.4, "spec": 0.1}))      # (and by night what the giant sends through it)
	for q: Array in [[-13.9, 74.0], [-9.4, 80.0], [-4.9, 74.0]]:
		z.glass_sun("Slant%d" % int(-float(q[0])), Transform3D(Basis.IDENTITY, Vector3(q[0], 3.55, Z0)), 1.5, 6.0, "gl_open", q[1], Vector3(X0, 0, Z0), Vector3(X1, 9.0, Z1), {"k": 0.0, "mean": Color(1.0, 0.93, 0.80), "back_r": 9.0, "sat": 1.0})
	z.spot(Vector3(-9.9, 6.2, Z0 + 0.4), Vector3(-7.4, 0.0, -34.6), Color(1.0, 0.94, 0.82), 3.2, 17.0, 8.0, {"role": "day", "fog": 5.0, "edge": 1.4, "spec": 0.0, "gi": 0.3})
	for q: Array in [[Vector3(-11.6, 0.4, -38.6), 2.4], [Vector3(-5.8, 0.4, -33.6), 2.4]]:
		Garden.steam(z, q[0], q[1], {"n": 14, "size": 3.4, "up": 0.10, "a": 0.045, "col": Color(0.86, 0.95, 0.93), "life": 11.0, "far": 40.0, "level": LEVEL})
	z.thing({"id": "harem.winter.leaf", "p": Vector3(C.x, 8.0, C.y), "kind": "look", "reach": 11.0})
	z.thing({"id": "harem.winter.ways", "p": Vector3(-0.3, 0.45, -27.9), "kind": "look", "reach": 2.2})
	z.thing({"id": "harem.winter.reeds", "p": Vector3(-1.2, 1.6, -26.1), "kind": "look", "reach": 2.6})


static func _walls(z: Node3D, k: Cd, m: Cd) -> void:
	var r := Rooms.rec(z, "harem.winter")
	var P: PackedVector2Array = r["poly"]
	Rooms.shade_top(z, P, 10.9)
	var st := {"door": {"h": {"head": "persian", "orders": [[0.13, -0.05, "basp"], [0.05, 0.02, "bron"]], "rev": "basp"}}}
	for j in 4:
		var a: Vector2 = P[j]
		var b: Vector2 = P[(j + 1) % 4]
		var L := a.distance_to(b)
		var fr := Cd.wall_frame(a, b, r["c"], 0.0)
		var ops: Array = Rooms.doors(r, a, b, st)
		var at := func(x: float, zz: float) -> float: return (fr.affine_inverse() * Vector3(x, 0.0, zz)).x
		var tall := {"y": 0.55, "w": 1.5, "h": 6.0, "head": "persian", "orders": [[0.09, -0.04, "bron"]], "rev": "cu.#2b2a27", "deep": 0.62, "open": true, "sill": "basp"}
		if j == 0:
			for x: float in [-18.2, -13.9, -9.4, -4.9, -0.4]:
				ops.append(tall.merged({"s": at.call(x, Z0), "lamp": [DAY, 0.42, 9.0, 0.4]}))
		elif j == 1:
			for zz: float in [-43.2, -40.2, -31.9, -29.0]:
				ops.append(tall.merged({"s": at.call(X1, zz), "w": 1.2, "h": 5.4, "lamp": [DAY, 0.24, 7.0, 0.3]}, true))
		elif j == 2:      # where the consorts sit and look in
			for q: Array in [[-9.5, 1.9], [-3.7, 1.9], [2.5, 0.72]]:
				ops.append({"s": at.call(q[0], Z1), "y": 0.46, "w": q[1], "h": 2.6, "head": "trap", "orders": [[0.10, -0.04, "basp"], [0.03, 0.0, "bron"]], "rev": "basp", "deep": 0.70, "open": true, "sill": "wal"})
		var holes: Array = []
		for op: Dictionary in ops:
			holes.append(Cd.hole(op))
		m.push(fr)
		k.push(fr)
		# its foot is black and wet; warm pipes run behind a grille along it
		m.skin("basp", 0.0, L, -0.10, 0.52, holes)
		m.skin(WALL, 0.0, L, 0.52, 7.0, holes)
		var top := PackedVector2Array([v2(0.0, 7.0)])
		for i in 25:
			var s := L * i / 24.0
			var w := fr * Vector3(s, 0.0, 0.0)
			top.append(v2(s, roof(w.x, w.z) + 0.05))
		top.append(v2(L, 7.0))
		m.plate(WALL, top, 0.0)
		for op: Dictionary in ops:
			m.opening(op)
			if op.has("lamp"):
				Rooms._window(z, fr, op)
				var x: float = op["s"]
				var w: float = op["w"]
				var h: float = op["h"]
				m.bx("bron", x - 0.022, 0.55, -0.40, x + 0.022, 0.55 + h - 0.02, -0.34, 0.0)      # (and its bars)
				for i in range(1, 7):
					var y := 0.55 + (h - w * 0.5) * i / 6.0
					m.bx("bron", x - w * 0.5, y - 0.014, -0.39, x + w * 0.5, y + 0.014, -0.35, 0.0)
		var gaps: Array = []      # the pipes stop at the doors
		for op: Dictionary in ops:
			if float(op.get("y", 0.0)) < 0.1:
				gaps.append([float(op["s"]) - float(op["w"]) * 0.5 - 0.35, float(op["s"]) + float(op["w"]) * 0.5 + 0.35])
		gaps.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
		var from := 0.3
		for g: Array in gaps + [[L - 0.3, L]]:
			var to: float = g[0]
			if to - from > 0.6:
				for y: float in [0.13, 0.27]:
					k.tube("bron", PackedVector3Array([Vector3(from, y, 0.10), Vector3(to, y, 0.10)]), 0.045, 9, true)
				var n := maxi(1, roundi((to - from) / 1.9))
				for i in n + 1:
					k.bx("iron", lerpf(from, to, float(i) / n) - 0.02, 0.0, 0.0, lerpf(from, to, float(i) / n) + 0.02, 0.33, 0.17, 0.0)
			from = g[1]
		k.walls_solid(L, 0.0, 8.0, ops, 0.5)
		_reeds(m, L, ops, func(s: float) -> float:
			var w := fr * Vector3(s, 0.0, 0.0)
			return roof(w.x, w.z), 611 + j)
		k.pop()
		m.pop()
		Rooms._shade(z, L, 11.0, fr, ops)


## one stands under one leaf, and it is not the only one on the pond: all round go up the stalks of the others, bronze, as thick as a wrist or a finger, past the
## rim of this one and on to a water nobody in here sees. Here and there a leaf that has not come up yet, rolled; or a bud
static func _reeds(k: Cd, L: float, ops: Array, top: Callable, seed_: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for run: Vector2 in Rooms.clear_of(L, ops, 0.55, 6.6, 0.16):
		var n := roundi((run.y - run.x - 0.2) / 0.46)
		for i in n:
			var x := lerpf(run.x + 0.1, run.y - 0.1, (i + 0.5 + rng.randf_range(-0.42, 0.42)) / n)
			var what := 0 if rng.randf() < 0.80 else rng.randi_range(1, 2)
			var full := float(top.call(x)) + 0.30
			var h := full if what == 0 else lerpf(1.7, 6.4, pow(rng.randf(), 0.9))
			var r := rng.randf_range(0.011, 0.030) if what == 0 else 0.012
			var sway := rng.randf_range(0.05, 0.19) * (1.0 if rng.randf() < 0.5 else -1.0)
			var ph := rng.randf_range(0.0, 2.4)
			var pts := PackedVector3Array()
			var rr := []
			for j in 15:
				var t := j / 14.0
				pts.append(Vector3(clampf(x + sway * (sin(t * 4.2 + ph) - sin(ph)), run.x + 0.03, run.y - 0.03), lerpf(0.30, h, t), r + 0.008 + (0.05 * t * t * t if what > 0 else 0.0)))
				rr.append(lerpf(r, r * 0.72, t))
			k.tube("bron.v" if rng.randf() < 0.45 else "bron.m", pts, rr, 7)
			if what == 1:      # a leaf that is still rolled up
				k.put(_rolled(k), Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.30, 0.30)) * Basis.from_scale(Vector3.ONE * rng.randf_range(0.8, 1.15)), pts[14]))
			elif what == 2:
				k.put(_bud(k), Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.35, 0.35)) * Basis.from_scale(Vector3.ONE * rng.randf_range(0.8, 1.1)), pts[14]))


## ... rolled up yet: a spindle of two scrolls, red without
static func _rolled(k: Cd) -> String:
	var nm := "win_rolled"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		for i in 11:
			var t := i / 10.0
			var w := 0.052 * sin(PI * pow(lerpf(0.05, 0.97, t), 0.75)) + 0.004
			var row := PackedVector3Array()
			for j in 15:
				var a := TAU * 1.15 * j / 14.0
				row.append(Vector3(s * (0.030 + cos(a) * w * (1.0 - 0.35 * j / 14.0)), 0.44 * t, sin(a) * w * (1.0 - 0.35 * j / 14.0) + 0.02 * sin(t * 3.0)))
			rows.append(row)
		p.sheet("ta.#3c1822", rows, false, -s, true)
	return nm


## ... and a bud, its four outer leaves just parted
static func _bud(k: Cd) -> String:
	var nm := "win_bud"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.lathe("ta.#d8c4bc", PackedVector2Array([v2(0.0, 0.0), v2(0.045, 0.03), v2(0.066, 0.10), v2(0.060, 0.18), v2(0.030, 0.26), v2(0.0, 0.30)]), 16)
	for j in 4:
		var a := TAU * j / 4.0 + 0.4
		var rows: Array = []
		for i in 7:
			var t := i / 6.0
			var out := 0.050 + 0.030 * sin(t * PI * 0.8) + 0.024 * t * t
			var w := 0.052 * sin(PI * lerpf(0.10, 1.0, t)) + 0.001
			var row := PackedVector3Array()
			for u: float in [-1.0, 0.0, 1.0]:
				row.append(Vector3(cos(a) * (out - 0.016 * absf(u)) - sin(a) * w * u, 0.24 * t - 0.01, sin(a) * (out - 0.016 * absf(u)) + cos(a) * w * u))
			rows.append(row)
		p.sheet("bron.v", rows, false, 1.0, true)
	return nm


## the stalk: a pipe of bronze with thorns on it, and the ring where the ribs come together
static func _stalk(z: Node3D, k: Cd, m: Cd) -> void:
	var top := roof(C.x, C.y)
	var line := PackedVector3Array()
	var rr := PackedFloat32Array()
	for j in 25:
		var t := j / 24.0
		var y := lerpf(-0.3, top - 0.30, t)
		line.append(Vector3(C.x + 0.10 * sin(t * PI) * sin(t * 4.4), y, C.y + 0.08 * sin(t * PI) * cos(t * 3.7)))
		rr.append(0.100 + 0.085 * exp(-t * 15.0) + 0.095 * pow(t, 5.0))
	m.tube("bron.v", line, rr, 22)
	for j in 9:      # at its foot it holds on to the stone
		var a := TAU * j / 9.0 + 0.23 * sin(j * 5.0)
		var far := 0.52 + 0.30 * absf(sin(j * 2.3))
		var l := PackedVector3Array()
		var w := PackedFloat32Array()
		for i in 9:
			var t := i / 8.0
			var b := a + 0.34 * sin(t * 2.6 + j)
			l.append(Vector3(C.x + cos(b) * lerpf(0.09, far, t), 0.30 * pow(1.0 - t, 2.4) + 0.010, C.y + sin(b) * lerpf(0.09, far, t)))
			w.append(lerpf(0.060, 0.007, pow(t, 0.7)))
		k.tube("bron.v", l, w, 9, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 512
	for j in 190:
		var t := lerpf(0.03, 0.985, pow((j + rng.randf()) / 190.0, 0.8))
		var i := clampi(int(t * 24.0), 0, 23)
		var p := line[i].lerp(line[i + 1], t * 24.0 - i)
		var a := j * 2.39996
		var d := Vector3(cos(a), -0.30, sin(a)).normalized()
		var r := lerpf(rr[i], rr[i + 1], 0.5)
		var l := rng.randf_range(0.050, 0.115)
		m.tube("bron", PackedVector3Array([p + d * r * 0.8, p + d * (r + l * 0.4) , p + d * (r + l) + Vector3(0, 0.014, 0)]), [0.017, 0.008, 0.0010], 6)
	m.lathe_at("bron", C, PackedVector2Array([v2(0.10, top - 0.62), v2(0.17, top - 0.52), v2(0.30, top - 0.46), v2(HUB - 0.12, top - 0.50), v2(HUB + 0.02, top - 0.46), v2(HUB + 0.05, top - 0.30), v2(HUB + 0.02, top + 0.01)]), 56)
	k.sol_cyl(Vector3(C.x, 0.0, C.y), 0.17, 9.0)
	z.thing({"id": "harem.winter.stalk", "p": Vector3(C.x, 1.35, C.y), "kind": "look", "reach": 2.0})


# ------------------------------------------------------------------ black water a hand deep, and the ways
static func _water(z: Node3D, k: Cd) -> void:
	var P := Cd.rect2(X0, Z0, X1, Z1)
	var hole := Cd.ring(96, POOL, C)
	var ground: Array = Rooms.cut(P, [hole])
	for piece: PackedVector2Array in ground:
		k.flat("soil.k", piece, -0.03)
		k.sol_floor(piece, 0.0)
	k.sol_cyl(Vector3(C.x, BED - 0.6, C.y), POOL + 0.2, 0.6)
	k.flat("wa.lily", hole, LEVEL, true)
	k.lathe_at("basp", C, PackedVector2Array([v2(POOL + 0.005, 0.004), v2(POOL + 0.005, -0.20)]), 96)      # (its face looks to the middle)
	# the way round it: slabs of slate, their joints open
	const N := 34
	for j in N:
		var a0 := TAU * (j + 0.5) / N
		k.arc(STONE, C, POOL - 0.10, POOL + 0.20, a0 + 0.003, a0 + TAU / N - 0.003, 0.004, 0.16, 3)
		k.arc(STONE, C, POOL + 0.208, WALK, a0 + 0.004, a0 + TAU / N - 0.004, 0.0, 0.06, 3)
	k.band("bron", Cd.ring(96, WALK + 0.07, C), Cd.ring(96, WALK, C), 0.012)
	# each of the two has her door, and from it her way
	for l: PackedVector2Array in [PackedVector2Array([v2(-6.5, -25.7), v2(-6.5, -26.8), v2(-6.7, -28.4)]), PackedVector2Array([v2(1.0, -25.7), v2(0.9, -26.9), v2(-0.6, -28.9), v2(-3.2, -31.0)])]:
		Garden.walk(k, Garden.snake(l, 0.4), 1.5, -0.006, STONE, {"edge": "basp", "eb": 0.10})
	# to the table: five stones from the west and five from the east, and round it a floor just wide enough for two chairs
	for s: float in [-1.0, 1.0]:
		for j in 5:
			var x := C.x + s * (ISLE + 0.05 + 0.88 * j)
			var a := v2(minf(x + s * 0.03, x + s * 0.85), C.y - STONES)
			k.bx("basp", a.x, -0.14, a.y, a.x + 0.82, 0.0, C.y + STONES, 0.018, "b")
		k.sol_box(minf(C.x + s * ISLE * 0.9, C.x + s * (POOL + 0.1)), -0.5, C.y - STONES, maxf(C.x + s * ISLE * 0.9, C.x + s * (POOL + 0.1)), 0.0, C.y + STONES)
	k.lathe_at("basp", C, PackedVector2Array([v2(ISLE + 0.02, -0.16), v2(ISLE, -0.02), v2(ISLE - 0.03, 0.0), v2(0.0, 0.0)]), 72)
	k.sol_cyl(Vector3(C.x, -0.5, C.y), ISLE, 0.5)
	# the lily, and what it is all about: under every leaf is a roof like this one
	for q: Array in [[-11.9, -39.7, 1.35, 0.3], [-13.2, -37.9, 1.05, 1.9], [-10.0, -41.1, 0.95, 2.6], [-7.0, -40.3, 1.40, 4.0], [-5.1, -38.6, 1.10, 5.2], [-12.7, -33.6, 1.30, 0.9], [-11.0, -31.3, 1.10, 3.3], [-7.7, -31.6, 1.35, 2.2], [-5.3, -33.4, 1.20, 5.9], [-8.9, -39.0, 0.62, 1.1], [-13.9, -33.9 + 1.6, 0.55, 0.0]]:
		k.put(_leaf(k), Transform3D(Basis(Vector3.UP, q[3]).scaled(Vector3.ONE * float(q[2])), Vector3(q[0], LEVEL + 0.006, q[1])))
	for q: Array in [[-9.9, -38.45, 1.0, 0.0, 1], [-6.3, -37.2, 0.95, 1.2, 2], [-10.7, -33.0, 0.55, 2.0, 0], [-14.0, -34.85, 0.90, 0.7, 2], [-6.6, -39.0, 0.60, 2.9, 0]]:
		k.put(_flower(k, int(q[4])), Transform3D(Basis(Vector3.UP, q[3]).scaled(Vector3.ONE * float(q[2])), Vector3(q[0], LEVEL, q[1])))
	z.thing({"id": "harem.winter.lily", "p": Vector3(-9.9, 0.15, -38.45), "kind": "look", "reach": 3.2})
	z.thing({"id": "harem.winter.water", "p": Vector3(-11.0, 0.0, -36.9), "kind": "look", "reach": 2.4})


## one leaf of it, 1.66 m across: flat, with a rim turned up a hand's breadth, so that no water comes in; and a slit in the rim, so that the rain goes out
static func _leaf(k: Cd) -> String:
	var nm := "win_leaf"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	const N := 72
	for side: Array in [[[[0.004, 0.0], [0.12, 0.002], [0.24, 0.0], [0.36, 0.003], [0.44, 0.0], [0.462, 0.006], [0.474, 0.032], [0.489, 0.066]], 1.0], [[[0.489, 0.066], [0.482, 0.020], [0.470, -0.02]], 1.0]]:
		var rows: Array = []
		for q: Array in side[0]:
			var row := PackedVector3Array()
			for j in N + 1:
				var a := TAU * j / N
				row.append(Vector3(cos(a) * float(q[0]) * 1.7, float(q[1]) + (0.004 * sin(a * 9.0) * float(q[0]) if float(q[0]) < 0.45 else 0.0), sin(a) * float(q[0]) * 1.7))
			rows.append(row)
		if (side[0] as Array).size() == 3:      # (from without its rim is red, as the plant's is)
			p.sheet("ta.#43222a", rows, false, side[1])
			continue
		var b = p.buf("lilyleaf")
		var at: int = b.v.size()
		p.sheet("lilyleaf", rows, false, side[1])
		for row: PackedVector3Array in rows:      # (the picture lies on it as it was taken: from over it)
			for v in row:
				b.u[at] = v2(0.5 + v.x / 1.7, 0.5 + v.z / 1.7)
				at += 1
	return nm


## the flower of it, half a metre wide: open for two nights, white on the first (1), red on the second (2); or still shut (0)
static func _flower(k: Cd, night: int) -> String:
	var open := night > 0
	var hues: Array = ["sk.#cbb2ae", "sk.#efe4da", "sk.#f3ebdf", "sk.#e6bcc0"] if night < 2 else ["sk.#5a0f24", "sk.#8c1a34", "sk.#ab2c46", "sk.#c4566a"]
	var nm := "win_flower_%d" % night
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for q: Array in ([[9, 0.27, 0.10, 0.075, hues[0]], [9, 0.25, 0.42, 0.075, hues[1]], [8, 0.21, 0.80, 0.066, hues[2]], [7, 0.15, 1.12, 0.052, hues[3]]] if open else [[6, 0.22, 1.36, 0.075, "pt.#6d5a52"], [6, 0.21, 1.42, 0.07, "pt.#d9cfc2"]]):
		var n: int = q[0]
		for j in n:
			var a := TAU * (j + float(q[2])) / n
			var tilt: float = q[2]
			var L: float = q[1]
			var W: float = q[3]
			var rows: Array = []
			for i in 7:
				var t := i / 6.0
				var out := 0.03 + L * t * cos(tilt) + 0.05 * sin(t * PI) * sin(tilt)
				var up := 0.02 + L * t * sin(tilt) + 0.035 * sin(t * PI) * cos(tilt)
				var w := W * sin(PI * pow(lerpf(0.12, 1.0, t), 0.8)) * (1.0 if t < 1.0 else 0.0) + 0.001
				var row := PackedVector3Array()
				for u: float in [-1.0, 0.0, 1.0]:
					var x := out - 0.012 * absf(u)
					row.append(Vector3(cos(a) * x - sin(a) * w * u, up + 0.018 * absf(u), sin(a) * x + cos(a) * w * u))
				rows.append(row)
			p.sheet(q[4], rows, false, 1.0, true)
	if open:
		p.lathe("goldn", PackedVector2Array([v2(0.055, 0.02), v2(0.05, 0.07), v2(0.02, 0.085), v2(0.0, 0.08)]), 14)
	return nm


# ------------------------------------------------------------------ the table
static func _table(z: Node3D, k: Cd) -> void:
	# the table grows on the stalk as a leaf does, on three arms; and over it a white cloth
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		var d := Vector3(cos(a), 0.0, sin(a))
		k.tube("bron.v", Cd.bend(PackedVector3Array([Vector3(C.x, 0.24, C.y) + d * 0.08, Vector3(C.x, 0.50, C.y) + d * 0.40, Vector3(C.x, 0.735, C.y) + d * 0.47]), 0.16, 5), 0.021, 8, true)
	k.put(Shed.shroud(k, "win_cloth", [[0.762, 0.13, 0.13, 2.0], [0.760, 0.52, 0.52, 2.0], [0.735, 0.555, 0.555, 2.0], [0.47, 0.595, 0.595, 2.0]], {"key": "sheet.a", "seed": 90, "n": 34, "tag": false}), Transform3D(Basis.IDENTITY, Vector3(C.x, 0.0, C.y)))
	k.sol_cyl(Vector3(C.x, 0.0, C.y), 0.56, 0.77)
	k.lathe_at("bron", C, PackedVector2Array([v2(0.172, 0.758), v2(0.172, 0.776), v2(0.112, 0.795)]), 24)
	for s: float in [-1.0, 1.0]:
		var away := s > 0.0      # (somebody has got up from the eastern one, and did not put it back)
		var at := Vector3(C.x + s * (1.40 if away else 0.98), 0.0, C.y + (0.24 if away else -0.03))
		k.put(_chair(k), Transform3D(Basis(Vector3.UP, -s * PI * 0.5 + (0.52 if away else -0.07)), at))
		k.sol_box(at.x - 0.24, 0.0, at.z - 0.25, at.x + 0.24, 0.95, at.z + 0.25)
		k.put(_cup(k), Transform3D(Basis(Vector3.UP, s * 0.8), Vector3(C.x + s * 0.33, 0.764, C.y + 0.14 * s)))
		k.put(_light(k), Transform3D(Basis.IDENTITY, Vector3(C.x + s * 0.06, 0.764, C.y + s * 0.36)))
		var o: Light3D = z.omni(Vector3(C.x + s * 0.06, 1.05, C.y + s * 0.36), WARM, 1.55, 11.0, EVE.merged({"gi": 1.4, "fog": 0.6, "shadow": s > 0.0, "size": 0.03}))
		z.lamp_under(o, LEVEL, FAR_BIT)
	k.put(_pot(k), Transform3D(Basis(Vector3.UP, 2.2), Vector3(C.x + 0.20, 0.764, C.y - 0.30)))
	# one of them has left something for the other
	k.bx("paper", C.x - 0.36, 0.764, C.y + 0.10 - 0.36, C.x - 0.25, 0.769, C.y + 0.18 - 0.36, 0.0)
	z.thing({"id": "harem.winter.table", "p": Vector3(C.x, 0.8, C.y), "kind": "look", "reach": 2.2})
	z.thing({"id": "harem.winter.note", "p": Vector3(C.x - 0.30, 0.80, C.y - 0.22), "kind": "read", "reach": 1.6})
	for s: float in [-1.0, 1.0]:
		z.thing({"id": "harem.winter.chair.%s" % ("east" if s > 0.0 else "west"), "p": Vector3(C.x + 1.40, 0.5, C.y + 0.24) if s > 0.0 else Vector3(C.x - 1.05, 0.5, C.y), "kind": "sit", "reach": 1.6})


## a chair of bent black wood; whoever sits on it looks to +z
static func _chair(k: Cd) -> String:
	var nm := "win_chair"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("lq.#15110e", PackedVector2Array([v2(0.0, 0.425), v2(0.205, 0.425), v2(0.222, 0.440), v2(0.222, 0.452), v2(0.205, 0.462), v2(0.170, 0.462)]), 30)
	p.lathe("plait", PackedVector2Array([v2(0.172, 0.460), v2(0.0, 0.452)]), 30)
	for q: Array in [[0.15, 0.13], [-0.15, 0.13], [0.14, -0.14], [-0.14, -0.14]]:
		var x: float = q[0]
		var zz: float = q[1]
		p.tube("lq.#15110e", PackedVector3Array([Vector3(x, 0.44, zz), Vector3(x * 1.12, 0.22, zz * 1.18), Vector3(x * 1.32, 0.0, zz * 1.5)]), [0.017, 0.015, 0.013], 8)
	var hoop := PackedVector3Array()
	for j in 29:
		var a := TAU * j / 28.0
		hoop.append(Vector3(cos(a) * 0.168, 0.22, sin(a) * 0.170))
	p.tube("lq.#15110e", hoop, 0.010, 7)
	for q: Array in [[0.195, 0.93, 0.015], [0.115, 0.80, 0.010]]:
		var w: float = q[0]
		var h: float = q[1]
		var arch := PackedVector3Array([Vector3(-w, 0.44, -0.165)])
		for j in 15:
			var a := PI * (1.0 - j / 14.0)
			arch.append(Vector3(cos(a) * w, h - w + sin(a) * w, -0.165 - 0.12 * (h - w + sin(a) * w - 0.44)))
		arch.append(Vector3(w, 0.44, -0.165))
		p.tube("lq.#15110e", arch, q[2], 8)
	return nm


static func _cup(k: Cd) -> String:
	var nm := "win_cup"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("gz.#e6e0d2", PackedVector2Array([v2(0.0, 0.002), v2(0.045, 0.002), v2(0.076, 0.014), v2(0.078, 0.017), v2(0.040, 0.008), v2(0.0, 0.008)]), 22)
	p.lathe("gz.#e6e0d2", PackedVector2Array([v2(0.018, 0.008), v2(0.020, 0.014), v2(0.036, 0.030), v2(0.040, 0.054), v2(0.037, 0.054), v2(0.032, 0.032), v2(0.0, 0.028)]), 22)
	p.lathe("cu.#2c1810", PackedVector2Array([v2(0.035, 0.044), v2(0.0, 0.044)]), 18)
	return nm


static func _pot(k: Cd) -> String:
	var nm := "win_pot"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("gz.#e6e0d2", PackedVector2Array([v2(0.0, 0.0), v2(0.050, 0.0), v2(0.054, 0.010), v2(0.080, 0.045), v2(0.084, 0.080), v2(0.066, 0.125), v2(0.045, 0.140), v2(0.045, 0.148), v2(0.030, 0.160), v2(0.010, 0.166), v2(0.012, 0.180), v2(0.0, 0.186)]), 26)
	p.tube("gz.#e6e0d2", PackedVector3Array([Vector3(0.070, 0.050, 0), Vector3(0.115, 0.075, 0), Vector3(0.130, 0.125, 0), Vector3(0.152, 0.142, 0)]), [0.016, 0.011, 0.008, 0.007], 9, true)
	var h := PackedVector3Array()
	for j in 11:
		var a := lerpf(-1.25, 1.35, j / 10.0)
		h.append(Vector3(-0.072 - 0.052 * cos(a), 0.082 + 0.050 * sin(a), 0))
	p.tube("gz.#e6e0d2", h, 0.0065, 7, true)
	return nm


## a lamp for a table: a foot of bronze, oil, a chimney of thin glass
static func _light(k: Cd) -> String:
	var nm := "win_light"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("bron", PackedVector2Array([v2(0.0, 0.0), v2(0.055, 0.0), v2(0.058, 0.008), v2(0.022, 0.020), v2(0.016, 0.060), v2(0.040, 0.082), v2(0.046, 0.105), v2(0.026, 0.128), v2(0.020, 0.135), v2(0.0, 0.135)]), 22)
	p.lathe("ln.#ffb765", PackedVector2Array([v2(0.0, 0.136), v2(0.011, 0.150), v2(0.009, 0.175), v2(0.0, 0.200)]), 10)
	p.lathe("glass", PackedVector2Array([v2(0.024, 0.132), v2(0.036, 0.165), v2(0.030, 0.215), v2(0.020, 0.262), v2(0.019, 0.310)]), 20)
	return nm


## towards evening somebody wades in and sets a cup of oil on every leaf that will bear one, and lights it; there are six
static func _floats(z: Node3D, m: Cd) -> void:
	var nm := "win_float"
	var p := m.piece(nm)
	Parts.oil_cup(p, Vector3(0.0, 0.150, 0.0), 1.45, "g.oil", "bron.m")
	for q: Array in [[-7.0, -40.3], [-11.9, -39.7], [-5.1, -38.6], [-12.7, -33.6], [-7.7, -31.6], [-11.0, -31.3]]:
		m.put(nm, Transform3D(Basis.IDENTITY, Vector3(q[0], LEVEL + 0.008, q[1])))
		var o: Light3D = z.omni(Vector3(q[0], LEVEL + 0.36, q[1]), WARM, 1.25, 6.0, EVE.merged({"gi": 1.5, "fog": 0.8, "by": 0.0, "size": 0.04}, true))
		z.lamp_under(o, LEVEL, FAR_BIT)


# ------------------------------------------------------------------ what stands round it
static func _palms(z: Node3D, k: Cd, m: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2207
	for q: Array in PALMS:
		_palm(m, v2(q[0], q[1]), q[2], q[3], q[4], rng)
		k.sol_cyl(Vector3(q[0], 0.0, q[1]), 0.19, 3.0)
	for q: Array in FERNS:      # tree ferns: a black foot, and a wheel of fronds one walks under
		var h: float = q[2]
		var l := PackedVector3Array()
		var rr := PackedFloat32Array()
		var lean := v2(rng.randf_range(-0.14, 0.14), rng.randf_range(-0.14, 0.14))
		for j in 9:
			var t := j / 8.0
			l.append(Vector3(float(q[0]) + lean.x * t * t * h, h * t - 0.05, float(q[1]) + lean.y * t * t * h))
			rr.append(lerpf(0.18, 0.088, sqrt(t)) * (1.0 + 0.07 * sin(j * 2.6)))
		m.tube("gnarl.d", l, rr, 11, true)
		k.sol_cyl(Vector3(q[0], 0.0, q[1]), 0.17, h)
		_fronds(m, l[8], 13, 1.15 + 0.32 * h, rng)


## the wheel of a tree fern: n fronds, each with its two rows of leaflets, wide in the middle, all in one plane, that goes up, out and over
static func _fronds(k: Cd, top: Vector3, n: int, long: float, rng: RandomNumberGenerator, within := Rect2(X0 + 0.2, Z0 + 0.2, X1 - X0 - 0.4, Z1 - Z0 - 0.4)) -> void:
	for i in n:
		var a := i * 2.39996 + rng.randf_range(-0.15, 0.15)
		var d := v2(cos(a), sin(a))
		var room := minf((within.end.x - top.x) / maxf(d.x, 1e-3) if d.x > 0.0 else (within.position.x - top.x) / minf(d.x, -1e-3), (within.end.y - top.z) / maxf(d.y, 1e-3) if d.y > 0.0 else (within.position.y - top.z) / minf(d.y, -1e-3))
		var L := minf(long * rng.randf_range(0.85, 1.1), room * 1.15)
		if L < 0.7:
			continue
		var age := float(i) / n
		var th := lerpf(1.15, 0.45, age)
		var rib := PackedVector3Array()
		var out := PackedVector3Array()
		var p := top - Vector3(0, 0.05, 0)
		const S := 12
		for j in S + 1:
			var w := Vector3(d.x * cos(th), sin(th), d.y * cos(th))
			rib.append(p)
			out.append(w)
			p += w * L / S
			th -= (1.25 + 0.45 * age) / S * (0.55 + 0.9 * j / S)
		k.tube("gnarl.d", rib, [0.016, 0.014, 0.012, 0.011, 0.010, 0.009, 0.008, 0.007, 0.006, 0.005, 0.004, 0.003, 0.002], 5)
		var across := Vector3(-d.y, 0, d.x)
		const F := 26
		for j in F:
			var t := lerpf(0.10, 0.985, (j + 0.5) / F)
			var c := mini(S - 1, int(t * S))
			var o := rib[c].lerp(rib[c + 1], t * S - c)
			var f := out[c]
			var up := across.cross(f).normalized()
			if up.y < 0.0:
				up = -up
			var l := L * 0.27 * pow(sin(PI * lerpf(0.10, 0.94, t)), 0.75)
			for s: float in [-1.0, 1.0]:
				var g := (across * s + f * 0.22 - up * 0.10).normalized()
				var w := f * L * 0.0155
				var mid := o + g * l * 0.55 - up * l * 0.03
				var tip := o + g * l - up * l * 0.16
				for face: float in [1.0, -1.0]:
					k.quad("leaffern", o - w * 0.7, o + w * 0.7, mid + w, mid - w, up * face)
					k.face("leaffern", PackedVector3Array([mid - w, mid + w, tip]), up * face)


## a feather palm: a ringed trunk and n fronds, each of its leaflets by itself; none grows into a wall
static func _palm(k: Cd, at: Vector2, h: float, n: int, long: float, rng: RandomNumberGenerator) -> void:
	var line := PackedVector3Array()
	var rr := PackedFloat32Array()
	var bend := v2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized() * 0.085 * h
	var m := roundi(h / 0.09)
	for j in m + 1:
		var t := float(j) / m
		var p := at + bend * (t * t - 0.25 * sin(t * PI))
		line.append(Vector3(p.x, h * t - 0.05, p.y))
		rr.append(lerpf(0.105, 0.062, t) + 0.075 * exp(-t * 11.0) + (0.007 if j % 2 == 0 else -0.002))
	k.tube("gnarl.d", line, rr, 12, true)
	var top := line[m]
	k.ball("gnarl.d", top + Vector3(0, 0.02, 0), 0.13, 10)
	for i in n:
		var a := i * 2.39996 + rng.randf_range(-0.2, 0.2)
		var d := v2(cos(a), sin(a))
		var room := minf((X1 - 0.25 - at.x) / maxf(d.x, 1e-3) if d.x > 0.0 else (X0 + 0.25 - at.x) / minf(d.x, -1e-3), (Z1 - 0.25 - at.y) / maxf(d.y, 1e-3) if d.y > 0.0 else (Z0 + 0.25 - at.y) / minf(d.y, -1e-3))
		var L := minf(long * rng.randf_range(0.86, 1.08), room * 1.25)
		if L < 1.0:
			continue
		var age := float(i) / n      # the youngest stand up, the oldest hang
		var rise := lerpf(1.25, 0.10, age)
		var rib := PackedVector3Array()
		var out := PackedVector3Array()
		var p := top
		var th := rise
		const S := 14
		for j in S + 1:
			var way_ := Vector3(d.x * cos(th), sin(th), d.y * cos(th))
			rib.append(p)
			out.append(way_)
			p += way_ * L / S
			th -= (1.55 + 0.5 * age) / S * (0.45 + 1.1 * j / S)
		k.tube("leafpalm", rib, [0.020, 0.017, 0.015, 0.014, 0.012, 0.011, 0.010, 0.009, 0.008, 0.007, 0.006, 0.005, 0.004, 0.003, 0.002], 5)
		var across := Vector3(-d.y, 0, d.x)
		const F := 30
		for j in F:
			var t := lerpf(0.13, 0.985, (j + 0.5) / F)
			var c := mini(S - 1, int(t * S))
			var o := rib[c].lerp(rib[c + 1], t * S - c)
			var f := out[c]
			var up := across.cross(f).normalized()
			if up.y < 0.0:
				up = -up
			var l := L * 0.30 * pow(sin(PI * lerpf(0.16, 0.95, t)), 0.6)
			for s: float in [-1.0, 1.0]:
				var g := (across * s * 0.80 + f * (0.42 + 0.35 * t) + up * 0.24).normalized()
				var w := f * 0.017
				var mid := o + g * l * 0.55
				var tip := o + g * l * 0.92 - Vector3(0, l * (0.26 + 0.22 * age), 0)
				var nn := g.cross(f).normalized() * s
				if nn.y < 0.0:
					nn = -nn
				for face: float in [1.0, -1.0]:
					k.quad("leafpalm", o - w, o + w, mid + w * 0.9, mid - w * 0.9, nn * face)
					k.face("leafpalm", PackedVector3Array([mid - w * 0.9, mid + w * 0.9, tip]), nn * face)


# ------------------------------------------------------------------ it drips
## a drop: one metre long from where it hangs, scaled where it is put
static func _drop(k: Cd) -> String:
	var nm := "raindrop"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("drop", PackedVector2Array([v2(0.0, -1.0), v2(0.10, -0.985), v2(0.20, -0.94), v2(0.285, -0.855), v2(0.325, -0.74), v2(0.318, -0.62), v2(0.265, -0.47), v2(0.18, -0.31), v2(0.10, -0.17), v2(0.045, -0.07), v2(0.03, 0.0)]), 30)
	p.lathe("bron", PackedVector2Array([v2(0.032, -0.035), v2(0.045, -0.02), v2(0.045, 0.02), v2(0.0, 0.03)]), 12)
	return nm


const HANG := [[2, 2.20, 0.62], [9, 3.85, 0.88], [17, 5.85, 0.70], [23, 2.95, 0.52], [30, 4.80, 0.94], [35, 7.0, 0.60], [41, 3.85, 0.74], [46, 5.85, 1.02], [52, 4.80, 0.56], [6, 7.0, 0.80], [27, 8.25, 0.66], [13, 8.25, 0.90]]


static func _drops(z: Node3D, k: Cd, m: Cd) -> void:
	for i in HANG.size():      # solid glass, hung where a rib crosses a web: each has the whole garden in it, upside down
		var q: Array = HANG[i]
		var r: float = q[1]
		var c := over(way(q[0], r), r, -deep(r) + 0.01)
		m.put(_drop(m), Transform3D(Basis(Vector3.UP, i * 1.0).scaled(Vector3.ONE * float(q[2])), c))
	z.thing({"id": "harem.winter.drops", "p": over(way(46, 5.85), 5.85, -1.2), "kind": "look", "reach": 9.0})
	# and one that falls, every so often, into the water by the table
	var top := over(way(9, 3.85), 3.85, -deep(3.85) - 0.88)
	var w := Cd.new()
	w.put(_drop(w), Transform3D(Basis.from_scale(Vector3.ONE * 0.075), Vector3.ZERO))
	var d: Node3D = z.mover("Drip", w, Transform3D(Basis.IDENTITY, top), false)
	var rings: Array = []
	for i in 3:
		var r := Cd.new()
		var hoop := PackedVector3Array()
		for u in 41:
			hoop.append(Vector3(cos(TAU * u / 40.0), 0.0, sin(TAU * u / 40.0)))
		r.tube("silv", hoop, 0.006, 4)
		var n: Node3D = z.mover("Ring%d" % i, r, Transform3D(Basis.IDENTITY, Vector3(top.x, LEVEL + 0.004, top.z)), false)
		n.visible = false
		rings.append(n)
	var st := {"t": 0.0}
	var fall := sqrt(2.0 * (top.y - LEVEL) / 9.81)
	z.tick(func(dt: float) -> void:
		var t := float(st["t"]) + dt
		if t > 9.0:
			t = 0.0
		var hit := 4.5 + fall
		if float(st["t"]) < hit and t >= hit and z.host != null:
			z.host.sound("drip", z.to_global(Vector3(top.x, 0.1, top.z)), 0.8)
		st["t"] = t
		if t < 4.5:      # (it gathers, it goes, it is a ring)
			var g := smoothstep(0.0, 1.0, t / 4.5)
			d.visible = true
			d.transform = Transform3D(Basis.from_scale(Vector3(0.35 + 0.65 * g, 0.35 + 0.65 * g + 0.25 * smoothstep(0.86, 1.0, g), 0.35 + 0.65 * g)), top)
		elif t < hit:
			d.transform = Transform3D(Basis.IDENTITY, top - Vector3(0, 4.905 * (t - 4.5) * (t - 4.5), 0))
		else:
			d.visible = false
		for i in 3:
			var a := (t - hit - 0.22 * i) / 1.9
			var n: Node3D = rings[i]
			n.visible = a > 0.0 and a < 1.0
			if n.visible:
				var s := lerpf(0.03, 0.95 - 0.18 * i, sqrt(a))
				n.transform = Transform3D(Basis.from_scale(Vector3(s, 1.0 - a, s)), Vector3(top.x, LEVEL + 0.003, top.z)))


# ------------------------------------------------------------------ where the gardener stands
static func _corner(z: Node3D, k: Cd) -> void:
	# against the south wall between the two doors, out of both their sights: a slab on two trestles, seedlings under bells, a can, a list
	var b := Vector3(-14.6, 0.0, -26.62)
	k.push(Transform3D(Basis(Vector3.UP, PI), b))      # (its front looks north)
	k.bx("cu.#33322f", -1.05, 0.80, -0.32, 1.05, 0.85, 0.32, 0.012, "")
	for x: float in [-0.80, 0.80]:
		k.bx("smok.w", x - 0.035, 0.0, -0.26, x + 0.035, 0.80, 0.26, 0.006, "b")
	k.bx("smok.w", -0.80, 0.18, -0.24, 0.80, 0.21, 0.24, 0.004, "")
	for j in 5:
		var x := -0.80 + 0.31 * j
		k.put(_bell(k), Transform3D(Basis(Vector3.UP, j).scaled(Vector3.ONE * (0.92 + 0.08 * (j % 3))), Vector3(x, 0.85, -0.10 + 0.05 * (j % 2))))
	k.sol_box(-1.05, 0.0, -0.32, 1.05, 0.86, 0.32)
	k.put(_can(k), Transform3D(Basis(Vector3.UP, 0.7), Vector3(-0.42, 0.21, 0.02)))
	k.put(_can(k), Transform3D(Basis(Vector3.UP, -1.9), Vector3(1.42, 0.0, 0.10)))
	k.pop()
	z.thing({"id": "harem.winter.bench", "p": Vector3(-14.4, 1.0, -26.9), "kind": "look", "reach": 1.9})
	z.thing({"id": "harem.winter.list", "p": Vector3(-15.5, 1.0, -26.9), "kind": "read", "reach": 1.7})
	k.bx("paper", -15.62, 0.852, -26.80, -15.40, 0.862, -26.50, 0.0)
	# what tells how damp it is: one hair in a brass frame. It is the Valide's
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-7.95, 1.52, Z1)))
	k.bx("wal", -0.085, -0.24, 0.0, 0.085, 0.26, 0.022, 0.004, "n")
	for q: Array in [[0.0, 0.215], [0.0, -0.10]]:
		k.lathe_z("brass", Vector3(q[0], q[1], 0.022), 0.011, 0.014, 12)
	k.tube("hairw", PackedVector3Array([Vector3(0, 0.215, 0.031), Vector3(0, -0.10, 0.031)]), 0.0005, 3)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, -0.10, 0.024)))
	for j in 11:      # beads for degrees
		var a := lerpf(-0.95, 0.95, j / 10.0) - PI * 0.5
		k.ball("horn" if j != 8 else "jet", Vector3(cos(a) * 0.075, sin(a) * 0.075, 0.0), 0.0042, 6)
	k.tube("steel", PackedVector3Array([Vector3(0, 0.012, 0.010), Vector3(0.034, -0.062, 0.010)]), 0.0012, 4)
	k.pop()
	k.pop()
	z.thing({"id": "harem.winter.hair", "p": Vector3(-7.95, 1.5, Z1 - 0.1), "kind": "look", "reach": 1.8})
	# ... and oil among the leaves, on iron stakes, so that what grows has the light behind it
	var stake := "win_stake"
	var p := k.piece(stake)
	p.tube("iron", PackedVector3Array([Vector3(0, 0, 0), Vector3(0.012, 0.42, 0.0), Vector3(0, 0.90, 0)]), 0.0075, 6)
	p.lathe("iron", PackedVector2Array([v2(0.0, 0.885), v2(0.060, 0.895), v2(0.072, 0.912), v2(0.066, 0.914), v2(0.0, 0.906)]), 16)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.906, 0)))
	p.put_flat(_light(k), Transform3D.IDENTITY, k)
	p.pop()
	for q: Array in [[-17.3, -42.9], [-9.4, -45.0], [-1.1, -42.7], [1.6, -36.2], [-1.2, -30.3], [-17.6, -30.9], [-19.9, -37.4]]:
		k.put(stake, Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(q[0], 0.0, q[1])))
		z.omni(Vector3(q[0], 1.36, q[1]), WARM, 2.3, 9.0, EVE.merged({"gi": 1.3, "fog": 0.5, "by": 0.0, "spec": 0.1}, true))
	# a lamp at each of the two doors, low, for whoever comes late
	for x: float in [-7.75, -0.35]:
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(x, 2.05 if x > -5.0 else 2.15, Z1)))
		k.put(Parts.arm_lamp(k, "g.oil", "bron"), Transform3D.IDENTITY)
		k.pop()
		z.omni(Vector3(x, 2.2, Z1 - 0.42), WARM, 0.42, 5.5, EVE.merged({"gi": 0.9, "fog": 0.4}))


static func _bell(k: Cd) -> String:
	var nm := "win_bell"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("cu.#7d4a30", PackedVector2Array([v2(0.0, 0.0), v2(0.055, 0.0), v2(0.068, 0.075), v2(0.072, 0.078), v2(0.062, 0.078), v2(0.0, 0.066)]), 18)
	for j in 3:
		var a := j * 2.1
		p.tube("leafdark", PackedVector3Array([Vector3(0.01 * cos(a), 0.066, 0.01 * sin(a)), Vector3(0.022 * cos(a), 0.10, 0.022 * sin(a)), Vector3(0.045 * cos(a), 0.115 + 0.01 * j, 0.045 * sin(a))]), [0.003, 0.003, 0.012], 5, true)
	p.lathe("glass", PackedVector2Array([v2(0.105, 0.0), v2(0.108, 0.004), v2(0.106, 0.13), v2(0.090, 0.180), v2(0.050, 0.212), v2(0.012, 0.220), v2(0.012, 0.232), v2(0.022, 0.244), v2(0.0, 0.256)]), 24)
	return nm


static func _can(k: Cd) -> String:
	var nm := "win_can"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("copp.k", PackedVector2Array([v2(0.0, 0.0), v2(0.105, 0.0), v2(0.108, 0.01), v2(0.100, 0.20), v2(0.070, 0.235), v2(0.066, 0.26), v2(0.060, 0.258), v2(0.062, 0.23)]), 24)
	p.tube("copp.k", PackedVector3Array([Vector3(0.095, 0.04, 0), Vector3(0.20, 0.13, 0), Vector3(0.33, 0.29, 0)]), [0.018, 0.013, 0.010], 9)
	p.push(Transform3D(Basis(Vector3(0, 0, 1), -0.75), Vector3(0.325, 0.285, 0)))
	p.lathe("copp.k", PackedVector2Array([v2(0.010, 0.0), v2(0.032, 0.030), v2(0.030, 0.035), v2(0.0, 0.038)]), 14)
	p.pop()
	var h := PackedVector3Array()
	for j in 11:
		var a := lerpf(-0.5, 2.7, j / 10.0)
		h.append(Vector3(-0.045 - 0.115 * cos(a - 1.1), 0.19 + 0.115 * sin(a - 0.35), 0))
	p.tube("copp.k", h, 0.008, 7, true)
	return nm


# ------------------------------------------------------------------ the beds
static func _grow(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var walks := [Garden.snake(PackedVector2Array([v2(-6.5, -25.7), v2(-6.5, -26.8), v2(-6.7, -28.4)]), 0.4), Garden.snake(PackedVector2Array([v2(1.0, -25.7), v2(0.9, -26.9), v2(-0.6, -28.9), v2(-3.2, -31.0)]), 0.4)]
	var free := func(x: float, w: float, by: float) -> bool:      # is it open ground there, `by` metres from any way
		var p := v2(x, w)
		if p.distance_to(C) < WALK + 0.10 + by or x < X0 + 0.24 or x > X1 - 0.24 or w < Z0 + 0.24 or w > Z1 - 0.24:
			return false
		if x > -16.0 and x < -12.6 and w > -28.1:      # (where the gardener stands)
			return false
		for l: PackedVector2Array in walks:
			for q in l:
				if q.distance_to(p) < 0.80 + by:
					return false
		return true
	# the ground is heaped up behind the ways, as one does it under glass: so whatever stands at the back is seen over what stands in front
	var bank := func(x: float, w: float) -> float:
		var p := v2(x, w)
		var by := minf(p.distance_to(C) - WALK, minf(maxf(maxf(-16.0 - x, x + 12.6), -28.1 - w), 9.0))
		for l: PackedVector2Array in walks:
			for q in l:
				by = minf(by, q.distance_to(p) - 0.90)
		var wall := minf(minf(x - X0, X1 - x), minf(w - Z0, Z1 - w))
		return 0.46 * smoothstep(0.05, 2.0, by) * smoothstep(0.22, 1.0, wall) * (0.8 + 0.35 * sin(x * 1.9 + w * 0.7) * sin(w * 1.6))
	var rows: Array = []
	for j in 52:
		var row := PackedVector3Array()
		for i in 62:
			var p := v2(lerpf(X0, X1, i / 61.0), lerpf(Z0, Z1, j / 51.0))
			row.append(Vector3(p.x, -0.028 + float(bank.call(p.x, p.y)) if p.distance_to(C) > WALK - 0.15 else -0.9, p.y))
		rows.append(row)
	for j in 51:      # (not under the water: what is seen in that is the room once more, and it is drawn there)
		var i := 0
		while i < 61:
			var e := i
			while e < 61:
				var dry := true
				for q: Vector3 in [rows[j][e], rows[j][e + 1], rows[j + 1][e], rows[j + 1][e + 1]]:
					dry = dry and v2(q.x, q.z).distance_to(C) > POOL + 0.35
				if not dry:
					break
				e += 1
			if e > i:
				k.sheet("soil.k", [(rows[j] as PackedVector3Array).slice(i, e + 1), (rows[j + 1] as PackedVector3Array).slice(i, e + 1)], false, -1.0)
			i = e + 1
	k.push(Transform3D.IDENTITY)
	var x := X0 + 0.4
	while x < X1 - 0.2:      # the ground is not seen
		var w := Z0 + 0.4
		while w < Z1 - 0.2:
			var p := v2(x + rng.randf_range(-0.2, 0.2), w + rng.randf_range(-0.2, 0.2))
			if free.call(p.x, p.y, 0.12):
				var far: float = p.distance_to(C) - WALK
				var y: float = -0.03 + float(bank.call(p.x, p.y))
				var near_win := p.y > -28.0 and p.x > -11.4
				var pick := rng.randf()
				# along the first one's way everything flowers white, along the other's red
				var by := [99.0, 99.0]
				for l in 2:
					for q: Vector2 in walks[l]:
						by[l] = minf(by[l], q.distance_to(p))
				if minf(by[0], by[1]) < 1.75 and pick < 0.72:
					var first: bool = by[0] < by[1]
					var pot: Array = ["orchid", "spike", "spike", "orchid"] if first else ["firelily", "trumpet", "spider", "firelily"]
					g.put(pot[rng.randi() % 4], Vector3(p.x, y, p.y), INF, rng.randf_range(0.80, 1.2))
				elif far < 0.75 or near_win:
					g.put(["sprig.d", "sprig.d", "fern.d"][rng.randi() % 3], Vector3(p.x, y, p.y), INF, rng.randf_range(0.55, 0.85))
				elif far > 2.1 and pick < 0.26:      # (at the back they stand as high as a child)
					g.put(["paddle.d", "paddle.d", "lobelia", "treelily.d"][rng.randi() % 4], Vector3(p.x, y, p.y), INF, rng.randf_range(0.60, 0.95))
				elif far > 1.2 and pick < 0.42:
					g.put(["fern.d", "cornlily.d", "ferng.d"][rng.randi() % 3], Vector3(p.x, y, p.y), INF, rng.randf_range(1.05, 1.45))
				elif pick < 0.10:
					g.put("blood", Vector3(p.x, y, p.y), INF, rng.randf_range(0.75, 1.10))
				elif pick < 0.50:
					g.put("fern.d", Vector3(p.x, y, p.y), INF, rng.randf_range(0.80, 1.25))
				elif pick < 0.62:
					g.put("pleat.d", Vector3(p.x, y, p.y), INF, rng.randf_range(0.70, 1.0))
				elif pick < 0.90:
					g.put("ferng.d", Vector3(p.x, y, p.y), INF, rng.randf_range(0.80, 1.15))
				else:
					g.put("sprig.d", Vector3(p.x, y, p.y), INF, 0.9)
			w += 0.52
		x += 0.52
	k.pop()
	# on the palms sit others, that have never needed the ground
	for q: Array in PALMS:
		for i in 4:
			var a := i * 2.4 + float(q[0])
			g.put("orchid", Vector3(float(q[0]) + cos(a) * 0.12, 1.15 + 0.52 * i, float(q[1]) + sin(a) * 0.12), a, 0.62)
	# the big leaves stand by themselves, where one has to go round them
	for q: Array in [[-17.4, -39.6, 1.10], [-0.6, -39.7, 1.05], [-17.7, -31.0, 1.0], [-0.2, -33.6, 0.95], [-10.6, -45.0, 0.95], [-4.4, -45.0, 0.9], [-20.0, -45.0, 1.2], [2.0, -45.0, 1.15], [-19.9, -27.3, 1.1], [2.1, -28.6, 0.8]]:
		g.put("paddle.d", Vector3(q[0], -0.03 + float(bank.call(q[0], q[1])), q[1]), INF, q[2])
