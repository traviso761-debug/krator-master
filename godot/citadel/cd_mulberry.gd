extends RefCounted
## THE STAIR IN THE TREE (2026-12-28; it goes up to the west gallery of the great hall). Here stood a mulberry, and so as not to fell it they hung the stair round it; then its leaves lay on
## the steps, and somebody had a roof put over it. It has been dead since, and holds up the landing. Everybody who has had the house since then has given it something back: its leaves,
## painted on the ceiling, up to where its boughs stop; the shadow of its leaves, burnt into the window panes, so that the sun throws it on the steps; its fruit, seventy-two cocoons with a lamp in
## each. (tools/make_mulberry.py makes the tree, the picture and the panes.)
## The stair is one white ribbon that comes out of the wall on half vaults and touches the floor once. From below one sees leaves everywhere, from above only white stone.
## Axes: the zone's. North: z 15.2, south: z 26, west: x 3.4, east: x 20.4.

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const TREE := Vector3(13.0, 0.0, 17.9)
const FRAME := {"orders": [[0.05, 0.0, "lime.t"], [0.16, 0.05, "lime.t"], [0.030, 0.075, "lime.t"]], "rev": "lime.t", "sill": "step.w"}      # the doors, out of the same white as the stair
const RIBBON := "lime.t"
const STEP := "step.w"
const X0 := 3.4
const X1 := 20.4
const Z0 := 15.2
const Z1 := 26.0
const TOP := 12.0
const DEEP := 1.55          # how far down on the wall a half vault springs
const THICK := 0.32         # ... and what is left of it at its edge
const HIGH := 0.92          # the ribbon over the steps
const WIDE := 0.15
const ROOTS := [0.25, 1.05, 1.75, 2.55, 3.35, 4.15, 4.75, 5.55]
const DAY := Color(0.88, 0.95, 1.0)
const PANE := [[-7.0, 0], [-3.5, 1], [0.0, 2], [3.5, 0], [7.0, 1]]      # the north windows: from the wall's middle, which pane
const EVENING := [[-3.1, 2], [0.0, 1], [3.1, 0]]                        # the west ones
static var lamps := 0
static var _data := {}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func v3(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://citadel/data/mulberry.json"))
	return _data


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := func(x: float, n: int) -> Dictionary:
		return {"x": x, "y": 9.30, "w": 1.3, "h": 2.1, "head": "round", "n": 14, "orders": [[0.06, 0.05, "lime"]], "rev": "lime", "fill": "gl.leaf%d" % n, "fill_d": 0.16, "pic": true, "lamp": [DAY, 3.4, 13.0, 0.6]}
	var win := {0: [], 3: []}
	for q: Array in PANE:
		win[0].append(pane.call(q[0], q[1]))
	for q: Array in EVENING:
		win[3].append(pane.call(q[0], q[1]))
	var bed := Cd.ring(24, 1.26, v2(TREE.x, TREE.z))
	var r := Rooms.dress(z, "waiting.ledge", {"floor": {"key": "flag.m", "wells": [bed]}, "bands": [[0.0, 0.36, "cobb.d"], [0.36, 99.0, "mulb"]], "door": {"s": FRAME, "h": FRAME}, "ceil": {"k": "none"}}, {"win": win})
	k.sol_cyl(TREE + v3(0, -0.5, 0), 1.30, 0.56)
	for q: Array in PANE + EVENING:
		var north: bool = q in PANE
		var fr := Transform3D(Basis.IDENTITY, v3(11.9 + float(q[0]), 10.35, Z0 - 0.14)) if north else Transform3D(Basis(Vector3.UP, PI * 0.5), v3(X0 - 0.14, 10.35, 20.6 - float(q[0])))
		z.glass_sun("%s%d" % ["Leaves" if north else "Late", roundi(float(q[0]) + 8.0)], fr, 1.3, 2.1, "gl_leaf%d" % int(q[1]), 330.0, v3(X0, 0, Z0), v3(X1, TOP, Z1),
			{"k": 0.00045, "sat": 1.0, "mean": Color(0.96, 0.97, 0.86), "back": 0.5, "back_r": 9.0, "spec": 0.0})
	_crown(k, r)
	_stair(z, k)
	_bridge(k)
	_tree(z, k)
	_bed(z, k)
	_cocoons(z, k)
	_broom(z, k)
	z.probe(v3(11.9, 5.6, 20.6), Vector3(17.2, 12.4, 11.0), {"box": true, "interior": true})
	z.thing({"id": "waiting.tree", "p": TREE + v3(-0.55, 1.35, 0.45), "kind": "look", "reach": 3.2})
	z.thing({"id": "waiting.juice", "p": v3(X0 + 0.05, 1.5, 17.6), "kind": "look", "reach": 2.6})
	z.thing({"id": "waiting.shadow", "p": v3(11.9, 10.3, Z0 + 0.1), "kind": "look", "reach": 9.0})


# ------------------------------------------------------------------ the painted leaves
## lays the picture of the crown on what has been drawn since `from`: as it lies overhead, and down a wall as if it had been folded there
## (aside: under the stair it is another part of the picture, farther into the room, or it would run over its own edge at the wall and come back as in a mirror)
static func _leaf(k: Cd, from: int, fold := Vector2.ZERO, line := Callable(), aside := Vector2.ZERO) -> void:
	var b := k.buf("crown")
	for i in range(from, b.v.size()):
		var p := b.v[i]
		var u := p.x + aside.x
		var w := p.z + aside.y
		if line.is_valid():
			var dy: float = maxf(0.0, float(line.call(p)) - p.y)
			u += fold.x * dy
			w += fold.y * dy
		var s := v2((u - X0) / (X1 - X0), (w - Z0) / (Z1 - Z0))
		s = v2(1.0 - absf(1.0 - absf(s.x)), 1.0 - absf(1.0 - absf(s.y)))
		b.u[i] = v2(clampf(s.x, 0.002, 0.998), clampf(s.y, 0.002, 0.998))


static func _crown(k: Cd, r: Dictionary) -> void:
	var from := k.buf("crown").v.size()
	k.flat("crown", r["top"], TOP, false)
	_leaf(k, from)
	# and a hand's breadths of it on every wall, with a bead of gilt under it
	var y := 11.50
	var c := [v3(X0, 0, Z0), v3(X1, 0, Z0), v3(X1, 0, Z1), v3(X0, 0, Z1)]
	for j in 4:
		var a: Vector3 = c[j]
		var b: Vector3 = c[(j + 1) % 4]
		var into := Vector3.UP.cross(b - a).normalized() * -1.0
		from = k.buf("crown").v.size()
		k.quad("crown", a + v3(0, y, 0) + into * 0.004, b + v3(0, y, 0) + into * 0.004, b + v3(0, TOP, 0) + into * 0.004, a + v3(0, TOP, 0) + into * 0.004, into)
		_leaf(k, from, v2(-into.x, -into.z), func(_p: Vector3) -> float: return TOP)
		k.tube("gilt.2", PackedVector3Array([a + v3(0, y, 0) + into * 0.012, b + v3(0, y, 0) + into * 0.012]), 0.020, 8)


# ------------------------------------------------------------------ the stair
static func _sheet(k: Cd, key: String, rows: Array, want: Vector3) -> void:
	var j := rows.size() / 2 - 1
	var i := (rows[0] as PackedVector3Array).size() / 2 - 1
	j = maxi(0, j)
	i = maxi(0, i)
	var n := ((rows[j] as PackedVector3Array)[i + 1] - (rows[j] as PackedVector3Array)[i]).cross((rows[j + 1] as PackedVector3Array)[i] - (rows[j] as PackedVector3Array)[i])
	k.sheet(key, rows, false, 1.0 if n.dot(want) > 0.0 else -1.0)


## how far a half vault hangs down, u from its wall, w broad
static func _down(u: float, w: float) -> float:
	if u >= w:
		return THICK
	return DEEP - (DEEP - THICK) * sqrt(maxf(0.0, 1.0 - pow(1.0 - u / w, 2.0)))


static func _stair(z: Node3D, k: Cd) -> void:
	_flight(k, v3(18.7, 3.0, 25.175), v2(-1, 0), 1.65, 6.0, v2(0, 1), 1.45)
	_flight(k, v3(19.55, 6.0, 17.9), v2(0, 1), 1.70, 6.2, v2(1, 0), INF)
	_flight(k, v3(12.2, 9.0, 15.975), v2(1, 0), 1.55, 6.5, v2(0, -1), INF)
	_landing(k, 18.7, 24.1, X1, Z1, 3.0, {"s": 1.65, "e": 1.70}, [["w", 24.1, 24.36]])
	_landing(k, 18.7, Z0, X1, 17.9, 6.0, {"n": 1.55, "e": 1.70}, [["w", 16.74, 17.9]])
	_landing(k, 10.6, Z0, 12.2, 18.5, 9.0, {"n": 1.55}, [["w", Z0, 18.5]])
	# the ribbon: along the outer edge of everything, from the floor to the gallery's door
	_ribbon(k, v3(12.7, 0.0, 24.35), v3(18.7, 3.0, 24.35), v2(0, -1), THICK, 0.0, WIDE)
	_ribbon(k, v3(18.7, 3.0, 24.35), v3(18.7, 3.0, 24.1), v2(-1, 0), THICK, WIDE, 0.0)
	_ribbon(k, v3(18.7, 3.0, 24.1), v3(18.7, 6.0, 17.9), v2(-1, 0), THICK, 0.0, 0.0)
	_ribbon(k, v3(18.7, 6.0, 17.9), v3(18.7, 6.0, 16.75), v2(-1, 0), THICK, 0.0, WIDE)
	_ribbon(k, v3(18.7, 6.0, 16.75), v3(12.2, 9.0, 16.75), v2(0, 1), THICK, WIDE, 0.0)
	_ribbon(k, v3(10.6, 9.0, Z0), v3(10.6, 9.0, 18.5), v2(-1, 0), THICK, 0.0, 0.0)
	_ribbon(k, v3(10.6, 9.0, 18.5), v3(X1, 9.0, 18.5), v2(0, 1), 0.13, 0.0, 0.0)
	_ribbon(k, v3(12.2, 9.0, 16.762), v3(X1, 9.0, 16.762), v2(0, -1), 0.13, 0.0, 0.0)
	# where it begins: a round post, and on it a dish with a flame
	k.lathe_at(RIBBON, v2(12.62, 24.44), PackedVector2Array([v2(0.150, 0.0), v2(0.150, 0.96), v2(0.158, 0.99), v2(0.158, 1.02), v2(0.140, 1.045), v2(0.0, 1.05)]), 26)
	k.sol_cyl(v3(12.62, 0, 24.44), 0.16, 1.05)
	Parts.oil_cup(k, v3(12.62, 1.05, 24.44), 1.5, "g.oil", "bron")
	z.omni(v3(12.62, 1.32, 24.44), Color(1.0, 0.72, 0.42), 0.8, 5.0, {"role": "eve", "by": 0.35, "spec": 0.0, "nogi": true, "fog": 0.0})


## one flight. `at`: the middle of its upper end; `way`: down; it hangs on the wall that lies towards `wall`; `shut`: from there on (along it) it stands on the floor
static func _flight(k: Cd, at: Vector3, way: Vector2, w: float, run: float, wall: Vector2, shut: float) -> void:
	k.push(Transform3D(Basis(v3(way.y, 0, -way.x), Vector3.UP, v3(way.x, 0, way.y)), at))      # (z: the way down; the wall is at x = w/2)
	var n := 18
	var h := 3.0 / n
	var g := run / n
	var o := -w * 0.5
	var last := n - 1 if at.y < 3.5 else n
	for j in n:
		var y := -h * (j + 1)
		var zz := g * j
		if j < last:
			k.bx(STEP, o + 0.01, y - 0.036, zz - 0.002, w * 0.5, y, zz + g + 0.026, 0.006, "ewn")
		k.quad(STEP, v3(o, y, zz), v3(w * 0.5, y, zz), v3(w * 0.5, y + h - 0.036, zz), v3(o, y + h - 0.036, zz), Vector3.BACK)
	k.sol_hull(Sets._ramp(w, 0.0, 0.0, run, -3.0))
	var under := func(zz: float) -> float: return -3.0 * zz / run
	var rows: Array = []
	for i in 15:
		var u := w * (1.0 - cos(PI * 0.5 * i / 14.0))
		var row := PackedVector3Array()
		for j in 13:
			var zz := run * j / 12.0
			row.append(v3(w * 0.5 - u, float(under.call(zz)) - _down(u, w), zz))
		rows.append(row)
	var from := k.buf("crown").v.size()
	_sheet(k, "crown", rows, v3(-0.5, -1, 0))
	var inv := k.xf.affine_inverse()
	_leaf(k, from, wall * 0.92, func(p: Vector3) -> float: return at.y + float(under.call((inv * p).z)) - THICK, wall * -3.2)
	# along the wall a string of white stone, where it springs
	k.tube("lime", PackedVector3Array([v3(w * 0.5, -DEEP, 0), v3(w * 0.5, -3.0 - DEEP, run)]), 0.034, 8)
	if shut < run:      # where nobody could stand under it, it stands itself: a wall, and in it a low door for brooms
		var face := PackedVector3Array([v3(o, -3.0, run), v3(o, -3.0, shut), v3(o, float(under.call(shut)) - THICK, shut), v3(o, -3.0 - THICK, run)])
		k.face(RIBBON, PackedVector3Array([face[0], face[1], face[2], v3(o, -3.0, run - THICK * run / 3.0)]), Vector3.LEFT)
		var end := PackedVector3Array([v3(o, -3.0, shut), v3(w * 0.5, -3.0, shut)])
		for i in 15:
			var u := w * (1.0 - cos(PI * 0.5 * i / 14.0))
			end.append(v3(w * 0.5 - u, float(under.call(shut)) - _down(u, w), shut))
		k.face(RIBBON, end, Vector3.FORWARD)
		var a := shut + 0.26
		var e := a + 0.64
		for j in 4:
			k.bx("wd.#54402c", o - 0.024, -2.985, a + 0.16 * j + 0.003, o, -1.86, a + 0.16 * j + 0.157, 0.004, "e")
		for f: Array in [[a - 0.055, a, -3.0, -1.80], [e, e + 0.055, -3.0, -1.80], [a, e, -1.86, -1.80]]:
			k.bx("oak.d", o - 0.038, f[2], f[0], o, f[3], f[1], 0.006, "e")
		for y: float in [-2.72, -2.06]:
			k.bx("iron", o - 0.032, y - 0.018, a + 0.01, o - 0.022, y + 0.018, a + 0.50, 0.003, "e")
		var ring := PackedVector3Array()
		for j in 15:
			ring.append(v3(o - 0.036, -2.40 - 0.035 + 0.035 * cos(TAU * j / 14.0), e - 0.075 + 0.035 * sin(TAU * j / 14.0)))
		k.tube("iron", ring, 0.0055, 6)
		k.sol_hull(PackedVector3Array([v3(o, -3.0, shut), v3(w * 0.5, -3.0, shut), v3(o, -3.0, run), v3(w * 0.5, -3.0, run), v3(o, float(under.call(shut)) - 0.3, shut), v3(w * 0.5, float(under.call(shut)) - 0.3, shut)]))
	k.pop()


## a landing between its walls: white above, leaves below. `on`: {side: how broad the half vault is that comes out of the wall there}; `free`: its open edges [side, from, to]
static func _landing(k: Cd, x0: float, z0: float, x1: float, z1: float, y: float, on: Dictionary, free: Array) -> void:
	k.bx(STEP, x0, y - 0.036, z0, x1, y, z1, 0.0, "b")
	k.sol_box(x0, y - 0.32, z0, x1, y, z1)
	var hang := func(x: float, zz: float) -> float:
		var d := THICK
		if on.has("n"):
			d = maxf(d, _down(zz - z0, on["n"]))
		if on.has("s"):
			d = maxf(d, _down(z1 - zz, on["s"]))
		if on.has("e"):
			d = maxf(d, _down(x1 - x, on["e"]))
		return y - d
	var rows: Array = []
	for i in 25:
		var row := PackedVector3Array()
		var a := i / 24.0
		var zz := lerpf(z0, z1, (a * a * (3.0 - 2.0 * a)) if on.size() > 1 else 1.0 - cos(a * PI * 0.5))
		for j in 21:
			var b := j / 20.0
			var x := lerpf(x0, x1, sin(b * PI * 0.5) if on.has("e") else b)
			row.append(v3(x, float(hang.call(x, zz)), zz))
		rows.append(row)
	var from := k.buf("crown").v.size()
	_sheet(k, "crown", rows, Vector3.DOWN)
	var to := v2(1.0 if on.has("e") else 0.0, -1.0 if on.has("n") else 1.0)
	_leaf(k, from, to * 0.60, func(_p: Vector3) -> float: return y - THICK, to * -3.2)
	for f: Array in free:
		var end := PackedVector3Array([v3(x0, y, f[2]), v3(x0, y, f[1])])
		for i in 13:
			var zz := lerpf(f[1], f[2], 1.0 - cos(PI * 0.5 * i / 12.0))
			end.append(v3(x0, float(hang.call(x0, zz)), zz))
		k.face(RIBBON, end, Vector3.LEFT)


## the parapet, one white band, from A to B (at the height of the steps); `out`: away from the stair; it hangs `below` under that line; a, b: how far it goes on past its ends
static func _ribbon(k: Cd, A: Vector3, B: Vector3, out: Vector2, below: float, a: float, b: float) -> void:
	var d := B - A
	var l := v2(d.x, d.z).length()
	var s := d / l
	A -= v3(s.x, 0, s.z) * a
	B += v3(s.x, 0, s.z) * b
	var o := v3(out.x, 0, out.y)
	var i := -o * WIDE
	k.quad(RIBBON, A - v3(0, below, 0), B - v3(0, below, 0), B + v3(0, HIGH, 0), A + v3(0, HIGH, 0), o)
	k.quad(RIBBON, A + i - v3(0, 0.22, 0), B + i - v3(0, 0.22, 0), B + i + v3(0, HIGH, 0), A + i + v3(0, HIGH, 0), -o)
	var rows: Array = []
	for e: Vector3 in [A, B]:
		var row := PackedVector3Array()
		for j in 13:
			var t := PI * j / 12.0
			row.append(e + i * 0.5 + o * cos(t) * (WIDE * 0.5 + 0.018 * sin(t) + 0.004) + v3(0, HIGH + 0.075 * sin(t), 0))
		rows.append(row)
	_sheet(k, RIBBON, rows, Vector3.UP)
	var pts := PackedVector3Array()
	for e: Vector3 in [A, B]:
		for q: Vector3 in [e - v3(0, below, 0), e + i - v3(0, below, 0), e + v3(0, HIGH + 0.05, 0), e + i + v3(0, HIGH + 0.05, 0)]:
			pts.append(q)
	k.sol_hull(pts)


## the way back over the well to the gallery's door: two beams of cypress on the tree's seven boughs, joists on them, and boards with leaves on
static func _bridge(k: Cd) -> void:
	k.bx(STEP, 12.2, 8.93, 16.76, X1, 9.0, 18.5, 0.0, "")
	k.sol_box(12.2, 8.68, 16.76, X1, 9.0, 18.5)
	for zz: float in [17.02, 18.24]:
		k.bx("beam.g", 10.45, 8.46, zz - 0.13, X1, 8.72, zz + 0.13, 0.012)
	# at the gallery's door they lie in the wall: a plate under both, and under the plate two corbels as white as the stair
	k.bx("beam.g", X1 - 0.30, 8.30, 16.70, X1, 8.46, 18.56, 0.012, "e")
	for zz: float in [17.02, 18.24]:
		for q: Array in [[0.44, 8.08, 8.30, 0.17], [0.31, 7.88, 8.08, 0.155], [0.17, 7.70, 7.88, 0.14]]:
			k.bx(RIBBON, X1 - float(q[0]), q[1], zz - float(q[3]), X1, q[2], zz + float(q[3]), 0.022, "e")
	for j in 17:
		var x := 12.42 + 0.5 * j
		if x > 20.2:
			break
		k.bx("beam.g", x - 0.05, 8.72, 16.775, x + 0.05, 8.87, 18.485, 0.008, "t")
	var from := k.buf("crown").v.size()
	k.flat("crown", Cd.rect2(12.2, 16.76, X1, 18.5), 8.872, false)
	_leaf(k, from)
	k.quad("beam.g", v3(12.2, 8.87, 18.49), v3(X1, 8.87, 18.49), v3(X1, 8.93, 18.49), v3(12.2, 8.93, 18.49), Vector3.BACK)
	k.quad("beam.g", v3(12.2, 8.87, 16.77), v3(X1, 8.87, 16.77), v3(X1, 8.93, 16.77), v3(12.2, 8.93, 16.77), Vector3.FORWARD)
	for q: Array in data()["hold"]:      # a pad on every bough that carries
		var p := TREE + v3(q[0], 0, q[2])
		if absf(p.z - 17.4) < 0.1:      # (one comes up between the beams)
			k.bx("beam.g", p.x - 0.13, 8.44, 16.89, p.x + 0.13, 8.70, 18.37, 0.012)
		k.bx("beam.g", p.x - 0.36, 8.30, p.z - 0.15, p.x + 0.36, 8.465, p.z + 0.15, 0.03)


# ------------------------------------------------------------------ the tree
const SHOOT := Vector2(-0.536, 0.820)      # between two roots, from the middle of the trunk


## ... and it is not dead
static func _shoot(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.4), v3(SHOOT.x, 0.030, SHOOT.y)))
	k.tube("leaf.y", PackedVector3Array([v3(0, 0, 0), v3(0.004, 0.035, 0.002), v3(0.002, 0.070, -0.002), v3(0.006, 0.100, 0.0)]), [0.0030, 0.0026, 0.0020, 0.0014], 7)
	for q: Array in [[0.3, 0.052, 0.050, 0.35], [2.5, 0.076, 0.044, 0.15], [4.6, 0.099, 0.030, -0.45]]:
		k.push(Transform3D(Basis(Vector3.UP, q[0]) * Basis(Vector3.RIGHT, q[3]), v3(0.004, q[1], 0)))
		var l: float = q[2]
		k.tube("leaf.y", PackedVector3Array([v3(0, 0, 0), v3(0, 0.006, 0.012), v3(0, 0.007, 0.020)]), 0.0010, 5)
		var rows: Array = []
		for i in 12:
			var u := i / 11.0
			var w := l * 0.43 * pow(maxf(0.0, sin(PI * pow(lerpf(0.05, 1.0, u), 0.60))), 0.72) * (1.0 + (0.07 if i % 2 == 0 else -0.07))
			var row := PackedVector3Array()
			for s: float in [-1.0, -0.66, -0.33, 0.0, 0.33, 0.66, 1.0]:
				row.append(v3(s * w, 0.007 - l * 0.30 * u * u + l * 0.16 * absf(s) * (1.0 - 0.4 * u) + l * 0.02 * sin(i * 2.1 + s * 3.0), 0.020 + l * u - l * 0.13 * absf(s) * (1.0 - u)))
			rows.append(row)
		k.sheet("leaf.y", rows, false, -1.0, true)
		k.pop()
	k.pop()
	z.thing({"id": "waiting.shoot", "p": TREE + v3(SHOOT.x, 0.10, SHOOT.y), "kind": "look", "reach": 1.8})


static func _tree(z: Node3D, k: Cd) -> void:
	var f := FileAccess.open("res://citadel/data/art/mulberry.bin", FileAccess.READ)
	if f == null or f.get_buffer(4).get_string_from_ascii() != "KTRE":
		push_error("citadel: no mulberry (godot/citadel/tools/make_mulberry.py)")
		return
	var n := f.get_32()
	var t := f.get_32()
	var V := f.get_buffer(n * 12).to_float32_array()
	var N := f.get_buffer(n * 12).to_float32_array()
	var U := f.get_buffer(n * 8).to_float32_array()
	var O := f.get_buffer(n * 8).to_float32_array()
	var I := f.get_buffer(t * 12).to_int32_array()
	k.push(Transform3D(Basis.IDENTITY, TREE))
	var b := k.buf("dead")
	var base := b.v.size()
	for i in n:
		b.v.append(k.xf * v3(V[i * 3], V[i * 3 + 1], V[i * 3 + 2]))
		b.n.append((k.xf.basis * v3(N[i * 3], N[i * 3 + 1], N[i * 3 + 2])).normalized())
		var c := v3(O[i * 2], O[i * 2 + 1], 1.0).normalized()
		b.t.append_array(PackedFloat32Array([c.x, c.y, c.z, 1.0]))
		b.u.append(v2(U[i * 2], U[i * 2 + 1]))
	for i in I:
		b.i.append(base + i)
	for q: Array in data()["thin"]:
		var P := PackedVector3Array()
		var R: Array = []
		for p: Array in q:
			P.append(v3(p[0], p[1], p[2]))
			R.append(float(p[3]))
		k.tube("dead.t", P, R, 9 if float(R[0]) > 0.05 else (7 if float(R[0]) > 0.022 else 5))
	k.sol_cyl(v3(0, 0, 0), 0.66, 3.1)
	k.pop()


## what is left of its bed: earth, a kerb that the roots have pushed about, the stains of its fruit, and wet, for it is still watered
static func _bed(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, TREE))
	var rng := RandomNumberGenerator.new()
	rng.seed = 194
	var rows: Array = []
	for i in 6:
		var row := PackedVector3Array()
		var r: float = [1.32, 1.12, 0.90, 0.68, 0.46, 0.2][i]
		for j in 33:
			var a := TAU * (j % 32) / 32.0
			row.append(v3(cos(a) * r, 0.015 + 0.085 * (1.0 - r / 1.32) + 0.022 * sin(a * 5.0 + r * 7.0) * sin(a * 3.0 + r * 11.0) * (1.0 if i > 0 else 0.0), sin(a) * r))
		rows.append(row)
	var from := k.buf("soil.k").v.size()
	_sheet(k, "soil.k", rows, Vector3.UP)
	k.lie_flat("soil.k", from)
	# it is dead, and what is watered every morning is the moss
	var cushions: Array = []
	while cushions.size() < 96:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf_range(0.18, 1.42))
		var wet := 0.5 + 0.5 * cos(angle_difference(a, 2.45))
		var p := v2(cos(a), sin(a)) * r
		if rng.randf() < 0.22 + 0.78 * wet and p.distance_to(SHOOT) > 0.17:
			cushions.append([p, rng.randf_range(0.055, 0.135) * (0.75 + 0.4 * wet)])
	rows = []
	for i in 23:
		var row := PackedVector3Array()
		var r := lerpf(1.27, 0.34, i / 22.0)
		for j in 129:
			var a := TAU * (j % 128) / 128.0
			var p := v2(cos(a), sin(a)) * r
			var h := -0.03
			for q: Array in cushions:
				var t := 1.0 - p.distance_squared_to(q[0]) / (float(q[1]) * float(q[1]))
				if t > 0.0:
					h = maxf(h, float(q[1]) * 0.46 * pow(t, 0.6))
			row.append(v3(p.x, 0.022 + 0.085 * (1.0 - r / 1.32) + h, p.y))
		rows.append(row)
	from = k.buf("moss.o").v.size()
	_sheet(k, "moss.o", rows, Vector3.UP)
	k.lie_flat("moss.o", from)
	_shoot(z, k)
	for j in 17:
		var a := TAU * j / 17.0
		var near := 9.0
		for e: float in ROOTS:
			near = minf(near, absf(angle_difference(a, e)))
		if near < 0.13:
			continue
		var push := maxf(0.0, 1.0 - near / 0.34)
		k.push(Transform3D(Basis(Vector3.UP, -a + rng.randf_range(-0.05, 0.05) + 0.16 * push) * Basis(Vector3.BACK, -0.10 * push + rng.randf_range(-0.02, 0.02)) * Basis(Vector3.RIGHT, rng.randf_range(-0.03, 0.03) + 0.05 * push), v3(cos(a), 0, sin(a)) * (1.33 + 0.07 * push)))
		k.bx("cobb.d", -0.10, -0.10, -0.215, 0.10, 0.125 + rng.randf_range(-0.012, 0.012) + 0.02 * push, 0.215, 0.022)
		k.pop()
	k.pop()
	# the fruit of a hundred summers
	var sm: ShaderMaterial = z.mats.mat("juice")
	sm.set_shader_parameter("at", Vector4(TREE.x - 0.6, TREE.z + 1.0, 6.6, 0.0))
	sm.set_shader_parameter("way", [Vector4(3.4, 20.0, 9.5, 21.4), Vector4(9.5, 21.4, 12.0, 25.8), Vector4(9.5, 21.4, 17.0, 20.8), Vector4(17.0, 20.8, 20.2, 16.6), Vector4(12.0, 25.6, 16.4, 21.4)])
	sm.set_shader_parameter("ways", 5)
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(X0 + 0.02, Z0 + 0.02, X1 - 0.02, 24.34), [Cd.ring(24, 1.27, v2(TREE.x, TREE.z))]):
		k.flat("juice", q, 0.004, true)
	var wet: ShaderMaterial = z.mats.mat("spilt.tree")
	wet.set_shader_parameter("at", Vector4(TREE.x - 1.55, TREE.z + 1.15, 0.62, 0.50))
	k.flat("spilt.tree", Cd.rect2(TREE.x - 2.7, TREE.z + 0.35, TREE.x - 0.95, TREE.z + 2.1), 0.007, true)
	# the jug it is done with
	k.put(Parts.ewer(k, 0.46, "copp.k"), Transform3D(Basis(Vector3.UP, 0.7), TREE + v3(-1.72, 0.0, 0.72)))
	k.sol_cyl(TREE + v3(-1.72, 0, 0.72), 0.17, 0.4)


## its fruit: silk, and in each a little lamp
static func cocoon(k: Cd, l: float, fat: bool) -> String:
	var nm := "cocoon_%d_%d" % [roundi(l * 100), int(fat)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	k.shadeless(nm)
	p.tube("cocoon.t", PackedVector3Array([Vector3.ZERO, v3(0.004, -l * 0.5, 0.003), v3(0, -l - 0.01, 0)]), 0.0024, 4)
	var long := 0.40 if fat else 0.36
	var wide := 0.098 if fat else 0.082
	var rows: Array = []
	for i in 17:
		var t := i / 16.0
		var s := 0.03 + 0.90 * t                       # (it stops where the hole is)
		var r := wide * pow(sin(PI * s), 0.62) * (1.0 - 0.09 * exp(-pow((s - 0.50) / 0.13, 2.0)))
		var row := PackedVector3Array()
		for j in 21:
			var a := TAU * (j % 20) / 20.0
			var rag := 1.0 + (0.16 * sin(a * 5.0 + 1.0) + 0.10 * sin(a * 8.0 + 4.0)) * smoothstep(0.86, 1.0, t)
			row.append(v3(cos(a) * r * rag, -l - long * t + 0.012 * sin(a * 3.0 + l * 9.0) * smoothstep(0.8, 1.0, t), sin(a) * r * rag))
		rows.append(row)
	var b := p.buf("cocoon")
	var from := b.v.size()
	p.sheet("cocoon", rows, true, -1.0)
	for i in range(from, b.u.size()):
		b.u[i] = v2(wide * TAU * ((i - from) % 21) / 20.0, floorf((i - from) / 21.0) / 16.0)
	# in through the hole
	var last: PackedVector3Array = rows[16]
	var up: Array = [last]
	for q: Array in [[0.80, 0.03], [0.85, 0.08], [0.5, 0.13], [0.02, 0.15]]:
		var row := PackedVector3Array()
		for c in last:
			row.append(v3(c.x * float(q[0]), -l - long + float(q[1]), c.z * float(q[0])))
		up.append(row)
	var bi := p.buf("cocoon.i")
	from = bi.v.size()
	p.sheet("cocoon.i", up, true, -1.0)
	for i in range(from, bi.u.size()):
		bi.u[i] = v2(wide * TAU * ((i - from) % 21) / 20.0, 0.72)
	return nm


static func _cocoons(z: Node3D, k: Cd) -> void:
	var lowest := v3(0, 99, 0)
	var J: Array = data()["hang"]
	lamps = J.size()
	for j in J.size():
		var q: Array = J[j]
		var p := TREE + v3(q[0], q[1], q[2])
		k.put(cocoon(k, q[3], j % 3 == 0), Transform3D(Basis(Vector3.UP, 2.4 * j), p))
		if p.y - float(q[3]) < lowest.y:
			lowest = p - v3(0, float(q[3]) + 0.2, 0)
	for q: Array in [[9.6, 6.0, 21.6, 3.2, 15.0, true], [15.7, 7.2, 21.6, 1.9, 11.0, false], [7.2, 5.4, 20.0, 1.3, 9.0, false], [12.4, 10.0, 21.8, 1.7, 9.0, false]]:
		z.omni(v3(q[0], q[1], q[2]), Color(1.0, 0.78, 0.50), q[3], q[4], {"role": "eve", "by": 0.32, "shadow": q[5], "size": 0.10, "spec": 0.0, "fog": 0.5, "gi": 1.2, "name": "Fruit"} if q[5] else {"role": "eve", "by": 0.32, "spec": 0.0, "fog": 0.3, "nogi": true})
	z.thing({"id": "waiting.cocoons", "p": lowest, "kind": "look", "reach": 7.0})
	var was := [-1.0]
	var ms: Array = [z.mats.mat("cocoon"), z.mats.mat("cocoon.i")]
	z.tick(func(_dt: float) -> void:
		var d: Dictionary = z.host.get("daylight") if z.host != null else {}
		if not d.is_empty() and absf(float(d["dark"]) - float(was[0])) > 0.004:
			was[0] = d["dark"]
			for m: ShaderMaterial in ms:
				m.set_shader_parameter("eve", d["dark"]))


## the leaves have begun to fall again: what has come off the ceiling, swept together under the stair
static func _broom(z: Node3D, k: Cd) -> void:
	var c := v3(16.95, 0.0, 24.02)
	var rng := RandomNumberGenerator.new()
	rng.seed = 61
	var b := k.buf("crown.f")
	for i in 420:
		var a := rng.randf() * TAU
		var r := 0.36 * pow(rng.randf(), 0.62) * (1.0 if i < 360 else 2.3)
		var p := c + v3(cos(a) * r * 1.25, 0.0, sin(a) * r * 0.72)
		p.z = minf(p.z, 24.33)
		p.y = 0.004 + 0.075 * maxf(0.0, 1.0 - r / 0.36) * rng.randf_range(0.55, 1.0)
		var s := rng.randf_range(0.010, 0.030)
		var B := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.5, 0.5) if i < 360 else rng.randf_range(-0.1, 0.1))
		var from := b.v.size()
		var at := v2(rng.randf_range(0.15, 0.85), rng.randf_range(0.2, 0.8))
		var pts := PackedVector3Array()
		var m := 5
		for j in m:
			var e := TAU * j / m
			pts.append(p + B * v3(cos(e) * s * rng.randf_range(0.6, 1.2), 0.002, sin(e) * s * rng.randf_range(0.6, 1.2)))
		k.face("crown.f", pts, B * Vector3.UP)
		for j in range(from, b.v.size()):
			b.u[j] = at + v2((b.v[j].x - p.x) / 17.0, (b.v[j].z - p.z) / 10.8)
	# the broom against the wall of the stair
	k.push(Transform3D(Basis(Vector3.UP, 0.12) * Basis(Vector3.RIGHT, -0.20) * Basis(Vector3.BACK, 0.05), v3(17.72, 0.02, 23.99)))
	k.tube("oak", PackedVector3Array([v3(0, 0.26, 0), v3(0.004, 0.9, 0), v3(0, 1.55, 0.0)]), 0.013, 8, true)
	for j in 46:
		var a := 2.39996 * j
		var r := 0.05 * sqrt(j / 46.0)
		var e := v3(cos(a) * r, 0, sin(a) * r)
		k.tube("tue", PackedVector3Array([e * 0.45 + v3(0, 0.40, 0), e * 0.9 + v3(0, 0.24, 0), v3(e.x * 3.2, 0.005 + 0.02 * absf(sin(j * 1.7)), e.z * 1.9)]), 0.0032, 4)
	for y: float in [0.27, 0.36]:
		k.lathe("rope", PackedVector2Array([v2(0.040, y), v2(0.047, y + 0.012), v2(0.040, y + 0.024)]), 12)
	k.pop()
	z.thing({"id": "waiting.leaves", "p": c + v3(0, 0.08, 0), "kind": "look", "reach": 2.4})
