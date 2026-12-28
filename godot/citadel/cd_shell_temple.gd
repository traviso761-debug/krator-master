extends RefCounted
## THE TEMPLE FROM WITHOUT (2026-12-24, its neck again on 12-25: PLAN.md 2a): a white house in eight sides, a smaller one on it, a white flask on that, and where such houses
## elsewhere have a pair of painted eyes on each of the four sides of their neck, a round mouth, wider than two men are tall, narrowing in seven rings of cells
## into the dark. *It does not call, it sings*: what is sung in the well below comes out of them; at night, when nobody is there, the upper water wheel fills two bellows
## and they breathe. Over them thirteen gilt rings.
## It stands a hand lower than the Dome in Air, as the abbot was told; the sun and the moon on the top are not building *(p)*.
## Behind it: the works with a water wheel on either side of its two stepped frames of stone, and the monks' yard, on which nobody has spent anything.
const Cd := preload("res://citadel/cd_kit.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Temple := preload("res://citadel/cd_z_temple.gd")
const AT := Vector3(-112.0, 1.5, 204.0)
const FOOT := -1.2          # how far below the floor its walls begin
const ROUND := {"lean": 0.05, "foot": [["poly", 1.55, 0.10]], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 1.0, "disc": 2.4}, "cap": "cu.bk", "crest": ""}
const HOUSE := {"lean": 0.05, "foot": [["poly", 1.3, 0.08]], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 0.7, "disc": 0.0}, "cap": "cu.bk", "crest": ""}
const PLAIN := {"lean": 0.05, "foot": [["poly", 0.9, 0.06]], "body": "pt.wh", "frieze": {}, "cap": "cu.bk", "crest": ""}
const WARM := Color(1.0, 0.74, 0.44)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the temple's own places in the world's axes
static func w2(x: float, z: float) -> Vector2:
	return v2(AT.x + x, AT.z + z)


static func out_(p: PackedVector2Array) -> PackedVector2Array:
	return Cd.moved(p, v2(AT.x, AT.z))


static func draw(z: Node3D) -> void:
	_round(z)
	_works(z)
	_cells(z)
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, AT))
	_vase(k)
	for j in 4:
		_mouth(k, j)
	_spire(k)
	_bridge(k)
	_pipe(k)
	Temple.frames(k)
	_flags(k)
	k.pop()
	_lamps(z)


# ------------------------------------------------------------------ eight sides, twice
static func _round(z: Node3D) -> void:
	var ops := {}
	for j in 8:
		ops[j] = []
		for x: float in Temple.slots(j):
			(ops[j] as Array).append({"x": x, "y": float(Temple.SLOT[3]) - FOOT, "w": Temple.SLOT[0], "h": float(Temple.SLOT[4]) - float(Temple.SLOT[3]), "head": "flat", "orders": [[0.13, -0.03, "pt.bk"], [0.05, 0.03, "gilt"]], "rev": "", "deep": 0.0, "sill": ""})
	(ops[2] as Array).append({"x": 0.0, "y": Temple.SHAFT - 0.42 - FOOT, "w": 0.84, "h": 0.84, "head": "circle", "n": 28, "bare": true})
	Shell.block(z, out_(Temple.octa(Temple.FACE - Temple.LEAN * FOOT)), AT.y + FOOT, AT.y + 6.4, ROUND, ops, {"hole": out_(Temple.octa(9.0)), "reach": 2.0,
		"doors": {"temple.kora": {"n": 14, "orders": [[0.10, -0.06, "gilt"], [0.34, 0.12, "cu.sl"], [0.06, 0.05, "gilt"], [0.20, 0.06, "gz.ma"], [0.06, 0.04, "gilt"]], "rev": "pt.wh", "sill": "cu.sl"}}})
	Shell.block(z, out_(Temple.octa(9.80)), AT.y + 5.7, AT.y + 10.0, {"lean": 0.05, "foot": [], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 1.0, "disc": 1.9}, "cap": "cu.bk", "crest": ""}, {}, {"behind": false, "bare": true, "gold": "", "solid": false})
	# a word over the door, in gold on slate: the line that is sung there
	var k: Cd = z.k
	k.push(Shell.frame(w2(5.8, -14.06), w2(-5.8, -14.06), w2(0, -60), AT.y + FOOT, 0.05))
	var id := "revive"
	var h := 0.52
	var L := k.song_long(id, h)
	var x0 := 5.8 - L * 0.5
	k.bx("cu.bk", x0 - 0.18, 5.46, 0.0, x0 + L + 0.18, 6.18, 0.06, 0.01, "n")
	k.song("ink.b", id, x0, 5.55, h, 0.066, L)
	k.pop()


# ------------------------------------------------------------------ the flask
static func _vase(k: Cd) -> void:
	# it sits in an open lotus
	var rows: Array = []
	for t in 7:
		var s := t / 6.0
		rows.append([Cd.fluted(9.30 + 0.86 * sin(PI * 0.5 * s), 48, 0.045 * (0.3 + s), 0.0, 6, false), 10.10 + 1.0 * s])
	k.loft("pt.wh", rows)
	k.lathe("gilt", PackedVector2Array([v2(9.2, 10.98), v2(9.92, 11.02), v2(10.02, 11.10), v2(9.92, 11.19), v2(9.4, 11.24)]), 96)
	var prof := PackedVector2Array()
	for q: Array in [[9.30, 11.20], [9.55, 11.9], [9.86, 12.9], [10.12, 14.0], [10.24, 15.0], [10.18, 15.9], [9.86, 16.8], [9.24, 17.7], [8.30, 18.5], [7.15, 19.15], [6.0, 19.62], [5.0, 19.95], [4.72, 20.25]]:
		prof.append(v2(q[0], q[1]))
	var fine := PackedVector2Array()
	for j in prof.size() - 1:
		var p0 := prof[maxi(j - 1, 0)]
		var p3 := prof[mini(j + 2, prof.size() - 1)]
		for t in 3:
			fine.append(prof[j].cubic_interpolate(prof[j + 1], p0, p3, t / 3.0))
	fine.append(prof[-1])
	k.lathe("pt.wh", fine, 96)
	# the shoulder's gilt line, and from it sixteen swags with a wheel at each knot
	var at := func(y: float) -> Array:      # [radius, slope] of the flask at y
		for j in fine.size() - 1:
			if y <= fine[j + 1].y:
				var t := (y - fine[j].y) / (fine[j + 1].y - fine[j].y)
				var d := (fine[j + 1] - fine[j]).normalized()
				return [lerpf(fine[j].x, fine[j + 1].x, t), v2(d.y, -d.x)]
		return [4.7, v2(1, 0)]
	var line := func(yf: Callable, w: float) -> void:
		var pts := PackedVector3Array()
		var nr := PackedVector3Array()
		for j in 193:
			var a := TAU * j / 192.0
			var q: Array = at.call(yf.call(a))
			var n: Vector2 = q[1]
			pts.append(Vector3(cos(a) * float(q[0]), yf.call(a), sin(a) * float(q[0])))
			nr.append(Vector3(cos(a) * n.x, n.y, sin(a) * n.x))
		k.strap("gilt", pts, nr, w, w * 0.45)
	line.call(func(_a: float) -> float: return 16.35, 0.20)
	line.call(func(a: float) -> float: return 16.15 - 1.75 * absf(sin(a * 8.0)), 0.085)
	line.call(func(a: float) -> float: return 16.10 - 1.35 * absf(sin(a * 8.0)), 0.040)
	for j in 16:
		var a := TAU * j / 16.0
		var q: Array = at.call(15.98)
		var n := Vector3(cos(a) * (q[1] as Vector2).x, (q[1] as Vector2).y, sin(a) * (q[1] as Vector2).x)
		k.put(k.wheel_part("gilt", 8, 0.16), Transform3D(Basis.looking_at(-n, Vector3.UP).scaled(Vector3.ONE * 0.42), Vector3(cos(a), 0, sin(a)) * (float(q[0]) + 0.06) + Vector3(0, 15.98, 0)))
		k.push(Transform3D(Basis.looking_at(-n, Vector3.UP), Vector3(cos(a), 0, sin(a)) * float(q[0]) + Vector3(0, 15.98, 0)))
		k.lathe_z("gz.ma", Vector3(0, 0, 0.0), 0.47, 0.035, 24)
		k.pop()


# ------------------------------------------------------------------ the neck, and who sings
const NECK := 3.35         # half as wide
const N0 := 20.1
const N1 := 26.0


static func _mouth(k: Cd, j: int) -> void:
	k.push(Transform3D(Basis(Vector3.UP, j * PI * 0.5), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, 0, NECK)))
	const MID := 23.14
	const R := 2.30
	k.skin("pt.ox", -NECK, NECK, N0, N1, [Cd.moved(Cd.outline("circle", R * 2.0 + 0.16, R * 2.0 + 0.16, 18), v2(0, MID - R - 0.08))])
	for s: float in [-1.0, 1.0]:
		k.bx("gilt", s * NECK - 0.09, N0, -0.09, s * NECK + 0.09, N1, 0.09, 0.02, "tb")
	k.bx("cu.bk", -NECK - 0.12, N0 + 0.02, -0.05, NECK + 0.12, N0 + 0.20, 0.16, 0.02, "n")
	k.bx("gilt", -NECK - 0.15, N0 + 0.20, -0.05, NECK + 0.15, N0 + 0.31, 0.20, 0.02, "n")
	# (y goes into the wall)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, MID, 0)))
	k.lathe("cu.sl", PackedVector2Array([v2(R - 0.02, 0.06), v2(R - 0.02, -0.10), v2(R + 0.04, -0.16), v2(R + 0.16, -0.16), v2(R + 0.22, -0.10), v2(R + 0.22, 0.04)]), 72)
	k.lathe("gilt", PackedVector2Array([v2(R + 0.21, 0.0), v2(R + 0.21, -0.07), v2(R + 0.27, -0.07), v2(R + 0.27, 0.0)]), 72)
	var rs := PackedFloat32Array([R, 2.08, 1.83, 1.57, 1.32, 1.09, 0.89, 0.73])
	k.honey_ring(["gz.#c8922a", "gz.#b5742a", "gz.#2a8a8c", "gz.#1d5f86", "gz.#213f7c", "gz.#1d2657", "gz.#14142e"], "gilt.2", Vector2.ZERO, rs, 0.0, 0.25, 24)
	k.lathe("void", PackedVector2Array([v2(0.75, 1.72), v2(0.75, 2.10), v2(0.0, 2.10)]), 32, 0.0, TAU, true)
	k.pop()
	k.pop()


# ------------------------------------------------------------------ thirteen rings, a parasol, a moon and a sun
static func _spire(k: Cd) -> void:
	for q: Array in [[NECK + 0.10, 26.0, 26.22, "cu.bk"], [NECK + 0.32, 26.22, 26.44, "gilt"], [NECK + 0.56, 26.44, 26.72, "pt.ma"], [NECK + 0.74, 26.72, 26.94, "gilt"]]:
		var w: float = q[0]
		k.prism(q[3], Cd.rect2(-w, -w, w, w), q[1], q[2])
	for j in 4:
		k.push(Transform3D(Basis(Vector3.UP, j * PI * 0.5), Vector3.ZERO))
		k.crest("gilt", PackedVector2Array([v2(-NECK - 0.6, NECK + 0.62), v2(NECK + 0.6, NECK + 0.62)]), 26.94, 0.74, 0.92, {"kind": "leaf", "t": 0.12, "far": 900.0})
		k.pop()
	k.lathe("gilt", PackedVector2Array([v2(3.3, 26.94), v2(3.2, 27.3), v2(2.75, 27.55), v2(2.6, 27.75)]), 48)
	var prof := PackedVector2Array()
	for j in 13:
		var r := lerpf(2.62, 0.78, j / 12.0)
		var y := 27.75 + 0.55 * j
		prof.append_array([v2(r * 0.80, y), v2(r * 0.97, y + 0.09), v2(r, y + 0.21), v2(r * 0.97, y + 0.33), v2(r * 0.80, y + 0.42)])
		k.lathe("pt.ma", PackedVector2Array([v2(r * 0.79, y + 0.41), v2(r * 0.79, y + 0.56)]), 40)
	for j in 13:
		k.lathe("gilt", prof.slice(j * 5, j * 5 + 5), 48)
	# the parasol
	k.lathe("gilt", PackedVector2Array([v2(0.62, 34.75), v2(0.55, 35.0), v2(1.9, 35.02), v2(2.1, 35.08), v2(2.1, 35.20), v2(1.5, 35.42), v2(0.7, 35.62), v2(0.34, 35.80), v2(0.30, 36.1)]), 48)
	for j in 24:      # its skirt: a pierced leaf and a bell by turns
		var a := TAU * j / 24.0
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a) * 2.08, 35.06, sin(a) * 2.08)))
		var leaf := PackedVector2Array([v2(0, -0.62), v2(0.16, -0.34), v2(0.25, 0.02), v2(-0.25, 0.02), v2(-0.16, -0.34)])
		k.plate("gilt.2", leaf, 0.0)
		k.pop()
	# the moon on its back, the sun in it: not building, the monks say, and higher than anything in the citadel by two hands
	for s: float in [1.0, -1.0]:
		k.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 37.0, 0)))
		var moon := PackedVector2Array()
		for t in 25:
			var a := PI + PI * t / 24.0
			moon.append(v2(cos(a), sin(a)) * 1.02)
		for t in 25:
			var a := TAU - PI * t / 24.0
			moon.append(v2(cos(a) * 1.02, sin(a) * 0.62 + 0.0))
		k.plate("gilt.2", moon, 0.07)
		k.lathe_z("gilt", Vector3(0, 0.16, 0.0), 0.56, 0.10, 32)
		k.pop()
	k.tube("gilt", PackedVector3Array([Vector3(0, 35.9, 0), Vector3(0, 36.3, 0)]), 0.10, 10)
	k.lathe("gilt", PackedVector2Array([v2(0.0, 37.66), v2(0.13, 37.74), v2(0.16, 37.90), v2(0.08, 38.10), v2(0.0, 38.5)]), 16)


# ------------------------------------------------------------------ from the works to the wheel, and from the bellows to the mouths
static func _bridge(k: Cd) -> void:
	var z0 := 13.72
	var z1 := 17.86
	k.bx("woodw", -0.66, 3.62, z0, 0.66, 3.74, z1, 0.0, "ns")
	for s: float in [-1.0, 1.0]:
		k.bx("woodw", s * 0.62 - 0.07, 3.44, z0, s * 0.62 + 0.07, 3.64, z1, 0.0, "ns")
		for j in 5:
			var zz := lerpf(z0 + 0.12, z1 - 0.12, j / 4.0)
			k.bx("lq.cr", s * 0.60 - 0.055, 3.74, zz - 0.055, s * 0.60 + 0.055, 5.16, zz + 0.055, 0.01, "tb")
		k.bx("lq.cr", s * 0.60 - 0.04, 4.02, z0, s * 0.60 + 0.04, 4.10, z1, 0.0, "ns")
		k.bx("lq.cr", s * 0.60 - 0.05, 5.10, z0, s * 0.60 + 0.05, 5.22, z1, 0.0, "ns")
		var a := Vector3(s * 0.98, 5.10, z0)
		var b := Vector3(0, 5.72, z0)
		var d := Vector3(0, 0, z1 - z0)
		var n := Vector3(s * 0.62, 0.98, 0).normalized()
		k.quad("cu.bk", a, a + d, b + d, b, n)
		k.quad("plank", a - Vector3(0, 0.05, 0), a + d - Vector3(0, 0.05, 0), b + d - Vector3(0, 0.05, 0), b - Vector3(0, 0.05, 0), -n)
		k.quad("cu.bk", a, a + d, a + d - Vector3(0, 0.05, 0), a - Vector3(0, 0.05, 0), Vector3(s, 0, 0))
		for e: float in [z0 + 0.02, z1 - 0.10]:      # corbels
			var out := 0.7 if e < 15.0 else -0.7
			for t in 3:
				k.bx("cu.gy", s * 0.46 - 0.14, 3.44 - 0.22 * (t + 1), minf(e, e + out * (1.0 - 0.3 * t)), s * 0.46 + 0.14, 3.44 - 0.22 * t, maxf(e, e + out * (1.0 - 0.3 * t)), 0.02)
	k.tube("gilt", PackedVector3Array([Vector3(0, 5.74, z0), Vector3(0, 5.74, z1)]), 0.05, 8)


static func _pipe(k: Cd) -> void:
	var pts := PackedVector3Array([Vector3(7.4, 5.0, 18.1), Vector3(7.4, 5.0, 17.2), Vector3(6.4, 7.0, 13.0), Vector3(5.6, 7.0, 10.6), Vector3(4.6, 10.7, 9.9), Vector3(4.5, 14.2, 9.55), Vector3(4.3, 17.2, 8.75), Vector3(3.6, 19.5, 6.2), Vector3(2.6, 20.35, 4.4), Vector3(2.6, 21.2, 3.5), Vector3(2.6, 21.2, 3.2)])
	k.tube("copr", Cd.bend(pts, 0.42, 6), 0.13, 14)
	for j in range(1, pts.size() - 1):
		var m := (pts[j] + pts[j + 1]) * 0.5
		var d := (pts[j + 1] - pts[j]).normalized()
		k.tube("brass", PackedVector3Array([m - d * 0.07, m + d * 0.07]), 0.165, 14)


# ------------------------------------------------------------------ the works and the yard
static func _works(z: Node3D) -> void:
	var win := {"head": "persian", "n": 8, "orders": [[0.20, -0.03, "pt.bk"], [0.06, 0.07, "gilt"]], "rev": "pt.wh", "deep": 0.36, "fill": "", "glow": "", "shut": false, "brow": "ma"}
	var ops := {0: [], 2: [], 3: []}
	for x: float in [-8.4, 8.4, 12.2]:
		(ops[0] as Array).append(Shell.window(x, 1.9 - FOOT, 1.15, 2.1, win))
	(ops[0] as Array).append({"x": 0.0, "y": Temple.SHAFT - 0.42 - FOOT, "w": 0.84, "h": 0.84, "head": "circle", "n": 28, "bare": true})
	(ops[0] as Array).append({"x": -7.4, "y": 5.0 - 0.2 - FOOT, "w": 0.4, "h": 0.4, "head": "circle", "n": 16, "orders": [[0.06, 0.03, "brass"]], "rev": "", "deep": 0.0, "sill": ""})
	(ops[3] as Array).append(Shell.window(0.1, 1.9 - FOOT, 1.15, 2.1, win))
	for s: float in [-1.0, 1.0]:      # (where the two arches look out at the wheels the frames have the say)
		(ops[2] as Array).append({"x": s * 3.35, "y": 0.90 - FOOT, "w": 3.7, "h": 4.25, "head": "flat", "bare": true})
	# the way in from the wood, up the ramp (the house counts as open to the sky, so that nobody else cuts it)
	ops[1] = [{"x": 21.7 - 24.0, "y": -FOOT, "w": 2.0, "h": 3.0, "head": "trap", "door": true, "shut": false, "orders": [[0.22, -0.03, "pt.bk"]], "rev": "pt.wh", "deep": 0.45, "sill": "cu.sl"}]
	var L: Rect2 = Temple.Works.LIGHT
	for e: int in ops:
		for op: Dictionary in ops[e]:
			for q: String in ["glow", "fill"]:
				if op.get(q, "x") == "":
					op.erase(q)
	Shell.block(z, out_(Cd.rect2(-15.0, 17.5, 15.0, 25.9)), AT.y + FOOT, AT.y + 6.6, HOUSE, ops, {"reach": 2.0, "gold": "", "hole": out_(Cd.rect2(L.position.x, L.position.y, L.end.x, L.end.y))})
	# on its roof: what has been printed hangs out to dry, a pigeon loft nobody admits to
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, AT))
	_lid(k, L)
	for x: float in [-13.2, -9.4, 9.4, 13.2]:
		k.tube("wood", PackedVector3Array([Vector3(x, 6.0, 21.8), Vector3(x, 9.2, 21.8)]), 0.05, 7)
	for s: float in [-1.0, 1.0]:
		for y: float in [8.0, 8.55, 9.1]:
			Garden.flags(k, Vector3(s * 9.4, y, 21.8), Vector3(s * 13.2, y, 21.8), 0.10, 0.36)
	k.bx("plank", -13.9, 6.0, 19.0, -11.9, 7.5, 20.3, 0.02, "b")
	k.taper("cu.bk", Cd.rect2(-14.1, 18.8, -11.7, 20.5), 7.5, Cd.rect2(-13.6, 19.6, -12.2, 19.7), 8.1, {"bot": false})
	for r in 2:
		for j in 5:
			k.push(Transform3D(Basis.IDENTITY, Vector3(-13.6 + 0.35 * j, 6.5 + 0.45 * r, 20.31)))
			k.plate("blk", Cd.outline("round", 0.16, 0.22, 6), 0.0)
			k.pop()
	k.pop()


## the lid over the opening above the lines: a kerb, eight posts, boards aslant between them, and on top what a roof has here
static func _lid(k: Cd, L: Rect2) -> void:
	const UP := 6.52
	var U: float = Temple.Works.UNDER
	var o := Cd.rect2(L.position.x, L.position.y, L.end.x, L.end.y)
	k.prism("pt.wh", Cd.inset(o, -0.24), 5.9, UP, {"top": false, "bot": false})
	k.band("cu.sl", Cd.inset(o, -0.30), Cd.inset(o, 0.02), UP + 0.05)
	k.prism("cu.sl", Cd.inset(o, -0.30), UP - 0.03, UP + 0.05, {"top": false})
	k.band("cu.sl", Cd.inset(o, -0.30), Cd.inset(o, -0.23), UP - 0.03, false)
	k.prism("cu.sl", Cd.inset(o, 0.02), UP - 0.03, UP + 0.05, {"top": false, "bot": false, "in": true})
	var c := L.get_center()
	for e in 4:
		var along := e % 2 == 0
		var w := (L.size.x if along else L.size.y) * 0.5 + 0.12
		var d := (L.size.y if along else L.size.x) * 0.5 + 0.12
		k.push(Transform3D(Basis(Vector3.UP, e * PI * 0.5), Vector3(c.x, 0, c.y)))
		for x: float in [-w, 0.0]:
			k.bx("beam.k", x - 0.075, UP + 0.05, -d - 0.075, x + 0.075, U, -d + 0.075, 0.01, "tb")
		for j in 4:
			for s: float in [-0.5, 0.5]:
				k.push(Transform3D(Basis(Vector3.RIGHT, 0.62), Vector3(s * w, UP + 0.16 + 0.19 * j, -d)))
				k.bx("smok.w", -w * 0.5 + 0.075, -0.011, -0.095, w * 0.5 - 0.075, 0.011, 0.095, 0.0)
				k.pop()
		k.pop()
	k.prism("smok.w", Cd.inset(o, -0.62), U, U + 0.07, {"top": false, "bot": true})
	k.prism("pt.#7a3a30", Cd.inset(o, -0.56), U + 0.07, U + 0.26, {"bot": false, "top": false})
	k.prism("cu.bk", Cd.inset(o, -0.64), U + 0.26, U + 0.34, {})
	k.sol_box(L.position.x - 0.3, 5.9, L.position.y - 0.3, L.end.x + 0.3, U + 0.3, L.end.y + 0.3)


static func _cells(z: Node3D) -> void:
	var k: Cd = z.k
	var yard := Cd.rect2(-31.1, 8.0, -24.9, 28.0)
	Shell.block(z, out_(Cd.rect2(-36.9, 7.4, -18.9, 28.6)), AT.y + FOOT, AT.y + 3.9, PLAIN, {}, {"hole": out_(Cd.inset(yard, -0.28)), "reach": 2.0, "gold": "",
		"doors": {"temple.cells": {"orders": [[0.22, -0.03, "pt.bk"]], "rev": "pt.wh"}}})
	k.push(Transform3D(Basis.IDENTITY, AT))
	k.band("cu.bk", Cd.inset(yard, -0.34), Cd.inset(yard, 0.05), 3.86)
	k.prism("cu.bk", Cd.inset(yard, 0.05), 3.72, 3.86, {"top": false, "bot": false, "in": true})
	k.prism("pt.wh", Cd.inset(yard, -0.30), 3.28, 3.86, {"top": false, "bot": false})
	# eight chimneys' worth of smoke holes; bedding out to air
	for j in Temple.CELLS.size():
		var c: Array = Temple.CELLS[j]
		var x := (float(c[0]) + float(c[2])) * 0.5
		var zz := (float(c[1]) + float(c[3])) * 0.5
		k.bx("terr", x - 0.16, 3.30, zz + 1.0, x + 0.16, 4.05, zz + 1.32, 0.02, "b")
	Temple.Cells.backs(k, 3.30)
	k.pop()


# ------------------------------------------------------------------ flags, and what is lit
static func _flags(k: Cd) -> void:
	for j in 8:
		var c := Temple.corner(Temple.FACE - 0.55, j)
		var a := -PI / 8.0 + j * PI / 4.0
		Garden.flags(k, Vector3(cos(a) * 2.0, 34.98, sin(a) * 2.0), Vector3(c.x, 8.0, c.y), 1.6, 0.44)


static func _lamps(z: Node3D) -> void:
	for j in 4:
		var a := j * PI * 0.5
		var d := Vector3(sin(a), 0, cos(a))
		z.omni(AT + d * 6.3 + Vector3(0, 21.6, 0), WARM, 0.9, 8.0, {"role": "eve", "by": 0.0, "nogi": true, "fog": 0.0})
		z.omni(AT + d * (NECK - 1.35) + Vector3(0, 23.14, 0), Color(1.0, 0.62, 0.34), 0.9, 3.4, {"role": "eve", "by": 0.0, "nogi": true, "fog": 0.0})      # (as if there were a fire a long way in)
		z.omni(AT + d.rotated(Vector3.UP, PI * 0.25) * 11.6 + Vector3(0, 7.6, 0), WARM, 2.2, 13.0, {"role": "eve", "by": 0.0, "nogi": true, "fog": 0.0})
	z.omni(AT + Vector3(0, 2.6, -15.6), WARM, 1.6, 9.0, {"role": "eve", "by": 0.0, "nogi": true, "fog": 0.3})
