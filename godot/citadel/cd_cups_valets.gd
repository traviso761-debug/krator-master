extends RefCounted
## THE VALETS' ROOM (second version, 2026-12-28; PLAN.md 2a). Six men sleep in it, and it has two halves: blue for the two who dress him, yellow for the four who carry him. The line
## between them goes through everything there is: the boards, the beams, the table and what stands on it, the chimney, the lantern, and overhead a slit in the roof with blue glass on
## the one side of a bar and yellow on the other. It runs due north, so that at noon the sun lies on the line; before noon it is with the blues, and after it with the yellows.
## Each side keeps what it knows of him: the one a body of linen with his measures, the other a sack of sand with his weight.
## Axes: the zone's own (cups); west (-x) is blue.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Waiting := preload("res://citadel/cd_z_waiting.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Kitchen := preload("res://citadel/cd_z_kitchen.gd")
const MID := -9.0
const X0 := -16.0
const X1 := -2.0
const Z0 := 2.6
const Z1 := 21.0
const H := 5.0
const SLIT := [3.6, 20.0]
const HALF := 0.17
# (first what is west)
const WALL := ["lw.#3d5d92", "lw.#b09a5c"]
const DADO := ["val.b", "val.y"]      # below, as in a house in the country: a field to a hand, scored and filled with a feather
const DADO_Y := 1.16
const BREAST := ["val.cb", "val.cy"]
const WOOD := ["wd.#2f4d7e", "wd.#a58a3c"]
const DARK := ["wd.#1e3156", "wd.#75602a"]
const COAT := ["34548a", "b8973c"]
const WOOL := ["ab.blue", "ab.gold"]
const GLASS := ["gl.two.b", "gl.two.y"]
const PANE := ["gl.val.b", "gl.val.y"]      # (in the walls: a sky behind it)
const WARE := ["gz.#23417a", "gz.#b98a2c"]
const DAYS := [Color(0.82, 0.91, 1.0), Color(1.0, 0.96, 0.86)]      # (the paint does the colouring, not the light)
const LAMPS := [Color(0.72, 0.83, 1.0), Color(1.0, 0.85, 0.60)]
const TABLE := [6.3, 10.1]
const WAYS := [[-9, 2.5, -9, 5.4], [-9, 5.4, -11.3, 7.2], [-11.3, 7.2, -11.2, 18.6], [-11.2, 10.95, -13.1, 10.95], [-11.2, 14.4, -14.3, 15.0], [-14.3, 14.6, -14.3, 19.0], [-9, 5.4, -6.8, 7.2],
	[-6.8, 7.2, -6.8, 18.6], [-6.8, 11.6, -3.5, 10.6], [-3.5, 9.6, -3.5, 19.4], [-6.8, 6.6, -3.0, 5.8], [-10.9, 19.0, -7.1, 19.0]]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## which way a half lies
static func way(w: int) -> float:
	return -1.0 if w == 0 else 1.0


static func half(w: int, z0 := Z0, z1 := Z1) -> PackedVector2Array:
	return Cd.rect2(X0, z0, MID, z1) if w == 0 else Cd.rect2(MID, z0, X1, z1)


## a box from the line outward by x0 to x1, on side w
static func by(k: Cd, w: int, key: String, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, bevel := 0.0, skip := "") -> void:
	var a := MID + way(w) * x0
	var b := MID + way(w) * x1
	k.bx(key, minf(a, b), y0, z0, maxf(a, b), y1, z1, bevel, skip)


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var head := v2(-13.0, 10.0)
	var hole := Sets.well(head, v2(0, -1), 1.4, 7.0, 12.0, 2.5)
	var st: Dictionary = (Waiting.PLAIN as Dictionary).duplicate(true)
	st["floor"] = {"key": "boards.1", "wells": [hole]}
	st["bands"] = [[0.0, 0.13, DARK[1]], [0.13, DADO_Y, DADO[1]], [DADO_Y, DADO_Y + 0.045, DARK[1], 0.018], [DADO_Y + 0.045, 99.0, WALL[1]]]
	st["ceil"] = {"k": "none"}
	var win := func(x: float, w: int) -> Dictionary: return {"x": x, "y": 1.5, "w": 1.3, "h": 1.7, "head": "trap", "orders": [[0.17, -0.02, DARK[w]]], "rev": WALL[w], "fill": PANE[w], "fill_d": 0.4, "lamp": [DAYS[w], 3.4, 15.0, 0.7]}
	for w in 2:
		z.mats.call("like", "boards.%d" % w, "boards", {"coat": COAT[w], "gi": Color(COAT[w]).srgb_to_linear() * 0.8})
		var m := z.mats.mat("boards.%d" % w) as ShaderMaterial
		var list := []
		for q: Array in WAYS:
			list.append(Vector4(q[0], q[1], q[2], q[3]))
		m.set_shader_parameter("way", list)
		m.set_shader_parameter("ways", list.size())
	var r := Rooms.dress(z, "cups.valets", st, {"win": {2: [win.call(-3.6, 1), win.call(3.6, 0)]}})      # (as one faces that wall the yellow is on the left)
	for q: PackedVector2Array in Rooms.cut(half(0), [hole]):
		k.flat("boards.0", q, 0.003, true)
	k.bx("brass", MID - 0.014, 0.0, Z0, MID + 0.014, 0.0055, Z1, 0.0, "b")
	_walls(k, r)
	_overhead(z, k, r)
	_down(z, k, head, hole)
	_beds(z, k)
	_table(z, k)
	_chimney(z, k, r)
	_shape(k)
	_weight(k)
	_rest(z, k, r)
	z.probe(Vector3(MID, 2.4, (Z0 + Z1) * 0.5), Vector3(14.2, 5.2, 18.8), {"box": true, "interior": true, "off": Vector3(0.6, -0.6, 1.4)})
	z.thing({"id": "cups.halves", "p": Vector3(MID, 0.9, Z0 + 2.4), "kind": "look", "reach": 3.6})


static func _walls(k: Cd, r: Dictionary) -> void:
	for j in 4:
		var L: Dictionary = r["walls"][j]
		var mid: float = float(L["L"]) * 0.5
		if j == 1:
			continue
		var x0 := 0.0 if j != 2 else mid      # (from its left end: the north wall runs from west to east, the south wall back)
		var x1: float = float(L["L"]) if j == 3 else x0 + mid
		var holes: Array = []
		for op: Dictionary in L["ops"]:
			var c := float(op["s"])
			var g := Rooms.half(op) - 0.02
			if c + g > x0 and c - g < x1:
				holes.append(Cd.moved(Cd.grow(Cd.outline(str(op["head"]), float(op["w"]), float(op["h"]), int(op.get("n", 1))), g - float(op["w"]) * 0.5, false), v2(c, float(op.get("y", 0.0)))))
		k.push(L["fr"])
		k.skin(DARK[0], x0, x1, 0.0, 0.13, holes, 0.005)
		k.skin(DADO[0], x0, x1, 0.13, DADO_Y, holes, 0.005)
		k.skin(WALL[0], x0, x1, DADO_Y, H, holes, 0.005)
		for q: Array in _between(x0, x1, holes, DADO_Y):
			k.bx(DARK[0], q[0], DADO_Y, 0.0, q[1], DADO_Y + 0.045, 0.024, 0.003, "n")
		if j == 0:
			k.bx("brass", mid - 0.014, 2.4, 0.0, mid + 0.014, H, 0.010, 0.0, "n")
		k.pop()


## from a to b along a wall, without the openings that are there at the height y
static func _between(a: float, b: float, holes: Array, y: float) -> Array:
	var cuts: Array = []
	for h: PackedVector2Array in holes:
		var x0 := 1e6
		var x1 := -1e6
		var lo := 1e6
		var hi := -1e6
		for p in h:
			x0 = minf(x0, p.x)
			x1 = maxf(x1, p.x)
			lo = minf(lo, p.y)
			hi = maxf(hi, p.y)
		if lo < y and hi > y:
			cuts.append([x0, x1])
	cuts.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
	var out: Array = []
	var at := a
	for c: Array in cuts:
		if float(c[0]) > at + 0.02:
			out.append([at, minf(float(c[0]), b)])
		at = maxf(at, float(c[1]))
	if at < b - 0.02:
		out.append([at, b])
	return out


## fourteen beams, each of one tree and two colours; boards; and the slit
static func _overhead(z: Node3D, k: Cd, r: Dictionary) -> void:
	for w in 2:
		var o := {"bracket": WOOD[w], "gold": WOOD[w]}
		for j in 14:
			var zz := Z0 + (Z1 - Z0) * (j + 0.5) / 14.0
			k.put(Rooms._beam(k, DARK[w], (X1 - X0) * 0.5, 0.20, 0.28, o, w == 0, w == 1), Transform3D(Basis.IDENTITY, Vector3((X0 + MID) * 0.5 if w == 0 else (MID + X1) * 0.5, H, zz)))
			k.flat(DARK[w], half(w, zz - 0.10, zz + 0.10), H - 0.004, true)      # (what the sun meets)
		var a := X0 if w == 0 else MID + HALF
		var b := MID - HALF if w == 0 else X1
		k.flat(WOOD[w], Cd.rect2(a, Z0, b, Z1), H, false)
		for q: Array in [[Z0, SLIT[0]], [SLIT[1], Z1]]:
			k.flat(WOOD[w], Cd.rect2(MID - HALF, q[0], MID, q[1]) if w == 0 else Cd.rect2(MID, q[0], MID + HALF, q[1]), H, false)
		var x := MID + way(w) * HALF
		k.quad(WALL[w], Vector3(x, H, SLIT[0]), Vector3(x, H, SLIT[1]), Vector3(x, H + 0.34, SLIT[1]), Vector3(x, H + 0.34, SLIT[0]), Vector3(-way(w), 0, 0))
		for e: float in SLIT:
			k.quad(WALL[w], Vector3(MID, H, e), Vector3(x, H, e), Vector3(x, H + 0.34, e), Vector3(MID, H + 0.34, e), Vector3(0, 0, 1.0 if e < 10.0 else -1.0))
		k.quad(GLASS[w], Vector3(MID, H + 0.34, SLIT[0]), Vector3(x, H + 0.34, SLIT[0]), Vector3(x, H + 0.34, SLIT[1]), Vector3(MID, H + 0.34, SLIT[1]), Vector3.DOWN)
		z.area(Vector3(MID + way(w) * 0.09, H + 0.20, (Z0 + Z1) * 0.5), Vector3(way(w) * 0.62, -1.0, 0.0).normalized(), 0.30, 15.8, DAYS[w], 1.5, 12.0, {"gi": 1.6, "fog": 0.45, "spec": 0.0, "role": "day"})
	k.bx("brass", MID - 0.014, H + 0.28, SLIT[0], MID + 0.014, H + 0.345, SLIT[1], 0.0, "tns")
	for j in 21:
		var zz: float = SLIT[0] + 0.82 * j
		k.bx("bron", MID - HALF, H + 0.30, zz - 0.010, MID + HALF, H + 0.345, zz + 0.010, 0.0, "tew")
	z.glass_sun("Slit", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(MID, H + 0.30, 11.8)), HALF * 2.0, 16.4, "gl_halves", 44.0, Vector3(X0, 0.0, Z0), Vector3(X1, H, Z1), {"k": 0.0005, "sat": 1.15, "mean": Color(0.86, 0.84, 0.74), "back": 0.7, "back_r": 9.0, "floor": 0.0})
	Rooms.shade_top(z, r["poly"], H + 0.42)


## down to the servants' hall: it leaves on the blue side
static func _down(z: Node3D, k: Cd, head: Vector2, hole: PackedVector2Array) -> void:
	var lime: String = WALL[0]
	Sets.flight(z, Vector3(head.x, 0.0, head.y), v2(0, -1), 1.4, 7.0, 12.0, {"key": "cu.gy", "wall": lime, "head": 2.5, "hung": true, "rail": "brass", "sides": [-1.0]})
	k.flat("cu.gy", Cd.rect2(-13.7, -3.02, -12.3, -1.99), -7.0)      # (the last metre of it, to the hall's own wall)
	k.flat("pt.wh", Cd.rect2(-13.7, -3.02, -12.3, -1.99), -4.5, false)
	for s: float in [-1.0, 1.0]:
		k.quad(lime, Vector3(-13.0 + 0.7 * s, -7.0, -3.02), Vector3(-13.0 + 0.7 * s, -7.0, -1.99), Vector3(-13.0 + 0.7 * s, -4.5, -1.99), Vector3(-13.0 + 0.7 * s, -4.5, -3.02), Vector3(-s, 0, 0))
	k.sol_floor(Cd.rect2(-13.9, -3.1, -12.1, -1.9), -7.0, 0.3)
	Sets.well_rail(z, hole, 0.0, WOOD[0], DARK[0], "brass")


static func _beds(z: Node3D, k: Cd) -> void:
	for q: Array in [[0, 15.45, 1], [0, 18.0, 2], [1, 10.35, 7], [1, 12.9, 3], [1, 15.45, 4], [1, 18.0, 5]]:
		var w: int = q[0]
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 * way(w)), Vector3(X1 if w == 1 else X0, 0.0, q[1])))
		_cupboard(k, w, q[2])
		z.bed(Vector3(-0.02, 0.77, 0.55), Vector3.LEFT)
		k.pop()


## a bed in a painted cupboard, 2.4 long, 1.1 deep, drawers under it, a curtain half drawn; the back on the wall at the origin, front to +z
static func _cupboard(k: Cd, w: int, seed_: int) -> void:
	var body: String = DARK[w]
	var face: String = WOOD[w]
	k.bx(body, -1.22, 0.0, 0.0, 1.22, 0.62, 1.10, 0.0, "nb")
	k.bx(body, -1.22, 2.22, 0.0, 1.22, 2.55, 1.10, 0.0, "n")
	for s: float in [-1.0, 1.0]:
		k.bx(body, minf(s * 1.22, s * 1.06), 0.62, 0.0, maxf(s * 1.22, s * 1.06), 2.22, 1.10, 0.0, "ntb")
	k.quad(face, Vector3(-1.06, 0.62, 0.03), Vector3(1.06, 0.62, 0.03), Vector3(1.06, 2.22, 0.03), Vector3(-1.06, 2.22, 0.03), Vector3(0, 0, 1))
	k.flat(face, Cd.rect2(-1.06, 0.0, 1.06, 1.06), 2.22, false)
	for q: Array in [[-1.236, 2.50, 1.236, 2.60, 1.15], [-1.230, 2.17, 1.230, 2.23, 1.118], [-1.230, 0.59, 1.230, 0.64, 1.118]]:
		k.bx(face, q[0], q[1], 0.0, q[2], q[3], q[4], 0.006, "n")
	for j in 3:
		var x := -0.80 + 0.80 * j
		k.bx(face, x - 0.36, 0.10, 1.095, x + 0.36, 0.52, 1.114, 0.005, "n")
		k.lathe_z("bron", Vector3(x, 0.31, 1.12), 0.022, 0.022, 12)
		k.bx(face, x - 0.36, 2.28, 1.095, x + 0.36, 2.46, 1.112, 0.005, "n")
	k.put(Parts.cushion(k, "mu.cm", 2.06, 0.98, 0.14, "mu.cm"), Transform3D(Basis.IDENTITY, Vector3(0, 0.62, 0.55)))
	k.put(Parts.cushion(k, WOOL[w], 1.35, 1.00, 0.11), Transform3D(Basis(Vector3.UP, 0.03 * sin(seed_ * 3.0)), Vector3(-0.32, 0.72, 0.56)))
	k.put(Parts.pillow(k, "mu.wh", 0.66, 0.38, 0.13), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.79, 0.755, 0.54)))
	k.bx(body, -1.06, 1.52, 0.03, -0.42, 1.545, 0.27, 0.003)
	var up := Vector3(-0.74, 1.545, 0.15)
	match seed_:
		1:
			Craft._tomes(k, "tome", -1.03, -0.62, 1.545, 0.19, 0.30, _dice(11), 0.5)
			k.put(Parts.cup(k, "gz.#d9cfb8", 0.08), Transform3D(Basis.IDENTITY, Vector3(-0.50, 1.545, 0.15)))
		2:
			k.put(Craft.hat(k), Transform3D(Basis(Vector3.UP, 0.4), up))
		3:
			k.put(Parts.painted_jar(k, 0.24, "ja.co"), Transform3D(Basis.IDENTITY, up + Vector3(-0.12, 0, 0)))
			k.put(Parts.cup(k, "gz.#d9cfb8", 0.08), Transform3D(Basis.IDENTITY, up + Vector3(0.16, 0, 0.02)))
		4:
			k.put(Craft.lute(k, 1), Transform3D(Basis(Vector3.BACK, 0.30), Vector3(0.10, 1.22, 0.10)))
		5:
			k.put(Craft.sock(k), Transform3D(Basis.IDENTITY, Vector3(-0.60, 1.50, 0.29)))
			k.put(Craft.sock(k, "kn.#7a3b2e"), Transform3D(Basis(Vector3.UP, 0.3), Vector3(-0.80, 1.50, 0.29)))
		7:
			Craft._tomes(k, "tome", -1.03, -0.80, 1.545, 0.19, 0.30, _dice(5), 0.2)
			k.put(Craft.hat(k, "wo.#6b2a2e"), Transform3D(Basis(Vector3.UP, 1.4), up + Vector3(0.12, 0, 0)))
	Parts.cloth(k, "da.#22406f" if w == 0 else "da.#8a6826", 0.95, 1.52, 26, 9, func(u: float, v: float) -> Vector3:
		var x := -1.03 + (0.42 + 0.09 * (seed_ % 4)) * u + 0.02 * sin(v * 5.0)
		return Vector3(x, 2.17 - 1.47 * v, 1.02 + (0.030 * sin(u * 31.0 + seed_) + 0.014 * sin(u * 57.0 + 2.0 * seed_)) * (0.55 + 0.6 * v)), true)
	k.tube("iron", PackedVector3Array([Vector3(-1.06, 2.17, 1.02), Vector3(1.06, 2.17, 1.02)]), 0.009, 6)
	k.sol_box(-1.22, 0.0, 0.0, 1.22, 0.74, 1.10)
	k.sol_box(-1.22, 0.74, 0.0, -1.06, 2.5, 1.10)
	k.sol_box(1.06, 0.74, 0.0, 1.22, 2.5, 1.10)


static func _dice(n: int) -> RandomNumberGenerator:
	var g := RandomNumberGenerator.new()
	g.seed = n
	return g


## one boot, s which foot
static func _boot(k: Cd, s: float) -> String:
	var nm := "oneboot_%d" % int(s)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.tube("vt.go", PackedVector3Array([Vector3(0, 0.05, -0.10), Vector3(0, 0.052, 0.02), Vector3(s * 0.012, 0.043, 0.11), Vector3(s * 0.012, 0.036, 0.165), Vector3(s * 0.010, 0.036, 0.198)]), [0.046, 0.050, 0.043, 0.030, 0.012], 12, true)
	p.tube("vt.go", PackedVector3Array([Vector3(0, 0.05, -0.095), Vector3(0, 0.16, -0.10), Vector3(s * 0.01, 0.27, -0.10)]), [0.046, 0.048, 0.058], 12, true)
	p.lathe_at("gilt", v2(s * 0.01, -0.10), PackedVector2Array([v2(0.059, 0.255), v2(0.062, 0.267), v2(0.059, 0.281)]), 14)
	p.bx("obs.k", -0.045, 0.0, -0.145, 0.045, 0.012, 0.14, 0.004)
	return nm


static func _brush(k: Cd) -> String:
	var nm := "bootbrush"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 25.0)
	p.bx("wal", -0.085, 0.030, -0.028, 0.085, 0.052, 0.028, 0.008)
	p.bx("hair.br", -0.078, 0.0, -0.023, 0.078, 0.031, 0.023, 0.0, "t")
	return nm


## the table lies along the line, and whoever sits down at it sits in his own colour
static func _table(z: Node3D, k: Cd) -> void:
	var a: float = TABLE[0]
	var b: float = TABLE[1]
	for w in 2:
		for j in 2:
			by(k, w, WOOD[w], 0.002 + 0.235 * j, 0.715, a - 0.012 * ((w + j) % 2), 0.233 + 0.235 * j, 0.760, b + 0.010 * ((w + 2 * j) % 3), 0.006)
		for e: float in [a + 0.55, b - 0.62]:
			by(k, w, DARK[w], 0.27, 0.0, e, 0.35, 0.65, e + 0.075, 0.004, "bt")
			by(k, w, DARK[w], 0.0, 0.640, e - 0.005, 0.43, 0.716, e + 0.080, 0.004, "t")
			by(k, w, DARK[w], 0.0, 0.20, e + 0.015, 0.28, 0.26, e + 0.06, 0.0)
		# his bench
		by(k, w, WOOD[w], 0.82, 0.405, a + 0.30, 1.14, 0.450, b - 0.30, 0.007)
		for e: float in [a + 0.62, b - 0.70]:
			by(k, w, DARK[w], 0.86, 0.0, e, 1.10, 0.405, e + 0.07, 0.004, "bt")
		k.sol_box(minf(MID + way(w) * 0.82, MID + way(w) * 1.14), 0.0, a + 0.30, maxf(MID + way(w) * 0.82, MID + way(w) * 1.14), 0.45, b - 0.30)
		# one of the pair is his, and a brush
		k.put(_boot(k, way(w)), Transform3D(Basis(Vector3.UP, 0.5 * way(w) + PI * float(w)), Vector3(MID + way(w) * 0.20, 0.760, 7.72 + 0.10 * w)))
		k.put(_brush(k), Transform3D(Basis(Vector3.UP, 0.7 - 1.9 * w), Vector3(MID + way(w) * 0.30, 0.760, 7.40 + 0.72 * w)))
		k.lathe_at("bron", v2(MID + way(w) * 0.16, 8.22 - 0.5 * w), PackedVector2Array([v2(0.034, 0.760), v2(0.036, 0.765), v2(0.036, 0.785), v2(0.030, 0.785), v2(0.029, 0.776), v2(0.0, 0.776)]), 16)
		for i in [2, 4][w]:
			k.put(Parts.cup(k, WARE[w], 0.085), Transform3D(Basis.IDENTITY, Vector3(MID + way(w) * (0.17 + 0.17 * fposmod(i * 0.618 + 0.2, 1.0)), 0.760, 9.34 + 0.17 * i - 0.17 * w)))
	k.bx("brass", MID - 0.014, 0.745, a - 0.004, MID + 0.014, 0.7625, b + 0.004, 0.0, "b")
	k.sol_box(MID - 0.47, 0.0, a, MID + 0.47, 0.76, b)
	# round cards: each has laid his side of the line, and the heap lies on it
	for w in 2:
		for i in 6:
			_card(k, Vector3(MID + way(w) * (0.115 + 0.006 * sin(i * 2.0)), 0.7605 + 0.0008 * i, 6.52 + 0.052 * i + 0.02 * w), "lacq.k" if i < 5 else ["lq.#1d3d78", "lq.#a37a22"][w])
	for i in 14:
		_card(k, Vector3(MID + 0.004 * sin(i * 2.6), 0.7630 + 0.0011 * i, 7.02 + 0.004 * cos(i * 1.9)), "lacq.k")
	z.thing({"id": "cups.boots", "p": Vector3(MID, 0.95, 7.8), "kind": "look"})


static func _card(k: Cd, at: Vector3, key: String) -> void:
	k.push(Transform3D(Basis.IDENTITY, at))
	k.lathe(key, PackedVector2Array([v2(0.031, 0.0), v2(0.031, 0.0009), v2(0.0, 0.0010)]), 20)
	k.pop()


## the fire is the only thing here that is nobody's. Before the wall's middle, in the wall's own frame: to the right is west
static func _chimney(z: Node3D, k: Cd, r: Dictionary) -> void:
	const WIDE := 1.30
	# over the ledge the hood: it draws in as a tent does
	var hood := func(y: float) -> Vector2:
		var t := 1.0 - (y - 2.345) / (H - 2.345)
		return v2(0.40 + 0.74 * pow(t, 2.3), 0.36 + 0.30 * pow(t, 1.8))
	Sets.on(z, r, 2, func(_L: float) -> void:
		var mouth := Cd.moved(Cd.outline("trap", 1.16, 1.10, 1), v2(0, 0.30))
		for w in 2:
			var s := -way(w)
			var lime: String = BREAST[1 - w]      # (each side has painted the half the other has to look at)
			var hw := WIDE
			k.skin(lime, minf(0.0, s * hw), maxf(0.0, s * hw), 0.0, 2.30, [mouth], 0.74)
			k.quad(lime, Vector3(s * hw, 0, 0), Vector3(s * hw, 0, 0.74), Vector3(s * hw, 2.30, 0.74), Vector3(s * hw, 2.30, 0), Vector3(s, 0, 0))
			k.flat(lime, Cd.rect2(minf(0.0, s * hw), 0.0, maxf(0.0, s * hw), 0.74), 2.30, true)
			var face: Array = []
			var side: Array = []
			for j in 17:
				var y := lerpf(2.345, H, j / 16.0)
				var g: Vector2 = hood.call(y)
				var row := PackedVector3Array()
				for i in 7:
					row.append(Vector3(s * g.x * i / 6.0, y, g.y))
				face.append(row)
				side.append(PackedVector3Array([Vector3(s * g.x, y, g.y), Vector3(s * g.x, y, g.y * 0.5), Vector3(s * g.x, y, 0.0)]))
			k.sheet(lime, face, false, s)
			k.sheet(lime, side, false, s)
			# a ledge of slate over the mouth, half his and half the other's in what stands on it
			k.bx(DARK[1 - w], minf(0.0, s * 1.36), 2.30, 0.0, maxf(0.0, s * 1.36), 2.345, 0.80, 0.008, "n")
			if w == 0:      # (the dressers' irons, and the carriers' ointment)
				for i in 3:
					k.put(_iron(k, i), Transform3D(Basis(Vector3.UP, 0.5 + 0.35 * i), Vector3(s * (0.55 + 0.25 * i), 2.345, 0.715 - 0.02 * i)))
			else:
				for i in 4:
					k.put(_ointment(k, i % 3), Transform3D(Basis(Vector3.UP, 1.3 * i), Vector3(s * (0.44 + 0.165 * i + 0.02 * sin(i * 3.0)), 2.345, 0.715 + 0.012 * sin(i * 5.0))))
		k.bx("brass", -0.014, 1.40, 0.74, 0.014, 2.30, 0.748, 0.0, "n")
		var line := PackedVector3Array()
		var out := PackedVector3Array()
		for j in 17:
			var y := lerpf(2.345, H, j / 16.0)
			var g: Vector2 = hood.call(y)
			line.append(Vector3(0.0, y, g.y + 0.002))
			out.append(Vector3(0.0, 0.16, 1.0).normalized())
		k.strap("brass", line, out, 0.028, 0.006)
		var m := v2(0, 0.85)
		for i in mouth.size() - 1:
			var a := mouth[i]
			var b := mouth[i + 1]
			if absf(a.y - 0.30) < 0.01 and absf(b.y - 0.30) < 0.01:
				continue
			var n := (m - (a + b) * 0.5)
			var d := (b - a).orthogonal().normalized()
			if d.dot(n) < 0.0:
				d = -d
			k.quad("burnt", Vector3(a.x, a.y, 0.74), Vector3(b.x, b.y, 0.74), Vector3(b.x, b.y, 0.10), Vector3(a.x, a.y, 0.10), Vector3(d.x, d.y, 0))
		k.quad("burnt", Vector3(-0.62, 0.30, 0.10), Vector3(0.62, 0.30, 0.10), Vector3(0.62, 1.42, 0.10), Vector3(-0.62, 1.42, 0.10), Vector3(0, 0, 1))
		k.flat("ash", Cd.rect2(-0.62, 0.08, 0.62, 0.74), 0.30, true)
		k.bx("cu.#59534a", -1.44, 0.0, 0.74, 1.44, 0.055, 1.42, 0.010, "b")
		k.sol_box(-1.30, 0.0, 0.0, 1.30, 2.30, 0.74)
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.30, 0.42)))
		for i in 5:
			var a := i * 1.256 + 0.3
			k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.BACK, 0.20 + 0.05 * sin(i * 2.0)), Vector3(cos(a) * 0.05, 0.06 + 0.014 * i, -sin(a) * 0.03)))
			k.tube("burnt" if i % 2 == 0 else "bark.o", PackedVector3Array([Vector3(-0.26, 0, 0), Vector3(0.0, 0.006, 0.01), Vector3(0.26, 0, 0)]), [0.042, 0.045, 0.038], 9, true)
			k.pop()
		k.pop()
		var rng := _dice(63)
		for i in 38:      # (what has burnt down: half of it still glows)
			var a := rng.randf() * TAU
			var d := 0.34 * sqrt(rng.randf())
			k.ball("g.coal" if i % 5 < 2 else ("burnt" if i % 5 < 4 else "ash"), Vector3(cos(a) * d * 1.25, 0.312 + 0.045 * (1.0 - d / 0.34) * rng.randf(), 0.42 + sin(a) * d * 0.62), rng.randf_range(0.018, 0.036), 7, 0.72)
		for q: Array in [[0.70, 0.74, 0.0, 0.41], [0.52, 0.55, -0.19, 0.47], [0.46, 0.60, 0.20, 0.45], [0.34, 0.36, 0.06, 0.53]]:
			k.put(Kitchen.flames(k, q[0], q[1]), Transform3D(Basis.IDENTITY, Vector3(q[2], 0.33, q[3])))
		z.omni(k.xf * Vector3(0, 0.78, 0.62), Color(1.0, 0.56, 0.24), 2.0, 8.0, {"role": "eve", "by": 0.45, "flick": 0.4, "gi": 1.5, "fog": 0.5, "shadow": true, "cube": true, "size": 0.10, "spec": 0.3})
		k.put(Parts.soot(k, false, 0.80), Transform3D(Basis.IDENTITY, Vector3(0, 1.46, 0.744)))
		# their stockings, on a cord from hook to hook: blue on this side of the middle, yellow on that; and one that has been hung up wrong
		k.tube("rope", PackedVector3Array([Vector3(-1.22, 2.24, 0.80), Vector3(-0.6, 2.214, 0.80), Vector3(0, 2.206, 0.80), Vector3(0.6, 2.214, 0.80), Vector3(1.22, 2.24, 0.80)]), 0.0042, 5)
		for e: float in [-1.22, 1.22]:
			k.tube("iron", PackedVector3Array([Vector3(e, 2.24, 0.73), Vector3(e, 2.235, 0.79), Vector3(e, 2.26, 0.81)]), 0.006, 5)
		for i in 15:
			var x := -1.11 + 0.1586 * i + 0.022 * sin(i * 2.7)
			if absf(x) < 0.05:
				continue
			var blue := (x > 0.0) != (i == 3)
			var at := Vector3(x, 2.214 + 0.018 * pow(x / 1.2, 2.0), 0.80)
			var key: String = [["kn.#2b4672", "kn.#3a5a8c", "kn.#23395e"], ["kn.#a9853c", "kn.#b8954c", "kn.#94722c"]][0 if blue else 1][i % 3]
			k.put(Craft.sock(k, key, 0.31), Transform3D(Basis(Vector3.UP, 0.42 * sin(i * 1.9) + (PI if i % 4 == 2 else 0.0)) * Basis(Vector3.BACK, 0.05 * sin(i * 3.1)), at + Vector3(0, -0.012, -0.012 if i % 4 != 2 else 0.012)))
			for e: float in [-0.030, 0.034]:      # (two pegs to each)
				k.bx("oak", at.x + e - 0.005, at.y - 0.040, at.z - 0.009, at.x + e + 0.005, at.y + 0.022, at.z + 0.012, 0.002)
		for w in 2:      # (the windows' bars)
			var c := -way(w) * 3.6
			for x: float in [-0.21, 0.21]:
				k.bx(DARK[w], c + x - 0.013, 1.48, -0.395, c + x + 0.013, 3.22, -0.355, 0.003, "ntb")
			for y: float in [1.92, 2.34, 2.76]:
				k.bx(DARK[w], c - 0.66, y - 0.012, -0.392, c + 0.66, y + 0.012, -0.360, 0.003, "new")
		# and between the chimney and the window what they put on in the morning
		for q: Array in [[1.76, 0], [2.30, 0], [-1.76, 1], [-2.30, 1], [-4.76, 1], [-5.30, 1]]:
			k.lathe_z("wal", Vector3(q[0], 1.985, 0.0), 0.013, 0.085, 10)
			var v := int(absf(float(q[0])) * 10.0) % 3
			k.put(Craft.robe(k, str([["wo.#2c3a54", "wo.#36486a", "wo.#242f46"], ["wo.#80643a", "wo.#8d7246", "wo.#6e552f"]][q[1]][v]), str(["wo.#7e6a4a", "wo.#3c4c6a"][q[1]]), 1.08 + 0.05 * v), Transform3D(Basis(Vector3.UP, 0.10 * sin(float(q[0]) * 7.0)), Vector3(q[0], 1.945, 0.085)))
	)
	z.thing({"id": "cups.stockings", "p": Vector3(MID, 1.95, Z1 - 0.82), "kind": "look", "reach": 3.0})


## a flat iron: how 0-2
static func _iron(k: Cd, v: int) -> String:
	var nm := "flat_iron_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	var s: float = [1.0, 0.86, 1.12][v]
	var l := PackedVector2Array()
	for i in 13:      # (its sole, pointed before and round behind)
		var t := i / 12.0
		l.append(v2(lerpf(0.095, -0.060, t) * s, 0.040 * s * pow(sin(PI * 0.5 * minf(1.0, t * 1.35)), 0.8) * (1.0 if t < 0.9 else 0.86)))
	for i in range(12, -1, -1):
		l.append(v2(l[i].x, -l[i].y - 0.0004))
	p.prism("fe", l, 0.0, 0.030 * s, {"ch": 0.004})
	p.tube("fe", PackedVector3Array([Vector3(0.045 * s, 0.028, 0), Vector3(0.050 * s, 0.070 * s, 0), Vector3(0.030 * s, 0.092 * s, 0), Vector3(-0.030 * s, 0.092 * s, 0), Vector3(-0.048 * s, 0.070 * s, 0), Vector3(-0.045 * s, 0.028, 0)]), 0.0055, 8)
	p.tube("wal", PackedVector3Array([Vector3(0.030 * s, 0.092 * s, 0), Vector3(0.0, 0.094 * s, 0), Vector3(-0.030 * s, 0.092 * s, 0)]), [0.011, 0.014, 0.011], 10, true)
	return nm


## a little pot of soapstone, a rag tied over it
static func _ointment(k: Cd, v: int) -> String:
	var nm := "ointment_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	var r: float = [0.044, 0.050, 0.039][v]
	p.lathe("giv.g", PackedVector2Array([v2(0.0, 0.0), v2(r * 0.80, 0.0), v2(r, 0.012), v2(r * 1.04, 0.034), v2(r * 0.92, 0.056), v2(r * 0.84, 0.062)]), 20)
	var rows: Array = []
	for j in 7:
		var row := PackedVector3Array()
		for i in 25:
			var a := TAU * i / 24.0
			var q: Array = [[1.16, 0.036], [1.06, 0.050], [0.93, 0.058], [0.90, 0.066], [0.74, 0.072], [0.36, 0.075], [0.0, 0.076]][j]
			row.append(Vector3(cos(a), 0, sin(a)) * r * float(q[0]) * (1.0 + (0.10 * sin(a * 9.0 + v) if j < 2 else 0.0)) + Vector3(0, float(q[1]) + (0.005 * sin(a * 5.0 + v) if j == 0 else 0.0), 0))
		rows.append(row)
	p.sheet(["mu.#b5a98c", "mu.#9c5a48", "mu.#a99b74"][v], rows, true, -1.0, true)
	var tie := PackedVector3Array()
	for i in 17:
		tie.append(Vector3(cos(TAU * i / 16.0) * r * 0.95, 0.057, sin(TAU * i / 16.0) * r * 0.95))
	p.tube("rope", tie, 0.0022, 5)
	return nm


## a body of linen, let out round the middle eleven times: the wedges go from the oldest linen to the newest
static func _shape(k: Cd) -> void:
	var at := Vector3(MID - 1.95, 0.0, 13.2)
	# (how high; half as wide; how far to the front, to the back)
	var row := [[0.80, 0.172, 0.148, 0.160], [0.86, 0.196, 0.178, 0.184], [0.93, 0.214, 0.214, 0.190], [1.00, 0.228, 0.254, 0.182], [1.07, 0.238, 0.284, 0.170], [1.14, 0.243, 0.298, 0.158], [1.21, 0.240, 0.290, 0.150], [1.28, 0.231, 0.262, 0.150],
		[1.35, 0.222, 0.224, 0.156], [1.42, 0.219, 0.194, 0.164], [1.48, 0.224, 0.180, 0.168], [1.535, 0.222, 0.162, 0.160], [1.58, 0.206, 0.136, 0.142], [1.62, 0.172, 0.108, 0.118], [1.655, 0.122, 0.084, 0.096], [1.685, 0.080, 0.070, 0.078], [1.72, 0.065, 0.062, 0.067], [1.80, 0.060, 0.058, 0.062]]
	var on := func(a: float, y: float, out: float) -> Vector3:
		var j := 0
		while j < row.size() - 2 and float(row[j + 1][0]) < y:
			j += 1
		var t := clampf((y - float(row[j][0])) / (float(row[j + 1][0]) - float(row[j][0])), 0.0, 1.0)
		var w := lerpf(row[j][1], row[j + 1][1], t)
		var d := lerpf(row[j][2 if sin(a) > 0.0 else 3], row[j + 1][2 if sin(a) > 0.0 else 3], t)
		var c := cos(a)
		var s := sin(a)
		return Vector3(signf(c) * pow(absf(c), 0.88) * w, y, signf(s) * pow(absf(s), 0.92) * d) + Vector3(c, 0.0, s) * out
	k.push(Transform3D(Basis(Vector3.UP, PI - 0.30), at))
	k.lathe("oak.d", PackedVector2Array([v2(0.0, 0.070), v2(0.035, 0.070), v2(0.046, 0.10), v2(0.030, 0.14), v2(0.022, 0.20), v2(0.026, 0.40), v2(0.038, 0.50), v2(0.040, 0.53), v2(0.024, 0.56), v2(0.022, 0.62), v2(0.030, 0.70), v2(0.022, 0.84)]), 18)
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		var u := Vector3(cos(a), 0, sin(a))
		k.tube("oak.d", PackedVector3Array([u * 0.02 + Vector3(0, 0.125, 0), u * 0.12 + Vector3(0, 0.115, 0), u * 0.21 + Vector3(0, 0.060, 0), u * 0.29 + Vector3(0, 0.018, 0)]), [0.024, 0.022, 0.019, 0.017], 8, true)
	var rows: Array = []
	for q: Array in row:
		var line := PackedVector3Array()
		for c in 41:
			line.append(on.call(TAU * c / 40.0, float(q[0]), 0.0))
		rows.append(line)
	k.sheet("mu.#a89670", rows, true, -1.0)
	k.flat("void", Cd.ring(20, 0.15), 0.812, false)
	for s: float in [-1.0, 1.0]:      # where the arms would be
		k.tube("mu.#a89670", PackedVector3Array([Vector3(s * 0.150, 1.545, -0.005), Vector3(s * 0.205, 1.530, -0.004), Vector3(s * 0.248, 1.492, -0.002), Vector3(s * 0.262, 1.462, 0.0)]), [0.060, 0.074, 0.070, 0.062], 16, true)
	var linen := ["9c7f4c", "a68c5c", "b0986c", "b8a37b", "c0ad89", "c8b897", "cfc2a5", "d6ccb3", "dcd4c0", "e2dccc", "e8e4d8"]
	for i in 11:
		var a := lerpf(PI * 0.5 + 1.92, PI * 0.5 - 1.92, i / 10.0)
		var y0 := 0.862 + 0.012 * sin(i * 2.4)
		var y1 := 1.462 - 0.05 * absf(i - 5.0) / 5.0 + 0.016 * sin(i * 1.7)
		var lens: Array = []
		var edges := [PackedVector3Array(), PackedVector3Array()]
		for j in 15:
			var t := j / 14.0
			var g := 0.082 * pow(sin(PI * clampf(t, 0.0, 1.0)), 0.80) + 0.002
			var line := PackedVector3Array()
			for c in 5:
				line.append(on.call(a + g - 2.0 * g * c / 4.0, lerpf(y0, y1, t), 0.0032))
			lens.append(line)
			edges[0] = _with(edges[0], line[0])
			edges[1] = _with(edges[1], line[4])
		k.sheet("mu.#" + str(linen[i]), lens, false, 1.0)
		for e: PackedVector3Array in edges:
			k.tube("mu.#6f6148", e, 0.0013, 4)
	k.lathe("oak.d", PackedVector2Array([v2(0.063, 1.796), v2(0.066, 1.808), v2(0.052, 1.818), v2(0.018, 1.826), v2(0.016, 1.846), v2(0.026, 1.862), v2(0.020, 1.884), v2(0.0, 1.890)]), 16)
	for i in 19:      # pins
		var a := PI * 0.5 + 1.75 - 0.384 * float(i % 10) + 0.09
		var p: Vector3 = on.call(a, 1.02 + 0.043 * float((i * 7) % 11), 0.004)
		k.ball("steel", p, 0.0030, 5)
	# a tape about its neck
	k.strap("strapl", PackedVector3Array([on.call(1.16, 1.08, 0.007), on.call(1.14, 1.24, 0.007), on.call(1.10, 1.42, 0.007), on.call(0.98, 1.56, 0.008), Vector3(0.088, 1.678, 0.030), Vector3(0.0, 1.722, -0.078), Vector3(-0.088, 1.678, 0.030), on.call(PI - 0.98, 1.56, 0.008), on.call(PI - 1.10, 1.45, 0.007), on.call(PI - 1.13, 1.34, 0.007)]),
		PackedVector3Array([Vector3(0.3, 0, 1).normalized(), Vector3(0.3, 0, 1).normalized(), Vector3(0.3, 0.1, 1).normalized(), Vector3(0.5, 0.6, 0.6).normalized(), Vector3(0.6, 0.8, 0.0).normalized(), Vector3(0, 0.6, -0.8), Vector3(-0.6, 0.8, 0.0).normalized(), Vector3(-0.5, 0.6, 0.6).normalized(), Vector3(-0.3, 0.1, 1).normalized(), Vector3(-0.3, 0, 1).normalized()]), 0.018, 0.0016)
	k.pop()
	k.sol_cyl(at, 0.26, 1.8)


static func _with(a: PackedVector3Array, p: Vector3) -> PackedVector3Array:
	a.append(p)
	return a


## a chair between two poles, and in it as much sand as he is heavy
static func _weight(k: Cd) -> void:
	var at := Vector3(MID + 1.95, 0.0, 13.2)
	k.push(Transform3D(Basis(Vector3.UP, PI + 0.06), at))
	for s: float in [-1.0, 1.0]:
		k.tube("oak.d", PackedVector3Array([Vector3(s * 0.375, 0.47, -2.05), Vector3(s * 0.375, 0.455, 0.0), Vector3(s * 0.375, 0.47, 2.05)]), 0.027, 10, true)
		for e: float in [-1.0, 1.0]:
			k.tube("strapl", PackedVector3Array([Vector3(s * 0.375, 0.468, e * 1.64), Vector3(s * 0.375, 0.470, e * 2.0)]), 0.032, 10, true)
			k.bx("oak.d", s * 0.32 - 0.026, 0.0, e * 0.27 - 0.026, s * 0.32 + 0.026, 0.43 if e > 0.0 else 1.12, e * 0.27 + 0.026, 0.004, "b")
			k.tube("rope", PackedVector3Array([Vector3(s * 0.345, 0.44, e * 0.27 - 0.035), Vector3(s * 0.410, 0.455, e * 0.27 - 0.01), Vector3(s * 0.405, 0.475, e * 0.27 + 0.02), Vector3(s * 0.345, 0.47, e * 0.27 + 0.035)]), 0.008, 5)
	k.bx("oak.d", -0.35, 0.43, -0.30, 0.35, 0.465, 0.31, 0.006)
	for j in 3:
		k.bx("oak.d", -0.30, 0.66 + 0.17 * j, -0.285, 0.30, 0.74 + 0.17 * j, -0.262, 0.004)
	k.put(_sand(k), Transform3D(Basis(Vector3.UP, 0.2), Vector3(0.0, 0.462, -0.03)))
	var tie := PackedVector3Array()      # (so that it does not lean out)
	for i in 17:
		var a := TAU * i / 16.0
		tie.append(Vector3(cos(a) * 0.300, 0.86 + 0.02 * sin(a * 2.0), -0.06 + sin(a) * 0.262))
	k.tube("rope", tie, 0.010, 6)
	for i in 5:      # what has been added since
		var q: Array = [[-0.21, 0.462, 0.235, 0.4], [0.04, 0.462, 0.262, 2.0], [0.24, 0.462, 0.225, 1.1], [-0.09, 0.585, 0.245, 2.7], [0.15, 0.590, 0.240, 0.2]][i]
		k.put(_bag(k, i % 3), Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], q[1], q[2])))
	k.sol_box(-0.42, 0.0, -0.32, 0.42, 1.2, 0.36)
	k.sol_box(-0.42, 0.0, -2.06, 0.42, 0.50, -0.32)
	k.sol_box(-0.42, 0.0, 0.36, 0.42, 0.50, 2.06)
	k.pop()


## a sack that has been sitting for years: it has spread, and leans on the back
static func _sand(k: Cd) -> String:
	var nm := "sand_of_him"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var rows: Array = []
	for j in 25:
		var t := j / 24.0
		var r := lerpf(0.284 - 0.052 * t + 0.030 * sin(PI * clampf(t * 1.6, 0.0, 1.0)), 0.040 + 0.040 * smoothstep(0.90, 1.0, t), smoothstep(0.50, 0.89, t))
		r *= lerpf(0.80, 1.0, smoothstep(0.0, 0.10, t))
		var line := PackedVector3Array()
		for c in 49:
			var a := TAU * c / 48.0
			var fold := smoothstep(0.46, 0.86, t) * (0.10 * sin(a * 9.0) + 0.05 * sin(a * 5.0 + 1.0)) + 0.012 * sin(a * 3.0 + t * 9.0) + 0.010 * sin(t * 34.0 + 2.0 * sin(a * 2.0)) * smoothstep(0.42, 0.10, t)
			line.append(Vector3(cos(a) * r * 1.05 * (1.0 + fold), 0.66 * t, sin(a) * r * 0.94 * (1.0 + fold) - 0.035 * smoothstep(0.2, 1.0, t)))
		rows.append(line)
	p.sheet("mu.#8b7d60", rows, true, -1.0, true)
	var neck := PackedVector3Array()
	for c in 13:
		neck.append(Vector3(cos(TAU * c / 12.0) * 0.049, 0.590 + 0.004 * sin(c * 2.0), sin(TAU * c / 12.0) * 0.046 - 0.033))
	p.tube("rope", neck, 0.010, 6)
	p.tube("rope", PackedVector3Array([Vector3(0.045, 0.592, 0.0), Vector3(0.10, 0.560, 0.055), Vector3(0.13, 0.50, 0.12), Vector3(0.135, 0.44, 0.165)]), 0.0075, 5, true)
	return nm


static func _bag(k: Cd, v: int) -> String:
	var nm := "sandbag_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var rows: Array = []
	for j in 11:
		var t := j / 10.0
		var r := lerpf(0.088 * pow(sin(PI * clampf(t * 1.12 + 0.10, 0.0, 1.0)), 0.55), 0.024 + 0.022 * smoothstep(0.90, 1.0, t), smoothstep(0.72, 0.90, t))
		var row := PackedVector3Array()
		for i in 13:
			var a := TAU * i / 12.0
			row.append(Vector3(cos(a) * r * (1.06 + 0.05 * sin(a * 3.0 + v)), 0.165 * t, sin(a) * r * (0.90 + 0.05 * sin(a * 2.0 + v))))
		rows.append(row)
	p.sheet(["mu.#a3946f", "mu.#867a5e", "mu.#b3a88c"][v], rows, true, -1.0, true)
	p.tube("wo.#5a2420", PackedVector3Array([Vector3(0.028, 0.142, 0), Vector3(0, 0.143, 0.027), Vector3(-0.028, 0.142, 0), Vector3(0, 0.141, -0.027), Vector3(0.028, 0.142, 0)]), 0.004, 5)
	return nm


static func _rest(z: Node3D, k: Cd, r: Dictionary) -> void:
	Rooms.furnish(z, r, [["xanadu_common_chest", 5.6, -8.55, 0.0]], {})
	for j in 7:
		k.put(Sets.boots(k, "le." + ["#4a1d16", "#17120f", "#3a2a1a", "#2b1713", "#201d1e", "#5b3f27", "#33241a"][j]), Transform3D(Basis(Vector3.UP, 0.2 * sin(j * 2.0)), Rooms.p3(r, 1.6 + 0.42 * j, 0.0, -8.95)))
	Sets.on(z, r, 1, func(_L: float) -> void:
		k.bx(DARK[1], -8.3, 2.6, 0.0, -3.7, 2.78, 0.05, 0.004, "n")
		for j in 9:
			var x := -8.05 + 0.51 * j
			k.bx("pt." + str(["go", "sf", "gr", "tq", "bl", "vi", "wh", "cr", "ma"][j]), x - 0.10, 2.62, 0.045, x + 0.10, 2.76, 0.056, 0.0, "n")
			k.tube("iron", PackedVector3Array([Vector3(x, 2.78, 0.03), Vector3(x, 2.92, 0.05), Vector3(x + 0.02, 2.98, 0.12), Vector3(x + 0.03, 2.92, 0.17)]), 0.006, 5)
			k.lathe_at("brass", v2(x + 0.03, 0.17), PackedVector2Array([v2(0.0, 2.92), v2(0.025, 2.91), v2(0.04, 2.85), v2(0.055, 2.82), v2(0.0, 2.825)]), 14)
		# the straps they carry him by, one to a man
		for j in 4:
			var x := -7.55 + 1.02 * j
			k.lathe_z("iron", Vector3(x, 1.92, 0.0), 0.011, 0.10, 8)
			var pts := PackedVector3Array()
			var nn := PackedVector3Array()
			for i in 25:
				var a := TAU * i / 24.0 + PI * 0.5
				pts.append(Vector3(x + cos(a) * (0.085 + 0.018 * sin(j * 2.0)), 1.93 - 0.47 + sin(a) * (0.47 if sin(a) > 0.0 else 0.40 + 0.03 * sin(j * 3.0)), 0.055 + 0.012 * sin(a * 2.0 + j)))
				nn.append(Vector3(cos(a), sin(a) * 0.4, 0.25).normalized())
			k.strap("strapl", pts, nn, 0.072, 0.006)
			k.tube("felt.b", PackedVector3Array([pts[10], pts[12], pts[14]]), [0.030, 0.040, 0.030], 8, true)
	)
	Sets.on(z, r, 3, func(_L: float) -> void:      # and theirs: a glass as tall as he is, and the brushes
		var x := -0.95
		k.bx(DARK[0], x - 0.42, 0.45, 0.0, x + 0.42, 2.35, 0.045, 0.006, "n")
		k.quad("obs.m", Vector3(x - 0.36, 0.52, 0.047), Vector3(x + 0.36, 0.52, 0.047), Vector3(x + 0.36, 2.28, 0.047), Vector3(x - 0.36, 2.28, 0.047), Vector3(0, 0, 1))
		for j in 5:
			var u := x + 0.72 + 0.20 * j
			k.lathe_z("brass", Vector3(u, 1.72, 0.0), 0.006, 0.05, 8)
			k.push(Transform3D(Basis(Vector3.BACK, 0.06 * sin(j * 2.2)), Vector3(u, 1.70, 0.030)))
			k.bx("wal", -0.013, -0.30, -0.008, 0.013, 0.01, 0.010, 0.004)
			k.bx("wal", -0.030, -0.46, -0.010, 0.030, -0.28, 0.012, 0.008)
			k.bx("hair.br", -0.026, -0.455, 0.012, 0.026, -0.285, 0.036, 0.0, "n")
			k.pop()
	)
	# a lantern of two minds over the table
	var y := 2.56
	k.put(_lantern(k), Transform3D(Basis.IDENTITY, Vector3(MID, H - 0.28, 8.2)))
	for w in 2:
		z.spot(Vector3(MID + way(w) * 0.05, y, 8.2), Vector3(MID + way(w) * 3.0, y - 0.9, 8.2), LAMPS[w], 3.4, 12.0, 84.0, {"role": "eve", "by": 0.0, "edge": 0.5, "gi": 1.6, "fog": 0.8, "spec": 0.3, "flick": 0.2})
	z.omni(Vector3(MID, y + 0.15, 8.2), Color(0.96, 0.90, 0.82), 0.55, 12.0, {"role": "eve", "by": 0.0, "nogi": true, "spec": 0.0, "fog": 0.0})
	z.thing({"id": "cups.bells", "p": Vector3(X1 - 0.2, 2.0, 5.8), "kind": "look"})
	z.thing({"id": "cups.shape", "p": Vector3(MID - 1.95, 1.3, 13.2), "kind": "look"})
	z.thing({"id": "cups.weight", "p": Vector3(MID + 1.95, 0.9, 13.2), "kind": "look"})


## four panes on their corner, two blue and two yellow, 2.16 under what it hangs from
static func _lantern(k: Cd) -> String:
	var nm := "lantern_of_two"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	var y0 := -2.36
	var y1 := -1.96
	for i in 4:
		var a := PI * 0.5 * i
		var b := a + PI * 0.5
		var e0 := Vector3(cos(a), 0, sin(a))      # (its corners lie on the line and across it)
		var e1 := Vector3(cos(b), 0, sin(b))
		var out := (e0 + e1).normalized()
		p.quad("hl.y" if out.x > 0.0 else "hl.b", e0 * 0.13 + Vector3(0, y0, 0), e1 * 0.13 + Vector3(0, y0, 0), e1 * 0.17 + Vector3(0, y1, 0), e0 * 0.17 + Vector3(0, y1, 0), out)
		p.tube("iron", PackedVector3Array([e0 * 0.132 + Vector3(0, y0 - 0.02, 0), e0 * 0.173 + Vector3(0, y1 + 0.01, 0)]), 0.0085, 6, true)
		for q: Array in [[0.132, y0], [0.173, y1], [0.153, (y0 + y1) * 0.5]]:
			p.tube("iron", PackedVector3Array([e0 * float(q[0]) + Vector3(0, q[1], 0), e1 * float(q[0]) + Vector3(0, q[1], 0)]), 0.0065 if float(q[0]) != 0.153 else 0.004, 5)
		p.quad("iron", e0 * 0.18 + Vector3(0, y1 + 0.005, 0), e1 * 0.18 + Vector3(0, y1 + 0.005, 0), e1 * 0.05 + Vector3(0, y1 + 0.10, 0), e0 * 0.05 + Vector3(0, y1 + 0.10, 0), (out + Vector3.UP).normalized())
	p.lathe("iron", PackedVector2Array([v2(0.0, y0 - 0.022), v2(0.105, y0 - 0.022), v2(0.105, y0 - 0.006), v2(0.0, y0 - 0.004)]), 4)
	p.lathe("iron", PackedVector2Array([v2(0.052, y1 + 0.095), v2(0.052, y1 + 0.135), v2(0.066, y1 + 0.14), v2(0.026, y1 + 0.175), v2(0.0, y1 + 0.18)]), 14)
	p.tube("iron", PackedVector3Array([Vector3(0, y1 + 0.18, 0), Vector3.ZERO]), 0.005, 5)
	return nm
