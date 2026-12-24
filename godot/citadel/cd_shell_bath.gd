extends RefCounted
## THE GRAND BATH from without (2026-12-24): a nest of white domes with eyes of glass, a shell and a wave upon its roofs, a chimney wrung out like a cloth; and for a
## front, since on this street every house shows its trade, a towel: fourteen metres of it, in glazed tile, hung from the cornice on five gilt pegs and drawn aside
## over the door. By night the star dome is a small piece of the sky that has come down. Axes: the citadel's own.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Bath := preload("res://citadel/cd_z_bath.gd")

const AT := Vector2(172.0, 120.0)        # the zone's own origin, in the citadel's axes
const HOUSE := {"lean": 0.04, "foot": [["poly", 1.3, 0.09]], "body": "pt.wh", "frieze": {"key": "gz.nv", "h": 0.7, "disc": 0.0, "end": "pt.wh"}, "cap": "cu.bk", "crest": ""}
const LOW := {"lean": 0.04, "foot": [["poly", 1.0, 0.08]], "body": "pt.wh", "frieze": {"key": "gz.nv", "h": 0.5, "disc": 0.0}, "cap": "cu.bk", "crest": ""}
const WORKS := {"lean": 0.05, "foot": [["cu.bk", 0.5, 0.10]], "body": "brkr", "frieze": {}, "cap": "cu.bk", "crest": ""}
const SR := 8.45                         # the star dome as it is seen: how wide, from where, how high
const SY := 7.35
const SH := 7.5
const FRONT := 142.6


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func draw(z: Node3D) -> void:
	_hall(z)
	_towel(z)
	_rest(z)
	_low(z)
	_stars(z)
	_shell(z)
	_wave(z)
	_pool(z)
	_fire(z)


# ------------------------------------------------------------------ the undressing hall, and its egg
static func _hall(z: Node3D) -> void:
	var k: Cd = z.k
	var blind := func(n: int, gap: float, y: float, h: float) -> Array:
		var out: Array = []
		for j in n:
			out.append({"x": (j - (n - 1) * 0.5) * gap, "y": y, "w": 2.5, "h": h, "head": "persian", "n": 12, "shut": true, "orders": [], "rev": "ta.wh", "deep": 0.26, "fill": "st.wh", "fill_d": 0.25, "sill": "cal"})
		return out
	var got := Shell.block(z, Cd.rect2(FRONT, 111.7, 158.7, 128.9), 0.0, 14.2, HOUSE, {0: blind.call(4, 3.6, 0.9, 4.1), 1: blind.call(4, 3.6, 0.9, 4.1), 2: blind.call(4, 3.6, 3.2, 8.6)},
		{"from": {0: 7.0, 1: 7.1}, "hue": "cr", "doors": {"bath.dress": {"head": "persian"}}})
	for j in 3:      # (its north, its east, its south) white stones and crimson about the arches
		var w: Dictionary = got[j]
		k.push(w["fr"])
		for i in 4:
			var h := 4.1 if j < 2 else 8.6
			var y := 0.9 if j < 2 else 3.2
			var x := float(w["L"]) * 0.5 + (i - 1.5) * 3.6
			k.voussoirs(["ta.cr", "ta.wh"], Cd.moved(Cd.outline("persian", 2.5, h, 12), v2(x, y)), 0.44, y + h - 3.0, 0.06, 0.36, 0.24)
		k.pop()
	k.crest("gz.wh", PackedVector2Array([v2(FRONT + 0.58, 128.3), v2(FRONT + 0.58, 112.3)]), 14.34, 0.86, 0.72, {"kind": "wave", "t": 0.26})
	var top := Shell.cupola(z, v2(151.0, 120.2), 13.6, {"r": 6.0, "n": 16, "drum": 3.5, "win": [1.15, 1.7, 0.85], "glass": ["gl.frost"], "dkey": "pt.wh", "jamb": "gz.cr", "dome": ["persian", 6.15, 5.9], "keys": ["gz.cr", "gz.wh"], "gores": 24, "lobe": 0.05, "per": 1, "rows": 22, "fin": 2.2})
	z.set_meta("bath_top", top)
	Roofs.life(z, Rect2(143.6, 112.7, 14.2, 15.2), 13.6, 31, {"keep": [Rect2(144.2, 113.4, 13.6, 13.6)], "fill": 0.9, "kinds": ["line", "dry", "birds"], "hatch": false})
	# lamps to find the door by
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(FRONT - 0.02, 2.4, 120.0 + 2.42 * s)))
		k.put(Parts.arm_lamp(k, "g.oil", "gilt"), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.3), Vector3.ZERO))
		k.pop()
	z.omni(Vector3(FRONT - 1.3, 2.9, 120.0), Color(1.0, 0.76, 0.48), 1.5, 11.0, {"role": "eve", "by": 0.0, "nogi": true})
	z.omni(Vector3(FRONT - 2.4, 9.5, 120.0), Color(1.0, 0.72, 0.52), 0.7, 14.0, {"role": "eve", "by": 0.0, "nogi": true})


const WEAVE := [["cr", 0.150], ["wh", 0.030], ["cr", 0.030], ["wh", 0.030], ["cr", 0.110], ["wh", 0.105], ["cr", 0.028], ["wh", 0.034], ["cr", 0.028], ["wh", 0.105], ["cr", 0.110], ["wh", 0.030], ["cr", 0.030], ["wh", 0.030], ["cr", 0.150]]
const TOP := 12.75
const HALF := 6.9


## how low the towel hangs at x from the door's middle
static func _hem(x: float) -> float:
	return 1.45 + 4.55 * exp(-pow(absf(x) / 2.75, 4.0)) + 0.10 * sin(x * 1.7 + 0.6)


static func _hang(x: float, v: float) -> Vector3:
	var h := _hem(x)
	var gather := exp(-pow((absf(x) - 2.7) / 0.9, 2.0)) * v      # (caught up at both sides of the door)
	var fold := sin(x * TAU / 1.22 + 0.7 * sin(x * 0.8)) * (0.10 + 0.13 * v) + 0.07 * sin(x * TAU / 0.53 + v * 2.0) * (0.3 + gather)
	return Vector3(x + 0.25 * gather * signf(x), lerpf(TOP - 0.16 * absf(sin(x * PI / (HALF * 0.5))), h, v), 0.56 + fold + 0.22 * gather - 0.10 * v)


static func _towel(z: Node3D) -> void:
	var k: Cd = z.k
	k.on_wall(v2(FRONT, 120.0 - 8.3), v2(FRONT, 120.0 + 8.3), v2(0, 120), 0.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(8.3, 0, 0)))
	const N := 150
	var v := 0.0
	for q: Array in WEAVE:
		var v1 := v + float(q[1])
		var m := 4 if float(q[1]) > 0.09 else 2
		var rows: Array = []
		for j in m + 1:
			var row := PackedVector3Array()
			for i in N + 1:
				row.append(_hang(-HALF + 2.0 * HALF * i / N, minf(1.0, lerpf(v, v1, float(j) / m))))
			rows.append(row)
		k.sheet("gz." + str(q[0]), rows, false, -1.0, true)
		v = v1
	# its fringe
	if not k.has_part("towel_knot"):
		var p := k.piece("towel_knot", 90.0)
		p.ball("gz.wh", Vector3(0, -0.06, 0), 0.075, 8)
		p.lathe("gz.wh", PackedVector2Array([v2(0.0, -0.62), v2(0.085, -0.60), v2(0.05, -0.12), v2(0.0, -0.08)]), 8)
	for i in 57:
		var x := -HALF + 0.12 + (2.0 * HALF - 0.24) * i / 56.0
		k.put("towel_knot", Transform3D(Basis.IDENTITY, _hang(x, 1.0)))
	# the line it hangs from, and the pegs: as tall as a man
	k.tube("cal", PackedVector3Array([Vector3(-7.7, TOP + 0.04, 0.40), Vector3(-3.4, TOP - 0.10, 0.52), Vector3(0, TOP - 0.10, 0.54), Vector3(3.4, TOP - 0.10, 0.52), Vector3(7.7, TOP + 0.04, 0.40)]), 0.085, 10, true)
	for s: float in [-1.0, 1.0]:
		k.tube("gilt", Cd.bend(PackedVector3Array([Vector3(7.72 * s, TOP + 0.02, -0.75), Vector3(7.72 * s, TOP - 0.02, 0.46), Vector3(7.72 * s, TOP + 0.44, 0.46)]), 0.22, 5), 0.10, 10, true)
		k.ball("gilt", Vector3(7.72 * s, TOP + 0.52, 0.46), 0.17, 14)
	if not k.has_part("towel_peg"):
		var p := k.piece("towel_peg")
		for s: float in [-1.0, 1.0]:
			var l := PackedVector2Array([v2(0.02, 0.62), v2(0.10, 0.0), v2(0.04, -0.34), v2(0.10, -0.62), v2(0.30, -0.70), v2(0.36, 0.0), v2(0.28, 0.66)])
			var side := PackedVector2Array()
			for a in l:
				side.append(v2(a.x * s, a.y))
			for f: float in [0.17, -0.17]:
				p.plate("gilt", side, f, {"back": f < 0.0})
			var A := PackedVector3Array()
			var B := PackedVector3Array()
			for a in side:
				A.append(Vector3(a.x, a.y, -0.17))
				B.append(Vector3(a.x, a.y, 0.17))
			p.rule("gilt", A, B, s, true, 0.8)
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.10, -0.21)))
		p.lathe_z("copr", Vector3.ZERO, 0.20, 0.42, 18)
		p.pop()
	for j in 5:
		var x := -HALF + 0.45 + (2.0 * HALF - 0.9) * j / 4.0
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, TOP + 0.30, 0.54)))
		k.put("towel_peg", Transform3D(Basis.from_scale(Vector3(0.95, 1.25, 1.1)), Vector3.ZERO))
		k.pop()
	for q: Array in [[-HALF, -2.55], [2.55, HALF]]:
		k.sol_box(q[0], 1.4, 0.0, q[1], 12.0, 0.75)
	k.sol_box(-2.6, 5.6, 0.0, 2.6, 12.0, 0.75)
	# what holds it aside: two gilt hands that come out of the wall
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3(s, 0, 0), Vector3.UP, Vector3(0, 0, 1)) if s > 0.0 else Basis(Vector3.UP, 0.0), Vector3(3.02 * s, 3.7, 0.0)))
		k.tube("gilt", PackedVector3Array([Vector3(0.5 * s, -0.1, -0.05), Vector3(0.34 * s, 0.0, 0.50), Vector3(0.10 * s, 0.06, 0.86)]), [0.15, 0.13, 0.11], 12, true)
		k.lathe_z("gz.cr", Vector3(0.40 * s, -0.04, 0.22), 0.20, 0.10, 16)
		for j in 4:
			k.tube("gilt", PackedVector3Array([Vector3(0.08 * s, 0.16 - 0.09 * j, 0.86), Vector3(-0.14 * s, 0.17 - 0.10 * j, 0.96), Vector3(-0.28 * s, 0.15 - 0.10 * j, 0.80)]), [0.050, 0.046, 0.034], 8, true)
		k.pop()
	k.pop()
	k.pop()
	# the curtain in the door: heavy, wadded, always shut: one goes in between its halves
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(FRONT + 0.75, 0.0, 120.0)))
	k.put(Parts.drapes(k, "tow.0", 2.75, 3.35, {"full": 1.5, "tail": ""}), Transform3D.IDENTITY)
	k.pop()


# ------------------------------------------------------------------ the cooling room: a court of canes between its paper and the wall
static func _rest(z: Node3D) -> void:
	var k: Cd = z.k
	# the paper walls, west and north: by night they are lamps
	Shell.coping(z, Cd.rect2(143.75, 98.75, 158.7, 111.75), 6.9, LOW, {"skip": [2], "gold": ""})
	for q: Array in [[v2(143.75, 98.75), v2(143.75, 111.75), v2(0, 105)], [v2(143.75, 98.75), v2(158.7, 98.75), v2(150, 0)]]:
		var L := k.on_wall(q[0], q[1], q[2], 0.0)
		k.skin("cu.gy", 0.0, L, 0.0, 0.5)
		k.skin("win.p", 0.0, L, 0.5, 4.3)
		k.skin("pt.wh", 0.0, L, 4.3, 6.9)
		var n := roundi(L / 1.0)
		for i in n + 1:
			k.bx("beam", L * i / n - 0.04, 0.46, 0.0, L * i / n + 0.04, 4.34, 0.07, 0.0, "nb")
		for y: float in [0.48, 1.42, 2.38, 3.34, 4.3]:
			k.bx("beam", 0.0, y - 0.03, 0.0, L, y + 0.03, 0.05, 0.0, "n")
		k.sol_box(0.0, 0.0, -0.4, L, 6.9, 0.0)
		k.pop()
	Garden.wall(z, v2(142.95, 97.45), v2(142.95, 111.8), -0.2, 3.3, "pt.wh", {"t": 0.62, "tiles": "rf.tq"})
	Garden.wall(z, v2(158.9, 97.45), v2(142.65, 97.45), -0.2, 3.3, "pt.wh", {"t": 0.62, "tiles": "rf.tq"})
	k.flat("moss", Cd.rect2(143.2, 97.7, 158.9, 98.8), 0.02)
	k.flat("moss", Cd.rect2(143.2, 98.8, 143.8, 111.8), 0.02)
	var g: RefCounted = z.grow()
	for j in 34:
		g.put("cane", Vector3(143.7 + 0.45 * j, 0.0, 98.12 + 0.16 * sin(j * 2.3)), INF, 1.9 + 0.55 * absf(sin(j * 1.7)))
	for j in 28:
		g.put("cane", Vector3(143.48 + 0.06 * sin(j * 1.9), 0.0, 99.2 + 0.45 * j), INF, 1.9 + 0.55 * absf(sin(j * 1.3)))
	Roofs.life(z, Rect2(144.6, 99.6, 13.6, 11.6), 6.3, 32, {"fill": 0.75, "kinds": ["line", "line", "bed", "shade", "pots", "birds"]})


# ------------------------------------------------------------------ the low rooms between
static func _low(z: Node3D) -> void:
	var k: Cd = z.k
	Shell.block(z, Cd.rect2(158.7, 97.9, 170.8, 112.3), 0.0, 6.9, LOW, {}, {"skip": [1, 2, 3], "behind": false, "gold": "", "hole": Cd.rect2(165.6, 99.5, 168.9, 110.5)})
	Shell.block(z, Cd.rect2(158.7, 112.3, 170.3, 128.0), 0.0, 6.9, LOW, {}, {"skip": [0, 1, 3], "behind": false, "gold": ""})
	Shell.block(z, Cd.rect2(170.3, 111.4, 187.9, 129.0), 0.0, 7.3, LOW, {}, {"skip": [0], "behind": false, "gold": "", "from": {1: 5.0, 3: 6.2}})
	# the skylight over the cold pool: a glass box to walk round
	k.push(Transform3D(Basis.IDENTITY, Vector3(167.25, 6.3, 105.0)))
	for s: float in [-1.0, 1.0]:
		k.bx("cal", 1.80 * s - 0.15, 0.0, -5.75, 1.80 * s + 0.15, 0.62, 5.75, 0.02)
		k.bx("cal", -1.95, 0.0, 5.60 * s - 0.15, 1.95, 0.62, 5.60 * s + 0.15, 0.02)
		k.quad("gl.frost.o", Vector3(1.75 * s, 0.62, -5.55), Vector3(1.75 * s, 0.62, 5.55), Vector3(0, 1.35, 5.55), Vector3(0, 1.35, -5.55), Vector3(s, 1.5, 0).normalized())
	for j in 10:
		var zz := -5.5 + 11.0 * j / 9.0
		k.tube("silv", PackedVector3Array([Vector3(-1.78, 0.62, zz), Vector3(0, 1.38, zz), Vector3(1.78, 0.62, zz)]), 0.045, 6)
	k.tube("silv", PackedVector3Array([Vector3(0, 1.38, -5.6), Vector3(0, 1.38, 5.6)]), 0.07, 6, true)
	k.sol_box(-1.9, 0.0, -5.7, 1.9, 1.2, 5.7)
	k.pop()
	# where its overflow leaves for the kitchen garden: a gilt fish in the wall, a stone it has worn hollow
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(163.0, 0.0, 97.9)))
	k.tube("gilt", PackedVector3Array([Vector3(0, 1.05, -0.2), Vector3(0, 1.08, 0.20), Vector3(0, 1.04, 0.42), Vector3(0, 0.94, 0.56)]), [0.13, 0.15, 0.12, 0.07], 12, true)
	for s: float in [-1.0, 1.0]:
		k.ball("gz.nv", Vector3(0.10 * s, 1.12, 0.42), 0.025, 8)
	k.lathe_at("cal", v2(0, 0.85), PackedVector2Array([v2(0.72, -0.9), v2(0.74, 0.18), v2(0.70, 0.24), v2(0.52, 0.24), v2(0.46, 0.05), v2(0.0, 0.0)]), 28)
	k.flat("wa.pool", Cd.ring(24, 0.50, v2(0, 0.85)), 0.16)
	k.sol_cyl(Vector3(0, -0.9, 0.85), 0.74, 1.14)
	k.pop()
	var f := Flow.new()
	f.arc(Vector3(163.0, 0.93, 97.32), Vector3(0, -0.2, -0.9), 0.17, 0.04, 0.06, 7, 10)
	f.build(z, "BathFish")


# ------------------------------------------------------------------ the star dome
static func _stars(z: Node3D) -> void:
	var k: Cd = z.k
	var c := AT + Bath.HOT
	var prof := PackedVector2Array([v2(SR + 0.35, SY - 0.75), v2(SR + 0.35, SY - 0.15), v2(SR + 0.12, SY)])
	for j in 29:
		var f := PI * 0.5 * (1.0 - j / 28.0)
		prof.append(v2(SR * sin(f), SY + SH * cos(f)))
	k.lathe_at("pt.wh", c, prof, 96)
	k.lathe_at("gz.nv", c, PackedVector2Array([v2(SR + 0.36, SY - 0.62), v2(SR + 0.42, SY - 0.58), v2(SR + 0.42, SY - 0.30), v2(SR + 0.36, SY - 0.26)]), 96)
	var hue := {"wh": "wh", "go": "go", "ro": "pk", "aq": "tq", "sk": "bl", "am": "or"}
	for q: Array in Bath.stars():
		var f: float = q[0]
		var a: float = q[1]
		var r := float(q[2]) * 1.12
		var nm := "eye_%s_%d" % [q[3], roundi(r * 1000)]
		if not k.has_part(nm):
			var p := k.piece(nm, 150.0)
			var l := Bath.star8(r)
			p.plate("ln." + str(hue[q[3]]), l, 0.10, {"metres": false})
			p.mould("pt.wh", l, Cd.prof_flat(0.0, 0.05 + r * 0.16, 0.16, 0.03), true)
			p.ball("gl.frost.o" if r > 0.24 else "sy.wh", Vector3(0, 0, 0.09), r * 0.26, 10, 0.6)
		var n := Vector3(sin(f) * cos(a) / SR, cos(f) / SH, sin(f) * sin(a) / SR).normalized()
		k.put(nm, Transform3D(Basis.looking_at(-n, Vector3.UP if absf(n.y) < 0.97 else Vector3.FORWARD), Vector3(c.x + SR * sin(f) * cos(a), SY + SH * cos(f), c.y + SR * sin(f) * sin(a))))
	k.put(Parts.finial(k, 1.5, "gilt"), Transform3D(Basis.IDENTITY, Vector3(c.x, SY + SH + 0.02, c.y)))
	k.sol_cyl(Vector3(c.x, SY, c.y), SR * 0.92, SH * 0.6)
	# and at the four corners an egg, with its own few
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var e := c + v2(sx * 7.05, sz * 7.05)
			k.lathe_at("pt.wh", e, PackedVector2Array([v2(1.35, 6.6), v2(1.35, 7.9), v2(1.50, 7.98), v2(1.50, 8.10), v2(1.34, 8.16), v2(1.30, 8.7), v2(1.08, 9.3), v2(0.72, 9.75), v2(0.30, 10.0), v2(0.0, 10.08)]), 28)
			k.ball("gilt", Vector3(e.x, 10.2, e.y), 0.16, 12)
			for j in 7:
				var a := TAU * j / 7.0 + sx
				k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a) * Basis(Vector3.RIGHT, -0.55), Vector3(e.x + cos(a) * 1.20, 9.02, e.y + sin(a) * 1.20)))
				k.plate("ln." + ["wh", "tq", "wh", "go", "wh", "bl", "wh"][j], Bath.star8(0.19), 0.045, {"metres": false})
				k.mould("pt.wh", Bath.star8(0.19), Cd.prof_flat(0.0, 0.06, 0.09, 0.02), true)
				k.pop()
	z.omni(Vector3(c.x, SY + SH + 3.0, c.y), Color(0.80, 0.90, 1.0), 0.5, 14.0, {"role": "eve", "by": 0.0, "nogi": true})


# ------------------------------------------------------------------ on the warm room, a scallop as wide as the house
static func _shell(z: Node3D) -> void:
	var k: Cd = z.k
	const N := 17
	var H := v2(164.5, 127.4)
	const Y := 6.32
	const YEARS := [0.0, 0.16, 0.26, 0.42, 0.52, 0.70, 0.80, 1.0]
	for j in N:
		for part in 7:
			var rows: Array = []
			for i in 5:
				var t := lerpf(YEARS[part], YEARS[part + 1], i / 4.0)
				var row := PackedVector3Array()
				for q in 9:
					var u := q / 8.0
					var a := lerpf(-1.36, 1.36, (j + u) / N)
					var R := 13.6 * (1.0 - 0.42 * pow(absf(a) / 1.36, 2.2)) * (1.0 + 0.030 * sin(PI * u))
					var up := 3.5 * pow(sin(PI * pow(t, 0.80)), 0.72) * (1.0 - 0.45 * pow(absf(a) / 1.36, 2.0))
					var rib := (0.10 + 0.34 * sqrt(t)) * sin(PI * u)
					row.append(Vector3(H.x + sin(a) * R * t * 0.62, Y + up + rib * (0.4 + 0.6 * sin(PI * t)) - 0.12, H.y - cos(a) * R * t))
				rows.append(row)
			k.sheet(["gz.or", "gz.cm", "gz.pk", "gz.cm", "gz.or", "gz.cm", "gz.pk"][part], rows, false, 1.0)
	for s: float in [-1.0, 1.0]:      # the two ears at its hinge
		k.taper("gz.or", PackedVector2Array([v2(H.x + s * 0.2, H.y - 0.4), v2(H.x + s * 2.2, H.y - 0.5), v2(H.x + s * 2.4, H.y + 0.35), v2(H.x + s * 0.2, H.y + 0.35)]), Y - 0.1, PackedVector2Array([v2(H.x + s * 0.2, H.y - 0.3), v2(H.x + s * 2.0, H.y - 0.3), v2(H.x + s * 2.1, H.y + 0.25), v2(H.x + s * 0.2, H.y + 0.25)]), Y + 0.9)
	k.sol_hull(PackedVector3Array([Vector3(H.x - 4.0, Y, H.y - 1), Vector3(H.x + 4.0, Y, H.y - 1), Vector3(H.x - 4.0, Y, H.y - 12), Vector3(H.x + 4.0, Y, H.y - 12), Vector3(H.x - 2.0, Y + 3.0, H.y - 4), Vector3(H.x + 2.0, Y + 3.0, H.y - 4), Vector3(H.x, Y + 3.0, H.y - 10)]))


# ------------------------------------------------------------------ on the cold one, its wave comes out through the roof
static func _wave(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis.from_scale(Vector3(0.66, 0.70, 0.94)), Vector3(168.0, 6.32, 119.1)))
	Bath._wave(k, true)
	# its back, which inside is wall
	var c := -21.0
	var i := 0
	while c < -9.02:
		var q: Array = Bath.BREAK[i % Bath.BREAK.size()]
		var e := minf(-9.0, c + float(q[1]) * 1.05)
		var rows: Array = []
		for j in 25:
			var v := 0.53 * j / 24.0
			var a := Bath._curl(v, 0.0)
			var b := Bath._curl(v, 0.38)
			rows.append(PackedVector3Array([Vector3(b.x - 1.1 * pow(1.0 - v / 0.53, 2.0), a.y if v < 0.22 else b.y, c), Vector3(b.x - 1.1 * pow(1.0 - v / 0.53, 2.0), a.y if v < 0.22 else b.y, e)]))
		k.sheet(q[0], rows, false, 1.0)
		c = e
		i += 1
	for s: float in [-1.0, 1.0]:      # its ends, closed
		var A := PackedVector3Array()
		var B := PackedVector3Array()
		for j in 41:
			var v := j / 40.0
			var a := Bath._curl(v)
			var b := Bath._curl(v, 0.38 * (1.0 - smoothstep(0.75, 1.0, v)) + 0.02)
			if v < 0.53:
				b.x -= 1.1 * pow(1.0 - v / 0.53, 2.0)
			A.append(Vector3(a.x, a.y, -15.0 + 6.0 * s))
			B.append(Vector3(b.x, b.y if v >= 0.22 else a.y, -15.0 + 6.0 * s))
		k.rule("gz.nv", A, B, -s)
	k.pop()
	k.sol_box(159.0, 6.3, 99.4, 160.6, 10.0, 110.6)


# ------------------------------------------------------------------ the Sultan's pool under its gilt roof
static func _pool(z: Node3D) -> void:
	var k: Cd = z.k
	Shell.block(z, Cd.rect2(170.7, 97.3, 188.8, 111.5), 0.0, 10.7, HOUSE, {}, {"from": {1: 0.0, 2: 7.3, 3: 6.9}, "gold": "", "bare": true, "brow": "", "reach": 2.0,
		"look": {"persian": {"fill": "gl.frost.o", "fill_d": 0.34, "orders": [[0.10, -0.05, "gilt"], [0.30, 0.07, "gz.tq"], [0.05, 0.05, "gilt"], [0.14, 0.05, "gz.wh"]]}}})
	Shell.hipped(k, "rf.go", Vector3(179.75, 10.86, 104.4), 9.7, 7.8, 4.6, {"under": "lq.tq", "fin": 2.0})
	# a balcony without a door, for the pigeons; and two gilt spouts for what the roof sheds
	for x: float in [173.0, 186.4]:
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(x, 9.0, 97.7)))
		k.tube("copr", Cd.bend(PackedVector3Array([Vector3(0, 0, -0.1), Vector3(0, 0.05, 0.62), Vector3(0, -8.9, 0.62)]), 0.3, 5), 0.075, 10, true)
		k.pop()


# ------------------------------------------------------------------ the furnace, and its chimney, wrung like a cloth
static func _fire(z: Node3D) -> void:
	var k: Cd = z.k
	var vent := func(n: int, gap: float) -> Array:
		var out: Array = []
		for j in n:
			out.append({"x": (j - (n - 1) * 0.5) * gap, "y": 2.9, "w": 1.5, "h": 0.8, "head": "flat", "shut": true, "orders": [[0.14, -0.03, "cu.gy"]], "rev": "cu.gy", "deep": 0.4, "fill": "ja.k", "fill_d": 0.2, "glow": "win", "sill": "cu.gy"})
		return out
	Shell.block(z, Cd.rect2(187.9, 111.8, 202.8, 128.7), 0.0, 5.2, WORKS, {0: vent.call(3, 4.2), 1: vent.call(4, 3.8)}, {"skip": [3], "gold": "", "doors": {"bath.fire": {"head": "flat"}}})
	Roofs.life(z, Rect2(193.4, 112.8, 8.6, 14.8), 4.6, 33, {"fill": 0.8, "kinds": ["dry", "dry", "line", "shade", "chim", "pots"]})
	var at := Vector3(190.6, 4.4, 120.2)
	var rows: Array = []
	var lines: Array = []
	const LOBES := 6
	for j in 61:
		var t := j / 60.0
		var y := 17.6 * t
		var R := lerpf(1.75, 1.02, pow(t, 0.7)) + 0.28 * exp(-pow((t - 0.965) / 0.03, 2.0))
		var row := PackedVector3Array()
		for i in 73:
			var a := TAU * i / 72.0
			var r := R * (1.0 + 0.13 * (absf(cos((a - t * TAU * 0.62) * LOBES * 0.5)) - 0.55))
			row.append(at + Vector3(cos(a) * r, y, sin(a) * r))
		rows.append(row)
	k.sheet("brkr", rows, false, -1.0)
	for i in LOBES:
		var line := PackedVector3Array()
		for j in 61:
			var t := j / 60.0
			var R := lerpf(1.75, 1.02, pow(t, 0.7)) + 0.28 * exp(-pow((t - 0.965) / 0.03, 2.0))
			var a := TAU * (i + 0.5) / LOBES + t * TAU * 0.62
			line.append(at + Vector3(cos(a), 0, sin(a)) * R * 0.945 + Vector3(0, 17.6 * t, 0))
		lines.append(line)
		k.tube("gz.wh" if i % 2 else "gz.cr", line, 0.10, 7)
	k.lathe_at("copr", v2(at.x, at.z), PackedVector2Array([v2(1.18, at.y + 17.5), v2(1.42, at.y + 17.75), v2(1.42, at.y + 17.95), v2(1.10, at.y + 18.1), v2(0.98, at.y + 18.9), v2(0.86, at.y + 18.9), v2(0.86, at.y + 17.0)]), 36)
	for j in 8:
		var a := TAU * j / 8.0
		k.tube("copr", PackedVector3Array([at + Vector3(cos(a) * 1.0, 18.85, sin(a) * 1.0), at + Vector3(cos(a) * 1.22, 19.3, sin(a) * 1.22), at + Vector3(cos(a) * 1.0, 19.9, sin(a) * 1.0)]), [0.09, 0.10, 0.01], 7, true)
	k.flat("pt.bk", Cd.ring(24, 0.88, v2(at.x, at.z)), at.y + 18.2)
	k.sol_cyl(at, 1.6, 12.0)
	Garden.steam(z, at + Vector3(0, 19.2, 0), 0.7, {"n": 22, "size": 3.6, "up": 1.3, "a": 0.20, "life": 9.0, "col": Color(0.40, 0.37, 0.36), "far": 260.0})
	# seen from the yard while the room itself is put away: the dark, and two mouths in it
	var s: Cd = z.stand_in("bath")
	s.on_wall(v2(189.0, 126.0), v2(193.0, 126.0), v2(191, 200), -1.6)
	s.skin("pt.bk", 0.0, 4.0, 0.0, 4.0)
	for x: float in [1.1, 2.7]:
		s.push(Transform3D(Basis.IDENTITY, Vector3(x, 0.7, 0.02)))
		s.plate("g.ember", Cd.outline("round", 0.7, 0.6), 0.0)
		s.pop()
	s.pop()
	s.flat("brkr", Cd.rect2(189.0, 126.0, 193.0, 129.0), -1.61)
