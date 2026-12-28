extends RefCounted
## THE WAY UP (2026-12-24). The Golden Way ends at the foot of a white building that is nothing but stairs: from a porch under the balcony's tip two flights go out left and right,
## turn in two towers and come back over themselves, twenty-eight metres in all, to arrive on either side of the balcony's tip. Between the upper flight and the wall lie beds with
## a cypress in each, white flowers in the lowest, and a little redder from bed to bed, till at the top they are as dark as wine. And half way along the western flight the sacred river leaps out of the wall overhead and falls past it into the town's
## basin: *and sank in tumult*; one goes up behind the fall. On the east side there is its brother, dry, behind a grating: it is opened in spring, when there is too much
## of it *(p)*. World axes. s: -1 the west flight, 1 the east.
const Cd := preload("res://citadel/cd_kit.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Holds := preload("res://citadel/cd_holds.gd")
const Steps := preload("res://citadel/cd_steps.gd")
const BENCH := -29.4             # where the town's road ends
const MIDWAY := -15.5
const TOP := -1.5
const IN := 4.5                  # the flights' inner and outer ends, off the axis
const OUT := 28.5
const END := 34.0
const Z0 := -38.0                # the faces of the lower flight, of the upper one, and the upper one's back
const Z1 := -34.0
const Z2 := -30.0
const LEAN := 0.14               # the balcony's wall
const WALL := {"lean": 0.14, "foot": [], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 1.1, "disc": 2.8}, "cap": "cu.bk", "crest": ""}
const PIER := {"lean": 0.03, "foot": [["poly", 3.6, 0.10]], "body": "pt.wh", "frieze": {}, "cap": "cu.bk", "crest": ""}
const TURRET := {"lean": 0.05, "foot": [["poly", 5.2, 0.10]], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 1.0, "disc": 2.6}, "cap": "cu.bk", "crest": ""}
const WARM := Color(1.0, 0.78, 0.50)
const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const RIVER := [11.5, 4.4, -10.9]          # the outfall in the upper flight's wall: how far off the axis, how wide, its floor
const BASIN_N := -44.88          # the outer face of the two basins: over the first flights of the steps (cd_steps.gd Z0)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the treads' height `d` metres off the axis
static func lower(d: float) -> float:
	return BENCH + (MIDWAY - BENCH) * clampf((d - IN) / (OUT - IN), 0.0, 1.0)


static func upper(d: float) -> float:
	return MIDWAY + (TOP - MIDWAY) * clampf((OUT - d) / (OUT - IN), 0.0, 1.0)


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	for s: float in [-1.0, 1.0]:
		_flights(z, k, s)
		_beds(z, k, s)
		_turn(z, k, s)
		_arch(z, k, s)
	_balcony(z, k)
	_tip(z, k)
	_porch(z, k)
	_river(z, k)


## a piece of wall facing north, its corners given as (metres off the axis, height), openings cut out of it
static func _north(k: Cd, zz: float, s: float, poly: PackedVector2Array, layers: Array, ops: Array) -> void:
	k.push(Transform3D(Basis(Vector3(-1, 0, 0), Vector3.UP, Vector3(0, 0, -1)), Vector3(0, 0, zz)))
	var turned := PackedVector2Array()
	for p in poly:
		turned.append(v2(-s * p.x, p.y))
	var holes: Array = []
	for op: Dictionary in ops:
		op["s"] = -s * float(op["d"])
		k.opening(op)
		holes.append(Cd.hole(op))
		if op.has("glow"):
			k.plate(str(op["glow"]), Cd.line_of(op), -float(op.get("fill_d", 0.2)) - 0.14)
		if op.get("brow", "") != "":
			k.put(Shell.brow(k, float(op["w"]) + 0.5, str(op["brow"])), Transform3D(Basis.IDENTITY, Vector3(op["s"], float(op["y"]) + float(op["h"]) + 0.12, 0.0)))
	for q: Array in layers:      # [stuff, the polygon it covers (as above), how far out]
		var part := PackedVector2Array()
		for p: Vector2 in q[1]:
			part.append(v2(-s * p.x, p.y))
		for w: PackedVector2Array in Geometry2D.intersect_polygons(turned, part):
			for c: PackedVector2Array in Rooms.cut(w, holes):
				k.plate(q[0], c, q[2])
	k.pop()


## between two slopes: from f - a to f - b over the range d0..d1
static func _strip(f: Callable, d0: float, d1: float, a: float, b: float) -> PackedVector2Array:
	return PackedVector2Array([v2(d0, float(f.call(d0)) + a), v2(d1, float(f.call(d1)) + a), v2(d1, float(f.call(d1)) + b), v2(d0, float(f.call(d0)) + b)])


static func _flights(z: Node3D, k: Cd, s: float) -> void:
	Sets.flight(z, Vector3(s * OUT, MIDWAY, (Z0 + Z1) * 0.5), v2(-s, 0), 4.0, MIDWAY - BENCH, OUT - IN, {"key": "cu.sl"})
	Sets.flight(z, Vector3(s * IN, TOP, (Z1 + Z2) * 0.5), v2(s, 0), 4.0, TOP - MIDWAY, OUT - IN, {"key": "cu.sl"})
	for q: Array in [[Z0, "lower", -35.0], [Z1, "upper", 0.0]]:
		var f: Callable = lower if q[1] == "lower" else upper
		var foot: Callable = (func(_d: float) -> float: return -35.0) if q[1] == "lower" else lower
		var ops: Array = []
		var n := 0
		for row in 8:
			var y := -26.2 + row * 3.62
			for j in 9:
				var d := 6.2 + j * 2.72
				var clear: bool = y + 2.5 < minf(f.call(d - 1.0), f.call(d + 1.0)) and y > maxf(foot.call(d - 1.0), foot.call(d + 1.0)) + 1.3
				if q[1] == "upper" and y > -14.0 and y < -5.5 and absf(d - float(RIVER[0])) < 4.0:
					clear = false
				if clear:
					n += 1
					ops.append(Shell.window(0.0, y, 1.0, 1.6, {"d": d, "brow": "wh", "glow": "win" if (j * 3 + row * 5) % 4 != 0 else "glass"}))
		if q[1] == "upper":
			ops.append({"d": RIVER[0], "y": RIVER[2], "w": RIVER[1], "h": 3.05, "head": "persian", "n": 14, "orders": [[0.16, -0.10, "cal"], [0.62, 0.20, "gz.tq"], [0.14, 0.08, "cal"], [0.40, 0.12, "haft"], [0.08, 0.05, "cal"]],
				"rev": "poly", "deep": 0.9, "pic": false, "sill": "poly"})
		var poly := PackedVector2Array([v2(IN, foot.call(IN)), v2(OUT, foot.call(OUT)), v2(OUT, float(f.call(OUT)) + 1.06), v2(IN, float(f.call(IN)) + 1.06)])
		var lay: Array = [["pt.wh", _strip(f, IN - 1.0, OUT + 1.0, -40.0, -0.62), 0.0], ["cu.bk", _strip(f, IN - 1.0, OUT + 1.0, -0.62, -0.46), 0.05], ["pt.ma", _strip(f, IN - 1.0, OUT + 1.0, -0.46, 0.86), 0.09], ["cu.bk", _strip(f, IN - 1.0, OUT + 1.0, 0.86, 1.06), 0.05]]
		if q[1] == "lower":
			lay = [["poly", Cd.rect2(0.0, -40.0, 40.0, -30.2), 0.10], ["pt.wh", PackedVector2Array([v2(0, -30.2), v2(40, -30.2), v2(40, float(f.call(OUT)) - 0.62), v2(OUT, float(f.call(OUT)) - 0.62), v2(IN, float(f.call(IN)) - 0.62)]), 0.0]] + lay.slice(1)
		_north(k, q[0], s, poly, lay, ops)
		# the parapet's back and its coping, gilt wheels along it, and what one leans against
		var a := Vector3(s * IN, float(f.call(IN)), q[0])
		var b := Vector3(s * OUT, float(f.call(OUT)), q[0])
		var up := Vector3(0, 1.06, 0)
		var bk := Vector3(0, 0, 0.36)
		k.quad("pt.wh", a + bk - Vector3(0, 0.2, 0), b + bk - Vector3(0, 0.2, 0), b + bk + up, a + bk + up, Vector3(0, 0, 1))
		var out := Vector3(0, 0, -0.16)
		k.quad("cu.bk", a + up + out, b + up + out, b + up + bk + Vector3(0, 0, 0.05), a + up + bk + Vector3(0, 0, 0.05), (b - a).cross(Vector3(0, 0, -1)).normalized() * signf((b - a).cross(Vector3(0, 0, -1)).y))
		k.sol_hull(PackedVector3Array([a - up, b - up, a - up + bk, b - up + bk, a + up, b + up, a + up + bk, b + up + bk]))
		for j in 8:
			var p := a.lerp(b, (j + 0.5) / 8.0)
			k.push(Transform3D(Basis(Vector3(-1, 0, 0), Vector3.UP, Vector3(0, 0, -1)), p + Vector3(0, 0.20, 0)))
			k.lathe_z("cu.bk", Vector3(0, 0, 0.095), 0.46, 0.012, 20)
			k.put(k.wheel_part("gilt", 8, 0.16), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.42), Vector3(0, 0, 0.12)))
			k.pop()
		for j in 3:
			var p := a.lerp(b, (j + 0.5) / 3.0) + Vector3(0, 1.06, 0.12)
			k.put(Parts.stand_lamp(k, 1.1, "g.amber", "gilt"), Transform3D(Basis.IDENTITY, p))
			z.omni(p + Vector3(0, 1.2, 0.5), WARM, 1.3, 9.0, EVE)
	# what the upper flight stands on
	k.sol_hull(PackedVector3Array([Vector3(s * IN, BENCH - 1.0, Z1), Vector3(s * OUT, MIDWAY - 1.0, Z1), Vector3(s * OUT, MIDWAY - 0.2, Z1), Vector3(s * IN, TOP - 0.2, Z1), Vector3(s * IN, BENCH - 1.0, Z1 + 1.0), Vector3(s * OUT, MIDWAY - 1.0, Z1 + 1.0), Vector3(s * OUT, MIDWAY - 0.2, Z1 + 1.0), Vector3(s * IN, TOP - 0.2, Z1 + 1.0)]))


## the beds between the upper flight and the wall: six, each a step higher and a colour on
static func _beds(z: Node3D, k: Cd, s: float) -> void:
	var beds := [["cup.wh", "sprig", "boon.wh", "daisy"], ["boon.wh", "cup.pk", "sprig", "cup.wh"], ["cup.pk", "sprig", "cup.pk", "cup.mg"], ["cup.mg", "sprig", "cup.pk", "cup.cr"], ["cup.cr", "sprig", "boon.cr", "cup.cr"], ["boon.cr", "blood", "cup.cr", "blood"]]
	for j in 6:
		var d1 := OUT - j * 4.0
		var d0 := d1 - 4.0
		var y := upper(d0) + 0.46
		var back := -26.0 - LEAN * (TOP - y) + 0.10
		var x0 := minf(s * d0, s * d1)
		var x1 := maxf(s * d0, s * d1)
		var foot := upper(d1) - 0.6
		k.quad("kash", Vector3(x1, foot, Z2), Vector3(x0, foot, Z2), Vector3(x0, y, Z2), Vector3(x1, y, Z2), Vector3(0, 0, -1))
		k.bx("cal", x0, y - 0.02, Z2 - 0.07, x1, y + 0.10, Z2 + 0.26, 0.03, "b")
		k.flat("soil", Cd.rect2(x0, Z2 + 0.2, x1, back), y)
		var xo := s * d1      # its end over the next one down
		k.quad("kash", Vector3(xo, foot, Z2), Vector3(xo, foot, back), Vector3(xo, y, back), Vector3(xo, y, Z2), Vector3(s, 0, 0))
		k.bx("cal", xo - 0.13, y - 0.02, Z2 - 0.07, xo + 0.13, y + 0.10, back, 0.03, "bs")
		k.sol_box(x0, foot, Z2, x1, y + 0.10, back + 0.5)
		z.grow().bed(beds[j], Cd.rect2(x0 + 0.25, Z2 + 0.4, x1 - 0.25, back - 0.4), y, 0.27, {"drift": 1.1, "s": 1.15})
		z.grow().put("cypress", Vector3((x0 + x1) * 0.5 + s * 0.4, y - 0.05, back - 1.15), INF, clampf((-0.6 - y) / 8.5, 0.24, 0.98))


## the tower where one turns: a landing with a roof on columns, water in a jar, a drum to set going
static func _turn(z: Node3D, k: Cd, s: float) -> void:
	var m := TURRET["lean"] * (MIDWAY + 1.06 + 35.0) as float
	var r := Cd.rect2(OUT, Z0 - m, END + m, Z2 + m) if s > 0.0 else Cd.rect2(-END - m, Z0 - m, -OUT, Z2 + m)
	var ops := {}
	for e: int in [0, 1 if s > 0.0 else 3]:
		var list: Array = []
		for j in 4:
			list.append_array(Shell.row(2, 2.5, 7.0 + j * 3.1, 1.0, 1.6, {"brow": "wh"}))
		ops[e] = list
	Shell.block(z, r, -35.0, MIDWAY + 1.06, TURRET, ops, {"skip": [3 if s > 0.0 else 1], "bare": true, "behind": false, "gold": "gilt"})
	var x0 := minf(s * OUT, s * END)
	var x1 := maxf(s * OUT, s * END)
	var fl := Cd.rect2(x0, Z0, x1, Z2)
	var mid := v2((x0 + x1) * 0.5, (Z0 + Z2) * 0.5)
	var disc := Cd.ring(8, 2.2, mid, PI / 8)
	for p: PackedVector2Array in Rooms.cut(fl, [disc]):
		k.flat("cu.sl", p, MIDWAY)
	k.flat("fi.star", disc, MIDWAY)
	k.sol_floor(fl, MIDWAY, 0.6)
	# within, its parapet; toward the beds and the flights it is open
	for w: Array in [[v2(x0, Z0 + 0.36), v2(x1, Z0 + 0.36), Vector3(0, 0, 1)], [v2(s * (END - 0.36), Z0), v2(s * (END - 0.36), Z2), Vector3(-s, 0, 0)], [v2(x0, Z2 - 0.36), v2(x1, Z2 - 0.36), Vector3(0, 0, -1)]]:
		var a := Vector3((w[0] as Vector2).x, MIDWAY - 0.05, (w[0] as Vector2).y)
		var b := Vector3((w[1] as Vector2).x, MIDWAY - 0.05, (w[1] as Vector2).y)
		k.quad("pt.wh", a, b, b + Vector3(0, 1.2, 0), a + Vector3(0, 1.2, 0), w[2])
		var c := (a + b) * 0.5 - (w[2] as Vector3) * 0.2
		var h := (b - a).abs() * 0.5 + (w[2] as Vector3).abs() * 0.2
		k.sol_box(c.x - h.x, MIDWAY - 0.1, c.z - h.z, c.x + h.x, MIDWAY + 1.1, c.z + h.z)
	var at := Vector3(mid.x, MIDWAY + 0.0, mid.y)
	k.put(Parts.kiosk(k, 2.05, 2.9, 8, {"name": "turn" + str(int(s)), "col": "pt.wh", "base": 0.02, "gold": "gilt", "dome": ["bk.t"], "eave": "rf.tq", "soffit": "cedar", "tall": 1.35, "gores": 16}), Transform3D(Basis.IDENTITY, at))
	k.put(Parts.glass_lamp(k, 0.9, 1.3, "g.amber"), Transform3D(Basis.IDENTITY, at + Vector3(0, 3.7, 0)))
	z.omni(at + Vector3(0, 2.3, 0), WARM, 1.8, 9.0, EVE)
	var dr := at + Vector3(s * 1.5, 0, 0)
	k.lathe_at("cu.sl", v2(dr.x, dr.z), PackedVector2Array([v2(0.5, dr.y), v2(0.5, dr.y + 0.3), v2(0.40, dr.y + 0.36), v2(0.0, dr.y + 0.36)]), 24)
	var turn := Cd.new()
	turn.put(Parts.drum(turn, 0.40, 1.25, "copr"), Transform3D.IDENTITY)
	var node: Node3D = z.mover("ForeDrum", turn, Transform3D(Basis.IDENTITY, dr + Vector3(0, 0.36, 0)), false)
	k.sol_cyl(dr, 0.46, 1.7)
	var sp := [0.0]
	z.tick(func(dt: float) -> void:
		sp[0] = maxf(0.25, float(sp[0]) - dt * 0.35)
		if node != null:
			node.rotate_y(-float(sp[0]) * dt))
	z.thing({"id": "fore.drum." + ("w" if s < 0.0 else "e"), "p": dr + Vector3(0, 1.0, 0), "kind": "use", "reach": 1.9, "act": func(_c: Variant) -> bool:
		sp[0] = 3.2
		return true})
	k.put(Parts.jar(k, 0.9, "tl.tq", "gilt"), Transform3D(Basis.IDENTITY, Vector3(s * (END - 0.95), MIDWAY, Z2 - 1.0)))
	k.sol_cyl(Vector3(s * (END - 0.95), MIDWAY, Z2 - 1.0), 0.36, 0.95)
	k.sb("cu.cm", minf(s * (OUT + 1.1), s * (OUT + 3.6)), MIDWAY, Z2 - 0.86, maxf(s * (OUT + 1.1), s * (OUT + 3.6)), MIDWAY + 0.45, Z2 - 0.40, 0.03, "b")


## the mouth in the upper flight's wall: the river's on the west; on the east its brother's, behind bars
static func _arch(z: Node3D, k: Cd, s: float) -> void:
	k.push(Transform3D(Basis(Vector3(-1, 0, 0), Vector3.UP, Vector3(0, 0, -1)), Vector3(s * float(RIVER[0]), 0.0, Z1)))
	var l := Cd.moved(Cd.outline("persian", RIVER[1], 3.05, 14), v2(0, RIVER[2]))
	k.throat("poly", l, -15.0, -0.86)
	k.quad("poly", Vector3(-2.2, RIVER[2], -15.0), Vector3(2.2, RIVER[2], -15.0), Vector3(2.2, RIVER[2], -0.86), Vector3(-2.2, RIVER[2], -0.86), Vector3.UP)
	k.plate("pt.bk", l, -14.9)
	if s > 0.0:
		for j in 9:
			var x := -2.0 + 0.5 * j
			k.tube("bron", PackedVector3Array([Vector3(x, RIVER[2], -0.45), Vector3(x, float(RIVER[2]) + 3.0 - absf(x) * 0.62, -0.45)]), 0.045, 6)
		for y: float in [0.5, 1.4]:
			k.tube("bron", PackedVector3Array([Vector3(-2.2, float(RIVER[2]) + y, -0.45), Vector3(2.2, float(RIVER[2]) + y, -0.45)]), 0.055, 6)
		k.tube("leafdark", PackedVector3Array([Vector3(0.3, RIVER[2], 0.05), Vector3(0.34, float(RIVER[2]) - 3.4, 0.06), Vector3(0.22, float(RIVER[2]) - 6.0, 0.05)]), [0.30, 0.16, 0.02], 7)
		z.thing({"id": "fore.grille", "p": Vector3(s * float(RIVER[0]), lower(11.5) + 1.8, Z1 - 0.4), "kind": "look", "reach": 3.0})
	k.pop()


static func _balcony(z: Node3D, k: Cd) -> void:
	var y0 := -31.0
	var m := LEAN * (TOP - y0)
	var ops := {}
	var front: Array = []
	for s: float in [-1.0, 1.0]:      # (seen over the beds)
		for j in 7:
			var d := 9.4 + j * 3.0
			for row in 4:
				var y := -5.6 - 3.4 * row
				if y > upper(d - 1.2) + 1.6 + (0.6 if d < 20.0 else 0.0):
					front.append(Shell.window(-s * d, y - y0, 1.05, 1.7, {"brow": "wh"}))
	front.append(Shell.gap(0.0, BENCH - y0, 7.34, 9.4, 0.5, "pt.cm"))      # (the porch goes in under it as far as its spring: `_porch`)
	ops[0] = front
	for e: int in [1, 3]:
		ops[e] = Shell.row(4, 3.4, 23.6, 1.05, 1.7, {"brow": "wh"}) + Shell.row(3, 3.4, 19.6, 1.05, 1.7, {"brow": "wh"})
	Shell.block(z, Cd.rect2(-30.0 - m, -26.0 - m, 30.0 + m, -9.0), y0, TOP - 0.02, WALL, ops, {"skip": [2], "bare": true, "behind": false, "gold": ""})


## what carries the balcony's tip: a tower with the town's gate to the stairs in its foot
static func _tip(z: Node3D, k: Cd) -> void:
	var y0 := -34.0
	var lean: float = PIER["lean"]
	var m := lean * (TOP - y0)
	var zz := Z0 + 0.62 - m
	var ops: Array = [{"x": 0.0, "y": BENCH - y0, "w": 4.6, "h": 7.4, "head": "persian", "n": 16, "door": true, "rev": "cu.cm", "deep": 1.0, "sill": "cu.sl", "orders": [[0.12, -0.10, "cal"], [0.44, 0.22, "gz.tq"], [0.10, 0.06, "cal"], [0.50, 0.12, "haft"], [0.08, 0.05, "cal"]]}]
	for row in 3:
		ops.append_array(Shell.row(3, 2.45, 15.2 + row * 4.3, 1.1 + 0.1 * row, 2.2, {"brow": "wh"}))
	var w := Shell.wall(z, v2(-IN, zz), v2(IN, zz), v2(0, -90), y0, TOP - 1.7, PIER, ops, {"ends": [false, false], "t": 0.9})
	k.push(w["fr"])
	k.put(k.wheel_part("gilt", 8, 0.12), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.92), Vector3(IN, 13.75, 0.16)))
	k.lathe_z("pt.ma", Vector3(IN, 13.75, 0.0), 1.04, 0.05, 40)
	k.lathe_z("gilt", Vector3(IN, 13.75, 0.0), 1.10, 0.03, 40)
	k.pop()
	# its head steps out to the balcony in cells
	k.honey(["pt.cm", "kash", "pt.cm", "pt.cm"], "cal", PackedVector2Array([v2(IN, Z0 + 0.62), v2(-IN, Z0 + 0.62)]), TOP - 1.72, 4, 0.75, 0.40, 0.15, {"at": v2(0, -90)})
	k.bx("cal", -IN, TOP - 0.13, Z0 - 0.04, IN, TOP - 0.01, Z0 + 0.8, 0.0, "tb")
	for s: float in [-1.0, 1.0]:      # its sides over the lower flight: a door at the foot, windows above
		var side: Array = [{"x": 0.0, "w": 2.6, "h": 4.0, "head": "round", "n": 10, "door": true, "rev": "cu.cm", "deep": 0.86, "sill": "cu.sl", "orders": [[0.07, -0.05, "cal"], [0.30, 0.10, "gz.tq"], [0.06, 0.05, "cal"]]}]
		for row in 5:
			side.append(Shell.window(0.0, 7.6 + row * 3.9, 1.1, 1.9, {"brow": "wh"}))
		Shell.wall(z, v2(s * IN, Z0), v2(s * IN, Z1), v2(s * 90, Z0 + 2.0), BENCH, TOP - 0.02, {"lean": 0.0, "foot": [["poly", 0.9, 0.05]], "body": "pt.wh", "frieze": {}}, side, {"ends": [false, false], "t": 0.9})
		k.quad("pt.wh", Vector3(s * IN, -34.0, zz - 0.1), Vector3(s * IN, -34.0, Z0 + 0.2), Vector3(s * IN, TOP - 1.7, Z0 + 0.2), Vector3(s * IN, TOP - 1.7, Z0 - 0.2), Vector3(s, 0, 0))


## under it, where the road comes in: a vaulted porch with a spring in its back wall. The first cup is free
const ROSE := "lw.#9a6d63"      # the porch over its tiles: rose lime under a blue sky with gold in it
static func _porch(z: Node3D, k: Cd) -> void:
	var a := 3.6
	var zn := Z0 + 1.6
	var zs := -27.6
	var fl := Cd.rect2(-IN, Z0 - 1.62, IN, zs)
	k.flat("flag.d", fl, BENCH)
	Parts.trodden(k, [v2(0.0, Z0 - 1.6), v2(0.05, -36.2), v2(-0.08, -32.6), v2(0.0, zs - 1.0)], 1.5, BENCH)      # where everybody goes: to the spring first
	Parts.trodden(k, [v2(-0.1, Z0 - 0.7), v2(-1.3, Z0 + 1.2), v2(-IN, Z0 + 2.05)], 1.15, BENCH)      # and then up, by the river's side; down by the other, and fewer
	Parts.trodden(k, [v2(0.1, Z0 - 0.5), v2(1.4, Z0 + 1.3), v2(IN, Z0 + 2.0)], 0.62, BENCH)
	k.sol_floor(Cd.rect2(-IN, Z0 - 1.62, IN, zs), BENCH, 0.9)      # (out to the head of the town's stair, cd_z_land.gd)
	var y1 := BENCH + 5.0
	var door := {"s": 0.0, "w": 2.6, "h": 4.0, "head": "round", "n": 10, "orders": [[0.13, -0.03, "cal"], [0.08, 0.05, "gz.#1f5a57"], [0.03, 0.03, "brass"]], "rev": "cu.cm", "deep": 0.1, "sill": ""}      # (the stair's own arch lays the sill)
	for s: float in [-1.0, 1.0]:
		var op := door.duplicate(true)
		var fr := Cd.wall_frame(v2(s * a, zn), v2(s * a, zs), v2(0, -32), BENCH)
		op["s"] = (fr.affine_inverse() * Vector3(s * a, BENCH, Z0 + 2.0)).x
		k.wall2(v2(s * a, zn), v2(s * a, zs), v2(0, -32), BENCH, y1, [op], [[BENCH, BENCH + 1.3, "kash", 0.03], [BENCH + 1.3, BENCH + 1.42, "cal", 0.05], [BENCH + 1.42, y1, ROSE]], {"t": 0.8})
	for s: float in [-1.0, 1.0]:      # under the vault three lines of the Song, those with the river in them, and over them the vault's foot
		var fr := Cd.wall_frame(v2(s * a, zn), v2(s * a, zs), v2(0, -32), BENCH)
		k.push(fr)
		k.frieze("ink.n", ["alph", "caverns", "sea"], 0.0, zs - zn, 4.31, 0.34, 0.012, {"gold": "gilt"})
		k.bx("gilt.2", 0.0, 4.275, 0.0, zs - zn, 4.305, 0.030, 0.006, "nbew")
		k.bx("gilt.2", 0.0, 4.655, 0.0, zs - zn, 4.685, 0.030, 0.006, "nbew")
		k.bx("cal", 0.0, 4.955, 0.0, zs - zn, 5.02, 0.255, 0.012, "new")
		k.pop()
		k.honey(["gn.wh", "gn.#2a6f78"], "gilt.2", PackedVector2Array([v2(s * a, zn), v2(s * a, zs)]), BENCH + 4.69, 2, 0.30, 0.133, 0.22, {"closed": false, "at": v2(0, -32)})
	_fleet(z, k, a, y1, zn, zs)
	var spring := {"s": a, "w": 3.0, "h": 4.3, "head": "persian", "n": 14, "orders": [[0.16, -0.04, "cal"], [0.09, 0.07, "gz.#1f5a57"], [0.03, 0.04, "brass"]], "rev": "kash", "deep": 0.9, "fill": "haft", "fill_d": 0.9, "shut": true, "pic": false}
	k.wall2(v2(-a, zs), v2(a, zs), v2(0, -32), BENCH, y1, [spring], [[BENCH, BENCH + 1.3, "kash", 0.03], [BENCH + 1.3, BENCH + 1.42, "cal", 0.05], [BENCH + 1.42, y1, ROSE]], {"t": 0.8})
	k.wall2(v2(-a, zn), v2(a, zn), v2(0, -32), BENCH, BENCH + 8.40, [{"s": a, "w": 4.6, "h": 7.4, "head": "persian", "n": 16, "orders": [[0.15, -0.04, "cal"], [0.09, 0.07, "gz.#1f5a57"], [0.03, 0.04, "brass"]], "rev": "cu.cm", "deep": 1.15}], [[BENCH, BENCH + 1.3, "kash", 0.03], [BENCH + 1.3, BENCH + 1.42, "cal", 0.05], [BENCH + 1.42, BENCH + 8.40, ROSE]], {"solid": false})      # (what of it stands over the vault nobody sees)
	k.barrel("nstar", "persian", a, y1, zn, zs, {})
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, zs)))
	var lun := Cd._vault_line("persian", a, y1, 12)
	k.plate(ROSE, lun, 0.0)
	k.pop()
	# the spring: a spout of bronze out of the tiles, and a basin; its cup hangs on a chain
	var zb := zs + 0.0
	k.sb("cu.cm", -1.45, BENCH, zb - 0.9, 1.45, BENCH + 0.72, zb + 0.85, 0.05, "b")
	k.flat("wa.pool", Cd.rect2(-1.25, zb - 0.72, 1.25, zb + 0.8), BENCH + 0.725)
	k.put(Parts.cup(k, "copr", 0.13), Transform3D(Basis.IDENTITY, Vector3(-1.05, BENCH + 0.74, zb - 0.80)))
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, BENCH + 1.86, zb + 0.88)))
	k.lathe_z("bron", Vector3.ZERO, 0.30, 0.06, 28)
	k.pop()
	k.tube("bron", PackedVector3Array([Vector3(0, BENCH + 1.86, zb + 0.86), Vector3(0, BENCH + 1.87, zb + 0.50), Vector3(0, BENCH + 1.76, zb + 0.22)]), [0.10, 0.075, 0.06], 12, true)
	var f := Flow.new()
	f.arc(Vector3(0, BENCH + 1.76, zb + 0.22), Vector3(0, 0.1, -1.0), BENCH + 0.74, 0.025, 0.05, 7, 12)
	f.build(z, "Spring", {"rate": 1.4, "far": 40.0})
	z.thing({"id": "fore.spring", "p": Vector3(0, BENCH + 1.2, zb - 0.7), "kind": "use", "reach": 2.0})
	k.put(Parts.wheel_lamp(k, 0.9, 8, 2.4, {"glow": "g.amber"}), Transform3D(Basis.IDENTITY, Vector3(0, y1 + 3.0, -32.0)))
	z.omni(Vector3(0, y1 + 0.2, -32.0), WARM, 2.4, 10.0, {"nogi": true})
	z.omni(Vector3(0, BENCH + 2.4, zs - 1.2), Color(0.7, 0.92, 1.0), 0.5, 4.0, {"nogi": true, "spec": 0.1})
	# where whoever carries a blade leaves it: in the chest, or on the rail over it; half a tag of bone hangs from every hilt
	k.put(Holds.shut(k, "chest", {"w": 1.9, "d": 0.62, "h": 0.84, "of": "oak.d", "trim": "iron"}), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-3.24, BENCH, -30.3)))
	k.sol_box(-3.56, BENCH, -31.27, -2.92, BENCH + 0.86, -29.33)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-a, BENCH + 1.98, -30.3)))      # (x runs north along the wall, z out of it)
	k.bx("oak.d", -0.95, -0.05, 0.0, 0.95, 0.05, 0.030, 0.006, "n")
	for i in 8:
		var x := -0.80 + 0.2286 * i
		k.tube("iron", PackedVector3Array([Vector3(x, 0.0, 0.028), Vector3(x, 0.004, 0.075), Vector3(x, 0.022, 0.088)]), [0.007, 0.006, 0.005], 6, true)
		if i in [2, 5, 6]:
			continue
		var l: float = [0.34, 0.27, 0.0, 0.41, 0.30, 0.0, 0.0, 0.36][i]
		var w: float = [0.024, 0.020, 0.0, 0.027, 0.022, 0.0, 0.0, 0.021][i]
		var of: String = ["le.#2b1d15", "le.#3a2a1c", "", "le.bk", "le.#43281a", "", "", "le.#1f2226"][i]
		k.push(Transform3D(Basis(Vector3.BACK, 0.05 * sin(i * 2.7)), Vector3(x, 0.010, 0.074)))
		k.tube("le.#5a4632", PackedVector3Array([Vector3(0, 0.004, 0.0), Vector3(-0.012, -0.05, 0.0), Vector3(0, -0.105, 0.0), Vector3(0.012, -0.05, 0.0), Vector3(0, 0.004, 0.0)]), 0.0028, 5)
		k.loft(["horn", "oak.d", "", "blkw", "horn", "", "", "oak.d"][i], [[Cd.rect2(-0.013, -0.010, 0.013, 0.010), -0.205], [Cd.rect2(-0.015, -0.012, 0.015, 0.012), -0.16], [Cd.rect2(-0.012, -0.009, 0.012, 0.009), -0.12], [Cd.rect2(-0.017, -0.012, 0.017, 0.012), -0.098]], false)
		k.bx("brass", -w - 0.006, -0.216, -0.011, w + 0.006, -0.205, 0.011, 0.002)
		k.loft(of, [[Cd.rect2(-0.006, -0.005, 0.010, 0.005), -0.216 - l], [Cd.rect2(-w * 0.72, -0.009, w * 0.9, 0.009), -0.216 - l * 0.80], [Cd.rect2(-w, -0.011, w, 0.011), -0.216]], false)
		k.tube("wo.#6e2a22", PackedVector3Array([Vector3(0.0, -0.11, 0.012), Vector3(0.026, -0.15, 0.016), Vector3(0.034, -0.215, 0.016)]), 0.0018, 4)
		k.bx("food.egg", 0.020, -0.285, 0.012, 0.050, -0.212, 0.016, 0.002)
		for j in 2 + (i * 3) % 4:      # (its number, cut into the edge)
			k.bx("void", 0.0445, -0.277 + 0.0125 * j, 0.0116, 0.0505, -0.2735 + 0.0125 * j, 0.0164, 0.0)
		k.pop()
	k.pop()
	# whoever has nothing to leave may sit
	k.sb("cu.sl", 3.10, BENCH, -33.7, 3.58, BENCH + 0.44, -29.4, 0.03, "b")
	k.bx("wo.#7d7263", 3.13, BENCH + 0.44, -32.9, 3.55, BENCH + 0.475, -30.2, 0.012, "b")
	z.thing({"id": "fore.blades", "p": Vector3(-2.9, BENCH + 0.9, -30.3), "kind": "open", "reach": 1.8})


# ------------------------------------------------------------------ the boats under the vault
## Whoever has come over the lake in bad weather, and got out at the right end of it, hangs a boat up here: thirty-eight, and all of them sail inward *(p)*
const BOATS := 38
static var boats := 0      # how many found room (the words test holds the note to it)
static func _fleet(z: Node3D, k: Cd, a: float, y1: float, zn: float, zs: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7741
	var line := Cd._vault_line("persian", a, y1, 14)
	var lamp := Vector3(0, y1 + 0.75, -32.0)
	var set_: Array[Vector3] = []
	var guard := 0
	while set_.size() < BOATS and guard < 6000:
		guard += 1
		var x := rng.randf_range(-2.75, 2.75)
		var over := _roof(line, x)
		var p := Vector3(x, rng.randf_range(BENCH + 3.75, minf(over - 0.75, BENCH + 7.0)), rng.randf_range(zn + 0.5, zs - 0.9))
		if Vector2(p.x - lamp.x, p.z - lamp.z).length() < 1.25 and p.y > lamp.y - 0.9:
			continue
		if set_.all(func(q: Vector3) -> bool: return ((q - p) * Vector3(1.0, 1.15, 0.80)).length() > 0.98):
			set_.append(p)
	boats = set_.size()
	for i in set_.size():
		var p := set_[i]
		var what: int = 5 if i == 9 else (6 if i == 23 else [0, 1, 2, 0, 1, 3, 4, 1, 2, 0, 3][i % 11])
		var size := rng.randf_range(1.15, 1.70) if what < 5 else 1.25
		var b := Basis(Vector3.UP, rng.randf_range(-0.22, 0.22)) * Basis(Vector3.BACK, rng.randf_range(-0.07, 0.07)) * Basis(Vector3.RIGHT, rng.randf_range(-0.06, 0.06)) * Basis.from_scale(Vector3.ONE * size)
		k.put(_boat(k, what), Transform3D(b, p))
		var half: float = [0.27, 0.30, 0.25, 0.20, 0.33, 0.13, 0.045][what] * size
		var ring := p + Vector3(0, 0.50 * size if what < 5 else 0.34, 0)
		for e: float in [-1.0, 1.0]:
			k.tube("rope", PackedVector3Array([p + b.orthonormalized() * Vector3(0, 0.055 * size, e * half * 0.86), ring]), 0.0016, 3)
		k.tube("rope", PackedVector3Array([ring, Vector3(p.x, _roof(line, p.x), p.z)]), 0.0022, 3)
	z.area(Vector3(0, BENCH + 0.35, -32.2), Vector3.UP, 5.0, 6.4, Color(1.0, 0.92, 0.80), 0.42, 8.5, {"nogi": true, "spec": 0.0, "role": "day"})      # (the day comes up to them off the paving)
	z.thing({"id": "fore.boats", "p": Vector3(0.0, BENCH + 4.3, -33.9), "kind": "look", "reach": 4.4})


static func _roof(line: PackedVector2Array, x: float) -> float:
	for j in line.size() - 1:
		var p := line[j]
		var q := line[j + 1]
		if minf(p.x, q.x) <= x and x <= maxf(p.x, q.x) and absf(q.x - p.x) > 1e-4:
			return lerpf(p.y, q.y, (x - p.x) / (q.x - p.x))
	return line[line.size() / 2].y


## a hull half a metre long, bow to the south: L, B, H its length, breadth and height, up how much its ends rise, full how broad it stays towards them
static func _hull(p: Cd, out: String, inn: String, L: float, B: float, H: float, up: float, full: float) -> void:
	for side: float in [1.0, -1.0]:
		var rows: Array = []
		for j in 19:
			var u := -1.0 + j / 9.0
			var b := B * 0.5 * pow(maxf(0.0, 1.0 - pow(absf(u), full)), 0.62) * (1.0 if side > 0.0 else 0.86)
			var y0 := up * 0.72 * pow(absf(u), 3.2) + (0.0 if side > 0.0 else 0.008)
			var y1 := H + up * pow(absf(u), 2.6)
			var row := PackedVector3Array()
			for i in 11:
				var v := -1.0 + i / 5.0
				row.append(Vector3(signf(v) * b * pow(absf(v), 0.55), lerpf(y0, y1, pow(absf(v), 2.2)), u * L * 0.5))
			rows.append(row)
		p.sheet(out if side > 0.0 else inn, rows, false, side)


static func _boat(k: Cd, what: int) -> String:
	var nm := "votive_%d" % what
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	match what:
		0:      # of reeds, as they build them on the high lake: two bundles, bound, and both ends turned up
			for q: Array in [[-0.038, 0.0, 0.036], [0.038, 0.0, 0.036], [0.0, 0.028, 0.030]]:
				var pts := PackedVector3Array()
				var rr := []
				for j in 13:
					var u := -1.0 + j / 6.0
					pts.append(Vector3(float(q[0]) * (1.0 - pow(absf(u), 3.0)), 0.035 + float(q[1]) + 0.15 * pow(absf(u), 3.4), u * (0.27 - 0.03 * pow(absf(u), 6.0))))
					rr.append(maxf(float(q[2]) * sqrt(maxf(0.0, 1.0 - pow(absf(u), 3.0))), 0.006))
				p.tube("reedm", pts, rr, 8, true)
			for j in 9:
				var u := -0.8 + 0.2 * j
				var ring := PackedVector3Array()
				for i in 13:
					var t := TAU * i / 12.0
					ring.append(Vector3(cos(t) * 0.078 * sqrt(1.0 - 0.7 * u * u), 0.044 + 0.15 * pow(absf(u), 3.4) + sin(t) * 0.043 * sqrt(1.0 - 0.6 * u * u), u * 0.27))
				p.tube("rope", ring, 0.0028, 4)
			p.tube("oak.d", PackedVector3Array([Vector3(0.0, 0.06, 0.05), Vector3(0.0, 0.40, 0.05)]), 0.005, 5)
			p.panel("reedm", Vector3(-0.10, 0.13, 0.058), Vector3(0.10, 0.13, 0.058), Vector3(0.085, 0.38, 0.058), Vector3(-0.085, 0.38, 0.058), Vector3(0, 0, 1))
			p.panel("reedm", Vector3(0.10, 0.13, 0.056), Vector3(-0.10, 0.13, 0.056), Vector3(-0.085, 0.38, 0.056), Vector3(0.085, 0.38, 0.056), Vector3(0, 0, -1))
		1, 4:      # a ferry with its sail set; and the long one, with a roof on it and a row of oars
			_hull(p, "wd.#5a2f22" if what == 1 else "blkw", "oak" if what == 1 else "wd.#7a2a22", 0.60 if what == 1 else 0.66, 0.155 if what == 1 else 0.115, 0.075, 0.095, 2.8)
			if what == 1:
				p.tube("oak", PackedVector3Array([Vector3(0, 0.01, 0.03), Vector3(0, 0.47, 0.03)]), [0.0065, 0.004], 6)
				p.tube("oak", PackedVector3Array([Vector3(-0.15, 0.40, 0.036), Vector3(0.15, 0.43, 0.036)]), 0.0035, 5)
				var rows: Array = []
				for i in 7:
					var row := PackedVector3Array()
					for j in 9:
						var x := -0.145 + 0.29 * j / 8.0
						row.append(Vector3(x * (1.0 - 0.08 * i / 6.0), lerpf(0.13, 0.41, i / 6.0) + 0.05 * x * i / 6.0, 0.040 + 0.055 * sin(PI * j / 8.0) * sin(PI * lerpf(0.10, 0.92, i / 6.0))))
					rows.append(row)
				p.sheet("ln.#c89a5a", rows, false, 1.0, true)
			else:
				p.bx("oak", -0.042, 0.115, -0.10, 0.042, 0.122, 0.12, 0.002)
				for e: float in [-1.0, 1.0]:
					for j in 3:
						p.tube("oak", PackedVector3Array([Vector3(e * 0.038, 0.04, -0.09 + 0.10 * j), Vector3(e * 0.038, 0.116, -0.09 + 0.10 * j)]), 0.0028, 4)
					for j in 7:
						p.tube("wal.p", PackedVector3Array([Vector3(e * 0.03, 0.075, -0.20 + 0.066 * j), Vector3(e * 0.155, -0.012, -0.215 + 0.066 * j)]), 0.0024, 4)
		2:      # a fisher's punt, with a pole
			_hull(p, "wal.p", "wal.p", 0.50, 0.150, 0.050, 0.030, 7.0)
			p.tube("oak.d", PackedVector3Array([Vector3(0.05, 0.055, 0.22), Vector3(-0.03, 0.075, -0.30)]), 0.0038, 5)
			p.bx("oak.d", -0.066, 0.040, -0.09, 0.066, 0.048, -0.055, 0.001)
			p.bx("oak.d", -0.066, 0.040, 0.075, 0.066, 0.048, 0.11, 0.001)
		3:      # cut out of a tin, with the end of a candle in it
			_hull(p, "tin", "copp", 0.40, 0.125, 0.052, 0.050, 2.2)
			p.lathe("candle", PackedVector2Array([Vector2(0.0, 0.010), Vector2(0.013, 0.010), Vector2(0.013, 0.050), Vector2(0.0, 0.052)]), 8)
		5:      # folded out of a form
			for e: float in [-1.0, 1.0]:
				p.panel("page.f", Vector3(e * 0.002, 0.0, e * 0.075), Vector3(e * 0.002, 0.0, -e * 0.075), Vector3(e * 0.046, 0.082, -e * 0.130), Vector3(e * 0.046, 0.082, e * 0.130), Vector3(e, -0.4, 0))
				p.panel("page.f", Vector3(e * 0.0015, 0.0, -e * 0.075), Vector3(e * 0.0015, 0.0, e * 0.075), Vector3(e * 0.0455, 0.082, e * 0.130), Vector3(e * 0.0455, 0.082, -e * 0.130), Vector3(-e, 0.4, 0))
				p.face("page.f", PackedVector3Array([Vector3(e * 0.001, 0.012, 0.060), Vector3(e * 0.001, 0.012, -0.060), Vector3(e * 0.001, 0.120, 0.0)]), Vector3(e, 0, 0))
		_:      # half a nut, a thorn, and somebody's thumbnail of red silk
			var bowl := PackedVector2Array()
			for j in 7:
				var t := j / 6.0
				bowl.append(Vector2(0.022 * sin(t * PI * 0.5), 0.022 * (1.0 - cos(t * PI * 0.5))))
			p.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 1.75)), Vector3.ZERO))
			p.lathe("wal", bowl, 14)
			bowl.reverse()
			for j in bowl.size():
				bowl[j] = bowl[j] * 0.90 + Vector2(0.0, 0.0022)
			p.lathe("oak", bowl, 14, 0.0, TAU, true)
			p.pop()
			p.tube("oak.d", PackedVector3Array([Vector3(0, 0.003, 0), Vector3(0, 0.082, 0)]), 0.0010, 4)
			p.face("sk.#a8241c", PackedVector3Array([Vector3(0.0, 0.022, 0.002), Vector3(0.030, 0.026, 0.006), Vector3(0.0, 0.078, 0.002)]), Vector3(0, 0, 1))
			p.face("sk.#a8241c", PackedVector3Array([Vector3(0.0, 0.022, 0.001), Vector3(0.0, 0.078, 0.001), Vector3(0.030, 0.026, 0.005)]), Vector3(0, 0, -1))
	return nm


# ------------------------------------------------------------------ the river's leap
const LIP := [-10.95, 1.9, -34.95]         # the bronze lip: its water, how wide, where it ends
static func _river(z: Node3D, k: Cd) -> void:
	var x: float = -float(RIVER[0])
	var hw := float(LIP[1]) * 0.5
	Flow.ribbon(k, "wa.run", PackedVector2Array([v2(x, -19.0), v2(x, -33.0)]), 4.4, float(RIVER[2]) + 0.25)
	# the floor narrows to it between two cheeks
	k.quad("bron", Vector3(x - hw - 0.1, float(LIP[0]) - 0.06, Z1 + 0.9), Vector3(x + hw + 0.1, float(LIP[0]) - 0.06, Z1 + 0.9), Vector3(x + hw, float(LIP[0]) - 0.10, LIP[2]), Vector3(x - hw, float(LIP[0]) - 0.10, LIP[2]), Vector3.UP)
	k.bx("bron", x - hw - 0.12, float(LIP[0]) - 0.26, LIP[2], x + hw + 0.12, float(LIP[0]) - 0.11, Z1 + 0.6, 0.03, "")
	for s: float in [-1.0, 1.0]:
		k.bx("bron", x + s * (hw + 0.07) - 0.06, float(LIP[0]) - 0.12, LIP[2], x + s * (hw + 0.07) + 0.06, float(LIP[0]) + 0.22, Z1 + 0.6, 0.02, "")
		k.tube("bron", PackedVector3Array([Vector3(x + s * hw * 0.8, float(LIP[0]) - 0.25, LIP[2] + 0.1), Vector3(x + s * hw * 0.8, float(LIP[0]) - 0.9, Z1 - 0.08), Vector3(x + s * hw * 0.8, float(LIP[0]) - 1.3, Z1 + 0.06)]), [0.09, 0.12, 0.05], 7, true)
	Flow.ribbon(k, "wa.run", PackedVector2Array([v2(x, Z1 + 1.2), v2(x, LIP[2])]), float(LIP[1]), [float(LIP[0]) + 0.05, float(LIP[0])])
	var f := Flow.new()
	var edge := PackedVector3Array()
	for j in 13:
		edge.append(Vector3(x - hw + 2.0 * hw * j / 12.0, LIP[0], LIP[2]))
	var y1 := -29.0
	f.sheet(edge, Vector3(0, 0.2, -3.5), y1, {"seg": 26, "dense": 0.95, "air": 0.30, "grain": 1.2})
	f.sheet(edge, Vector3(0, 0.0, -3.1), y1, {"seg": 22, "dense": 0.55, "air": 0.65, "grain": 2.2})
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for j in 60:      # (loose water: thin, white, and one sees through it)
		f.arc(edge[rng.randi() % 13], Vector3(rng.randf_range(-0.35, 0.35), rng.randf_range(0.0, 0.5), -rng.randf_range(2.7, 4.0)), y1, 0.03, rng.randf_range(0.05, 0.12), 5, 16, rng.randf_range(0.28, 0.60), 0.70)
	f.build(z, "Outfall", {"rate": 1.0, "opacity": 0.9, "far": 900.0})
	var foot := Vector3(x, y1, Z1 - 1.0 - 3.4 * sqrt(2.0 * (float(LIP[0]) - y1) / 9.81))
	Flow.foam(z, foot + Vector3(0, 0.05, 0), 2.6)
	# (what hangs about it is a mist; the drops in it are drops: blown up to be seen from the road they were white balls)
	Flow.spray(z, foot, 1.6, {"amount": 320, "wide": 1.1, "spread": 55.0, "size": 0.38, "far": 120.0})
	Garden.steam(z, foot + Vector3(0, 0.5, 0), 1.2, {"n": 22, "size": 3.0, "up": 1.0, "a": 0.13, "life": 2.6, "far": 260.0})
	Garden.steam(z, foot + Vector3(0, 6.0, 1.0), 1.3, {"n": 16, "size": 3.4, "up": -0.9, "a": 0.07, "life": 3.2, "far": 260.0})
	_basin(z, k, -1.0, y1)
	_basin(z, k, 1.0, y1)
	z.thing({"id": "fore.fall", "p": Vector3(x, lower(11.5) + 1.7, Z0 + 0.5), "kind": "look", "reach": 3.0})


## the upper town's basin: it hangs out over the cliff on a wall of its own, and by six spouts the water carriers' trough is filled (cd_steps.gd `_over`). On the east side there
## is its brother for the nine days in spring: tiled like the other, dry, warm, out of the wind, and the rest of the year full of apricots *(p)*
static func _basin(z: Node3D, k: Cd, s: float, y1: float) -> void:
	var r := Cd.rect2(minf(s * 7.1, s * 16.5), BASIN_N, maxf(s * 7.1, s * 16.5), Z0 - 0.7)
	var inn := Cd.inset(r, 0.55)
	k.prism("poly", r, -52.0, -28.62, {"top": false, "bot": false})
	k.band("cal", Cd.inset(r, -0.08), inn, -28.62)
	k.prism("tl.tq", inn, -30.0, -28.62, {"top": false, "bot": false, "in": true})
	k.sol_box(r[0].x, -52.0, r[0].y, r[2].x, -28.62 if s < 0.0 else -30.0, r[2].y)
	var mouths := PackedFloat32Array()
	for j in 6:
		mouths.append(s * (10.8 + 0.90 * j))
	for x in mouths:
		var p := Vector3(x, -29.5, BASIN_N)
		k.push(Transform3D(Basis(Vector3(-1, 0, 0), Vector3.UP, Vector3(0, 0, -1)), p))
		k.lathe_z("gilt" if s < 0.0 else "bron.v", Vector3(0, 0, 0), 0.24, 0.05, 20)
		k.tube("bron", PackedVector3Array([Vector3(0, 0, 0.02), Vector3(0, 0.02, 0.30), Vector3(0, -0.06, 0.42)]), [0.07, 0.055, 0.06], 8, true)
		k.pop()
	if s < 0.0:
		k.flat("wa.pool", inn, y1)
		var g := Flow.new()
		var into := Steps.y(0.5) + 0.51
		for x in mouths:
			g.arc(Vector3(x, -29.56, BASIN_N - 0.45), Vector3(0, 0, -0.30), into, 0.04, 0.11, 6, 14)
			Flow.foam(z, Vector3(x, into + 0.01, BASIN_N - 0.45 - 0.30 * sqrt(2.0 * (-29.56 - into) / 9.81)), 0.26)
		g.build(z, "Spouts", {"rate": 1.2, "far": 200.0})
		return
	k.flat("tl.tq", inn, -30.0)
	for q: Array in [[inn[0], inn[1]], [inn[1], inn[2]], [inn[2], inn[3]], [inn[3], inn[0]]]:      # (its rim is what one would fall over)
		var a := q[0] as Vector2
		var b := q[1] as Vector2
		var o := (a + b) * 0.5 - (inn[0] + inn[2]) * 0.5
		o = o.normalized() * 0.55
		k.sol_box(minf(minf(a.x, b.x), a.x + o.x), -30.4, minf(minf(a.y, b.y), a.y + o.y), maxf(maxf(a.x, b.x), a.x + o.x), -28.62, maxf(maxf(a.y, b.y), a.y + o.y))
	# apricots laid out on mats, cut side up
	var p := k.piece("apricots")
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 11:
		for j in 7:
			if rng.randf() < 0.05:
				continue
			var c := Vector3(-0.225 + 0.045 * i + rng.randf_range(-0.008, 0.008), 0.0, -0.135 + 0.045 * j + rng.randf_range(-0.008, 0.008))
			var big := rng.randf_range(0.017, 0.0215)
			var ring := PackedVector3Array()
			var low := PackedVector3Array()
			var t0 := rng.randf() * TAU
			for q in 8:
				var t := t0 + TAU * q / 7.0
				var w := big * (1.0 + 0.10 * sin(t * 2.0 + i))
				ring.append(c + Vector3(cos(t) * w, 0.010 + 0.002 * sin(t * 3.0 + j), sin(t) * w))
				low.append(c + Vector3(cos(t) * w * 0.72, 0.0, sin(t) * w * 0.72))
			var dent := PackedVector3Array()
			for q in 8:
				dent.append(c + Vector3(0, 0.0055, 0))
			p.sheet("food.apri", [low, ring, dent], true, 1.0)
	p.settle()
	for q: Array in [[8.55, -43.0, 0.05], [10.2, -42.85, -0.03], [11.95, -43.05, 0.02], [13.6, -42.9, -0.06], [15.1, -42.6, 0.10], [8.6, -40.4, -0.04], [10.3, -40.6, 0.04], [13.7, -40.45, 0.03]]:
		k.push(Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], -30.0, q[1])))
		k.bx("reedm", -0.66, 0.0, -1.02, 0.66, 0.012, 1.02, 0.004, "b")
		for i in 2:
			for j in 6:
				if (i + j * 2 + int(float(q[0]) * 3.0)) % 11 == 4:      # (here somebody could not wait)
					continue
				k.put("apricots", Transform3D(Basis(Vector3.UP, PI * float((i + j) % 2)), Vector3(-0.29 + 0.58 * i, 0.012, -0.83 + 0.332 * j)))
		k.pop()
	z.thing({"id": "fore.dry", "p": Vector3(11.9, -29.6, -41.6), "kind": "look", "reach": 4.0})
