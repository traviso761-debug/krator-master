extends RefCounted
## THE KITCHENS (zone "kitchen"; origin (41, -2.5, 130) of the citadel, its floor at 0): under the Hall of the Two Horns, in the old terrace, with their backs to the
## Chasm. FIVE HUNDRED PEOPLE EAT FROM HERE TWICE A DAY. The room is cut across by one level line: up to it everything is scrubbed white every evening, and over it
## it is as black as three hundred years of dinners have made it; the line is as high as the tallest scullion reaches.
##   five fires stand in five arches with nothing behind them but air; a sixth, no larger than a hand, burns for one egg a day. It has never been let out
##   out of the stone it stands on comes a brook: down the middle of a stone table twenty metres long, trout in it, and into the floor, and out under the third fire
##   on the west wall hang the pans, fifty of them, each a twelfth larger than the last. Whoever runs a hand along them sets them all going, each at its own pace
## The confectioner's, the scullery and the larders are in cd_kitchen_rooms.gd.

const Cd := preload("res://citadel/cd_kit.gd")
const Cats := preload("res://citadel/cd_cats.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Old := preload("res://citadel/cd_old.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Backs := preload("res://citadel/cd_kitchen_rooms.gd")

const XS := [-19.0, -11.4, -3.8, 3.8, 11.4, 19.0]
const ZS := [-19.0, -14.3, -9.7, -5.1, -0.5, 5.0]
const HEARTHS := [-16.6, -12.0, -7.4, -2.8, 1.8]      # (cd_z_chasm.gd HEARTHS less this zone's 130)
const AXIS := -7.4                                    # the third fire's, and the brook's
const T0 := -8.6                                      # the table's ends
const T1 := 11.4
const TILES := ["lat.b", "lat.r", "kash", "lat.s", "zel.t"]      # a fire is called by the colour it is tiled in
const TOP := 0.86
const LINE := 2.41                                    # how high they reach
const WELL := Rect2(-16.2, -19.0, 7.7, 2.4)
const COOL := Color(0.86, 0.92, 1.0)
const FIRE := Color(1.0, 0.56, 0.24)
const EVE := {"role": {"role": "eve", "by": 0.0}}
const WALL := {"old": 3.1, "keys": ["kit"], "lime": "kit.l", "big": 0.92, "ragged": false, "ledge": false, "e": 1.3, "reach": 8.0}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_great(z)
	_well(z)
	for j in 5:
		_hearth(z, j)
	_tending(z)
	_brook(z)
	_board(z)
	_pans(z)
	_trays(z)
	_oven(z)
	_hung(z)
	Backs.build(z)
	z.set_meta("start", [Vector3(-14.0, 0.05, AXIS + 2.4), -90.0])


static func _great(z: Node3D) -> void:
	var k: Cd = z.k
	var arches: Array = []
	for w: float in HEARTHS:
		arches.append({"x": w + 7.0, "y": 0.80, "w": 3.1, "h": 4.2, "head": "persian", "n": 16, "orders": [[0.12, -0.03, "kit"]], "rev": "kit.v", "deep": 2.35, "sill": "old.d", "open": true})
	Old.room(z, "kitchen.great", {"xs": XS, "zs": ZS, "y": 3.0, "rise": Vector2(0.95, 2.2), "wells": [Cd.rect2(WELL.position.x, WELL.position.y, WELL.end.x, WELL.end.y)], "wall": WALL, "col": "kit", "vault": {"key": "kit.v", "rib": "kit.v", "n": 12},
		"skip": ["way.main"], "more": {1: arches, 2: [Old.lamp(-14.6).merged({"x": -14.6}), Old.lamp(15.6).merged({"x": 15.6})]}})
	z.bounce(Vector3(0, 3.0, -7.0), Vector3(38.8, 6.8, 24.8), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(0, 2.9, -7.0), Vector3(38.2, 6.4, 24.2), {"box": true, "interior": true, "off": Vector3(1.0, -0.6, 2.4), "ambc": Color(0.70, 0.67, 0.62), "ambe": 0.23})
	for w: float in HEARTHS:
		z.area(Vector3(17.3, 1.72, w), Vector3(-1, 0.05, 0).normalized(), 2.9, 1.6, COOL, 0.6, 46.0, {"role": "day", "spec": 0.0, "fog": 1.2, "att": 0.95})
	# (all five of them together throw the shadows: of the cooks, of the tables and of what lies under them)
	z.area(Vector3(17.2, 1.95, HEARTHS[2]), Vector3(-1, -0.02, 0).normalized(), 14.5, 1.5, COOL, 2.5, 40.0, {"role": "day", "spec": 0.0, "fog": 0.4, "att": 0.95, "shadow": true, "size": 0.5, "name": "Morning"})
	for j in 5:      # (the morning comes in over the fires)
		z.glass_sun("Hearth%d" % j, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(21.3, 1.72, HEARTHS[j])), 3.0, 1.76, "gl_open", 70.0, Vector3(-19.0, 0.0, -19.0), Vector3(19.0, 5.8, 5.0), {"k": 0.0009, "mean": Color(1.0, 0.86, 0.68), "back": 0.4, "back_r": 9.0, "sat": 1.0, "spec": 0.0})
	for q: Array in [[-7.6, -12.0], [0.0, -2.8], [-7.6, -2.8], [7.6, -12.0]]:
		k.put(Old.hoop(k, 1.9, 0.46, "g.oil"), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(q[0], 6.10, q[1])))
		z.omni(Vector3(q[0], 3.9, q[1]), Old.WARM, 1.9, 11.0, {"spec": 0.4, "fog": 0.8, "flick": 0.15, "size": 0.2, "role": "eve", "by": 0.30})
	for q: Array in [[-15.2, -12.0], [-15.2, -2.8]]:      # (the end that never gets any day has its lamps lit all the same)
		k.put(Old.hoop(k, 1.9, 0.46, "g.flame"), Transform3D(Basis(Vector3.UP, float(q[1])), Vector3(q[0], 6.10, q[1])))
		z.omni(Vector3(q[0], 3.95, q[1]), Old.WARM, 2.6, 12.0, {"spec": 0.9, "fog": 0.8, "flick": 0.15, "size": 0.2})
	z.omni(Vector3(14.4, 1.6, AXIS), FIRE, 0.95, 9.5, {"nogi": true, "spec": 0.7, "fog": 0.0, "flick": 0.4, "size": 0.6})      # (what the floor before the fires gives back: it finds the hoods from below)
	z.thing({"id": "kitchen.line", "p": Vector3(-3.8, LINE, -5.1), "kind": "look", "reach": 3.4})
	z.thing({"id": "kitchen.tiles", "p": Vector3(17.36, 0.35, -12.0), "kind": "look", "reach": 3.0})
	z.thing({"id": "kitchen.black", "p": Vector3(0.0, 5.6, AXIS), "kind": "look", "reach": 7.0})


# ------------------------------------------------------------------ down to the Under-Way
static func _well(z: Node3D) -> void:
	var k: Cd = z.k
	var x0 := WELL.position.x
	var x1 := WELL.end.x
	var z0 := WELL.position.y
	var z1 := WELL.end.y
	k.quad("old.d", Vector3(x0, -3.0, z1), Vector3(x1, -3.0, z1), Vector3(x1, 0.0, z1), Vector3(x0, 0.0, z1), Vector3(0, 0, -1))
	k.quad("old.d", Vector3(x0, -3.0, z0), Vector3(x0, -3.0, z1), Vector3(x0, 0.0, z1), Vector3(x0, 0.0, z0), Vector3(1, 0, 0))
	k.push(Transform3D(Basis.IDENTITY, Vector3(x0, -3.0, z0)))      # (its north side, with the tunnel's mouth in it)
	k.skin("old.d", 0.0, x1 - x0, 0.0, 3.0, [Cd.rect2(-0.1, -0.1, 2.4, 2.15)])
	k.bx("old.p", 0.0, 2.15, -0.02, 2.55, 2.42, 0.05, 0.012, "n")
	k.pop()
	k.flat("flag", Cd.rect2(x0, z0, x0 + 2.42, z1), -3.0)
	k.sol_box(x0, -3.3, z0 - 1.7, x0 + 2.42, -3.0, z1)
	for x: float in [x0 - 0.3, x0 + 2.42]:      # (the wall between the two is a metre and a half thick)
		k.sol_box(x, -3.3, z0 - 1.6, x + 0.3, -0.5, z0)
	k.sol_box(x0 + 2.42, -3.0, z0 - 0.3, x1, 0.0, z0)
	k.sol_box(x0 - 0.3, -3.0, z0, x0, 0.0, z1)
	k.sol_box(x0, -3.0, z1, x1, -0.02, z1 + 0.3)
	Sets.flight(z, Vector3(x1, 0.0, (z0 + z1) * 0.5), v2(-1, 0), 2.4, 3.0, 5.3, {"key": "old.d"})
	# a wall as high as one's belt round it, its top worn by elbows
	for q: Array in [[x0 - 0.24, z1, x1, z1 + 0.24], [x0 - 0.24, z0, x0, z1]]:
		k.bx("kit", q[0], 0.0, q[1], q[2], 0.88, q[3], 0.02, "b")
		k.bx("old.h", float(q[0]) - 0.05, 0.88, float(q[1]) - 0.05, float(q[2]) + 0.05, 0.97, float(q[3]) + 0.05, 0.02)
		k.sol_box(q[0], 0.0, q[1], q[2], 0.97, q[3])
	k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(x0 - 0.12, 0.972, z1 + 0.12)))
	z.omni(Vector3(x0 + 0.6, 0.6, z1 - 0.4), Old.WARM, 1.6, 8.0, {"nogi": true, "spec": 0.4, "fog": 0.8, "flick": 0.3, "size": 0.02})
	z.thing({"id": "kitchen.down", "p": Vector3(x1, 0.3, (z0 + z1) * 0.5), "kind": "look"})


# ------------------------------------------------------------------ the fires
## a fire's card; W across, H high
static func flames(k: Cd, W: float, H: float) -> String:
	var nm := "flames_%d_%d" % [int(W * 100), int(H * 100)]
	if not k.has_part(nm):
		var p := k.piece(nm, 160.0)
		p.piece_of("fire", Vector3(-W * 0.5, 0, 0), Vector3(W * 0.5, 0, 0), Vector3(W * 0.5, H, 0), Vector3(-W * 0.5, H, 0), Rect2(0, 0, 1, 1))
		var b: Variant = p.buf("fire")      # (its foot is v 0)
		for i in b.u.size():
			b.u[i] = v2((b.v[i].x + W * 0.5) / W, b.v[i].y / H)
	return nm


static func _hearth(z: Node3D, j: int) -> void:
	var k: Cd = z.k
	var c: float = HEARTHS[j]
	var big: float = [1.0, 0.92, 1.35, 0.95, 0.5][j]
	k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(19.0, 0, c)))      # (x along the wall, to the right of whoever stands before it; +z into the room)
	k.bx(TILES[j], -1.86, 0.0, 0.0, 1.86, 0.70, 1.62, 0.012, "tbn")
	k.bx("old.h", -1.92, 0.70, -0.02, 1.92, 0.802, 1.70, 0.025, "bn")
	k.sol_box(-1.9, 0.0, -0.1, 1.9, 0.80, 1.68)
	for s: float in [-0.95, 0.95]:      # wood, under it
		k.bx("void", s - 0.62, 0.0, 1.60, s + 0.62, 0.54, 1.622, 0.0, "nb")
		k.bx("old.h", s - 0.72, 0.54, 1.60, s + 0.72, 0.64, 1.66, 0.01, "n")
		var rng := RandomNumberGenerator.new()
		rng.seed = 70 + j * 3 + int(s)
		for i in 17:
			var a := rng.randf_range(0.052, 0.080)
			var at := Vector3(s - 0.52 + 0.172 * (i % 7) + (0.086 if i >= 7 and i < 13 else 0.0) + (0.172 if i >= 13 else 0.0), 0.075 + 0.150 * int(i / 7 if i < 14 else 2), 1.625 + rng.randf_range(0.0, 0.06))
			if absf(at.x - s) > 0.58:
				continue
			_log(k, at, a, i * 5 + j, rng.randf() * TAU)
	# the bed: ash, embers, three logs and a half
	if j != 4:
		z.hears("pot", Vector3(0, 1.4, 0.1), 50.0, {"pitch": [1.0, 0.86, 1.12, 0.94][j % 4]})
	k.lathe_at("ash", v2(0.0, -0.10), PackedVector2Array([v2(1.35 * minf(big, 1.05), 0.802), v2(1.0 * minf(big, 1.0), 0.85), v2(0.5, 0.875), v2(0.0, 0.88)]), 22)
	var q := RandomNumberGenerator.new()
	q.seed = 9 + j
	# coals, grey outside and red wherever one sees between them
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, 1.0, 0.70)), Vector3(0.0, 0.0, -0.10)))
	k.lathe("g.coal", PackedVector2Array([v2(0.84 * big, 0.858), v2(0.55 * big, 0.905), v2(0.0, 0.925)]), 24)
	k.pop()
	for i in int(120 * big * big):
		var a := i * 2.39996
		var d := sqrt((i + 0.5) / float(int(120 * big * big))) * 0.90 * big
		k.push(Transform3D(Basis(Vector3.UP, q.randf() * TAU) * Basis(Vector3.RIGHT, q.randf_range(-0.6, 0.6)), Vector3(cos(a) * d, 0.925 - 0.070 * pow(d / (0.90 * big), 2.0) + 0.012 * q.randf(), -0.10 + sin(a) * d * 0.70)))
		var s := q.randf_range(0.024, 0.050) * lerpf(1.0, 0.75, d)
		k.bx("ash" if q.randf() < 0.42 or d > 0.80 * big else "burnt", -s, -s * 0.7, -s * 0.8, s, s * 0.7, s * 0.8, s * 0.42, "b")
		k.pop()
	if j > 0:
		_fireback(k)
	else:      # (the first of them has none)
		k.bx("iron", 0.72, 0.806, 0.90, 0.98, 0.82, 1.30, 0.004)
	if j != 4:
		for i in 5:
			var a := -0.5 + 0.55 * i + 0.2 * q.randf()
			var d := Vector3(cos(a), 0, sin(a))
			var L := q.randf_range(0.42, 0.62) * big
			k.tube("burnt", PackedVector3Array([Vector3(0, 0.95 + 0.045 * i, -0.10) - d * L, Vector3(0, 0.97 + 0.05 * i, -0.10), Vector3(0, 0.91 + 0.05 * i, -0.10) + d * L]), [0.052, 0.066, 0.048], 8, true)
		for i in 3:
			k.put(flames(k, 1.55 * big * (1.0 - 0.18 * i), 1.45 * big * (1.0 - 0.14 * i)), Transform3D(Basis.IDENTITY, Vector3([0.0, -0.34, 0.30][i] * big, 0.86, -0.10 + [0.0, 0.16, -0.18][i])))
	_hood(k, j)
	_over(k, j)
	match j:
		0: _three(z, k)
		1: _spit(z, k)
		2: _basket(k)
		3: _boiler(z, k)
		4: _small(z, k)
	k.pop()
	z.omni(Vector3(18.0, 1.75 if j != 3 else 1.2, c), FIRE, [3.0, 2.8, 4.6, 2.6, 1.4][j], 15.0, {"shadow": j == 2, "spec": 0.12 if j != 2 and j != 3 else 0.0, "fog": 1.2, "flick": 0.45, "size": 0.25, "gi": 1.0})
	z.thing({"id": "kitchen.fire.%d" % (j + 1), "p": Vector3(18.6, 1.3, c), "kind": "look", "reach": 3.6})


## Behind every fire but the first stands a slab of the black stone, a hand and a half thick, on its own feet in the middle of the arch: it gives the heat back into the room. Where the
## flames lick it it has burnt red, over that it is as black as a stove. The day comes past it on both sides
static func _fireback(k: Cd) -> void:
	k.bx("fireback", -1.05, 0.79, -1.12, 1.05, 2.46, -0.86, 0.030, "b")
	k.bx("fireback", -0.80, 2.46, -1.12, 0.80, 2.76, -0.86, 0.030, "b")
	for s: float in [-1.0, 1.0]:      # two rings that it was set by
		var r := PackedVector3Array()
		for i in 17:
			r.append(Vector3(s * 0.62 + 0.085 * sin(TAU * i / 16.0), 2.20 - 0.085 * cos(TAU * i / 16.0) - 0.085, -0.845))
		k.tube("iron", r, 0.013, 6)
		k.lathe_z("iron", Vector3(s * 0.62, 2.20, -0.862), 0.030, 0.026, 10)
	k.sol_box(-1.05, 0.8, -1.12, 1.05, 2.76, -0.86)


## a log a in thickness with its end at `at` and the rest of it behind: one in three is whole, the others have been through the axe
static func _log(k: Cd, at: Vector3, a: float, n: int, turn: float) -> void:
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), at - Vector3(0, 0, 0.5)))
	if n % 3 == 0:
		k.lathe("bark.o", PackedVector2Array([v2(a, 0.0), v2(a, 0.5)]), 9)
		k.pop()
		k.lathe_z("endg", at - Vector3(0, 0, 0.012), a, 0.012, 9)
		return
	var half := PackedVector2Array()
	var t := (0.0 if n % 3 == 1 else PI) + 0.5 * sin(turn)
	a *= 1.18
	for i in 8:
		half.append(Vector2.from_angle(t + PI * i / 7.0) * a * (1.0 + 0.05 * sin(i * 2.0 + turn)))
	var o := Vector2.from_angle(t + PI * 0.5) * a * 0.42      # (its heart lies beside the middle of the place it takes up)
	var rows: Array = []
	for y: float in [0.0, 0.5]:
		var row := PackedVector3Array()
		for q in half:
			row.append(Vector3(q.x - o.x, y, q.y - o.y))
		rows.append(row)
	k.sheet("bark.o", rows, false, -1.0, true)
	var p0 := half[0] - o
	var p1 := half[7] - o
	var out := (p0 + p1) * 0.5 - (half[3] - o)
	k.quad("split", Vector3(p0.x, 0.0, p0.y), Vector3(p1.x, 0.0, p1.y), Vector3(p1.x, 0.5, p1.y), Vector3(p0.x, 0.5, p0.y), Vector3(out.x, 0.0, out.y).normalized())
	k.pop()
	var end := PackedVector2Array()
	for q in half:
		end.append(v2(at.x + q.x - o.x, at.y - q.y + o.y))
	k.plate("endg", end, at.z + 0.001)


## What takes the smoke. The arch behind the fire is open and the Chasm draws: but only what is led to it. So a hood of brick and lime stands out over every fire on a
## beam and four brackets, open to the arch behind; the day comes in below it and the smoke goes out above. Like everything over the line it is black, and has a shine
const HOOD := [[2.86, 1.95, 1.46], [3.10, 1.93, 1.42], [3.35, 1.85, 1.32], [3.60, 1.73, 1.17], [3.85, 1.57, 1.00], [4.10, 1.38, 0.83], [4.40, 1.13, 0.67], [4.70, 0.92, 0.55], [5.00, 0.76, 0.48], [5.30, 0.67, 0.44], [5.70, 0.62, 0.42]]


static func _hood(k: Cd, j: int) -> void:
	for s: float in [-1.0, 1.0]:
		for q: Array in [[1.98, 2.20, 0.42], [2.20, 2.42, 0.86], [2.42, 2.62, 1.30]]:
			k.bx("old.h", s * 1.97 - 0.14, q[0], -0.02, s * 1.97 + 0.14, q[1], q[2], 0.018, "n")
		k.bx("oak.d", s * 1.97 - 0.11, 2.62, -0.02, s * 1.97 + 0.11, 2.87, 1.34, 0.010, "n")
	k.bx("oak.d", -2.20, 2.60, 1.30, 2.20, 2.88, 1.56, 0.014)
	# the tiles it is called by, once more, in one row over the beam
	k.bx(TILES[j], -1.99, 2.87, 1.30, 1.99, 3.07, 1.49, 0.006, "bn")
	for side: float in [1.0, -1.0]:
		var rows: Array = []
		for q: Array in HOOD:
			var w: float = float(q[1]) - (0.0 if side > 0.0 else 0.07)
			var d: float = float(q[2]) - (0.0 if side > 0.0 else 0.07)
			var c := minf(0.22, d * 0.45)
			var row := PackedVector3Array([Vector3(-w, q[0], -0.02), Vector3(-w, q[0], (d - c) * 0.5), Vector3(-w, q[0], d - c)])
			for i in range(1, 5):
				var a := PI * 0.5 * i / 5.0
				row.append(Vector3(-w + c - c * cos(a), q[0], d - c + c * sin(a)))
			for i in 7:
				row.append(Vector3(lerpf(-w + c, w - c, i / 6.0), q[0], d))
			for i in range(1, 5):
				var a := PI * 0.5 * i / 5.0
				row.append(Vector3(w - c + c * sin(a), q[0], d - c + c * cos(a)))
			row.append_array(PackedVector3Array([Vector3(w, q[0], d - c), Vector3(w, q[0], (d - c) * 0.5), Vector3(w, q[0], -0.02)]))
			rows.append(row)
		k.sheet("kit.h" if side > 0.0 else "kit.v", rows, false, side, true)
	# its lip, seen from below
	k.band("kit.v", Cd.rect2(-1.99, -0.02, 1.99, 1.49), Cd.rect2(-1.87, -0.03, 1.87, 1.38), 2.865, false)
	# what hangs from the beam, by who works there
	k.tube("iron", PackedVector3Array([Vector3(-1.72, 2.66, 1.61), Vector3(1.72, 2.66, 1.61)]), 0.011, 6, true)
	for x: float in [-1.70, -0.57, 0.57, 1.70]:
		k.tube("iron", PackedVector3Array([Vector3(x, 2.70, 1.55), Vector3(x, 2.70, 1.61), Vector3(x, 2.64, 1.61)]), 0.009, 5, true)
	for i in 7:
		if (i * 3 + j) % 5 == 4:
			continue
		var x := -1.50 + 0.50 * i + 0.07 * sin(i * 5.0 + j)
		k.put(_tool(k, (i + j * 2) % 5), Transform3D(Basis(Vector3.UP, 0.25 * sin(i * 2.3 + j)) * Basis(Vector3(0, 0, 1), 0.03 * sin(i * 3.1 + j)), Vector3(x, 2.65, 1.61)))


## What hangs on the front of a hood, where it is warm and dry and nobody else reaches: what is wanted there twice a year. (The hood leans back; so does all that lies on it)
static func _over(k: Cd, j: int) -> void:
	k.push(Transform3D(Basis(Vector3.RIGHT, -atan2(1.42 - 1.17, 0.5)), Vector3(0.0, 3.10, 1.425)))
	match j:
		0:      # lids, each a hand smaller than the last
			var x := -1.42
			for i in 6:
				var r := 0.285 * pow(0.86, i)
				k.push(Transform3D(Basis.IDENTITY, Vector3(x + r, 0.47 - r, 0.004)))
				k.lathe_z("iron", Vector3(0, r + 0.030, 0.008), 0.010, 0.016, 8)
				k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
				k.lathe("copp.k", PackedVector2Array([v2(r, 0.0), v2(r, 0.010), v2(r * 0.96, 0.016), v2(r * 0.62, 0.034), v2(r * 0.12, 0.046), v2(0.0, 0.046)]), 30)
				k.pop()
				k.tube("iron", PackedVector3Array([Vector3(0, -r * 0.34, 0.040), Vector3(0, -r * 0.28, 0.072), Vector3(0, r * 0.28, 0.072), Vector3(0, r * 0.34, 0.040)]), 0.007, 6, true)
				k.tube("iron", PackedVector3Array([Vector3(0, r * 0.96, 0.014), Vector3(0, r + 0.034, 0.020)]), 0.0035, 5)
				k.pop()
				x += r * 2.0 + 0.085
		1:      # four spits, the longest at the bottom
			for s: float in [-1.0, 1.0]:
				k.bx("oak.d", s * 1.05 - 0.035, 0.03, 0.0, s * 1.05 + 0.035, 0.64, 0.045, 0.004)
				for i in 4:
					k.tube("iron", PackedVector3Array([Vector3(s * 1.05, 0.10 + 0.15 * i, 0.04), Vector3(s * 1.05, 0.085 + 0.15 * i, 0.10), Vector3(s * 1.05, 0.125 + 0.15 * i, 0.115)]), 0.006, 5, true)
			for i in 4:
				var L := 1.62 - 0.14 * i
				var y := 0.108 + 0.15 * i
				k.tube("fe", PackedVector3Array([Vector3(-L, y, 0.088), Vector3(-L + 0.10, y, 0.088), Vector3(L - 0.22, y, 0.088), Vector3(L, y, 0.088)]), [0.002, 0.009, 0.010, 0.010], 6, true)
				k.tube("iron", PackedVector3Array([Vector3(L, y, 0.088), Vector3(L, y - 0.075, 0.088), Vector3(L + 0.09, y - 0.075, 0.088)]), 0.008, 6, true)
		2:      # moulds: whatever is turned out of one of these has had a crown put on it by a coppersmith
			for i in 7:
				var r: float = [0.10, 0.125, 0.15, 0.185, 0.15, 0.125, 0.10][i]
				k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-1.26 + 0.42 * i, 0.30, 0.0)))
				var rows: Array = []
				for q: Array in [[1.0, 0.0], [1.02, 0.02], [0.98, 0.30], [0.80, 0.56], [0.52, 0.68], [0.26, 0.62], [0.10, 0.48]]:
					var row := PackedVector3Array()
					for a in 49:
						var t := TAU * a / 48.0
						var R: float = r * q[0] * (1.0 + 0.055 * cos(t * (12.0 if i % 2 == 0 else 8.0)) * smoothstep(0.0, 0.3, q[1]))
						row.append(Vector3(cos(t) * R, r * q[1], sin(t) * R))
					rows.append(row)
				k.sheet("copp.k", rows, true, -1.0, true)
				k.pop()
				k.lathe_z("iron", Vector3(-1.26 + 0.42 * i, 0.30 + r + 0.022, 0.008), 0.008, 0.014, 8)
		3:      # the paddle for the cauldron, and the one before it
			for s: float in [-1.0, 1.0]:
				for i in 2:
					k.tube("iron", PackedVector3Array([Vector3(s * 0.80, 0.18 + 0.20 * i, 0.0), Vector3(s * 0.80, 0.165 + 0.20 * i, 0.06), Vector3(s * 0.80, 0.205 + 0.20 * i, 0.075)]), 0.007, 5, true)
			for i in 2:
				var y := 0.195 + 0.20 * i
				k.tube("wal.p" if i == 0 else "burnt", PackedVector3Array([Vector3(1.32 - 0.30 * i, y, 0.045), Vector3(-0.92, y, 0.045)]), 0.017, 7, true)
				k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, y, 0.036)))
				k.prism("wal.p" if i == 0 else "burnt", PackedVector2Array([v2(-0.90, -0.02), v2(-1.00, -0.075), v2(-1.36 + 0.10 * i, -0.070), v2(-1.40 + 0.12 * i, 0.0), v2(-1.36 + 0.10 * i, 0.070), v2(-1.00, 0.075), v2(-0.90, 0.02)]), 0.0, 0.020, {})
				k.pop()
	k.pop()


## what a fire is kept with: between the first and the second a tub for the ash, a rake and a shovel; and by the long tables what the cooks let fall
static func _tending(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(19.0, 0, -14.3)))
	k.push(Transform3D(Basis(Vector3.UP, 0.3), Vector3(-0.05, 0.0, 1.24)))
	k.lathe("iron", PackedVector2Array([v2(0.0, 0.0), v2(0.225, 0.0), v2(0.235, 0.02), v2(0.285, 0.40), v2(0.292, 0.415), v2(0.276, 0.415), v2(0.262, 0.30)]), 24)
	k.lathe("ash", PackedVector2Array([v2(0.266, 0.33), v2(0.19, 0.385), v2(0.08, 0.435), v2(0.0, 0.45)]), 20)
	for i in 14:
		k.push(Transform3D(Basis(Vector3.UP, i * 1.7) * Basis(Vector3.RIGHT, 0.5 * sin(i * 3.0)), Vector3(cos(i * 2.4) * 0.05 * sqrt(i + 0.6), 0.440 - 0.0058 * i, sin(i * 2.4) * 0.05 * sqrt(i + 0.6))))
		k.bx("burnt" if i % 3 else "ash", -0.026, -0.012, -0.018, 0.030, 0.014, 0.020, 0.008, "b")
		k.pop()
	for s: float in [-1.0, 1.0]:
		var ear := PackedVector3Array()
		for i in 11:
			var a := PI * i / 10.0
			ear.append(Vector3(s * (0.284 + 0.055 * sin(a)), 0.36 - 0.012 * sin(a), 0.075 * cos(a)))
		k.tube("iron", ear, 0.010, 6, true)
	k.sol_cyl(Vector3.ZERO, 0.28, 0.42)
	k.pop()
	# (they lean in the corner, head up, as nobody wants a hot one against the leg)
	for q: Array in [[-0.17, 1.30, 0.06, 0], [0.18, 1.18, -0.05, 1]]:
		var foot := Vector3(float(q[0]) + float(q[2]), 0.0, 0.66)
		var head := Vector3(q[0], 1.94, 0.10)
		k.tube("wal.p", PackedVector3Array([foot, foot.lerp(head, 0.80)]), 0.0155, 8, true)
		k.push(Transform3D(Basis(Vector3.RIGHT, -atan2(0.56, 1.94)), foot.lerp(head, 0.79)))
		k.tube("iron", PackedVector3Array([Vector3(0, -0.10, 0), Vector3(0, 0.26, 0)]), 0.019, 8, true)
		if int(q[3]) == 0:
			k.bx("iron", -0.17, 0.25, -0.005, 0.17, 0.275, 0.11, 0.003)
		else:
			k.taper("iron", Cd.rect2(-0.115, -0.010, 0.115, 0.006), 0.24, Cd.rect2(-0.135, -0.022, 0.135, -0.014), 0.56, {"bot": true, "top": true})
			for s: float in [-1.0, 1.0]:
				k.bx("iron", s * 0.118 - 0.004, 0.24, -0.012, s * 0.118 + 0.004, 0.50, 0.045, 0.002)
		k.pop()
	k.lathe_at("ash", v2(0.12, 0.74), PackedVector2Array([v2(0.27, 0.001), v2(0.15, 0.010), v2(0.0, 0.014)]), 14)
	k.pop()
	# peel: a flat basket of it, and round the basket what missed
	for q: Array in [[-1.72, -2.90, 0.37, 6], [6.15, -3.25, 0.31, 21]]:
		k.push(Transform3D(Basis(Vector3.UP, float(q[3])), Vector3(q[0], 0.0, q[1])))
		var r: float = q[2]
		k.lathe("wick", PackedVector2Array([v2(0.0, 0.0), v2(r * 0.80, 0.0), v2(r * 0.94, 0.07), v2(r, 0.15), v2(r * 0.95, 0.15), v2(r * 0.86, 0.09)]), 20)
		var rim := Cd.lay3(Cd.ring(20, r * 0.985), 0.152)
		rim.append(rim[0])
		k.tube("straw", rim, 0.012, 5)
		k.lathe("food.leaf", PackedVector2Array([v2(r * 0.90, 0.10), v2(r * 0.5, 0.15), v2(0.0, 0.175)]), 14)
		var rng := RandomNumberGenerator.new()
		rng.seed = int(q[3])
		for i in 118:
			var a := i * 2.39996
			var in_ := i < 92
			var d := r * 0.90 * sqrt((i + 0.5) / 92.0) if in_ else r * (1.08 + pow(rng.randf(), 2.0) * 1.5)
			var y := 0.182 - 0.075 * pow(d / (r * 0.9), 2.0) + rng.randf() * 0.022 if in_ else 0.004
			var tip := Basis(Vector3(cos(a * 3.0), 0, sin(a * 3.0)), rng.randf_range(-0.9, 0.9) if in_ else rng.randf_range(-0.10, 0.10))
			k.put(_peel(k, (i * 7 + int(i / 5)) % 4), Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * tip, Vector3(cos(a) * d, y, sin(a) * d)))
		k.sol_cyl(Vector3.ZERO, r * 0.96, 0.16)
		k.pop()


## what one takes off an onion, a root, a gourd, and what one takes off a cabbage: thin, and it curls as it dries
static func _peel(k: Cd, j: int) -> String:
	var nm := "peel_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 9.0)
	var turn: float = [1.7, 3.9, 2.6, 1.2][j]
	var R: float = [0.034, 0.021, 0.034, 0.046][j]
	var wide: float = [0.044, 0.011, 0.017, 0.052][j]
	var rows: Array = []
	for s in 3:
		var row := PackedVector3Array()
		for i in 8:
			var t := i / 7.0
			var a := turn * (t - 0.5)
			var w := wide * (0.35 + 0.65 * sin(PI * clampf(t * 0.94 + 0.03, 0.0, 1.0)))
			row.append(Vector3(sin(a) * R, R * (1.0 - cos(a)) * 0.75 + 0.003 * absf(s - 1.0), w * (s - 1.0) * 0.5 + 0.010 * t * turn))
		rows.append(row)
	p.sheet(["food.onion2", "food.ricew", "food.diced", "food.leaf"][j], rows, false, 1.0, true)
	return nm


## a skimmer, a ladle, a fork for joints, a scoop, tongs: they hang by a hook, their business end down
static func _tool(k: Cd, j: int) -> String:
	var nm := "hearth_tool_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 26.0)
	var L: float = [0.52, 0.46, 0.58, 0.40, 0.48][j]
	p.tube("iron", PackedVector3Array([Vector3(0, 0.018, 0.0), Vector3(0, 0.022, 0.013), Vector3(0, 0.0, 0.020), Vector3(0, -0.04, 0.010), Vector3(0, -L, 0.004)]), [0.005, 0.005, 0.006, 0.0065, 0.007], 6, true)
	match j:
		0:
			p.push(Transform3D(Basis.IDENTITY, Vector3(0, -L - 0.075, 0.0)))
			p.lathe_z("copp.k", Vector3(0, 0, 0.012), 0.080, 0.008, 18)
			for i in 9:
				p.lathe_z("void", Vector3(cos(i * 2.4) * 0.020 * sqrt(i + 0.3), sin(i * 2.4) * 0.020 * sqrt(i + 0.3), 0.0135), 0.0052, 0.001, 6)
			p.pop()
		1:
			p.push(Transform3D(Basis(Vector3(1, 0, 0), 1.25), Vector3(0, -L - 0.035, 0.03)))
			p.lathe("tin", PackedVector2Array([v2(0.0, -0.045), v2(0.034, -0.038), v2(0.055, -0.014), v2(0.060, 0.010), v2(0.055, 0.010), v2(0.044, -0.014), v2(0.0, -0.032)]), 16)
			p.pop()
		2:
			for s: float in [-1.0, 1.0]:
				p.tube("iron", PackedVector3Array([Vector3(0, -L + 0.01, 0.004), Vector3(s * 0.026, -L - 0.02, 0.004), Vector3(s * 0.026, -L - 0.13, 0.010)]), [0.006, 0.006, 0.002], 6, true)
		3:
			p.taper("tin", Cd.rect2(-0.050, -0.006, 0.050, 0.030), -L - 0.13, Cd.rect2(-0.036, -0.006, 0.036, 0.010), -L, {"bot": true})
		_:
			for s: float in [-1.0, 1.0]:
				p.tube("iron", PackedVector3Array([Vector3(0, -0.10, 0.006), Vector3(s * 0.030, -0.20, 0.006), Vector3(s * 0.022, -L - 0.04, 0.006)]), 0.0055, 6, true)
	return nm


## the third fire is the one the others are lit from: it burns in a basket of iron bars as long as a man, on two dogs with their heads turned away
static func _basket(k: Cd) -> void:
	for y: float in [0.98, 1.22, 1.46]:
		k.tube("iron", PackedVector3Array([Vector3(-1.12, y, 0.30), Vector3(-1.02, y, 0.46), Vector3(-0.60, y, 0.60), Vector3(0.0, y, 0.65), Vector3(0.60, y, 0.60), Vector3(1.02, y, 0.46), Vector3(1.12, y, 0.30)]), 0.016, 6, true)
	for i in 11:
		var u := -1.0 + 0.2 * i
		var zz := 0.65 - 0.19 * pow(absf(u), 2.4)
		k.tube("iron", PackedVector3Array([Vector3(u * 1.02, 0.80, zz - 0.03), Vector3(u * 1.02, 1.50 + 0.05 * (i % 2), zz + 0.012)]), 0.012, 6, true)
	for s: float in [-1.0, 1.0]:      # the dogs: a foot, a neck and a ring
		k.tube("iron", PackedVector3Array([Vector3(s * 1.22, 0.80, 0.78), Vector3(s * 1.18, 0.98, 0.70), Vector3(s * 1.18, 1.62, 0.66), Vector3(s * 1.26, 1.80, 0.72)]), [0.040, 0.032, 0.028, 0.022], 9, true)
		k.tube("iron", PackedVector3Array([Vector3(s * 1.18, 0.92, 0.68), Vector3(s * 1.12, 0.90, -0.60)]), 0.026, 7, true)
		var r := PackedVector3Array()
		for i in 19:
			r.append(Vector3(s * (1.33 + 0.075 * cos(TAU * i / 18.0)), 1.80 + 0.075 * sin(TAU * i / 18.0), 0.735))
		k.tube("brass", r, 0.013, 7)


## a cauldron on a hook
static func _cauldron(k: Cd, r: float) -> String:
	var nm := "cauldron_%d" % int(r * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	var h := r * 1.35
	p.lathe("iron", PackedVector2Array([v2(0.0, -h), v2(r * 0.55, -h * 0.94), v2(r * 0.92, -h * 0.62), v2(r, -h * 0.30), v2(r * 0.93, -h * 0.05), v2(r * 1.02, 0.0), v2(r * 0.98, 0.012), v2(r * 0.90, -0.004), v2(r * 0.88, -h * 0.16)]), 26)
	p.lathe("food.soup", PackedVector2Array([v2(r * 0.90, -h * 0.15), v2(0.0, -h * 0.15)]), 18)
	var l := PackedVector3Array()
	for j in 13:
		var a := PI * j / 12.0
		l.append(Vector3(cos(a) * r * 0.99, sin(a) * r * 1.05, 0))
	p.tube("iron", l, 0.013, 7)
	return nm


static func _three(z: Node3D, k: Cd) -> void:
	k.tube("iron", PackedVector3Array([Vector3(-1.72, 2.92, -0.10), Vector3(1.72, 2.92, -0.10)]), 0.038, 9, true)
	for s: float in [-1.0, 1.0]:
		k.bx("iron", s * 1.62 - 0.035, 0.80, -0.14, s * 1.62 + 0.035, 2.95, -0.06, 0.006)
	for j in 3:
		var x := -0.92 + 0.92 * j
		var y: float = [2.02, 2.12, 1.98][j]
		var r: float = [0.34, 0.42, 0.30][j]
		k.put(_cauldron(k, r), Transform3D(Basis(Vector3.UP, 0.3 * j), Vector3(x, y, -0.10)))
		k.tube("iron", PackedVector3Array([Vector3(x, y + r * 1.05, -0.10), Vector3(x, 2.92, -0.10)]), 0.012, 6)
		Garden.steam(z, k.xf * Vector3(x, y + 0.05, -0.10), 0.20, {"n": 14, "size": 0.55, "up": 0.55, "a": 0.10, "life": 3.6})


## the porridge, at the end of the long table: whoever has nothing else to do is given the ladle (tools/places.py 'fires', the sixth)
static func _spit(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		k.tube("iron", PackedVector3Array([Vector3(s * 1.42, 0.80, 0.18), Vector3(s * 1.42, 1.62, -0.10), Vector3(s * 1.42, 0.80, -0.38)]), 0.022, 7)
	var m := Cd.new()
	m.tube("iron", PackedVector3Array([Vector3(-1.62, 0, 0), Vector3(2.03, 0, 0)]), 0.017, 8, true)      # (it reaches as far as the gap between this fire and the next: there stands the boy who turns it)
	for j in 6:
		var x := -0.98 + 0.39 * j
		m.push(Transform3D(Basis(Vector3.RIGHT, 1.9 * j) * Basis.from_scale(Vector3(-1.0 if j % 2 else 1.0, 1, 1)).orthonormalized(), Vector3(x, 0.0, 0)))
		_roast(m, j)
		m.pop()
	m.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(1.99, 0, 0)))
	m.put(m.wheel_part("iron", 6, 0.10), Transform3D(Basis.IDENTITY.scaled(Vector3(0.27, 0.27, 0.4)), Vector3.ZERO))
	m.tube("oak", PackedVector3Array([Vector3(0.0, 0.25, -0.02), Vector3(0.0, 0.25, 0.13)]), 0.013, 8, true)
	m.pop()
	var at := k.xf * Transform3D(Basis.IDENTITY, Vector3(0, 1.64, -0.10))
	var spit: Node3D = z.mover("Spit", m, at)
	var turn := [0.0]
	z.tick(func(dt: float) -> void:
		turn[0] = fmod(float(turn[0]) + dt * 0.55, TAU)
		spit.basis = at.basis * Basis(Vector3.RIGHT, turn[0]))
	k.bx("iron", -1.15, 0.805, 0.42, 1.15, 0.835, 0.72, 0.004)      # (what drips is worth more than what does not)


## one of six on the spit, along x: a haunch with its shank, a rolled piece tied with cord, a bird with its legs trussed
static func _roast(m: Cd, j: int) -> void:
	var s := 1.0 + 0.10 * sin(j * 2.7)
	match [0, 1, 2, 1, 0, 2][j]:
		0:
			var rows: Array = []
			for q: Array in [[-0.150, 0.012, 0.0], [-0.135, 0.066, 0.0], [-0.085, 0.108, 0.006], [-0.020, 0.112, 0.010], [0.045, 0.086, 0.008], [0.100, 0.052, 0.002], [0.135, 0.030, -0.004], [0.150, 0.022, -0.006]]:
				var row := PackedVector3Array()
				for i in 17:
					var a := TAU * i / 16.0
					row.append(Vector3(q[0], float(q[2]) + cos(a) * float(q[1]) * (0.88 + 0.08 * cos(a * 2.0 + j)), sin(a) * float(q[1]) * (1.10 + 0.05 * sin(a * 3.0))) * s)
				rows.append(row)
			m.sheet("food.roast2", rows, true, 1.0)
			m.tube("food.egg", PackedVector3Array([Vector3(0.140, -0.004, 0.0) * s, Vector3(0.182, -0.014, 0.0) * s, Vector3(0.196, -0.012, 0.0) * s]), [0.013, 0.011, 0.017], 8, true)
		1:
			var prof := PackedVector2Array([v2(0.0, -0.150)])
			for i in 21:      # (the cord cuts in)
				var t := i / 20.0
				prof.append(v2((0.090 if i > 0 and i < 20 else 0.060) * (1.0 - 0.13 * pow(absf(cos(t * PI * 5.0)), 10.0)) * s, -0.150 + 0.30 * t))
			prof.append(v2(0.0, 0.150))
			m.push(Transform3D(Basis(Vector3(0, 0, 1), -PI * 0.5), Vector3.ZERO))
			m.lathe("food.roast2", prof, 18)
			for i in 6:
				m.lathe("rope", PackedVector2Array([v2(0.0800 * s, -0.1530 + 0.06 * i), v2(0.0845 * s, -0.1500 + 0.06 * i), v2(0.0800 * s, -0.1470 + 0.06 * i)]), 18)
			m.pop()
			m.tube("rope", PackedVector3Array([Vector3(-0.15, 0.055, 0.0), Vector3(-0.146, 0.089, 0.0) * s, Vector3(0.146, 0.089, 0.0) * s, Vector3(0.15, 0.055, 0.0)]), 0.0032, 5)
		2:
			m.push(Transform3D(Basis.from_scale(Vector3(1.34, 0.96, 1.0)), Vector3.ZERO))
			m.ball("food.roast2", Vector3(-0.012, 0, 0), 0.092 * s, 16, 1.0)
			m.pop()
			for e: float in [-1.0, 1.0]:
				m.tube("food.roast2", PackedVector3Array([Vector3(0.010, 0.030, e * 0.072), Vector3(0.076, 0.046, e * 0.072), Vector3(0.118, 0.020, e * 0.046), Vector3(0.152, 0.004, e * 0.018)]), [0.034, 0.036, 0.018, 0.010], 9, true)
				m.tube("food.roast2", PackedVector3Array([Vector3(-0.080, 0.022, e * 0.062), Vector3(-0.030, 0.012, e * 0.096), Vector3(0.022, 0.000, e * 0.088)]), [0.020, 0.018, 0.010], 8, true)
			m.tube("rope", PackedVector3Array([Vector3(0.140, 0.006, -0.026), Vector3(0.146, 0.018, 0.0), Vector3(0.140, 0.006, 0.026), Vector3(0.136, -0.010, 0.0), Vector3(0.140, 0.006, -0.026)]), 0.003, 5)


static func _boiler(z: Node3D, k: Cd) -> void:
	for j in 3:      # on three stones, with an iron ring laid over them
		var a := TAU * j / 3.0 + 0.5
		k.push(Transform3D(Basis(Vector3.UP, -a + 0.2 * j), Vector3(cos(a) * 0.60, 0.80, -0.10 + sin(a) * 0.60)))
		k.taper("old.d", Cd.rect2(-0.19, -0.17, 0.19, 0.17), 0.0, Cd.rect2(-0.15, -0.14, 0.13, 0.13), 0.625, {})
		k.pop()
	var ring := PackedVector3Array()
	for i in 25:
		ring.append(Vector3(cos(TAU * i / 24.0) * 0.52, 1.435, -0.10 + sin(TAU * i / 24.0) * 0.52))
	k.tube("iron", ring, 0.020, 7)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.38, -0.10)))
	k.lathe("copp.k", PackedVector2Array([v2(0.0, 0.0), v2(0.40, 0.02), v2(0.60, 0.16), v2(0.68, 0.42), v2(0.66, 0.74), v2(0.52, 0.98), v2(0.36, 1.08), v2(0.34, 1.14), v2(0.38, 1.16), v2(0.36, 1.19), v2(0.20, 1.29), v2(0.05, 1.33), v2(0.04, 1.40), v2(0.0, 1.42)]), 56)
	k.tube("brass", PackedVector3Array([Vector3(0, 0.14, 0.52), Vector3(0, 0.12, 0.86), Vector3(0, 0.05, 0.88)]), 0.022, 9, true)
	k.tube("brass", PackedVector3Array([Vector3(-0.07, 0.17, 0.74), Vector3(0.07, 0.17, 0.74)]), 0.012, 7, true)
	k.pop()
	Garden.steam(z, k.xf * Vector3(0, 2.75, -0.10), 0.12, {"n": 14, "size": 0.6, "up": 0.7, "a": 0.10, "life": 3.6})


## where the sauces are made: a slab with seven holes, a little fire in each and a pan on it, in order
static func _small(z: Node3D, k: Cd) -> void:
	k.bx("old.p", -1.62, 0.90, -0.55, 1.62, 1.00, 0.62, 0.02)
	for x: float in [-1.5, -0.5, 0.5, 1.5]:
		k.bx("old.d", x - 0.09, 0.80, -0.50, x + 0.09, 0.90, 0.56, 0.01, "tb")
	for j in 7:
		var x := -1.32 + 0.44 * j
		k.lathe_at("g.ember", v2(x, 0.26), PackedVector2Array([v2(0.115, 1.003), v2(0.0, 1.006)]), 12)
		k.put(flames(k, 0.20, 0.17), Transform3D(Basis.IDENTITY, Vector3(x, 1.0, 0.26)))
		var r := 0.085 + 0.012 * j
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, 1.085, 0.26)))
		for a: float in [0.3, 2.4, 4.5]:
			k.tube("iron", PackedVector3Array([Vector3(cos(a) * 0.14, -0.083, sin(a) * 0.14), Vector3(cos(a) * 0.05, -0.002, sin(a) * 0.05)]), 0.006, 5)
		k.lathe("copp.k", PackedVector2Array([v2(0.0, 0.0), v2(r * 0.94, 0.0), v2(r, 0.010), v2(r * 1.04, 0.080 + 0.006 * j), v2(r * 0.98, 0.080 + 0.006 * j), v2(r * 0.94, 0.012), v2(0.0, 0.008)]), 20)
		k.tube("iron", PackedVector3Array([Vector3(0, 0.07, r * 0.98), Vector3(0, 0.115, r + 0.26)]), 0.007, 6, true)
		k.pop()


# ------------------------------------------------------------------ the brook
## it comes out of the block the little fire stands on, runs down the middle of the table, falls into a tank and goes on under a slit in the floor to the third
## fire, and out beneath it
static func _brook(z: Node3D) -> void:
	var k: Cd = z.k
	const HW := 0.85      # half the table
	const CW := 0.20      # half the channel
	# the table: eight slabs end to end, on blocks
	for s: float in [-1.0, 1.0]:
		for j in 8:
			var a := lerpf(T0, T1, j / 8.0)
			var b := lerpf(T0, T1, (j + 1) / 8.0)
			k.bx("slab", a + 0.002, TOP - 0.15, minf(s * CW, s * HW) + AXIS, b - 0.002, TOP, maxf(s * CW, s * HW) + AXIS, 0.008)
		k.bx("old.d", T0, TOP - 0.26, minf(s * CW, s * (CW + 0.10)) + AXIS, T1, TOP - 0.149, maxf(s * CW, s * (CW + 0.10)) + AXIS, 0.0, "t")
	k.quad("slab", Vector3(T0, TOP - 0.17, AXIS - CW), Vector3(T1, TOP - 0.17, AXIS - CW), Vector3(T1, TOP - 0.17, AXIS + CW), Vector3(T0, TOP - 0.17, AXIS + CW), Vector3.UP)
	k.quad("old.d", Vector3(T0, TOP - 0.26, AXIS - 0.3), Vector3(T1, TOP - 0.26, AXIS - 0.3), Vector3(T1, TOP - 0.26, AXIS + 0.3), Vector3(T0, TOP - 0.26, AXIS + 0.3), Vector3.DOWN)
	k.quad("slab", Vector3(T0, TOP - 0.17, AXIS + CW), Vector3(T1, TOP - 0.17, AXIS + CW), Vector3(T1, TOP - 0.14, AXIS + CW), Vector3(T0, TOP - 0.14, AXIS + CW), Vector3(0, 0, -1))
	k.quad("slab", Vector3(T1, TOP - 0.17, AXIS - CW), Vector3(T0, TOP - 0.17, AXIS - CW), Vector3(T0, TOP - 0.14, AXIS - CW), Vector3(T1, TOP - 0.14, AXIS - CW), Vector3(0, 0, 1))
	Flow.ribbon(k, "wa.clear", PackedVector2Array([v2(T0, AXIS), v2(T1 + 0.01, AXIS)]), CW * 2.0 - 0.004, TOP - 0.045)
	for j in 9:
		var x := lerpf(T0 + 0.35, T1 - 0.35, j / 8.0)
		for s: float in [-0.52, 0.52]:
			k.bx("kit", x - 0.20, 0.0, AXIS + s - 0.22, x + 0.20, TOP - 0.148, AXIS + s + 0.22, 0.025, "tb")
	k.sol_box(T0, 0.0, AXIS - HW, T1, TOP, AXIS + HW)
	for j in 8:      # and under it whatever has come in from the terraces this morning
		var x := lerpf(T0 + 0.35, T1 - 0.35, (j + 0.5) / 8.0)
		for s: float in [-0.52, 0.52]:
			var q: String = ["#food.squash", "plum", "#food.squashg", "pome", "pear", "#food.squashb", "orange", "green"][(j + (3 if s > 0.0 else 0)) % 8]
			if q.begins_with("#"):
				k.put(Shed.gourds(k, q.substr(1), 8, 1.05), Transform3D(Basis(Vector3.UP, j * 1.7 + s), Vector3(x, 0.0, AXIS + s)))
				k.sol_cyl(Vector3(x, 0.0, AXIS + s), 0.44, 0.3)
			else:
				for e: float in [-0.44, 0.44]:
					k.put(Shed.basket(k, q, 0.30), Transform3D(Basis(Vector3.UP, j + e), Vector3(x + e, 0.0, AXIS + s)))
	var trout := k.piece("trout", 22.0)
	var rows: Array = []
	for q: Array in [[-0.120, 0.004, 0.005], [-0.105, 0.012, 0.016], [-0.070, 0.019, 0.028], [-0.020, 0.021, 0.033], [0.040, 0.016, 0.026], [0.090, 0.008, 0.014], [0.108, 0.005, 0.012], [0.135, 0.002, 0.030]]:
		var ring := PackedVector3Array()
		for j in 11:
			var a := TAU * j / 10.0
			ring.append(Vector3(cos(a) * float(q[1]), sin(a) * float(q[2]), q[0]))
		rows.append(ring)
	trout.sheet("fish", rows, false, 1.0)
	trout.sheet("fish", [PackedVector3Array([Vector3(0, 0.031, -0.030), Vector3(0, 0.029, 0.03)]), PackedVector3Array([Vector3(0, 0.048, 0.0), Vector3(0, 0.040, 0.038)])], false, 1.0, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	for j in 23:
		k.put("trout", Transform3D(Basis(Vector3.UP, PI * 0.5 + rng.randf_range(-0.12, 0.12)).scaled(Vector3.ONE * rng.randf_range(0.8, 1.3)), Vector3(lerpf(T0 + 0.6, T1 - 0.5, (j + rng.randf_range(0.1, 0.9)) / 23.0), TOP - 0.112, AXIS + rng.randf_range(-0.11, 0.11))))
	k.put(Cats.cat(k, "sits", 3), Transform3D(Basis(Vector3.UP, PI + 0.3), Vector3(T1 - 0.62, TOP, AXIS + CW + 0.22)))      # (everything comes past here in the end)
	z.thing({"id": "kitchen.cat", "p": Vector3(T1 - 0.62, TOP + 0.2, AXIS + CW + 0.22), "kind": "look", "reach": 2.4})
	# the block at its head, the spout, and the sixth fire
	k.push(Transform3D(Basis.IDENTITY, Vector3(T0 - 0.66, 0, AXIS)))
	k.taper("kit", Cd.rect2(-0.72, -0.86, 0.66, 0.86), 0.0, Cd.rect2(-0.62, -0.72, 0.60, 0.72), 1.12, {"top": false})
	k.prism("old.d", Cd.rect2(-0.68, -0.78, 0.66, 0.78), 1.12, 1.22, {"ch": 0.02, "bot": true})
	k.sol_box(-0.7, 0.0, -0.8, 0.66, 1.22, 0.8)
	# (on the side toward the door: the hole its ashes are raked out of, and the rail for the cloths)
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.RIGHT, -0.089), Vector3(-0.722, 0.0, 0.0)))
	k.bx("old.d", -0.36, 0.10, 0.0, 0.36, 0.60, 0.030, 0.012, "n")
	k.bx("iron", -0.255, 0.165, 0.02, 0.255, 0.525, 0.048, 0.006, "n")
	for y: float in [0.23, 0.45]:
		k.bx("iron", -0.27, y, 0.046, 0.16, y + 0.032, 0.056, 0.004, "n")
		k.lathe_z("iron", Vector3(0.10, y + 0.016, 0.056), 0.011, 0.007, 10)
	k.tube("iron", PackedVector3Array([Vector3(0.19, 0.40, 0.050), Vector3(0.19, 0.39, 0.085), Vector3(0.19, 0.31, 0.090), Vector3(0.19, 0.30, 0.050)]), 0.008, 7)
	k.tube("bron", PackedVector3Array([Vector3(-0.66, 0.985, 0.085), Vector3(0.66, 0.985, 0.085)]), 0.011, 9, true)
	for x: float in [-0.62, 0.0, 0.62]:
		k.tube("bron", PackedVector3Array([Vector3(x, 0.985, 0.085), Vector3(x, 0.985, 0.0)]), 0.008, 7)
	for q: Array in [[-0.44, 0.24, 0.42, "mu.#b9b09c", 1.0], [-0.17, 0.20, 0.33, "mu.#8f8672", 2.4], [0.20, 0.26, 0.47, "mu.#c2b8a2", 4.1], [0.47, 0.17, 0.30, "mu.#6d6455", 5.3]]:
		var c: float = q[0]
		var wide: float = q[1]
		var long: float = q[2]
		var by: float = q[4]
		Parts.cloth(k, str(q[3]), wide, long, 16, 7, func(u: float, v: float) -> Vector3:
			var t := minf(1.0, v * 6.0)
			return Vector3(c + (u - 0.5) * wide * (1.0 - 0.12 * v * sin(by)), 0.997 - 0.012 * t * t - long * v, 0.085 + 0.013 * t + (0.004 + 0.012 * v) * sin(u * 17.0 + by) + 0.010 * v * sin(u * 7.0 + by * 2.0)), true, true)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.60, 0.0, 0.0)))
	k.lathe_z("bron", Vector3(0, TOP + 0.15, 0.0), 0.080, 0.03, 20)
	k.tube("bron", PackedVector3Array([Vector3(0, TOP + 0.15, 0.0), Vector3(0, TOP + 0.14, 0.15)]), [0.038, 0.034], 12)
	k.pop()
	k.lathe_at("ash", v2(-0.05, 0.0), PackedVector2Array([v2(0.17, 1.222), v2(0.10, 1.245), v2(0.0, 1.25)]), 14)
	for i in 5:
		k.ball("g.ember", Vector3(-0.05 + 0.05 * cos(i * 1.4), 1.25, 0.05 * sin(i * 1.4)), 0.022, 6, 0.8)
	k.put(flames(k, 0.17, 0.20), Transform3D(Basis.IDENTITY, Vector3(-0.05, 1.24, 0.0)))
	for a: float in [0.4, 2.5, 4.6]:
		k.tube("iron", PackedVector3Array([Vector3(-0.05 + cos(a) * 0.17, 1.22, sin(a) * 0.17), Vector3(-0.05 + cos(a) * 0.06, 1.42, sin(a) * 0.06)]), 0.007, 6)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.05, 1.42, 0.0)))
	k.lathe("silv", PackedVector2Array([v2(0.0, 0.0), v2(0.070, 0.0), v2(0.082, 0.012), v2(0.088, 0.058), v2(0.080, 0.058), v2(0.072, 0.014), v2(0.0, 0.010)]), 20)
	k.tube("wal.p", PackedVector3Array([Vector3(0, 0.05, 0.08), Vector3(0, 0.085, 0.27)]), 0.010, 7, true)
	k.quad("wa.basin", Vector3(-0.055, 0.042, -0.055), Vector3(0.055, 0.042, -0.055), Vector3(0.055, 0.042, 0.055), Vector3(-0.055, 0.042, 0.055), Vector3.UP)
	k.ball("food.egg", Vector3(0.012, 0.040, -0.008), 0.024, 10, 1.25)
	k.pop()
	# a glass of sand, and a chair for whoever watches it
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.42, 1.22, 0.46)))
	for y: float in [0.0, 0.17]:
		k.lathe("brass", PackedVector2Array([v2(0.0, y), v2(0.048, y), v2(0.048, y + 0.010), v2(0.0, y + 0.010)]), 12)
	k.lathe("glass", PackedVector2Array([v2(0.034, 0.010), v2(0.038, 0.040), v2(0.006, 0.090), v2(0.038, 0.140), v2(0.034, 0.170)]), 12)
	k.lathe("sd.#a98a55", PackedVector2Array([v2(0.030, 0.012), v2(0.024, 0.036), v2(0.0, 0.050)]), 10)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, 0.7), Vector3(-0.30, 0.0, 1.16)))
	k.prism("wal.p", Cd.ring(8, 0.20, Vector2.ZERO, PI / 8), 0.62, 0.66, {"ch": 0.006, "bot": true})
	for j in 4:
		var a := TAU * (j + 0.5) / 4.0
		k.tube("wal.p", PackedVector3Array([Vector3(cos(a) * 0.20, 0.0, sin(a) * 0.20), Vector3(cos(a) * 0.12, 0.63, sin(a) * 0.12)]), 0.017, 8)
		var b := a + TAU / 4.0
		k.tube("wal.p", PackedVector3Array([Vector3(cos(a) * 0.174, 0.20, sin(a) * 0.174), Vector3(cos(b) * 0.174, 0.20, sin(b) * 0.174)]), 0.010, 6)
	k.put(Parts.cushion(k, "rd.madder", 0.34, 0.34, 0.06, "wo.#54201a"), Transform3D(Basis.IDENTITY, Vector3(0, 0.66, 0)))
	k.sol_cyl(Vector3.ZERO, 0.20, 0.66)
	k.pop()
	k.pop()
	z.omni(Vector3(T0 - 0.71, 1.62, AXIS), FIRE, 0.55, 3.6, {"nogi": true, "spec": 0.4, "fog": 0.4, "flick": 0.4, "size": 0.05})
	# the tank it falls into, and on to the third fire
	k.push(Transform3D(Basis.IDENTITY, Vector3(T1 + 0.72, 0, AXIS)))
	for q: Array in [[-0.62, -0.80, 0.62, -0.66], [-0.62, 0.66, 0.62, 0.80], [-0.62, -0.66, -0.48, 0.66], [0.48, -0.66, 0.62, 0.66]]:
		k.bx("old.d", q[0], 0.0, q[1], q[2], 0.46, q[3], 0.015, "b")
	k.quad("wa.tank", Vector3(-0.5, 0.36, -0.68), Vector3(0.5, 0.36, -0.68), Vector3(0.5, 0.36, 0.68), Vector3(-0.5, 0.36, 0.68), Vector3.UP)
	k.sol_box(-0.62, 0.0, -0.8, 0.62, 0.46, 0.8)
	k.pop()
	var f := Flow.new()
	f.arc(Vector3(T0 + 0.10, TOP + 0.135, AXIS), Vector3(0.62, 0, 0), TOP - 0.05, 0.030, 0.036, 9, 12, 0.9, 0.10)
	f.sheet(PackedVector3Array([Vector3(T1 + 0.005, TOP - 0.050, AXIS - 0.19), Vector3(T1 + 0.005, TOP - 0.050, AXIS + 0.19)]), Vector3(0.45, 0, 0), 0.36, {"seg": 10, "dense": 0.7, "air": 0.5})
	f.build(z, "Brook", {"rate": 1.0, "opacity": 0.55})
	Flow.foam(z, Vector3(T1 + 0.24, 0.366, AXIS), 0.24)
	var x1 := T1 + 1.34      # a slit in the floor from there on
	for s: float in [-1.0, 1.0]:
		k.bx("old.p", x1, 0.0, minf(s * 0.09, s * 0.24) + AXIS, 17.32, 0.012, maxf(s * 0.09, s * 0.24) + AXIS, 0.004, "b")
	Flow.ribbon(k, "wa.strand", PackedVector2Array([v2(x1, AXIS), v2(17.32, AXIS)]), 0.18, 0.004)
	z.thing({"id": "kitchen.fire.6", "p": Vector3(T0 - 0.71, 1.45, AXIS), "kind": "look"})
	z.thing({"id": "kitchen.brook", "p": Vector3(-6.0, TOP, AXIS), "kind": "look", "reach": 2.4})
	z.thing({"id": "kitchen.trout", "p": Vector3(5.6, TOP, AXIS), "kind": "look", "reach": 2.4})


# ------------------------------------------------------------------ what is on the table
static func _board(z: Node3D) -> void:
	var k: Cd = z.k
	var rng := RandomNumberGenerator.new()
	rng.seed = 28
	# north side, by the fire: eight and twenty spices, from the palest to the blackest
	var hue := ["cfc6b0", "c9b88e", "c4a76c", "bf9650", "b78638", "ad7527", "a2661d", "965818", "8a4b16", "7e4015", "733614", "682e13", "5e2712", "552112", "4d1d11", "461a11", "401810", "3a1710", "34160f", "2e150f", "29140e", "24120d", "1f100c", "1a0e0b", "160d0a", "120b09", "0f0a08", "0c0807"]
	for j in 28:
		var at := Vector3(T0 + 0.35 + 0.215 * j, TOP, AXIS - 0.66)
		k.put(_little(k), Transform3D(Basis.IDENTITY, at))
		k.lathe_at("sd.#" + hue[j], v2(at.x, at.z), PackedVector2Array([v2(0.066, TOP + 0.036), v2(0.040, TOP + 0.054), v2(0.0, TOP + 0.066 + 0.006 * sin(j * 2.0))]), 12)
	z.thing({"id": "kitchen.spices", "p": Vector3(-5.3, TOP + 0.05, AXIS - 0.66), "kind": "look", "reach": 2.0})
	# knives, on a black cloth, from the one that is for a cow to the one that is for a grape
	var over: Array = []      # (it hangs a hand's breadth over the edge)
	for q: Array in [[-0.24, 0.0005], [-0.245, 0.007], [-0.50, 0.0072], [-0.800, 0.0070], [-0.842, 0.0055], [-0.859, -0.008], [-0.866, -0.050], [-0.868, -0.105], [-0.869, -0.165]]:
		var row := PackedVector3Array()
		for i in 57:
			var u := i / 56.0
			var low := maxf(0.0, -float(q[1]) / 0.165)
			row.append(Vector3(lerpf(-1.95, 1.42, u), TOP + float(q[1]) - 0.010 * low * sin(u * 9.0 + 1.0), AXIS + float(q[0]) - low * (0.006 + 0.010 * sin(u * 41.0) + 0.005 * sin(u * 97.0 + 2.0))))
		over.append(row)
	k.sheet("wo.#33343a", over, false, 1.0, true)
	for i in 84:
		var u := (i + 0.5) / 84.0
		var fx := lerpf(-1.94, 1.41, u)
		k.tube("wo.#4a4b52", PackedVector3Array([Vector3(fx, TOP - 0.163 - 0.010 * sin(u * 9.0 + 1.0), AXIS - 0.875 - 0.010 * sin(u * 41.0)), Vector3(fx + 0.004 * sin(i * 2.1), TOP - 0.205, AXIS - 0.874 - 0.010 * sin(u * 41.0))]), 0.0022, 4)
	var x := -1.86
	for j in 31:
		var L := 0.50 * pow(0.955, j)
		var w := 0.060 * pow(0.965, j)
		if j == 11:      # (this one has been put down at the other end, with the ones for grapes)
			k.push(Transform3D(Basis.IDENTITY, Vector3(1.27, TOP + 0.0085, AXIS - 0.27)))
		else:
			k.push(Transform3D(Basis.IDENTITY, Vector3(x + w * 0.5, TOP + 0.0085, AXIS - 0.27)))
		if true:
			k.prism("blade", PackedVector2Array([v2(-w * 0.5, -L * 0.36), v2(-w * 0.5, -L * 0.92), v2(-w * 0.20, -L), v2(w * 0.5, -L * 0.60), v2(w * 0.5, -L * 0.36)]), 0.0, 0.0035, {})
			k.prism("wal.p", Cd.rect2(-w * 0.32, -L * 0.36, w * 0.32, 0.0), -0.001, 0.016, {"ch": 0.004})
			k.pop()
		x += w + 0.045 + 0.016
	z.thing({"id": "kitchen.knives", "p": Vector3(-0.3, TOP + 0.05, AXIS - 0.5), "kind": "look", "reach": 2.0})
	# bread for tomorrow, under its cloth: three by nine
	_cloth(k, Vector3(4.55, TOP, AXIS - 0.51), 9, 3)
	z.thing({"id": "kitchen.dough", "p": Vector3(4.6, TOP + 0.1, AXIS - 0.5), "kind": "look", "reach": 2.0})
	# flour, with a hollow in it, and two hands beside it in the dust
	k.lathe_at("loaf", v2(8.3, AXIS - 0.52), PackedVector2Array([v2(0.34, TOP + 0.001), v2(0.24, TOP + 0.05), v2(0.15, TOP + 0.085), v2(0.09, TOP + 0.075), v2(0.0, TOP + 0.045)]), 24)
	k.put(Shed.basket(k, "onion", 0.22), Transform3D(Basis.IDENTITY, Vector3(9.4, TOP, AXIS - 0.52)))
	k.put(Shed.basket(k, "pome", 0.20), Transform3D(Basis(Vector3.UP, 1.0), Vector3(10.2, TOP, AXIS - 0.52)))
	k.put(Shed.basket(k, "nut", 0.18), Transform3D(Basis(Vector3.UP, 2.0), Vector3(10.85, TOP, AXIS - 0.52)))
	# south side: sixty eggs in sand, standing on their ends. One of them will be chosen
	k.bx("wal.p", T0 + 0.30, TOP, AXIS + 0.26, T0 + 1.46, TOP + 0.075, AXIS + 0.80, 0.008, "b")
	k.quad("dune", Vector3(T0 + 0.325, TOP + 0.076, AXIS + 0.285), Vector3(T0 + 1.435, TOP + 0.076, AXIS + 0.285), Vector3(T0 + 1.435, TOP + 0.076, AXIS + 0.775), Vector3(T0 + 0.325, TOP + 0.076, AXIS + 0.775), Vector3.UP)
	var egg := k.piece("oneegg", 14.0)
	egg.ball("food.egg", Vector3(0, 0.012, 0), 0.0215, 9, 1.32)
	for j in 60:
		if j == 34:
			continue
		k.put("oneegg", Transform3D(Basis(Vector3(cos(j * 2.0), 0, sin(j * 2.0)), 0.10), Vector3(T0 + 0.385 + 0.110 * (j % 10), TOP + 0.078, AXIS + 0.33 + 0.080 * int(j / 10))))
	z.thing({"id": "kitchen.eggs", "p": Vector3(T0 + 0.9, TOP + 0.1, AXIS + 0.52), "kind": "take"})
	for j in 5:      # greens in bunches, roots
		k.put(Shed.basket(k, ["leaf", "root", "leaf", "onion", "leaf"][j], 0.21), Transform3D(Basis(Vector3.UP, j * 1.3), Vector3(-6.2 + 0.62 * j, TOP, AXIS + 0.55)))
	for j in 4:
		k.put(platter(k, ["food.date", "sd.#8a7a5a", "food.root", "food.nut"][j], 0.24), Transform3D(Basis.IDENTITY, Vector3(-2.4 + 0.72 * j, TOP, AXIS + 0.53)))
	for j in 9:      # ladles, in order, on a rail of their own
		var r := 0.030 + 0.007 * j
		k.push(Transform3D(Basis(Vector3.UP, 0.05 * sin(j * 3.0)), Vector3(1.3 + 0.20 * j, TOP + 0.004, AXIS + 0.34)))
		k.tube("ladle", PackedVector3Array([Vector3(0, 0.010, 0.0), Vector3(0, 0.008, 0.30 + 0.01 * j)]), 0.0055, 6, true)
		k.lathe("ladle", PackedVector2Array([v2(0.0, 0.0), v2(r * 0.7, 0.006), v2(r, 0.030), v2(r * 0.92, 0.030), v2(0.0, 0.010)]), 12)
		k.pop()
	_cloth(k, Vector3(5.2, TOP, AXIS + 0.51), 9, 3)
	k.bx("wal.p", 7.6, TOP, AXIS + 0.24, 8.9, TOP + 0.045, AXIS + 0.80, 0.008, "b")      # a board, half an onion
	k.put(Shed.basket(k, "bread", 0.24), Transform3D(Basis.IDENTITY, Vector3(9.6, TOP, AXIS + 0.52)))
	k.put(Shed.basket(k, "root", 0.20), Transform3D(Basis(Vector3.UP, 2.0), Vector3(10.6, TOP, AXIS + 0.52)))
	# four blocks to hew on, each the foot of a tree, bound with iron hoops and in active use
	for j in 4:
		var at := Vector3(-5.6 + 3.7 * j, 0, -12.0)
		k.push(Transform3D(Basis(Vector3.UP, j * 1.1), at))
		k.lathe("wd.#6b5d49", PackedVector2Array([v2(0.53, 0.0), v2(0.49, 0.07), v2(0.46, 0.16), v2(0.455, 0.56), v2(0.445, 0.72), v2(0.44, 0.76)]), 18)
		for hy: float in [0.18, 0.62]:
			var hr := 0.462 if hy < 0.3 else 0.454
			k.lathe("iron", PackedVector2Array([v2(hr - 0.002, hy), v2(hr + 0.008, hy + 0.004), v2(hr + 0.008, hy + 0.042), v2(hr - 0.002, hy + 0.046)]), 18)
		k.lathe("endg", PackedVector2Array([v2(0.44, 0.76), v2(0.415, 0.774), v2(0.24, 0.752), v2(0.0, 0.744)]), 18)
		if j % 2 == 0:
			# heavy forged butcher's cleaver driven into the end-grain, plus halved squash, whole roots, and a wooden prep bowl
			k.push(Transform3D(Basis(Vector3(0, 0, 1), -0.52) * Basis(Vector3.UP, 0.18), Vector3(0.11, 0.735, -0.02)))
			k.prism("blade", PackedVector2Array([v2(-0.115, -0.0055), v2(0.145, -0.0055), v2(0.145, 0.0055), v2(-0.115, 0.0055)]), 0.0, 0.21, {})
			k.lathe_at("brass", v2(0.145, 0.0), PackedVector2Array([v2(0.022, 0.155), v2(0.022, 0.205)]), 8)
			k.tube("wal.p", PackedVector3Array([Vector3(0.14, 0.185, 0), Vector3(0.39, 0.20, 0)]), [0.018, 0.015], 8, true)
			k.pop()
			# wooden bowl of chopped prep
			k.lathe_at("wal.p", v2(-0.18, -0.17), PackedVector2Array([v2(0.0, 0.756), v2(0.09, 0.756), v2(0.145, 0.805), v2(0.155, 0.848), v2(0.138, 0.848), v2(0.125, 0.802), v2(0.0, 0.775)]), 16)
			k.lathe_at("food.diced" if j == 0 else "food.root", v2(-0.18, -0.17), PackedVector2Array([v2(0.132, 0.822), v2(0.095, 0.858), v2(0.045, 0.874), v2(0.0, 0.878)]), 12)
			# halved gourd / pumpkin + whole onions beside the chopped rings
			k.push(Transform3D(Basis(Vector3.UP, 0.8 + j), Vector3(0.16, 0.756, 0.17)))
			k.lathe("food.squash" if j == 0 else "food.squashg", PackedVector2Array([v2(0.0, 0.0), v2(0.105, 0.005), v2(0.118, 0.045), v2(0.092, 0.092), v2(0.032, 0.112), v2(0.0, 0.114)]), 12)
			k.pop()
			for oi in 3:
				var oa := 2.4 + 0.75 * oi
				k.lathe_at("food.onion2" if oi == 1 else "food.onion", v2(-0.22 + 0.09 * cos(oa), 0.16 + 0.08 * sin(oa)), PackedVector2Array([v2(0.0, 0.755), v2(0.036, 0.768), v2(0.044, 0.795), v2(0.026, 0.826), v2(0.009, 0.845), v2(0.0, 0.848)]), 10)
			for i in 22:      # what has just been cut on it, in rings
				var a := i * 2.4
				var d := 0.050 + 0.032 * sqrt(float(i))
				k.push(Transform3D(Basis(Vector3(cos(a), 0, sin(a)), 0.22 * sin(i * 3.1)), Vector3(-0.07 + cos(a) * d * 0.85, 0.756, 0.05 + sin(a) * d)))
				k.lathe("food.root" if j == 0 else "food.green", PackedVector2Array([v2(0.015, 0.0), v2(0.017, 0.005), v2(0.014, 0.010), v2(0.0, 0.010)]), 9)
				k.pop()
		elif j == 1:      # four trout, a knife, a salt dish, and chopped greens
			for i in 4:
				k.put("trout", Transform3D((Basis(Vector3.UP, [0.05, -0.04, 0.02, 0.75][i]) * Basis(Vector3.BACK, PI * 0.5)).scaled(Vector3.ONE * [1.25, 1.15, 1.35, 1.2][i]), Vector3([-0.17, -0.09, -0.005, 0.20][i], 0.780, [0.02, -0.02, 0.0, 0.05][i])))
			k.push(Transform3D(Basis(Vector3.UP, 0.3), Vector3(0.09, 0.757, 0.16)))
			k.prism("blade", PackedVector2Array([v2(-0.014, -0.11), v2(-0.014, -0.29), v2(0.0, -0.32), v2(0.014, -0.24), v2(0.014, -0.11)]), 0.0, 0.003, {})
			k.prism("wal.p", Cd.rect2(-0.012, -0.11, 0.012, 0.02), -0.001, 0.016, {"ch": 0.004})
			k.pop()
			k.lathe_at("dish", v2(-0.20, -0.20), PackedVector2Array([v2(0.0, 0.755), v2(0.055, 0.755), v2(0.082, 0.790), v2(0.074, 0.794), v2(0.048, 0.768), v2(0.0, 0.768)]), 14)
			k.lathe_at("food.white", v2(-0.20, -0.20), PackedVector2Array([v2(0.064, 0.780), v2(0.032, 0.800), v2(0.0, 0.806)]), 10)
		else:      # tarragon, herbs, chopping knife, and wooden mortar
			k.put(_bunch(k, 0), Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.12, 0.822, 0.30)))
			k.put(_bunch(k, 4), Transform3D(Basis(Vector3.UP, -0.5) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.20, 0.830, 0.26)))
			k.lathe_at("food.leaf", v2(0.05, -0.16), PackedVector2Array([v2(0.14, 0.752), v2(0.10, 0.784), v2(0.045, 0.802), v2(0.0, 0.804)]), 13)
			k.lathe_at("wal.p", v2(-0.21, -0.14), PackedVector2Array([v2(0.0, 0.756), v2(0.065, 0.756), v2(0.078, 0.825), v2(0.095, 0.895), v2(0.080, 0.898), v2(0.060, 0.810), v2(0.0, 0.795)]), 14)
			k.tube("wal.p", PackedVector3Array([Vector3(-0.21, 0.80, -0.14), Vector3(-0.15, 0.96, -0.18)]), [0.022, 0.015], 8, true)
		k.pop()
		k.sol_cyl(at, 0.48, 0.78)
	# two long tables in the south aisle, and the mortar somebody is always at
	for q: Array in [[-4.6, -2.8], [3.4, -2.8]]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(q[0], 0, q[1])))
		k.bx("scrub", -2.4, 0.78, -0.52, 2.4, 0.84, 0.52, 0.012)
		for sx: float in [-2.2, 0.0, 2.2]:
			for s: float in [-0.42, 0.42]:
				k.bx("scrub", sx - 0.045, 0.0, s - 0.045, sx + 0.045, 0.78, s + 0.045, 0.008, "t")
		k.sol_box(-2.4, 0, -0.52, 2.4, 0.84, 0.52)
		for j in 3:
			var in_: String = "food." + ["squash", "squashb", "squashg"][(j + int(q[0] > 0.0)) % 3]
			k.put(Shed.gourds(k, in_, 7, 0.95), Transform3D(Basis(Vector3.UP, j * 2.0), Vector3(-1.3 + 1.3 * j, 0.0, 0.0)))
			k.sol_cyl(Vector3(-1.3 + 1.3 * j, 0.0, 0.0), 0.40, 0.3)
		for j in 3:
			k.put(platter(k, ["sd.#b3a37e", "food.crust", "food.leaf"][j], 0.30), Transform3D(Basis.IDENTITY, Vector3(-1.7 + 0.82 * j, 0.84, 0.14 * (j % 2))))
		k.put(Shed.basket(k, ["leaf", "onion"][int(q[0] > 0.0)], 0.26), Transform3D(Basis.IDENTITY, Vector3(1.6, 0.84, 0.0)))
		k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(9.3, 0, -2.8)))
	k.lathe("old.d", PackedVector2Array([v2(0.0, 0.0), v2(0.34, 0.0), v2(0.30, 0.10), v2(0.26, 0.30), v2(0.40, 0.62), v2(0.44, 0.80), v2(0.36, 0.80), v2(0.26, 0.60), v2(0.0, 0.46)]), 22)
	k.tube("wal.p", PackedVector3Array([Vector3(0.04, 0.50, 0.0), Vector3(0.20, 1.30, 0.10)]), [0.055, 0.035], 9, true)
	k.sol_box(-0.4, 0, -0.4, 0.4, 0.8, 0.4)
	k.pop()


## a tinned platter with a heap of something on it
static func platter(k: Cd, key: String, r: float) -> String:
	var nm := "platter_%s_%d" % [key.replace(".", "").replace("#", ""), int(r * 100)]
	if not k.has_part(nm):
		var p := k.piece(nm, 40.0)
		p.lathe("tin", PackedVector2Array([v2(0.0, 0.0), v2(r * 0.66, 0.0), v2(r * 0.74, 0.012), v2(r, 0.030), v2(r * 1.01, 0.034), v2(r * 0.98, 0.036), v2(r * 0.72, 0.020), v2(0.0, 0.014)]), 26)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(nm)
		p.lathe(key, PackedVector2Array([v2(r * 0.72, 0.018), v2(r * 0.52, r * 0.22), v2(r * 0.26, r * 0.36), v2(0.0, r * 0.40)]), 16)
		if not key.begins_with("sd"):
			for i in 22:
				var a := TAU * i * 0.382
				var d := sqrt((i + 0.5) / 22.0) * r * 0.66
				p.ball(key, Vector3(cos(a) * d, r * (0.40 - 0.34 * pow(d / r / 0.72, 2.0)), sin(a) * d), r * rng.randf_range(0.11, 0.15), 7, rng.randf_range(0.7, 1.0))
	return nm


static func _little(k: Cd) -> String:
	var nm := "spicebowl"
	if not k.has_part(nm):
		var p := k.piece(nm, 26.0)
		p.lathe("gz.#cfcabc", PackedVector2Array([v2(0.0, 0.0), v2(0.034, 0.0), v2(0.036, 0.008), v2(0.066, 0.030), v2(0.078, 0.052), v2(0.072, 0.052), v2(0.060, 0.034), v2(0.0, 0.026)]), 16)
	return nm


## a sheet laid over n by m loaves
static func _cloth(k: Cd, at: Vector3, n: int, m: int) -> void:
	var W := 0.30 * n
	var D := 0.175 * m
	var rows: Array = []
	for v in 8 * m + 3:
		var zz := -D * 0.5 - 0.02 + (D + 0.04) * v / (8.0 * m + 2.0)
		var row := PackedVector3Array()
		for u in 10 * n + 3:
			var x := -W * 0.5 - 0.02 + (W + 0.04) * u / (10.0 * n + 2.0)
			var i := clampi(int(floorf((x + W * 0.5) / 0.30)), 0, n - 1)
			var j := clampi(int(floorf((zz + D * 0.5) / 0.175)), 0, m - 1)
			var dx := clampf((x + W * 0.5 - (i + 0.5) * 0.30) / 0.150, -1.0, 1.0)
			var dz := clampf((zz + D * 0.5 - (j + 0.5) * 0.175) / 0.0875, -1.0, 1.0)
			var y := 0.030 + 0.056 * pow(maxf(cos(dx * PI * 0.5) * cos(dz * PI * 0.5), 0.0), 0.42)      # (it hangs from loaf to loaf and does not go down between them)
			y += 0.0045 * sin(x * 31.0 + 2.0 * sin(zz * 17.0)) * sin(zz * 9.0 + x * 5.0) + 0.0025 * sin(x * 67.0 - zz * 41.0)
			var e := minf(W * 0.5 - absf(x), D * 0.5 - absf(zz))
			row.append(at + Vector3(x, lerpf(0.003, y, smoothstep(-0.018, 0.045, e)), zz))
		rows.append(row)
	k.sheet("wo.#968c78", rows, false, -1.0)


# ------------------------------------------------------------------ the pans
## FIFTY PANS on one rail that runs along the black line, from the one for a single clove to the one in which rice is cooked for the guard: each a twelfth larger
## than the last, so what hangs down is a curve and not a row. They are hung on hooks. A small thing swings fast and a large one slowly
static func _pans(z: Node3D) -> void:
	var k: Cd = z.k
	const RATIO := 1.0845
	var fr := Cd.wall_frame(v2(-19.0, 5.0), v2(-19.0, -19.0), v2(0, -7), 0.0)
	k.push(fr)
	k.tube("iron", PackedVector3Array([Vector3(0.2, LINE, 0.15), Vector3(23.8, LINE, 0.15)]), 0.016, 8, true)
	for j in 9:
		k.tube("iron", PackedVector3Array([Vector3(0.35 + 2.9 * j, LINE + 0.10, 0.03), Vector3(0.35 + 2.9 * j, LINE, 0.15)]), 0.011, 6)
	k.pop()
	var s := 0.42
	var pans: Array = []
	for j in 50:
		var d := 0.032 * pow(RATIO, j)
		var p := Cd.new()
		var r := d * 0.5
		var drop := 0.055 + 0.03 * minf(1.0, d)
		p.tube("iron", PackedVector3Array([Vector3(0, 0.012, 0.0), Vector3(0, -drop, 0.0)]), 0.0035 + 0.004 * minf(1.0, d), 6)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -drop - r, -0.02 - 0.03 * minf(1.0, d))))
		var h := 0.010 + 0.11 * pow(d, 0.8)
		p.lathe("copp.k", PackedVector2Array([v2(r * 1.0, 0.0), v2(r * 1.03, 0.003), v2(r * 1.0, h * 0.30), v2(r * 0.93, h * 0.80), v2(r * 0.80, h), v2(r * 0.40, h * 1.03), v2(0.0, h * 1.04)]), clampi(int(14 + 30 * d), 16, 56))
		p.pop()
		s += r
		var at := fr * Transform3D(Basis.IDENTITY, Vector3(s, LINE, 0.15))
		var n: Node3D = z.mover("Pan%d" % j, p, at)
		pans.append({"n": n, "b": at.basis, "w": sqrt(9.81 / (0.055 + 0.75 * d)), "a": clampf(0.052 / (d + 0.08), 0.032, 0.21), "at": 0.042 * j})
		s += r + 0.024
	var t := [-1.0]
	z.use(Vector3(-18.7, 1.7, -7.0), "Run a hand along the pans", func() -> bool:
		t[0] = 0.0
		if z.host != null:
			z.host.sound("brass_turn", z.to_global(Vector3(-18.7, 1.7, -7.0)), 0.7)
		return true, {"reach": 5.5, "sub": "from the clove to the rice"})
	z.tick(func(dt: float) -> void:
		if float(t[0]) < 0.0:
			return
		t[0] = float(t[0]) + dt
		var over: bool = float(t[0]) > 60.0
		for q: Dictionary in pans:
			var u := float(t[0]) - float(q["at"])
			(q["n"] as Node3D).basis = (q["b"] as Basis) * Basis(Vector3(0, 0, 1), 0.0 if u <= 0.0 or over else float(q["a"]) * exp(-u / 17.0) * sin(float(q["w"]) * u))
		if over:
			t[0] = -1.0)
	z.thing({"id": "kitchen.pans", "p": Vector3(-18.8, 1.8, -10.0), "kind": "look", "reach": 6.0})


# ------------------------------------------------------------------ what goes up
## forty trays, all the same, in two rows; what differs is the name on the slip, and nobody down here says it aloud
static func _trays(z: Node3D) -> void:
	var k: Cd = z.k
	var x0 := -9.2
	var x1 := 7.2
	k.bx("old.p", x0, 0.78, 3.42, x1, 0.88, 4.92, 0.02)
	for j in 7:
		var x := lerpf(x0 + 0.3, x1 - 0.3, j / 6.0)
		k.bx("kit", x - 0.20, 0.0, 3.55, x + 0.20, 0.785, 4.90, 0.025, "tb")
	k.sol_box(x0, 0.0, 3.42, x1, 0.88, 4.95)
	var p := k.piece("kitchentray", 40.0)
	p.bx("lq.#0c0a09", -0.20, 0.0, -0.31, 0.20, 0.012, 0.31, 0.004)
	for s: float in [-1.0, 1.0]:
		p.bx("lq.#0c0a09", s * 0.194 - 0.006, 0.0, -0.31, s * 0.194 + 0.006, 0.030, 0.31, 0.003)
		p.bx("lq.#0c0a09", -0.20, 0.0, s * 0.304 - 0.006, 0.20, 0.030, s * 0.304 + 0.006, 0.003)
	p.lathe_at("gz.#cfcabc", v2(0.0, -0.11), PackedVector2Array([v2(0.0, 0.012), v2(0.045, 0.012), v2(0.085, 0.040), v2(0.105, 0.078), v2(0.108, 0.080), v2(0.090, 0.100), v2(0.050, 0.128), v2(0.016, 0.136), v2(0.016, 0.150), v2(0.0, 0.154)]), 22)
	p.lathe_at("gz.#cfcabc", v2(-0.09, 0.15), PackedVector2Array([v2(0.0, 0.012), v2(0.028, 0.012), v2(0.048, 0.030), v2(0.056, 0.050), v2(0.050, 0.050), v2(0.0, 0.026)]), 16)
	p.bx("linen", 0.02, 0.012, 0.08, 0.15, 0.026, 0.25, 0.004)
	p.tube("silv", PackedVector3Array([Vector3(0.085, 0.032, 0.10), Vector3(0.085, 0.032, 0.24)]), 0.004, 6, true)
	p.bx("paper", -0.03, 0.012, 0.255, 0.05, 0.014, 0.295, 0.0)
	for j in 40:
		k.put("kitchentray", Transform3D(Basis(Vector3.UP, 0.0), Vector3(x0 + 0.45 + 0.8135 * (j % 20), 0.881, 3.80 + 0.74 * int(j / 20))))
	z.thing({"id": "kitchen.trays", "p": Vector3(-1.0, 0.95, 3.8), "kind": "look", "reach": 4.0})


## the bread oven bulges out of the north wall: a mouth as wide as a shoulder, and behind it a small red room
static func _oven(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, Vector3(3.8, 0, -19.0)))
	var rows: Array = []
	for i in 13:
		var a := PI * 0.5 * i / 12.0
		var row := PackedVector3Array()
		for j in 25:
			var b := PI * j / 24.0
			row.append(Vector3(cos(b) * cos(a) * 2.25, 0.92 + sin(a) * 1.72, sin(b) * cos(a) * 1.75))
		rows.append(row)
	k.sheet("kit.l", rows, false, -1.0)
	var foot := PackedVector2Array([v2(-2.35, 0.0)])
	for j in 25:
		var b := PI * (1.0 - j / 24.0)
		foot.append(v2(cos(b) * 2.35, sin(b) * 1.85 + 0.02))
	foot.append(v2(2.35, 0.0))
	foot.reverse()
	k.prism("kit", foot, 0.0, 0.94, {"ch": 0.03})
	k.sol_box(-2.2, 0.0, 0.0, 2.2, 2.5, 1.5)
	# its mouth
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.95, 1.62)))
	var o := Cd.outline("round", 0.86, 0.60, 12)
	k.mould("old.p", o, Cd.prof_flat(-0.01, 0.20, 0.17, 0.02), false)
	k.plate("void", o, 0.045)
	k.bx("old.p", -0.62, -0.07, -0.05, 0.62, 0.0, 0.34, 0.015)
	k.plate("g.ember", Cd.moved(Cd.outline("round", 0.62, 0.36, 10), v2(0.0, 0.02)), 0.050)
	k.pop()
	k.put(Parts.soot(k, false, 1.5), Transform3D(Basis(Vector3.RIGHT, -0.55), Vector3(0, 1.62, 1.80)))
	for j in 3:      # peels, against the wall
		k.tube("wal.p", PackedVector3Array([Vector3(2.75 + 0.22 * j, 0.03, 0.34), Vector3(2.75 + 0.22 * j, 2.05, 0.05)]), 0.015, 7)
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.14), Vector3(2.75 + 0.22 * j, 2.02, 0.055)))
		k.prism("wal.p", Cd.rect2(-0.13, -0.008, 0.13, 0.008), 0.0, 0.34, {"ch": 0.0})
		k.pop()
	k.pop()
	z.omni(Vector3(3.8, 1.2, -17.0), Color(1.0, 0.40, 0.14), 0.9, 4.2, {"nogi": true, "flick": 0.4, "spec": 0.3, "fog": 0.4})
	# and a rack beside it, thirty-two and thirty-two
	for q: float in [-2.6, 9.4]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(q, 0, -18.55)))
		for x: float in [-1.2, 1.2]:
			for s: float in [-0.26, 0.26]:
				k.bx("wal.p", x - 0.03, 0.0, s - 0.03, x + 0.03, 1.98, s + 0.03, 0.006, "b")
		for i in 5:
			var y := 0.34 + 0.38 * i
			k.bx("wal.p", -1.2, y - 0.03, -0.30, 1.2, y, 0.30, 0.005)
			for j in 9:
				if (i * 9 + j * 5 + int(q)) % 23 == 7:
					continue
				k.put(_loaf(k), Transform3D(Basis(Vector3.UP, 0.12 * sin(j * 2.0 + i)), Vector3(-1.03 + 0.257 * j, y, 0.0)))
		k.sol_box(-1.25, 0, -0.32, 1.25, 1.98, 0.32)
		k.pop()
	z.thing({"id": "kitchen.oven", "p": Vector3(3.8, 1.2, -17.2), "kind": "look", "reach": 3.0})
	z.thing({"id": "kitchen.loaves", "p": Vector3(-2.6, 1.3, -18.3), "kind": "take"})


static func _loaf(k: Cd) -> String:
	var nm := "kitchenloaf"
	if not k.has_part(nm):
		var p := k.piece(nm, 40.0)
		var rows: Array = []
		for q: Array in [[-0.215, 0.012, 0.03], [-0.19, 0.060, 0.055], [-0.10, 0.088, 0.088], [0.0, 0.094, 0.096], [0.10, 0.088, 0.088], [0.19, 0.060, 0.055], [0.215, 0.012, 0.03]]:
			var ring := PackedVector3Array()
			for j in 11:
				var a := PI * j / 10.0
				ring.append(Vector3(cos(a) * float(q[1]), 0.004 + pow(sin(a), 0.8) * float(q[2]), q[0]))
			rows.append(ring)
		p.sheet("food.crust", rows, false, 1.0, true)
	return nm


# ------------------------------------------------------------------ what hangs over the cooks
static func _hung(z: Node3D) -> void:
	var k: Cd = z.k
	for q: Array in [[-9.7, -11.4, 3.8], [-5.1, -11.4, 11.4]]:
		var w: float = q[0]
		var x0: float = float(q[1]) + 0.72
		var x1: float = float(q[2]) - 0.72
		k.tube("iron", PackedVector3Array([Vector3(x0 - 0.3, 2.94, w), Vector3(x1 + 0.3, 2.94, w)]), 0.014, 7, true)
		var n := int((x1 - x0) / 0.27)
		for j in n + 1:
			var x := lerpf(x0, x1, float(j) / n)
			var near := INF
			for c: float in XS:
				near = minf(near, absf(x - c))
			if near < 0.75:
				continue
			k.put(_bunch(k, posmod(j * 7 + int(w), 5) if j % 5 != 2 else 1), Transform3D(Basis(Vector3.UP, j * 2.1), Vector3(x, 2.93, w)))
	z.thing({"id": "kitchen.herbs", "p": Vector3(0.0, 2.4, -5.1), "kind": "take", "reach": 3.0})


static func _bunch(k: Cd, j: int) -> String:
	var nm := "kitchenbunch_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.tube("rope", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, -0.10, 0)]), 0.004, 5)
	var rng := RandomNumberGenerator.new()
	rng.seed = 40 + j
	match j:
		1:      # garlic, plaited: real bulbous teardrop heads angled out from the braided straw stalk
			for i in 18:
				var a := i * 2.15 + rng.randf_range(-0.18, 0.18)
				var y := -0.13 - 0.032 * i
				var sc := rng.randf_range(0.88, 1.14)
				p.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.38), Vector3(cos(a) * 0.034, y, sin(a) * 0.034)))
				p.lathe("pp.#b2a78e" if i % 3 == 0 else "pp.#8d826e", PackedVector2Array([v2(0.0, -0.026 * sc), v2(0.024 * sc, -0.022 * sc), v2(0.032 * sc, -0.006 * sc), v2(0.026 * sc, 0.015 * sc), v2(0.011 * sc, 0.036 * sc), v2(0.005 * sc, 0.052 * sc)]), 8)
				p.pop()
			p.tube("rope", PackedVector3Array([Vector3(0, -0.05, 0), Vector3(0.008, -0.36, -0.006), Vector3(-0.005, -0.72, 0.005)]), [0.022, 0.016, 0.010], 6)
		2:      # onions, plaited: plump turned bulbs with tapered papery necks and visible spacing
			for i in 14:
				var a := i * 2.25 + rng.randf_range(-0.18, 0.18)
				var y := -0.14 - 0.044 * i
				var sc := rng.randf_range(0.86, 1.16)
				p.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.34), Vector3(cos(a) * 0.044, y, sin(a) * 0.044)))
				p.lathe("food.onion2" if i % 2 == 0 else "food.onion", PackedVector2Array([v2(0.0, -0.036 * sc), v2(0.026 * sc, -0.030 * sc), v2(0.043 * sc, -0.008 * sc), v2(0.041 * sc, 0.016 * sc), v2(0.022 * sc, 0.042 * sc), v2(0.008 * sc, 0.064 * sc), v2(0.0, 0.068 * sc)]), 9)
				p.pop()
			p.tube("rope", PackedVector3Array([Vector3(0, -0.05, 0), Vector3(-0.008, -0.38, 0.008), Vector3(0.006, -0.76, -0.004)]), [0.020, 0.015, 0.010], 6)
		3:      # pods, dried
			for i in 90:
				var a := rng.randf() * TAU
				var y := -0.12 - 0.48 * rng.randf()
				var d := Vector3(cos(a), 0, sin(a))
				p.tube("lq.#2a0a08", PackedVector3Array([Vector3(0, y, 0) + d * 0.010, Vector3(0, y - 0.035, 0) + d * 0.045, Vector3(0, y - 0.085, 0) + d * 0.052]), [0.007, 0.0085, 0.002], 5)
		_:      # herbs, heads down
			var key: String = ["cu.#4b4d37", "", "", "", "cu.#5a5640"][j]
			for i in 34:
				var a := rng.randf() * TAU
				var r := rng.randf_range(0.05, 0.13)
				var y := rng.randf_range(0.34, 0.52)
				var d := Vector3(cos(a), 0, sin(a))
				p.tube(key, PackedVector3Array([Vector3(0, -0.09, 0) + d * 0.012, Vector3(0, -0.09 - y * 0.5, 0) + d * r * 0.55, Vector3(0, -0.09 - y, 0) + d * r]), 0.0024, 4)
				for u in 4:
					var t := 0.45 + 0.18 * u
					var c := Vector3(0, -0.09 - y * t, 0) + d * r * t
					p.quad(key, c + Vector3(-0.020, 0.016, 0.0).rotated(Vector3.UP, a + u), c + Vector3(0.020, 0.010, 0.0).rotated(Vector3.UP, a + u), c + Vector3(0.016, -0.030, 0.006).rotated(Vector3.UP, a + u), c + Vector3(-0.012, -0.026, -0.006).rotated(Vector3.UP, a + u), Vector3(sin(a + u), 0, cos(a + u)))
					p.quad(key, c + Vector3(0.020, 0.010, 0.0).rotated(Vector3.UP, a + u), c + Vector3(-0.020, 0.016, 0.0).rotated(Vector3.UP, a + u), c + Vector3(-0.012, -0.026, -0.006).rotated(Vector3.UP, a + u), c + Vector3(0.016, -0.030, 0.006).rotated(Vector3.UP, a + u), -Vector3(sin(a + u), 0, cos(a + u)))
	return nm
