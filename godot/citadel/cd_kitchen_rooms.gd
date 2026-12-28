extends RefCounted
## THE KITCHENS, what lies behind the great one (cd_z_kitchen.gd; the zone's own axes).
##   the confectioner's   THE PALACE IN SUGAR, a fifty-fifth of its size, room by room and without its roofs: it is made from the plan itself (cd_plan.gd), so
##                        one can find one's way in it. A lamp burns under the table. All round stand a hundred cones of sugar in blue paper, in the dark
##   the scullery         A CITY OF PLATES: they come down dirty from upstairs and stand here clean in towers, and the light off the Chasm comes in level between
##                        them. Nobody who works in here has ever seen a plate with anything on it
##   the larders          FORTY JARS as high as a man, in rows, up to their waists in sand, with one lamp at the end; and the bench of whoever eats first

const Plan := preload("res://citadel/cd_plan.gd")
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const House := preload("res://citadel/cd_house.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Old := preload("res://citadel/cd_old.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Way := preload("res://citadel/cd_z_way.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")

const COOL := Color(0.86, 0.92, 1.0)
const EVE := {"role": {"role": "eve", "by": 0.0}}
const PLATE := "dish"


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_sweet(z)
	_wash(z)
	_larder(z)


# ------------------------------------------------------------------ the confectioner's
const MID := Vector2(-11.0, 12.6)
const VIOLET := "lw.#5d5169"      # (what they use for the violets. Beside white, sugar is not white)
const SCALE := 1.0 / 55.0
const BOARD := 0.94
const SHOWN := ["talar", "decree", "waiting", "feast", "spine", "wheel", "sultan", "divan", "cups", "upper", "tower"]


static func _sweet(z: Node3D) -> void:
	var k: Cd = z.k
	Old.room(z, "kitchen.sweet", {"xs": [-19.0, -13.6667, -8.3333, -3.0], "zs": [6.2, 10.4667, 14.7333, 19.0], "y": 2.9, "rise": Vector2(1.45, 1.35), "wall": {"old": 2.0, "lime": VIOLET, "e": 0.55, "reach": 5.0, "seed": 303}, "vault": {"n": 10, "key": VIOLET},
		"more": {0: [Old.lamp(-6.4).merged({"x": -6.4})], 2: [Old.lamp(6.0).merged({"x": 6.0})]}})
	z.bounce(Vector3(-11.0, 2.9, 12.6), Vector3(16.6, 6.4, 13.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(-11.0, 2.8, 12.6), Vector3(16.0, 6.2, 12.8), {"box": true, "interior": true, "off": Vector3(2.4, -0.8, 2.0), "ambc": Color(0.74, 0.66, 0.58), "ambe": 0.06})
	# its table: a slab with a hole in it and a lamp under the hole, behind paper
	k.push(Transform3D(Basis.IDENTITY, Vector3(MID.x, 0, MID.y)))
	k.bx("slab", -1.72, BOARD - 0.07, -1.36, 1.72, BOARD, 1.36, 0.014)
	for x: float in [-1.45, 1.45]:
		for w: float in [-1.12, 1.12]:
			k.prism("old.d", Cd.rect2(x - 0.16, w - 0.16, x + 0.16, w + 0.16), 0.0, BOARD - 0.068, {"ch": 0.02})
	k.sol_box(-1.72, 0.0, -1.36, 1.72, BOARD, 1.36)
	k.bx("old.d", -0.80, 0.0, -0.62, 0.80, 0.16, 0.62, 0.015, "b")      # (fifteen lamps on a stone)
	for j in 15:
		k.put(Old.flame(k), Transform3D(Basis(Vector3.UP, j * 1.9), Vector3(-0.60 + 0.30 * (j % 5), 0.162, -0.38 + 0.38 * int(j / 5))))
	k.pop()
	z.omni(Vector3(MID.x, 0.45, MID.y), Color(1.0, 0.74, 0.46), 1.1, 6.0, {"nogi": false, "spec": 0.2, "fog": 0.6})
	_palace(z, k)
	for q: Array in [[0.0, 0.0, 1.0], [-0.9, 0.0, 0.7], [0.9, 0.0, 0.7]]:      # (what it gives to the room)
		z.omni(Vector3(MID.x + float(q[0]), BOARD + 0.85, MID.y), Color(1.0, 0.80, 0.56), 0.85 * float(q[2]), 9.0, {"nogi": q[0] != 0.0, "spec": 0.15, "fog": 0.5, "size": 0.4, "shadow": q[0] == 0.0})
	z.thing({"id": "kitchen.sugar", "p": Vector3(MID.x, 1.2, MID.y), "kind": "look", "reach": 4.0})
	z.thing({"id": "kitchen.sugar.room", "p": Vector3(MID.x + 0.62, 1.15, MID.y + 0.44), "kind": "look", "reach": 2.2})
	# the cones: a hundred, on three steps along two walls
	var cone := k.piece("sugarcone", 40.0)
	cone.lathe("loaf", PackedVector2Array([v2(0.0865, 0.180), v2(0.069, 0.285), v2(0.050, 0.375), v2(0.036, 0.412), v2(0.018, 0.428), v2(0.0, 0.432)]), 16)
	cone.lathe("pp.#1a2338", PackedVector2Array([v2(0.0, 0.002), v2(0.108, 0.002), v2(0.112, 0.014), v2(0.095, 0.172), v2(0.0885, 0.236), v2(0.0815, 0.236)]), 16)
	for e: Array in [[v2(-18.98, 6.22), 0.0, 12.76, 1], [v2(-3.02, 18.98), PI, 12.76, 1]]:
		k.push(Transform3D(Basis(Vector3.UP, float(e[1]) + PI * 0.5), Vector3((e[0] as Vector2).x, 0, (e[0] as Vector2).y)))      # (x along the wall, +z into the room)
		var L: float = e[2]
		for i in 3:
			var y := 0.42 * (i + 1)
			var d := 0.96 - 0.32 * i
			k.bx("wal.o", -L, 0.0 if i == 0 else y - 0.42, 0.0, 0.0, y, d, 0.006, "bn")
			var n := 51
			for j in n:
				var x := -L * (j + 0.5) / n
				if (j * 3 + i * 5 + int(e[1])) % 41 == 17:      # (one is being used)
					continue
				k.put("sugarcone", Transform3D(Basis(Vector3.UP, j * 1.7), Vector3(x + 0.012 * sin(j * 5.0 + i), y + 0.001, d - 0.17)))
		k.sol_box(-L, 0.0, 0.0, 0.0, 0.42, 0.96)
		k.sol_box(-L, 0.0, 0.0, 0.0, 1.26, 0.40)
		k.pop()
	z.thing({"id": "kitchen.cones", "p": Vector3(-18.3, 1.3, 12.6), "kind": "look", "reach": 3.0})
	_pulled(z, k)


## the palace itself: every room of the plan as it stands, its walls a finger thick, no roofs. The towers have theirs
static func _palace(z: Node3D, k: Cd) -> void:
	var s := SCALE
	var fr := Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)).scaled(Vector3.ONE * s), Vector3(MID.x, BOARD + 0.002, MID.y)) * Transform3D(Basis.IDENTITY, Vector3(0, 0.9, -170.0))      # (its south is to the east)
	# the terrace it stands on
	k.push(fr)
	_slab(k, Cd.rect2(-63.0, 97.0, 63.0, 231.0), -0.9, 4.2)
	_slab(k, Cd.rect2(-9.0, 231.0, 9.0, 247.0), -0.9, 1.2)
	k.pop()
	var by := {}
	for r: Dictionary in Plan.rooms():
		by[r["id"]] = r
		if not str(r["zone"]) in SHOWN:
			continue
		var P: PackedVector2Array = r["poly"]
		var y0: float = maxf(float(r["y"]), 4.2) if str(r["zone"]) != "tower" else float({"tower.organ": 8.6, "tower.basin": 17.6}.get(r["id"], r["y"]))
		var y1: float = float(r["y"]) + minf(float(r["h"]), 13.0)
		k.push(fr)
		_shell(k, P, y0, y1, 0.42)
		k.pop()
	# two caps, for the look of the thing: over the wheel's hub, over the tower
	k.push(fr)
	k.dome(["sugar"], Vector3(0, 0, 193.0), Cd.moved(Cd.dome_prof("persian", 6.4, 7.0, 8), v2(0, 26.0)), 24, {})
	k.lathe_at("sugar", v2(0, 193.0), PackedVector2Array([v2(6.4, 17.0), v2(6.4, 26.0)]), 24)
	k.dome(["sugar"], Vector3(0, 0, 238.0), Cd.moved(Cd.dome_prof("persian", 8.0, 7.0, 8), v2(0, 27.4)), 24, {})
	# and the room that the palace has not: round, between the Divan and the Wheel, no door in it, and no light
	var c := v2(-24.3, 203.0)
	k.lathe_at("loaf", c, PackedVector2Array([v2(3.1, 4.2), v2(3.1, 9.2), v2(2.2, 10.9), v2(0.0, 11.9)]), 18)
	k.pop()


static func _slab(k: Cd, p: PackedVector2Array, y0: float, y1: float) -> void:
	var c := (p[0] + p[2]) * 0.5
	for j in p.size():
		var a := p[j]
		var b := p[(j + 1) % p.size()]
		var n := v2((a + b).x * 0.5 - c.x, (a + b).y * 0.5 - c.y).normalized()
		n = v2(signf(n.x) if absf(b.x - a.x) < 0.01 else 0.0, signf(n.y) if absf(b.x - a.x) >= 0.01 else 0.0)
		k.quad("sugar", Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), Vector3(n.x, 0, n.y))
	k.flat("sugar", p, y1)


## a room as four walls (or eight, or forty-eight) t thick, open above
static func _shell(k: Cd, P: PackedVector2Array, y0: float, y1: float, t: float) -> void:
	var p := P.duplicate()
	if Cd.area2(p) < 0.0:
		p.reverse()
	var o := Cd.inset(p, -t)
	if o.size() != p.size():
		return
	var n := p.size()
	for j in n:
		var a := p[j]
		var b := p[(j + 1) % n]
		var a1 := o[j]
		var b1 := o[(j + 1) % n]
		var d := (b - a).normalized()
		var out := v2(d.y, -d.x)      # (with x to the right and z towards one, counter-clockwise by the sum: outward)
		if out.dot(a1 - a) < 0.0:
			out = -out
		k.quad("sugar", Vector3(a1.x, y0, a1.y), Vector3(b1.x, y0, b1.y), Vector3(b1.x, y1, b1.y), Vector3(a1.x, y1, a1.y), Vector3(out.x, 0, out.y))
		k.quad("sugar", Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), Vector3(-out.x, 0, -out.y))
		k.quad("sugar", Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3(b1.x, y1, b1.y), Vector3(a1.x, y1, a1.y), Vector3.UP)


## on a slab by the north wall: sugar that has been pulled until it is silk, hung over a hook; violets under a skin of it; pans
static func _pulled(z: Node3D, k: Cd) -> void:
	for q: Array in [[-14.6, 18.2, 0.0], [-6.2, 7.0, 1.0]]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(q[0], 0, q[1])))
		k.bx("slab", -1.5, 0.84, -0.48, 1.5, 0.92, 0.48, 0.012)
		for x: float in [-1.2, 1.2]:
			k.bx("old.d", x - 0.14, 0.0, -0.36, x + 0.14, 0.842, 0.36, 0.02, "tb")
		k.sol_box(-1.5, 0, -0.48, 1.5, 0.92, 0.48)
		if q[2] == 0.0:
			for j in 5:
				var r := 0.10 + 0.024 * j
				k.push(Transform3D(Basis.IDENTITY, Vector3(-1.2 + 0.46 * j + 0.02 * j * j, 0.92, 0.10)))
				k.lathe("copp.k", PackedVector2Array([v2(0.0, 0.0), v2(r * 0.7, 0.004), v2(r, 0.05 + 0.2 * r), v2(r * 1.04, 0.09 + 0.3 * r), v2(r * 0.98, 0.09 + 0.3 * r), v2(r * 0.94, 0.05 + 0.2 * r), v2(0.0, 0.012)]), 22)
				k.tube("copp.k", PackedVector3Array([Vector3(0, 0.08 + 0.3 * r, r), Vector3(0, 0.12 + 0.3 * r, r + 0.24)]), 0.010, 7, true)
				k.pop()
		else:
			for j in 48:      # (violets)
				k.lathe_at("lq.#1a1230", v2(-1.1 + 0.115 * (j % 12), -0.20 + 0.13 * int(j / 12)), PackedVector2Array([v2(0.026, 0.921), v2(0.020, 0.935), v2(0.0, 0.942)]), 7)
			k.push(Transform3D(Basis.IDENTITY, Vector3(0.95, 0.92, 0.05)))
			k.lathe("glass", PackedVector2Array([v2(0.13, 0.0), v2(0.13, 0.22), v2(0.09, 0.30), v2(0.0, 0.33)]), 20)
			k.ball("lq.#1a1230", Vector3(0, 0.05, 0), 0.055, 10, 0.8)
			k.pop()
		k.pop()
	# the hook on the wall, and what hangs from it: two hundred threads
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-14.6, 0, 18.92)))
	k.tube("iron", Cd.bend(PackedVector3Array([Vector3(0, 2.06, 0.02), Vector3(0, 2.06, 0.20), Vector3(0, 2.14, 0.22)]), 0.04, 4), 0.012, 7)
	var rng := RandomNumberGenerator.new()
	rng.seed = 200
	for j in 200:
		var a := rng.randf_range(-1.0, 1.0)
		var d := rng.randf_range(-1.0, 1.0)
		var L := rng.randf_range(0.62, 0.78)
		k.tube("gz.#e6dcc4", PackedVector3Array([Vector3(a * 0.02, 2.075, 0.12 + d * 0.03), Vector3(a * 0.050, 1.90, 0.12 + d * 0.05), Vector3(a * 0.060, 2.05 - L * 0.7, 0.12 + d * 0.05), Vector3(a * 0.035, 2.05 - L, 0.12 + d * 0.03)]), 0.0022, 4)
	k.pop()
	z.thing({"id": "kitchen.pulled", "p": Vector3(-14.6, 1.6, 18.7), "kind": "look"})
	z.thing({"id": "kitchen.violets", "p": Vector3(-6.4, 0.98, 7.0), "kind": "take"})
	z.thing({"id": "kitchen.box", "p": Vector3(-5.25, 1.1, 7.05), "kind": "look"})


# ------------------------------------------------------------------ the scullery
static func _wash(z: Node3D) -> void:
	var k: Cd = z.k
	var WALLS := {"old": 0.88, "keys": ["kit.w"], "lime": "shards", "e": 0.8, "reach": 6.5, "lamps": {}, "seed": 909}
	Old.room(z, "kitchen.wash", {"xs": [-1.8, 5.1333, 12.0667, 19.0], "zs": [6.2, 12.6, 19.0], "y": 2.9, "rise": Vector2(1.45, 1.45), "wall": WALLS, "floor": "flag.w", "col": "kit.w", "vault": {"n": 12}, "skip": ["street.smoke"],
		"more": {
			1: [{"x": 8.6 - 12.6, "y": 0.60, "w": 1.5, "h": 2.2, "head": "flat", "orders": [[0.18, -0.05, "old.d"]], "rev": "old.d", "deep": 2.35, "sill": "old.p", "open": true},
				{"x": 12.0 - 12.6, "y": 1.30, "w": 1.1, "h": 1.7, "head": "trap", "orders": [[0.18, -0.05, "old.d"]], "rev": "old.d", "deep": 2.35, "sill": "old.p", "open": true},
				{"x": 16.0 - 12.6, "y": 0.14, "door": true, "w": 2.4, "h": 2.6, "head": "round", "n": 14, "orders": [[0.22, -0.06, "old.d"]], "rev": "old.d", "deep": 2.35, "sill": "old.d", "shut": false, "open": true}],
			3: [Old.lamp(3.6).merged({"x": 3.6})]}})
	k.sol_box(18.0, -0.2, 14.8, 21.4, 0.14, 17.2)
	k.bx("old.d", 18.55, 0.0, 14.75, 19.02, 0.14, 17.25, 0.02, "be")
	z.bounce(Vector3(8.6, 2.9, 12.6), Vector3(21.4, 6.4, 13.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.8})
	z.probe(Vector3(8.6, 2.8, 12.6), Vector3(20.8, 6.2, 12.8), {"box": true, "interior": true, "off": Vector3(0.4, -0.4, 3.0), "ambc": Color(0.70, 0.71, 0.70), "ambe": 0.12})
	for q: Array in [[8.6, 1.7, 1.4, 2.0, 1.7], [12.0, 2.15, 1.0, 1.5, 1.1], [16.0, 1.5, 2.2, 2.4, 2.1]]:
		z.area(Vector3(18.92, q[1], q[0]), Vector3(-1, -0.12, 0).normalized(), q[2], q[3], COOL, q[4], 24.0, {"role": "day", "spec": 0.16, "fog": 0.4})
	z.omni(Vector3(8.0, 4.3, 12.6), COOL, 1.5, 15.0, {"role": "day", "spec": 0.0, "fog": 0.0, "att": 0.6})      # (what the pale vaults give back: without it the towers are lit from the floor only)
	z.glass_sun("Wash0", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(21.3, 1.5, 16.0)), 2.3, 2.5, "gl_open", 70.0, Vector3(-1.8, 0.0, 6.2), Vector3(19.0, 5.6, 19.0), {"k": 0.0008, "mean": Color(1.0, 0.86, 0.68), "back": 0.4, "back_r": 8.0, "sat": 1.0})
	z.glass_sun("Wash1", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(21.3, 1.7, 8.6)), 1.5, 2.2, "gl_open", 70.0, Vector3(-1.8, 0.0, 6.2), Vector3(19.0, 5.6, 19.0), {"k": 0.0008, "mean": Color(1.0, 0.86, 0.68), "back": 0.4, "back_r": 8.0, "sat": 1.0})
	for q: Array in [[1.6, 9.4], [8.6, 15.8]]:
		k.put(Old.hoop(k, 2.0, 0.40), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(q[0], 5.72, q[1])))
		z.omni(Vector3(q[0], 3.5, q[1]), Old.WARM, 1.6, 10.0, {"spec": 0.4, "fog": 0.6, "flick": 0.15, "size": 0.2}.merged(EVE))
	_city(z, k)
	_sinks(z, k)


## plates by the stack: five sizes of them, thirty to seventy to a tower, streets between
static func _stack(k: Cd, r: float, n: int) -> String:
	var nm := "plates_%d_%d" % [int(r * 1000), n]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	# plate on plate, none quite over the one below; every so often somebody has put down a pile of a smaller kind
	var rng := RandomNumberGenerator.new()
	rng.seed = n * 7 + int(r * 1000)
	var y := 0.0
	var c := v2(0, 0)
	var q := r
	for j in n:
		if j > 0 and rng.randf() < 0.05:
			q = maxf(0.115, q * rng.randf_range(0.80, 0.93))
		c = c * 0.86 + v2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * 0.0045
		var last := j == n - 1
		var up := rng.randf_range(0.0185, 0.0215)
		var prof := PackedVector2Array([v2(q * 0.72, y - 0.001), v2(q * 0.74, y + 0.004), v2(q, y + 0.0135), v2(q, y + 0.0185), v2(q * 0.93, y + 0.0165), v2(q * 0.72, y + (0.0095 if last else up + 0.004))])
		if last:
			prof.append(v2(0.0, y + 0.0080))
		p.lathe_at(PLATE, c, prof, 18)
		y += up
	return nm


static func _city(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4000
	var heights := [20, 28, 38, 46, 56, 66]
	for q: Array in [[0.2, 7.6, 11, 4], [0.2, 13.5, 11, 4], [11.4, 9.7, 8, 3]]:      # (its corner, how many streets each way)
		var x0: float = q[0]
		var z0: float = q[1]
		var nx: int = q[2]
		var nz: int = q[3]
		var W := 0.52 * nx + 0.28
		var D := 0.52 * nz + 0.28
		k.bx("wal.o", x0, 0.30, z0, x0 + W, 0.38, z0 + D, 0.015)
		k.bx("old.d", x0 + 0.10, 0.0, z0 + 0.10, x0 + W - 0.10, 0.302, z0 + D - 0.10, 0.02, "tb")
		k.sol_box(x0, 0.0, z0, x0 + W, 0.38, z0 + D)
		k.sol_box(x0 + 0.2, 0.3, z0 + 0.2, x0 + W - 0.2, 1.2, z0 + D - 0.2)
		for i in nx:
			for j in nz:
				var street := i == nx / 2 or (nz > 3 and j == 1 and i > nx / 2)
				if street:
					continue
				var far := absf(i - nx / 2.0) / nx + absf(j - nz / 2.0) / nz      # (highest in the middle, as in a town)
				var h: int = heights[clampi(int(6.2 - 7.0 * far + rng.randf_range(-1.6, 1.6)), 0, 5)]
				var r: float = [0.205, 0.180, 0.155, 0.205][rng.randi() % 4]
				var at := Vector3(x0 + 0.40 + 0.52 * i + rng.randf_range(-0.02, 0.02), 0.381, z0 + 0.40 + 0.52 * j + rng.randf_range(-0.02, 0.02))
				k.put(_stack(k, r, h), Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.008, 0.008)), at))
	z.thing({"id": "kitchen.plates", "p": Vector3(3.2, 1.2, 9.7), "kind": "look", "reach": 5.0})


static func _sinks(z: Node3D, k: Cd) -> void:
	# three basins along the west wall, lined with lead: hot, warm, and as it comes
	for j in 3:
		var c := 8.4 + 4.2 * j
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-1.8, 0, c)))      # (x along the wall, +z into the room)
		k.bx("old.d", -1.55, 0.0, 0.0, 1.55, 0.62, 1.10, 0.02, "tbn")
		for e: Array in [[-1.55, 0.0, 1.55, 0.12], [-1.55, 0.98, 1.55, 1.10], [-1.55, 0.12, -1.42, 0.98], [1.42, 0.12, 1.55, 0.98]]:
			k.bx("rf.pb", e[0], 0.62, e[1], e[2], 0.90, e[3], 0.008, "b")
		k.quad(["wa.trough", "wa.trough", "wa.basin"][j], Vector3(-1.42, 0.78, 0.12), Vector3(1.42, 0.78, 0.12), Vector3(1.42, 0.78, 0.98), Vector3(-1.42, 0.78, 0.98), Vector3.UP)
		k.sol_box(-1.55, 0.0, 0.0, 1.55, 0.9, 1.10)
		k.tube("rf.pb", PackedVector3Array([Vector3(0, 2.6, 0.06), Vector3(0, 1.30, 0.06)]), 0.030, 9)
		k.tube("bron", Cd.bend(PackedVector3Array([Vector3(0, 1.32, 0.04), Vector3(0, 1.32, 0.34), Vector3(0, 1.20, 0.36)]), 0.05, 4), 0.022, 9, true)
		k.tube("bron", PackedVector3Array([Vector3(-0.08, 1.40, 0.16), Vector3(0.08, 1.40, 0.16)]), 0.011, 7, true)
		k.tube("wa.strand", PackedVector3Array([Vector3(0, 1.20, 0.36), Vector3(0, 0.78, 0.38)]), 0.010, 7)
		if j < 2:
			Garden.steam(z, k.xf * Vector3(0, 0.80, 0.55), 1.0, {"n": 22, "size": 0.8, "up": 0.30, "a": 0.09 - 0.03 * j, "life": 4.0})
		for i in 9:      # (what is in it)
			k.push(Transform3D(Basis(Vector3(0, 0, 1), 1.18), Vector3(-1.0 + 0.10 * i, 0.74, 0.55)))
			k.lathe(PLATE, PackedVector2Array([v2(0.0, 0.0), v2(0.10, 0.0), v2(0.18, 0.014), v2(0.178, 0.018), v2(0.10, 0.006), v2(0.0, 0.006)]), 16)
			k.pop()
		k.pop()
	# racks on the south wall: four hundred on their edges, and under them it drips
	for q: Array in [[0.4, 7.2], [10.6, 16.6]]:
		var a: float = q[0]
		var b: float = q[1]
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(b, 0, 19.0)))
		var L := b - a
		for i in 3:
			var y := 0.98 + 0.52 * i
			k.tube("wal.o", PackedVector3Array([Vector3(0, y, 0.14), Vector3(L, y, 0.14)]), 0.018, 7, true)
			k.tube("wal.o", PackedVector3Array([Vector3(0, y, 0.40), Vector3(L, y, 0.40)]), 0.018, 7, true)
			k.tube("wal.o", PackedVector3Array([Vector3(0, y + 0.24, 0.09), Vector3(L, y + 0.24, 0.09)]), 0.012, 6, true)
			for j in int((L - 0.16) / 0.178):
				if (j * 7 + i * 13) % 29 == 5:
					continue
				k.put(_onedge(k), Transform3D(Basis(Vector3.UP, 1.36 + 0.05 * sin(j * 3.1 + i)), Vector3(0.17 + 0.178 * j, y + 0.014, 0.27)))
		k.bx("wal.o", 0.0, 0.72, 0.015, L, 2.34, 0.045, 0.004, "n")
		for x: float in [0.0, L * 0.5, L]:
			k.bx("wal.o", x - 0.025, 0.70, 0.02, x + 0.025, 2.36, 0.46, 0.006)
		k.bx("rf.pb", 0.0, 0.58, 0.02, L, 0.62, 0.62, 0.006)
		k.bx("rf.pb", 0.0, 0.62, 0.59, L, 0.68, 0.62, 0.004, "b")
		for x: float in [0.4, L - 0.4]:
			k.bx("old.d", x - 0.14, 0.0, 0.06, x + 0.14, 0.582, 0.54, 0.02, "tb")
		k.sol_box(0.0, 0.0, 0.0, L, 2.3, 0.62)
		k.pop()
	z.thing({"id": "kitchen.shards", "p": Vector3(8.9, 1.75, 18.96), "kind": "look", "reach": 3.4})
	z.thing({"id": "kitchen.sinks", "p": Vector3(-1.0, 1.0, 12.6), "kind": "use", "reach": 3.0})
	# half way through it a small shelf, and what has been left on it, from up there and from down here
	k.bx("wal.p", 19.92, 1.40, 9.10, 20.34, 1.424, 9.352, 0.004, "s")
	for x: float in [20.00, 20.26]:
		k.prism("wal.p", Cd.rect2(x - 0.010, 9.16, x + 0.010, 9.352), 1.31, 1.40, {})
	k.lathe_at("gz.#2f7f86", v2(20.02, 9.21), PackedVector2Array([v2(0.0, 1.425), v2(0.030, 1.425), v2(0.052, 1.436), v2(0.050, 1.438), v2(0.028, 1.429), v2(0.0, 1.429)]), 16)
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(20.02, 1.429, 9.21)))
	k.bx("food.white", -0.013, 0.0, -0.010, 0.013, 0.019, 0.010, 0.003)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.22) * Basis(Vector3.RIGHT, -0.20), Vector3(20.24, 1.426, 9.225)))      # (x across the sheet, y up it; it leans against the jamb and looks into the room)
	k.quad("paper", Vector3(-0.085, 0.120, 0.0), Vector3(0.085, 0.120, 0.0), Vector3(0.085, 0.0, 0.0), Vector3(-0.085, 0.0, 0.0), Vector3(0, 0, 1))
	k.quad("paper", Vector3(0.085, 0.120, -0.0008), Vector3(-0.085, 0.120, -0.0008), Vector3(-0.085, 0.0, -0.0008), Vector3(0.085, 0.0, -0.0008), Vector3(0, 0, -1))
	for line: Array in [      # a duck on a pond, as somebody drew it who has seen one from below
			[[-0.052, 0.052], [-0.040, 0.040], [-0.012, 0.034], [0.018, 0.036], [0.034, 0.048], [0.034, 0.062], [0.024, 0.072], [0.026, 0.084], [0.036, 0.091], [0.046, 0.086], [0.047, 0.079], [0.061, 0.076], [0.046, 0.073], [0.041, 0.068]],
			[[0.024, 0.072], [0.004, 0.066], [-0.022, 0.066], [-0.044, 0.060], [-0.060, 0.068], [-0.052, 0.052]], [[-0.026, 0.056], [-0.006, 0.050], [0.012, 0.056]],
			[[-0.074, 0.030], [-0.056, 0.027], [-0.036, 0.031], [-0.014, 0.027], [0.010, 0.030], [0.034, 0.026], [0.066, 0.031]], [[-0.050, 0.016], [-0.020, 0.013], [0.016, 0.017], [0.050, 0.013]], [[0.0375, 0.0835], [0.0385, 0.0825]]]:
		var pts := PackedVector3Array()
		for q: Array in line:
			pts.append(Vector3(q[0], q[1], 0.0008))
		k.tube("ink.k", pts, 0.0011, 4)
	k.pop()
	z.thing({"id": "kitchen.hatch", "p": Vector3(19.0, 1.4, 8.6), "kind": "look", "reach": 3.0})
	z.thing({"id": "kitchen.racks", "p": Vector3(3.8, 1.6, 18.7), "kind": "look", "reach": 3.0})


static func _onedge(k: Cd) -> String:
	var nm := "plateonedge"
	if not k.has_part(nm):
		var p := k.piece(nm, 24.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.20), Vector3(0, 0.190, -0.02)))      # (its face to the room, leaning back)
		p.lathe(PLATE, PackedVector2Array([v2(0.0, 0.0), v2(0.11, 0.0), v2(0.196, 0.018), v2(0.193, 0.023), v2(0.122, 0.010), v2(0.110, 0.007), v2(0.0, 0.007)]), 24)
		p.pop()
	return nm


# ------------------------------------------------------------------ the larders
static func _larder(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "kitchen.larder")
	var P: PackedVector2Array = r["poly"]
	var H := 6.2
	k.flat("flag", P, 0.0)
	k.sol_floor(P, 0.0)
	for j in 4:
		var a := P[j]
		var b := P[(j + 1) % 4]
		var ops: Array = Rooms.doors(r, a, b, {"door": {"s": Old.door({"h": 2.4})}})
		if j == 1:
			ops.append(Old.lamp(a.distance_to(b) * 0.5, 1.30))
		Old.wall(z, a, b, r["c"], H, ops, {"seed": 511 + j, "old": 2.4, "lime": "lw.#53799c", "e": 2.6, "reach": 26.0, "lamps": {"shadow": true}})
	var hole := Sets.well(v2(-2.0, 26.0), v2(-1, 0), 1.8, 7.0, 12.0, 2.5, 0.8)
	var shaft := Cd.rect2(11.2, 25.2, 12.8, 26.8)
	Rooms.ceiling(z, r, P, H, {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "iron", "gap": 1.58, "board": "smok.w", "h": 0.34, "w": 0.27, "wells": [hole, shaft]})
	Rooms.shade_top(z, P, H + 0.9)
	var over: Cd = z.stand_in("feast")      # (what one looks up into while the hall above is not drawn)
	for q: PackedVector2Array in [hole, shaft]:
		over.flat("void", Cd.inset(q, -0.3), 7.02, false)
		var m := Cd.inset(q, -0.28)
		var c := (m[0] + m[2]) * 0.5
		for e in m.size():
			var a := m[e]
			var b := m[(e + 1) % m.size()]
			var n := c - (a + b) * 0.5
			over.quad("void", Vector3(a.x, H - 0.1, a.y), Vector3(b.x, H - 0.1, b.y), Vector3(b.x, 7.03, b.y), Vector3(a.x, 7.03, a.y), Vector3(n.x, 0, n.y).normalized())
	Sets.flight(z, Vector3(-3.4634, 6.146, 26.0), v2(-1, 0), 1.8, 6.146, 10.537, {"key": "old.d", "open": true, "rail": "iron"})
	k.flat("old.d", Cd.rect2(-3.4634, 25.1, -2.0, 26.9), 6.14, false)      # (under the upper five, which are the servery's)
	for w: float in [25.1, 26.9]:      # (the thickness of the floor it comes through)
		k.quad("kit.w", Vector3(-7.657, H - 0.1, w), Vector3(-3.4634, H - 0.1, w), Vector3(-3.4634, 7.0, w), Vector3(-7.657, 7.0, w), Vector3(0, 0, 1.0 if w < 26.0 else -1.0))
	k.quad("kit.w", Vector3(-7.657, H - 0.1, 25.1), Vector3(-7.657, H - 0.1, 26.9), Vector3(-7.657, 7.0, 26.9), Vector3(-7.657, 7.0, 25.1), Vector3.RIGHT)
	for e in 4:      # (and the hoist)
		var a := shaft[e]
		var b := shaft[(e + 1) % 4]
		var n := v2(12.0, 26.0) - (a + b) * 0.5
		k.quad("kit.w", Vector3(a.x, H - 0.1, a.y), Vector3(b.x, H - 0.1, b.y), Vector3(b.x, 7.0, b.y), Vector3(a.x, 7.0, a.y), Vector3(n.x, 0, n.y).normalized())
	k.sol_hull(PackedVector3Array([Vector3(-13.9, 0, 25.1), Vector3(-13.9, 0, 26.9), Vector3(-9.4, 2.3, 25.1), Vector3(-9.4, 2.3, 26.9), Vector3(-9.4, 0, 25.1), Vector3(-9.4, 0, 26.9)]))
	for x: float in [-15.6, -9.4, -3.2, 3.0, 9.2, 15.4]:      # what the beams lie on
		for w: float in [24.3, 27.7]:
			k.prism("old.d", Cd.rect2(x - 0.34, w - 0.34, x + 0.34, w + 0.34), 0.0, 0.42, {"ch": 0.02, "bot": false})
			k.taper("beam.k", Cd.rect2(x - 0.17, w - 0.17, x + 0.17, w + 0.17), 0.42, Cd.rect2(x - 0.15, w - 0.15, x + 0.15, w + 0.15), 5.40, {})
			k.bx("beam.k", x - 0.62, 5.34, w - 0.16, x + 0.62, 5.62, w + 0.16, 0.02)
			k.sol_box(x - 0.34, 0, w - 0.34, x + 0.34, 3.0, w + 0.34)
	for w: float in [24.3, 27.7]:
		k.bx("beam.k", -19.0, 5.60, w - 0.17, 19.0, 5.88, w + 0.17, 0.02, "ew")
	for q: Array in [[-16.7, 26.0, 1.0], [-13.2, 23.4, 0.0], [-9.2, 29.3, 1.0], [-0.4, 26.0, 0.0], [6.1, 26.0, 1.0], [16.9, 26.0, 0.0]]:      # lanterns, and it is still dark: what is kept here is kept from the light
		k.put(Stores._lantern(k), Transform3D(Basis.IDENTITY, Vector3(q[0], 3.30, q[1])))
		k.tube("iron", PackedVector3Array([Vector3(q[0], 3.30, q[1]), Vector3(q[0], 5.95, q[1])]), 0.005, 5)
		z.omni(Vector3(q[0], 3.02, q[1]), Old.WARM, 1.45, 10.5, {"nogi": q[2] == 0.0, "spec": 0.25, "fog": 0.4, "size": 0.05})
	z.probe(Vector3(0, 2.9, 26.1), Vector3(38.4, 6.6, 12.2), {"box": true, "interior": true, "off": Vector3(4.0, -1.0, 0.0), "ambc": Color(0.74, 0.66, 0.58), "ambe": 0.12})
	z.bounce(Vector3(0, 2.9, 26.1), Vector3(38.8, 6.8, 12.4), {"sub": 0, "interior": true, "energy": 1.0, "prop": 0.6})
	_jars(z, k)
	_taster(z, k)
	_store(z, k)
	# the hoist: its shaft's four posts, the tray at rest
	for q: Array in [[11.24, 25.24], [12.76, 25.24], [11.24, 26.76], [12.76, 26.76]]:
		k.bx("beam", q[0] - 0.05, 0.0, q[1] - 0.05, q[0] + 0.05, H + 0.7, q[1] + 0.05, 0.0)
	k.bx("beam", 11.3, 0.10, 25.3, 12.7, 0.16, 26.7, 0.004)
	k.sol_box(11.2, 0, 25.2, 12.8, 2.4, 26.8)
	for x: float in [11.36, 12.64]:
		k.tube("rope", PackedVector3Array([Vector3(x, 0.16, 26.0), Vector3(x, H + 0.7, 26.0)]), 0.014, 6)
	z.thing({"id": "kitchen.hoist", "p": Vector3(11.2, 1.3, 26.0), "kind": "use"})


## one of the forty. Two ropes of clay round it, six ears, a lid sealed with mud and a thread; it stands to its waist in sand
static func _pithos(k: Cd, j: int) -> String:
	var nm := "pithos_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	var h: float = [2.02, 1.90, 2.10][j]
	var a: float = [0.585, 0.62, 0.55][j]
	p.lathe("ad.#8f7a5c", PackedVector2Array([v2(a * 0.93, 0.02), v2(a, h * 0.30), v2(a * 0.985, h * 0.52), v2(a * 0.86, h * 0.74), v2(a * 0.62, h * 0.90), v2(a * 0.50, h * 0.945), v2(a * 0.56, h * 0.965), v2(a * 0.58, h), v2(a * 0.50, h * 1.004), v2(a * 0.46, h * 0.975)]), 26)
	for y: float in [0.36, 0.70]:
		var q := a * (0.997 if y < 0.5 else 0.888)
		p.lathe("ad.#8f7a5c", PackedVector2Array([v2(q - 0.004, h * y - 0.028), v2(q + 0.018, h * y - 0.014), v2(q + 0.021, h * y + 0.006), v2(q - 0.010, h * y + 0.026)]), 26)
	for i in 6:
		var b := TAU * i / 6.0 + 0.3 * j
		p.push(Transform3D(Basis(Vector3.UP, b), Vector3.ZERO))
		p.tube("ad.#8f7a5c", Cd.bend(PackedVector3Array([Vector3(0, h * 0.715, a * 0.86), Vector3(0, h * 0.735, a * 0.965), Vector3(0, h * 0.790, a * 0.895), Vector3(0, h * 0.800, a * 0.74)]), 0.03, 3), 0.024, 7)
		p.pop()
	p.lathe("ad.#8d7b60", PackedVector2Array([v2(a * 0.60, h * 0.998), v2(a * 0.61, h * 1.018), v2(a * 0.46, h * 1.055), v2(a * 0.12, h * 1.070), v2(0.0, h * 1.070)]), 20)
	p.lathe_at("lq.#3a0f0d", v2(0.0, 0.0), PackedVector2Array([v2(0.055, h * 1.069), v2(0.050, h * 1.084), v2(0.0, h * 1.086)]), 12)
	p.tube("rope", PackedVector3Array([Vector3(-a * 0.62, h * 1.004, 0), Vector3(-a * 0.40, h * 1.066, 0), Vector3(a * 0.40, h * 1.066, 0), Vector3(a * 0.62, h * 1.004, 0)]), 0.006, 5)
	p.sol_cyl(Vector3.ZERO, a, h)
	return nm


static func _jars(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 40
	var n := 0
	# beds of sand between kerbs: [x0, z0, x1, z1, how many along, across]
	for q: Array in [[2.6, 20.24, 7.7, 23.86, 4, 2], [10.4, 20.24, 18.4, 23.86, 6, 2], [1.0, 28.14, 18.4, 31.96, 13, 2]]:
		var x0: float = q[0]
		var z0: float = q[1]
		var x1: float = q[2]
		var z1: float = q[3]
		for e: Array in [[x0 - 0.18, z0, x0, z1], [x1, z0, x1 + 0.18, z1], [x0 - 0.18, z0 - 0.16 if z0 > 24.0 else z1, x1 + 0.18, z0 if z0 > 24.0 else z1 + 0.16]]:
			k.bx("old.d", e[0], 0.0, e[1], e[2], 0.44, e[3], 0.02, "b")
		var rows: Array = []
		var m := int((x1 - x0) / 0.30)
		for i in 13:
			var row := PackedVector3Array()
			for j in m + 1:
				var x := lerpf(x0, x1, float(j) / m)
				var w := lerpf(z0, z1, i / 12.0)
				row.append(Vector3(x, 0.36 + 0.022 * sin(x * 2.3 + w) + 0.016 * sin(w * 4.1 - x * 1.2), w))
			rows.append(row)
		k.sheet("dune", rows, false, -1.0)
		k.sol_box(x0 - 0.18, 0.0, z0 - 0.16, x1 + 0.18, 0.40, z1 + 0.16)
		for i in int(q[4]):
			for j in int(q[5]):
				n += 1
				if n > 41:
					continue
				var at := Vector3(lerpf(x0, x1, (i + 0.5) / float(q[4])) + rng.randf_range(-0.02, 0.02), -0.42 + rng.randf_range(-0.07, 0.05), lerpf(z0, z1, (j + 0.5) / float(q[5])) + rng.randf_range(-0.03, 0.03))
				var kind := rng.randi() % 3
				k.put(_pithos(k, kind), Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.012, 0.012)), at))
				if n == 35:      # (one of the front row, in the last bed: somebody has tied something round its neck)
					var h: float = [2.02, 1.90, 2.10][kind]
					var a: float = [0.585, 0.62, 0.55][kind] * 0.52
					var neck := at + Vector3(0, h * 0.945, 0)
					var loop := PackedVector3Array()
					for e in 25:
						loop.append(neck + Vector3(sin(TAU * e / 24.0) * a, 0.006 * sin(e * 1.1), -cos(TAU * e / 24.0) * a))
					k.tube("hair", loop, 0.0085, 6)
					var r0 := a / 0.52
					k.put(House.down(k, [v2(a, 0.0), v2(r0 * 0.62, -h * 0.045), v2(r0 * 0.86, -h * 0.205), v2(r0 * 0.985, -h * 0.425)]), Transform3D(Basis(Vector3.UP, PI + 0.25), neck))
					z.thing({"id": "kitchen.hair", "p": neck + Vector3(0.0, -0.12, -a - 0.10), "kind": "look", "reach": 2.6})
	z.thing({"id": "kitchen.jars", "p": Vector3(12.0, 1.2, 28.2), "kind": "look", "reach": 5.0})
	z.thing({"id": "kitchen.jars.seal", "p": Vector3(2.0, 1.4, 29.0), "kind": "read"})


## WHOEVER EATS FIRST. A chair by the foot of the stairs, a table, twelve little bowls in a row, and a glass of sand: nothing goes up until it has run out
static func _taster(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.0), Vector3(-16.6, 0, 29.2)))
	k.bx("wal.p", -1.2, 0.71, -0.34, 1.2, 0.75, 0.34, 0.008)
	for x: float in [-1.08, 1.08]:
		for s: float in [-0.26, 0.26]:
			k.bx("wal.p", x - 0.025, 0.0, s - 0.025, x + 0.025, 0.71, s + 0.025, 0.005, "t")
	k.sol_box(-1.2, 0, -0.34, 1.2, 0.75, 0.34)
	for j in 12:
		k.lathe_at("gz.#c6c1b3", v2(-1.02 + 0.155 * j, -0.10), PackedVector2Array([v2(0.0, 0.751), v2(0.026, 0.751), v2(0.050, 0.768), v2(0.060, 0.790), v2(0.054, 0.790), v2(0.042, 0.770), v2(0.0, 0.762)]), 14)
		if j < 7:
			k.lathe_at(["sd.#b3a37e", "food.root", "food.leaf", "food.date", "sd.#8a7a5a", "food.crust", "food.nut"][j], v2(-1.02 + 0.155 * j, -0.10), PackedVector2Array([v2(0.044, 0.772), v2(0.028, 0.786), v2(0.0, 0.792)]), 10)
	k.push(Transform3D(Basis.IDENTITY, Vector3(1.0, 0.75, 0.0)))
	for y: float in [0.0, 0.29]:
		k.lathe("wal.o", PackedVector2Array([v2(0.0, y), v2(0.080, y), v2(0.080, y + 0.016), v2(0.0, y + 0.016)]), 14)
	k.lathe("glass", PackedVector2Array([v2(0.055, 0.016), v2(0.064, 0.060), v2(0.008, 0.152), v2(0.064, 0.244), v2(0.055, 0.290)]), 16)
	k.lathe("sd.#a98a55", PackedVector2Array([v2(0.050, 0.018), v2(0.040, 0.052), v2(0.0, 0.080)]), 12)
	k.pop()
	k.bx("hide", 0.30, 0.751, 0.06, 0.56, 0.785, 0.26, 0.004)      # (he reads)
	k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(0.78, 0.752, 0.12)))
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-16.6, 0, 30.1)))
	for x: float in [-0.27, 0.27]:
		k.bx("wal.p", x - 0.026, 0.0, 0.20, x + 0.026, 0.66, 0.25, 0.006, "t")
		k.bx("wal.p", x - 0.026, 0.0, -0.27, x + 0.026, 1.18, -0.22, 0.006)
		k.bx("wal.p", x - 0.034, 0.65, -0.25, x + 0.034, 0.69, 0.29, 0.010)
	k.bx("wal.p", -0.28, 0.43, -0.26, 0.28, 0.465, 0.25, 0.008)
	k.bx("wal.p", -0.25, 0.62, -0.262, 0.25, 1.12, -0.236, 0.008)
	k.put(Parts.cushion(k, "wo.#4c4a44", 0.46, 0.42, 0.08, "wo.#38362f"), Transform3D(Basis.IDENTITY, Vector3(0, 0.466, 0)))
	k.sol_box(-0.3, 0, -0.28, 0.3, 1.1, 0.28)
	k.pop()
	z.omni(Vector3(-15.8, 1.0, 29.3), Old.WARM, 1.1, 7.0, {"nogi": true, "spec": 0.4, "fog": 0.5, "flick": 0.3, "size": 0.02})
	z.thing({"id": "kitchen.taster", "p": Vector3(-16.6, 0.5, 30.1), "kind": "sit"})
	z.thing({"id": "kitchen.bowls", "p": Vector3(-16.8, 0.8, 29.1), "kind": "look"})
	z.thing({"id": "kitchen.glass", "p": Vector3(-15.6, 0.95, 29.2), "kind": "use"})


## hams in rows overhead, cheeses in rows on the shelf, and a chest with ice in it from under the Dome
static func _store(z: Node3D, k: Cd) -> void:
	var ham := k.piece("larderham", 50.0)
	ham.tube("rope", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, -0.16, 0)]), 0.006, 5)
	ham.lathe("lq.#2a140d", PackedVector2Array([v2(0.0, -0.80), v2(0.075, -0.79), v2(0.125, -0.70), v2(0.135, -0.58), v2(0.100, -0.42), v2(0.052, -0.28), v2(0.034, -0.20), v2(0.030, -0.15), v2(0.0, -0.145)]), 14)
	for s: float in [-1.0, 1.0]:      # and a slip on a thread, written on: whose wedding
		ham.tube("wo.#d8ccb0", PackedVector3Array([Vector3(0, -0.165, 0.030 * s), Vector3(0.004, -0.235, 0.060 * s), Vector3(0, -0.325, 0.092 * s)]), 0.0014, 4)
		ham.bx("paper", -0.030, -0.425, 0.1115 * s - 0.0006, 0.030, -0.322, 0.1115 * s + 0.0006, 0.0)
		for j in 4:
			ham.bx("ink.k", -0.022, -0.346 - 0.019 * j, 0.1115 * s + 0.0005 * s - 0.0004, 0.022 - 0.012 * ((j * 3) % 4), -0.343 - 0.019 * j, 0.1115 * s + 0.0005 * s + 0.0004, 0.0)
	for i in 4:
		for j in 11:
			if (i * 11 + j) % 17 == 9:
				continue
			k.put("larderham", Transform3D(Basis(Vector3.UP, j * 1.3 + i).scaled(Vector3(1.0, 1.0, 0.74)), Vector3(-18.2 + 0.62 * j, 4.55, 21.1 + 0.74 * i)))
	for i in 4:
		k.tube("iron", PackedVector3Array([Vector3(-18.6, 4.56, 21.1 + 0.74 * i), Vector3(-11.6, 4.56, 21.1 + 0.74 * i)]), 0.014, 6, true)
		for x: float in [-18.4, -15.0, -11.8]:
			k.tube("iron", PackedVector3Array([Vector3(x, 4.56, 21.1 + 0.74 * i), Vector3(x, 5.9, 21.1 + 0.74 * i)]), 0.007, 5)
	# the ice
	k.push(Transform3D(Basis.IDENTITY, Vector3(-16.9, 0, 21.5)))
	k.bx("wal.o", -1.5, 0.0, -0.8, 1.5, 0.92, 0.8, 0.02, "tb")
	for q: Array in [[-1.5, -0.8, 1.5, -0.68], [-1.5, 0.68, 1.5, 0.8], [-1.5, -0.68, -1.38, 0.68], [1.38, -0.68, 1.5, 0.68]]:
		k.bx("rf.pb", q[0], 0.90, q[1], q[2], 0.95, q[3], 0.004, "b")
	k.quad("rf.pb", Vector3(-1.38, 0.52, -0.68), Vector3(1.38, 0.52, -0.68), Vector3(1.38, 0.52, 0.68), Vector3(-1.38, 0.52, 0.68), Vector3.UP)
	for s: Array in [[Vector3(-1.38, 0, -0.68), Vector3(1.38, 0, -0.68), Vector3(0, 0, 1)], [Vector3(1.38, 0, 0.68), Vector3(-1.38, 0, 0.68), Vector3(0, 0, -1)], [Vector3(-1.38, 0, 0.68), Vector3(-1.38, 0, -0.68), Vector3(1, 0, 0)], [Vector3(1.38, 0, -0.68), Vector3(1.38, 0, 0.68), Vector3(-1, 0, 0)]]:
		k.quad("rf.pb", (s[0] as Vector3) + Vector3(0, 0.52, 0), (s[1] as Vector3) + Vector3(0, 0.52, 0), (s[1] as Vector3) + Vector3(0, 0.91, 0), (s[0] as Vector3) + Vector3(0, 0.91, 0), s[2])
	for j in 8:
		var x := -1.0 + 0.66 * (j % 4)
		var w := -0.34 + 0.66 * int(j / 4)
		k.bx("ice", x - 0.29, 0.53, w - 0.28, x + 0.29, 0.86 - 0.05 * (j % 3), w + 0.28, 0.02, "b")
	k.sol_box(-1.5, 0, -0.8, 1.5, 0.95, 0.8)
	# in it, on a cloth, the fish that was bought for a gentleman
	Parts.cloth(k, "ln.#d9d0bb", 1.0, 0.42, 20, 9, func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * 1.0 - 0.10, 0.868 + 0.007 * sin(u * 15.0 + v * 4.0) * sin(v * 6.0) - 0.05 * smoothstep(0.42, 0.5, absf(u - 0.5)), (v - 0.5) * 0.40 + 0.02), true, true)
	k.put("trout", Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.08) * Basis(Vector3(0, 0, 1), PI * 0.5).scaled(Vector3.ONE * 2.9), Vector3(-0.12, 0.922, 0.02)))
	k.pop()
	Garden.steam(z, Vector3(-16.9, 0.92, 21.5), 1.3, {"n": 16, "size": 0.9, "up": -0.10, "a": 0.06, "life": 5.0})
	# the south wall, west: cheeses, a shelf a month, and the oldest has a crust one could stand on
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-3.6, 0, 32.0)))
	for i in 5:
		var y := 0.42 + 0.44 * i
		k.bx("wal.o", 0.0, y - 0.035, 0.03, 9.6, y, 0.52, 0.006)
		for j in 17:
			if (i * 17 + j * 5) % 37 == 11:
				continue
			k.lathe_at(["food.crust", "ad.#8d7b60", "cu.#5d5442", "cu.#4a4334", "cu.#2f2b24"][i], v2(0.34 + 0.56 * j, 0.28), PackedVector2Array([v2(0.0, y + 0.001), v2(0.20, y + 0.001), v2(0.218, y + 0.03), v2(0.218, y + 0.10), v2(0.20, y + 0.128), v2(0.0, y + 0.130)]), 18)
	for x: float in [0.0, 3.2, 6.4, 9.6]:
		k.bx("wal.o", x - 0.03, 0.0, 0.03, x + 0.03, 2.60, 0.52, 0.006, "b")
	k.sol_box(0.0, 0.0, 0.0, 9.6, 2.5, 0.55)
	k.pop()
	for j in 5:      # casks under the stairs
		k.put(Way.barrel(k, 1.02), Transform3D(Basis(Vector3.UP, j * 1.3), Vector3(-4.6 - 0.86 * j, 0.0, 26.0)))
	k.sol_box(-8.5, 0, 25.5, -4.1, 1.0, 26.5)
	z.thing({"id": "kitchen.hams", "p": Vector3(-14.8, 3.6, 22.2), "kind": "look", "reach": 4.0})
	z.thing({"id": "kitchen.ice", "p": Vector3(-16.9, 0.9, 22.2), "kind": "look"})
	z.thing({"id": "kitchen.cheese", "p": Vector3(-8.4, 1.5, 31.6), "kind": "look", "reach": 3.0})
