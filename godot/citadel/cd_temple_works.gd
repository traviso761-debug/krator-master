extends RefCounted
# THE WORKS BEHIND THE TEMPLE (cd_z_temple.gd): what the two water wheels do besides turning the Song. They grind barley and beat butter, and fill the bellows; and by the north wall stands
# the press. The Song is cut in a block of pear wood as long as a man, all its fifty-four lines, and at one pull it is on the cloth. The cloth goes up wet from the press to the beams, and
# over the poles, and hangs there, batch by batch, as it was dyed: undyed, saffron, madder, blue, green.
# A block lasts twelve years. All sixteen of them stand along the east wall, the newest by the press; from one to the next there is less on them, and on the first there is nothing.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(1.0, 0.96, 0.88)
const NORTH := Color(0.86, 0.93, 1.0)
const EVE := {"role": "eve", "by": 0.12}
const DARK := "cu.#3b3630"
const RED := "lw.#5d2f28"
const Z0 := 18.4
const Z1 := 25.2
const H := 5.6
const SHAFT := 4.4
const PX := 9.35            # the press: its screw stands here
const PZ := 19.9
const POLE := 4.86          # so high hang the poles
const BLOCKS := 16
const LIGHT := Rect2(1.20, 19.40, 4.90, 4.90)      # over the lines the roof is open, and a lid stands over the opening on posts: it keeps the rain out, and lets the wet out (cd_shell_temple.gd `_lid`)
const UNDER := 7.34         # its underside
const LONG := 2.16          # a block of the Song, and how wide
const WIDE := 0.236
## what is hung up today: [the pole's x, the dye, from z, to z, how long at the most]
const ROWS := [[2.625, "st.r", 20.7, 24.95, 1.95], [4.375, "st.y", 20.7, 24.95, 1.9], [6.125, "st.w", 20.7, 24.95, 1.95], [11.375, "st.b", 18.85, 24.9, 1.95], [12.95, "st.g", 18.85, 24.9, 1.8]]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func draw(z: Node3D, k: Cd) -> void:
	var poly := Cd.rect2(-14.0, Z0, 14.0, Z1)
	var r := {"id": "temple.mill", "poly": poly, "y": 0.0, "h": H, "c": v2(0, (Z0 + Z1) * 0.5), "b": Rect2(-14, Z0, 28, Z1 - Z0), "links": (Rooms.rec(z, "temple.mill") as Dictionary)["links"], "name": "the works"}
	var glass := func(x: float) -> Dictionary: return {"x": x, "y": 1.9, "w": 1.15, "h": 2.1, "head": "persian", "n": 8, "orders": [[0.16, 0.05, "cu.sl"]], "rev": "pt.wh", "deep": 0.55, "sill": "cu.sl", "open": true, "lamp": [NORTH, 0.75 if x > 0.0 else 0.70, 8.0, 0.6]}
	r["walls"] = Rooms.walls(z, r, {"bands": [[0.0, 0.12, DARK, 0.03], [0.12, 1.08, RED], [1.08, 1.13, "pt.#1f1914"], [1.13, 99.0, "wipes"]], "wall": [], "door": {"w": {"orders": [[0.13, 0.06, "cu.cm"]], "rev": "cu.cm"}, "g": {"orders": [[0.13, 0.06, "cu.cm"]], "rev": "cu.cm"}}},
		{"win": {3: [glass.call(0.0)], 0: [glass.call(-8.4), glass.call(8.4), glass.call(12.2)]},
		"more": {0: [{"x": 0.0, "y": SHAFT - 0.42, "w": 0.84, "h": 0.84, "head": "circle", "n": 28, "orders": [[0.07, -0.04, "brass"]], "rev": "cu.sl", "deep": 0.66, "sill": ""}],
			2: [{"x": 0.0, "y": SHAFT - 0.42, "w": 0.84, "h": 0.84, "head": "circle", "n": 28, "orders": [[0.07, -0.04, "brass"]], "rev": "cu.sl", "deep": 0.7, "sill": ""},
				{"x": 3.35, "y": 0.95, "w": 3.6, "h": 4.1, "head": "round", "n": 16, "orders": [[0.26, 0.06, "cu.cm"]], "rev": "cu.cm", "deep": 0.7, "sill": "cu.sl"},
				{"x": -3.35, "y": 0.95, "w": 3.6, "h": 4.1, "head": "round", "n": 16, "orders": [[0.26, 0.06, "cu.cm"]], "rev": "cu.cm", "deep": 0.7, "sill": "cu.sl"}]}})
	var well := Cd.rect2(LIGHT.position.x, LIGHT.position.y, LIGHT.end.x, LIGHT.end.y)
	Rooms.ceiling(z, r, poly, H, {"k": "beams", "beam": "beam.k", "board": "smok.w", "bracket": "beam.k", "gold": "beam.k", "gap": 1.75, "h": 0.30, "w": 0.22, "open": [well]})
	for q: PackedVector2Array in Rooms.cut(Cd.inset(poly, -0.52), [well]):
		(z.sh as Cd).flat("shade", q, H + 0.4, true)
	k.prism("lw.#d6cfc0", well, H, 6.52, {"top": false, "bot": false, "in": true})
	z.area(Vector3(LIGHT.get_center().x, UNDER - 0.10, LIGHT.get_center().y), Vector3(0.12, -1, 0.05), LIGHT.size.x - 1.5, LIGHT.size.y - 1.5, NORTH, 0.42, 9.0, {"role": "day", "gi": 1.4, "spec": 0.1, "shadow": true})
	# the floor, and the tail water in its channel under a grating
	for q: PackedVector2Array in Rooms.cut(poly, [Cd.rect2(-0.5, Z0 - 0.1, 0.5, Z1 + 0.1)]):
		k.flat("flag.q", q, 0.0)
	for s: float in [-1.0, 1.0]:
		k.quad("cu.sl", Vector3(s * 0.5, -0.45, Z0), Vector3(s * 0.5, -0.45, Z1), Vector3(s * 0.5, 0.0, Z1), Vector3(s * 0.5, 0.0, Z0), Vector3(-s, 0, 0))
	Flow.ribbon(k, "wa.rill", PackedVector2Array([v2(0, Z1 + 0.8), v2(0, Z0 - 1.1)]), 1.0, -0.13)
	for q in 46:
		k.bx("iron", -0.52, -0.035, Z0 + 0.11 + q * 0.146, 0.52, 0.0, Z0 + 0.15 + q * 0.146, 0.0, "bew")
	k.sol_floor(poly, 0.0)
	# the day: through the two arches at the wheels, by the door from the wood; and from the west, late, a bar of sun with flour in it
	for x: float in [-3.35, 3.35]:
		z.area(Vector3(x, 2.9, Z1 + 0.5), Vector3(0, -0.1, -1), 3.4, 3.6, DAY, 1.10, 10.0, {"role": "day", "gi": 1.3, "spec": 0.15})
	z.area(Vector3(-13.8, 2.9, r["c"].y), Vector3(1, -0.2, 0), 0.9, 1.6, DAY, 1.6, 7.0, {"role": "day", "gi": 1.2, "spec": 0.0})
	z.area(Vector3(13.8, 1.6, 24.0), Vector3(-1, -0.05, 0), 1.7, 2.6, DAY, 0.9, 8.0, {"role": "day", "gi": 1.2, "spec": 0.0})
	z.spot(Vector3(-13.6, 3.35, 21.75), Vector3(-6.6, 0.2, 23.0), Color(1.0, 0.92, 0.78), 3.4, 11.0, 7.5, {"role": "day", "fog": 5.0, "edge": 1.4, "spec": 0.0, "gi": 0.4})
	Sets.hung(z, r, "hoop", -9.2, 0.6, H - 0.02, 2.1, 0.9, 8.0, {"role": EVE})
	Sets.hung(z, r, "hoop", 8.3, -0.2, H - 0.02, 2.1, 1.1, 8.0, {"role": EVE})
	z.probe(Vector3(0, 2.8, r["c"].y), Vector3(28.0, 5.8, 7.0), {"box": true, "interior": true, "off": Vector3(-3.0, 0.4, -1.0)})
	_mill(z, k)
	_print(z, k)
	_hung(z, k)
	_rack(z, k, r)
	_breath(z, k)
	# belts from the shaft to what they drive
	var laces: Array = []
	for q: Array in [[19.9, 0.62, Vector3(-6.4, 2.6, 19.9), 0.30, 0.11], [21.2, 0.50, Vector3(-11.9, 3.1, 21.2), 0.22, 0.09], [23.6, 0.34, Vector3(CRANK.x, CRANK.y, 23.6), 0.42, 0.10]]:
		laces.append(_belt(z, k, Vector3(0, SHAFT, q[0]), q[1], q[2], q[3], q[4]))
	k.tube("iron", PackedVector3Array([Vector3(-6.4, 1.9, 20.9), Vector3(-6.4, 2.6, 20.9), Vector3(-6.4, 2.75, 20.9)]), 0.05, 10, true)
	k.tube("iron", PackedVector3Array([Vector3(-6.4, 2.6, 19.7), Vector3(-6.4, 2.6, 21.1)]), 0.045, 10, true)
	for q: Array in [[-6.4, 2.6, 19.75], [-11.9, 3.1, 21.0], [CRANK.x, CRANK.y, 23.36], [CRANK.x, CRANK.y, 23.98]]:
		k.tube("wood", PackedVector3Array([Vector3(q[0], float(q[1]) - 0.05, q[2]), Vector3(q[0], H, q[2])]), 0.05, 8)
	k.tube("iron", PackedVector3Array([Vector3(CRANK.x, CRANK.y, 23.30), Vector3(CRANK.x, CRANK.y, CRANK.z)]), 0.034, 10, true)
	var ways: Dictionary = {}
	z.tick(func(_dt: float) -> void:
		if ways.is_empty():
			ways.merge(z.get_meta("shaft", {"a": 0.0}))
		var a := float((z.get_meta("shaft", {"a": 0.0}) as Dictionary)["a"])
		for l: Dictionary in laces:
			var P: PackedVector3Array = l["p"]
			var S: PackedFloat32Array = l["s"]
			var s := fposmod(a * float(l["r"]), S[S.size() - 1])
			var i := clampi(S.bsearch(s) - 1, 0, P.size() - 2)
			var d := (P[i + 1] - P[i]).normalized()
			var n: Vector3 = (l["n"] as PackedVector3Array)[i]
			(l["node"] as Node3D).transform = Transform3D(Basis(d, n, d.cross(n)), P[i].lerp(P[i + 1], (s - S[i]) / maxf(S[i + 1] - S[i], 1e-4)) + n * 0.011))
	z.thing({"id": "temple.press", "p": Vector3(8.7, 1.35, 20.9), "kind": "use", "reach": 2.2, "act": z.get_meta("pull")})
	z.thing({"id": "temple.wipes", "p": Vector3(9.9, 1.8, 18.45), "kind": "look", "reach": 3.0})
	z.thing({"id": "temple.blocks", "p": Vector3(13.7, 1.5, 20.7), "kind": "look", "reach": 2.8})
	z.thing({"id": "temple.stones", "p": Vector3(-6.4, 1.2, 22.4), "kind": "look", "reach": 2.4})
	z.thing({"id": "temple.bellows", "p": Vector3(8.6, 1.1, 24.0), "kind": "look", "reach": 2.6})
	z.thing({"id": "temple.churns", "p": Vector3(-11.4, 1.0, 20.7), "kind": "look", "reach": 2.0})


# ------------------------------------------------------------------ barley and butter
static func _mill(z: Node3D, k: Cd) -> void:
	# two stones, a hopper over them, a chest that fills
	k.push(Transform3D(Basis.IDENTITY, Vector3(-6.4, 0, 20.9)))
	k.sb("poly", -1.35, 0.0, -1.35, 1.35, 0.62, 1.35, 0.02, "b")
	k.sb("poly", -1.05, 0.0, 1.35, 0.15, 0.31, 1.80, 0.02, "bn")
	k.lathe("cu.cm", PackedVector2Array([v2(1.02, 0.62), v2(1.05, 0.66), v2(1.05, 0.92), v2(0.99, 0.96)]), 48)
	k.lathe("wood", PackedVector2Array([v2(1.12, 0.62), v2(1.12, 0.90)]), 24)
	k.lathe("wood", PackedVector2Array([v2(1.12, 0.90), v2(1.06, 0.90)]), 24)
	k.sol_cyl(Vector3(0, 0.6, 0), 1.12, 0.75)
	for a: float in [0.6, 2.2, 3.9, 5.4]:
		k.tube("wood", PackedVector3Array([Vector3(cos(a) * 1.0, 0.9, sin(a) * 1.0), Vector3(cos(a) * 0.72, 1.62, sin(a) * 0.72)]), 0.034, 7)
	k.taper("wal.p", Cd.rect2(-0.16, -0.16, 0.16, 0.16), 1.32, Cd.rect2(-0.62, -0.62, 0.62, 0.62), 1.98, {"top": false, "bot": false})
	k.taper("wal.p", Cd.rect2(-0.13, -0.13, 0.13, 0.13), 1.34, Cd.rect2(-0.59, -0.59, 0.59, 0.59), 1.98, {"top": false, "bot": false, "in": true})
	k.band("wal.p", Cd.rect2(-0.62, -0.62, 0.62, 0.62), Cd.rect2(-0.59, -0.59, 0.59, 0.59), 1.98)
	k.flat("food.white", Cd.rect2(-0.49, -0.49, 0.49, 0.49), 1.84)
	k.tube("mu.cm", PackedVector3Array([Vector3(1.0, 0.84, 0.35), Vector3(1.30, 0.74, 0.5), Vector3(1.52, 0.50, 0.62), Vector3(1.60, 0.42, 0.66)]), [0.13, 0.12, 0.10, 0.10], 9)
	k.sb("wal.p", 1.42, 0.0, 0.2, 2.30, 0.46, 1.12, 0.012, "bt")
	var heap: Array = []      # (it falls from the sleeve, and lies as it falls)
	for a in 11:
		var row := PackedVector3Array()
		for b in 13:
			var x := lerpf(1.45, 2.27, b / 12.0)
			var y := lerpf(0.23, 1.09, a / 10.0)
			row.append(Vector3(x, 0.27 + 0.21 * exp(-v2(x - 1.62, y - 0.66).length() * 3.2), y))
		heap.append(row)
	k.sheet("food.white", heap, false, -1.0)
	k.pop()
	var stone := Cd.new()
	stone.lathe("cu.gy", PackedVector2Array([v2(0.98, 0.0), v2(1.0, 0.04), v2(1.0, 0.26), v2(0.96, 0.30), v2(0.26, 0.33), v2(0.22, 0.30), v2(0.22, 0.1)]), 48)
	stone.tube("iron", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0, 0.42, 0)]), 0.05, 10, true)
	stone.bx("iron", -0.30, 0.28, -0.045, 0.30, 0.345, 0.045, 0.01)
	var runner: Node3D = z.mover("Runner", stone, Transform3D(Basis.IDENTITY, Vector3(-6.4, 0.965, 20.9)))
	z.hears("mill", Vector3(-6.4, 1.0, 20.9), 52.0, {"here": true, "pitch": 1.42})
	# butter: three churns in a row, their staffs going up and down on one crank
	var staffs: Array = []
	for j in 3:
		var c := Vector3(-11.9, 0, 19.7 + 1.05 * j)
		k.push(Transform3D(Basis.IDENTITY, c))
		k.lathe("wal.p", PackedVector2Array([v2(0.26, 0.0), v2(0.27, 0.02), v2(0.21, 1.05), v2(0.235, 1.09), v2(0.19, 1.10), v2(0.05, 1.10)]), 20)
		for y: float in [0.10, 0.42, 0.74, 1.0]:
			var rr := 0.27 - 0.06 * y
			k.lathe("iron", PackedVector2Array([v2(rr, y - 0.022), v2(rr + 0.010, y - 0.018), v2(rr + 0.010, y + 0.018), v2(rr, y + 0.022)]), 24)
		k.sol_cyl(Vector3.ZERO, 0.28, 1.1)
		k.pop()
		var s := Cd.new()
		s.tube("wood", PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 1.25, 0)]), 0.028, 8, true)
		s.tube("wood", PackedVector3Array([Vector3(-0.17, 1.14, 0), Vector3(0.17, 1.14, 0)]), 0.022, 7, true)
		staffs.append(z.mover("Churn%d" % j, s, Transform3D(Basis.IDENTITY, c + Vector3(0, 1.3, 0))))
	k.bx("wood", -12.05, 3.0, 18.45, -11.75, 3.2, 22.6, 0.01)
	for j in 3:
		k.put(Parts.jar(k, 0.42, "terr", "terr"), Transform3D(Basis.IDENTITY, Vector3(-13.4, 0.0, 19.4 + 0.62 * j)))
	k.put(table(k, 1.30, 0.62), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-13.42, 0.0, 22.7)))
	k.sol_box(-13.75, 0.0, 22.0, -13.1, 0.80, 23.4)
	k.put(Shed.basket(k, "bread", 0.20), Transform3D(Basis.IDENTITY, Vector3(-13.40, 0.80, 22.4)))
	for q: Array in [[-13.42, 22.95, 0.10], [-13.50, 23.18, 0.085]]:      # butter, beaten and shaped
		k.lathe_at("food.butter", v2(q[0], q[1]), PackedVector2Array([v2(q[2], 0.80), v2(float(q[2]) * 1.04, 0.83), v2(float(q[2]) * 0.8, 0.88), v2(0.0, 0.90)]), 18)
	k.put(stool(k), Transform3D(Basis(Vector3.UP, 0.4), Vector3(-4.4, 0.0, 20.2)))
	# the store: what is in the sacks is what there is
	for q: Array in [[-9.05, 24.70, 0.1, 0], [-9.80, 24.72, -1.2, 0], [-10.55, 24.68, 2.3, 0], [-11.30, 24.72, 0.7, 0], [-9.40, 24.06, 2.5, 2], [-10.95, 23.96, 0.25, 1]]:
		k.put(Shed.sack(k, q[3]), Transform3D(Basis(Vector3.UP, float(q[2])), Vector3(q[0], 0.0, q[1])))
	k.sol_box(-11.62, 0.0, 23.78, -8.74, 0.72, 25.02)
	z.prop("xanadu_works_weigh_scale", Vector3(-12.75, 0.0, 24.7), PI, 1.0, {"lacquer": "wal", "gold": "brass", "cr": "br", "wood": "wal"})
	z.tick(func(_dt: float) -> void:
		var a := float((z.get_meta("shaft", {"a": 0.0}) as Dictionary)["a"])
		runner.rotation.y = -a * 2.0
		for j in 3:
			(staffs[j] as Node3D).position.y = 1.3 + 0.24 * sin(a * 2.2 + TAU * j / 3.0))


## three boards on two trestles, its top at .80
static func table(k: Cd, w: float, d: float, top := "scrub") -> String:
	var nm := "worktable_%d_%d_%s" % [int(w * 100), int(d * 100), top]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	for s: float in [-1.0, 1.0]:
		var x := s * (w * 0.5 - 0.22)
		p.bx("oak", x - 0.035, 0.69, -d * 0.44, x + 0.035, 0.765, d * 0.44, 0.006)
		for e: float in [-1.0, 1.0]:
			p.tube("oak", PackedVector3Array([Vector3(x - s * 0.05, 0.0, e * d * 0.47), Vector3(x, 0.71, e * d * 0.24)]), 0.028, 8, true)
		p.tube("oak", PackedVector3Array([Vector3(x - s * 0.03, 0.26, -d * 0.39), Vector3(x - s * 0.03, 0.26, d * 0.39)]), 0.018, 7, true)
	for i in 3:
		p.bx(top, -w * 0.5 + 0.02 * (i % 2), 0.765, -d * 0.5 + d / 3.0 * i, w * 0.5 - 0.015 * ((i + 1) % 2), 0.80, -d * 0.5 + d / 3.0 * (i + 1) - 0.004, 0.004)
	return nm


## a slab with three legs
static func stool(k: Cd) -> String:
	var nm := "workstool"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe("scrub", PackedVector2Array([v2(0.0, 0.385), v2(0.155, 0.385), v2(0.170, 0.395), v2(0.172, 0.425), v2(0.160, 0.438), v2(0.0, 0.430)]), 20)
	for j in 3:
		var a := TAU * j / 3.0 + 0.3
		p.tube("oak", PackedVector3Array([Vector3(cos(a) * 0.21, 0.0, sin(a) * 0.21), Vector3(cos(a) * 0.09, 0.39, sin(a) * 0.09)]), 0.019, 7, true)
	p.sol_cyl(Vector3.ZERO, 0.17, 0.43)
	return nm


# ------------------------------------------------------------------ the press
## the stuffs of a batch: cotton in one dye, on it the block's fifty-four lines, one under the other
static func dyes(z: Node3D) -> void:
	for q: Array in [["st.w", "c9bfa9"], ["st.y", "b98428"], ["st.r", "7d2a22"], ["st.b", "3d5c8e"], ["st.g", "4d7150"]]:
		z.mats.call("like", q[0], "flag.c", {"tint": q[1], "metres": true, "size": Vector2(0.28, 40.0), "edge": Vector4(0.024, 0.03, 0.022, 0.02), "pitch": 0.0392, "high": 0.0255, "alike": 3.0, "tile": 0.7})


static func _print(z: Node3D, k: Cd) -> void:
	dyes(z)
	var W := "wal.p"
	k.push(Transform3D(Basis.IDENTITY, Vector3(PX, 0, PZ)))
	# four posts on two sledges, two beams over them, and across those the head with the nut in it
	for s: float in [-1.0, 1.0]:
		k.sb("beam", s * 1.20 - 0.12, 0.0, -0.86, s * 1.20 + 0.12, 0.20, 0.86, 0.02, "b")
		for e: float in [-1.0, 1.0]:
			k.sb("beam", s * 1.20 - 0.095, 0.20, e * 0.56 - 0.095, s * 1.20 + 0.095, 2.24, e * 0.56 + 0.095, 0.02, "tb")
			k.tube("beam", PackedVector3Array([Vector3(s * 1.20, 0.18, e * 0.82), Vector3(s * 1.20, 0.80, e * 0.62)]), 0.045, 8)
		k.bx("beam", s * 1.20 - 0.08, 0.44, -0.47, s * 1.20 + 0.08, 0.60, 0.47, 0.012, "ns")
	for e: float in [-1.0, 1.0]:
		k.bx("beam", -1.52, 2.24, e * 0.56 - 0.11, 1.52, 2.50, e * 0.56 + 0.11, 0.02)
		for s: float in [-1.0, 1.0]:      # their ends cut in three steps
			for t in 2:
				k.bx("beam", minf(s * 1.52, s * (1.62 + 0.10 * t)), 2.32 + 0.07 * t, e * 0.56 - 0.11, maxf(s * 1.52, s * (1.62 + 0.10 * t)), 2.50, e * 0.56 + 0.11, 0.012)
		for x: float in [-1.20, 1.20]:
			k.bx("iron", x - 0.115, 2.10, e * 0.56 + e * 0.100, x + 0.115, 2.16, e * 0.56 + e * 0.104, 0.0)
	k.bx("beam", -0.24, 2.50, -0.74, 0.24, 2.78, 0.74, 0.025)
	k.bx("beam", -0.20, 2.10, -0.62, 0.20, 2.24, 0.62, 0.02)
	for y: float in [2.055, 2.785]:
		k.lathe("iron", PackedVector2Array([v2(0.0, y), v2(0.15, y), v2(0.155, y + 0.012), v2(0.15, y + 0.03), v2(0.09, y + 0.03)]), 24)
	# the bed, five paces long: under the press and out at its right side, so that the block can be drawn from under it and inked
	for e: float in [-1.0, 1.0]:
		k.bx(W, -1.78, 0.60, e * 0.25 - 0.055, 3.55, 0.74, e * 0.25 + 0.055, 0.01)
		k.bx("iron", -1.70, 0.74, e * 0.25 - 0.014, 3.48, 0.75, e * 0.25 + 0.014, 0.0)
	for x: float in [2.35, 3.38]:
		for e: float in [-1.0, 1.0]:
			k.bx(W, x - 0.05, 0.0, e * 0.25 - 0.05, x + 0.05, 0.60, e * 0.25 + 0.05, 0.01, "tb")
		k.bx(W, x - 0.03, 0.14, -0.20, x + 0.03, 0.22, 0.20, 0.0, "ns")
	k.sol_box(-1.8, 0.0, -0.34, 3.56, 0.86, 0.34)
	for s: float in [-1.0, 1.0]:
		k.sol_box(s * 1.2 - 0.12, 0.0, -0.66, s * 1.2 + 0.12, 2.3, 0.66)
	# the block on its carriage, drawn out and wet with ink; it is cut the wrong way round
	k.bx(W, 1.30, 0.75, -0.30, 3.50, 0.80, 0.30, 0.008)
	for e: float in [-1.0, 1.0]:
		k.bx(W, 1.30, 0.80, e * 0.155 - 0.020, 3.50, 0.835, e * 0.155 + 0.020, 0.004, "b")
	k.put(block(z, k, 0), Transform3D(Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)), Vector3(3.48, 0.802, 0.0)))
	k.tube("iron", Cd.bend(PackedVector3Array([Vector3(3.50, 0.775, -0.12), Vector3(3.62, 0.775, -0.12), Vector3(3.62, 0.775, 0.12), Vector3(3.50, 0.775, 0.12)]), 0.04, 5), 0.012, 8)
	# cloth: the bolt on the frame, down over a roller, under the plate; and out on the other side, with the Song on it
	for e: float in [-1.0, 1.0]:
		k.bx("iron", 1.60, 2.50, e * 0.23 - 0.012, 1.66, 2.86, e * 0.23 + 0.012, 0.0)
	k.tube("wood", PackedVector3Array([Vector3(1.63, 2.80, -0.30), Vector3(1.63, 2.80, 0.30)]), 0.020, 8, true)
	k.tube("mu.cm", PackedVector3Array([Vector3(1.63, 2.80, -0.145), Vector3(1.63, 2.80, 0.145)]), 0.125, 26, true)
	for q: Array in [[1.27, 0.985], [-1.66, 0.955]]:
		k.tube(W, PackedVector3Array([Vector3(q[0], q[1], -0.20), Vector3(q[0], q[1], 0.20)]), 0.030, 12, true)
		for e: float in [-1.0, 1.0]:
			k.bx("iron", float(q[0]) - 0.012, 0.74, e * 0.215 - 0.008, float(q[0]) + 0.012, float(q[1]) + 0.03, e * 0.215 + 0.008, 0.0)
	_run(k, "mu.cm", PackedVector3Array([Vector3(1.505, 2.80, 0), Vector3(1.47, 2.2, 0), Vector3(1.36, 1.4, 0), Vector3(1.29, 1.018, 0), Vector3(1.24, 0.925, 0), Vector3(0.9, 0.918, 0), Vector3(0.0, 0.918, 0)]))
	k.pop()
	# the wet length: up to the first pole, and from pole to pole in loops
	var l := PackedVector3Array([Vector3(PX, 0.918, PZ), Vector3(PX - 1.60, 0.922, PZ), Vector3(PX - 1.688, 0.972, PZ), Vector3(PX - 1.75, 1.10, PZ)])
	var from := Vector3(PX - 1.75, 1.10, PZ)
	var xs := [6.125, 4.375, 2.625, 0.875]
	for j in range(1, 9):
		var t := j / 8.0
		l.append(from.lerp(Vector3(6.165, POLE, PZ), t) + Vector3(0.10 * sin(PI * t), 0, 0))
	for i in 3:
		var low: float = [3.02, 2.86, 3.10][i]
		for j in range(0, 17):
			var t := j / 16.0
			var x := lerpf(float(xs[i]) - 0.035, float(xs[i + 1]) + 0.035, 0.5 - 0.5 * cos(PI * t))
			l.append(Vector3(x, POLE + 0.02 - (POLE - low) * pow(sin(PI * t), 0.75), PZ))
	for j in range(1, 6):
		l.append(Vector3(0.84 - 0.02 * sin(j * 1.0), POLE - 0.36 * j, PZ))
	_run(k, "st.w", l)
	for x: float in xs:
		_pole(k, x, PZ - 0.55, PZ + 0.55)
	# the screw with its bar, and the plate that hangs from it
	var bar := Cd.new()
	bar.lathe(W, PackedVector2Array([v2(0.0, -0.42), v2(0.075, -0.42), v2(0.075, -0.19), v2(0.13, -0.17), v2(0.145, -0.08), v2(0.145, 0.08), v2(0.13, 0.17), v2(0.085, 0.20)]), 22)
	for i in 26:      # its thread
		var y := 0.24 + 0.050 * i
		bar.lathe("maho", PackedVector2Array([v2(0.076, y - 0.025), v2(0.092, y - 0.006), v2(0.092, y + 0.006), v2(0.076, y + 0.025)]), 18)
	bar.lathe("iron", PackedVector2Array([v2(0.076, 1.52), v2(0.080, 1.56), v2(0.0, 1.57)]), 18)
	for y: float in [-0.10, 0.10]:
		bar.lathe("iron", PackedVector2Array([v2(0.144, y - 0.016), v2(0.150, y - 0.012), v2(0.150, y + 0.012), v2(0.144, y + 0.016)]), 24)
	bar.tube("iron", PackedVector3Array([Vector3(0, 0, -0.24), Vector3(0, 0, 1.0)]), 0.021, 10, true)
	bar.tube("wal.o", PackedVector3Array([Vector3(0, 0, 0.86), Vector3(0, 0, 0.92), Vector3(0, 0, 1.30), Vector3(0, 0, 1.42), Vector3(0, 0, 1.45)]), [0.026, 0.031, 0.027, 0.033, 0.020], 12, true)
	var plate := Cd.new()
	plate.bx(W, -1.08, 0.0, -0.24, 1.08, 0.11, 0.24, 0.012)
	for e: float in [-1.0, 1.0]:
		plate.bx(W, -1.00, 0.11, e * 0.15 - 0.045, 1.00, 0.19, e * 0.15 + 0.045, 0.012, "b")
	plate.bx(W, -0.20, 0.11, -0.22, 0.20, 0.23, 0.22, 0.012, "b")
	plate.lathe("iron", PackedVector2Array([v2(0.13, 0.23), v2(0.13, 0.255), v2(0.08, 0.262), v2(0.08, 0.30)]), 20)
	for x: float in [-0.72, 0.72]:
		plate.bx("iron", x - 0.030, 0.0, -0.246, x + 0.030, 0.192, -0.240, 0.0)
		plate.bx("iron", x - 0.030, 0.0, 0.240, x + 0.030, 0.192, 0.246, 0.0)
	const REST := -0.52
	var y0 := 0.955
	var Bar: Node3D = z.mover("PressBar", bar, Transform3D(Basis(Vector3.UP, REST), Vector3(PX, y0 + 0.72, PZ)))
	var Plate: Node3D = z.mover("PressPlate", plate, Transform3D(Basis.IDENTITY, Vector3(PX, y0, PZ)))
	var st := {"t": -1.0}
	z.set_meta("pull", func() -> void:
		if float(st["t"]) < 0.0:
			st["t"] = 0.0)
	z.tick(func(dt: float) -> void:
		var t := float(st["t"])
		if t < 0.0:
			return
		t += dt
		var q := smoothstep(0.0, 1.5, t) - smoothstep(2.0, 3.2, t)
		st["t"] = t if t < 3.2 else -1.0
		Bar.transform = Transform3D(Basis(Vector3.UP, REST + 1.15 * q), Vector3(PX, y0 + 0.72 - 0.034 * q, PZ))
		Plate.position.y = y0 - 0.034 * q)
	# --- the ink: three sorts, on a slab of slate; what is used to put it on; and the wall is near
	k.push(Transform3D(Basis.IDENTITY, Vector3(12.25, 0.0, 18.78)))
	k.put(table(k, 1.9, 0.60, "scrub.d"), Transform3D.IDENTITY)
	k.sol_box(-0.95, 0.0, -0.32, 0.95, 0.80, 0.32)
	k.bx("cu.bk", -0.72, 0.80, -0.22, 0.20, 0.832, 0.24, 0.006, "b")
	for q: Array in [[-0.50, 0.02, 0.125, "lacq.k"], [-0.20, -0.06, 0.095, "lq.#5a1512"], [0.05, 0.08, 0.085, "lq.#16264f"]]:
		var o := PackedVector2Array()
		for i in 26:
			var a := TAU * i / 26.0
			o.append(v2(float(q[0]) + cos(a) * float(q[2]) * (1.0 + 0.16 * sin(a * 3.0 + float(q[0]) * 9.0) + 0.07 * sin(a * 7.0)), float(q[1]) + sin(a) * float(q[2]) * (0.86 + 0.12 * cos(a * 2.0))))
		k.flat(str(q[3]), o, 0.8335)
	for q: Array in [[-0.38, 0.17, 0.5, "le.#241a14"], [-0.08, 0.14, 2.2, "le.#4a1d18"]]:
		k.put(_dabber(k, q[3]), Transform3D(Basis(Vector3.UP, float(q[2])) * Basis(Vector3.RIGHT, 1.32), Vector3(q[0], 0.832 + 0.058, q[1])))
	for q: Array in [[0.42, -0.10, 0.19, "terr"], [0.62, 0.02, 0.15, "cu.#3b3630"], [0.80, -0.12, 0.17, "terr"]]:
		k.put(Parts.jar(k, q[2], q[3], q[3]), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.80, q[1])))
	for i in 5:      # brushes, in one that has lost its neck
		var a := i * 1.3
		k.tube("wood", PackedVector3Array([Vector3(0.62 + 0.02 * cos(a), 0.86, 0.02 + 0.02 * sin(a)), Vector3(0.62 + 0.075 * cos(a), 1.12 + 0.03 * sin(i * 2.0), 0.02 + 0.06 * sin(a))]), 0.0055, 5, true)
	k.pop()
	# --- and the long table where the dry ones are taken down to, and folded
	k.push(Transform3D(Basis.IDENTITY, Vector3(5.0, 0.0, 18.86)))
	k.put(table(k, 3.0, 0.72), Transform3D.IDENTITY)
	k.sol_box(-1.5, 0.0, -0.38, 1.5, 0.80, 0.38)
	var rng := RandomNumberGenerator.new()
	rng.seed = 54
	for i in 6:
		var key: String = ["st.r", "st.y", "st.w", "st.b", "st.g", "st.w"][i]
		var n: int = [11, 8, 13, 6, 9, 3][i]
		for j in n:
			k.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.07, 0.07)), Vector3(-1.22 + 0.40 * i, 0.80 + 0.021 * j, -0.10 + rng.randf_range(-0.012, 0.012))))
			k.bx(key, -0.14, 0.0, -0.17, 0.14, 0.0205, 0.17, 0.006, "b")
			k.pop()
	_run(k, "st.w", PackedVector3Array([Vector3(1.38, 0.803, -0.16), Vector3(1.38, 0.806, 0.10), Vector3(1.38, 0.804, 0.33), Vector3(1.38, 0.775, 0.375), Vector3(1.38, 0.55, 0.385), Vector3(1.38, 0.28, 0.372)]), Vector3.RIGHT)
	for s: float in [-1.0, 1.0]:      # shears
		k.push(Transform3D(Basis(Vector3.UP, 0.9 + s * 0.13), Vector3(0.98, 0.804, 0.20)))
		k.bx("steel", -0.008, 0.0, -0.02, 0.008, 0.004, 0.17, 0.0)
		k.tube("iron", PackedVector3Array([Vector3(0, 0.003, 0.0), Vector3(-s * 0.012, 0.003, -0.08), Vector3(-s * 0.020, 0.003, -0.13)]), 0.0045, 6)
		k.pop()
	k.pop()
	k.put(stool(k), Transform3D(Basis(Vector3.UP, 1.1), Vector3(6.75, 0.0, 19.25)))


## a length of cloth, `WIDE` and a bit, along a line; `side`: which way its breadth lies
static func _run(k: Cd, key: String, l: PackedVector3Array, side := Vector3.BACK) -> void:
	var rows: Array = []
	for p in l:
		rows.append(PackedVector3Array([p + side * 0.14, p + side * 0.05, p - side * 0.05, p - side * 0.14]))
	k.sheet(key, rows, false, 1.0, true)


static func _pole(k: Cd, x: float, a: float, b: float) -> void:
	k.tube("bamb", PackedVector3Array([Vector3(x, POLE, a), Vector3(x, POLE - 0.012, (a + b) * 0.5), Vector3(x, POLE, b)]), 0.019, 8, true)
	var n := maxi(2, roundi((b - a) / 2.2) + 1)
	for j in n:
		var w := lerpf(a + 0.12, b - 0.12, float(j) / (n - 1))
		k.tube("rope", PackedVector3Array([Vector3(x, POLE - 0.03, w), Vector3(x, H, w)]), 0.006, 4)


## a hand's breadth of leather over wool, with a knob to hold it by: what puts the ink on
static func _dabber(k: Cd, key: String) -> String:
	var nm := "dabber_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 20.0)
	p.lathe(key, PackedVector2Array([v2(0.0, -0.060), v2(0.035, -0.055), v2(0.058, -0.030), v2(0.060, 0.0), v2(0.045, 0.028), v2(0.018, 0.045)]), 18)
	p.lathe("wal.o", PackedVector2Array([v2(0.018, 0.040), v2(0.015, 0.075), v2(0.024, 0.105), v2(0.020, 0.130), v2(0.0, 0.138)]), 14)
	return nm


# ------------------------------------------------------------------ what hangs there
## one of them as it hangs: a long strip, its foot curling a little to one side or the other
static func strip(k: Cd, key: String, c: int, L: float) -> String:
	var nm := "strip_%s_%d_%d" % [key, c, int(L * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 80.0)
	var rows: Array = []
	for j in 11:
		var t := j / 10.0
		var bow := 0.018 * sin(t * 6.0 + c * 1.9) + 0.055 * pow(t, 2.5) * sin(c * 2.4 + 0.6)
		var row := PackedVector3Array()
		var tw: float = [0.10, 0.62, -0.85, 0.34, -0.46][c % 5] * t * t      # (each has turned a little on its way down)
		for i in 5:
			var u := i / 4.0
			var o := lerpf(-0.14, 0.14, u) * (1.0 - 0.05 * t)
			row.append(Vector3(o * cos(tw) + 0.02 * t * sin(c * 3.1), 0.012 - L * t, bow + o * sin(tw) + 0.020 * sin(PI * u) * t * (1.0 if c % 2 == 0 else -1.0) + 0.016 * (u - 0.5) * t * sin(c * 5.0)))
		rows.append(row)
	p.sheet(key, rows, false, 1.0, true)
	return nm


static func _hung(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 194
	for q: Array in ROWS:
		var x: float = q[0]
		_pole(k, x, float(q[2]) - 0.12, float(q[3]) + 0.10)
		var n := floori((float(q[3]) - float(q[2])) / 0.335) + 1
		for j in n:
			var w: float = float(q[2]) + 0.14 + 0.335 * j + rng.randf_range(-0.015, 0.015)
			if w > float(q[3]) or rng.randf() < (0.05 if x < 8.7 else 0.20):
				continue
			if x < 8.7 and absf(w - 23.6) < 0.32:      # (the belt goes there)
				continue
			var L: float = float(q[4]) * ([1.0, 0.86, 0.94, 0.80, 0.98, 0.90] if x < 8.7 else [1.0, 0.62, 0.94, 0.80, 0.70, 0.90])[rng.randi() % 6]
			if x > 12.0 and w > 22.7:      # (and there one comes in)
				L = 1.45
			k.put(strip(k, q[1], rng.randi() % 5, snappedf(L, 0.05)), Transform3D(Basis(Vector3.UP, PI * 0.5 + rng.randf_range(-0.10, 0.10) * (1.0 if x < 8.7 else 4.0)), Vector3(x, POLE, w)))


# ------------------------------------------------------------------ the sixteen
## block j: 0 is the one in use, 15 the first that ever was. It stands on its foot, its face to +z, and is written from right to left, as such things are
static func block(z: Node3D, k: Cd, j: int) -> String:
	var nm := "songblock_%d" % j
	if k.has_part(nm):
		return nm
	var t := pow(j / float(BLOCKS - 1), 0.8)
	var ground := (Color("5b4b3d").lerp(Color("b59c7d"), pow(t, 1.1)) if j > 0 else Color("4d4034")).srgb_to_linear()      # (black pear wood that comes back, the more of it is worn away)
	var a: Color = z.mats.call("avg", "wood.timber")
	var by := 1.0 / maxf(0.02, a.r * 0.2126 + a.g * 0.7152 + a.b * 0.0722)
	z.mats.call("like", "bl.%d" % j, "flag.c", {"lib": "wood.timber", "tint": Vector3(ground.r, ground.g, ground.b) * by, "gi": ground, "metres": true, "size": Vector2(WIDE, LONG), "edge": Vector4(0.014, 0.022, 0.013, 0.020), "pitch": 0.0392, "high": 0.0265, "alike": 3.0, "tile": 1.3,
		"ink_k": 1.0 - smoothstep(0.05, 0.92, t), "spec": 0.42 if j < 2 else 0.30, "rough": 0.34 if j == 0 else lerpf(0.72, 0.36, t)})
	var p := k.piece(nm, 60.0)
	var h := WIDE * 0.5
	p.bx("wal.o", -h, 0.0, 0.0, h, LONG, 0.052, 0.004, "s")
	# its face. (u from the right to the left: what is cut is what the cloth will read)
	_face(p, "bl.%d" % j, h, LONG, 0.0525)
	# a grip at each end, cut out of the same piece
	for e: float in [0.0, LONG]:
		p.bx("wal.o", -0.055, e - 0.055, 0.010, 0.055, e + 0.055, 0.042, 0.012)
	return nm


static func _face(p: Cd, key: String, h: float, L: float, w: float) -> void:
	var b := p.buf(key)
	var base := b.v.size()
	var n := (p.xf.basis * Vector3.BACK).normalized()
	var t := (p.xf.basis * Vector3.LEFT).normalized()
	for q: Array in [[-h, 0.0], [h, 0.0], [h, L], [-h, L]]:
		b.v.append(p.xf * Vector3(q[0], q[1], w))
		b.n.append(n)
		b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
		b.u.append(v2(h - float(q[0]), float(q[1]) - L))
	b.i.append_array(PackedInt32Array([base, base + 2, base + 1, base, base + 3, base + 2]))


static func _rack(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 1, func(L: float) -> void:
		var x0 := -L * 0.5 + 0.18
		var step := 0.262
		var x1 := x0 + step * BLOCKS + 0.04
		k.bx("oak", x0 - 0.06, 0.0, 0.0, x1 + 0.06, 0.16, 0.34, 0.01, "bn")
		k.bx("oak", x0 - 0.06, 0.16, 0.27, x1 + 0.06, 0.225, 0.31, 0.006, "b")
		k.bx("oak", x0 - 0.06, 1.70, 0.0, x1 + 0.06, 1.80, 0.10, 0.006, "n")
		for x: float in [x0 - 0.06, x1 + 0.02]:
			k.bx("oak", x, 0.16, 0.0, x + 0.04, 2.60, 0.10, 0.006, "nb")
		for j in BLOCKS - 1:      # (number nought is in the press; its place is free)
			var x := x0 + step * (j + 1.5) + 0.02
			k.put(block(z, k, j + 1), Transform3D(Basis(Vector3.RIGHT, -0.066 - 0.004 * sin(j * 2.3)) * Basis(Vector3.BACK, 0.006 * sin(j * 3.7)), Vector3(x, 0.225, 0.205)))
		k.sol_box(x0 - 0.06, 0.0, 0.0, x1 + 0.06, 2.4, 0.33))


# ------------------------------------------------------------------ breath
## two bellows as long as a bed, one behind the other along the wall to the wheels. A belt from the shaft turns a crank, the crank rocks a beam, and the beam draws up the one while
## it lets the other down; what they blow goes up the wall in copper and out over the works' roof to the four mouths of the temple
const ROCK := Vector3(8.57, 2.05, 24.50)      # what the beam rocks on
const CRANK := Vector3(9.25, 2.75, 24.36)     # what turns the crank
const THROW := 0.148
const ARM := 0.68                             # so far from the middle of the beam the crank takes hold of it, by a rod so long
const ROD := 0.70
const REACH := 1.30                           # half the beam: at either end hangs a bellows


static func _breath(z: Node3D, k: Cd) -> void:
	var lungs: Array = []
	for j in 2:
		var b := Cd.new()
		_bellows(b)
		var x := 6.90 + 2.60 * j
		lungs.append(z.mover("Bellows%d" % j, b, Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * 0.92), Vector3(x, 0.42, 24.5))))
		for s: float in [-0.30, 0.30]:
			k.bx("wood", x - 1.02, 0.0, 24.42 + s, x + 1.02, 0.42, 24.58 + s, 0.01, "b")
		for s: float in [-0.80, 0.80]:
			k.bx("wood", x + s - 0.05, 0.10, 24.14, x + s + 0.05, 0.22, 24.86, 0.008)
		k.sol_box(x - 1.16, 0.0, 24.02, x + 1.16, 1.25, 24.98)
	k.tube("copp.o", Cd.bend(PackedVector3Array([Vector3(5.82, 0.50, 24.5), Vector3(5.53, 0.50, 24.5), Vector3(5.53, 0.50, 25.06), Vector3(8.2, 0.50, 25.06)]), 0.16, 6), 0.060, 12)
	k.tube("copp.o", Cd.bend(PackedVector3Array([Vector3(8.44, 0.50, 24.5), Vector3(8.2, 0.50, 24.5), Vector3(8.2, 0.50, 25.03)]), 0.16, 6), 0.060, 12)
	k.tube("copp.o", Cd.bend(PackedVector3Array([Vector3(8.2, 0.34, 25.03), Vector3(8.2, 5.0, 25.03), Vector3(7.4, 5.0, 24.1), Vector3(7.4, 5.0, 18.3)]), 0.35, 8), 0.105, 16)
	for y: float in [0.60, 1.9, 3.3, 4.45]:
		k.lathe_at("brass", v2(8.2, 25.03), PackedVector2Array([v2(0.104, y), v2(0.132, y + 0.01), v2(0.132, y + 0.05), v2(0.104, y + 0.06)]), 18)
	for y: float in [1.45, 3.85]:      # (held to the wall, and to the beams)
		k.tube("iron", PackedVector3Array([Vector3(8.06, y, 25.19), Vector3(8.06, y, 25.03), Vector3(8.11, y, 24.945), Vector3(8.2, y, 24.915), Vector3(8.29, y, 24.945), Vector3(8.34, y, 25.03), Vector3(8.34, y, 25.19)]), 0.010, 6)
	k.bx("cu.gy", 7.99, 0.0, 24.99, 8.41, 0.36, 25.2, 0.015, "b")
	for w: float in [20.33, 23.2]:
		k.bx("iron", 7.55, 5.10, w - 0.03, 7.60, H, w + 0.03, 0.0, "tb")
		k.tube("iron", PackedVector3Array([Vector3(7.255, 5.0, w), Vector3(7.30, 4.895, w), Vector3(7.4, 4.87, w), Vector3(7.50, 4.895, w), Vector3(7.575, 5.0, w), Vector3(7.575, 5.14, w)]), 0.013, 6)
	# the post the beam rocks on, an iron pin from it to the wall
	k.bx("beam", ROCK.x - 0.08, 0.10, 23.76, ROCK.x + 0.08, 2.30, 23.92, 0.012, "b")
	k.bx("beam", ROCK.x - 0.48, 0.0, 23.74, ROCK.x + 0.48, 0.11, 23.94, 0.012, "b")
	for s: float in [-1.0, 1.0]:
		k.tube("wood", PackedVector3Array([Vector3(ROCK.x + s * 0.42, 0.08, 23.84), Vector3(ROCK.x + s * 0.06, 0.92, 23.84)]), 0.034, 7)
	k.tube("iron", PackedVector3Array([Vector3(ROCK.x, ROCK.y, 23.70), Vector3(ROCK.x, ROCK.y, 25.2)]), 0.030, 10, true)
	k.bx("iron", ROCK.x - 0.10, ROCK.y - 0.14, 25.16, ROCK.x + 0.10, ROCK.y + 0.14, 25.2, 0.006, "s")
	k.sol_box(ROCK.x - 0.12, 0.0, 23.72, ROCK.x + 0.12, 2.3, 23.96)
	var rocker: Node3D = z.mover("BlowBeam", _lying(), Transform3D(Basis.IDENTITY, ROCK))
	var q := Cd.new()
	q.lathe_z("iron", Vector3(0, 0, -0.02), 0.055, 0.045, 14)
	q.bx("iron", -0.04, -0.028, 0.0, THROW + 0.03, 0.028, 0.022, 0.004)
	q.tube("brass", PackedVector3Array([Vector3(THROW, 0, 0.0), Vector3(THROW, 0, 0.085)]), 0.014, 8, true)
	var crank: Node3D = z.mover("BlowCrank", q, Transform3D(Basis.IDENTITY, CRANK))
	var rods: Array = []
	for l: float in [ROD, 0.86, 0.86]:
		var r := Cd.new()
		r.bx("iron", -0.013, -l + 0.02, -0.006, 0.013, -0.02, 0.006, 0.0)
		for y: float in [0.0, -l]:
			r.lathe_z("iron", Vector3(0, y, -0.010), 0.030, 0.020, 12, true)
		rods.append(z.mover("BlowRod%d" % rods.size(), r, Transform3D(Basis.IDENTITY, ROCK)))
	z.tick(func(_dt: float) -> void:
		var a := float((z.get_meta("shaft", {"a": 0.0}) as Dictionary)["a"]) * 0.34 / 0.42
		crank.rotation.z = a
		var pin := Vector2(CRANK.x + THROW * cos(a), CRANK.y + THROW * sin(a))
		var c := Vector2(ROCK.x, ROCK.y)
		var d := pin - c
		var l := d.length()
		var along := (ARM * ARM - ROD * ROD + l * l) / (2.0 * l)
		var u := d / l
		var hold := c + u * along + Vector2(u.y, -u.x) * sqrt(maxf(0.0, ARM * ARM - along * along))
		var tilt := atan2(hold.y - c.y, hold.x - c.x)
		rocker.rotation.z = tilt
		(rods[0] as Node3D).transform = Transform3D(Basis(Vector3.BACK, atan2(hold.x - pin.x, pin.y - hold.y)), Vector3(pin.x, pin.y, CRANK.z + 0.062))
		for j in 2:
			var e := c + Vector2(cos(tilt), sin(tilt)) * (REACH if j == 1 else -REACH)
			(rods[1 + j] as Node3D).position = Vector3(e.x, e.y, ROCK.z - 0.058)
			(lungs[j] as Node3D).scale.y = maxf(0.3, (e.y - 0.86 - 0.42) / 1.03))


## the beam that rocks: thickest in the middle, where the pin goes through it, and shod with iron at both ends
static func _lying() -> Cd:
	var b := Cd.new()
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		for q: Array in [[0.0, 0.085, 0.050], [0.16, 0.082, 0.050], [REACH, 0.044, 0.038]]:
			var x: float = s * float(q[0])
			rows.append(PackedVector3Array([Vector3(x, -float(q[1]), float(q[2])), Vector3(x, float(q[1]), float(q[2])), Vector3(x, float(q[1]), -float(q[2])), Vector3(x, -float(q[1]), -float(q[2])), Vector3(x, -float(q[1]), float(q[2]))]))
		for j in rows.size() - 1:
			for i in 4:
				var p0: Vector3 = rows[j][i]
				var p1: Vector3 = rows[j][i + 1]
				var p2: Vector3 = rows[j + 1][i + 1]
				var p3: Vector3 = rows[j + 1][i]
				b.quad("beam", p0, p1, p2, p3, [Vector3.BACK, Vector3.UP, Vector3.FORWARD, Vector3.DOWN][i])
		b.bx("iron", minf(s * (REACH - 0.09), s * (REACH + 0.012)), -0.050, -0.042, maxf(s * (REACH - 0.09), s * (REACH + 0.012)), 0.050, 0.042, 0.004)
	b.lathe_z("iron", Vector3(0, 0, -0.058), 0.062, 0.116, 16, true)
	return b


## a bellows 2.5 long, 1 wide, its nose at -z, breathing up to 0.9 high (whoever draws it squeezes it in y)
static func _bellows(b: Cd) -> void:
	var out := PackedVector2Array([v2(-0.10, -1.25), v2(0.10, -1.25), v2(0.42, -0.75), v2(0.50, 0.35), v2(0.40, 1.05), v2(0.20, 1.25), v2(-0.20, 1.25), v2(-0.40, 1.05), v2(-0.50, 0.35), v2(-0.42, -0.75)])
	b.prism("wal.p", out, 0.0, 0.05)
	var n := 9
	for j in n:      # the folds: leather, in and out
		var y0 := 0.05 + 0.80 * j / n
		var y1 := 0.05 + 0.80 * (j + 1) / n
		var g0 := Cd.inset(out, 0.02 if j % 2 == 0 else 0.13)
		var g1 := Cd.inset(out, 0.13 if j % 2 == 0 else 0.02)
		b.taper("le.#4a3018", g0, y0, g1, y1, {"top": false, "bot": false})
	b.prism("wal.p", out, 0.85, 0.90)
	for x: float in [-0.22, 0.22]:
		b.bx("brass", x - 0.03, 0.90, -0.9, x + 0.03, 0.915, 1.1, 0.0, "b")
	b.lathe_at("brass", v2(0, 0.4), PackedVector2Array([v2(0.16, 0.90), v2(0.16, 0.925), v2(0.02, 0.93), v2(0.02, 1.02), v2(0.0, 1.03)]), 20)


# ------------------------------------------------------------------ belts
## a belt of ox hide from the pulley at a (ra) to the one at b (rb), both in the plane z = a.z: the one half drawn tight, the other hanging; sewn together at one place, which goes round
static func _belt(z: Node3D, k: Cd, a: Vector3, ra: float, b: Vector3, rb: float, w: float) -> Dictionary:
	var d := (b - a).normalized()
	var up := Vector3(-d.y, d.x, 0.0)
	if up.y < 0.0:
		up = -up
	var L := a.distance_to(b)
	var tilt := asin(clampf((ra - rb) / L, -1.0, 1.0))
	var n0 := (up * cos(tilt) + d * sin(tilt)).normalized()      # where the upper half leaves the wheels, and the lower
	var n1 := (-up * cos(tilt) + d * sin(tilt)).normalized()
	var pl: Array = []
	var nl: Array = []
	var straight := func(p: Vector3, q: Vector3, n: Vector3, sag: float) -> void:
		for j in 15:
			var t := j / 14.0
			var o := p.lerp(q, t) - Vector3(0, 4.0 * sag * t * (1.0 - t), 0)
			pl.append(o)
			var g := ((q - p) - Vector3(0, 4.0 * sag * (1.0 - 2.0 * t), 0)).normalized()
			nl.append((n - g * n.dot(g)).normalized())
	var round_ := func(c: Vector3, r: float, from: Vector3, to: Vector3, over: Vector3) -> void:
		var a0 := atan2(from.y, from.x)
		var a1 := atan2(to.y, to.x)
		var mid := atan2(over.y, over.x)
		var e := wrapf(a1 - a0, -PI, PI)
		if absf(wrapf(a0 + e * 0.5 - mid, -PI, PI)) > PI * 0.5:      # (the other way round)
			e = e - signf(e) * TAU
		for j in range(1, 12):
			var an := a0 + e * j / 12.0
			pl.append(c + Vector3(cos(an), sin(an), 0.0) * r)
			nl.append(Vector3(cos(an), sin(an), 0.0))
	straight.call(a + n0 * ra, b + n0 * rb, n0, 0.035)
	round_.call(b, rb, n0, n1, d)
	straight.call(b + n1 * rb, a + n1 * ra, n1, 0.045 * L)
	round_.call(a, ra, n1, n0, -d)
	pl.append(pl[0])
	nl.append(nl[0])
	var P := PackedVector3Array(pl)
	var N := PackedVector3Array(nl)
	k.strap("le.#2a1c13", P, N, w, 0.004, 0.004, 0.5)
	var back := PackedVector3Array()
	for n in N:
		back.append(-n)
	k.strap("le.#3a281b", P, back, w, 0.004, 0.004, 0.5)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), b))
	k.lathe("wal.p", PackedVector2Array([v2(0.0, -0.10), v2(rb * 0.86, -0.12), v2(rb - 0.006, -0.12), v2(rb - 0.012, 0.0), v2(rb - 0.006, 0.12), v2(rb * 0.86, 0.12), v2(0.0, 0.10)]), 26)
	k.pop()
	var s := PackedFloat32Array([0.0])
	for j in range(1, P.size()):
		s.append(s[j - 1] + P[j].distance_to(P[j - 1]))
	var lace := Cd.new()
	lace.bx("le.#6b4e34", -0.045, -0.004, -w * 0.46, 0.045, 0.003, w * 0.46, 0.0, "b")
	for j in 4:
		var y := lerpf(-w * 0.34, w * 0.34, j / 3.0)
		for e: float in [-1.0, 1.0]:
			lace.tube("ln.#b7a888", PackedVector3Array([Vector3(-0.03, 0.004, y - e * 0.010), Vector3(0.0, 0.007, y), Vector3(0.03, 0.004, y + e * 0.010)]), 0.0022, 4)
	return {"p": P, "n": N, "s": s, "r": ra, "node": z.mover("Lace%d" % int(a.z * 10.0), lace, Transform3D(Basis.IDENTITY, P[0]), false)}
