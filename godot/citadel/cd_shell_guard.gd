extends RefCounted
## THE GUARD from without (second draft, 2026-12-24): plain houses round a yard. A limewashed barrack with three smoke lanterns; an armoury of brick, blind on all sides, with one
## door in one tall front; a stable of rubble and lime under a great slate roof; toward the forest a gatehouse with the Song's warning over it on either side; and out of the citadel's
## west wall the hay gate, as wide as a load.
## Behind the stable, where the sun never comes, the mushroom beds, watered by the stalls' own runnel; and north of the armoury the bamboos that the pikes were cut from.
## Axes: the guard's own (cd_z_guard.gd), set down at AT; what Shell draws is given in the citadel's (`at`, `up`).
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Facade := preload("res://citadel/cd_facade.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Walls := preload("res://citadel/cd_z_walls.gd")
const Gate := preload("res://citadel/cd_z_gate.gd")
const Guard := preload("res://citadel/cd_z_guard.gd")
const Arms := preload("res://citadel/cd_guard_arms.gd")

const AT := Vector3(-181.0, 1.4, 206.0)
const G := -0.7                                      # the houses' feet
const YARD := -0.1
const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const WARM := Color(1.0, 0.78, 0.50)
const LIME := "pt.#69362b"      # (madder, bought by the cartload)
const PLAIN := {"lean": 0.035, "foot": [["poly", 1.1, 0.08]], "body": LIME, "frieze": {"key": "pt.bk", "h": 0.62, "disc": 0.0, "line": "pt.cm", "end": "pt.go"}, "cap": "cu.bk", "crest": ""}
const BRICK := {"lean": 0.03, "foot": [["poly", 1.2, 0.08]], "body": "bk.net", "bands": [[-0.36, -0.10, "bk.t", 0.02]], "frieze": {"key": "bk.l", "h": 1.0, "disc": 0.0, "line": "bk.w", "end": "bk.plain"}, "cap": "cal", "crest": ""}
const KEEP := Vector2(23.7, -8.0)                    # the gatehouse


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
	_armoury(z, k)
	_stable(z, k)
	_hay_gate(z, k)
	k.push(Transform3D(Basis.IDENTITY, AT))
	_between(z, k)
	k.pop()
	_ground(z, k)
	_lane(z, k)
	_beds(z, k)
	_bamboos(z, k)


# ------------------------------------------------------------------ the barrack
static func _barrack(z: Node3D, k: Cd) -> void:
	var P := at([[-18.9, -30.9], [-4.5, -30.9], [-4.5, -14.62], [-3.6, -14.62], [-3.6, -5.0], [-18.9, -5.0]])
	var door := {"x": 0.19, "y": YARD - G, "w": 1.6, "h": 2.7, "head": "flat", "orders": [[0.20, -0.05, "beam"], [0.05, 0.04, "bron"]], "rev": "beam", "deep": 0.72, "door": true, "shut": false, "sill": "cu.sl"}
	var a := Shell.block(z, P, up(G), up(6.2), PLAIN, {3: [door]}, {"behind": false, "gold": "", "bare": true, "from": {1: up(5.2)}})
	k.push(a[3]["fr"])
	k.bx("beam", float(a[3]["L"]) * 0.5 + 0.19 - 1.25, 3.42, -0.1, float(a[3]["L"]) * 0.5 + 0.19 + 1.25, 3.62, 0.62, 0.02)      # a hood of timber over the door
	k.pop()
	k.push(Transform3D(Basis.IDENTITY, AT))
	var holes: Array = []
	for w: float in Guard.SMOKE:
		holes.append(Cd.rect2(Guard.MIDDLE - 0.98, w - 0.98, Guard.MIDDLE + 0.98, w + 0.98))
	for q: PackedVector2Array in Rooms.cut(PackedVector2Array([v2(-18.4, -30.4), v2(-5.0, -30.4), v2(-5.0, -14.4), v2(-4.1, -14.4), v2(-4.1, -5.5), v2(-18.4, -5.5)]), holes):
		k.flat("clay", q, 5.60, true)
	for w: float in Guard.SMOKE:      # the smoke's three little houses
		for e in 4:
			k.push(Transform3D(Basis(Vector3.UP, e * PI * 0.5), Vector3(Guard.MIDDLE, 0, w)))
			k.quad("beam", Vector3(-1.0, 5.5, 1.0), Vector3(1.0, 5.5, 1.0), Vector3(1.0, 6.55, 1.0), Vector3(-1.0, 6.55, 1.0), Vector3.BACK)
			k.bx("beam", -1.04, 6.50, 0.84, 1.04, 6.62, 1.04, 0.01)
			k.bx("beam", 0.86, 6.6, 0.86, 1.0, 7.34, 1.0, 0.01, "tb")
			for j in 5:      # louvres
				k.quad("beam", Vector3(-0.86, 6.70 + 0.12 * j, 0.98), Vector3(0.86, 6.70 + 0.12 * j, 0.98), Vector3(0.86, 6.76 + 0.12 * j, 0.90), Vector3(-0.86, 6.76 + 0.12 * j, 0.90), Vector3(0, 0.8, 0.6))
			k.pop()
		Shell.hipped(k, "rf.sl", Vector3(Guard.MIDDLE, 7.34, w), 1.55, 1.55, 0.85, {"under": "beam", "gold": "cu.bk", "lift": 0.10, "shut": true})
		Garden.steam(z, AT + Vector3(Guard.MIDDLE, 7.2, w), 0.7, {"col": Color(0.42, 0.43, 0.46), "a": 0.16})
	k.pop()
	Roofs.life(z, Rect2(AT.x - 18.4, AT.z - 30.4, 13.2, 24.8), up(5.60), 24, {"keep": [Rect2(AT.x - 13.4, AT.z - 27.6, 3.8, 19.2)], "fill": 0.45, "kinds": ["line", "bed", "dry", "pots"], "hatch": false})
	z.thing({"id": "guard.front", "p": AT + Vector3(-3.5, 2.6, -10.0), "kind": "look", "reach": 6.0})


# ------------------------------------------------------------------ the armoury
static func _armoury(z: Node3D, k: Cd) -> void:
	var P := box(-4.5, -31.2, 18.4, -14.65)
	var mid := 6.95
	Shell.block(z, P, up(G), up(9.7), BRICK, {2: [{"x": 8.9 - mid, "y": YARD - G, "w": 2.0, "h": 3.1, "head": "persian", "bare": true, "door": true, "shut": false}]}, {"behind": false, "bare": true})
	k.push(Transform3D(Basis.IDENTITY, AT))
	# one tall front, for one door
	k.push(Transform3D(Basis.IDENTITY, Vector3(8.9, YARD, -14.44)))
	Facade.portal(k, {"hw": 3.5, "h": 10.6, "aw": 2.0, "ah": 3.0, "t": 0.9, "foot": 0.7, "side": 0.6, "rear": 8.9, "rev": "mbro", "span": "haft", "ids": [["circle"], ["beware"], ["flashing"]]})
	k.pop()
	# the roof, and the lantern over the company
	var S := Arms.SLOT
	var hole := Cd.rect2(S[0], S[1], S[2], S[3])
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-3.9, -30.6, 17.8, -15.2), [hole]):
		k.flat("clay", q, 9.1, true)
	k.band("cu.gy", Cd.inset(hole, -0.30), hole, 9.62, true)
	k.prism("cu.gy", Cd.inset(hole, -0.30), 9.05, 9.62, {"top": false, "bot": false})
	var zm := (float(S[1]) + float(S[3])) * 0.5
	for s: float in [-1.0, 1.0]:
		var ze := zm + s * 1.18
		k.quad("glass", Vector3(S[0] - 0.18, 9.63, ze), Vector3(S[2] + 0.18, 9.63, ze), Vector3(S[2] + 0.18, 10.28, zm), Vector3(S[0] - 0.18, 10.28, zm), Vector3(0, 0.87, 0.48 * s))
		for i in 9:
			var x := lerpf(S[0] - 0.15, S[2] + 0.15, i / 8.0)
			k.tube("iron", PackedVector3Array([Vector3(x, 9.62, ze), Vector3(x, 10.30, zm)]), 0.022, 6)
	k.tube("iron", PackedVector3Array([Vector3(S[0] - 0.2, 10.30, zm), Vector3(S[2] + 0.2, 10.30, zm)]), 0.032, 7, true)
	for e in 4:
		k.crest("bk.plain", PackedVector2Array([Cd.inset(Cd.rect2(-4.0, -30.7, 17.9, -15.15), 0.0)[e], Cd.inset(Cd.rect2(-4.0, -30.7, 17.9, -15.15), 0.0)[(e + 1) % 4]]), 9.7, 0.62, 0.70, {"kind": "step", "t": 0.26, "far": 300.0})
	k.pop()
	z.thing({"id": "guard.arms.front", "p": AT + Vector3(8.9, 3.6, -14.5), "kind": "look", "reach": 8.0})


# ------------------------------------------------------------------ the stable
static func _stable(z: Node3D, k: Cd) -> void:
	var mid := -2.0
	var north: Array = [
		{"x": mid - 8.9, "y": YARD - G, "w": 4.0, "h": 5.1, "head": "round", "n": 14, "orders": [[0.46, -0.07, "cu.gy"]], "rev": "cu.gy", "deep": 0.74, "door": true, "shut": false, "sill": "cu.sl"},
		{"x": mid + 12.9, "y": -G, "w": 3.2, "h": 4.15, "head": "round", "n": 14, "orders": [[0.40, -0.06, "cu.gy"]], "rev": "cu.gy", "deep": 0.74, "door": true, "shut": false, "sill": "cu.sl"}]
	for i: int in [1, 3, 4, 5, 7]:
		north.append(_open(Shell.window(mid - _bay(i), 5.15 - G, 1.7, 1.5, {})))
	var south: Array = []
	for i in range(1, 8):
		south.append(_open(Shell.window(_bay(i) - mid, 5.15 - G, 1.7, 1.5, {})))
	var spout := {"x": 8.75 - 12.95, "y": -0.22 - G, "w": 0.62, "h": 0.50, "head": "round", "n": 8, "orders": [[0.14, -0.05, "cu.gy"]], "rev": "cu.bk", "deep": 0.5, "fill": "obs", "fill_d": 0.45, "shut": true, "sill": "cu.gy"}
	var st: Dictionary = PLAIN.duplicate(true)
	st["foot"] = [["poly", 2.1, 0.10]]
	Shell.block(z, box(-21.9, -1.4, 17.9, 18.9), up(G), up(9.0), st, {0: north, 1: [spout], 2: south}, {"behind": false})
	k.push(Transform3D(Basis.IDENTITY, AT))
	Shell.hipped(k, "rf.sl", Vector3(-2.0, 9.05, 8.75), 21.2, 11.4, 5.4, {"under": "beam", "gold": "cu.bk", "lift": 0.7})
	k.pop()


static func _bay(i: int) -> float:
	return -21.0 + 5.4286 * (i - 0.5)


# ------------------------------------------------------------------ what closes the yard and the lane
static func _between(z: Node3D, k: Cd) -> void:
	var brick := {"foot": "poly", "cap": "cal", "back": "bk.net"}
	for q: Array in [[v2(21.40, KEEP.y - 3.0), v2(21.40, -15.30)], [v2(21.40, -0.70), v2(21.40, KEEP.y + 3.0)], [v2(18.30, -14.95), v2(21.75, -14.95)], [v2(21.75, -1.05), v2(17.70, -1.05)]]:
		Garden.wall(z, q[0], q[1], YARD, 3.8, "bk.net", brick)
	for q: Array in [[v2(21.40, KEEP.y - 3.2), v2(21.40, -15.20)], [v2(21.40, -0.80), v2(21.40, KEEP.y + 3.2)]]:
		k.crest("bk.plain", PackedVector2Array([q[0], q[1]]), YARD + 3.93, 0.62, 0.60, {"kind": "step", "t": 0.26, "far": 160.0})
	# the gatehouse: five metres of wall with a way through it
	var fr := Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(KEEP.x, -0.50, KEEP.y))
	Garden.arch(k, fr, 3.2, 8.0, 5.0, {"w": 3.0, "h": 4.55, "head": "persian", "n": 14, "orders": [[0.12, -0.06, "cal"], [0.32, 0.06, "gz.tq"], [0.06, 0.05, "cal"]], "rev": "mbro", "sill": ""},
		{"key": "bk.net", "foot": "poly", "foot_h": 1.2, "frieze": "bk.l", "band": 1.05, "cap": "cal", "crest": ["step", "bk.plain", 0.60, 0.66]})
	for s in 2:
		k.push(fr * Transform3D(Basis(Vector3.UP, PI * s), Vector3(0, 0, 2.5 if s == 0 else -2.5)))
		k.frieze("ink.n", ["beware"], -3.0, 6.0, 7.46, 0.72, 0.014, {"gold": "bk.w"})
		k.skin("haft", -2.2, 2.2, 3.1, 6.55, [Cd.outline("persian", 4.1, 5.15, 14)], 0.012)
		k.pop()
	for q: Array in [[-1.9, -2.6], [-1.9, 2.6], [1.9, -2.6], [1.9, 2.6]]:
		k.put(Gate.hair(k, 1, 4.4), Transform3D(Basis(Vector3.UP, float(q[1])), Vector3(KEEP.x + float(q[0]), 7.5, KEEP.y + float(q[1]))))
	z.omni(AT + Vector3(KEEP.x, 3.4, KEEP.y), WARM, 1.6, 9.0, EVE)
	k.put(Parts.glass_lamp(k, 0.7, 1.1, "g.amber", "iron"), Transform3D(Basis.IDENTITY, Vector3(KEEP.x, 4.0, KEEP.y)))
	z.thing({"id": "guard.keep", "p": AT + Vector3(KEEP.x + 2.6, 4.2, KEEP.y), "kind": "read", "reach": 9.0})
	# between the barrack and the stable, a door to the lane
	Garden.arch(k, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-4.30, 0.0, -3.20)), 2.0, 3.7, 1.38, {"w": 1.6, "h": 2.6, "head": "flat", "orders": [[0.18, -0.05, "beam"]], "rev": "beam", "sill": "cu.sl"},
		{"key": LIME, "foot": "poly", "foot_h": 0.8, "frieze": "pt.bk", "band": 0.36, "cap": "cu.bk"})
	k.sb("cu.sl", -5.03, -0.60, -4.02, -3.56, 0.0, -2.38, 0.01)
	# the lane's blind end
	Garden.wall(z, v2(-23.0, -13.95), v2(-18.6, -13.95), -0.1, 3.1, LIME, {"foot": "poly", "cap": "cu.bk"})


# ------------------------------------------------------------------ the hay gate
static func _hay_gate(z: Node3D, k: Cd) -> void:
	var Y0 := -2.0
	var X0 := -31.0
	var X1 := -22.42
	var a := -16.2
	var b := -2.2
	var top := Walls.walk(AT.z - 9.0) + 1.0
	var st: Dictionary = Walls.BRICK.duplicate(true)
	st["lean"] = 0.0
	st["crest"] = ""
	var op := {"x": 0.0, "y": -Y0, "w": 3.2, "h": 4.15, "head": "round", "n": 14, "orders": [[0.36, -0.08, "cu.gy"], [0.10, 0.05, "cal"]], "rev": "cu.gy", "deep": X1 - X0 + 0.02, "shut": false, "sill": ""}
	var w := Shell.wall(z, v2(AT.x + X0, AT.z + a), v2(AT.x + X0, AT.z + b), v2(-400, AT.z - 9.2), up(Y0), top, st, [op], {"ends": [false, false], "solid": false})
	k.push(w["fr"])
	k.frieze("ink.n", ["beware"], 0.7, float(w["L"]) - 1.4, float(w["H"]) - 1.36, 0.92, 0.07)
	# its two leaves, standing open against the wall
	var m := float(w["L"]) * 0.5
	for s: float in [-1.0, 1.0]:
		_leaf(k, Vector3(m + s * 3.02, -Y0, 0.10), s)
	k.pop()
	st["bands"] = []
	Shell.wall(z, v2(AT.x + X1, AT.z + a), v2(AT.x + X1, AT.z + b), v2(-100, AT.z - 9.2), up(-0.5), top - 0.12, {"lean": 0.0, "foot": [["poly", 1.4, 0.06]], "body": "bk.plain", "frieze": {"key": "bk.l", "h": 0.6, "disc": 0.0, "line": "bk.w", "end": "bk.plain"}, "cap": "cal", "crest": ""},
		[{"x": 0.0, "y": 0.5, "w": 3.2, "h": 4.15, "head": "round", "n": 14, "orders": [[0.28, -0.05, "cu.gy"]], "deep": 0.0, "shut": false, "sill": "", "rev": "cu.gy"}], {"ends": [false, false], "solid": false})
	# its head: the round goes over it from tower to tower
	k.push(Transform3D(Basis.IDENTITY, Vector3(AT.x, 0, AT.z)))
	k.flat("terr", Cd.rect2(X0 + 0.6, a, X1 - 0.3, b), top - 1.0, true)
	k.flat("cal", Cd.rect2(X0 - 0.16, a, X0 + 0.62, b), top + 0.02, true)
	k.quad("cal", Vector3(X0 - 0.16, top - 0.16, a), Vector3(X0 - 0.16, top - 0.16, b), Vector3(X0 - 0.16, top + 0.02, b), Vector3(X0 - 0.16, top + 0.02, a), Vector3.LEFT)
	k.quad("bk.plain", Vector3(X0 + 0.62, top - 1.0, a), Vector3(X0 + 0.62, top - 1.0, b), Vector3(X0 + 0.62, top + 0.02, b), Vector3(X0 + 0.62, top + 0.02, a), Vector3.RIGHT)
	k.crest("bk.plain", PackedVector2Array([v2(X0 + 0.24, a + 0.4), v2(X0 + 0.24, b - 0.4)]), top + 0.02, 1.12, 1.0, {"kind": "step", "t": 0.42, "far": 500.0})
	k.quad("bk.plain", Vector3(X1 - 0.34, top - 1.0, a), Vector3(X1 - 0.34, top - 1.0, b), Vector3(X1 - 0.34, top - 0.12, b), Vector3(X1 - 0.34, top - 0.12, a), Vector3.LEFT)
	k.bx("cal", X1 - 0.40, top - 0.13, a, X1 + 0.10, top + 0.02, b, 0.02)
	k.sol_box(X0, top - 1.4, a, X1, top - 1.0, b)
	k.sol_box(X0 - 0.1, top - 1.0, a, X0 + 0.62, top + 0.9, b)
	k.sol_box(X1 - 0.4, top - 1.0, a, X1 + 0.05, top, b)
	k.pop()
	# what one walks against within it: the outline, in blocks
	k.push(Transform3D(Basis.IDENTITY, AT))
	for s: float in [-1.0, 1.0]:
		for q: Array in [[1.60, Y0, 2.7], [1.42, 2.7, 3.35], [0.95, 3.35, 4.0]]:
			k.sol_box(X0, q[1], -9.2 + (s * float(q[0]) if s > 0.0 else a + 9.2), X1, q[2], -9.2 + (b + 9.2 if s > 0.0 else -float(q[0])))
	k.sol_box(X0, 4.0, a, X1, top - 1.6 - AT.y, b)
	# its floor, and the way down to the road
	var road := func(x: float) -> float: return -1.02 * smoothstep(0.0, 1.0, (X0 - x) / 9.0)
	k.flat("cobb", Cd.rect2(X0 - 0.2, -10.82, X1 + 0.03, -7.58), 0.004, true)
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
	k.put(Shed.lantern(k, "wh", 1), Transform3D(Basis.IDENTITY, AT + Vector3(X0 - 0.5, 4.9, -9.2)))
	z.thing({"id": "guard.hay.outside", "p": AT + Vector3(X0 - 0.2, 2.4, -9.2), "kind": "look", "reach": 14.0})


## one half of the gate, open, flat against the wall: planks, three irons, a bar. c its middle at the floor; s: on which side of the way it stands
static func _leaf(k: Cd, c: Vector3, s: float) -> void:
	k.push(Transform3D(Basis.IDENTITY, c))
	var l := PackedVector2Array([v2(s * 0.80, 0.04), v2(s * 0.80, 4.11)])
	var half: Array = []
	for p in Cd.outline("round", 3.2, 4.15, 14):
		if p.x < -0.05:
			half.append(p)
	half.reverse()      # from its crown down; the hinge's side is the load's
	for p: Vector2 in half:
		l.append(v2(s * (0.80 + p.x), maxf(0.04, p.y)))
	Parts.raised(k, "smok.w", l, 0.0, 0.10, "beam")
	for y: float in [0.45, 1.9, 3.3]:
		var w: float = [1.0, 1.5, 1.1][int(y > 1.0) + int(y > 3.0)]
		k.bx("iron", minf(s * 0.80, s * (0.80 - w)), y, 0.095, maxf(s * 0.80, s * (0.80 - w)), y + 0.11, 0.125, 0.004)
		for i in 4:
			k.ball("iron", Vector3(s * (0.74 - w * (i + 0.3) / 4.4), y + 0.055, 0.125), 0.030, 7)
	k.pop()


# ------------------------------------------------------------------ the ground round the houses
static func land(x: float, zz: float) -> float:      # (local: what the walls' ground comes to there)
	return Ground.inner(x + AT.x, zz + AT.z).x - AT.y


static func _sheet(k: Cd, key: String, x0: float, z0: float, x1: float, z1: float, g: float) -> void:
	Ground.sheet(k, AT, key, x0, z0, x1, z1, g)


static func _ground(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	# strips nobody walks on: along the citadel's wall, and either side of the gate
	for q: Array in [[-25.0, -32.0, -18.8, -13.6], [-25.0, 3.0, -21.8, 20.0], [-22.0, 18.8, 21.4, 20.0], [-19.0, -32.0, 18.6, -30.8]]:
		_sheet(k, "litt" if q[1] < -31.0 else "leaf.n", q[0], q[1], q[2], q[3], 0.035)
	for q: Array in [[18.3, -32.0, 26.4, -14.9], [21.4, -15.0, 26.4, -11.0], [21.4, -5.0, 26.4, -0.9], [17.8, -1.0, 26.4, 20.0]]:
		_sheet(k, "lawn", q[0], q[1], q[2], q[3], 0.035)
	k.pop()
	var g: RefCounted = z.grow()
	var rng := RandomNumberGenerator.new()
	rng.seed = 190
	var solid: int = g.body.size()      # (nobody walks among them)
	for j in 7:      # what one sees through the barrack's west windows
		var p := v2(-23.7 + 0.35 * sin(j * 2.6), -30.8 + 2.55 * j)
		if p.distance_to(v2(-27.0, -19.0)) < 6.1:
			continue
		g.put("bamb", AT + Vector3(p.x, land(p.x, p.y) - 0.06, p.y), INF, rng.randf_range(0.72, 1.0))
	g.body.resize(solid)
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


# ------------------------------------------------------------------ between the barrack and the wall: a lane that goes nowhere, and the captain's own
static func _lane(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	var X := -20.35
	var P := PackedVector2Array()
	for j in 12:
		P.append(v2(X + 0.10 * sin(j * 1.3), lerpf(-32.2, -17.6, j / 11.0)))
	for j in P.size() - 1:      # trodden to and fro, by one
		var a := P[j]
		var b := P[j + 1]
		k.quad("trod", Vector3(a.x - 0.36, land(a.x, a.y) + 0.045, a.y), Vector3(a.x + 0.36, land(a.x, a.y) + 0.045, a.y), Vector3(b.x + 0.36, land(b.x, b.y) + 0.045, b.y), Vector3(b.x - 0.36, land(b.x, b.y) + 0.045, b.y), Vector3.UP)
	var l := land(X, -31.6)
	k.sb("cu.sl", X - 0.75, l - 0.2, -31.72, X + 0.75, l + 0.09, -31.42, 0.012, "b")
	# at the far end a wall of planks, and before it three bales of straw, one on the other
	var g := land(X, -15.4)
	for j in 9:
		var x := X - 1.12 + 0.25 * j
		k.bx("oak.d", x, g - 0.2, -15.02, x + 0.238, g + 2.38 - 0.05 * absf(sin(j * 2.3)), -14.97, 0.004)
	for y: float in [0.35, 1.95]:
		k.bx("oak.d", X - 1.12, g + y, -14.97, X + 1.12, g + y + 0.12, -14.89, 0.006)
	for s: float in [-1.0, 1.0]:
		k.bx("oak.d", X + s * 1.0 - 0.06, g - 0.2, -14.90, X + s * 1.0 + 0.06, g + 2.45, -14.78, 0.008)
	k.sol_box(X - 1.15, g - 0.2, -15.05, X + 1.15, g + 2.4, -14.75)
	for j in 3:
		var y := g + 0.02 + 0.48 * j
		var o := 0.025 * sin(j * 2.6)
		k.bx("straw.b", X - 0.56 + o, y, -15.60, X + 0.56 + o, y + 0.47, -15.08, 0.055)
		for s: float in [-1.0, 1.0]:
			k.bx("rope", X + s * 0.26 + o - 0.011, y - 0.004, -15.61, X + s * 0.26 + o + 0.011, y + 0.474, -15.07, 0.004)
	k.sol_box(X - 0.6, g, -15.62, X + 0.6, g + 1.46, -15.05)
	# on it a leaf off the Treasury's trees, and round the leaf what he has shot this morning
	var c := Vector3(X + 0.02, g + 1.22, -15.608)
	var leaf := PackedVector2Array([v2(0.0, -0.042)])
	for i in 13:
		var a := lerpf(-1.12, 1.12, i / 12.0)
		var r := 0.074 * (1.0 - (0.42 if i == 6 else 0.0)) * (0.94 + 0.06 * sin(i * 2.7))
		leaf.append(v2(sin(a) * r, cos(a) * r - 0.030))
	k.push(Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.BACK, 0.35), c))
	k.plate("mu.#c79a34", leaf, 0.0)
	k.tube("mu.#a07c2c", PackedVector3Array([Vector3(0, -0.041, 0.001), Vector3(0.007, -0.070, 0.002), Vector3(0.020, -0.096, 0.003)]), 0.0018, 5)
	k.pop()
	for i in 5:
		var a := TAU * i / 5.0 + 0.32
		var way := Vector3(0.030 * sin(i * 2.2), -0.065 + 0.02 * cos(i * 3.1), 1.0).normalized()
		k.put(Guard._arrow(k, 0), Transform3D(Basis.looking_at(way, Vector3.UP), c + Vector3(cos(a) * 0.105, sin(a) * 0.105, 0.07)))
	k.put(Guard._arrow(k, 1), Transform3D(Basis.looking_at(Vector3(0.05, 0.10, 1.0).normalized(), Vector3.UP), Vector3(X - 0.80, g + 2.21, -15.0)))      # an old one
	k.pop()
	z.thing({"id": "guard.lane", "p": AT + c + Vector3(0, 0, -0.02), "kind": "look", "reach": 2.6})


## the captain's marrow: on straw, on a board, and a cloth over it on four canes, since it does not like the noon
static func _marrow(k: Cd, c: Vector3) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.22), c))
	k.bx("plank", -0.92, -0.05, -0.34, 0.92, 0.0, 0.34, 0.006)
	var hay: Array = []
	for i in 6:
		var row := PackedVector3Array()
		for q in 25:
			var a := TAU * q / 24.0
			var r := 1.0 - i / 5.0
			row.append(Vector3(cos(a) * 0.80 * r, 0.075 * (1.0 - r * r) + 0.010 * sin(q * 2.7 + i), sin(a) * 0.29 * r))
		hay.append(row)
	k.sheet("hay", hay, true, -1.0)
	const LONG := 0.72
	# dark, with a thin pale vein down every other rib, and none of the veins straight
	var edge := func(m: int, t: float) -> float:
		return TAU * (float(m / 2) + (0.74 if m % 2 == 1 else 0.0)) / 10.0 + 0.045 * sin(t * 11.0 + m * 2.3) + 0.022 * sin(t * 29.0 + m * 4.1)
	for m in 20:
		var rows: Array = []
		for i in 25:
			var t := i / 24.0
			var fat := 0.205 * pow(maxf(0.0, sin(PI * clampf(0.02 + 0.96 * t, 0.0, 1.0))), 0.42) * (0.86 + 0.20 * t)
			var from: float = edge.call(m, t)
			var to: float = edge.call(m + 1, t) if m < 19 else float(edge.call(0, t)) + TAU
			var row := PackedVector3Array()
			for q in 4:
				var a := lerpf(from, to, q / 3.0)
				var rr := fat * (1.0 + 0.030 * cos(a * 10.0) + 0.008 * sin(t * 9.0 + sin(a) * 3.0))
				row.append(Vector3(lerpf(-LONG, LONG, t), 0.215 + sin(a) * rr * 0.94 + 0.05 * sin(PI * t), cos(a) * rr))
			rows.append(row)
		k.sheet("food.squashg" if m % 2 == 0 else "food.marrow", rows, false, 1.0, true)
	k.tube("bark.c", PackedVector3Array([Vector3(-LONG + 0.02, 0.22, 0.0), Vector3(-LONG - 0.09, 0.26, 0.03), Vector3(-LONG - 0.16, 0.20, 0.10), Vector3(-LONG - 0.22, 0.02, 0.18)]), [0.034, 0.022, 0.018, 0.014], 8)
	for x: float in [-1.0, 1.0]:
		for w: float in [-1.0, 1.0]:
			k.tube("reedm", PackedVector3Array([Vector3(x * 0.98, -0.25, w * 0.52), Vector3(x * 0.96, 1.02, w * 0.50)]), 0.012, 6, true)
	Parts.cloth(k, "rd.madder", 2.0, 1.1, 16, 9, func(u: float, v: float) -> Vector3:
		var x := (u - 0.5) * 2.0
		var w := (v - 0.5) * 1.08
		return Vector3(x, 1.00 - 0.085 * sin(PI * u) * sin(PI * v) + 0.012 * sin(u * 17.0) * absf(v - 0.5), w), true, true)
	k.sol_box(-0.95, -0.05, -0.36, 0.95, 0.45, 0.36)
	k.pop()


# ------------------------------------------------------------------ behind the stable: what grows there. (Melons were tried first. There have been eleven, in all.)
static func _beds(z: Node3D, k: Cd) -> void:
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
		# twice as large as anywhere else, each of it: cabbages one could sit in, beans over one's head; herbs where one can get at them from the path
		var what: Array = [["cabb.vi", 1.75, 0.95], ["beans", 1.15, 0.55], ["melon", 1.5, 0.80], ["greens", 1.5, 0.62], ["cabb.bl", 1.75, 0.95], ["salvia", 1.0, 0.42], ["melon", 1.6, 0.85], ["cabb.vi", 1.7, 0.95], ["saffron", 1.0, 0.36], ["greens", 1.6, 0.66]][j]
		var gap: float = what[2]
		var across := maxi(2, roundi(2.3 / gap))
		for i in int(9.6 / gap):
			for q in across:
				var w := Z0 + 1.1 + gap * (i + 0.5 * (q % 2)) + 0.06 * sin(i * 3.1 + q)
				var e := (q + 0.5) / across * 2.4 - 1.2 + 0.05 * sin(i * 2.3 + q * 1.9)
				if j == 6 and absf(e) < 1.15 and w < Z0 + 3.3 or sin(i * 12.9 + q * 78.2 + j * 3.7) > 0.93:      # (the marrow's place; and here and there one has been picked)
					continue
				g.put(what[0], AT + Vector3(x + e, float(y0.call(x, w)) + 0.17, w), INF, float(what[1]) * (0.86 + 0.24 * absf(sin(i * 1.7 + q * 2.9))))
		if j == 6:
			_marrow(k, Vector3(x, float(y0.call(x, Z0 + 2.1)) + 0.27, Z0 + 2.1))
		k.bx("beam.k", x - 0.20, float(lev[lev.size() - 1]) - 0.10, Z0 + 0.13, x + 0.20, float(lev[lev.size() - 1]) + 0.24, Z0 + 0.17, 0.004)      # its sluice
	k.pop()
	z.thing({"id": "guard.beds", "p": AT + Vector3(3.2, 0.6, 24.0), "kind": "take", "reach": 6.0})


# ------------------------------------------------------------------ and north of the armoury, where the pikes came from
static func _bamboos(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	_sheet(k, "litt", -21.0, -39.6, 21.4, -31.8, 0.035)
	k.pop()
	var g: RefCounted = z.grow()
	var rng := RandomNumberGenerator.new()
	rng.seed = 108
	var solid: int = g.body.size()      # (a path goes through, for whoever cuts them)
	for i in 30:
		var p := v2(lerpf(-20.0, 21.0, fposmod(i * 0.6180, 1.0)), lerpf(-39.0, -32.6, fposmod(i * 0.4142, 1.0)))
		if absf(p.y + 35.8 + 0.8 * sin(p.x * 0.35)) < 1.35:
			continue
		var s := rng.randf_range(0.75, 1.25)
		if p.y < -36.4 and p.x > -23.0 and p.x < 21.0:      # (over against it stand the envoys' own walls)
			g.pressed("bamb", AT + Vector3(p.x, land(p.x, p.y) - 0.06, p.y + 0.25), Vector2(0, 1), s, 0.42, 0.12)
			continue
		g.put("bamb", AT + Vector3(p.x, land(p.x, p.y) - 0.06, p.y), INF, s)
	g.body.resize(solid)


# ------------------------------------------------------------------ what one sees of it when nobody is in
static func stand_in(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	Guard.stand_in(k)
	k.flat("adobe", Cd.rect2(-3.6, -14.6, 21.0, -1.4), YARD - 0.08, true)
	k.flat("cobb", PackedVector2Array([v2(-22.42, -13.6), v2(-18.9, -13.6), v2(-18.9, -5.0), v2(-5.0, -5.0), v2(-5.0, -1.36), v2(-21.4, -1.36), v2(-22.42, -4.0)]), -0.01, true)
	k.flat("blk", Cd.rect2(Arms.X0, Arms.Z0, Arms.X1, Arms.Z1), -0.01, true)
	k.quad("pt.#4a4236", Vector3(6.6, 0.0, 0.05), Vector3(11.2, 0.0, 0.05), Vector3(11.2, 5.2, 0.05), Vector3(6.6, 5.2, 0.05), Vector3.FORWARD)
	k.flat("cobb", Cd.rect2(21.0, -9.6, 26.4, -6.4), -0.62, true)
	k.pop()
