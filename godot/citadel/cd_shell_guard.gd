extends RefCounted
## THE GUARD from without (2026-12-24). Each of its houses shows its trade as its front, as on the street, only here the trade has gone to everybody's head: the
## barrack is a water lily that has opened round its own door; the armoury a lacquered case as long as a barge, its lid up, six stones as big as wells along the crown
## of it; the stable a plain white barn whose vents are capped with the shells of those who used to live there; and the way in from the forest goes through the mouth of a
## guard in a turban, who looks at whoever comes with both eyes, and on the yard's side has shut them (*weave a circle round him thrice, and close your eyes*). Out of the
## citadel's west wall leads the hay gate, cut to the outline of a cart with as much on it as it will hold.
## Behind the stable, where the sun never comes, the mushroom beds, watered by the stalls' own runnel; and north of the case the bamboos that the pikes grow on.
## Axes: the guard's own (cd_z_guard.gd), set down at AT; what Shell draws is given in the citadel's (`at`, `up`).
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Fuel := preload("res://citadel/cd_yard_fuel.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Walls := preload("res://citadel/cd_z_walls.gd")
const Guard := preload("res://citadel/cd_z_guard.gd")
const Arms := preload("res://citadel/cd_guard_arms.gd")

const AT := Vector3(-181.0, 1.4, 206.0)
const G := -0.7                                      # the houses' feet
const YARD := -0.1
const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const WARM := Color(1.0, 0.78, 0.50)
const RED := "lq.#8c1a22"
const DEEP := "lq.#5e1118"
# the case: its walls' outsides
const W0 := -4.5
const E1 := 18.4
const N0 := -31.2
const S1 := -14.65
const RIM := 5.365
const LOCK := 8.9


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func at(l: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Array in l:
		out.append(v2(float(q[0]) + AT.x, float(q[1]) + AT.z))
	return out


static func box(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return at([[x0, z0], [x1, z0], [x1, z1], [x0, z1]])


static func up(y: float) -> float:
	return y + AT.y


## a window that stands open: its pane is there for whoever looks from without, when the rooms are not drawn
static func _open(op: Dictionary) -> Dictionary:
	op.erase("fill")
	return op


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	_barrack(z, k)
	_stable(z, k)
	_hay_gate(z, k)
	k.push(Transform3D(Basis.IDENTITY, AT))
	_case(k)
	_lid(k)
	_keeper(z, k)
	_between(z, k)
	k.pop()
	_ground(z, k)
	_melons(z, k)
	_bamboos(z, k)


# ------------------------------------------------------------------ the barrack
static func _barrack(z: Node3D, k: Cd) -> void:
	var st := {"lean": 0.03, "foot": [["cu.bk", 0.45, 0.05]], "body": "pt.wh", "frieze": {"key": "pt.#c94f78", "h": 0.62, "disc": 2.1, "line": "cu.bk", "end": "pt.wh"}, "cap": "cu.bk", "crest": ""}
	var P := at([[-18.9, -30.9], [-4.5, -30.9], [-4.5, -14.62], [-3.6, -14.62], [-3.6, -5.0], [-18.9, -5.0]])
	var west: Array = []
	for w: float in [-10.6, -18.0, -25.4]:
		west.append(_open(Shell.window(w + 17.95, 3.35 - G, 1.0, 1.1, {"brow": "pk", "deep": 0.26, "fill_d": 0.10})))
	var door := {"x": 0.19, "y": YARD - G, "w": 1.6, "h": 2.7, "head": "persian", "n": 12, "orders": [[0.10, -0.06, "gilt"], [0.12, 0.04, "lq.#f6e3e1"], [0.10, 0.04, "lq.#ee9fb4"]], "rev": "pt.wh", "deep": 0.72, "door": true, "shut": false, "sill": "cu.sl"}
	var a := Shell.block(z, P, up(G), up(6.2), st, {5: west, 3: [door]}, {"behind": false, "gold": "", "bare": true, "from": {1: up(5.2)}})
	# its front is a pond stood on edge, and what is opening on it is the door
	k.push(a[3]["fr"])
	_lotus(k, float(a[3]["L"]) * 0.5 + 0.19, -G, a[3]["L"])
	k.pop()
	k.push(Transform3D(Basis.IDENTITY, AT))
	# the roof, and the two holes in it: over the day watch a bud of rose glass, which is lit when they are up; over those who must sleep by day a leaf
	var holes: Array = [Cd.ring(36, 1.80, Guard.DAYS), Cd.ring(36, 1.80, Guard.NIGHTS)]
	var deck := PackedVector2Array([v2(-18.4, -30.4), v2(-5.0, -30.4), v2(-5.0, -14.4), v2(-4.1, -14.4), v2(-4.1, -5.5), v2(-18.4, -5.5)])
	for q: PackedVector2Array in Rooms.cut(deck, holes):
		k.flat("ramm", q, 5.60, true)
	for c: Vector2 in [Guard.DAYS, Guard.NIGHTS]:
		k.lathe_at("cal", c, PackedVector2Array([v2(1.98, 5.58), v2(1.98, 6.02), v2(2.08, 6.06), v2(2.08, 6.16), v2(1.60, 6.18)]), 48)
		k.lathe_at("gilt", c, PackedVector2Array([v2(1.74, 6.17), v2(1.80, 6.21), v2(1.76, 6.27), v2(1.66, 6.28)]), 48)
	_bud(k, Vector3(Guard.DAYS.x, 6.20, Guard.DAYS.y))
	_shade_leaf(k, Vector3(Guard.NIGHTS.x, 6.20, Guard.NIGHTS.y))
	k.pop()
	z.omni(AT + Vector3(Guard.DAYS.x, 7.4, Guard.DAYS.y), Color(1.0, 0.62, 0.66), 1.6, 9.0, EVE)
	Roofs.life(z, Rect2(AT.x - 18.4, AT.z - 30.4, 13.2, 24.8), up(5.60), 24, {"keep": [Rect2(AT.x - 14.6, AT.z - 15.2, 6.2, 6.2), Rect2(AT.x - 14.9, AT.z - 27.2, 6.8, 6.8)], "fill": 0.55, "kinds": ["line", "line", "bed", "dry"], "hatch": false})
	z.thing({"id": "guard.front.lotus", "p": AT + Vector3(-3.5, 2.6, -10.0), "kind": "look", "reach": 7.0})


## a lily seen from in front, its middle at (s, y) on a wall L long: three rings of petals, white at the root; pads and rings on the water behind it
static func _lotus(k: Cd, s: float, y: float, L: float) -> void:
	var foot := 0.46
	var H := 5.52
	var op := {"s": s, "y": YARD - G, "w": 1.6 + 0.64, "h": 2.7 + 0.32, "head": "persian", "n": 12, "orders": [], "shut": false}
	k.skin("ta.#1e5a5c", 0.10, L - 0.10, foot, H, [Cd.hole(op)], 0.012)
	for q: Array in [[0.9, 4.75, 0.62, 0], [1.5, 1.30, 0.50, 1], [0.95, 2.9, 0.36, 2], [L - 1.0, 4.95, 0.48, 1], [L - 0.95, 3.4, 0.62, 2], [L - 1.6, 1.15, 0.42, 0]]:      # the pads
		if float(q[0]) + float(q[2]) > L - 0.1:
			continue
		var l := PackedVector2Array([v2(0.05, 0.0)])
		for i in 25:
			var a := 0.24 + (TAU - 0.48) * i / 24.0
			l.append(v2(cos(a), sin(a)) * float(q[2]))
		k.push(Transform3D(Basis(Vector3.BACK, float(q[3]) * 2.1 + 0.5), Vector3(q[0], q[1], 0.0)))
		k.plate(["ta.#2f7a4b", "ta.#4c8f4a", "ta.#26694a"][q[3]], l, 0.030)
		for i in 7:
			var a := 0.6 + (TAU - 1.2) * i / 6.0
			k.tube("ta.#9cc58a", PackedVector3Array([Vector3(cos(a) * 0.06, sin(a) * 0.06, 0.034), Vector3(cos(a) * float(q[2]) * 0.9, sin(a) * float(q[2]) * 0.9, 0.034)]), 0.010, 4)
		k.pop()
	var c := v2(s, y + 1.15)
	for j in 4:      # and the rings that spread from it
		var r := 4.55 + 0.55 * j
		var line := PackedVector3Array()
		for i in 81:
			var a := lerpf(-0.05, PI + 0.05, i / 80.0)
			var p := c + v2(cos(a), sin(a)) * r
			if p.x < 0.2 or p.x > L - 0.2 or p.y > H - 0.06 or p.y < foot + 0.1:
				if line.size() > 2:
					k.tube("ta.#8fc8bf", line, 0.016, 4)
				line = PackedVector3Array()
				continue
			line.append(Vector3(p.x, p.y, 0.016))
		if line.size() > 2:
			k.tube("ta.#8fc8bf", line, 0.016, 4)
	for ring in 3:      # (their roots follow the door's own outline)
		var n: int = [9, 10, 9][ring]
		var span: float = [1.50, 1.56, 1.36][ring]
		var rx: float = [1.85, 1.50, 1.16][ring]
		var ry: float = [2.40, 2.12, 1.84][ring]
		var part := _petal(k, ring)
		for i in n:
			var a := lerpf(-span, span, i / float(n - 1))
			k.put(part, Transform3D(Basis(Vector3.BACK, -a).scaled_local(Vector3.ONE * lerpf(1.0, 0.82, cos(a))), Vector3(c.x + sin(a) * rx, c.y + cos(a) * ry, 0.02 + 0.055 * ring)))


## one petal, its root at the origin, going up; ring 0 the hindmost and longest
static func _petal(k: Cd, ring: int) -> String:
	var nm := "front_petal_%d" % ring
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	var l: float = [2.15, 1.72, 1.24][ring]
	var w: float = [0.62, 0.55, 0.43][ring]
	var coat: Array = [["#d9527f", "#cf3f77"], ["#f2b3c4", "#e27a9c"], ["#fbf1ee", "#f4c9d4"]][ring]
	var at := func(t: float, v: float) -> Vector3:
		var wd := w * pow(sin(clampf(0.10 + 0.90 * t, 0.0, 1.0) * PI), 0.62)
		return Vector3(v * wd, l * t, 0.05 + 0.16 * (1.0 - v * v) * sin(PI * minf(1.0, t * 1.05)) + (0.10 + 0.05 * ring) * t * t)
	for half in 2:
		var rows: Array = []
		for j in 7:
			var row := PackedVector3Array()
			for i in 9:
				row.append(at.call(lerpf(0.0, 0.58, j / 6.0) if half == 0 else lerpf(0.58, 1.0, j / 6.0), lerpf(-1.0, 1.0, i / 8.0)))
			rows.append(row)
		p.sheet("lq." + str(coat[half]), rows, false, 1.0, true)
	for s: float in [-1.0, 1.0]:
		var edge := PackedVector3Array()
		for j in 13:
			edge.append(at.call(j / 12.0, s))
		p.tube("gilt", edge, 0.016, 5)
	return nm


## the lantern over the day watch: eight petals still shut, eight that have begun; the stove's pipe is its pistil
static func _bud(k: Cd, c: Vector3) -> void:
	k.push(Transform3D(Basis.IDENTITY, c))
	for ring in 2:
		for i in 8:
			var a := TAU * (i + 0.5 * ring) / 8.0
			var at := func(t: float, v: float) -> Vector3:
				var r := 1.62 + 0.62 * sin(PI * minf(1.0, t * 0.92)) - 1.40 * pow(t, 2.2) if ring == 0 else 1.70 + 0.95 * t + 0.25 * t * t
				var h := 3.25 * t if ring == 0 else 1.75 * sin(t * 1.35)
				var wd := (0.86 if ring == 0 else 0.72) * pow(sin(clampf(0.16 + 0.84 * t, 0.0, 1.0) * PI), 0.60)
				var d := Vector3(cos(a), 0, sin(a))
				return d * (r - 0.20 * v * v) + Vector3(-sin(a), 0, cos(a)) * v * wd + Vector3(0, h, 0)
			var rows: Array = []
			for j in 11:
				var row := PackedVector3Array()
				for q in 7:
					row.append(at.call(j / 10.0, lerpf(-1.0, 1.0, q / 6.0)))
				rows.append(row)
			k.sheet("ln.pk" if ring == 0 else "ln.ro", rows, false, 1.0, true)
			var mid := PackedVector3Array()
			var ea := PackedVector3Array()
			var eb := PackedVector3Array()
			for j in 11:
				mid.append(at.call(j / 10.0, 0.0))
				ea.append(at.call(j / 10.0, -1.0))
				eb.append(at.call(j / 10.0, 1.0))
			k.tube("gilt", mid, 0.018, 5)
			k.tube("gilt", ea, 0.022, 5)
			k.tube("gilt", eb, 0.022, 5)
	k.lathe("copp", PackedVector2Array([v2(0.095, 0.0), v2(0.095, 3.9), v2(0.24, 4.0), v2(0.25, 4.06), v2(0.05, 4.34), v2(0.0, 4.36)]), 18)
	k.pop()


## and over the night watch: a leaf on six stalks, that lets in no more than what comes round its edge
static func _shade_leaf(k: Cd, c: Vector3) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.75), c))
	k.lathe("ln.gr", PackedVector2Array([v2(1.64, 0.04), v2(1.64, 0.62)]), 48)
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		k.tube("brass", PackedVector3Array([Vector3(cos(a) * 1.70, 0.0, sin(a) * 1.70), Vector3(cos(a) * 1.85, 0.75, sin(a) * 1.85)]), 0.035, 7)
	var R := 3.05
	for side in 2:
		var rows: Array = []
		for j in 8:
			var q: float = [0.06, 0.25, 0.45, 0.65, 0.85, 0.96, 1.0, 1.0][j] * R
			var h: float = [0.92, 0.80, 0.76, 0.75, 0.76, 0.80, 0.90, 1.08][j] - 0.03 * side
			var row := PackedVector3Array()
			for i in 73:
				var a := lerpf(0.11, TAU - 0.11, i / 72.0)
				row.append(Vector3(cos(a) * q, h - 0.05 * absf(sin(a * 9.0)) * sin(PI * minf(1.0, q / R)), sin(a) * q))
			rows.append(row)
		k.sheet("ta.#2c7a45" if side == 0 else "ta.#7a3550", rows, false, 1.0 if side == 0 else -1.0)
	for i in 18:
		var a := TAU * (i + 0.5) / 18.0
		k.tube("ta.#8fc27a", PackedVector3Array([Vector3(cos(a) * 0.2, 0.85, sin(a) * 0.2), Vector3(cos(a) * 1.4, 0.72, sin(a) * 1.4), Vector3(cos(a) * 2.9, 0.77, sin(a) * 2.9)]), [0.030, 0.022, 0.010], 5)
	k.pop()


# ------------------------------------------------------------------ the armoury: a case
static func _case(k: Cd) -> void:
	# its front, with the keyhole for a door
	var op := {"s": LOCK, "w": 2.0, "h": 3.16, "head": "key", "n": 9, "orders": [[0.12, -0.17, "gilt", "gilt"]], "rev": "brass", "deep": 0.70, "sill": "brass"}
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, S1)))
	k.skin(RED, W0, E1, 0.0, RIM, [Cd.hole(op)])
	k.opening(op)
	for q: Array in [[-3.35, -1.15, "cr"], [-0.90, 1.30, "go"], [1.55, 3.75, "tq"], [4.00, 6.20, "vi"], [11.55, 13.75, "gr"], [14.00, 16.20, "bl"]]:
		_panel(k, q[0], q[1], q[2])
	_scutcheon(k, op)
	k.pop()
	# its end, with a handle by which nobody has ever lifted it
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(E1, 0, 0)))
	k.skin(RED, -S1, -N0, 0.0, RIM)
	_panel(k, 17.0, 19.2, "cr")
	_panel(k, 26.6, 28.8, "tq")
	var loop := PackedVector3Array()
	for i in 21:
		var a := PI + PI * i / 20.0
		loop.append(Vector3(22.92 + cos(a) * 2.35, 3.9 + sin(a) * 1.55, 0.30 + 0.10 * sin(PI * i / 20.0)))
	k.tube("brass", loop, 0.13, 12, true)
	for s: float in [-1.0, 1.0]:
		k.lathe_z("gbeat", Vector3(22.92 + s * 2.35, 3.95, 0.0), 0.78, 0.06, 40)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(22.92 + s * 2.35, 3.95, 0.05)))
		k.lathe("brass", PackedVector2Array([v2(0.42, 0.0), v2(0.38, 0.10), v2(0.22, 0.16), v2(0.17, 0.34), v2(0.24, 0.42), v2(0.0, 0.50)]), 24)
		k.pop()
	k.pop()
	k.quad(DEEP, Vector3(E1, 0, N0), Vector3(W0, 0, N0), Vector3(W0, RIM, N0), Vector3(E1, RIM, N0), Vector3.FORWARD)
	k.quad(DEEP, Vector3(W0, 0, N0), Vector3(W0, 0, S1), Vector3(W0, RIM, S1), Vector3(W0, RIM, N0), Vector3.LEFT)
	# mouldings of brass at the foot and the rim, corners of brass, a foot of slate
	var foot := PackedVector2Array([v2(0.0, 0.0), v2(0.11, 0.0), v2(0.12, 0.10), v2(0.055, 0.20), v2(0.05, 0.31), v2(0.0, 0.35)])
	k.sweep("brass", PackedVector2Array([v2(W0, S1), v2(LOCK - 1.95, S1)]), foot, 0.0, {"caps": true})
	k.sweep("brass", PackedVector2Array([v2(LOCK + 1.95, S1), v2(E1, S1), v2(E1, N0), v2(W0, N0)]), foot, 0.0, {"caps": true})
	k.sweep("brass", PackedVector2Array([v2(W0, S1), v2(E1, S1), v2(E1, N0), v2(W0, N0)]), PackedVector2Array([v2(0.0, -0.42), v2(0.05, -0.40), v2(0.06, -0.26), v2(0.13, -0.16), v2(0.14, 0.0), v2(0.0, 0.0)]), RIM, {"caps": true})
	k.band("brass", Cd.rect2(W0, N0, E1, S1), Cd.rect2(Arms.X0 - 0.09, Arms.Z0 - 0.09, Arms.X1 + 0.09, Arms.Z1 + 0.09), RIM, true)
	k.bx("cu.bk", W0, G, N0 - 0.14, E1 + 0.14, 0.0, S1 + 0.14, 0.02, "b")
	for q: Array in [[Transform3D(Basis.IDENTITY, Vector3(E1, 0, S1)), -1.0], [Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(E1, 0, S1)), 1.0], [Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(E1, 0, N0)), -1.0]]:
		k.push(q[0])
		var s: float = q[1]
		for low in 2:
			var l := PackedVector2Array()
			var y0 := 0.36 if low == 0 else RIM - 0.44
			var d := 1.0 if low == 0 else -1.0
			for e: Array in [[0.0, 0.0], [1.55, 0.0], [1.55, 0.36], [1.12, 0.36], [1.12, 0.74], [0.74, 0.74], [0.74, 1.12], [0.36, 1.12], [0.36, 1.55], [0.0, 1.55]]:
				l.append(v2(s * float(e[0]), y0 + d * float(e[1])))
			Parts.raised(k, "gbeat", l, 0.0, 0.04)
			for e: Array in [[0.18, 0.18], [1.36, 0.18], [0.18, 1.36], [0.92, 0.55], [0.55, 0.92], [0.55, 0.55]]:
				k.put(_stud(k), Transform3D(Basis.IDENTITY, Vector3(s * float(e[0]), y0 + d * float(e[1]), 0.04)))
		k.pop()
	# (its hinges are inside; a case of this size has a second set outside, in case)
	for j in 5:
		var x := lerpf(W0 + 2.2, E1 - 2.2, j / 4.0)
		k.bx("brass", x - 0.45, 3.4, N0 - 0.05, x + 0.45, RIM - 0.4, N0 + 0.02, 0.01)
		k.tube("brass", PackedVector3Array([Vector3(x - 0.55, RIM + 0.06, N0 - 0.12), Vector3(x + 0.55, RIM + 0.06, N0 - 0.12)]), 0.13, 12, true)
	for q: Array in [[W0, S1 - 0.66, LOCK - 1.0, S1], [LOCK + 1.0, S1 - 0.66, E1, S1], [E1 - 0.7, N0, E1, S1], [W0, N0, E1, N0 + 0.7], [W0, N0, W0 + 0.5, S1]]:
		k.sol_box(q[0], G, q[1], q[2], 5.3, q[3])
	k.sol_box(LOCK - 1.0, 3.0, S1 - 0.66, LOCK + 1.0, 5.3, S1)


static func _stud(k: Cd) -> String:
	if k.has_part("case_stud"):
		return "case_stud"
	var p := k.piece("case_stud", 60.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("gilt", PackedVector2Array([v2(0.062, 0.0), v2(0.058, 0.02), v2(0.034, 0.045), v2(0.0, 0.052)]), 12)
	p.pop()
	return "case_stud"


## a panel of the case between x0 and x1: black lacquer in a brass frame, an almond of mother-of-pearl on it, and in the almond a stone
static func _panel(k: Cd, x0: float, x1: float, hue: String) -> void:
	var y0 := 0.78
	var y1 := 4.52
	var l := PackedVector2Array([v2(x0, y0), v2(x0, y1), v2(x1, y1), v2(x1, y0)])
	k.plate("lq.bk", l, 0.010)
	k.mould("brass", l, Cd.prof_flat(0.0, 0.10, 0.075, 0.018), true)
	var inn := PackedVector2Array([v2(x0 + 0.16, y0 + 0.16), v2(x0 + 0.16, y1 - 0.16), v2(x1 - 0.16, y1 - 0.16), v2(x1 - 0.16, y0 + 0.16)])
	k.mould("gilt", inn, Cd.prof_flat(0.0, 0.022, 0.020, 0.006), true)
	var m := v2((x0 + x1) * 0.5, (y0 + y1) * 0.5)
	for q: Array in [[0.80, 1.42, "pearl", 0.026], [0.60, 1.10, "lq.bk", 0.034], [0.50, 0.94, "pearl", 0.042]]:
		var a := PackedVector2Array()
		for i in 40:
			var t := TAU * i / 40.0
			a.append(m + v2(signf(cos(t)) * pow(absf(cos(t)), 1.25) * float(q[0]), sin(t) * float(q[1])))
		k.plate(q[2], a, q[3])
	for i in 12:      # leaves of pearl round it
		var t := TAU * (i + 0.5) / 12.0
		k.push(Transform3D(Basis(Vector3.BACK, t - PI * 0.5), Vector3(m.x + cos(t) * 0.93, m.y + sin(t) * 1.56, 0.020)))
		k.plate("pearl", PackedVector2Array([v2(0.0, -0.13), v2(0.050, -0.02), v2(0.0, 0.15), v2(-0.050, -0.02)]), 0.004)
		k.pop()
	for q: Array in [[x0 + 0.40, y0 + 0.40], [x1 - 0.40, y0 + 0.40], [x0 + 0.40, y1 - 0.40], [x1 - 0.40, y1 - 0.40]]:
		k.lathe_z("pearl", Vector3(q[0], q[1], 0.010), 0.125, 0.012, 20)
		k.lathe_z("gz." + hue, Vector3(q[0], q[1], 0.020), 0.060, 0.030, 14)
	_stone(k, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(m.x, m.y, 0.040)), 0.34, "gz." + hue)


## a stone cut smooth and round, in a gilt collet with eight claws: its foot at the origin, going up
static func _stone(k: Cd, fr: Transform3D, r: float, key: String) -> void:
	k.push(fr)
	k.lathe("gilt", PackedVector2Array([v2(r * 1.24, 0.0), v2(r * 1.27, r * 0.10), v2(r * 1.15, r * 0.24), v2(r * 0.98, r * 0.27)]), 40)
	var prof := PackedVector2Array()
	for i in 11:
		var a := PI * 0.5 * i / 10.0
		prof.append(v2(cos(a) * r, r * 0.18 + sin(a) * r * 0.72))
	k.lathe(key, prof, 40)
	for i in 8:
		var a := TAU * i / 8.0
		var d := Vector3(cos(a), 0, sin(a))
		k.tube("gilt", PackedVector3Array([d * r * 1.16 + Vector3(0, r * 0.16, 0), d * r * 1.03 + Vector3(0, r * 0.42, 0), d * r * 0.88 + Vector3(0, r * 0.60, 0)]), [r * 0.075, r * 0.060, r * 0.030], 6, true)
	k.pop()


## the scutcheon: two scrolls of beaten gold round the keyhole
static func _scutcheon(k: Cd, op: Dictionary) -> void:
	var knots: Array = [[1.36, 0.0], [1.70, 0.30], [1.46, 0.72], [1.80, 1.10], [2.18, 1.62], [2.34, 2.28], [2.24, 2.92], [1.92, 3.40], [1.50, 3.62], [1.62, 3.98], [1.34, 4.30], [0.92, 4.18], [0.56, 4.34], [0.30, 4.66], [0.0, 4.90]]
	var curve := Curve2D.new()
	for j in knots.size():
		var p := v2(knots[j][0], knots[j][1])
		var a := v2(knots[maxi(0, j - 1)][0], knots[maxi(0, j - 1)][1])
		var b := v2(knots[mini(knots.size() - 1, j + 1)][0], knots[mini(knots.size() - 1, j + 1)][1])
		var t := (b - a) * 0.17
		curve.add_point(p, -t, t)
	var out := curve.tessellate_even_length(4, 0.09)
	var hole := Cd.moved(Cd.hole(op), v2(-LOCK, 0.0))
	for s: float in [-1.0, 1.0]:
		var l := PackedVector2Array()
		for p in out:
			l.append(v2(LOCK + s * maxf(0.0, p.x), p.y))
		var inn: Array = []      # the hole's own side, from its crown down to its foot
		for p in hole:
			if p.x * s > 0.02:
				inn.append(v2(LOCK + p.x, p.y))
		inn.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y > b.y)
		var crown := -1e9
		for p in hole:
			crown = maxf(crown, p.y)
		l.append(v2(LOCK, crown))
		for p: Vector2 in inn:
			l.append(p)
		Parts.raised(k, "gbeat", l, 0.0, 0.075, "brass")
		var rim := PackedVector3Array()
		for p in out:
			rim.append(Vector3(LOCK + s * maxf(0.0, p.x), p.y, 0.080))
		k.tube("gilt", rim, 0.040, 7)
		for q: Array in [[1.62, 2.35, 0.52, 1.0], [1.38, 1.02, 0.30, -1.0], [1.02, 3.86, 0.30, 1.0]]:      # scrolls chased into it
			var sc := PackedVector3Array()
			for i in 45:
				var t := i / 44.0
				var a := float(q[3]) * (t * TAU * 1.9 + 0.6)
				sc.append(Vector3(LOCK + s * (float(q[0]) + cos(a) * float(q[2]) * (1.0 - 0.88 * t)), float(q[1]) + sin(a) * float(q[2]) * (1.0 - 0.88 * t), 0.082))
			k.tube("brass", sc, 0.022, 6)
			k.put(_stud(k), Transform3D(Basis.from_scale(Vector3(1.4, 1.4, 1.4)), Vector3(LOCK + s * float(q[0]), q[1], 0.076)))
	for q: Array in [[0.0, 4.42], [-2.0, 2.95], [2.0, 2.95], [-1.95, 1.72], [1.95, 1.72], [-1.45, 0.24], [1.45, 0.24]]:
		k.put(_stud(k), Transform3D(Basis.from_scale(Vector3(1.8, 1.8, 1.8)), Vector3(LOCK + float(q[0]), q[1], 0.076)))


## the lid from without. Everything in it is drawn level, and the frame is what slopes
static func _lid(k: Cd) -> void:
	var za := N0 - 0.16
	var zb := S1 + 0.36
	var xa := W0 - 0.03
	var xb := E1 + 0.14
	var bow := func(t: float) -> float: return 0.86 + 1.30 * pow(maxf(0.0, 1.0 - pow(2.0 * t - 1.0, 2.0)), 0.72)
	k.push(Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3(0, Arms.RISE, 1)), Vector3(0, Arms.rim(0.0), 0)))
	var line := func(x: float, g: float) -> PackedVector3Array:
		var l := PackedVector3Array()
		for i in 33:
			var t := 0.5 - 0.5 * cos(PI * i / 32.0)
			l.append(Vector3(x, float(bow.call(t)) + g, lerpf(za, zb, t)))
		return l
	k.rule(RED, line.call(xa, 0.0), line.call(xb, 0.0), 1.0)
	k.quad(RED, Vector3(xa, 0, zb), Vector3(xb, 0, zb), Vector3(xb, 0.86, zb), Vector3(xa, 0.86, zb), Vector3.BACK)
	k.quad(DEEP, Vector3(xb, 0, za), Vector3(xa, 0, za), Vector3(xa, 0.86, za), Vector3(xb, 0.86, za), Vector3.FORWARD)
	for s: float in [-1.0, 1.0]:
		var x := xa if s < 0.0 else xb
		var hi: PackedVector3Array = line.call(x, 0.0)
		var lo := PackedVector3Array()
		for p in hi:
			lo.append(Vector3(x, 0.0, p.z))
		k.rule(RED, lo, hi, -s)
		k.tube("brass", hi, 0.075, 8)
		k.tube("brass", PackedVector3Array([Vector3(x, 0.03, za), Vector3(x, 0.03, zb)]), 0.075, 8)
		var gem := Vector3(x, 0.98, lerpf(za, zb, 0.5))
		k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), gem))
		k.lathe_z("gbeat", Vector3.ZERO, 0.92, 0.05, 48)
		_stone(k, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.04)), 0.52, "gz.sf")
		k.pop()
	k.band(DEEP, Cd.rect2(xa, za, xb, zb), Cd.rect2(Arms.X0 - 0.06, Arms.Z0 - 0.06, Arms.X1 + 0.06, Arms.Z1 + 0.06), 0.0, false)
	for y: float in [0.03, 0.84]:
		k.tube("brass", PackedVector3Array([Vector3(xa, y, zb), Vector3(xb, y, zb)]), 0.075, 8)
	# what is written on it: His flashing eyes, his floating hair! And all should cry, Beware! Beware!
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, zb)))
	k.frieze("ink.w", ["flashing", "beware"], W0 + 1.0, E1 - W0 - 1.2, 0.19, 0.46, 0.012)
	k.pop()
	# straps, and between them the stones. From the hills they are taken for six small domes
	for j in 6:
		var x := LOCK + 4.1 * (j - 3)
		var big := 1.20 if j == 3 else 0.95
		_stone(k, Transform3D(Basis.IDENTITY, Vector3(x, float(bow.call(0.5)) - 0.05, lerpf(za, zb, 0.5))), big, ["gz.vi", "gz.cr", "gz.gr", "opal", "gz.bl", "gz.go"][j])
		k.lathe_at("gbeat", v2(x, lerpf(za, zb, 0.5)), PackedVector2Array([v2(big * 1.45, 1.98), v2(big * 1.45, 2.20), v2(big * 1.2, 2.21)]), 8)
		if j > 0:
			var m := x - 2.05
			k.rule("gbeat", line.call(m - 0.26, 0.045), line.call(m + 0.26, 0.045), 1.0)
			for e: float in [-0.26, 0.26]:
				k.tube("brass", line.call(m + e, 0.03), 0.050, 6)
			for i in 9:
				var t := lerpf(0.06, 0.94, i / 8.0)
				k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(m, float(bow.call(t)) + 0.045, lerpf(za, zb, t))))
				k.put(_stud(k), Transform3D(Basis.from_scale(Vector3(1.6, 1.6, 1.6)), Vector3.ZERO))
				k.pop()
	# the hasp, hanging where it was let go
	k.tube("brass", PackedVector3Array([Vector3(LOCK - 0.75, 0.30, zb + 0.16), Vector3(LOCK + 0.75, 0.30, zb + 0.16)]), 0.13, 12, true)
	for s: float in [-1.0, 1.0]:
		var l := PackedVector2Array([v2(LOCK, 0.28), v2(LOCK + s * 0.62, 0.28), v2(LOCK + s * 0.56, -1.05)])
		for i in 9:
			var a := PI * 0.5 * i / 8.0
			l.append(v2(LOCK + s * cos(a) * 0.56, -1.12 - sin(a) * 0.56))
		l.append(v2(LOCK, -1.42))      # (the slot)
		l.append(v2(LOCK + s * 0.13, -1.38))
		l.append(v2(LOCK + s * 0.13, -0.72))
		l.append(v2(LOCK, -0.68))
		if s < 0.0:
			l.reverse()
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, zb)))
		Parts.raised(k, "gbeat", l, 0.10, 0.19, "brass")
		k.plate("brass", l, 0.10, {"back": true})
		k.pop()
	k.pop()
	var pts := PackedVector3Array()
	for x: float in [xa, xb]:
		for q: Array in [[za, 0.0], [za, 0.86], [lerpf(za, zb, 0.5), 2.16], [zb, 0.86], [zb, 0.0]]:
			pts.append(Vector3(x, Arms.rim(q[0]) + float(q[1]), q[0]))
	k.sol_hull(pts)


# ------------------------------------------------------------------ the stable
static func _stable(z: Node3D, k: Cd) -> void:
	var st := {"lean": 0.04, "foot": [["poly", 1.3, 0.09]], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 0.8, "disc": 2.6}, "cap": "cu.bk", "crest": ""}
	var mid := -2.0
	var north: Array = [
		{"x": mid - 8.9, "y": YARD - G, "w": 4.0, "h": 5.1, "head": "round", "n": 14, "orders": [[0.10, -0.07, "gilt"], [0.42, 0.06, "cu.sl"], [0.10, 0.05, "lq.cr"]], "rev": "pt.wh", "deep": 0.74, "door": true, "shut": false, "sill": "cu.sl"},
		{"x": mid + 12.9, "y": -G, "w": 3.2, "h": 4.15, "head": "hay", "orders": [[0.17, -0.05, "maho"]], "rev": "plank", "deep": 0.74, "door": true, "shut": false, "sill": "cu.sl"}]
	for i: int in [1, 3, 4, 5, 7]:
		north.append(_open(Shell.window(mid - _bay(i), 5.15 - G, 1.7, 1.5, {"brow": ["", "sf", "", "tq", "pk", "vi", "", "go"][i]})))
	var south: Array = []
	for i in range(1, 8):
		south.append(_open(Shell.window(_bay(i) - mid, 5.15 - G, 1.7, 1.5, {"brow": ["", "cr", "sf", "go", "gr", "tq", "bl", "vi"][i]})))
	var spout := {"x": 8.75 - 12.95, "y": -0.22 - G, "w": 0.62, "h": 0.50, "head": "round", "n": 8, "orders": [[0.14, -0.05, "cu.gy"]], "rev": "cu.bk", "deep": 0.5, "fill": "obs", "fill_d": 0.45, "shut": true, "sill": "cu.gy"}
	var a := Shell.block(z, box(-21.9, -1.4, 17.9, 18.9), up(G), up(9.4), st, {0: north, 1: [spout], 2: south}, {"behind": false})
	# over the arch, what lives here
	k.push(a[0]["fr"])
	k.push(Transform3D(Basis.IDENTITY, Vector3(float(a[0]["L"]) * 0.5 + mid - 8.9, 6.05 - G, 0.0)))
	_sign(k)
	k.pop()
	k.pop()
	# the vents, each under the shell of somebody who worked here for thirty years
	k.push(Transform3D(Basis.IDENTITY, AT))
	for i in range(1, 8):
		var x := _bay(i)
		k.bx("pt.wh", x - 0.62, 8.7, 8.38, x + 0.62, 9.30, 9.62, 0.02, "b")
		k.bx("obs", x - 0.48, 9.28, 8.52, x + 0.48, 9.32, 9.48, 0.0, "b")
		for s: float in [-1.0, 1.0]:
			for e: float in [-1.0, 1.0]:
				k.bx("cu.gy", x + s * 0.95 - 0.13, 8.7, 9.0 + e * 0.62 - 0.13, x + s * 0.95 + 0.13, 9.62, 9.0 + e * 0.62 + 0.13, 0.02, "b")
		k.put(Fuel.shell(k, 3.1, 0), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.06 * sin(i * 2.3)).scaled(Vector3(1.0, 0.94 + 0.05 * sin(i * 1.7), 1.0)), Vector3(x, 9.60, 9.0)))
	k.pop()
	Roofs.life(z, Rect2(AT.x - 21.0, AT.z - 0.4, 38.0, 18.4), up(8.8), 77, {"keep": [Rect2(AT.x - 21.0, AT.z + 6.8, 38.0, 4.4)], "fill": 0.42, "kinds": ["dry", "dry", "pots", "birds", "line", "bed"]})
	# its tracks: the paving was laid on a Manḍē and somebody did not know that yet
	k.push(Transform3D(Basis.IDENTITY, AT))
	var way := Garden.snake([v2(9.3, -1.8), v2(9.9, -3.1), v2(12.4, -4.4), v2(14.6, -6.6), v2(17.6, -7.2), v2(20.6, -8.2)], 0.30)
	for i in range(1, way.size() - 1, 2):
		var d := (way[i + 1] - way[i - 1]).normalized()
		var s := 1.0 if i % 4 == 1 else -1.0
		k.put(_print(k), Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)), Vector3(way[i].x + d.y * s * 0.17, YARD + 0.0075, way[i].y - d.x * s * 0.17)))
	k.pop()
	z.thing({"id": "guard.stable.sign", "p": AT + Vector3(8.9, 6.6, -1.4), "kind": "look", "reach": 9.0})
	z.thing({"id": "guard.stable.prints", "p": AT + Vector3(12.4, 0.0, -4.4), "kind": "look", "reach": 4.0})


static func _bay(i: int) -> float:
	return -21.0 + 5.4286 * (i - 0.5)


static func _print(k: Cd) -> String:
	if k.has_part("calf_print"):
		return "calf_print"
	var p := k.piece("calf_print", 30.0)
	p.flat("cu.gy", Cd.ring(12, 0.075, Vector2.ZERO), 0.0, true)
	for i in 3:
		var a := (i - 1) * 0.55
		p.flat("cu.gy", Cd.moved(Cd.ring(8, 0.032, Vector2.ZERO), v2(sin(a) * 0.115, cos(a) * 0.115)), 0.0, true)
	return "calf_print"


## THE Dome with four feet, a head and a tail, 3.4 m long, cut out of board and gilt
static func _sign(k: Cd) -> void:
	var dome := PackedVector2Array()
	for i in 25:
		var a := PI * i / 24.0
		dome.append(v2(-cos(a) * 1.10, 0.42 + pow(sin(a), 0.85) * 1.08))
	Parts.raised(k, "gilt", dome, 0.0, 0.10, "brass")
	for i in 6:      # the stripes
		var a0 := PI * (i * 2 + 0.5) / 12.0
		var a1 := PI * (i * 2 + 1.5) / 12.0
		var l := PackedVector2Array()
		for j in 9:
			var t := j / 8.0
			l.append(v2(-cos(a0) * 1.02 * cos(t * PI * 0.5 * 0.94), 0.46 + 0.98 * sin(t * PI * 0.5 * 0.94)))
		for j in range(8, -1, -1):
			var t := j / 8.0
			l.append(v2(-cos(a1) * 1.02 * cos(t * PI * 0.5 * 0.94), 0.46 + 0.98 * sin(t * PI * 0.5 * 0.94)))
		if absf(cos(a0) - cos(a1)) > 0.02:
			k.plate("pt.bk", l, 0.112)
	Parts.raised(k, "gilt", PackedVector2Array([v2(-1.22, 0.34), v2(1.22, 0.34), v2(1.22, 0.46), v2(-1.22, 0.46)]), 0.0, 0.13, "brass")
	for x: float in [-0.82, -0.42, 0.42, 0.82]:
		Parts.raised(k, "gilt", PackedVector2Array([v2(x - 0.17, 0.0), v2(x + 0.17, 0.0), v2(x + 0.14, 0.36), v2(x - 0.14, 0.36)]), 0.0, 0.08, "brass")
	var head := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		head.append(v2(1.48 + cos(a) * 0.36, 0.62 + sin(a) * 0.27))
	Parts.raised(k, "gilt", head, 0.0, 0.09, "brass")
	k.lathe_z("obs", Vector3(1.58, 0.70, 0.09), 0.045, 0.02, 12)
	Parts.raised(k, "gilt", PackedVector2Array([v2(-1.18, 0.40), v2(-1.18, 0.74), v2(-1.95, 0.30), v2(-1.98, 0.22)]), 0.0, 0.07, "brass")
	k.lathe_z("gilt", Vector3(0, 1.62, 0.0), 0.12, 0.10, 18)
	Parts.raised(k, "gilt", PackedVector2Array([v2(-0.05, 1.70), v2(0.05, 1.70), v2(0.0, 2.10)]), 0.0, 0.07, "brass")


# ------------------------------------------------------------------ the keeper of the gate
const KEEP := Vector2(23.55, -8.0)
const FACE := "pt.#f3e2cf"


static func _keeper(z: Node3D, k: Cd) -> void:
	var x0 := 21.10
	var x1 := 26.00
	var hw := 2.95
	var top := 7.7
	for out in 2:      # 0: toward the yard, his eyes shut; 1: toward whoever comes
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 if out == 1 else -PI * 0.5), Vector3(x1 if out == 1 else x0, 0, KEEP.y)))
		var op := {"s": 0.0, "y": -0.62, "w": 3.0, "h": 4.55, "head": "persian", "n": 14, "shut": false, "orders": [[0.20, -0.10, "lq.#b32a3c"], [0.10, 0.05, "lq.#7c1626"]], "rev": "ta.#7c1626", "deep": 2.46, "sill": ""}
		k.skin("poly", -hw, hw, -1.1, 0.50, [Cd.hole(op)], 0.05)
		k.skin(FACE, -hw, hw, 0.50, top, [Cd.hole(op)])
		k.opening(op)
		for s: float in [-1.0, 1.0]:      # cheeks that have been out in all weathers
			k.lathe_z("pt.#e7a596", Vector3(s * 2.15, 4.72, 0.0), 0.46, 0.012, 30)
			_eye(k, Vector3(s * 1.42, 6.12, 0.0), s, out == 1)
		_whiskers(k)
		k.push(Transform3D(Basis.from_scale(Vector3(0.52, 1.0, 0.52)), Vector3(0, 5.02, 0.0)))      # the nose
		k.lathe(FACE, PackedVector2Array([v2(0.0, -0.06), v2(0.45, -0.04), v2(0.72, 0.14), v2(0.62, 0.38), v2(0.40, 0.72), v2(0.30, 1.10), v2(0.20, 1.42), v2(0.0, 1.60)]), 24)
		k.pop()
		k.pop()
	for s: float in [-1.0, 1.0]:      # his sides, and an ear on each, with a ring in it
		k.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(KEEP.x, 0, KEEP.y + s * hw)))
		var w := (x1 - x0) * 0.5
		k.skin("poly", -w, w, -1.1, 0.50, [], 0.05)
		k.skin(FACE, -w, w, 0.50, top)
		var lobe := PackedVector3Array()
		for q: Array in [[0.06, 4.86], [-0.24, 4.80], [-0.40, 5.05], [-0.34, 5.50], [-0.52, 5.95], [-0.42, 6.50], [0.0, 6.76], [0.44, 6.60], [0.60, 6.15], [0.42, 5.78]]:
			lobe.append(Vector3(float(q[0]), q[1], 0.10))
		k.tube(FACE, Cd.bend(lobe, 0.25, 6), 0.15, 9, true)
		var inn := PackedVector3Array([Vector3(-0.10, 5.10, 0.05), Vector3(-0.04, 5.52, 0.10), Vector3(-0.22, 5.95, 0.08), Vector3(-0.08, 6.34, 0.08), Vector3(0.24, 6.30, 0.07)])
		k.tube("pt.#e7bda6", Cd.bend(inn, 0.2, 5), 0.09, 7, true)
		var ring := PackedVector3Array()
		for i in 25:
			ring.append(Vector3(-0.12 + sin(TAU * i / 24.0) * 0.34, 4.46 + cos(TAU * i / 24.0) * 0.34, 0.16))
		k.tube("gilt", ring, 0.055, 8)
		k.ball("gz.cr", Vector3(-0.12, 4.02, 0.16), 0.13, 14)
		k.pop()
	k.bx("cu.bk", x0 - 0.12, top - 0.03, KEEP.y - hw - 0.12, x1 + 0.12, top + 0.10, KEEP.y + hw + 0.12, 0.02)
	# the turban, twenty-four ells in the two colours of the drill
	var prof := PackedVector2Array([v2(2.05, -0.03), v2(2.9, 0.02), v2(3.55, 0.36), v2(3.85, 0.92), v2(3.72, 1.55), v2(3.25, 2.10), v2(2.60, 2.50), v2(1.85, 2.78), v2(1.0, 2.94), v2(0.0, 3.0)])
	Shell._wound(k, ["gz.pk", "gz.nv", "gz.pk", "gz.wh"], Vector3(KEEP.x, top, KEEP.y), prof, 16, 1.9, 0.20, "gilt", 0.045)
	k.put(Parts.finial(k, 1.5, "gilt"), Transform3D(Basis.IDENTITY, Vector3(KEEP.x, top + 2.92, KEEP.y)))
	for s: float in [-1.0, 1.0]:      # a jewel before it, before and behind, and a feather out of the jewel
		k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(KEEP.x + s * 3.55, top + 1.35, KEEP.y)))
		_stone(k, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.12)), 0.42, "gz.gr")
		for q in 2:
			var f := PackedVector2Array()
			for i in 17:
				var t := i / 16.0
				f.append(v2(0.34 * pow(sin(PI * pow(t, 0.8)), 0.8) + 0.42 * t * t, 0.4 + 2.5 * t))
			for i in range(15, 0, -1):
				var t := i / 16.0
				f.append(v2(-0.34 * pow(sin(PI * pow(t, 0.8)), 0.8) + 0.42 * t * t, 0.4 + 2.5 * t))
			k.plate("pt.wh", f, 0.10 if q == 0 else 0.09, {"back": q == 1})
		k.tube("gilt", PackedVector3Array([Vector3(0, 0.2, 0.10), Vector3(0.10, 1.6, 0.10), Vector3(0.40, 2.86, 0.10)]), 0.03, 5)
		k.pop()
	# what it is made of, to walk against
	for s: float in [-1.0, 1.0]:
		k.sol_box(x0, -1.1, KEEP.y + minf(s * 1.5, s * hw), x1, top, KEEP.y + maxf(s * 1.5, s * hw))
	k.sol_box(x0, 3.75, KEEP.y - 1.5, x1, top + 2.6, KEEP.y + 1.5)
	z.omni(AT + Vector3(KEEP.x, 3.4, KEEP.y), Color(1.0, 0.62, 0.40), 1.5, 7.0, EVE)
	z.omni(AT + Vector3(27.6, 3.0, KEEP.y + 2.2), WARM, 1.4, 9.0, EVE)
	z.omni(AT + Vector3(27.6, 3.0, KEEP.y - 2.2), WARM, 1.4, 9.0, EVE)
	for w: float in [-2.3, 2.3]:
		k.put(Shed.lantern(k, "pk", 1), Transform3D(Basis.IDENTITY, Vector3(26.5, 3.35, KEEP.y + w)))
		k.tube("iron", PackedVector3Array([Vector3(25.95, 3.75, KEEP.y + w), Vector3(26.3, 3.86, KEEP.y + w), Vector3(26.5, 3.66, KEEP.y + w)]), 0.022, 6)
	z.thing({"id": "guard.keeper.awake", "p": AT + Vector3(26.2, 5.8, KEEP.y), "kind": "look", "reach": 12.0})
	z.thing({"id": "guard.keeper.asleep", "p": AT + Vector3(20.9, 5.8, KEEP.y), "kind": "look", "reach": 12.0})


## one of his eyes, 1.9 m across
static func _eye(k: Cd, c: Vector3, s: float, open: bool) -> void:
	k.push(Transform3D(Basis(Vector3.BACK, s * (0.10 if open else -0.04)), c))
	var lid := func(a: float, b: float) -> PackedVector3Array:
		var l := PackedVector3Array()
		for i in 21:
			var t := i / 20.0
			l.append(Vector3(lerpf(-a, a, t), b * pow(sin(t * PI), 0.85), 0.0))
		return l
	var rows: Array = []      # the ball of it
	for j in 9:
		var v := lerpf(-1.0, 1.0, j / 8.0)
		var row := PackedVector3Array()
		for i in 21:
			var t := i / 20.0
			var h := pow(sin(t * PI), 0.85)
			row.append(Vector3(lerpf(-0.95, 0.95, t), (0.52 if v > 0.0 else 0.40) * v * h, 0.02 + 0.22 * h * (1.0 - v * v)))
		rows.append(row)
	k.sheet("gz.wh" if open else FACE, rows, false, 1.0)
	if open:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-s * 0.06, 0.02, 0.0)))
		k.lathe("pt.bk", PackedVector2Array([v2(0.44, 0.16), v2(0.43, 0.235), v2(0.36, 0.25)]), 32)
		k.lathe("gz.go", PackedVector2Array([v2(0.37, 0.248), v2(0.20, 0.268)]), 32)
		k.lathe("obs", PackedVector2Array([v2(0.21, 0.262), v2(0.12, 0.285), v2(0.0, 0.292)]), 24)
		k.pop()
		k.ball("pt.wh", Vector3(-s * 0.06 + 0.10, 0.12, 0.285), 0.045, 10)
	for q: Array in [[0.98, 0.55, 0.085, 1.0], [0.96, -0.43, 0.045 if open else 0.085, 0.0]]:
		var l: PackedVector3Array = lid.call(q[0], q[1])
		if not open and float(q[3]) > 0.5:
			continue
		for i in l.size():
			l[i].z = 0.06
		k.tube("pt.bk", l, q[2], 7, true)
	if not open:
		for i in 9:      # lashes
			var t := lerpf(0.10, 0.90, i / 8.0)
			var p := Vector3(lerpf(-0.96, 0.96, t), -0.43 * pow(sin(t * PI), 0.85), 0.08)
			k.tube("pt.bk", PackedVector3Array([p, p + Vector3((t - 0.5) * 0.22, -0.16, 0.08), p + Vector3((t - 0.5) * 0.44, -0.22, 0.20)]), [0.030, 0.022, 0.006], 5, true)
	var brow := PackedVector3Array()
	for i in 13:
		var t := i / 12.0
		brow.append(Vector3(lerpf(-1.10, 1.10, t), (0.80 if open else 0.70) + (0.36 if open else 0.16) * sin(t * PI) + (t - 0.5) * s * (0.26 if open else -0.10), 0.05))
	k.tube("pt.bk", brow, [0.02, 0.06, 0.10, 0.13, 0.15, 0.155, 0.155, 0.15, 0.14, 0.12, 0.09, 0.05, 0.015], 8, true)
	k.pop()


static func _whiskers(k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		var l := PackedVector3Array()
		for q: Array in [[0.03, 4.74, 0.16], [0.42, 4.86, 0.26], [0.95, 4.76, 0.27], [1.50, 4.52, 0.22], [2.05, 4.42, 0.17], [2.52, 4.64, 0.14], [2.66, 5.02, 0.13], [2.46, 5.28, 0.12], [2.20, 5.18, 0.12], [2.24, 4.98, 0.12]]:
			l.append(Vector3(s * float(q[0]), q[1], q[2]))
		var c := Curve3D.new()
		for j in l.size():
			var t := (l[mini(l.size() - 1, j + 1)] - l[maxi(0, j - 1)]) * 0.17
			c.add_point(l[j], -t, t)
		var n := 40
		var fine := PackedVector3Array()
		var rad: Array = []
		for i in n + 1:
			var t := float(i) / n
			fine.append(c.sample_baked(c.get_baked_length() * t))
			rad.append(0.012 + 0.27 * pow(sin(PI * clampf(0.10 + 0.90 * pow(t, 0.62), 0.0, 1.0)), 0.9) * (1.0 - 0.35 * t))
		k.tube("pt.bk", fine, rad, 10, true)


# ------------------------------------------------------------------ what closes the yard and the lane
static func _between(z: Node3D, k: Cd) -> void:
	var navy := {"foot": "cu.bk", "cap": "cal", "back": "pt.wh"}
	for q: Array in [[v2(21.40, KEEP.y - 2.9), v2(21.40, -15.30)], [v2(21.40, -0.70), v2(21.40, KEEP.y + 2.9)], [v2(18.30, -14.95), v2(21.75, -14.95)], [v2(21.75, -1.05), v2(17.70, -1.05)]]:
		Garden.wall(z, q[0], q[1], YARD, 3.4, "ta.#27377a", navy)
	for q: Array in [[v2(21.40, KEEP.y - 3.2), v2(21.40, -15.20)], [v2(21.40, -0.80), v2(21.40, KEEP.y + 3.2)]]:
		k.crest("cal", PackedVector2Array([q[0], q[1]]), YARD + 3.53, 0.74, 0.62, {"kind": "step", "t": 0.30, "far": 160.0})
	# between the barrack and the stable, a door to the lane
	Garden.arch(k, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-4.30, 0.0, -3.20)), 2.0, 3.7, 1.38, {"w": 1.6, "h": 2.6, "head": "persian", "n": 10, "orders": [[0.09, -0.05, "gilt"], [0.22, 0.06, "gz.sf"]], "rev": "pt.wh", "sill": "cu.sl"},
		{"key": "pt.#e8a33a", "foot": "cu.bk", "foot_h": 0.30, "frieze": "pt.wh", "band": 0.36, "cap": "cu.bk", "crest": ["step", "cal", 0.5, 0.45]})
	k.sb("cu.sl", -5.03, -0.60, -4.02, -3.56, 0.0, -2.38, 0.01)
	# the lane's blind end
	Garden.wall(z, v2(-23.0, -13.95), v2(-18.6, -13.95), -0.1, 3.1, "pt.wh", {"foot": "cu.gy", "cap": "cu.bk"})


# ------------------------------------------------------------------ the hay gate
static func _hay_gate(z: Node3D, k: Cd) -> void:
	var Y0 := -2.0
	var X0 := -31.0
	var X1 := -22.42
	var a := -16.2
	var b := -2.2
	var top := Walls.walk(AT.z - 9.0) + 1.0
	var st: Dictionary = Walls.RED.duplicate(true)
	st["lean"] = 0.0
	st["crest"] = ""
	var op := {"x": 0.0, "y": -Y0, "w": 3.2, "h": 4.15, "head": "hay", "orders": [[0.40, -0.10, "cal"], [0.10, 0.05, "gz.go"]], "rev": "plank", "deep": X1 - X0 + 0.02, "shut": false, "sill": ""}
	var w := Shell.wall(z, v2(AT.x + X0, AT.z + a), v2(AT.x + X0, AT.z + b), v2(-400, AT.z - 9.2), up(Y0), top, st, [op], {"ends": [false, false], "solid": false})
	k.push(w["fr"])
	k.frieze("ink.r", ["beware"], 0.7, float(w["L"]) - 1.4, float(w["H"]) - 1.36, 0.92, 0.07)
	# two wheels to it, as one sees them from behind, and the tail-board
	var m := float(w["L"]) * 0.5
	for s: float in [-1.0, 1.0]:
		k.bx("maho", m + s * 1.24 - 0.10, -Y0 - 0.9, 0.02, m + s * 1.24 + 0.10, -Y0 + 0.72, 0.20, 0.02)
		k.bx("iron", m + s * 1.24 - 0.115, -Y0 - 0.9, 0.0, m + s * 1.24 + 0.115, -Y0 + 0.76, 0.16, 0.01)
		k.lathe_z("maho", Vector3(m + s * 1.42, -Y0 + 0.02, 0.02), 0.10, 0.14, 14)
		_leaf(k, Vector3(m + s * 3.02, -Y0, 0.10), s)      # its two leaves, standing open: each is half a load
	k.pop()
	st["bands"] = []
	Shell.wall(z, v2(AT.x + X1, AT.z + a), v2(AT.x + X1, AT.z + b), v2(-100, AT.z - 9.2), up(-0.5), top - 0.12, {"lean": 0.0, "foot": [["poly", 1.4, 0.06]], "body": "reda", "frieze": {"key": "pt.wh", "h": 0.5, "disc": 0.0, "line": "cu.bk", "end": "pt.ma"}, "cap": "cal", "crest": ""},
		[{"x": 0.0, "y": 0.5, "w": 3.2, "h": 4.15, "head": "hay", "orders": [[0.28, -0.05, "cal"]], "deep": 0.0, "shut": false, "sill": "", "rev": "plank"}], {"ends": [false, false], "solid": false})
	# its head: the round goes over it from tower to tower
	k.push(Transform3D(Basis.IDENTITY, Vector3(AT.x, 0, AT.z)))
	k.flat("terr", Cd.rect2(X0 + 0.6, a, X1 - 0.3, b), top - 1.0, true)
	k.flat("cal", Cd.rect2(X0 - 0.16, a, X0 + 0.62, b), top + 0.02, true)
	k.quad("cal", Vector3(X0 - 0.16, top - 0.16, a), Vector3(X0 - 0.16, top - 0.16, b), Vector3(X0 - 0.16, top + 0.02, b), Vector3(X0 - 0.16, top + 0.02, a), Vector3.LEFT)
	k.quad("pt.wh", Vector3(X0 + 0.62, top - 1.0, a), Vector3(X0 + 0.62, top - 1.0, b), Vector3(X0 + 0.62, top + 0.02, b), Vector3(X0 + 0.62, top + 0.02, a), Vector3.RIGHT)
	k.crest("cal", PackedVector2Array([v2(X0 + 0.24, a + 0.4), v2(X0 + 0.24, b - 0.4)]), top + 0.02, 1.12, 1.0, {"kind": "step", "t": 0.42, "far": 500.0})
	k.quad("pt.wh", Vector3(X1 - 0.34, top - 1.0, a), Vector3(X1 - 0.34, top - 1.0, b), Vector3(X1 - 0.34, top - 0.12, b), Vector3(X1 - 0.34, top - 0.12, a), Vector3.LEFT)
	k.bx("cal", X1 - 0.40, top - 0.13, a, X1 + 0.10, top + 0.02, b, 0.02)
	k.sol_box(X0, top - 1.4, a, X1, top - 1.0, b)
	k.sol_box(X0 - 0.1, top - 1.0, a, X0 + 0.62, top + 0.9, b)
	k.sol_box(X1 - 0.4, top - 1.0, a, X1 + 0.05, top, b)
	k.pop()
	# what one walks against within it: the outline, in blocks
	k.push(Transform3D(Basis.IDENTITY, AT))
	for s: float in [-1.0, 1.0]:
		for q: Array in [[0.96, Y0, 0.84], [1.62, 0.84, 3.0], [1.36, 3.0, 3.55], [0.82, 3.55, 4.0]]:
			k.sol_box(X0, q[1], -9.2 + (s * float(q[0]) if s > 0.0 else a + 9.2), X1, q[2], -9.2 + (b + 9.2 if s > 0.0 else -float(q[0])))
	k.sol_box(X0, 4.0, a, X1, top - 1.6 - AT.y, b)
	# its floor, and the way down to the road
	var road := func(x: float) -> float: return -1.02 * smoothstep(0.0, 1.0, (X0 - x) / 9.0)
	k.flat("cobb", Cd.rect2(X0 - 0.2, -10.18, X1 + 0.03, -8.22), 0.0, true)
	var rows: Array = []
	for j in 7:
		var zz := -9.2 + 2.9 * (j / 3.0 - 1.0)
		var row := PackedVector3Array()
		for i in 15:
			var x := X0 - 0.18 - 9.6 * i / 14.0
			row.append(Vector3(x, float(road.call(x)) - 0.03 * pow((zz + 9.2) / 2.9, 2.0), zz))
		row.reverse()
		rows.append(row)
	k.sheet("cobb", rows, false, -1.0)
	for s: float in [-1.0, 1.0]:
		var rut := PackedVector2Array()
		var lev: Array = []
		for i in 21:
			var x := X1 - 18.2 * i / 20.0
			rut.append(v2(x, -9.2 + s * 0.78))
			lev.append(float(road.call(x)) + 0.012)
		Flow.ribbon(k, "rutt", rut, 0.22, lev)
		var A := PackedVector3Array()
		var B := PackedVector3Array()
		var C := PackedVector3Array()
		var D := PackedVector3Array()
		for i in 15:
			var x := X0 - 9.8 * i / 14.0
			var y: float = road.call(x)
			A.append(Vector3(x, y - 1.6, -9.2 + s * 3.35))
			B.append(Vector3(x, y + 0.16, -9.2 + s * 3.18))
			C.append(Vector3(x, y + 0.16, -9.2 + s * 2.86))
			D.append(Vector3(x, y - 0.14, -9.2 + s * 2.86))
		k.rule("poly", A, B, -s)
		k.rule("cu.gy", B, C, -s)
		k.rule("cu.gy", C, D, -s)
		for j in 3:
			var xa := X0 - 3.2 * j
			var xb := X0 - 3.2 * (j + 1)
			var pts := PackedVector3Array()
			for x: float in [xa, xb]:
				for zz: float in [-9.2 + s * 2.86, -9.2 + s * 3.35]:
					pts.append(Vector3(x, float(road.call(x)) + 0.16, zz))
					pts.append(Vector3(x, float(road.call(x)) - 1.6, zz))
			k.sol_hull(pts)
	for j in 4:
		var xa := X0 + 0.1 - 2.45 * j
		var xb := X0 + 0.1 - 2.45 * (j + 1)
		var pts := PackedVector3Array()
		for x: float in [xa, xb]:
			for zz: float in [-12.1, -6.3]:
				pts.append(Vector3(x, float(road.call(x)) - 0.01, zz))
				pts.append(Vector3(x, float(road.call(x)) - 1.6, zz))
		k.sol_hull(pts)
	k.pop()
	z.omni(AT + Vector3(X0 - 2.4, 4.6, -9.2), WARM, 1.8, 12.0, EVE)
	k.put(Shed.lantern(k, "go", 1), Transform3D(Basis.IDENTITY, AT + Vector3(X0 - 0.5, 4.9, -9.2)))
	z.thing({"id": "guard.hay.outside", "p": AT + Vector3(X0 - 0.2, 2.4, -9.2), "kind": "look", "reach": 14.0})


## one half of the gate, open, flat against the wall: planks, three irons, a bar. c its middle at the floor; s: on which side of the way it stands
static func _leaf(k: Cd, c: Vector3, s: float) -> void:
	k.push(Transform3D(Basis.IDENTITY, c))
	var l := PackedVector2Array([v2(s * 0.80, 0.04), v2(s * 0.80, 4.11)])
	var half: Array = []
	for p in Cd.outline("hay", 3.2, 4.15):
		if p.x < -0.05:
			half.append(p)
	half.reverse()      # from its crown down; the hinge's side is the load's
	for p: Vector2 in half:
		l.append(v2(s * (0.80 + p.x), maxf(0.04, p.y)))
	Parts.raised(k, "plank", l, 0.0, 0.10, "maho")
	for y: float in [0.45, 1.9, 3.3]:
		var w: float = [1.0, 1.5, 1.1][int(y > 1.0) + int(y > 3.0)]
		k.bx("iron", minf(s * 0.80, s * (0.80 - w)), y, 0.095, maxf(s * 0.80, s * (0.80 - w)), y + 0.11, 0.125, 0.004)
		for i in 4:
			k.ball("iron", Vector3(s * (0.74 - w * (i + 0.3) / 4.4), y + 0.055, 0.125), 0.030, 7)
	k.pop()


# ------------------------------------------------------------------ the ground round the houses
static func land(x: float, zz: float) -> float:      # (local: what the walls' ground comes to there)
	return Ground.inner(x + AT.x, zz + AT.z).x - AT.y


## a sheet over the ground between two corners, its own corners where the ground's are (every two metres), g over it
static func _sheet(k: Cd, key: String, x0: float, z0: float, x1: float, z1: float, g: float) -> void:
	var xs: Array = [x0]
	var zs: Array = [z0]
	var c := ceilf((x0 + AT.x) / 2.0 + 0.001) * 2.0 - AT.x
	while c < x1 - 0.01:
		xs.append(c)
		c += 2.0
	xs.append(x1)
	c = ceilf((z0 + AT.z) / 2.0 + 0.001) * 2.0 - AT.z
	while c < z1 - 0.01:
		zs.append(c)
		c += 2.0
	zs.append(z1)
	var rows: Array = []
	for w: float in zs:
		var row := PackedVector3Array()
		for x: float in xs:
			row.append(Vector3(x, land(x, w) - 0.07 + g, w))
		rows.append(row)
	k.sheet(key, rows, false, -1.0)


static func _ground(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	# strips nobody walks on: along the citadel's wall, and either side of the gate
	for q: Array in [[-25.0, -32.0, -18.8, -13.6], [-25.0, 3.0, -21.8, 20.0], [-22.0, 18.8, 21.4, 20.0], [-19.0, -32.0, 18.6, -30.8]]:
		_sheet(k, "leaf.n", q[0], q[1], q[2], q[3], 0.035)
	for q: Array in [[18.3, -32.0, 26.4, -14.9], [21.4, -15.0, 26.4, -11.0], [21.4, -5.0, 26.4, -0.9], [17.8, -1.0, 26.4, 20.0]]:
		_sheet(k, "lawn", q[0], q[1], q[2], q[3], 0.035)
	k.pop()
	var g: RefCounted = z.grow()
	var rng := RandomNumberGenerator.new()
	rng.seed = 190
	for i in 34:      # what one sees through the barrack's west windows
		var p := v2(-22.2 + 2.6 * fposmod(i * 0.618, 1.0), -30.6 + 16.2 * (i + 0.5) / 34.0)
		if p.distance_to(v2(-27.0, -19.0)) < 5.9:
			continue
		g.put("cane", AT + Vector3(p.x, land(p.x, p.y) - 0.04, p.y), INF, rng.randf_range(1.9, 2.7))
	for q: Array in [[22.9, -12.6], [22.9, -3.4], [25.2, -14.8], [25.0, -1.2]]:
		g.put(["boon.vi", "boon.cr", "quin.cr", "quin.go"][int(absf(q[1])) % 4], AT + Vector3(q[0], land(q[0], q[1]) - 0.04, q[1]), INF, 1.5)
	for i in 46:
		var p := v2(rng.randf_range(21.9, 26.1), rng.randf_range(-31.0, -11.8)) if i % 2 == 0 else v2(rng.randf_range(21.9, 26.1), rng.randf_range(-4.2, 9.0))
		g.put(["poppy", "daisy", "poppy", "aster"][i % 4], AT + Vector3(p.x, land(p.x, p.y) - 0.04, p.y), INF, rng.randf_range(0.8, 1.15))
	for i in 34:      # along the foot of the stable, in its shade
		var w := -0.2 + 0.58 * i
		g.put("fern" if i % 3 else "snail", AT + Vector3(18.7 + 0.35 * sin(i * 2.1), land(18.7, w) - 0.05, w), INF, rng.randf_range(0.8, 1.3))
	for i in 9:
		var w := -30.0 + 1.8 * i
		g.put("lobelia", AT + Vector3(20.0 + 0.4 * sin(i * 2.0), land(20.0, w) - 0.04, w), INF, 1.2)


# ------------------------------------------------------------------ behind the stable: what grows there. (Melons were tried first. There have been eleven, in all.)
static func _melons(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	var g: RefCounted = z.grow()
	var Z0 := 21.6
	# the runnel leaves the stalls with what the stalls have given it, and goes along the heads of the beds
	var line := Garden.snake([v2(18.0, 12.95), v2(20.4, 13.0), v2(22.2, 14.2), v2(22.6, 17.0), v2(22.2, 20.4), v2(19.8, Z0), v2(14.0, Z0), v2(-19.6, Z0)], 0.8)
	var lev: Array = []
	for i in line.size():
		lev.append(minf(-0.10 - 0.16 * float(i) / line.size(), land(line[i].x, line[i].y) + 0.10))
	for s: float in [-1.0, 1.0]:
		var A := PackedVector3Array()
		var B := PackedVector3Array()
		var C := PackedVector3Array()
		var D := PackedVector3Array()
		for i in line.size():
			var d := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
			var n := v2(-d.y, d.x) * s
			var y: float = lev[i]
			A.append(Vector3(line[i].x + n.x * 0.32, y - 0.32, line[i].y + n.y * 0.32))
			B.append(Vector3(line[i].x + n.x * 0.30, y, line[i].y + n.y * 0.30))
			C.append(Vector3(line[i].x + n.x * 0.17, y, line[i].y + n.y * 0.17))
			D.append(Vector3(line[i].x + n.x * 0.15, y - 0.17, line[i].y + n.y * 0.15))
		k.rule("cu.gy", A, B, s)
		k.rule("cu.gy", B, C, s)
		k.rule("cu.gy", C, D, s)
	var wet: Array = []
	for y: float in lev:
		wet.append(y - 0.07)
	Flow.ribbon(k, "wa.brook", line, 0.33, wet)
	# ten beds, straw between them, and what grows there
	_sheet(k, "rutt", -21.6, 20.0, 21.4, 33.0, 0.035)
	for j in 10:
		var x := -18.4 + 3.85 * j
		var y0 := func(a: float, b: float) -> float: return land(a, b) - 0.07
		var rows: Array = []
		for i in 9:
			var w := lerpf(Z0 + 0.75, 32.4, i / 8.0)
			var row := PackedVector3Array()
			for q in 7:
				var u := q / 6.0
				row.append(Vector3(x - 1.45 + 2.9 * u, float(y0.call(x, w)) + 0.02 + 0.26 * pow(sin(PI * clampf(u, 0.02, 0.98)), 0.5) * pow(sin(PI * clampf(i / 8.0, 0.02, 0.98)), 0.3), w))
			rows.append(row)
		k.sheet("hay" if j % 3 else "dung", rows, false, -1.0)
		for i in 26:
			var t := fposmod(i * 0.618 + j * 0.37, 1.0)
			var w := Z0 + 1.2 + 10.0 * t
			var e := 0.95 * sin(i * 2.4 + j * 1.3)
			var p := Vector3(x + e, float(y0.call(x, w)) + 0.16, w)
			if w > Z0 + 8.6:      # (out here the sun comes for an hour in summer)
				g.put(["greens", "beans", "greens", "beans", "greens"][j % 5], AT + p, INF, 0.9)
			else:      # and in the shade, on straw and what the stalls give: some of them are as tall as whoever picks them
				g.put("mooncap", AT + p, INF, [0.16, 0.24, 0.30, 0.22, 0.42, 0.18, 0.55, 0.26, 0.20, 0.85 if (i + j) % 3 == 0 else 0.30][i % 10])
		k.bx("maho", x - 0.20, float(lev[lev.size() - 1]) - 0.10, Z0 + 0.13, x + 0.20, float(lev[lev.size() - 1]) + 0.24, Z0 + 0.17, 0.004)      # its sluice
	# the ninth captain. He ran, and is here
	k.put(Guard.captain(k, 3), Transform3D(Basis(Vector3.BACK, 0.10) * Basis(Vector3.UP, 2.6), Vector3(3.2, land(3.2, 27.0) - 0.2, 27.0)))
	k.tube("wood", PackedVector3Array([Vector3(2.3, land(3.2, 27.0) + 1.20, 27.05), Vector3(4.1, land(3.2, 27.0) + 1.36, 26.95)]), 0.035, 6, true)
	k.pop()
	z.thing({"id": "guard.melons.ninth", "p": AT + Vector3(3.2, 1.2, 27.0), "kind": "look", "reach": 8.0})


# ------------------------------------------------------------------ and north of the case, where the pikes come from
static func _bamboos(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	_sheet(k, "leaf.n", -21.0, -39.6, 21.4, -31.8, 0.035)
	k.pop()
	var g: RefCounted = z.grow()
	var rng := RandomNumberGenerator.new()
	rng.seed = 108
	for i in 120:
		var p := v2(lerpf(-20.0, 21.0, fposmod(i * 0.6180, 1.0)), lerpf(-39.0, -32.6, fposmod(i * 0.4142, 1.0)))
		if absf(p.y + 35.8 + 0.8 * sin(p.x * 0.35)) < 1.15:      # (a path, for whoever cuts them)
			continue
		g.put("cane", AT + Vector3(p.x, land(p.x, p.y) - 0.05, p.y), INF, rng.randf_range(1.8, 3.1))
	k.push(Transform3D(Basis.IDENTITY, AT))
	for i in 40:      # stems, for the leaves hide what holds them up
		var p := v2(lerpf(-20.0, 21.0, fposmod(i * 0.6180 + 0.3, 1.0)), lerpf(-38.8, -32.8, fposmod(i * 0.4142 + 0.2, 1.0)))
		if absf(p.y + 35.8 + 0.8 * sin(p.x * 0.35)) < 1.0:
			continue
		var h := rng.randf_range(4.0, 6.4)
		var y := land(p.x, p.y) - 0.1
		k.tube("bamb", PackedVector3Array([Vector3(p.x, y, p.y), Vector3(p.x + 0.05 * h * sin(i), y + h * 0.6, p.y), Vector3(p.x + 0.16 * h * sin(i), y + h, p.y + 0.1 * h * cos(i))]), [0.055, 0.045, 0.015], 7)
		if i % 4 == 0:      # some have been chosen already
			var q := Vector3(p.x + 0.03 * h * sin(i), y + 1.7, p.y)
			k.quad("sk.pk" if i % 8 == 0 else "sk.nv", q + Vector3(0.05, 0.04, 0.05), q + Vector3(0.42, 0.0, 0.16), q + Vector3(0.40, -0.09, 0.16), q + Vector3(0.05, -0.05, 0.05), Vector3(-0.3, 0, 1))
			k.quad("sk.pk" if i % 8 == 0 else "sk.nv", q + Vector3(0.42, 0.0, 0.16), q + Vector3(0.05, 0.04, 0.05), q + Vector3(0.05, -0.05, 0.05), q + Vector3(0.40, -0.09, 0.16), Vector3(0.3, 0, -1))
	k.pop()


# ------------------------------------------------------------------ what one sees of it when nobody is in
static func stand_in(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	Guard.stand_in(k)
	k.flat("cu.cm", Cd.rect2(-3.6, -14.6, 21.0, -1.4), YARD - 0.01, true)
	k.flat("cobb", PackedVector2Array([v2(-22.42, -13.6), v2(-18.9, -13.6), v2(-18.9, -5.0), v2(-5.0, -5.0), v2(-5.0, -1.36), v2(-21.4, -1.36), v2(-22.42, -4.0)]), -0.01, true)
	# the case with its lid up: the red of its velvet and the white of its satin
	k.quad("vt.cr", Vector3(Arms.X0, 0.0, Arms.Z0), Vector3(Arms.X1, 0.0, Arms.Z0), Vector3(Arms.X1, 5.4, Arms.Z0), Vector3(Arms.X0, 5.4, Arms.Z0), Vector3.BACK)
	k.flat("blk", Cd.rect2(Arms.X0, Arms.Z0, Arms.X1, Arms.Z1), -0.01, true)
	k.quad("sk.wh", Vector3(Arms.X0, Arms.rim(Arms.Z0) + 0.1, Arms.Z0), Vector3(Arms.X1, Arms.rim(Arms.Z0) + 0.1, Arms.Z0), Vector3(Arms.X1, Arms.rim(Arms.Z1) + 0.1, Arms.Z1), Vector3(Arms.X0, Arms.rim(Arms.Z1) + 0.1, Arms.Z1), Vector3.DOWN)
	# the stable's arch, dark, and the hay gate's floor
	k.quad("pt.#6b6152", Vector3(6.6, 0.0, 0.05), Vector3(11.2, 0.0, 0.05), Vector3(11.2, 5.2, 0.05), Vector3(6.6, 5.2, 0.05), Vector3.FORWARD)
	k.flat("cobb", Cd.rect2(21.0, -9.6, 26.4, -6.4), -0.62, true)
	k.pop()
