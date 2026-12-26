extends RefCounted
## THE GRAND VIZIER'S HOUSE from without (2026-12-24, and again on 12-25: PLAN.md 2a). Seen from the end of the Long Passage, across the Chasm, it is the noblest front in the
## citadel: blocks cut to a point, a cornice of cells, four arches and through them a hall of columns that goes on for ever, with the afternoon lying across its floor. It
## is lime. Two coats of it, black under white, and the white scratched away again while it was wet (tools/make_graff.py, shaders/cd_graff.gdshader): the marble the Treasury
## could not pay for. It is reckoned for one eye, whose place is marked by a stud in the floor of the last arch; from anywhere else the hall leans. What stands in the round is one
## door, and the windows somebody needs. White, black and slate, and not a grain of gold. Axes: the house's own (cd_z_vizier.gd), set down at AT.
const Cd := preload("res://citadel/cd_kit.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Ledgers := preload("res://citadel/cd_vizier_ledgers.gd")
const Vizier := preload("res://citadel/cd_z_vizier.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")

const AT := Vector3(118.0, 1.0, 195.0)
const G := 0.4                           # the walls' foot, in the citadel's own height
const W := -19.4                         # the one plane all its west sides stand in
const E := 20.4
const HOUSE := {"lean": 0.0, "foot": [["cu.sl", 0.55, 0.045]], "body": "graff.pt", "frieze": {}, "cap": "cu.sl", "crest": ""}
const INK := "beam.k"                    # what little wood shows
const CORN := 1.30                       # the drawn cornice under every coping


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## a rectangle of the house, in the citadel's axes
static func at(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return Cd.rect2(x0 + AT.x, z0 + AT.z, x1 + AT.x, z1 + AT.z)


## a window that was paid for. x: from the wall's middle, y: its sill in the house's own height
static func pane(x: float, y: float, w: float, h: float) -> Dictionary:
	return Shell.window(x, y + AT.y - G, w, h, {"orders": [[0.15, -0.035, "cu.sl"]], "rev": "pt.wh", "deep": 0.42, "brow": ""})


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var none := {"behind": false, "gold": "", "solid": true, "roof": "pt.wh"}
	# the anteroom and the small audience
	var a := Shell.block(z, at(W, -36.4, -4.6, -5.4), G, 8.9, HOUSE, {}, {"skip": [2], "from": {1: 6.4}, "gold": "", "roof": "pt.wh", "doors": {"vizier.ante": {"head": "flat", "orders": [[0.17, -0.035, "cu.sl"]], "rev": "pt.wh", "sill": "cu.sl", "deep": 0.43}}})
	_front(z, k, a[2]["fr"])
	_corn(k, a, [2])
	# the porch between the court and the Ledger Hall, the study
	_corn(k, Shell.block(z, at(-4.6, -9.0, 9.0, -5.4), G, 6.7, HOUSE, {}, none.merged({"skip": [1, 2, 3], "from": {0: 6.4}})), [0])
	var s := Shell.block(z, at(9.0, -22.4, E, -5.4), G, 7.3, HOUSE, {1: [{"x": 1.1, "y": 0.80 + AT.y - G, "w": 6.6, "h": 3.36, "head": "flat", "orders": [[0.15, -0.035, "cu.sl"]], "rev": "pt.wh", "deep": 0.42, "fill": "ln.cr", "fill_d": 0.40, "sill": "cu.sl"}]},
		none.merged({"skip": [2], "from": {3: 6.4}}))
	_bottles(k, s[1]["fr"], float(s[1]["L"]) * 0.5 + 1.1)
	_corn(k, s)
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
	for list: Array in [h, t, c]:
		_corn(k, list)
	_court_walls(z, k)
	_roofs(z, k)
	_drawn_windows(k)
	_before(k)
	_garden(z, k)
	_alley(z, k)
	_birches(z, k)


static func _south(list: Array, mid: float) -> Array:      # (a wall that looks south runs from west to east)
	var out: Array = []
	for q: Array in list:
		out.append(pane(float(q[0]) - mid, q[1], q[2], q[3]))
	return out


# ------------------------------------------------------------------ the front
## the cornice under the coping of each wall of a block; not where another block stands against so much of it that nothing would be left
static func _corn(k: Cd, walls: Array, but := []) -> void:
	for j in walls.size():
		if j in but:
			continue
		var w: Dictionary = walls[j]
		var L: float = w["L"]
		var H: float = w["H"]
		if H < CORN + 0.3:
			continue
		k.push(w["fr"])
		k.piece_of("graff.co", Vector3(0, H - CORN, 0.012), Vector3(L, H - CORN, 0.012), Vector3(L, H, 0.012), Vector3(0, H, 0.012), Rect2(0.37 * j, 0.0, L / 2.46, 1.0))
		k.pop()


## what was scratched into it is 31 m long and 7.92 high and begins half a metre over its foot; the field left for the door lies round its 7.4th metre
static func _front(z: Node3D, k: Cd, fr: Transform3D) -> void:
	k.push(fr)
	var y0 := 0.50
	k.plate("graff", PackedVector2Array([v2(0, y0), v2(0, y0 + 7.92), v2(31, y0 + 7.92), v2(31, y0), v2(8.39, y0), v2(8.39, 3.60), v2(6.41, 3.60), v2(6.41, y0)]), 0.012, {"pic": true, "box": Rect2(0, y0, 31.0, 7.92)})
	# a bell-pull, a slot for paper, a lamp: all three of iron
	k.tube("iron", PackedVector3Array([Vector3(8.72, 2.35, 0.02), Vector3(8.72, 2.35, 0.10), Vector3(8.72, 1.75, 0.10)]), 0.008, 6)
	k.lathe_at("iron", v2(8.72, 0.10), PackedVector2Array([v2(0.0, 1.66), v2(0.022, 1.665), v2(0.030, 1.70), v2(0.018, 1.75), v2(0.0, 1.76)]), 12)
	k.bx("iron", 6.02, 1.55, 0.0, 6.36, 1.66, 0.035, 0.004)
	k.bx("void", 6.06, 1.59, 0.034, 6.32, 1.615, 0.037, 0.0)
	k.tube("iron", PackedVector3Array([Vector3(7.4, 3.92, 0.0), Vector3(7.4, 4.04, 0.30), Vector3(7.4, 3.98, 0.58)]), 0.012, 7)
	k.put(Parts.glass_lamp(k, 0.30, 0.75, "g.oil", "iron"), Transform3D(Basis.IDENTITY, Vector3(7.4, 3.98, 0.58)))
	var p := k.xf * Vector3(7.4, 3.30, 0.75)
	k.pop()
	z.omni(p, Color(1.0, 0.80, 0.54), 2.6, 13.0, {"role": "eve", "by": 0.0, "nogi": true, "shadow": true})
	# where it is right: a stud of brass in the last arch of the Long Passage, as far from the wall as the reckoning says
	k.lathe_at("brass", v2(61.5, 165.6), PackedVector2Array([v2(0.052, 4.500), v2(0.050, 4.506), v2(0.030, 4.511), v2(0.0, 4.513)]), 24)
	z.thing({"id": "viz.front", "p": Vector3(97.6, 1.9, 163.4), "kind": "look", "reach": 3.4})
	z.thing({"id": "viz.front.stud", "p": Vector3(61.5, 4.7, 165.6), "kind": "look", "reach": 1.8})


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
		_corn(k, [Shell.wall(z, a, b, (a + b) * 0.5 + n * 5.0, G, 6.4, HOUSE, [], {"ends": [true, true], "solid": true, "t": 1.3})])
		if j == 0:      # (its east end)
			_corn(k, [Shell.wall(z, p[1], p[2], p[1] + v2(5, 0), G, 6.4, HOUSE, [], {"solid": false})])
	k.push(Transform3D(Basis.IDENTITY, Vector3(AT.x, 0, AT.z)))
	k.bx("cu.sl", -4.58, 6.40, -36.56, 10.56, 6.54, -34.90, 0.012)
	k.bx("cu.sl", 8.90, 6.40, -34.92, 10.56, 6.541, -22.38, 0.012)
	k.pop()


# ------------------------------------------------------------------ the roofs
static func _roofs(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(AT.x, 0, AT.z)))
	Shell.hipped(k, "rf.sl", Vector3((W + E) * 0.5, 11.0, 2.5), (E - W) * 0.5 + 0.85, 8.75, 4.3, {"gold": "rf.pb", "under": "pt.wh", "fin": 1.3})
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
		k.bx("cu.sl", float(q[0]) - 0.40, float(q[3]) - 0.02, float(q[1]) - 0.40, float(q[0]) + 0.40, float(q[3]) + 0.10, float(q[1]) + 0.40, 0.01)
		k.lathe_at("iron", v2(q[0], q[1]), PackedVector2Array([v2(0.13, float(q[3]) + 0.10), v2(0.13, float(q[3]) + 0.55), v2(0.20, float(q[3]) + 0.60), v2(0.0, float(q[3]) + 0.78)]), 12)
		k.sol_box(float(q[0]) - 0.4, q[2], float(q[1]) - 0.4, float(q[0]) + 0.4, float(q[3]) + 0.1, float(q[1]) + 0.4)
	# on the clerks' roof: what they wear, drying, black at one end and white at the other; a table, and somebody's kite-line
	for r in 3:
		var w := 14.6 + 4.6 * r
		for x: float in [9.4, 18.8]:
			k.tube(INK, PackedVector3Array([Vector3(x, 5.8, w), Vector3(x, 8.05, w)]), 0.03, 7, true)
		k.tube("rope", PackedVector3Array([Vector3(9.4, 8.0, w), Vector3(12.5, 7.86, w), Vector3(15.7, 7.86, w), Vector3(18.8, 8.0, w)]), 0.007, 5)
		for i in 8:
			var black := i + r * 2 < 5
			k.put(Craft.robe(k, "wo.bk" if black else "mu.cm", "mu.cm" if black else "wo.gy", 1.42 if black else 1.05), Transform3D(Basis(Vector3.UP, 0.14 * sin(i * 2.2 + r)), Vector3(10.2 + 1.08 * i, 7.93 - 0.05 * sin(PI * (i + 0.5) / 8.0), w)))
	k.bx("plank", 11.4, 6.52, 28.2, 13.2, 6.56, 29.0, 0.006)
	for x: float in [11.6, 13.0]:
		k.bx(INK, x - 0.03, 5.8, 28.3, x + 0.03, 6.52, 28.9, 0.0)
	for q: Array in [[11.8, 27.8, PI], [12.8, 29.4, 0.0], [10.9, 28.6, -1.4]]:
		k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 5.8, q[1])))
	k.pop()


# ------------------------------------------------------------------ the windows that were not paid for
## one of them, x its middle, y its sill's under side, s times as large as life (1.9 x 2.5)
static func _none(k: Cd, x: float, y: float, s: float) -> void:
	var l := PackedVector2Array()
	for q: Array in [[0.92, 0.12], [0.92, 0.25], [0.79, 0.25], [0.74, 2.08], [0.77, 2.08], [0.77, 2.17], [0.835, 2.17], [0.835, 2.26], [0.90, 2.26], [0.90, 2.35]]:
		l.append(v2(q[0], q[1]))
	for j in range(l.size() - 1, -1, -1):
		l.append(v2(-l[j].x, l[j].y))
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, 1.0)), Vector3(x, y - 0.12 * s, 0.0)))
	k.plate("graff.wi", l, 0.014, {"pic": true, "box": Rect2(-0.95, 0.0, 1.90, 2.50)})
	k.pop()


static func _drawn_windows(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	k.push(Cd.wall_frame(v2(W, -5.4), v2(W, 22.4), v2(-60, 0), 0.0))      # (its x runs south from -5.4)
	for i in 6:
		_none(k, 1.9 + 2.4 * i, 5.55, 0.92)
	for i in 4:
		if i != 2:
			_none(k, 2.6 + 3.4 * i, 1.0, 1.10)
	for i in 3:
		_none(k, 18.3 + 3.4 * i, 1.1, 1.0)
	k.pop()
	k.push(Cd.wall_frame(v2(E, -5.4), v2(E, 10.4), v2(60, 0), 0.0))      # (north from 10.4)
	for i in 5:
		_none(k, 2.9 + 2.5 * i, 5.55, 0.92)
	for i in 3:
		_none(k, 2.9 + 5.0 * i, 0.9, 1.10)
	k.pop()
	k.push(Cd.wall_frame(v2(9.0, -22.4), v2(E, -22.4), v2(0, -90), 0.0))
	for i in 3:
		_none(k, 2.5 + 3.2 * i, 1.2, 1.0)
	k.pop()
	k.push(Cd.wall_frame(v2(W, -36.4), v2(10.4, -36.4), v2(0, -90), 0.0))      # (west from 10.4: the court's wall, then the anteroom's)
	for i in 4:
		_none(k, 17.2 + 3.4 * i, 1.2, 1.1)
	k.pop()
	k.pop()


## a tub of slate on either side of the door, filled and raked, a stake in each with a slip of paper. What was to grow in them is with the Treasury
static func _before(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT + Vector3(0, -0.06, 0)))
	for w: float in [-31.9, -26.1]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(-20.35, 0, w)))
		k.taper("cu.sl", Cd.rect2(-0.40, -0.40, 0.40, 0.40), 0.0, Cd.rect2(-0.48, -0.48, 0.48, 0.48), 0.78, {"bot": false, "top": false})
		k.band("cu.sl", Cd.rect2(-0.48, -0.48, 0.48, 0.48), Cd.rect2(-0.41, -0.41, 0.41, 0.41), 0.78)
		k.flat("soil", Cd.rect2(-0.42, -0.42, 0.42, 0.42), 0.73, true)
		k.put(_stake(k), Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.2 * signf(w + 29.0)), Vector3(0.04, 0.73, 0.03)))
		k.sol_box(-0.48, 0.0, -0.48, 0.48, 0.78, 0.48)
		k.pop()
	k.flat("plait", Cd.rect2(-20.6, -29.8, -19.6, -28.2), 0.078, true)
	k.pop()


# ------------------------------------------------------------------ the garden: it has been approved, but for the plants
## It lies between Smoke Lane's back wall and the house, level, four steps lower than the walk on the hill
const PLOT := Rect2(100.3, 149.93, 42.9, 8.42)
const LOW := 0.33


static func _g(x: float, z: float) -> float:      # the ground as it is drawn: flat between corners two metres apart
	var i := floorf(x * 0.5) * 2.0
	var j := floorf(z * 0.5) * 2.0
	var u := (x - i) * 0.5
	var v := (z - j) * 0.5
	return lerpf(lerpf(Ground.inner(i, j).x, Ground.inner(i + 2.0, j).x, u), lerpf(Ground.inner(i, j + 2.0).x, Ground.inner(i + 2.0, j + 2.0).x, u), v) - 0.07


## THE PLOT'S OWN AXES: u east, v south
static func _plot() -> Transform3D:
	return Transform3D(Basis.IDENTITY, Vector3(PLOT.position.x, LOW, PLOT.position.y))


## Everything in it has been approved but for the plants, eleven winters ago: six beds edged in slate, each with its figure, a stake for every plant and on every stake a slip
## that says which; frames for clipping the yews in; the basin, with its jet, and the jet with a plug in it. There is a gardener. He rakes
static func _garden(z: Node3D, k: Cd) -> void:
	var fr := _plot()
	k.push(fr)
	const MID := Vector2(20.2, 4.21)      # the basin's
	var W2 := PLOT.size
	var ring_ := Cd.ring(32, 3.1, MID)
	var beds: Array = []
	for i in 6:
		var u: float = [1.6, 7.7, 13.8, 21.4, 27.5, 33.6][i]
		var b := Cd.rect2(u, MID.y - 2.6, u + 5.2, MID.y + 2.6)
		if i in [2, 3]:      # (the two about the basin make room for it)
			b = Geometry2D.clip_polygons(b, ring_)[0]
		beds.append([b, v2(u + 2.6, MID.y), i])
	for p: PackedVector2Array in Rooms.cut(Cd.rect2(0, 0, W2.x, W2.y), beds.map(func(q: Array) -> PackedVector2Array: return q[0])):
		k.flat("rake.v", p, 0.075, true)
	k.sol_floor(Cd.rect2(0, 0, W2.x + 0.4, W2.y + 0.25), 0.075, 0.5)
	k.xf = k.xf * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO)      # (u, -v, up)
	var up2 := func(p: PackedVector2Array) -> PackedVector2Array:
		var l := PackedVector2Array()
		for q in p:
			l.append(v2(q.x, -q.y))
		return l
	k.mould("cu.sl", _sun_wise(up2.call(Cd.rect2(0, 0, W2.x, W2.y))), Cd.prof_flat(0.0, 0.18, 0.085, 0.004), true)
	for q: Array in beds:
		var b: PackedVector2Array = _sun_wise(up2.call(q[0]))
		var c: Vector2 = q[1]
		c.y = -c.y
		k.plate("rake.d", b, 0.055)
		k.mould("cu.sl", b, Cd.prof_flat(-0.10, 0.10, 0.115, 0.006), true)
		var lines := _figure(q[2])
		for n in lines.size():
			var l: PackedVector2Array = Cd.moved(lines[n], c)
			if int(q[2]) in [2, 3]:
				var kept := Geometry2D.intersect_polygons(l, b)
				if kept.is_empty():
					continue
				l = _sun_wise(kept[0])
			k.mould("cu.sl", l, Cd.prof_flat(-0.035, 0.07, 0.085 + 0.004 * n, 0.004), true)
	k.pop()
	k.push(fr)
	for q: Array in beds:      # a stake for each plant
		var c: Vector2 = q[1]
		for i in 13:
			var a := i * 2.39996
			var r := 0.62 * sqrt(float(i)) * 1.02
			var p := c + v2(cos(a), sin(a)) * r
			if p.distance_to(MID) > 3.5:
				k.put(_stake(k), Transform3D(Basis(Vector3.UP, sin(i * 7.0 + c.x) * 0.5), Vector3(p.x, 0.05, p.y)))
	k.pop()
	for q: Array in [[4.2, MID.y, 1.0], [36.2, MID.y, 1.0], [10.3, MID.y, 0.72], [30.1, MID.y, 0.72]]:
		var s: float = q[2]
		var p := fr * Vector3(float(q[0]) + 0.31, 0.05, float(q[1]) + 0.27)
		k.put(_frame(k), Transform3D(Basis(Vector3.UP, float(q[0])).scaled(Vector3.ONE * s), p))
		k.sol_cyl(p, 0.5 * s, 2.6 * s)
	# the basin: dry. The jet has been let in and stopped up again, and the plug has the Treasury's seal on it
	var c := fr * Vector3(MID.x, 0.05, MID.y)
	k.push(Transform3D(Basis.IDENTITY, c))
	k.lathe("cu.sl", PackedVector2Array([v2(1.52, -0.10), v2(1.52, 0.30), v2(1.56, 0.32), v2(1.56, 0.38), v2(1.22, 0.38), v2(1.22, 0.32), v2(1.26, 0.30), v2(1.26, 0.06), v2(0.30, 0.03)]), 48)
	k.lathe("bron", PackedVector2Array([v2(0.30, 0.02), v2(0.24, 0.10), v2(0.10, 0.16), v2(0.060, 0.30), v2(0.055, 0.62), v2(0.085, 0.68), v2(0.060, 0.74), v2(0.034, 0.78), v2(0.030, 0.92), v2(0.0, 0.92)]), 24)
	k.lathe("plank", PackedVector2Array([v2(0.022, 0.90), v2(0.030, 1.00), v2(0.0, 1.005)]), 10)
	k.tube("rope", PackedVector3Array([Vector3(0.036, 0.91, 0), Vector3(0.05, 0.84, 0.01), Vector3(0.045, 0.76, 0.015)]), 0.004, 5)
	k.ball("lq.ox", Vector3(0.050, 0.75, 0.016), 0.017, 10, 0.6)
	k.pop()
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		k.push(Transform3D(Basis(Vector3.UP, -a), c + Vector3(cos(a), 0, sin(a)) * 1.40))
		k.sol_box(-0.18, -0.2, -0.62, 0.17, 0.38, 0.62)
		k.pop()
	# at the end of the walk the summer house: its frame
	var h := fr * Vector3(41.0, 0.075, MID.y)
	k.put(_house(k), Transform3D(Basis.IDENTITY, h))
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		k.sol_cyl(h + Vector3(cos(a), 0, sin(a)) * 1.15, 0.05, 2.3)
	k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, -PI * 0.5), h + Vector3(0.45, 0, -0.55)))
	k.put(_rake(k), Transform3D(Basis(Vector3(0, 0, 1), -0.17) * Basis(Vector3.UP, PI * 0.5), h + Vector3(0.62, 0.0, 0.80)))
	# one plant did not wait, and is in the way. It has been given a stake
	var g: RefCounted = z.grow()
	var w := fr * Vector3(29.4, 0.075, 7.55)
	g.put("dande", w, 0.6, 0.9)
	k.put(_stake(k), Transform3D(Basis(Vector3.UP, 0.4), w + Vector3(0.17, -0.02, -0.12)))
	var m: ShaderMaterial = z.mats.mat("rake.v")
	m.set_shader_parameter("at", PackedVector3Array([Vector3(c.x, c.z, 1.56), Vector3(w.x, w.z, 0.10), Vector3(h.x + 0.45, h.z - 0.55, 0.26)]))
	m.set_shader_parameter("n", 3)
	z.thing({"id": "viz.garden.plan", "p": fr * Vector3(10.3, 0.4, 2.6), "kind": "look", "reach": 4.0})
	z.thing({"id": "viz.garden.stakes", "p": fr * Vector3(15.6, 0.5, 5.6), "kind": "read", "reach": 3.0})
	z.thing({"id": "viz.garden.frames", "p": fr * Vector3(4.5, 1.3, MID.y + 0.3), "kind": "look", "reach": 3.4})
	z.thing({"id": "viz.garden.jet", "p": c + Vector3(0, 0.9, 0), "kind": "look", "reach": 2.6})
	z.thing({"id": "viz.garden.house", "p": h + Vector3(0.45, 0.5, -0.55), "kind": "sit", "reach": 2.0})
	z.thing({"id": "viz.garden.weed", "p": w + Vector3(0, 0.25, 0), "kind": "look", "reach": 2.2})
	_gate(z, k)


## its gate, at the house's corner: one leaf of it hangs, the other has been put down against the wall, till it is mended
static func _gate(z: Node3D, k: Cd) -> void:
	const X := 98.95
	const M := 154.0
	const TOP := 1.0
	var op := {"w": 1.7, "h": 2.2, "head": "round", "n": 9, "orders": [[0.17, 0.05, "cu.sl"]], "rev": "cu.sl", "sill": "cu.sl"}
	Garden.arch(k, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X, TOP, M)), 1.35, 3.25, 0.6, op, {"foot": "cu.sl", "key": "pt.wh", "frieze": "pt.wh", "cap": "cu.sl"})
	for q: Array in [[149.86, M - 1.33], [M + 1.33, 158.62]]:
		Garden.wall(z, v2(X, q[0]), v2(X, q[1]), TOP - 0.85, 3.35, "pt.wh", {"t": 0.5, "cap": "cu.sl", "foot": "cu.sl"})
	k.flat("cu.sl", Cd.rect2(98.2, M - 0.86, 99.3, M + 0.86), TOP + 0.004, true)
	k.sol_box(98.0, 0.2, M - 1.0, 99.3, TOP, M + 1.0)
	for i in 2:      # (up to it from the hill's walk, which dips here: two steps)
		k.bx("cu.sl", 98.06 - 0.40 * (i + 1), -0.2, M - 1.0, 98.07 - 0.40 * i, TOP - 0.15 * (i + 1), M + 1.0, 0.012, "b")
	k.sol_hull(PackedVector3Array([Vector3(98.2, TOP, M - 1.0), Vector3(98.2, TOP, M + 1.0), Vector3(96.6, 0.50, M - 1.0), Vector3(96.6, 0.50, M + 1.0),
		Vector3(98.2, 0.0, M - 1.0), Vector3(98.2, 0.0, M + 1.0), Vector3(96.6, 0.0, M - 1.0), Vector3(96.6, 0.0, M + 1.0)]))
	for i in 4:      # and four steps
		var x := 99.3 + 0.27 * i
		var y := TOP - 0.149 * (i + 1)
		if i < 3:
			k.bx("cu.sl", x - 0.02, y - 0.17, M - 1.0, x + 0.29, y, M + 1.0, 0.008, "b")
	k.sol_hull(PackedVector3Array([Vector3(99.3, TOP, M - 1.0), Vector3(99.3, TOP, M + 1.0), Vector3(100.4, LOW + 0.075, M - 1.0), Vector3(100.4, LOW + 0.075, M + 1.0),
		Vector3(99.3, 0.1, M - 1.0), Vector3(99.3, 0.1, M + 1.0), Vector3(100.4, 0.1, M - 1.0), Vector3(100.4, 0.1, M + 1.0)]))
	for s: float in [-1.0, 1.0]:
		k.bx("cu.sl", 99.2, 0.1, M + s * 1.11 - 0.11, 100.32, TOP + 0.02, M + s * 1.11 + 0.11, 0.01, "b")
		k.sol_box(99.2, 0.1, M + s * 1.11 - 0.11, 100.32, TOP + 0.02, M + s * 1.11 + 0.11)
	var leaf := _leaf(k)
	var hung := Transform3D(Basis(Vector3.UP, 0.12), Vector3(99.20, TOP + 0.03, M - 0.79))      # (it stands open against the garden)
	k.put(leaf, hung)
	k.push(hung)
	k.sol_box(0.0, 0.0, -0.03, 0.80, 2.0, 0.03)
	k.pop()
	var put := Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, 0.17), Vector3(98.26, TOP + 0.0, M + 2.75))
	k.put(leaf, put)
	k.push(put)
	k.sol_box(0.0, 0.0, -0.04, 0.80, 2.0, 0.04)
	k.sheet("pp.cm", [PackedVector3Array([Vector3(0.36, 1.12, -0.022), Vector3(0.48, 1.12, -0.030)]), PackedVector3Array([Vector3(0.36, 1.22, -0.022), Vector3(0.48, 1.22, -0.022)])], false, 1.0, true)
	k.pop()
	z.thing({"id": "viz.garden.gate", "p": put * Vector3(0.4, 1.2, 0.0), "kind": "look", "reach": 2.4})


## a leaf of it: flat iron, seven bars, a row of rings; hung at x 0
static func _leaf(k: Cd) -> String:
	if k.has_part("vg_leaf"):
		return "vg_leaf"
	var p := k.piece("vg_leaf", 70.0)
	for x: float in [0.0, 0.76]:
		p.bx("iron", x, 0.0, -0.012, x + 0.04, 2.0, 0.012, 0.003)
	for y: float in [0.10, 1.02, 1.60, 1.80]:
		p.bx("iron", 0.0, y, -0.010, 0.80, y + 0.035, 0.010, 0.003)
	for i in 6:
		var x := 0.114 * (i + 1)
		p.tube("iron", PackedVector3Array([Vector3(x, 0.03, 0), Vector3(x, 1.61, 0)]), 0.0075, 6)
		var ring := PackedVector3Array()
		for j in 13:
			ring.append(Vector3(x + cos(TAU * j / 12.0) * 0.050, 1.717 + sin(TAU * j / 12.0) * 0.075, 0))
		p.tube("iron", ring, 0.005, 5)
	for y: float in [0.22, 1.72]:
		p.tube("iron", PackedVector3Array([Vector3(-0.02, y - 0.05, 0), Vector3(-0.02, y + 0.05, 0)]), 0.018, 8, true)
	p.bx("bron", 0.735, 1.08, -0.03, 0.80, 1.16, 0.03, 0.006)
	return "vg_leaf"


## an outline going round the way Cd.outline does (clockwise as seen from in front), whichever way it came
static func _sun_wise(p: PackedVector2Array) -> PackedVector2Array:
	var q := p.duplicate()
	if Cd.area2(q) > 0.0:
		q.reverse()
	return q


## the figures of the beds, 4.2 m across, each a list of lines that close
static func _figure(j: int) -> Array:
	var mid := func(kind: String, w: float, turn := 0.0) -> PackedVector2Array:
		var l := PackedVector2Array()
		for p in Cd.outline(kind, w, w, 8):
			l.append((p - v2(0, w * 0.5)).rotated(turn))
		return _sun_wise(l)
	match j:
		0:
			return [mid.call("flat", 2.9), mid.call("flat", 2.9, PI * 0.25), mid.call("oct", 1.3)]
		1:
			return [mid.call("circle", 4.2), mid.call("circle", 2.6), mid.call("circle", 1.0)]
		2:
			return [mid.call("chak", 4.2), mid.call("flat", 1.3)]
		3:
			return [mid.call("foil", 4.2), mid.call("circle", 1.4)]
		4:
			return [mid.call("star", 4.2), mid.call("star", 2.1, PI / 8.0)]
	var out: Array = []
	for i in 4:
		var l := PackedVector2Array()
		for p in Cd.outline("almond", 1.25, 1.95, 8):
			l.append((p + v2(0, 0.12)).rotated(PI * 0.5 * i + PI * 0.25))
		out.append(_sun_wise(l))
	return out


## a stake, as high as a knee, a slip of paper tied to it
static func _stake(k: Cd) -> String:
	if k.has_part("vg_stake"):
		return "vg_stake"
	var p := k.piece("vg_stake", 34.0)
	p.bx("plank", -0.009, -0.06, -0.006, 0.009, 0.40, 0.006, 0.002)
	p.sheet("pp.cm", [PackedVector3Array([Vector3(-0.030, 0.245, 0.0105), Vector3(0.030, 0.243, 0.016)]), PackedVector3Array([Vector3(-0.030, 0.300, 0.012), Vector3(0.030, 0.300, 0.012)]), PackedVector3Array([Vector3(-0.030, 0.355, 0.0085), Vector3(0.030, 0.355, 0.0085)])], false, 1.0, true)
	p.tube("rope", PackedVector3Array([Vector3(-0.011, 0.345, 0.009), Vector3(0.0, 0.346, 0.0115), Vector3(0.011, 0.345, 0.009), Vector3(0.0, 0.344, -0.0085), Vector3(-0.011, 0.345, 0.009)]), 0.0018, 4)
	return "vg_stake"


## the frame a yew is clipped in: a cone of rods and hoops, as tall as two men less a head
static func _frame(k: Cd) -> String:
	if k.has_part("vg_frame"):
		return "vg_frame"
	var p := k.piece("vg_frame", 120.0)
	var r := func(y: float) -> float: return 0.60 * pow(maxf(0.0, 1.0 - y / 2.95), 0.86) + 0.012
	for j in 8:
		var a := TAU * j / 8.0
		var l := PackedVector3Array()
		for i in 11:
			var y := 2.95 * i / 10.0
			l.append(Vector3(cos(a) * r.call(y), y - (0.12 if i == 0 else 0.0), sin(a) * r.call(y)))
		p.tube("iron", l, 0.0065, 5)
	for i in 7:
		var y := 0.10 + 0.40 * i
		_loop(p, Vector3(0, y, 0), Vector3(r.call(y), 0, 0), Vector3(0, 0, r.call(y)), 0.0055)
	p.lathe("iron", PackedVector2Array([v2(0.0, 2.90), v2(0.022, 2.93), v2(0.012, 2.99), v2(0.0, 3.09)]), 8)
	return "vg_frame"


## the summer house: six posts, arches between them, the ribs of a dome. All of it is of iron as thick as a finger
static func _house(k: Cd) -> String:
	if k.has_part("vg_house"):
		return "vg_house"
	var p := k.piece("vg_house", 160.0)
	const R := 1.15
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		var b := TAU * (i + 1.5) / 6.0
		var A := Vector3(cos(a) * R, 0, sin(a) * R)
		var B := Vector3(cos(b) * R, 0, sin(b) * R)
		p.tube("iron", PackedVector3Array([A + Vector3(0, -0.15, 0), A + Vector3(0, 2.30, 0)]), 0.016, 7)
		p.lathe_at("iron", v2(A.x, A.z), PackedVector2Array([v2(0.045, 0.0), v2(0.045, 0.02), v2(0.022, 0.05), v2(0.016, 0.08)]), 10)
		var arch := PackedVector3Array()
		for q in Cd.outline("persian", R, 0.62, 8):
			arch.append((A + B) * 0.5 + (B - A).normalized() * q.x + Vector3(0, 1.66 + q.y, 0))
		p.tube("iron", arch, 0.009, 5)
		p.tube("iron", PackedVector3Array([A + Vector3(0, 2.30, 0), B + Vector3(0, 2.30, 0)]), 0.013, 6)
		var l := PackedVector3Array()
		for j in 13:
			var t := j / 12.0
			var r := R * (1.0 - t * t * 0.62 - 0.38 * pow(t, 5.0))
			l.append(Vector3(cos(a) * r, 2.30 + 1.25 * sin(t * PI * 0.5) + 0.28 * t * t * t, sin(a) * r))
		p.tube("iron", l, 0.011, 6)
	for q: Array in [[0.42, 0.012], [0.74, 0.010]]:
		var t: float = q[0]
		var r := R * (1.0 - t * t * 0.62 - 0.38 * pow(t, 5.0))
		_loop(p, Vector3(0, 2.30 + 1.25 * sin(t * PI * 0.5) + 0.28 * t * t * t, 0), Vector3(r, 0, 0), Vector3(0, 0, r), q[1])
	p.lathe("iron", PackedVector2Array([v2(0.0, 3.78), v2(0.030, 3.82), v2(0.045, 3.88), v2(0.018, 3.95), v2(0.0, 4.16)]), 10)
	return "vg_house"


## a rake as wide as the walk is
static func _rake(k: Cd) -> String:
	if k.has_part("vg_rake"):
		return "vg_rake"
	var p := k.piece("vg_rake", 40.0)
	p.tube("willow", PackedVector3Array([Vector3(0, 0.03, 0), Vector3(0.006, 1.0, 0), Vector3(0, 1.95, 0)]), 0.015, 7, true)
	p.bx("plank", -0.52, 0.0, -0.022, 0.52, 0.055, 0.022, 0.006)
	for j in 14:
		p.bx("plank", -0.495 + 0.0762 * j - 0.008, 0.018, 0.02, -0.495 + 0.0762 * j + 0.008, 0.036, 0.115, 0.003)
	return "vg_rake"


static func _loop(p: Cd, c: Vector3, u: Vector3, v: Vector3, r: float) -> void:
	var l := PackedVector3Array()
	var n := 14 if u.length() < 0.35 else 26
	for i in n + 1:
		var a := TAU * i / n
		l.append(c + u * cos(a) + v * sin(a))
	p.tube("iron", l, r, 5)


# ------------------------------------------------------------------ the corner between the court and the study
## eleven birches: they are white, with black on it, and cost nothing. Their bark comes off in sheets, and hangs on a nail, for sums
static func _birches(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	const X0 := 128.4
	const Z1 := 172.6
	Ground.sheet(k, Vector3.ZERO, "grav", X0 + 0.02, 161.4, 137.6, Z1 - 0.02, 0.035)
	var y := func(x: float, w: float) -> float: return Ground.inner(x, w).x - 0.07
	for q: Array in [[129.7, 163.0, 0.92], [131.9, 162.4, 1.05], [134.4, 163.5, 0.98], [130.6, 165.6, 1.08], [133.3, 165.9, 0.86], [135.7, 166.4, 1.02], [129.5, 168.3, 1.0], [132.2, 168.6, 1.1], [134.8, 169.2, 0.94], [130.7, 170.9, 0.9],
			[133.6, 171.3, 1.04]]:
		g.put("birch", Vector3(q[0], float(y.call(q[0], q[1])) - 0.04, q[1]), INF, q[2])
		for j in 9:      # what stands round a birch's foot
			var a := rng.randf() * TAU
			var d := rng.randf_range(0.22, 0.75)
			var p := v2(float(q[0]) + cos(a) * d, float(q[1]) + sin(a) * d)
			if p.x > X0 + 0.3 and p.y < Z1 - 0.3:
				var low := rng.randi() % 3 > 0
				g.put("mondo" if low else "fern.d", Vector3(p.x, float(y.call(p.x, p.y)) + 0.03, p.y), INF, rng.randf_range(0.7, 1.1) if low else rng.randf_range(0.45, 0.7))
	for q: Array in [[136.5, 163.4, 1.10, 0], [136.0, 164.3, 0.62, 1], [131.3, 169.7, 0.95, 2]]:
		k.push(Transform3D(Basis(Vector3.UP, float(q[2]) * 7.0).scaled(Vector3.ONE * float(q[2])), Vector3(q[0], float(y.call(q[0], q[1])) - 0.06, q[1])))
		k.put(Garden.boulder(k, q[3], "river.d"), Transform3D.IDENTITY)
		k.pop()
		k.sol_cyl(Vector3(q[0], 0.0, q[1]), float(q[2]) * 0.52, 0.93 + float(q[2]) * 0.34)
	Garden.leaves(z, Vector3(132.6, 5.6, 167.0), Vector3(3.6, 1.6, 4.6), 4.65, {"n": 14, "s": 0.034, "col": Color("b8b048"), "col2": Color("d8c860"), "fall": 0.38, "far": 45.0})
	# the sheets on their nail
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(X0, 0.0, 162.6)))
	k.tube("iron", PackedVector3Array([Vector3(0, 2.44, -0.05), Vector3(0, 2.45, 0.05), Vector3(0, 2.475, 0.062)]), 0.004, 6, true)
	for j in 9:
		k.push(Transform3D(Basis(Vector3.BACK, 0.05 * sin(j * 2.3)), Vector3(0, 2.45, 0.008 + 0.0042 * j)))
		var w := 0.085 + 0.006 * sin(j * 1.7)
		var h := 0.235 + 0.012 * sin(j * 3.1)
		k.piece_of("bill", Vector3(-w, -h, 0.010 + 0.004 * (j % 3)), Vector3(w, -h + 0.006, 0.012), Vector3(w, 0.02, 0.0), Vector3(-w, 0.02, 0.0), Rect2(0, 0, 1, 1))
		k.pop()
	k.pop()
	z.thing({"id": "viz.birch.sheets", "p": Vector3(X0 + 0.1, 2.32, 162.6), "kind": "look", "reach": 2.4})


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
	# where the carter comes in, on Firaiḍē after dark
	var e := _g(141.0, 231.5)
	for q: Array in [[138.3, 139.55], [142.25, 143.7]]:
		Garden.wall(z, v2(q[0], 231.5), v2(q[1], 231.5), e, 2.9, "pt.gy", {"t": 0.5, "cap": "cu.sl", "foot": "cu.sl"})
	for s: float in [-1.0, 1.0]:
		k.bx("oak.d", minf(140.9 + s * 0.01, 140.9 + s * 1.36), e + 0.03, 231.44, maxf(140.9 + s * 0.01, 140.9 + s * 1.36), e + 2.7, 231.51, 0.006)
		for up: float in [0.45, 1.40, 2.30]:
			k.bx("iron", minf(140.9 + s * 0.35, 140.9 + s * 1.36), e + up, 231.425, maxf(140.9 + s * 0.35, 140.9 + s * 1.36), e + up + 0.055, 231.445, 0.004)
	k.bx("beam.k", 139.95, e + 1.18, 231.33, 141.85, e + 1.30, 231.43, 0.01)
	k.sol_box(139.4, e - 0.2, 231.25, 142.4, e + 2.9, 231.75)
	z.thing({"id": "viz.alley.red", "p": Vector3(138.75, y + 0.8, 183.4), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ from afar, while the rooms are put away
static func stand_in(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	var sun := v2(Vizier.WING.x - Vizier.TO.x / Vizier.TO.y * Vizier.WING.y, Vizier.NORTH.x - Vizier.TO.z / Vizier.TO.y * Vizier.NORTH.y)
	k.flat("two.s", Cd.rect2(-4.6, -35.0, 9.0, -9.0), -0.01, true)
	k.flat("two.f", Cd.rect2(sun.x, sun.y, 9.0, -9.0), 0.0, true)
	for q: Array in [[v2(-4.6, -35.0), v2(9.0, -35.0)], [v2(9.0, -35.0), v2(9.0, -9.0)], [v2(9.0, -9.0), v2(-4.6, -9.0)], [v2(-4.6, -9.0), v2(-4.6, -35.0)]]:
		var L := k.on_wall(q[0], q[1], v2(2.2, -22.0), 0.0)
		k.skin("two.o", 0.0, L, 0.0, 5.4)
		k.pop()
	k.flat("wa.black", Cd.rect2(Vizier.TREE.x - 2.3, Vizier.TREE.y - 2.3, Vizier.TREE.x + 2.3, Vizier.TREE.y + 2.3), 0.24, true)
	Vizier.tree(k, 700)
	k.pop()
