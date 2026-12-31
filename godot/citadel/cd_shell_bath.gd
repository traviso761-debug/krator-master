extends RefCounted
## THE GRAND BATH from without (2026-12-24; made new 2026-12-25, PLAN.md 2a): one deep front of tile, blue-black and white and a little yellow, with the hood of
## cells over the door that tells one from the street what goes on inside, because it drips; and behind it a landscape of white plaster, thirty low domes with
## eyes of bottle glass in them, one great one among them and one of old turquoise tile. The roof is the finest walk in the citadel and nobody is allowed on it,
## since whoever stands up there can be seen from below by those who lie on their backs. By night it is a small piece of the sky that has come down. Axes: the
## citadel's own.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Bath := preload("res://citadel/cd_z_bath.gd")
const Facade := preload("res://citadel/cd_facade.gd")

const AT := Vector2(172.0, 120.0)        # the zone's own origin, in the citadel's axes
const TURQ := "pt.#12767c"
const HOUSE := {"lean": 0.04, "foot": [["poly", 1.3, 0.09]], "body": TURQ, "frieze": {"key": "gz.nv", "h": 0.7, "disc": 0.0, "line": "pt.cm", "end": "pt.wh"}, "cap": "cu.bk", "crest": ""}
const HOUSE_GROUND := {"lean": 0.04, "foot": [["poly", 2.5, 0.09]], "body": TURQ, "frieze": {"key": "gz.nv", "h": 0.7, "disc": 0.0, "line": "pt.cm", "end": "pt.wh"}, "cap": "cu.bk", "crest": ""}
const HOUSE_CHEEK := {"lean": 0.04, "foot": [["poly", 2.5, 0.09]], "body": TURQ, "frieze": {}, "cap": "cu.bk", "crest": ""}
const LOW := {"lean": 0.04, "foot": [["poly", 1.0, 0.08]], "body": TURQ, "frieze": {"key": "gz.nv", "h": 0.5, "disc": 0.0, "line": "pt.cm"}, "cap": "cu.bk", "crest": ""}
const LOW_GROUND := {"lean": 0.04, "foot": [["poly", 2.2, 0.08]], "body": TURQ, "frieze": {"key": "gz.nv", "h": 0.5, "disc": 0.0, "line": "pt.cm"}, "cap": "cu.bk", "crest": ""}
const WORKS := {"lean": 0.05, "foot": [["cu.bk", 0.5, 0.10]], "body": "bk.plain", "frieze": {}, "cap": "cu.bk", "crest": ""}
const WORKS_GROUND := {"lean": 0.05, "foot": [["cu.bk", 1.7, 0.10]], "body": "bk.plain", "frieze": {}, "cap": "cu.bk", "crest": ""}
const SR := 8.45                         # the star dome as it is seen: how wide, from where, how high
const SY := 7.35
const SH := 7.5
const FRONT := 142.6
const FACE := 140.4                      # how far the tiled front stands out into the walk
const EYES := {"wh": "#dfe0d2", "go": "#cda95c", "ro": "#bb8478", "aq": "#86b8ae", "sk": "#8aa2c4", "am": "#bf8a4c"}      # bottle glass, never quite clear


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func draw(z: Node3D) -> void:
	_hall(z)
	_front(z)
	_rest(z)
	_low(z)
	_stars(z)
	_domes(z)
	_pool(z)
	_fire(z)


# ------------------------------------------------------------------ the undressing hall, and its dome
static func _hall(z: Node3D) -> void:
	var k: Cd = z.k
	var blind := func(n: int, gap: float, y: float, h: float) -> Array:
		var out: Array = []
		for j in n:
			out.append({"x": (j - (n - 1) * 0.5) * gap, "y": y, "w": 2.5, "h": h, "head": "persian", "n": 12, "shut": true, "orders": [[0.06, -0.04, "trav"], [0.24, 0.07, "zel.t"], [0.06, 0.04, "trav"]], "rev": "pt.wh", "deep": 0.34, "fill": "pt.wh", "fill_d": 0.33, "sill": "trav"})
		return out
	Shell.block(z, Cd.rect2(FRONT, 111.7, 158.7, 128.9), 0.0, 14.2, HOUSE, {0: blind.call(4, 3.6, 0.9, 4.1), 1: blind.call(4, 3.6, 0.9, 4.1), 2: blind.call(4, 3.6, 3.2, 8.6), 3: [{"x": 0.0, "w": 5.6, "h": 9.7, "head": "persian", "n": 12, "bare": true, "door": true}]},
		{"from": {0: 7.0, 1: 7.1}, "behind": false, "gold": ""})
	var top := Shell.cupola(z, v2(151.0, 120.2), 13.6, {"r": 6.0, "n": 16, "drum": 3.5, "win": [1.15, 1.7, 0.85], "glass": ["gl.frost"], "dkey": "zel.t", "jamb": "trav", "eave": "trav", "gold": "bron",
		"dome": ["persian", 6.15, 6.6], "keys": ["rf.tq"], "gores": 48, "lobe": 0.34, "per": 1, "fin": 2.0, "rows": 22})
	z.set_meta("bath_top", top)
	Roofs.life(z, Rect2(143.6, 112.7, 14.2, 15.2), 13.6, 31, {"keep": [Rect2(144.2, 113.4, 13.6, 13.6)], "fill": 0.9, "kinds": ["line", "dry", "birds"], "hatch": false})


## THE FRONT, a frame of tile and writing fifteen metres high, and in it the cave one goes in by
static func _front(z: Node3D) -> void:
	var k: Cd = z.k
	var bw := 2.0
	var mouth := {"s": bw, "w": 2.6, "h": 3.4, "head": "persian", "n": 12, "orders": [[0.07, -0.05, "bk.w"], [0.22, 0.08, "zel.t"], [0.05, 0.04, "trav"]], "rev": "trav", "deep": 0.72, "sill": "cu.bk"}
	k.push(Cd.wall_frame(v2(FACE, 114.0), v2(FACE, 126.0), v2(0, 120), 0.0) * Transform3D(Basis.IDENTITY, Vector3(6.0, 0, 0)))
	Facade.portal(k, {"hw": 5.95, "h": 14.4, "aw": 5.4, "ah": 9.5, "t": 0.7, "deep": 2.9, "side": 2.4, "bw": bw, "back": [mouth], "niches": false, "tiers": 9, "m": 18, "foot": 0.9, "stone": "trav", "ids": [["alph"], ["rills"], ["caves"]], "line": "alph", "line_h": 0.6,
		"cells": ["pt.cm", "kash", "pt.cm"], "rear": 14.2})
	for s: float in [-1.0, 1.0]:
		k.put(Parts.arm_lamp(k, "g.oil", "bron"), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.2), Vector3(3.55 * s, 2.7, 0.0)))
	# the curtain in the door: heavy, wadded, always shut: one goes in between its halves
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -3.28)))
	k.put(Parts.drapes(k, "wo.#27454a", 2.75, 3.35, {"full": 1.5, "tail": ""}), Transform3D.IDENTITY)
	k.pop()
	k.put(Parts.bowl_lamp(k, 0.34, 2.6), Transform3D(Basis.IDENTITY, Vector3(0, 7.7, -1.5)))
	k.pop()
	z.omni(Vector3(FACE + 1.5, 4.2, 120.0), Color(1.0, 0.76, 0.48), 1.8, 9.0, {"role": "eve", "by": 0.0, "nogi": true})
	z.omni(Vector3(FACE - 2.6, 3.0, 120.0), Color(1.0, 0.76, 0.52), 1.1, 11.0, {"role": "eve", "by": 0.0, "nogi": true})


## an eye of glass in a collar of plaster: how the light gets down into a bath
static func bull(k: Cd, col: String) -> String:
	var nm := "bull_" + col.replace("#", "")
	if not k.has_part(nm):
		var p := k.piece(nm, 170.0)
		p.lathe("pt.wh", PackedVector2Array([v2(1.55, -0.30), v2(1.50, 0.18), v2(1.30, 0.42), v2(1.02, 0.44), v2(0.96, 0.24)]), 18)
		p.lathe("ln." + col, PackedVector2Array([v2(0.98, 0.26), v2(0.88, 0.50), v2(0.62, 0.72), v2(0.32, 0.83), v2(0.0, 0.86)]), 18)
	return nm


## a low dome with its rings of eyes: c its middle, y the deck, r its foot, h how high
static func low_dome(z: Node3D, c: Vector2, y: float, r: float, h: float, rings: Array, turn := 0.0) -> void:
	var k: Cd = z.k
	var nm := "lowdome_%d_%d" % [int(r * 100), int(h * 100)]
	if not k.has_part(nm):
		var p := k.piece(nm, 700.0)
		var prof := PackedVector2Array([v2(r + 0.16, -0.05), v2(r + 0.13, 0.32), v2(r + 0.02, 0.36)])
		for j in 15:
			var f := PI * 0.5 * (1.0 - j / 14.0)
			prof.append(v2(r * sin(f), 0.36 + h * cos(f)))
		p.lathe("pt.wh", prof, 40)
	k.put(nm, Transform3D(Basis(Vector3.UP, turn), Vector3(c.x, y, c.y)))
	k.sol_cyl(Vector3(c.x, y, c.y), r * 0.9, h * 0.7)
	var hue := ["wh", "wh", "aq", "wh", "sk", "wh", "wh", "aq", "go"]
	var q := int(absf(c.x * 7.0 + c.y * 3.0))
	for ring: Array in rings:
		var f: float = ring[0]
		var n: int = ring[1]
		for i in n:
			var a := TAU * (i + 0.5 * (q % 2)) / n + turn
			var N := Vector3(sin(f) * cos(a) / r, cos(f) / h, sin(f) * sin(a) / r).normalized()
			q += 1
			k.put(bull(k, EYES[hue[q % 9]]), Transform3D(Basis(Quaternion(Vector3.UP, N)).scaled(Vector3.ONE * float(ring[2])), Vector3(c.x + r * sin(f) * cos(a), y + 0.36 + h * cos(f), c.y + r * sin(f) * sin(a))))


# ------------------------------------------------------------------ the cooling room: a court of canes between its paper and the wall
static func _rest(z: Node3D) -> void:
	var k: Cd = z.k
	# the paper walls, west and north: by night they are lamps
	Shell.coping(z, Cd.rect2(143.75, 98.75, 158.7, 111.75), 6.9, LOW, {"skip": [2], "gold": ""})
	for q: Array in [[v2(143.75, 98.75), v2(143.75, 111.75), v2(0, 105)], [v2(143.75, 98.75), v2(158.7, 98.75), v2(150, 0)]]:
		var L := k.on_wall(q[0], q[1], q[2], 0.0)
		k.skin("cu.gy", 0.0, L, -1.25, 0.5)
		k.skin("win.p", 0.0, L, 0.5, 4.3)
		k.skin(TURQ, 0.0, L, 4.3, 6.9)
		var n := roundi(L / 1.0)
		for i in n + 1:
			k.bx("beam", L * i / n - 0.04, 0.46, 0.0, L * i / n + 0.04, 4.34, 0.07, 0.0, "nb")
		for y: float in [0.48, 1.42, 2.38, 3.34, 4.3]:
			k.bx("beam", 0.0, y - 0.03, 0.0, L, y + 0.03, 0.05, 0.0, "n")
		k.sol_box(0.0, -1.25, -0.4, L, 6.9, 0.0)
		k.pop()
	Garden.wall(z, v2(142.95, 97.45), v2(142.95, 111.8), -0.2, 3.3, "pt.wh", {"t": 0.62, "tiles": "rf.tq", "deep": 1.15})
	Garden.wall(z, v2(158.9, 97.45), v2(142.65, 97.45), -0.2, 3.3, "pt.wh", {"t": 0.62, "tiles": "rf.tq", "deep": 1.15})
	Garden.wall(z, v2(158.9, 98.25), v2(158.9, 97.45), -0.2, 3.3, "pt.wh", {"t": 0.62, "tiles": "rf.tq", "deep": 1.15})
	k.flat("moss", Cd.rect2(143.2, 97.7, 158.9, 98.8), 0.02)
	k.flat("moss", Cd.rect2(143.2, 98.8, 143.8, 111.8), 0.02)
	var g: RefCounted = z.grow()
	var solid: int = g.body.size()      # (a hedge of bamboo between the drying yard and the lane: clumps, with fern at their feet)
	for j in 8:
		g.pressed("bamb", Vector3(144.5 + 1.95 * j, 0.0, 98.10 + 0.08 * sin(j * 2.3)), Vector2(0, -1), 0.80 + 0.22 * absf(sin(j * 1.7)))
	for j in 6:
		g.pressed("bamb", Vector3(143.46, 0.0, 100.2 + 2.05 * j), Vector2(-1, 0), 0.78 + 0.22 * absf(sin(j * 1.3)))
	g.body.resize(solid)
	for j in 26:
		g.pressed("fern", Vector3(143.9 + 0.58 * j, 0.0, 98.22 + 0.10 * sin(j * 2.3)), Vector2(0, -1), 0.72 + 0.3 * absf(sin(j * 1.7)), 0.55, 0.2)
	Roofs.life(z, Rect2(144.6, 99.6, 13.6, 11.6), 6.3, 32, {"fill": 0.75, "kinds": ["line", "line", "bed", "shade", "pots", "birds"]})


# ------------------------------------------------------------------ the low rooms between
static func _low(z: Node3D) -> void:
	var k: Cd = z.k
	Shell.block(z, Cd.rect2(158.65, 97.85, 170.85, 112.3), -1.2, 6.9, LOW_GROUND, {}, {"skip": [1, 2, 3], "behind": false, "gold": "", "hole": Cd.rect2(165.6, 99.5, 168.9, 110.5)})
	Shell.wall(z, v2(158.65, 98.95), v2(158.65, 97.85), v2(150.0, 98.4), -1.2, 6.9, LOW_GROUND, [], {"ends": [false, true], "solid": false})
	Shell.block(z, Cd.rect2(158.7, 112.3, 170.3, 128.0), 0.0, 6.9, LOW, {}, {"skip": [0, 1, 3], "behind": false, "gold": "", "roof": "pt.wh"})
	Shell.block(z, Cd.rect2(170.3, 111.4, 187.95, 129.0), -1.2, 7.3, LOW_GROUND, {}, {"skip": [0], "behind": false, "gold": "", "from": {1: 5.0, 2: 0.0, 3: 6.2}})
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
	# where its overflow leaves for the kitchen garden: a pipe of bronze, a stone it has worn hollow
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(163.0, 0.0, 97.9)))
	k.lathe_z("trav", Vector3(0, 1.05, -0.02), 0.26, 0.07, 24)
	k.tube("bron", PackedVector3Array([Vector3(0, 1.05, -0.2), Vector3(0, 1.08, 0.24), Vector3(0, 1.02, 0.44), Vector3(0, 0.94, 0.52)]), [0.075, 0.075, 0.080, 0.085], 14, true)
	k.lathe_at("trav", v2(0, 0.85), PackedVector2Array([v2(0.72, -1.25), v2(0.74, 0.18), v2(0.70, 0.24), v2(0.52, 0.24), v2(0.46, 0.05), v2(0.0, 0.0)]), 28)
	k.flat("wa.pool", Cd.ring(24, 0.50, v2(0, 0.85)), 0.16)
	k.sol_cyl(Vector3(0, -0.9, 0.85), 0.74, 1.14)
	k.pop()
	var f := Flow.new()
	f.arc(Vector3(163.0, 0.93, 97.32), Vector3(0, -0.2, -0.9), 0.17, 0.04, 0.06, 7, 10)
	f.build(z, "BathSpout")


# ------------------------------------------------------------------ the star dome
static func _stars(z: Node3D) -> void:
	var k: Cd = z.k
	var c := AT + Bath.HOT
	var prof := PackedVector2Array([v2(SR + 0.35, SY - 0.75), v2(SR + 0.35, SY - 0.15), v2(SR + 0.12, SY)])
	for j in 29:
		var f := PI * 0.5 * (1.0 - j / 28.0)
		prof.append(v2(SR * sin(f), SY + SH * cos(f)))
	k.lathe_at("pt.wh", c, prof, 96)
	k.lathe_at("trav", c, PackedVector2Array([v2(SR + 0.36, SY - 0.62), v2(SR + 0.44, SY - 0.58), v2(SR + 0.44, SY - 0.42), v2(SR + 0.36, SY - 0.38)]), 96)
	for q: Array in Bath.stars():      # (from below they are stars: cut so in the shell, under round glass)
		var f: float = q[0]
		var a: float = q[1]
		var n := Vector3(sin(f) * cos(a) / SR, cos(f) / SH, sin(f) * sin(a) / SR).normalized()
		k.put(bull(k, EYES[q[3]]), Transform3D(Basis(Quaternion(Vector3.UP, n)).scaled(Vector3.ONE * (float(q[2]) * 1.12 + 0.02)), Vector3(c.x + SR * sin(f) * cos(a), SY + SH * cos(f), c.y + SR * sin(f) * sin(a))))
	k.put(Parts.finial(k, 1.5, "bron"), Transform3D(Basis.IDENTITY, Vector3(c.x, SY + SH + 0.02, c.y)))
	k.sol_cyl(Vector3(c.x, SY, c.y), SR * 0.92, SH * 0.6)
	# and at the four corners a small one
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			low_dome(z, c + v2(sx * 7.05, sz * 7.05), 6.72, 1.42, 1.25, [[0.0, 1, 0.11], [0.62, 6, 0.10], [1.10, 9, 0.10]], sx + sz * 0.4)
	z.omni(Vector3(c.x, SY + SH + 3.0, c.y), Color(0.80, 0.90, 1.0), 0.5, 14.0, {"role": "eve", "by": 0.0, "nogi": true})


# ------------------------------------------------------------------ on the warm rooms and the cold one: the small domes, each a little out of true
static func _domes(z: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 58
	var one := [[0.0, 1, 0.12], [0.42, 6, 0.105], [0.80, 11, 0.105], [1.16, 15, 0.10]]
	for i in 3:
		for j in 4:
			var r := 1.62 + rng.randf_range(-0.07, 0.07)
			low_dome(z, v2(160.95 + 3.62 * i + rng.randf_range(-0.05, 0.05), 114.55 + 3.70 * j + rng.randf_range(-0.05, 0.05)), 6.3, r, r * 0.86, one, rng.randf() * TAU)
	for j in 3:
		low_dome(z, v2(161.9, 100.6 + 3.9 * j), 6.3, 1.72, 1.45, one, rng.randf() * TAU)


# ------------------------------------------------------------------ the Sultan's pool, under a roof of lead
static func _pool(z: Node3D) -> void:
	var k: Cd = z.k
	Shell.block(z, Cd.rect2(170.65, 97.25, 188.85, 111.5), -1.2, 10.7, HOUSE_GROUND, {}, {"from": {2: 7.3, 3: 6.9}, "gold": "", "bare": true, "brow": "", "reach": 2.0,
		"look": {"persian": {"fill": "gl.frost.o", "fill_d": 0.34, "orders": [[0.10, -0.05, "trav"], [0.30, 0.07, "haft.s"], [0.05, 0.05, "trav"]]}}})
	Shell.wall(z, v2(170.65, 98.45), v2(170.65, 97.25), v2(160.0, 97.8), -1.2, 6.94, HOUSE_CHEEK, [], {"ends": [false, true], "solid": false})
	Shell.wall(z, v2(188.85, 111.5), v2(187.55, 111.5), v2(188.2, 116.0), -1.2, 7.34, HOUSE_CHEEK, [], {"ends": [true, false], "solid": false})
	Shell.hipped(k, "rf.pb", Vector3(179.75, 10.86, 104.4), 9.7, 7.8, 4.6, {"under": "wal", "fin": 2.0, "gold": "bron"})
	# two pipes for what the roof sheds
	for x: float in [171.35, 188.15]:      # (they lean as the wall leans)
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0.0, 97.3)))
		k.tube("rf.pb", Cd.bend(PackedVector3Array([Vector3(0, 9.55, -0.55), Vector3(0, 9.50, -0.16), Vector3(0, 0.35, 0.21), Vector3(0, 0.22, 0.42)]), 0.12, 4), 0.07, 10, true)
		for y: float in [1.4, 3.9, 6.4, 8.9]:
			k.bx("iron", -0.10, y - 0.03, 0.10 - 0.04 * y, 0.10, y + 0.03, 0.30 - 0.04 * y, 0.006)
		k.pop()


# ------------------------------------------------------------------ the furnace, and its chimney, wrung like a cloth
static func _fire(z: Node3D) -> void:
	var k: Cd = z.k
	var vent := func(n: int, gap: float) -> Array:
		var out: Array = []
		for j in n:
			out.append({"x": (j - (n - 1) * 0.5) * gap, "y": 4.1, "w": 1.5, "h": 0.8, "head": "flat", "shut": true, "orders": [[0.14, -0.03, "cu.gy"]], "rev": "cu.gy", "deep": 0.4, "fill": "ja.k", "fill_d": 0.2, "glow": "win", "sill": "cu.gy"})
		return out
	Shell.block(z, Cd.rect2(187.84, 111.74, 202.86, 128.76), -1.2, 5.2, WORKS_GROUND, {0: vent.call(3, 4.2), 1: vent.call(4, 3.8),
		2: [{"x": -4.35, "y": -0.4, "w": 1.8, "h": 2.6, "head": "flat", "door": true, "orders": [[0.32, -0.07, "old.d"]], "rev": "old.d", "deep": 0.42, "sill": ""}]}, {"skip": [3], "gold": "", "doors": {}})      # (its door is at the foot of the yard's ramp, under the wall's own foot: cut by hand)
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
	k.sheet("bk.plain", rows, false, -1.0)
	for i in LOBES:
		var line := PackedVector3Array()
		for j in 61:
			var t := j / 60.0
			var R := lerpf(1.75, 1.02, pow(t, 0.7)) + 0.28 * exp(-pow((t - 0.965) / 0.03, 2.0))
			var a := TAU * (i + 0.5) / LOBES + t * TAU * 0.62
			line.append(at + Vector3(cos(a), 0, sin(a)) * R * 0.945 + Vector3(0, 17.6 * t, 0))
		lines.append(line)
		k.tube("bk.plain", line, 0.10, 7)
	k.lathe_at("rf.pb", v2(at.x, at.z), PackedVector2Array([v2(1.18, at.y + 17.5), v2(1.42, at.y + 17.75), v2(1.42, at.y + 17.95), v2(1.10, at.y + 18.1), v2(0.98, at.y + 18.9), v2(0.86, at.y + 18.9), v2(0.86, at.y + 17.0)]), 36)
	k.flat("pt.bk", Cd.ring(24, 0.88, v2(at.x, at.z)), at.y + 18.2)
	k.sol_cyl(at, 1.6, 12.0)
	Garden.steam(z, at + Vector3(0, 19.2, 0), 0.7, {"n": 22, "size": 3.6, "up": 1.3, "a": 0.20, "life": 9.0, "col": Color(0.40, 0.37, 0.36), "far": 260.0})
	# seen from the yard while the room itself is put away: the dark, and on the floor of it what the fire throws out of its mouth round the corner
	var s: Cd = z.stand_in("bath")
	s.on_wall(v2(188.6, 121.8), v2(194.2, 121.8), v2(191, 200), -1.6)
	s.skin("pt.#14100d", 0.0, 5.6, 0.0, 3.4)
	s.put(Parts.soot(s, true, 1.1), Transform3D(Basis.IDENTITY.scaled(Vector3(2.2, 1.2, 1.0)), Vector3(3.3, 0.55, 0.02)))
	s.pop()
	for x: float in [188.6, 194.2]:
		s.quad("pt.#14100d", Vector3(x, -1.6, 121.8), Vector3(x, -1.6, 128.2), Vector3(x, 1.8, 128.2), Vector3(x, 1.8, 121.8), Vector3(1.0 if x < 190.0 else -1.0, 0, 0))
	s.flat("pt.#14100d", Cd.rect2(188.6, 121.8, 194.2, 128.2), 1.6, false)
	s.flat("old.d", Cd.rect2(188.6, 121.8, 194.2, 128.6), -1.61)
