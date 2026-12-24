extends RefCounted
## THE GRAND VIZIER'S HOUSE from without (2026-12-24): a drawing that has been put up. White walls quite upright, the only ones in the citadel; every edge gone over once
## in black, the south sides, where the sun never comes, hatched by hand; slate on the roof, and not a grain of gold. The front, which everybody sees from across the
## Chasm, is the palace front as it was handed in, with what was struck out of it; the one thing in it that could be paid for is the door. Every second window is a
## drawing of one. Axes: the house's own (cd_z_vizier.gd), set down at AT.
const Cd := preload("res://citadel/cd_kit.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Ledgers := preload("res://citadel/cd_vizier_ledgers.gd")
const Vizier := preload("res://citadel/cd_z_vizier.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")

const AT := Vector3(118.0, 1.0, 195.0)
const G := 0.4                           # the walls' foot, in the citadel's own height
const W := -19.4                         # the one plane all its west sides stand in
const E := 20.4
const HOUSE := {"lean": 0.0, "foot": [["cu.bk", 0.55, 0.045]], "body": "pt.wh", "frieze": {}, "cap": "cu.bk", "crest": ""}
const INK := "pt.bk"


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## a rectangle of the house, in the citadel's axes
static func at(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return Cd.rect2(x0 + AT.x, z0 + AT.z, x1 + AT.x, z1 + AT.z)


## a window that was paid for. x: from the wall's middle, y: its sill in the house's own height
static func pane(x: float, y: float, w: float, h: float) -> Dictionary:
	return Shell.window(x, y + AT.y - G, w, h, {"orders": [[0.13, -0.03, INK]], "rev": "pt.wh", "deep": 0.42, "brow": ""})


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var none := {"behind": false, "gold": "", "solid": true, "roof": "pt.wh"}
	# the anteroom and the small audience
	var a := Shell.block(z, at(W, -36.4, -4.6, -5.4), G, 8.9, HOUSE, {}, {"skip": [2], "from": {1: 6.4}, "gold": "", "roof": "pt.wh", "doors": {"vizier.ante": {"head": "flat", "orders": [[0.17, -0.035, INK]], "rev": "pt.wh", "sill": "cu.sl", "deep": 0.43}}})
	_front(k, a[2]["fr"])
	# the porch between the court and the Ledger Hall, the study
	Shell.block(z, at(-4.6, -9.0, 9.0, -5.4), G, 6.7, HOUSE, {}, none.merged({"skip": [1, 2, 3], "from": {0: 6.4}}))
	var s := Shell.block(z, at(9.0, -22.4, E, -5.4), G, 7.3, HOUSE, {1: [{"x": 1.1, "y": 0.80 + AT.y - G, "w": 6.6, "h": 3.36, "head": "flat", "orders": [[0.12, -0.03, INK]], "rev": "pt.wh", "deep": 0.42, "fill": "ln.cr", "fill_d": 0.40, "sill": "cu.sl"}]},
		none.merged({"skip": [2], "from": {3: 6.4}}))
	_bottles(k, s[1]["fr"], float(s[1]["L"]) * 0.5 + 1.1)
	# the Ledger Hall
	var over := []
	for x: float in [-15.0, -12.0, -9.0, -6.4, 11.0, 14.0, 17.0]:
		over.append(pane(0.5 - x, 7.35, 1.3, 1.2))
	for x: float in [-3.1, -0.4, 2.3, 5.0, 7.7]:
		over.append(pane(0.5 - x, 5.5, 1.5, 3.05))
	for q: Dictionary in over:      # (that wall begins higher up)
		q["y"] = float(q["y"]) - (5.95 - G)
	var h := Shell.block(z, at(W, -5.4, E, 10.4), G, 10.95, HOUSE, {0: over}, none.merged({"from": {0: 5.95, 2: 5.6}, "bare": true}))
	# the table and the bed, the clerks
	var t := Shell.block(z, at(W, 10.4, 7.7, 22.4), G, 6.4, HOUSE, {2: _south([[-14.6, 1.1, 1.2, 1.75], [-7.4, 1.1, 1.2, 1.75], [5.5, 1.0, 1.0, 1.7]], (W + 7.7) * 0.5)},
		none.merged({"skip": [0, 1]}))
	var cw: Array = []
	var ce: Array = []
	for i in 6:
		var w := 12.75 + 3.7 * i
		ce.append(pane(23.4 - w, 2.35, 0.95, 1.15))
		if i > 2:
			cw.append(pane(w - 23.4, 2.35, 0.95, 1.15))
	var c := Shell.block(z, at(7.7, 10.4, E, 36.4), G, 6.4, HOUSE, {1: ce, 3: cw, 2: _south([[11.1, 1.35, 1.1, 1.7], [16.3, 1.35, 1.1, 1.7]], (7.7 + E) * 0.5)}, none.merged({"skip": [0]}))
	_court_walls(z, k)
	_roofs(z, k)
	_drawn_windows(k)
	_hatched(k, h, t, c)
	_edges(k)
	_before(k)
	_garden(z, k)
	_alley(z, k)


static func _south(list: Array, mid: float) -> Array:      # (a wall that looks south runs from west to east)
	var out: Array = []
	for q: Array in list:
		out.append(pane(float(q[0]) - mid, q[1], q[2], q[3]))
	return out


# ------------------------------------------------------------------ the front
## the drawing is 31 m long and 7.6 high; the field left empty for the door lies round its 7.4th metre
static func _front(k: Cd, fr: Transform3D) -> void:
	k.push(fr)
	var y0 := 0.21
	for q: Array in [[0.0, y0, 6.41, y0 + 7.6], [8.39, y0, 31.0, y0 + 7.6], [6.41, 3.60, 8.39, y0 + 7.6]]:
		var uv := Rect2(float(q[0]) / 31.0, 1.0 - (float(q[3]) - y0) / 7.6, (float(q[2]) - float(q[0])) / 31.0, (float(q[3]) - float(q[1])) / 7.6)
		k.piece_of("pi.front", Vector3(q[0], q[1], 0.012), Vector3(q[2], q[1], 0.012), Vector3(q[2], q[3], 0.012), Vector3(q[0], q[3], 0.012), uv)
	# a bell-pull, a slot for paper, a lamp: all three of iron
	k.tube("iron", PackedVector3Array([Vector3(8.72, 2.35, 0.02), Vector3(8.72, 2.35, 0.10), Vector3(8.72, 1.75, 0.10)]), 0.008, 6)
	k.ball("pt.cr", Vector3(8.72, 1.71, 0.10), 0.035, 12)
	k.bx("iron", 6.02, 1.55, 0.0, 6.36, 1.66, 0.035, 0.004)
	k.bx("lq.bk", 6.06, 1.59, 0.034, 6.32, 1.615, 0.037, 0.0)
	k.tube("iron", PackedVector3Array([Vector3(7.4, 3.92, 0.0), Vector3(7.4, 4.02, 0.30), Vector3(7.4, 3.94, 0.52)]), 0.012, 7)
	k.pop()


## the study's window: by day four hundred bottles seen from behind, by night the one red window of the quarter
static func _bottles(k: Cd, fr: Transform3D, x: float) -> void:
	k.push(fr)
	for i in 8:
		var y := 1.40 + 0.48 * i
		k.bx(INK, x - 3.3, y - 0.022, -0.39, x + 3.3, y, -0.20, 0.0)
	for i in 5:
		var w := x - 3.3 + 1.65 * i
		k.bx(INK, w - 0.02, 1.40, -0.395, w + 0.02, 4.76, -0.19, 0.0)
	for i in 7:      # the red ink, as the street behind sees it
		for n in 40:
			if n % 10 != 9 or i % 2 == 0:
				k.put(Vizier._bottle(k, (n * 7 + i * 5) % 3), Transform3D(Basis(Vector3.UP, n * 1.3), Vector3(x - 3.22 + 0.165 * n, 1.40 + 0.48 * i, -0.29)))
	k.pop()


# ------------------------------------------------------------------ the court's own walls, seen from without and from above
static func _court_walls(z: Node3D, k: Cd) -> void:
	for q: Array in [[at(-4.6, -36.4, 10.4, -35.0), 0], [at(9.0, -35.0, 10.4, -22.4), 1]]:
		var p: PackedVector2Array = q[0]
		var j: int = q[1]
		var a := p[j]
		var b := p[(j + 1) % 4]
		var n := v2(0, -1) if j == 0 else v2(1, 0)
		Shell.wall(z, a, b, (a + b) * 0.5 + n * 5.0, G, 6.4, HOUSE, [], {"ends": [true, true], "solid": true, "t": 1.3})
		if j == 0:      # (its east end)
			Shell.wall(z, p[1], p[2], p[1] + v2(5, 0), G, 6.4, HOUSE, [], {"solid": false})
	k.push(Transform3D(Basis.IDENTITY, Vector3(AT.x, 0, AT.z)))
	k.bx("cu.bk", -4.58, 6.40, -36.56, 10.56, 6.54, -34.90, 0.012)
	k.bx("cu.bk", 8.90, 6.40, -34.92, 10.56, 6.541, -22.38, 0.012)
	k.pop()


# ------------------------------------------------------------------ the roofs
static func _roofs(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(AT.x, 0, AT.z)))
	Shell.hipped(k, "rf.sl", Vector3((W + E) * 0.5, 11.0, 2.5), (E - W) * 0.5 + 0.85, 8.75, 4.3, {"gold": INK, "under": "pt.wh", "fin": 1.3})
	# over the anteroom a tent of oiled linen on laths: from here comes the day behind that ceiling
	var c := v2(-12.0, -29.0)
	for j in 4:
		var a := c + v2(-5.6, -5.6).rotated(PI * 0.5 * j)
		var b := c + v2(5.6, -5.6).rotated(PI * 0.5 * j)
		k.face("mu.wh", PackedVector3Array([Vector3(a.x, 8.62, a.y), Vector3(b.x, 8.62, b.y), Vector3(c.x, 10.3, c.y)]), Vector3((a.x + b.x) * 0.5 - c.x, 9.0, (a.y + b.y) * 0.5 - c.y).normalized())
		k.tube(INK, PackedVector3Array([Vector3(a.x, 8.63, a.y), Vector3(c.x, 10.32, c.y)]), 0.045, 6)
		k.tube(INK, PackedVector3Array([Vector3(a.x, 8.62, a.y), Vector3(b.x, 8.62, b.y)]), 0.05, 6)
		for i in range(1, 6):
			var p := a.lerp(b, i / 6.0)
			var up := 1.0 - absf(i / 3.0 - 1.0)
			var q := p.lerp(c, up)
			k.tube(INK, PackedVector3Array([Vector3(p.x, 8.63, p.y), Vector3(q.x, 8.63 + 1.69 * up, q.y)]), 0.018, 5)
		k.quad("pt.wh", Vector3(a.x, 8.25, a.y), Vector3(b.x, 8.25, b.y), Vector3(b.x, 8.62, b.y), Vector3(a.x, 8.62, a.y), Vector3((a.x + b.x) * 0.5 - c.x, 0, (a.y + b.y) * 0.5 - c.y).normalized())
	k.sol_box(c.x - 5.6, 8.2, c.y - 5.6, c.x + 5.6, 9.2, c.y + 5.6)
	# the study's own small light
	k.bx("pt.wh", 13.0, 6.65, -16.1, 15.6, 7.15, -13.9, 0.01, "b")
	for s: float in [-1.0, 1.0]:
		k.quad("win", Vector3(14.3, 7.62, -16.2), Vector3(14.3, 7.62, -13.8), Vector3(14.3 + s * 1.35, 7.15, -13.8), Vector3(14.3 + s * 1.35, 7.15, -16.2), Vector3(s * 0.33, 0.94, 0))
		for i in 4:
			var w := -16.2 + 0.8 * i
			k.tube(INK, PackedVector3Array([Vector3(14.3, 7.63, w), Vector3(14.3 + s * 1.36, 7.16, w)]), 0.020, 5)
	for w: float in [-16.2, -13.8]:
		k.face("pt.wh", PackedVector3Array([Vector3(12.95, 7.15, w), Vector3(15.65, 7.15, w), Vector3(14.3, 7.62, w)]), Vector3(0, 0, signf(w + 15.0)))
	k.tube(INK, PackedVector3Array([Vector3(14.3, 7.64, -16.25), Vector3(14.3, 7.64, -13.75)]), 0.030, 6, true)
	# the stove's pipe, and the soup's
	for q: Array in [[13.7, 34.6, 5.8, 8.6], [-16.9, 12.0, 5.8, 8.2], [4.6, 18.6, 5.8, 7.7]]:
		k.bx("pt.wh", float(q[0]) - 0.32, q[2], float(q[1]) - 0.32, float(q[0]) + 0.32, q[3], float(q[1]) + 0.32, 0.01, "b")
		k.bx(INK, float(q[0]) - 0.40, float(q[3]) - 0.02, float(q[1]) - 0.40, float(q[0]) + 0.40, float(q[3]) + 0.10, float(q[1]) + 0.40, 0.01)
		k.lathe_at(INK, v2(q[0], q[1]), PackedVector2Array([v2(0.13, float(q[3]) + 0.10), v2(0.13, float(q[3]) + 0.55), v2(0.20, float(q[3]) + 0.60), v2(0.0, float(q[3]) + 0.78)]), 12)
		k.sol_box(float(q[0]) - 0.4, q[2], float(q[1]) - 0.4, float(q[0]) + 0.4, float(q[3]) + 0.1, float(q[1]) + 0.4)
	# on the clerks' roof: what they wear, drying, black at one end and white at the other; a table, and somebody's kite-line
	for r in 3:
		var w := 14.6 + 4.6 * r
		for x: float in [9.4, 18.8]:
			k.tube(INK, PackedVector3Array([Vector3(x, 5.8, w), Vector3(x, 8.05, w)]), 0.03, 7, true)
		k.tube("rope", PackedVector3Array([Vector3(9.4, 8.0, w), Vector3(12.5, 7.86, w), Vector3(15.7, 7.86, w), Vector3(18.8, 8.0, w)]), 0.007, 5)
		for i in 8:
			var black := i + r * 2 < 5
			k.put(Craft.robe(k, "wo.bk" if black else "mu.wh", "mu.wh" if black else INK, 1.42 if black else 1.05), Transform3D(Basis(Vector3.UP, 0.14 * sin(i * 2.2 + r)), Vector3(10.2 + 1.08 * i, 7.93 - 0.05 * sin(PI * (i + 0.5) / 8.0), w)))
	k.bx("wd.wh", 11.4, 6.52, 28.2, 13.2, 6.56, 29.0, 0.006)
	for x: float in [11.6, 13.0]:
		k.bx(INK, x - 0.03, 5.8, 28.3, x + 0.03, 6.52, 28.9, 0.0)
	for q: Array in [[11.8, 27.8, PI], [12.8, 29.4, 0.0], [10.9, 28.6, -1.4]]:
		k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 5.8, q[1])))
	k.pop()


# ------------------------------------------------------------------ the windows that were not paid for
static func _drawn_windows(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	k.push(Cd.wall_frame(v2(W, -5.4), v2(W, 22.4), v2(-60, 0), 0.0))      # (its x runs south from -5.4)
	for i in 6:
		Ledgers.inkwin(k, 1.9 + 2.5 * i, 5.4, 1.0)
	for i in 4:
		if i != 2:
			Ledgers.inkwin(k, 2.6 + 3.4 * i, 1.0, 1.15)
	for i in 3:
		Ledgers.inkwin(k, 18.3 + 3.4 * i, 1.1, 1.0)
	k.pop()
	k.push(Cd.wall_frame(v2(E, -5.4), v2(E, 10.4), v2(60, 0), 0.0))      # (north from 10.4)
	for i in 5:
		Ledgers.inkwin(k, 2.9 + 2.5 * i, 5.2, 1.0)
	for i in 3:
		Ledgers.inkwin(k, 2.9 + 5.0 * i, 0.9, 1.15)
	k.pop()
	k.push(Cd.wall_frame(v2(9.0, -22.4), v2(E, -22.4), v2(0, -90), 0.0))
	for i in 3:
		Ledgers.inkwin(k, 2.5 + 3.2 * i, 1.2, 1.0)
	k.pop()
	k.push(Cd.wall_frame(v2(W, -36.4), v2(10.4, -36.4), v2(0, -90), 0.0))      # (west from 10.4: the court's wall, then the anteroom's)
	for i in 4:
		Ledgers.inkwin(k, 17.2 + 3.4 * i, 1.2, 1.2)
	k.pop()
	k.pop()


# ------------------------------------------------------------------ shade, by hand
## lines with a pen over a wall L long, from y0 to y1, clear of the holes
static func hatch(k: Cd, L: float, y0: float, y1: float, holes: Array, gap: float, slant: float, sd: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var dx := (y1 - y0) * slant
	var all := Cd.rect2(0.12, y0, L - 0.12, y1)
	var x := minf(0.0, -dx)
	while x < L - minf(0.0, dx):
		var parts: Array = Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([v2(x, y0), v2(x + dx, y1)]), all)
		for h: PackedVector2Array in holes:
			var next: Array = []
			for p: PackedVector2Array in parts:
				next.append_array(Geometry2D.clip_polyline_with_polygon(p, h))
			parts = next
		for p: PackedVector2Array in parts:
			var a := p[0]
			var b := p[p.size() - 1]
			var l := a.distance_to(b)
			if l < 0.25:
				continue
			var d := (b - a) / l
			a += d * rng.randf_range(0.0, 0.16)
			b -= d * rng.randf_range(0.0, 0.22)
			var n := d.orthogonal() * rng.randf_range(0.008, 0.013)
			k.face(INK, PackedVector3Array([Vector3(a.x + n.x, a.y + n.y, 0.007), Vector3(a.x - n.x, a.y - n.y, 0.007), Vector3(b.x - n.x * 0.4, b.y - n.y * 0.4, 0.007), Vector3(b.x + n.x * 0.4, b.y + n.y * 0.4, 0.007)]), Vector3(0, 0, 1))
		x += gap * rng.randf_range(0.72, 1.28)


static func _hatched(k: Cd, h: Array, t: Array, c: Array) -> void:
	var win := func(L: float, list: Array, mid: float) -> Array:
		var out: Array = []
		for q: Array in list:
			out.append(Cd.moved(Cd.outline("flat", float(q[2]) + 0.44, float(q[3]) + 0.44, 2), v2(L * 0.5 + float(q[0]) - mid, float(q[1]) + AT.y - G - 0.22)))
		return out
	var a: Dictionary = h[2]      # the hall over the lower roofs; under its eaves twice
	k.push(a["fr"])
	hatch(k, a["L"], 0.75, float(a["H"]), [], 0.15, 0.75, 1)
	hatch(k, a["L"], float(a["H"]) - 1.5, float(a["H"]), [], 0.15, -0.75, 2)
	k.pop()
	a = t[0]
	k.push(a["fr"])
	hatch(k, a["L"], 0.62, float(a["H"]) - 0.05, win.call(a["L"], [[-14.6, 1.1, 1.2, 1.75], [-7.4, 1.1, 1.2, 1.75], [5.5, 1.0, 1.0, 1.7]], (W + 7.7) * 0.5), 0.15, 0.75, 3)
	k.pop()
	a = c[1]
	k.push(a["fr"])
	hatch(k, a["L"], 0.62, float(a["H"]) - 0.05, win.call(a["L"], [[11.1, 1.35, 1.1, 1.7], [16.3, 1.35, 1.1, 1.7]], (7.7 + E) * 0.5), 0.15, 0.75, 4)
	k.pop()


## every corner that stands out, gone over once
static func _edges(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(AT.x, 0, AT.z)))
	for q: Array in [[W, -36.4, -1, -1, G + 0.6, 8.88], [-4.6, -36.4, 1, -1, 6.56, 8.88], [10.4, -36.4, 1, -1, G + 0.6, 6.40], [9.0, -22.4, -1, -1, 6.56, 7.28], [E, -22.4, 1, -1, G + 0.6, 7.28],
			[W, -5.4, -1, -1, 8.9, 10.95], [E, -5.4, 1, -1, 7.3, 10.95], [W, 10.4, -1, 1, 6.4, 10.95], [E, 10.4, 1, 1, 6.4, 10.95], [W, 22.4, -1, 1, G + 0.6, 6.38], [7.7, 36.4, -1, 1, G + 0.6, 6.38], [E, 36.4, 1, 1, G + 0.6, 6.38]]:
		var x: float = q[0]
		var w: float = q[1]
		var sx: float = q[2]
		var sz: float = q[3]
		k.bx(INK, minf(x + sx * 0.012, x - sx * 0.060), q[4], minf(w + sz * 0.012, w - sz * 0.060), maxf(x + sx * 0.012, x - sx * 0.060), q[5], maxf(w + sz * 0.012, w - sz * 0.060), 0.0, "tb")
	k.pop()


## two trees by the door, of board, each with a stick behind it. From the walk along the Chasm they are quite good
static func _before(k: Cd) -> void:
	var tree := PackedVector2Array()
	for i in 41:
		var t := i / 40.0
		var a := (t - 0.5) * TAU * 0.999
		var u := (1.0 + cos(a)) * 0.5            # (1 at the tip, 0 at the foot)
		tree.append(v2(sin(a) * 0.40 * pow(1.0 - u, 0.35) * (1.0 if u > 0.04 else 0.55), 0.55 + 2.35 * u))
	k.push(Transform3D(Basis.IDENTITY, AT + Vector3(0, -0.06, 0)))
	for w: float in [-31.7, -26.3]:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-20.7, 0, w)))
		k.plate(INK, Cd.grow(tree, 0.035, true), 0.0, {"back": true})
		k.plate("pt.wh", tree, 0.006)
		var rng := RandomNumberGenerator.new()
		rng.seed = int(absf(w) * 10.0)
		for i in 90:      # ink strokes, all leaning up and in
			var u := rng.randf()
			var x := rng.randf_range(-1.0, 1.0)
			var y := 0.62 + 2.1 * u
			var half := 0.40 * pow(1.0 - u, 0.45)
			x *= half * 0.86
			var l := rng.randf_range(0.08, 0.22)
			var d := v2(-x * 0.9, 0.5).normalized()
			if x > half * 0.15 or rng.randf() < 0.35:
				k.face(INK, PackedVector3Array([Vector3(x - 0.010, y, 0.009), Vector3(x + 0.010, y, 0.009), Vector3(x + d.x * l, y + d.y * l, 0.009)]), Vector3(0, 0, 1))
		k.bx(INK, -0.05, 0.0, -0.010, 0.05, 0.60, 0.012, 0.0)
		k.tube("plank", PackedVector3Array([Vector3(0.0, 1.7, -0.02), Vector3(0.04, 0.0, -0.72)]), 0.022, 6, true)
		k.bx("plank", -0.20, 0.0, -0.10, 0.20, 0.07, 0.10, 0.004)
		k.sol_box(-0.3, 0.0, -0.3, 0.3, 2.2, 0.06)
		k.pop()
	k.flat("wo.bk", Cd.rect2(-20.6, -29.7, -19.7, -28.3), 0.075, true)
	k.pop()


# ------------------------------------------------------------------ the garden: it has been approved, but for the plants
const PLOT := Rect2(100.0, 142.0, 42.0, 16.0)


static func _g(x: float, z: float) -> float:      # the ground as it is drawn: flat between corners two metres apart
	var i := floorf(x * 0.5) * 2.0
	var j := floorf(z * 0.5) * 2.0
	var u := (x - i) * 0.5
	var v := (z - j) * 0.5
	return lerpf(lerpf(Ground.inner(i, j).x, Ground.inner(i + 2.0, j).x, u), lerpf(Ground.inner(i, j + 2.0).x, Ground.inner(i + 2.0, j + 2.0).x, u), v) - 0.07


## The plan of it lies on the ground at its full size, in black chippings on white, as it came back from being reckoned up. The iron frames for clipping the bushes in
## have been delivered; they have stood there for eleven winters with nothing in them, and it turns out that one can sit in an outline quite well
static func _garden(z: Node3D, k: Cd) -> void:
	for j in 8:
		for i in 21:
			var x := PLOT.position.x + 2.0 * i
			var w := PLOT.position.y + 2.0 * j
			var p := PackedVector3Array()
			for q: Array in [[0, 2], [2, 2], [2, 0], [0, 0]]:
				p.append(Vector3(x + float(q[0]), _g(x + float(q[0]), w + float(q[1])) + 0.08, w + float(q[1])))
			k.piece_of("pi.plan", p[0], p[1], p[2], p[3], Rect2(i / 21.0, j / 8.0, 1.0 / 21.0, 1.0 / 8.0))
	for q: Array in [[0, 0, 42, 0], [42, 0, 42, 16], [0, 16, 42, 16], [0, 0, 0, 16]]:      # its kerb
		var a := v2(100.0 + float(q[0]), 142.0 + float(q[1]))
		var b := v2(100.0 + float(q[2]), 142.0 + float(q[3]))
		var n := roundi(a.distance_to(b) / 2.0)
		for i in n:
			var c := a.lerp(b, (i + 0.5) / n)
			var way := (b - a).normalized()
			k.push(Transform3D(Basis(Vector3(way.x, 0, way.y), Vector3.UP, Vector3(-way.y, 0, way.x)), Vector3(c.x, _g(c.x, c.y), c.y)))
			k.bx("cu.bk", -1.0, -0.16, -0.09, 1.0, 0.125, 0.09, 0.008, "b")
			k.pop()
	var set_down := func(nm: String, u: float, v: float, turn: float, s: float, r: float, h: float) -> void:
		var c := v2(PLOT.position.x + u, PLOT.position.y + v)
		var y := _g(c.x, c.y) + 0.08
		k.put(nm, Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * s), Vector3(c.x, y, c.y)))
		if r > 0.0:
			k.sol_cyl(Vector3(c.x, y, c.y), r, h)
	for u in 5:
		set_down.call(_wire(k, "cypress"), 1.7 + 0.8 + 1.58 * u, 1.7 + 0.7 + 1.74, 0.4 * u, 0.80 + 0.12 * absf(u - 2.0), 0.55, 3.0)
	for u in 3:
		set_down.call(_wire(k, "egg" if u == 1 else "cypress"), 22.3 + 0.8 + 3.16 * u, 1.7 + 0.7 + 1.74, 0.0, 1.0 if u == 1 else 0.9, 0.7, 2.6)
	set_down.call(_wire(k, "peacock"), 3.9, 11.6, -PI * 0.5, 1.0, 0.7, 1.6)
	set_down.call(_wire(k, "peacock"), 7.4, 11.6, PI * 0.5, 1.0, 0.7, 1.6)
	set_down.call(_wire(k, "tree"), 24.3, 11.85, 0.3, 1.0, 0.4, 4.0)
	set_down.call(_wire(k, "tree"), 28.2, 11.85, 1.1, 0.82, 0.4, 4.0)
	set_down.call(_wire(k, "jet"), 21.0, 8.0, 0.0, 1.0, 0.0, 0.0)
	set_down.call(_wire(k, "beast"), 36.25, 11.85, PI * 0.5, 1.0, 1.0, 1.5)
	set_down.call(_wire(k, "house"), 16.25, 11.85, 0.0, 1.0, 0.0, 0.0)
	var c := Vector3(116.25, _g(116.25, 153.85) + 0.08, 153.85)
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		k.sol_cyl(c + Vector3(cos(a) * 1.5, 0, sin(a) * 1.5), 0.06, 2.3)
	k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, PI * 0.92), c + Vector3(0.15, 0, 0.35)))
	k.put(Ledgers.pot(k, false), Transform3D(Basis.IDENTITY, c + Vector3(0.75, 0, 0.15)))
	# one of them has begun without waiting for permission
	var g: RefCounted = z.grow()
	var b := Vector3(136.25, _g(136.25, 153.85) + 0.08, 153.85)
	g.put("boon.cr", b + Vector3(-0.45, 0, 0.1), 0.6, 0.55)
	for q: Array in [[101.2, 143.2], [109.8, 150.2], [121.8, 146.9], [131.2, 155.4], [140.9, 143.4], [127.7, 150.4], [118.2, 156.6], [134.3, 149.2]]:
		g.put("dande", Vector3(q[0], _g(q[0], q[1]) + 0.08, q[1]), INF, 1.0)
	z.thing({"id": "viz.garden.plan", "p": Vector3(121.0, _g(121, 150) + 0.3, 150.0), "kind": "read", "reach": 6.0})
	z.thing({"id": "viz.garden.frames", "p": Vector3(105.6, _g(105, 153) + 1.2, 153.6), "kind": "look", "reach": 4.0})
	z.thing({"id": "viz.garden.jet", "p": Vector3(121.0, _g(121, 150) + 1.5, 150.0), "kind": "look", "reach": 3.0})
	z.thing({"id": "viz.garden.house", "p": c + Vector3(0.15, 0.5, 0.35), "kind": "sit", "reach": 2.2})
	z.thing({"id": "viz.garden.bush", "p": b + Vector3(0, 0.9, 0), "kind": "look", "reach": 3.2})


## frames of black rod, each a thing drawn in the air: cypress, egg, peacock, tree, jet, beast, house
static func _wire(k: Cd, what: String) -> String:
	var nm := "wire_" + what
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 150.0)
	var turned := func(prof: PackedVector2Array, n: int, rings: Array, sx: float, sz: float, at: Vector3) -> void:
		var fine := PackedVector2Array()
		for i in prof.size() - 1:
			for j in 4:
				var a0 := prof[maxi(i - 1, 0)]
				var a3 := prof[mini(i + 2, prof.size() - 1)]
				fine.append(prof[i].cubic_interpolate(prof[i + 1], a0, a3, j / 4.0))
		fine.append(prof[prof.size() - 1])
		for i in n:
			var a := TAU * i / n
			var l := PackedVector3Array()
			for q in fine:
				l.append(at + Vector3(cos(a) * q.x * sx, q.y, sin(a) * q.x * sz))
			p.tube(INK, l, 0.013, 5)
		for y: float in rings:
			var r := 0.0
			for i in fine.size() - 1:
				if (fine[i].y - y) * (fine[i + 1].y - y) <= 0.0 and absf(fine[i + 1].y - fine[i].y) > 1e-5:
					r = lerpf(fine[i].x, fine[i + 1].x, (y - fine[i].y) / (fine[i + 1].y - fine[i].y))
			_loop(p, at + Vector3(0, y, 0), Vector3(r * sx, 0, 0), Vector3(0, 0, r * sz), 0.013)
	match what:
		"cypress":
			turned.call(PackedVector2Array([v2(0.34, 0.0), v2(0.62, 0.55), v2(0.66, 1.15), v2(0.52, 1.95), v2(0.28, 2.75), v2(0.0, 3.45)]), 7, [0.0, 0.55, 2.6], 1.0, 1.0, Vector3.ZERO)
			var l := PackedVector3Array()
			for i in 91:
				var t := i / 90.0
				var y := 0.05 + 3.3 * t
				var r := 0.66 * sin(PI * pow(clampf(0.10 + 0.90 * t, 0, 1), 0.62)) + 0.02
				l.append(Vector3(cos(t * TAU * 5.0) * r, y, sin(t * TAU * 5.0) * r))
			p.tube(INK, l, 0.016, 5)
		"egg":
			turned.call(PackedVector2Array([v2(0.10, 0.0), v2(0.10, 0.55), v2(0.62, 0.95), v2(0.80, 1.55), v2(0.58, 2.2), v2(0.0, 2.55)]), 10, [0.0, 0.95, 1.55, 2.1], 1.0, 1.0, Vector3.ZERO)
		"tree":      # a cloud on a stalk, three times through itself
			for j in 3:
				p.push(Transform3D(Basis(Vector3.UP, PI * j / 3.0), Vector3.ZERO))
				var l := PackedVector3Array()
				for i in 121:
					var a := -PI * 0.5 + TAU * i / 120.0
					var r := 1.0 + 0.16 * absf(sin(a * 4.5 + j))
					l.append(Vector3(cos(a) * r * 1.45, 3.35 + sin(a) * r * 1.05, 0))
				p.tube(INK, l, 0.016, 5)
				for s: float in [-1.0, 1.0]:
					p.tube(INK, PackedVector3Array([Vector3(s * 0.20, 0, 0), Vector3(s * 0.13, 1.1, 0), Vector3(s * 0.12, 2.3, 0), Vector3(s * 0.42, 3.0, 0), Vector3(s * 0.80, 3.5, 0)]), 0.014, 5)
				p.pop()
			for y: float in [0.0, 1.1, 2.3]:
				_loop(p, Vector3(0, y, 0), Vector3(0.20 if y == 0.0 else 0.13, 0, 0), Vector3(0, 0, 0.20 if y == 0.0 else 0.13), 0.011)
		"jet":      # the fountain has been allowed as drawn
			for j in 12:
				var a := TAU * j / 12.0
				var l := PackedVector3Array()
				for i in 25:
					var t := i / 24.0
					var h: float = 2.7 if j % 2 == 0 else 1.9
					var o: float = 1.55 if j % 2 == 0 else 1.0
					l.append(Vector3(cos(a) * o * t, h * (1.0 - pow(2.0 * t - 0.72, 2.0) / 0.5184) if t < 0.36 else h * (1.0 - pow((t - 0.36) / 0.64, 2.0)), sin(a) * o * t))
				p.tube(INK, l, 0.013, 5)
				var e := l[l.size() - 1]
				p.ball(INK, Vector3(e.x, 0.03, e.z), 0.030, 7)
				_loop(p, Vector3(e.x, 0.015, e.z), Vector3(0.13, 0, 0), Vector3(0, 0, 0.13), 0.008)
			for r: float in [0.35, 0.75, 1.85]:
				_loop(p, Vector3(0, 0.012, 0), Vector3(r, 0, 0), Vector3(0, 0, r), 0.012)
		"peacock":      # faces +z; its fan behind it
			turned.call(PackedVector2Array([v2(0.0, 0.50), v2(0.24, 0.58), v2(0.33, 0.80), v2(0.25, 1.02), v2(0.0, 1.10)]), 8, [0.65, 0.80, 0.97], 0.85, 1.5, Vector3.ZERO)
			for s: float in [-1.0, 1.0]:
				p.tube(INK, PackedVector3Array([Vector3(s * 0.13, 0.58, 0.05), Vector3(s * 0.13, 0.28, -0.03), Vector3(s * 0.13, 0.0, 0.05), Vector3(s * 0.13, 0.0, 0.20)]), 0.014, 5)
				p.tube(INK, PackedVector3Array([Vector3(s * 0.09, 0.95, 0.34), Vector3(s * 0.075, 1.25, 0.52), Vector3(s * 0.05, 1.55, 0.50), Vector3(s * 0.055, 1.72, 0.55), Vector3(0, 1.70, 0.74)]), 0.013, 5)
				p.tube(INK, PackedVector3Array([Vector3(s * 0.055, 1.72, 0.55), Vector3(0, 1.80, 0.56)]), 0.012, 5)
			for y: float in [1.10, 1.30, 1.50]:
				_loop(p, Vector3(0, y, 0.44 + 0.08 * sin((y - 1.0) * 3.0)), Vector3(0.082 - 0.05 * (y - 1.1), 0, 0), Vector3(0, 0.02, 0.07), 0.010)
			for i in 3:
				p.tube(INK, PackedVector3Array([Vector3(0, 1.80, 0.55), Vector3(0.05 * (i - 1), 1.96, 0.52 - 0.02 * i)]), 0.008, 5)
				p.ball(INK, Vector3(0.05 * (i - 1), 1.97, 0.52 - 0.02 * i), 0.018, 6)
			for i in 15:
				var a := PI * (0.02 + 0.96 * i / 14.0)
				var L := 1.55 + 0.20 * sin(a)
				var e := Vector3(cos(a) * L, 0.75 + sin(a) * L, -0.62 - 0.18 * sin(a))
				p.tube(INK, PackedVector3Array([Vector3(cos(a) * 0.10, 0.80 + sin(a) * 0.10, -0.40), e * 0.5 + Vector3(0, 0.40, -0.25), e]), 0.011, 5)
				_loop(p, e + Vector3(cos(a), sin(a), 0) * 0.13, Vector3(cos(a), sin(a), 0) * 0.13, Vector3(-sin(a), cos(a), 0) * 0.095, 0.011)
				p.ball("pt.cr" if i % 5 == 2 else INK, e + Vector3(cos(a), sin(a), 0) * 0.13, 0.026, 7)
		"beast":      # faces +z
			turned.call(PackedVector2Array([v2(1.0, 0.42), v2(1.02, 0.62), v2(0.86, 1.05), v2(0.50, 1.42), v2(0.0, 1.56)]), 14, [0.42, 0.72, 1.05, 1.35], 0.80, 1.18, Vector3.ZERO)
			for q: Array in [[-0.48, 0.72], [0.48, 0.72], [-0.48, -0.72], [0.48, -0.72]]:
				for y: float in [0.0, 0.22]:
					_loop(p, Vector3(q[0], y + 0.008, q[1]), Vector3(0.16, 0, 0), Vector3(0, 0, 0.18), 0.012)
				for i in 5:
					var a := TAU * i / 5.0
					p.tube(INK, PackedVector3Array([Vector3(float(q[0]) + cos(a) * 0.16, 0, float(q[1]) + sin(a) * 0.18), Vector3(float(q[0]) + cos(a) * 0.14, 0.44, float(q[1]) + sin(a) * 0.16)]), 0.011, 5)
			for q: Array in [[1.12, 0.62, 0.27], [1.36, 0.60, 0.28], [1.62, 0.52, 0.21]]:
				_loop(p, Vector3(0, q[1], q[0]), Vector3(q[2], 0, 0), Vector3(0, float(q[2]) * 0.95, 0), 0.012)
			for i in 6:
				var a := TAU * i / 6.0
				var d := Vector3(cos(a), sin(a) * 0.95, 0)
				p.tube(INK, PackedVector3Array([Vector3(0, 0.62, 1.12) + d * 0.27, Vector3(0, 0.60, 1.36) + d * 0.28, Vector3(0, 0.52, 1.62) + d * 0.21, Vector3(0, 0.46, 1.74)]), 0.011, 5)
				p.tube(INK, PackedVector3Array([Vector3(0, 0.62, -1.15) + d * 0.18, Vector3(0, 0.45, -1.60) + d * 0.11, Vector3(0, 0.22, -2.05)]), 0.011, 5)
			for s: float in [-1.0, 1.0]:
				p.ball(INK, Vector3(s * 0.23, 0.68, 1.46), 0.035, 8)
		"house":      # the Vizier's summer house, to sit in
			for i in 6:
				var a := TAU * (i + 0.5) / 6.0
				var b := TAU * (i + 1.5) / 6.0
				var A := Vector3(cos(a) * 1.5, 0, sin(a) * 1.5)
				var B := Vector3(cos(b) * 1.5, 0, sin(b) * 1.5)
				for d: float in [-0.05, 0.05]:
					p.tube(INK, PackedVector3Array([A * (1.0 + d), A * (1.0 + d) + Vector3(0, 2.4, 0)]), 0.012, 5)
				if i != 4:
					p.tube(INK, PackedVector3Array([A + Vector3(0, 0.45, 0), B + Vector3(0, 0.45, 0)]), 0.012, 5)
				var arch := PackedVector3Array()
				for q in Cd.outline("persian", 1.36, 0.95, 8):
					arch.append((A + B) * 0.5 + (B - A).normalized() * q.x + Vector3(0, 1.42 + q.y, 0))
				arch = arch.slice(0, arch.size())
				p.tube(INK, arch, 0.012, 5)
				p.tube(INK, PackedVector3Array([A + Vector3(0, 2.4, 0), B + Vector3(0, 2.4, 0)]), 0.014, 5)
				p.tube(INK, PackedVector3Array([A * 1.22 + Vector3(0, 2.28, 0), B * 1.22 + Vector3(0, 2.28, 0)]), 0.012, 5)
				p.tube(INK, PackedVector3Array([A + Vector3(0, 2.4, 0), A * 1.22 + Vector3(0, 2.28, 0)]), 0.012, 5)
			turned.call(PackedVector2Array([v2(1.12, 2.42), v2(1.12, 2.85), v2(1.38, 3.25), v2(1.22, 3.80), v2(0.62, 4.35), v2(0.10, 4.85), v2(0.0, 5.35)]), 12, [2.85, 3.25, 3.80, 4.35], 1.0, 1.0, Vector3.ZERO)
			p.ball("pt.cr", Vector3(0, 5.38, 0), 0.07, 9)
	return nm


static func _loop(p: Cd, c: Vector3, u: Vector3, v: Vector3, r: float) -> void:
	var l := PackedVector3Array()
	var n := 14 if u.length() < 0.35 else 26
	for i in n + 1:
		var a := TAU * i / n
		l.append(c + u * cos(a) + v * sin(a))
	p.tube(INK, l, r, 5)


# ------------------------------------------------------------------ the alley behind, where the red ink goes
static func _alley(z: Node3D, k: Cd) -> void:
	for i in 37:
		var a := 158.0 + 2.0 * i
		var b := a + 2.0
		for q: Array in [[138.3, 140.0], [140.0, 140.78], [140.98, 142.0], [142.0, 143.6]]:
			var x0: float = q[0]
			var x1: float = q[1]
			k.quad("cu.sl", Vector3(x0, _g(x0, a) + 0.07, a), Vector3(x1, _g(x1, a) + 0.07, a), Vector3(x1, _g(x1, b) + 0.07, b), Vector3(x0, _g(x0, b) + 0.07, b), Vector3.UP)
		for x: float in [140.745, 141.015]:
			var y := (_g(x, a) + _g(x, b)) * 0.5
			k.bx("cu.bk", x - 0.035, y - 0.1, a, x + 0.035, y + 0.085, b, 0.0, "b")
	for i in 22:      # from the study's spout northwards to the drain
		var a := 183.4 - i * 1.1
		var b := a - 1.1
		k.quad("li.d0", Vector3(140.77, _g(140.88, a) + 0.055, a), Vector3(140.99, _g(140.88, a) + 0.055, a), Vector3(140.99, _g(140.88, b) + 0.055, b), Vector3(140.77, _g(140.88, b) + 0.055, b), Vector3.UP)
	var y := _g(139, 183.4)
	k.quad("li.d0", Vector3(138.7, y + 0.084, 183.33), Vector3(138.7, y + 0.084, 183.45), Vector3(140.74, _g(140.7, 183.4) + 0.082, 183.42), Vector3(140.74, _g(140.7, 183.4) + 0.082, 183.36), Vector3.UP)
	k.lathe_at("li.d0", v2(138.74, 183.39), PackedVector2Array([v2(0.16, y + 0.082), v2(0.0, y + 0.088)]), 12)
	k.tube("bron", PackedVector3Array([Vector3(138.3, y + 1.32, 183.39), Vector3(138.55, y + 1.30, 183.39), Vector3(138.64, y + 1.22, 183.39)]), 0.032, 9, true)
	k.tube("li.d0", PackedVector3Array([Vector3(138.64, y + 1.23, 183.39), Vector3(138.70, y + 0.95, 183.39), Vector3(138.73, y + 0.5, 183.39), Vector3(138.74, y + 0.06, 183.39)]), PackedFloat32Array([0.016, 0.011, 0.009, 0.010]), 7, true)
	k.bx("bron", 140.70, _g(140.8, 158.9) + 0.03, 158.72, 141.06, _g(140.8, 158.9) + 0.075, 159.12, 0.006)
	# what is put out at the back
	for q: Array in [[138.95, 176.2, 0.3], [139.1, 176.9, 1.7], [138.9, 200.4, 0.9]]:
		k.put(Shed.basket(k, "pp.wh", 0.30), Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], _g(q[0], q[1]) + 0.06, q[1])))
	k.put(Shed.cart(k, "sacks"), Transform3D(Basis(Vector3.UP, 0.1), Vector3(139.75, _g(139.7, 208.0) + 0.06, 208.0)))
	k.sol_box(138.9, 0.0, 206.4, 140.6, 1.9, 209.6)
	k.put(Ledgers.cat(k), Transform3D(Basis(Vector3.UP, 0.8), Vector3(139.3, y + 0.06, 182.5)))
	z.thing({"id": "viz.alley.red", "p": Vector3(138.75, y + 0.8, 183.4), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ from afar, while the rooms are put away
static func stand_in(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	k.flat("cu.sl", Cd.rect2(-4.6, -35.0, 9.0, -9.0), -0.01, true)
	for q: Array in [[v2(-4.6, -35.0), v2(9.0, -35.0)], [v2(9.0, -35.0), v2(9.0, -9.0)], [v2(9.0, -9.0), v2(-4.6, -9.0)], [v2(-4.6, -9.0), v2(-4.6, -35.0)]]:
		var L := k.on_wall(q[0], q[1], v2(2.2, -22.0), 0.0)
		k.skin("pi.garden", 0.0, L, 0.0, 3.3)
		k.skin("pt.wh", 0.0, L, 3.3, 5.4)
		k.pop()
	k.flat("wa.black", Cd.rect2(Vizier.TREE.x - 2.3, Vizier.TREE.y - 2.3, Vizier.TREE.x + 2.3, Vizier.TREE.y + 2.3), 0.24, true)
	Vizier.tree(k, 700)
	k.pop()
