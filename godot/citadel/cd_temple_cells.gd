extends RefCounted
# THE EIGHT CELLS (cd_z_temple.gd): one room, eight times: a white barrel four paces long that springs a little over a sleeper's height, in the far lunette an eye as big as a plate,
# under it a niche for the lamp; along the one side a bench of masonry with a mattress on it. The colour of the owner's Order goes up as high as the abbot reaches, and since the wall has
# begun to lean over by then, so does the colour: its edge runs level round the room, on the end walls as on the curve.
# What is on the other side of the room is its owner's.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Stable := preload("res://citadel/cd_guard_stable.gd")      # (the sparrow is the same one)
const Works := preload("res://citadel/cd_temple_works.gd")
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(1.0, 0.96, 0.88)
const ROBE := "wo.#451a15"
const DARK := "cu.#3b3630"
const WHITE := "lw.#d6cfc0"
const FLOOR := "arga"
const PALE := {"lacquer": "wal", "gold": "brass", "cr": "br", "cloth": "mu.cm", "wood": "wal", "stone": "cu.#6f695e", "tile": "cu.#6f695e", "ceramic": "cu.#54402f"}
const CELLS := [[-36.0, 8.0, -31.6, 12.5, 1], [-36.0, 13.0, -31.6, 17.5, 1], [-36.0, 18.4, -31.6, 22.9, 1], [-36.0, 23.4, -31.6, 28.0, 1],
	[-24.4, 8.0, -20.0, 12.2, 3], [-24.4, 12.7, -20.0, 16.7, 3], [-24.4, 19.3, -20.0, 23.3, 3], [-24.4, 23.8, -20.0, 28.0, 3]]      # x0, z0, x1, z1, the side its door is on
const SPRING := 1.35        # where the vault begins
const RISE := 1.77
const LINE := 2.28          # as high as the abbot reaches
const EYE := 0.17           # half as wide as the eye
## the eight Orders have not agreed on a colour, and up to as high as the abbot reaches each cell has its own: blue (the Azure Dream), crimson (the Flashing Eye), white (the White Lily),
## saffron (the History Monks), gold (the Beacon), green (the Viridian Thought), violet (the Violet Storm), turquoise (the Iridescent)
const OF_ORDER := ["lw.#4b6180", "lw.#734038", "lw.#c4beb0", "lw.#a68a58", "lw.#ad9b66", "lw.#516a53", "lw.#5d516b", "lw.#497676"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## how high the vault stands so far from the middle of the room (hw: half as wide as it is)
static func high(o: float, hw: float) -> float:
	return SPRING + RISE * sqrt(maxf(0.0, 1.0 - pow(o / hw, 2.0)))


static func _barrel(k: Cd, x0: float, x1: float, z0: float, z1: float, colour: String) -> void:
	var hw := (z1 - z0) * 0.5
	var m := (z0 + z1) * 0.5
	var at := func(phi: float) -> PackedVector3Array:
		var row := PackedVector3Array()
		for j in 9:
			row.append(Vector3(lerpf(x0 - 0.02, x1 + 0.02, j / 8.0), SPRING + RISE * sin(phi), m + hw * cos(phi)))
		return row
	var a := asin((LINE - SPRING) / RISE)
	var b := asin((LINE + 0.02 - SPRING) / RISE)
	for q: Array in [[PI, PI - a, 7, colour], [PI - a, PI - b, 1, "pt.#1f1914"], [PI - b, b, 26, WHITE], [b, a, 1, "pt.#1f1914"], [a, 0.0, 7, colour]]:
		var rows: Array = []
		for i in int(q[2]) + 1:
			rows.append(at.call(lerpf(q[0], q[1], float(i) / int(q[2]))))
		var buf := k.buf(str(q[3]))
		var from := buf.v.size()
		k.sheet(str(q[3]), rows, false, 1.0)
		# (its height above the floor, as on the walls under it: what the lime does near the floor and at the height of a hand it is not to do again up here)
		var home := k.xf.affine_inverse()
		for i in range(from, buf.v.size()):
			var p: Vector3 = home * buf.v[i]
			buf.u[i] = v2(p.x if p.z < m or str(q[3]) == WHITE else -p.x, -(SPRING + hw * 1.05 * acos(clampf((m - p.z) / hw, -1.0, 1.0))) if str(q[3]) == WHITE else -p.y)


static func draw(z: Node3D, k: Cd, j: int) -> void:
	var c: Array = CELLS[j]
	var x0: float = c[0]
	var z0: float = c[1]
	var x1: float = c[2]
	var z1: float = c[3]
	var west := int(c[4]) == 1
	var m := v2((x0 + x1) * 0.5, (z0 + z1) * 0.5)
	var hw := (z1 - z0) * 0.5
	var top := SPRING + RISE
	var poly := Cd.rect2(x0, z0, x1, z1)
	var colour: String = OF_ORDER[j]
	var dx := x1 if west else x0
	var back := x0 if west else x1      # the wall across from the door
	var way := 1.0 if west else -1.0    # into the room from it
	var at := func(u: float, y: float, w: float) -> Vector3: return Vector3(back + way * u, y, z0 + w)      # u: from the back wall into the room
	var face := PI * 0.5 * way
	const NICHE := 1.30      # the lamp's, from the wall by the bed
	for e in 4:
		var a := poly[e]
		var b := poly[(e + 1) % 4]
		var fr := Cd.wall_frame(a, b, m, 0.0)
		var s := func(w: float) -> float: return (fr.affine_inverse() * Vector3(a.x, 0.0, w)).x
		var ops: Array = []
		var up := SPRING if e % 2 == 0 else top
		if e == int(c[4]):
			# (the window is on the same hand of the door as it is outside: seen from in here, the other)
			ops.append({"s": s.call(m.y), "w": 0.95, "h": 2.15, "head": "trap", "orders": [], "rev": WHITE, "deep": 0.25})
			ops.append({"s": float(s.call(m.y)) - (1.45 if west else -1.45), "y": 1.15, "w": 0.62, "h": 0.74, "head": "trap", "orders": [], "rev": WHITE, "deep": 0.25, "sill": WHITE})
		elif e % 2 == 1:
			var eye := {"s": s.call(m.y), "y": 2.64 - EYE, "w": EYE * 2.0, "h": EYE * 2.0, "head": "circle", "n": 26, "orders": [], "rev": WHITE, "deep": 0.62, "sill": "", "open": true, "window": true}
			ops.append(eye)
			Rooms._window(z, fr, eye)
			ops.append({"s": s.call(z0 + NICHE), "y": 1.02, "w": 0.26, "h": 0.40, "head": "persian", "n": 8, "orders": [], "rev": "lw.#6b6156", "fill": "lw.#5d5349", "fill_d": 0.20, "sill": "cu.sl", "pic": false})      # (smoked)
		k.wall2(a, b, m, 0.0, up, ops, [[0.0, 0.10, DARK, 0.012], [0.10, minf(LINE, up), colour]] + ([] if e % 2 == 0 else [[LINE, LINE + 0.02, "pt.#1f1914"], [LINE + 0.02, up, WHITE]]), {"t": 0.3})
		if e % 2 == 1 and e != int(c[4]):
			k.push(fr)
			k.put(Parts.soot(k, true, 1.05), Transform3D(Basis.IDENTITY, Vector3(s.call(z0 + NICHE), 1.30, 0.0025)))
			k.pop()
	for e: Array in [[z0 - 0.3, z0], [z1, z1 + 0.3]]:      # (and up where the vault is, for whoever leans on it)
		k.sol_box(x0, SPRING, e[0], x1, 3.2, e[1])
	_barrel(k, x0, x1, z0, z1, colour)
	k.flat(FLOOR, poly, 0.0)
	Rooms.shade_top(z, poly, 3.42)
	# the lamp in its niche; the day, by the door, and through the eye
	var l: Vector3 = at.call(-0.10, 1.02, NICHE)
	k.lathe_at("cu.#4b4439", v2(l.x, l.z), PackedVector2Array([v2(0.045, 1.024), v2(0.050, 1.034), v2(0.030, 1.046), v2(0.0, 1.046)]), 14)
	Parts.oil_cup(k, l + Vector3(0, 0.135, 0), 0.95, "g.oil", "bron")
	z.omni(at.call(0.16, 1.26, NICHE), WARM, 0.50, 4.6, {"nogi": true, "fog": 0.25, "spec": 0.2, "role": "eve", "by": 0.0})
	z.area(Vector3(dx - way * 0.02, 1.3, m.y), Vector3(-way, -0.1, 0), 0.9, 2.0, DAY, 0.62, 5.0, {"role": "day", "nogi": true, "spec": 0.1})
	z.omni(at.call(0.30, 2.62, m.y - z0), Color(0.93, 0.97, 1.0), 0.16, 3.0, {"role": "day", "nogi": true, "spec": 0.0})
	if west:
		z.spot(at.call(0.02, 2.64, m.y - z0), at.call(4.4, 0.62, m.y - z0 + 1.30), Color(1.0, 0.91, 0.74), 15.0, 6.5, 4.2, {"role": "day", "fog": 3.0, "edge": 0.22, "spec": 0.0, "gi": 1.0})
	z.probe(Vector3(m.x, 1.6, m.y), Vector3(x1 - x0, top + 0.2, z1 - z0), {"interior": true, "box": true, "ambc": Color(0.95, 0.88, 0.78), "ambe": 0.25, "off": Vector3.ZERO})
	_bed(z, k, j, at, way, colour)
	_door(k, j, dx, way, m.y)
	# a board over the bed: a bowl, a cup, and what he counts on
	var by: Vector3 = at.call(0.0, 1.36, 0.62)
	k.push(Transform3D(Basis(Vector3.UP, face), by))
	k.bx("wal.o", -0.34, 0.0, 0.0, 0.34, 0.026, 0.17, 0.004)
	for s: float in [-0.24, 0.24]:
		k.tube("wal.o", PackedVector3Array([Vector3(s, 0.0, 0.14), Vector3(s, -0.10, 0.0)]), 0.010, 6)
	k.lathe_at("bron", v2(-0.17 + 0.02 * (j % 3), 0.085), PackedVector2Array([v2(0.0, 0.028), v2(0.030, 0.028), v2(0.055, 0.045), v2(0.068, 0.080), v2(0.070, 0.092), v2(0.066, 0.090), v2(0.050, 0.050), v2(0.0, 0.038)]), 20)
	k.lathe_at("cu.#54402f", v2(0.02, 0.09), PackedVector2Array([v2(0.0, 0.028), v2(0.026, 0.028), v2(0.033, 0.050), v2(0.035, 0.085), v2(0.032, 0.085), v2(0.028, 0.045), v2(0.0, 0.040)]), 14)
	var beads := PackedVector3Array()
	for i in 29:
		var a := TAU * i / 28.0
		beads.append(Vector3(0.24 + sin(a) * 0.045 * (1.0 + 0.3 * cos(a)), -0.12 + cos(a) * 0.125, 0.150 + 0.010 * cos(a)))
	k.tube("maho", beads, 0.0055, 6)
	k.pop()
	k.bx("reedm", minf(back + way * 0.35, back + way * 1.85), 0.0, z0 + 1.02, maxf(back + way * 0.35, back + way * 1.85), 0.010, z0 + 1.74, 0.0, "b")
	k.put(Sets.slippers(k, ["le.#4a3323", "le.#3a2a22", "wo.#5c4636"][j % 3]), Transform3D(Basis(Vector3.UP, -face + 0.12 * sin(j * 2.0)), at.call(2.32, 0.0, 0.42)))
	_own(z, k, j, at, way, face, hw, z1)
	z.thing({"id": "temple.cell.%d" % (j + 1), "p": at.call(1.6, 1.0, 3.2), "kind": "look", "reach": 2.8})


## the bench: limed like the wall it belongs to, its edge a board that has been sat on
static func _bed(z: Node3D, k: Cd, j: int, at: Callable, way: float, colour: String) -> void:
	const L := 2.08
	const W := 0.92
	const Y := 0.40
	k.push(Transform3D(Basis(Vector3(way, 0, 0), Vector3.UP, Vector3(0, 0, way)), at.call(0.0, 0.0, 0.0)))      # x: into the room; its z runs away from the side wall in the west cells
	var o := way
	var z_ := func(w: float) -> float: return w * o
	var box := func(key: String, u0: float, y0: float, w0: float, u1: float, y1: float, w1: float, b: float, skip: String) -> void:
		k.bx(key, u0, y0, minf(z_.call(w0), z_.call(w1)), u1, y1, maxf(z_.call(w0), z_.call(w1)), b, skip)
	box.call(colour, 0.0, 0.0, 0.0, L, Y - 0.045, W, 0.03, "b")
	box.call("scrub.d", 0.0, Y - 0.045, 0.0, L + 0.02, Y, W + 0.02, 0.012, "b")
	k.sol_box(0.0, 0.0, minf(0.0, z_.call(W)), L, Y + 0.06, maxf(0.0, z_.call(W)))
	# straw, wool, and a pillow with a head's hollow in it
	var ol := PackedVector2Array()
	for q: Array in [[0.07, 0.03], [1.97, 0.03], [2.02, 0.08], [2.02, 0.82], [1.97, 0.87], [0.07, 0.87], [0.02, 0.82], [0.02, 0.08]]:
		ol.append(v2(q[0], z_.call(q[1])))
	if o < 0.0:
		ol.reverse()
	var mid := v2(1.02, z_.call(0.45))
	k.loft("mu.#a89a80", [[ol, Y], [Cd.scaled(ol, 1.004, mid), Y + 0.035], [ol, Y + 0.075], [Cd.scaled(ol, 0.965, mid), Y + 0.095]])
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * o), Vector3(0.24, Y + 0.09, z_.call(0.45))))
	k.put(Parts.pillow(k, "wo.#4a3130", 0.52, 0.30, 0.09), Transform3D.IDENTITY)
	k.pop()
	if j != 7:      # (his is folded in the chest)
		k.put(Parts.folded(k, ROBE, 0.70, 0.44, 5, 0.026), Transform3D(Basis(Vector3.UP, PI * 0.5 * o + 0.05 * sin(j * 1.7)), Vector3(1.74, Y + 0.092, z_.call(0.45))))
	k.pop()
	z.bed(at.call(1.06, Y + 0.10, 0.45), Vector3(way, 0, 0))


## a rod on two pegs, and a length of felt that is pushed aside by day
static func _door(k: Cd, j: int, dx: float, way: float, mz: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 * way), Vector3(dx, 0.0, mz)))      # (from the door into the room: +z)
	k.tube("wal.o", PackedVector3Array([Vector3(-0.72, 2.235, 0.070), Vector3(0.72, 2.235, 0.070)]), 0.015, 9, true)
	for s: float in [-0.62, 0.62]:
		k.tube("wal.o", PackedVector3Array([Vector3(s, 2.205, 0.0), Vector3(s, 2.212, 0.085), Vector3(s, 2.235, 0.100)]), 0.010, 6, true)
	if j != 7:
		const TIE := 1.18
		var side := 1.0      # (away from the window)
		Parts.cloth(k, ROBE, 1.05, 2.10, 30, 16, func(u: float, v: float) -> Vector3:
			var y := 2.22 - v * 2.10
			var t := clampf((2.22 - y) / (2.22 - TIE), 0.0, 1.0)
			var wide := lerpf(0.40, 0.135, pow(t, 1.6)) if y > TIE else lerpf(0.135, 0.25, clampf((TIE - y) / 0.55, 0.0, 1.0))
			var amp := lerpf(0.020, 0.040, t)
			return Vector3(side * (0.72 - u * wide - 0.05 * t), y - 0.05 * sin(PI * u) * v, 0.075 + amp * sin(u * TAU * 5.0 + 0.4) * (0.5 + 0.5 * sin(v * 2.0 + 0.8)) + 0.016 * sin(v * 5.0 + u * 3.0)), true, true)
		var cord := PackedVector3Array()
		for i in 15:
			var a := TAU * i / 14.0
			cord.append(Vector3(side * (0.602 + cos(a) * 0.080), TIE + 0.022 * sin(a), 0.075 + sin(a) * 0.050))
		k.tube("rope", cord, 0.008, 6)
		k.tube("rope", PackedVector3Array([Vector3(side * 0.672, TIE, 0.045), Vector3(side * 0.75, TIE + 0.10, 0.004)]), 0.006, 5)
		k.tube("wal.o", PackedVector3Array([Vector3(side * 0.75, TIE + 0.10, 0.0), Vector3(side * 0.75, TIE + 0.115, 0.045)]), 0.009, 6, true)
	k.pop()


## what is his
static func _own(z: Node3D, k: Cd, j: int, at: Callable, way: float, face: float, hw: float, z1: float) -> void:
	match j:
		0:      # a cage, whose door has been away for six years. It comes back to sleep *(p)*
			var c: Vector3 = at.call(1.75, 0.0, 3.25)
			var y1 := high(3.25 - hw, hw)
			k.tube("rope", PackedVector3Array([c + Vector3(0, 2.02, 0), c + Vector3(0, y1 + 0.01, 0)]), 0.005, 5)
			k.lathe_at("iron", v2(c.x, c.z), PackedVector2Array([v2(0.0, y1 - 0.016), v2(0.024, y1 - 0.012), v2(0.028, y1 + 0.01)]), 12)
			k.put(_cage(k), Transform3D(Basis(Vector3.UP, face + 0.7), c + Vector3(0, 1.56, 0)))
			k.put(Stable._sparrow(k), Transform3D(Basis(Vector3.UP, face + 0.25), c + Vector3(0, 1.56 + 0.166, 0)))
			k.put(Shed.basket(k, "sd.#a98a55", 0.13), Transform3D(Basis.IDENTITY, at.call(1.15, 0.0, 4.05)))
			k.put(Works.stool(k), Transform3D(Basis(Vector3.UP, 0.8), at.call(2.75, 0.0, 3.7)))
		1:      # a drum, and marks on the wall where he has been asked to stop
			z.prop("xanadu_common_hour_drum", at.call(1.2, 0.0, 3.45), face + 0.3, 1.0, PALE)
			k.put(Works.stool(k), Transform3D(Basis(Vector3.UP, 0.4), at.call(2.3, 0.0, 3.3)))
			var coal := RandomNumberGenerator.new()
			coal.seed = 44
			for row in 4:
				for f in 7:
					if row == 3 and f > 3:
						break
					for s in (4 if row < 3 or f < 3 else 2):      # (in fours. The last four has two, so far)
						var w := 2.72 + 0.200 * f + 0.034 * s + coal.randf_range(-0.004, 0.004)
						var y := 1.88 - 0.17 * row + coal.randf_range(-0.008, 0.008)
						var h := coal.randf_range(0.075, 0.105)
						var lean := coal.randf_range(-0.012, 0.020)
						k.quad("pt.#1b1714", at.call(0.0035, y, w), at.call(0.0035, y, w + 0.0075), at.call(0.0035, y + h, w + 0.0075 + lean), at.call(0.0035, y + h, w + lean), Vector3(way, 0, 0))
		2:      # clay figures the length of a thumb, one a day; and today's, which is still wet
			var fig := _figure(k, "terr")
			var rng := RandomNumberGenerator.new()
			rng.seed = 5
			for s in 6:
				var y := 0.42 + 0.34 * s
				var w1 := 4.40      # as far as the vault lets it go
				while high(w1 - hw, hw) < y + 0.14:
					w1 -= 0.02
				var a: Vector3 = at.call(0.0, y - 0.024, 2.62)
				var b: Vector3 = at.call(0.27, y, w1)
				k.bx("wood", minf(a.x, b.x), a.y, a.z, maxf(a.x, b.x), y, b.z, 0.003)
				for w: float in [2.72, w1 - 0.10]:
					k.tube("wood", PackedVector3Array([at.call(0.20, y - 0.024, w), at.call(0.0, y - 0.15, w)]), 0.010, 6)
				for d in 2:
					var q := 0
					while 2.67 + q * 0.055 < w1 - 0.03:
						if s < 5 or q * 2 + d < 23:      # (the last shelf is not full yet)
							k.put(fig, Transform3D(Basis(Vector3.UP, face + rng.randf_range(-0.2, 0.2)).scaled(Vector3.ONE * rng.randf_range(0.9, 1.15)), at.call(0.08 + 0.11 * d, y, 2.67 + q * 0.055)))
						q += 1
			k.put(Works.table(k, 1.10, 0.60), Transform3D(Basis.IDENTITY, at.call(2.15, 0.0, 3.75)))
			k.sol_box(at.call(2.15, 0, 0).x - 0.55, 0.0, z1 - 1.05, at.call(2.15, 0, 0).x + 0.55, 0.8, z1 - 0.45)
			k.put(_figure(k, "clay.wet"), Transform3D(Basis(Vector3.UP, 0.4).scaled(Vector3.ONE * 1.05), at.call(2.02, 0.80, 3.62)))
			k.lathe_at("clay.wet", v2(at.call(2.42, 0, 0).x, at.call(0, 0, 3.80).z), PackedVector2Array([v2(0.082, 0.80), v2(0.090, 0.825), v2(0.074, 0.868), v2(0.040, 0.892), v2(0.0, 0.896)]), 16)
			k.bx("wal.o", at.call(2.20, 0, 0).x - 0.004, 0.80, at.call(0, 0, 3.58).z, at.call(2.20, 0, 0).x + 0.010, 0.806, at.call(0, 0, 3.72).z, 0.001)
			k.put(Works.stool(k), Transform3D(Basis(Vector3.UP, 0.2), at.call(2.10, 0.0, 3.02)))
		3:      # books, on every flat thing including the floor
			k.put(Craft.bookcase(k, 1.50, 2.12, 5, 31, {"wood": "wal", "tome": "tome", "silk": 0.42, "d": 0.36}), Transform3D(Basis(Vector3.UP, face), at.call(0.01, 0.0, 3.30)))
			var rng := RandomNumberGenerator.new()
			rng.seed = 9
			for q: Array in [[0.62, 2.40, 0.62], [0.95, 4.20, 1.52], [1.24, 4.22, 1.30], [1.55, 4.18, 1.62], [1.86, 4.23, 0.94], [2.17, 4.17, 1.42], [2.50, 4.22, 1.10], [2.80, 4.14, 0.52], [1.34, 3.86, 0.40], [2.02, 3.82, 0.70], [3.72, 4.24, 1.18], [3.98, 3.95, 0.34]]:
				var y := 0.0
				var o: Vector3 = at.call(q[0], 0.0, q[1])
				while y < float(q[2]):
					var h := rng.randf_range(0.032, 0.088)
					var w := rng.randf_range(0.19, 0.27)
					var d := rng.randf_range(0.26, 0.34)
					k.push(Transform3D(Basis(Vector3.UP, PI + rng.randf_range(-0.16, 0.16)), o + Vector3(rng.randf_range(-0.012, 0.012), y, rng.randf_range(-0.012, 0.012))))
					Craft._tome(k, "tome", Vector3(0, 0, d * 0.5), w, h - 0.002, d, 0.0, 2 if rng.randf() < 0.22 else (1 if rng.randf() < 0.4 else 0), rng.randi() % 128, true)
					k.pop()
					y += h
				if float(q[2]) > 0.6:
					k.sol_box(o.x - 0.13, 0.0, o.z - 0.17, o.x + 0.13, float(q[2]), o.z + 0.17)
		4:      # a telescope, pointed at the wall by day so that nobody bumps it; and what he saw
			z.prop("jimjam_court_telescope", at.call(1.3, 0.0, 3.1), 0.9, 1.0, PALE)
			k.put(Works.table(k, 1.10, 0.56), Transform3D(Basis.IDENTITY, at.call(2.95, 0.0, 3.80)))
			k.sol_box(at.call(2.95, 0, 0).x - 0.55, 0.0, z1 - 0.70, at.call(2.95, 0, 0).x + 0.55, 0.8, z1 - 0.12)
			k.put(Works.stool(k), Transform3D(Basis(Vector3.UP, 0.9), at.call(2.90, 0.0, 3.12)))
			for q in 6:
				k.push(Transform3D(Basis(Vector3.UP, 0.3 * sin(q * 2.3) + 0.1), at.call(2.60 + 0.13 * q, 0.8015 + 0.0009 * q, 3.78 + 0.05 * sin(q * 1.9))))
				k.bx(["page.a", "page.h", "page.d"][q % 3], -0.115, 0.0, -0.085, 0.115, 0.0008, 0.085, 0.0, "b")
				k.pop()
			Parts.oil_cup(k, at.call(3.40, 0.90, 3.94), 0.9, "g.lees", "bron")
		5:
			_tray(k, at)
		6:      # boots with nails in them, a rope, a picture of the mountain he fell off
			k.put(Sets.boots(k, "le.#3a2a1c"), Transform3D(Basis(Vector3.UP, face + 0.15), at.call(0.38, 0.0, 3.02)))
			var other := Transform3D(Basis(Vector3.UP, face - 0.5) * Basis(Vector3.RIGHT, -PI * 0.5), at.call(0.52, 0.10, 3.55))      # (the older pair lie on their backs, and show what is under them)
			k.put(Sets.boots(k, "le.#54402a"), other)
			for s: float in [-1.0, 1.0]:
				for i in 11:
					var a := TAU * i / 11.0
					k.ball("fe", other * Vector3(s * 0.075 + cos(a) * 0.036, -0.002, -0.002 + sin(a) * 0.125), 0.0052, 6)
			var coil := PackedVector3Array()
			for q in 97:
				var a := TAU * q / 16.0
				coil.append((at.call(0.10 + 0.012 * sin(q * 0.4), 1.52, 3.42) as Vector3) + Vector3(0, cos(a) * (0.26 + 0.008 * sin(q)), sin(a) * 0.17))
			k.tube("rope", coil, 0.012, 6)
			k.tube("wal.o", PackedVector3Array([at.call(0.0, 1.76, 3.42), at.call(0.15, 1.79, 3.42)]), 0.014, 7, true)
			k.push(Transform3D(Basis(Vector3.UP, face), at.call(0.012, 1.18, 2.35)))
			k.bx("wal.o", -0.62, -0.02, 0.0, 0.62, 0.86, 0.03, 0.0, "n")
			k.panel(z.mats.call("pic", "pi.peak", 1.16, 0.80, {}), Vector3(-0.58, 0.02, 0.034), Vector3(0.58, 0.02, 0.034), Vector3(0.58, 0.82, 0.034), Vector3(-0.58, 0.82, 0.034), Vector3.BACK)
			k.pop()
			k.put(Works.stool(k), Transform3D(Basis(Vector3.UP, 0.5), at.call(1.75, 0.0, 2.75)))
		7:      # packed. He has been about to leave for eleven years *(p)*
			z.prop("xanadu_common_chest", at.call(1.1, 0.0, 3.4), face, 1.0, PALE)
			z.prop("xanadu_common_chest", at.call(2.5, 0.0, 3.7), face + PI * 0.5, 1.0, PALE)
			z.prop("xanadu_court_strongbox", at.call(3.55, 0.0, 0.62), face + PI, 1.0, PALE)


## withes over a round board, drawn together at the top; where its door has been there are two hinges of string
static func _cage(k: Cd) -> String:
	var nm := "wicker_cage"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	k.shadeless(nm)
	const N := 24
	var prof := [v2(0.148, 0.018), v2(0.160, 0.09), v2(0.163, 0.18), v2(0.150, 0.27), v2(0.112, 0.35), v2(0.055, 0.41), v2(0.012, 0.44)]
	p.lathe("wal.o", PackedVector2Array([v2(0.0, 0.0), v2(0.155, 0.0), v2(0.160, 0.006), v2(0.160, 0.022), v2(0.150, 0.022), v2(0.150, 0.012), v2(0.0, 0.012)]), 28)
	var out := func(t: float, a: float) -> Vector3:
		var i := clampi(int(t * 6.0), 0, 5)
		var q: Vector2 = (prof[i] as Vector2).lerp(prof[i + 1], t * 6.0 - i)
		return Vector3(sin(a) * q.x, q.y, cos(a) * q.x)
	for j in N:
		var a := TAU * j / N
		var pts := PackedVector3Array()
		for i in 13:
			if i < 6 and (j <= 1 or j == N - 1):      # (what was the door)
				continue
			pts.append(out.call(i / 12.0, a))
		p.tube("wick", pts, 0.0022, 5)
	for t: float in [0.0, 0.22, 0.5, 0.76]:
		var ring_ := PackedVector3Array()
		for i in 31:
			var a := TAU * i / 30.0
			if t == 0.22:      # (from the one doorpost round to the other)
				a = lerpf(TAU * 2.0 / N, TAU * (N - 2.0) / N, i / 30.0)
			ring_.append(out.call(t, a))
		p.tube("wick", ring_, 0.0030, 5)
	p.tube("wal.o", PackedVector3Array([Vector3(-0.160, 0.160, 0.0), Vector3(0.160, 0.160, 0.0)]), 0.0045, 6)
	p.lathe_at("cu.#54402f", v2(-0.085, -0.05), PackedVector2Array([v2(0.0, 0.012), v2(0.022, 0.012), v2(0.030, 0.034), v2(0.026, 0.034), v2(0.018, 0.018), v2(0.0, 0.018)]), 12)
	p.tube("rope", PackedVector3Array([Vector3(0, 0.44, 0), Vector3(0, 0.47, 0)]), 0.006, 5)
	return nm


## a garden in a tray
static func _tray(k: Cd, at: Callable) -> void:
	k.push(Transform3D(Basis.IDENTITY, at.call(1.05, 0.0, 3.2)))
	k.sb("wal.o", -0.75, 0.44, -0.55, 0.75, 0.58, 0.55, 0.01, "b")
	for sx: float in [-0.65, 0.65]:
		for sz: float in [-0.45, 0.45]:
			k.bx("wal.o", sx - 0.04, 0.0, sz - 0.04, sx + 0.04, 0.44, sz + 0.04, 0.0, "tb")
	k.sol_box(-0.75, 0.0, -0.55, 0.75, 0.6, 0.55)
	var hill: Array = []
	for a in 9:
		var row := PackedVector3Array()
		for b in 13:
			var x := -0.72 + 1.44 * b / 12.0
			var y := -0.52 + 1.04 * a / 8.0
			row.append(Vector3(x, 0.565 + 0.10 * exp(-pow((x - 0.3) / 0.25, 2.0) - pow((y + 0.1) / 0.25, 2.0)) + 0.06 * exp(-pow((x + 0.4) / 0.2, 2.0) - pow(y / 0.3, 2.0)), y))
		hill.append(row)
	k.sheet("velm", hill, false, -1.0)
	# a lake; a tree of moss on the hill; a path from the lake up to a wall, no longer than a hand, with a gate in it
	k.lathe_at("river", v2(-0.36, 0.33), PackedVector2Array([v2(0.150, 0.566), v2(0.146, 0.577), v2(0.128, 0.579), v2(0.122, 0.570)]), 26)
	k.flat("wa.still", Cd.ring(26, 0.127, v2(-0.36, 0.33)), 0.5735, true)
	k.tube("bark.c", PackedVector3Array([Vector3(0.30, 0.655, -0.06), Vector3(0.315, 0.700, -0.055), Vector3(0.300, 0.752, -0.070), Vector3(0.325, 0.800, -0.065)]), [0.011, 0.008, 0.006, 0.004], 7)
	for q: Array in [[0.33, 0.812, -0.065, 0.048], [0.272, 0.770, -0.080, 0.036], [0.362, 0.768, -0.040, 0.033], [0.305, 0.788, -0.020, 0.030]]:
		k.ball("moss", Vector3(q[0], q[1], q[2]), q[3], 12, 0.62)
	var trail := PackedVector3Array()
	var wide := PackedVector3Array()
	for i in 13:
		var t := i / 12.0
		var x := lerpf(-0.18, 0.56, t) + 0.05 * sin(t * 6.0)
		var w := lerpf(0.36, 0.22, t) + 0.07 * sin(t * 4.4)
		trail.append(Vector3(x, 0.568 + 0.004, w - 0.016))
		wide.append(Vector3(x, 0.568 + 0.004, w + 0.016))
	k.rule("sand", trail, wide, 1.0)
	for q: Array in [[0.02, 0.198], [0.262, 0.46]]:      # (on either hand of the gate)
		k.bx("pt.wh", 0.590, 0.560, q[0], 0.606, 0.622, q[1], 0.001, "b")
		k.bx("cu.bk", 0.586, 0.622, q[0], 0.610, 0.628, q[1], 0.001)
	for w: float in [0.198, 0.262]:
		k.bx("wal", 0.588, 0.560, w - 0.004, 0.608, 0.652, w + 0.004, 0.0, "b")
	k.bx("wal", 0.586, 0.650, 0.186, 0.610, 0.658, 0.274, 0.001)
	k.push(Transform3D(Basis(Vector3.UP, 0.75), Vector3(0.598, 0.563, 0.203)))      # it stands open
	k.bx("wd.#7d2a1e", -0.0025, 0.0, 0.0, 0.0025, 0.080, 0.052, 0.0)
	k.pop()
	k.lathe_at("brass", v2(0.735, 0.30), PackedVector2Array([v2(0.0100, 0.580), v2(0.0096, 0.584), v2(0.0082, 0.598), v2(0.0056, 0.6040), v2(0.0, 0.6055)]), 14)      # his watering can
	for q: Array in [[0.05, 0.57, 0.2, 0.16, 0], [-0.1, 0.57, 0.3, 0.10, 2], [0.45, 0.60, -0.25, 0.13, 1]]:
		k.put(Garden.boulder(k, q[4]), Transform3D(Basis(Vector3.UP, 1.0).scaled(Vector3.ONE * float(q[3])), Vector3(q[0], q[1], q[2])))
	k.pop()
	k.put(Parts.ewer(k, 0.24, "bron"), Transform3D(Basis.IDENTITY, at.call(2.1, 0.0, 3.5)))


## a figure of clay as long as a thumb
static func _figure(k: Cd, key: String) -> String:
	var nm := "clay_figure_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 14.0)
	k.shadeless(nm)
	Parts.turn(p, key, [[0.022, 0.0], [0.024, 0.010], [0.015, 0.030], [0.017, 0.044], [0.007, 0.054], [0.011, 0.066], [0.008, 0.078], [0.0, 0.086]], 7)
	return nm


## the backs of the eight vaults as they lie on the roof, and what is hung over them to air (the shell's: at the height of its deck)
static func backs(k: Cd, y: float) -> void:
	for j in CELLS.size():
		var c: Array = CELLS[j]
		var m := (float(c[1]) + float(c[3])) * 0.5
		var hw := (float(c[3]) - float(c[1])) * 0.5 - 0.05
		var x0 := float(c[0]) - 0.30
		var x1 := float(c[2]) + 0.30
		var arch := func(x: float, over: float) -> PackedVector3Array:
			var row := PackedVector3Array()
			for i in 15:
				var a := PI * i / 14.0
				row.append(Vector3(x, y + (0.46 + over) * sin(a) - 0.02, m - (hw + over * 0.4) * cos(a)))
			return row
		k.sheet("pt.wh", [arch.call(x1, 0.0), arch.call(x0, 0.0)], false, 1.0)
		for e: Array in [[x0, -1.0], [x1, 1.0]]:
			var l := PackedVector2Array()
			for p: Vector3 in arch.call(e[0], 0.0):
				l.append(v2(p.z, p.y))
			k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(e[0], 0, 0)))
			k.plate("pt.wh", l, 0.0, {"back": float(e[1]) > 0.0})
			k.pop()
		if j % 3 != 1:
			var w := (float(c[0]) + float(c[2])) * 0.5 + 0.35 * sin(j * 2.0)
			var key: String = ["wo.#5c2a20", "wo.#6a5a45", "wo.#451a15"][j % 3]
			var rows: Array = []
			for q: float in [w + 0.85, w - 0.85]:
				rows.append((arch.call(q, 0.035) as PackedVector3Array).slice(3, 12 if j % 2 == 0 else 13))
			k.sheet(key, rows, false, 1.0, true)
