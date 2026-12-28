extends RefCounted
## THE ROOM OF STRINGS AND SWORDS (second draft, 2026-12-27). It had been a violet lounge with gold boards on the wall. The idea now is a case: the Violet Storm have one box for the
## bow, one for the blade and one for the lute, and this is the box for all the boxes. Below, the walls are lined with stamped leather and hold open presses with velvet in them;
## above, plaster is cut through in the shapes of flasks and lutes, a hand deep, each with a small lamp at its foot, and climbs so, row over row and smaller and smaller, up a cove
## to a lid of the same leather. Plum, going to indigo overhead; saffron; raw wood. Axes: the Wheel House's own.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const SCREEN := 0.24      # the plaster stands so far before the wall
const DEEP := 0.155       # ... and the shapes go so deep
const Y0 := 2.95          # where it begins
const Y1 := 4.62          # where it leaves the upright
const OVER := 1.75        # how far the cove comes in
const UP := 1.50          # and how much it climbs meanwhile
const LIMES := ["ta.#5d3b58", "ta.#4f395f", "ta.#3d3460", "ta.#2a2a54"]
const WOOD := "wal.p"


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.violet", {
		"floor": {"key": "maho", "border": [[0.30, "blk"], [0.04, "brass"]]},
		"bands": [[0.0, 0.2, "blk"], [0.2, 2.70, "skin.s"], [2.70, 2.80, WOOD, 0.02], [2.80, 99.0, "ta.#3a2a3c"]],
		"door": {"g": {"orders": [[0.08, -0.05, "gilt"], [0.24, 0.05, "gn.vi"], [0.06, 0.06, "gilt"]], "rev": "ta.#5d3b58"}},
		"wall": [], "ceil": {"k": "none"}},
		{"win": {0: [{"x": 0.0, "y": 0.9, "w": 2.6, "h": 3.3, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.18, 0.05, "gn.vi"], [0.05, 0.05, "gilt"]], "rev": "ta.#5d3b58", "fill": "gl.oros", "fill_d": 0.4, "pic": true, "lamp": [Color(1.0, 0.94, 0.88), 2.6, 12.0, 0.6]}]}})
	Rooms.shade_top(z, r["poly"], float(r["y"]) + float(r["h"]) + 0.45)
	_plaster(z, r)
	_lid(k, r["poly"])
	# on both sides of the window what one plays in here; along the whole of the west wall the blades
	Sets.on(z, r, 0, func(_L: float) -> void:
		for s: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis.IDENTITY, Vector3(s * 3.16, 0.52, 0)))
			_press(k, 2.36, 1.98)
			for q in 4:
				var x := s * (-0.86 + 0.575 * q)
				var y: float = [1.80, 1.84, 1.76, 1.84][q]
				k.tube("gilt", PackedVector3Array([Vector3(x, y - 0.002, 0.045), Vector3(x, y, 0.095), Vector3(x, y + 0.014, 0.102)]), 0.0050, 7, true)
				var kind: int = ([0, 1, 0, 2] if s < 0.0 else [0, 2, 0, 1])[q]
				k.put(Craft.lute(k, kind, ["wal", "maho", "maho", "wal"][q], "wal.p" if q % 3 else "lutew"), Transform3D(Basis(Vector3(0, 0, 1), 0.03 * sin(x * 4.0)).scaled(Vector3.ONE * (1.12 if kind == 0 else 1.0)), Vector3(x, y, 0.060)))
			k.pop()
		k.put(Craft.chang(k), Transform3D(Basis(Vector3.UP, -0.42), Vector3(-5.75, 0.0, 0.62)))
		k.sol_box(-5.95, 0.0, 0.25, -5.15, 1.2, 0.95))
	Sets.on(z, r, 1, func(_L: float) -> void:
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.42, 0)))
		_press(k, 7.2, 2.14)
		for q in 12:
			var x := -3.19 + 0.58 * q
			k.put(blade(k, q % 4), Transform3D(Basis.IDENTITY, Vector3(x, 1.80, 0.120)))
			for s: float in [-1.0, 1.0]:      # it hangs by its guard on two pegs of horn
				k.tube("horn", PackedVector3Array([Vector3(x + s * 0.052, 1.768, 0.035), Vector3(x + s * 0.052, 1.772, 0.150), Vector3(x + s * 0.052, 1.790, 0.158)]), 0.008, 7, true)
		k.pop())
	z.area(Vector3(-21.25, 6.9 - 4.5 + 0.22, 15.25), Vector3(-0.45, -1.0, 0.0), 6.4, 0.10, Color(1.0, 0.93, 0.84), 1.5, 3.2, {"gi": 0.5, "spec": 1.6})
	for s: float in [-1.0, 1.0]:
		z.area(Vector3(-15.25 - s * 3.16, 2.54, 21.30), Vector3(0.0, -1.0, 0.45), 2.0, 0.10, Color(1.0, 0.90, 0.76), 0.9, 2.8, {"gi": 0.5, "spec": 0.8})
	_drum(z)
	_cases(z, r)
	Rooms.furnish(z, r, [["xanadu_court_dulcimer", 0.0, 3.6, 170.0], ["xanadu_arms_bow_rack", -5.4, -5.8, 0.0]], {"cr": "pl", "or": "oc", "ma": "br", "pk": "pl", "mg": "pl", "ro": "pl"})
	Sets.carpet(z, r, "rg.eye", 3.0, 4.5, 0.0, 0.15, 0.0, "rp.#3a1c34")
	Sets.put(z, r, Regalia.armour(k, "pl", "silv"), -6.1, 5.0, 100.0)
	Sets.put(z, r, Regalia.armour(k, "bk", "bron"), -5.0, 6.1, 150.0)
	Sets.round_seats(z, r, 0.0, 0.0, 2.9, 7, ["vt.#3f1f3c", "le.#b07f33", "da.#2b3568", "le.#8c5a26"], 0.6, 0.62)
	Sets.hung(z, r, "cords", 0.0, 0.0, 6.12, 2.2, 3.0, 11.0, {"r": 1.0, "n": 17, "harp": true, "shadow": true, "role": {"role": "eve", "by": 0.7}})
	for q: Array in [[1, -4.75], [1, 4.75], [0, -4.85], [0, 4.85]]:
		Sets.arm(z, r, q[0], q[1], 1.95, 0.85, 5.5, {"role": {}})
	z.probe(Rooms.p3(r, 0, 3.0, 0), Vector3(13.7, 6.4, 13.7), {"box": true, "interior": true, "off": Vector3(0, -1.0, 0)})
	z.thing({"id": "wheel.echo", "p": Vector3(-14.4, 3.0, 9.0), "kind": "look", "reach": 3.2})
	z.thing({"id": "wheel.swords", "p": Vector3(-21.4, 1.3, 15.3), "kind": "look"})
	z.thing({"id": "wheel.case", "p": CASE + Vector3(0, 0.62, 0), "kind": "look"})


# ------------------------------------------------------------------ the plaster
## the outline of a flask, a lute ...: w wide, h high, its foot at y 0, clockwise as one faces it, drawn in curves
static func shape(kind: String, w: float, h: float) -> PackedVector2Array:
	var half: Array = []      # (half its width up its height, right side)
	match kind:
		"flask":
			half = [[0.20, 0.0], [0.26, 0.035], [0.17, 0.085], [0.32, 0.17], [0.48, 0.31], [0.45, 0.46], [0.25, 0.60], [0.105, 0.70], [0.095, 0.87], [0.19, 0.965], [0.17, 1.0]]
		"flask2":
			half = [[0.23, 0.0], [0.15, 0.06], [0.41, 0.16], [0.49, 0.30], [0.29, 0.44], [0.39, 0.54], [0.35, 0.66], [0.12, 0.77], [0.085, 0.92], [0.17, 1.0]]
		"lute":
			half = [[0.10, 0.0], [0.34, 0.055], [0.485, 0.18], [0.455, 0.32], [0.27, 0.46], [0.10, 0.55], [0.066, 0.64], [0.066, 0.85], [0.14, 0.885], [0.125, 1.0]]
		"cup":
			half = [[0.30, 0.0], [0.27, 0.05], [0.09, 0.13], [0.09, 0.27], [0.36, 0.42], [0.49, 0.66], [0.47, 0.93], [0.50, 1.0]]
		"drop":
			half = [[0.10, 0.0], [0.42, 0.14], [0.49, 0.34], [0.32, 0.62], [0.09, 0.90], [0.0, 1.0]]
	var line := PackedVector2Array()
	for i in half.size() - 1:
		var a := v2(half[i][0], half[i][1])
		var b := v2(half[i + 1][0], half[i + 1][1])
		var p := v2(half[maxi(i - 1, 0)][0], half[maxi(i - 1, 0)][1])
		var n := v2(half[mini(i + 2, half.size() - 1)][0], half[mini(i + 2, half.size() - 1)][1])
		for q in 3:
			line.append(a.cubic_interpolate(b, p, n, q / 3.0))
	line.append(v2(half[-1][0], half[-1][1]))
	var out := PackedVector2Array()
	for p in line:
		out.append(v2(-p.x * w, p.y * h))
	for j in range(line.size() - 1, -1, -1):
		if line[j].x > 1e-4 or j < line.size() - 1:
			out.append(v2(line[j].x * w, line[j].y * h))
	return out


## where a place on the plaster is in the wall's frame: x along it, u metres up from Y0 (over the cove measured along the curve), d behind its face
static func place(x: float, u: float, d := 0.0) -> Vector3:
	if u <= Y1 - Y0:
		return Vector3(x, Y0 + u, SCREEN - d)
	var a := angle(u - (Y1 - Y0))
	var n := v2(cos(a) / OVER, -sin(a) / UP).normalized()      # (z, y: into the room)
	return Vector3(x, Y1 + UP * sin(a) - n.y * d, SCREEN + OVER * (1.0 - cos(a)) - n.x * d)


static func facing(u: float) -> Vector3:
	if u <= Y1 - Y0:
		return Vector3(0, 0, 1)
	var a := angle(u - (Y1 - Y0))
	return Vector3(0, -sin(a) / UP, cos(a) / OVER).normalized()


static var _arc := PackedFloat32Array()      # how far one has come along the cove, at every degree


static func angle(s: float) -> float:
	if _arc.is_empty():
		var l := 0.0
		_arc.append(0.0)
		for i in range(1, 91):
			var a := deg_to_rad(i - 0.5)
			l += v2(OVER * sin(a), UP * cos(a)).length() * deg_to_rad(1.0)
			_arc.append(l)
	for i in range(1, 91):
		if s <= _arc[i]:
			return deg_to_rad(i - 1 + (s - _arc[i - 1]) / (_arc[i] - _arc[i - 1]))
	return PI * 0.5


static func _plaster(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	var poly: PackedVector2Array = r["poly"]
	var n := poly.size()
	var end := (Y1 - Y0) + (angle(0.0) * 0.0 + _arc[90])
	# rows: foot (u), height and breadth of its shapes, what they are, which lime, how high the small ones between their necks begin
	var foot := Y1 - Y0
	var rows := [[0.10, 1.30, 0.88, ["lute", "flask", "lute", "flask2"], 0], [foot + 0.10, 0.80, 0.70, ["flask2", "lute", "flask", "lute"], 1], [foot + 1.02, 0.62, 0.58, ["lute", "flask", "lute", "flask2"], 2], [foot + 1.74, 0.48, 0.46, ["cup", "flask", "cup", "flask"], 3]]
	var parts := [0.0, foot + 0.02, foot + 0.96, foot + 1.68, end]      # where one lime ends and the next begins
	for j in n:
		var turn0 := _half_turn(poly[(j + n - 1) % n], poly[j], poly[(j + 1) % n])
		var turn1 := _half_turn(poly[j], poly[(j + 1) % n], poly[(j + 2) % n])
		var door := j == 3      # (over the way in from the hub there is only the cove)
		Sets.on(z, r, j, func(L: float) -> void:
			var flip := (k.xf * Vector3(-L * 0.5, 0, 0) - Vector3(poly[j].x, 0, poly[j].y)).length() > 0.5      # (the frame may run against the polygon)
			var t0 := turn1 if flip else turn0
			var t1 := turn0 if flip else turn1
			var lo := func(u: float) -> float: return -L * 0.5 + place(0.0, u).z * t0
			var hi := func(u: float) -> float: return L * 0.5 - place(0.0, u).z * t1
			for i in rows.size():
				if door and i == 0:
					continue
				var q: Array = rows[i]
				var u0: float = q[0]
				var h: float = q[1]
				var w: float = q[2]
				var mid := u0 + h * 0.4
				var a: float = lo.call(mid)
				var b: float = hi.call(mid)
				var m := maxi(1, roundi((L - 0.6) / 1.10))
				var gap := (b - a) / m
				var holes: Array = []
				var where: Array = []
				for g in m:
					var x := a + gap * (g + 0.5)
					if i == 0 and j == 0 and absf(x) < 1.72 + w * 0.5:
						continue      # (the window)
					holes.append(Cd.moved(shape(str((q[3] as Array)[g % 4]), minf(w, gap - 0.14), h), v2(x, u0)))
					where.append(v2(x, u0))
					var e := x + gap * 0.5      # a small one between this neck and the next
					if g < m - 1 and not (i == 0 and j == 0 and absf(e) < 1.95):
						holes.append(Cd.moved(shape("drop", w * 0.24, h * 0.25), v2(e, u0 + h * 0.70)))
						where.append(v2(e, u0 + h * 0.70))
				_face(k, str(LIMES[q[4]]), parts[i], parts[i + 1], lo, hi, holes, 1.72 if i == 0 and j == 0 else 0.0)
				for g in holes.size():
					_well(k, holes[g], where[g])
			if not door:      # the sill it stands on, and at the window its two ends
				var cuts: Array = [v2(lo.call(0.0), hi.call(0.0))] if j != 0 else [v2(lo.call(0.0), -1.72), v2(1.72, hi.call(0.0))]
				for c: Vector2 in cuts:
					k.bx(WOOD, c.x, 2.80, 0.0, c.y, Y0, SCREEN + 0.045, 0.010, "n")
					k.bx("gilt", c.x, Y0 - 0.012, SCREEN + 0.030, c.y, Y0 - 0.002, SCREEN + 0.0465, 0.0, "n")
				if j == 0:
					for s: float in [-1.0, 1.0]:
						k.quad(LIMES[0], Vector3(s * 1.72, Y0, 0.0), Vector3(s * 1.72, Y0, SCREEN), Vector3(s * 1.72, Y1 + 0.02, SCREEN), Vector3(s * 1.72, Y1 + 0.02, 0.0), Vector3(-s, 0, 0))
					k.quad(LIMES[1], Vector3(-1.72, Y1, 0.0), Vector3(1.72, Y1, 0.0), Vector3(1.72, Y1, SCREEN), Vector3(-1.72, Y1, SCREEN), Vector3.DOWN)
			else:
				var y := Y0 + parts[1] as float
				k.quad(LIMES[1], Vector3(-L * 0.5, y, 0.0), Vector3(L * 0.5, y, 0.0), Vector3(hi.call(parts[1]), y, SCREEN), Vector3(lo.call(parts[1]), y, SCREEN), Vector3.DOWN)
			# a bead of raw wood where one lime meets the next
			for i in range(1, 4):
				var u: float = parts[i]
				k.tube(WOOD, PackedVector3Array([place(lo.call(u), u, -0.004), place(hi.call(u), u, -0.004)]), 0.017, 8))
	k.sweep(WOOD, Cd.inset(poly, SCREEN + OVER), PackedVector2Array([v2(-0.10, -0.03), v2(-0.04, -0.075), v2(0.03, -0.075), v2(0.05, -0.045), v2(0.09, -0.03), v2(0.09, 0.02)]), Y1 + UP, {"closed": true})


## how much shorter a wall gets at this corner for every metre one comes into the room
static func _half_turn(a: Vector2, b: Vector2, c: Vector2) -> float:
	return tan(absf((b - a).angle_to(c - b)) * 0.5)


## the plaster's face between two heights, less the shapes in it; about the middle `gate` metres to both sides are left out
static func _face(k: Cd, key: String, u0: float, u1: float, lo: Callable, hi: Callable, holes: Array, gate: float) -> void:
	var m := 1 if u1 <= Y1 - Y0 + 0.03 else ceili((u1 - u0) / 0.13)
	for i in m:
		var a := lerpf(u0, u1, float(i) / m)
		var b := lerpf(u0, u1, float(i + 1) / m)
		var strips: Array = [PackedVector2Array([v2(lo.call(a), a), v2(hi.call(a), a), v2(hi.call(b), b), v2(lo.call(b), b)])]
		if gate > 0.0:
			strips = [PackedVector2Array([v2(lo.call(a), a), v2(-gate, a), v2(-gate, b), v2(lo.call(b), b)]), PackedVector2Array([v2(gate, a), v2(hi.call(a), a), v2(hi.call(b), b), v2(gate, b)])]
		var near: Array = []
		for h: PackedVector2Array in holes:
			var y0 := 1e9
			var y1 := -1e9
			for p in h:
				y0 = minf(y0, p.y)
				y1 = maxf(y1, p.y)
			if y1 > a - 1e-3 and y0 < b + 1e-3:
				near.append(h)
		for s: PackedVector2Array in strips:
			for p: PackedVector2Array in Rooms.cut(s, near):
				_lay(k, key, p, 0.0, v2(0, 0))


## a flat shape laid on the plaster's face, d behind it; `o`: what its UV is counted from
static func _lay(k: Cd, key: String, p: PackedVector2Array, d: float, o: Vector2, fit := 1.0) -> void:
	var idx := Geometry2D.triangulate_polygon(p)
	if idx.is_empty():
		return
	var b := k.buf(key)
	var base := b.v.size()
	var t := (k.xf.basis * Vector3.RIGHT).normalized()
	for q in p:
		b.v.append(k.xf * place(q.x, q.y, d))
		b.n.append((k.xf.basis * facing(q.y)).normalized())
		b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
		b.u.append(v2(q.x - o.x, -(q.y - o.y)) * fit)
	for i in range(0, idx.size(), 3):
		var a0 := base + idx[i]
		var a1 := base + idx[i + 1]
		var a2 := base + idx[i + 2]
		var cw := (b.v[a1] - b.v[a0]).cross(b.v[a2] - b.v[a0]).dot(b.n[a0]) < 0.0
		b.i.append_array(PackedInt32Array([a0, a1, a2] if cw else [a0, a2, a1]))


## what is behind one shape: the plaster's thickness, lit from its own foot, and at the back old leaf
static func _well(k: Cd, line: PackedVector2Array, foot: Vector2) -> void:
	var b := k.buf("g.shape")
	var way := signf(Cd.area2(line))      # (which side of its line is inside: by how it runs, since a neck is hollow and a middle would mislead)
	var y0 := 1e9
	var y1 := -1e9
	var x0 := 1e9
	var x1 := -1e9
	for p in line:
		y0 = minf(y0, p.y)
		y1 = maxf(y1, p.y)
		x0 = minf(x0, p.x)
		x1 = maxf(x1, p.x)
	var small := y1 - y0 < 0.36      # (these have no lamp: what one sees in them is what the others leave over)
	var fit := 1.30 / (y1 - y0)
	var o := v2(foot.x, foot.y - (0.30 if small else 0.0) / fit)
	for i in line.size():
		var p := line[i]
		var q := line[(i + 1) % line.size()]
		var out := v2(p.y - q.y, q.x - p.x).normalized() * way
		var P := [place(p.x, p.y), place(q.x, q.y), place(q.x, q.y, DEEP), place(p.x, p.y, DEEP)]
		var n := (k.xf.basis * (Vector3(out.x, 0, 0) + ((place(0, p.y + 0.01) - place(0, p.y)).normalized() * out.y))).normalized()
		var base := b.v.size()
		for g in 4:
			var c: Vector2 = [p, q, q, p][g]
			b.v.append(k.xf * (P[g] as Vector3))
			b.n.append(n)
			b.t.append_array(PackedFloat32Array([0, 1, 0, 1]))
			b.u.append(v2(c.x - o.x, -(c.y - o.y)) * fit)
		var cw := (b.v[base + 1] - b.v[base]).cross(b.v[base + 2] - b.v[base]).dot(n) < 0.0
		b.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))
	# (the back a little wider than the shape, in bands, so that it follows the curve)
	var m := 1 if y1 <= Y1 - Y0 else 4
	for i in m:
		var a := lerpf(y0 - 0.02, y1 + 0.02, float(i) / m)
		var c := lerpf(y0 - 0.02, y1 + 0.02, float(i + 1) / m)
		_lay(k, "g.flask", PackedVector2Array([v2(x0 - 0.02, a), v2(x1 + 0.02, a), v2(x1 + 0.02, c), v2(x0 - 0.02, c)]), DEEP - 0.002, o, fit)


## the lid: leather again, in a frame of raw wood, a cross of ribs under it
static func _lid(k: Cd, poly: PackedVector2Array) -> void:
	var in_: PackedVector2Array = Cd.inset(poly, SCREEN + OVER)
	k.flat("skin.o", in_, Y1 + UP + 0.015, false)
	var b := Rect2(in_[0], Vector2.ZERO)
	for p in in_:
		b = b.expand(p)
	var n := 4
	for i in range(1, n):
		var x := lerpf(b.position.x, b.end.x, float(i) / n)
		var zz := lerpf(b.position.y, b.end.y, float(i) / n)
		for l: Array in [[v2(x, b.position.y - 1.0), v2(x, b.end.y + 1.0)], [v2(b.position.x - 1.0, zz), v2(b.end.x + 1.0, zz)]]:
			for part: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array(l), in_):
				var a := part[0]
				var c := part[part.size() - 1]
				var s := v2(-(c - a).y, (c - a).x).normalized() * 0.055
				k.prism(WOOD, PackedVector2Array([a - s, c - s, c + s, a + s]), Y1 + UP - 0.052, Y1 + UP + 0.016)
	for i in range(1, n):
		for j in range(1, n):
			var c := v2(lerpf(b.position.x, b.end.x, float(i) / n), lerpf(b.position.y, b.end.y, float(j) / n))
			if Geometry2D.is_point_in_polygon(c, in_):
				k.lathe_at("gilt", c, PackedVector2Array([v2(0.0, Y1 + UP - 0.088), v2(0.030, Y1 + UP - 0.084), v2(0.062, Y1 + UP - 0.066), v2(0.074, Y1 + UP - 0.050)]), 12)


# ------------------------------------------------------------------ the presses
## an open press let into the leather: a frame of raw wood w by h, velvet behind, a carved head. The wall's frame, its foot at the origin
static func _press(k: Cd, w: float, h: float) -> void:
	const D := 0.235
	k.plate("vt.#3a1a37", Cd.rect2(-w * 0.5, 0.0, w * 0.5, h), 0.040)
	for s: float in [-1.0, 1.0]:
		k.bx(WOOD, minf(s * w * 0.5, s * (w * 0.5 + 0.065)), -0.07, 0.0, maxf(s * w * 0.5, s * (w * 0.5 + 0.065)), h + 0.06, D, 0.008, "n")
	k.bx(WOOD, -w * 0.5 - 0.10, -0.10, 0.0, w * 0.5 + 0.10, 0.0, D + 0.035, 0.010, "n")
	k.bx(WOOD, -w * 0.5 - 0.065, h, 0.0, w * 0.5 + 0.065, h + 0.13, D + 0.010, 0.008, "n")
	k.bx(WOOD, -w * 0.5 - 0.12, h + 0.13, 0.0, w * 0.5 + 0.12, h + 0.175, D + 0.055, 0.012, "n")
	var n := maxi(3, roundi(w / 0.20))      # a row of leaves cut in its head
	for i in n:
		var x := -w * 0.5 + w * (i + 0.5) / n
		var l := Cd.moved(Cd.outline("almond", w / n * 0.62, 0.088, 6), v2(x, h + 0.020))
		k.mould("gilt", l, PackedVector2Array([v2(-0.004, D + 0.010), v2(0.0, D + 0.016), v2(0.004, D + 0.010)]), true)
	k.sol_box(-w * 0.5 - 0.1, -0.1, 0.0, w * 0.5 + 0.1, h + 0.17, D + 0.03)


## one of the long blades, 1.62 m, hung by its guard, its point down. The guard is at the origin. Straight, one edge, the back as thick as a finger; four makers
static func blade(k: Cd, kind: int) -> String:
	var nm := "longblade_%d" % kind
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var L: float = [1.18, 1.24, 1.12, 1.20][kind]
	const W := 0.021
	# (back at -x, edge at +x; between them the ridge from which it was ground away)
	for s: float in [-1.0, 1.0]:
		var ys := [0.0, -L * 0.5, -L + 0.12]
		for i in 2:
			var y0: float = ys[i]
			var y1: float = ys[i + 1]
			p.face("steel", PackedVector3Array([Vector3(-W, y0, s * 0.0036), Vector3(0.004, y0, s * 0.0044), Vector3(0.004, y1, s * 0.0040), Vector3(-W, y1, s * 0.0033)]), Vector3(-0.03, 0, s))
			p.face("silv", PackedVector3Array([Vector3(0.004, y0, s * 0.0044), Vector3(W, y0, 0.0), Vector3(W, y1, 0.0), Vector3(0.004, y1, s * 0.0040)]), Vector3(0.25, 0, s))
		p.face("steel", PackedVector3Array([Vector3(-W, -L + 0.12, s * 0.0033), Vector3(0.004, -L + 0.12, s * 0.0040), Vector3(0.012, -L + 0.045, s * 0.0022), Vector3(-0.004, -L + 0.050, s * 0.0028)]), Vector3(-0.06, -0.02, s))
		p.face("silv", PackedVector3Array([Vector3(0.004, -L + 0.12, s * 0.0040), Vector3(W, -L + 0.12, 0.0), Vector3(W, -L, 0.0), Vector3(0.012, -L + 0.045, s * 0.0022)]), Vector3(0.25, 0, s))
		p.face("silv", PackedVector3Array([Vector3(-0.004, -L + 0.050, s * 0.0028), Vector3(0.012, -L + 0.045, s * 0.0022), Vector3(W, -L, 0.0)]), Vector3(0, -0.3, s))
	p.face("steel", PackedVector3Array([Vector3(-W, 0, -0.0036), Vector3(-W, 0, 0.0036), Vector3(-W, -L + 0.12, 0.0033), Vector3(-W, -L + 0.12, -0.0033)]), Vector3(-1, 0, 0))
	# guard, grip for two hands, and a pommel in three lobes
	var metal: String = ["silv", "gilt", "bron.m", "silv"][kind]
	p.push(Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, 1.0, 0.42)), Vector3.ZERO))
	p.lathe(metal, PackedVector2Array([v2(0.028, -0.010), v2(0.060, -0.006), v2(0.066, 0.002), v2(0.060, 0.010), v2(0.028, 0.014)]), 20)
	p.pop()
	p.tube(["le.#3a2130", "le.#a8742a", "le.#23262e", "le.#5a2b22"][kind], PackedVector3Array([Vector3(0, 0.012, 0), Vector3(0, 0.17, 0), Vector3(0, 0.335, 0)]), [0.0165, 0.0145, 0.0165], 10)
	for i in 15:
		p.push(Transform3D(Basis(Vector3.BACK, 0.42 if i % 2 else -0.42), Vector3(0, 0.030 + 0.0205 * i, 0)))
		p.tube("rope" if kind % 2 else metal, _loop(0.0178, 9), 0.0014, 4)
		p.pop()
	for c: Vector2 in [v2(0.0, 0.372), v2(-0.020, 0.348), v2(0.020, 0.348)]:
		p.ball(metal, Vector3(c.x, c.y, 0), 0.0165, 10, 1.0)
	p.ball("gz.#1c7f86" if kind != 2 else "lq.cr", Vector3(0, 0.354, 0.014), 0.0085, 8, 1.0)
	return nm


static func _loop(r: float, n: int) -> PackedVector3Array:
	var l := PackedVector3Array()
	for i in n + 1:
		l.append(Vector3(cos(TAU * i / n) * r, 0, sin(TAU * i / n) * r))
	return l


# ------------------------------------------------------------------ what stands about
## the drum for the hours: a barrel of staves with a hide on either end, hung by three rings in a frame as high as a door
static func _drum(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis(Vector3.UP, 0.16), Vector3(-14.35, 0.0, 9.72)))
	const R := 0.56
	const Y := 1.24
	const D := 0.44
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, Y, 0)))      # (its axis now runs into the room)
	var body := PackedVector2Array()
	for i in 13:
		var t := i / 12.0 * 2.0 - 1.0
		body.append(v2(lerpf(R, R * 1.16, 1.0 - t * t), t * D))
	k.lathe("wd.#4a1f1c", body, 40)
	for s: float in [-1.0, 1.0]:
		k.lathe("hide", PackedVector2Array([v2(0.0, s * (D + 0.004)), v2(R * 0.6, s * (D + 0.004)), v2(R - 0.02, s * (D + 0.002)), v2(R + 0.006, s * (D - 0.012)), v2(R + 0.022, s * (D - 0.085))]) if s > 0.0 else PackedVector2Array([v2(R + 0.022, s * (D - 0.085)), v2(R + 0.006, s * (D - 0.012)), v2(R - 0.02, s * (D + 0.002)), v2(R * 0.6, s * (D + 0.004)), v2(0.0, s * (D + 0.004))]), 40)
		for row in 2:
			for i in 44:
				var a := TAU * (i + 0.5 * row) / 44.0
				k.ball("bron", Vector3(cos(a) * (R + 0.018 + 0.006 * row), s * (D - 0.030 - 0.032 * row), sin(a) * (R + 0.018 + 0.006 * row)), 0.0092, 6, 1.0)
	k.pop()
	for i in 3:
		var a := deg_to_rad([90.0, 0.0, 180.0][i])
		var p := Vector3(cos(a) * R * 1.16, Y + sin(a) * R * 1.16, 0)
		k.ball("bron", p, 0.030, 10, 1.0)
		var to: Vector3 = [Vector3(0, 2.06, 0), Vector3(0.86, Y + 0.24, 0), Vector3(-0.86, Y + 0.24, 0)][i]
		k.tube("rope", PackedVector3Array([p, p.lerp(to, 0.5) + Vector3(0, -0.01, 0), to]), 0.013, 6)
	for s: float in [-1.0, 1.0]:
		k.bx(WOOD, s * 0.90 - 0.05, 0.10, -0.05, s * 0.90 + 0.05, 2.02, 0.05, 0.008, "")
		k.bx(WOOD, s * 0.90 - 0.055, 0.0, -0.42, s * 0.90 + 0.055, 0.10, 0.42, 0.012, "b")
		for q: float in [-1.0, 1.0]:
			k.tube(WOOD, PackedVector3Array([Vector3(s * 0.90, 0.08, q * 0.33), Vector3(s * 0.90, 0.50, q * 0.03)]), 0.024, 8, true)
	k.bx(WOOD, -1.14, 2.02, -0.065, 1.14, 2.13, 0.065, 0.012, "")
	for s: float in [-1.0, 1.0]:
		k.bx("gilt", minf(s * 1.14, s * 1.155), 2.03, -0.055, maxf(s * 1.14, s * 1.155), 2.12, 0.055, 0.003, "")
	k.bx(WOOD, -0.90, 0.20, -0.028, 0.90, 0.27, 0.028, 0.006, "ew")
	for s: float in [-1.0, 1.0]:      # its two sticks, on the crossbar
		k.tube(WOOD, PackedVector3Array([Vector3(s * 0.20, 0.285, 0.05), Vector3(s * 0.62, 0.285, 0.035)]), 0.012, 7, true)
		k.ball("felt.w", Vector3(s * 0.18, 0.292, 0.05), 0.034, 10, 1.0)
	k.sol_box(-1.0, 0.0, -0.46, 1.0, 2.1, 0.46)
	k.pop()


const CASE := Vector3(-10.35, 0.0, 18.9)


## cases: three of them shut and leaning at the wall, and one open on a low bench, in dark velvet the hollow of what is not in it
static func _cases(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	Sets.on(z, r, 4, func(_L: float) -> void:
		for q: Array in [[-2.2, 0, 0.0], [-2.95, 1, 0.05], [3.6, 2, -0.04]]:
			k.put(case_(k, q[1]), Transform3D(Basis(Vector3.BACK, q[2]) * Basis(Vector3.RIGHT, -0.20), Vector3(q[0], 0.01, 0.31)))
			k.sol_box(float(q[0]) - 0.28, 0.0, 0.0, float(q[0]) + 0.28, 1.2, 0.36))
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.10), CASE))
	k.bx(WOOD, -0.80, 0.36, -0.27, 0.80, 0.41, 0.27, 0.010, "")
	for x: float in [-0.66, 0.66]:
		k.bx(WOOD, x - 0.035, 0.0, -0.22, x + 0.035, 0.36, 0.22, 0.006, "tb")
	k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis(Vector3.UP, PI * 0.5), Vector3(0.62, 0.41, 0.0)))
	k.pop()
	# the open one lies along the bench
	var out := shape("lute", 0.46, 1.22)
	var hole := Cd.moved(shape("lute", 0.36, 1.10), v2(0, 0.055))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.61, 0.41, 0.0)))      # (its foot at one end, its face up)
	for i in out.size():
		var a := out[i]
		var b := out[(i + 1) % out.size()]
		var n := v2(b.y - a.y, a.x - b.x).normalized() * signf(Cd.area2(out))
		k.quad("le.#5f381c", Vector3(a.x, a.y, 0.0), Vector3(b.x, b.y, 0.0), Vector3(b.x, b.y, 0.115), Vector3(a.x, a.y, 0.115), Vector3(n.x, n.y, 0))
	for p: PackedVector2Array in Rooms.cut(out, [hole]):
		k.plate("vt.#2b1230", p, 0.113)
	for i in hole.size():
		var a := hole[i]
		var b := hole[(i + 1) % hole.size()]
		var n := v2(a.y - b.y, b.x - a.x).normalized() * signf(Cd.area2(hole))
		k.quad("vt.#2b1230", Vector3(a.x, a.y, 0.113), Vector3(b.x, b.y, 0.113), Vector3(b.x, b.y, 0.030), Vector3(a.x, a.y, 0.030), Vector3(n.x, n.y, 0))
	k.plate("vt.#1d0c22", Cd.grow(hole, 0.004, true), 0.030)
	k.rule("brass", Cd.up3(Cd.grow(out, 0.002, true), 0.1155), Cd.up3(Cd.grow(out, -0.007, true), 0.1155), 1.0, true)
	k.pop()
	k.sol_box(-0.8, 0.0, -0.28, 0.8, 0.52, 0.28)
	k.pop()


static func case_(k: Cd, kind: int) -> String:
	var nm := "lutecase_%d" % kind
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var out := shape("lute", [0.46, 0.40, 0.50][kind], [1.22, 1.34, 1.16][kind])
	var key: String = ["le.#56341a", "le.#33203a", "le.#6e4520"][kind]
	const D := 0.165
	p.plate(key, out, D)
	for i in out.size():
		var a := out[i]
		var b := out[(i + 1) % out.size()]
		var n := v2(b.y - a.y, a.x - b.x).normalized() * signf(Cd.area2(out))
		p.quad(key, Vector3(a.x, a.y, 0.0), Vector3(b.x, b.y, 0.0), Vector3(b.x, b.y, D), Vector3(a.x, a.y, D), Vector3(n.x, n.y, 0))
	for y: float in [D * 0.42, D * 0.58]:      # where it opens, two rows of stitching
		p.tube("ln.#b9a988", Cd.up3(Cd.grow(out, 0.0015, true) + PackedVector2Array([Cd.grow(out, 0.0015, true)[0]]), y), 0.0016, 4)
	p.tube("brass", Cd.up3(Cd.grow(out, 0.0, true) + PackedVector2Array([out[0]]), D - 0.003), 0.0042, 5)
	for y: float in [0.30, 0.62]:      # clasps
		p.bx("brass", 0.115 if y > 0.5 else 0.19, y - 0.02, D * 0.30, 0.135 if y > 0.5 else 0.215, y + 0.02, D * 0.72, 0.003, "")
	return nm
