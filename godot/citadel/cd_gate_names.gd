extends RefCounted
## THE BOOK OF NAMES (gate.ward_e): a slot four metres wide and twelve high, in the thickness of the gate, beside the way in. Everything that comes in is counted here, and each thing in its
## own way. People are written down: the walls are made of the books, two storeys of them, the leather black at one end and red at the other. Children are not written down but counted: a knot
## for each, on a cord for each year, and the hundred and ninety-four cords hang in the light that falls through a slit in the roof. Loads are notched: half of a stick for every cart, its end
## dipped in the colour of what was on it, seven shelves of them over the hatch.
## Axes: the gate's (cd_z_gate.gd): x 5.2..9.4, z 3.2..12.8, the floor y 0; the hatch and the door are in the west wall, toward the passage.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const House := preload("res://citadel/cd_house.gd")

const DAY := Color(0.94, 0.96, 1.0)
const WARM := Color(1.0, 0.78, 0.50)
const PLAIN := {"head": "flat", "orders": [[0.13, -0.03, "oak.d"]], "rev": "oak.d", "sill": "old.d"}
const HEAD := 8.40                       # so high are its walls ...
const SLIT := [6.88, 4.30, 7.72, 11.70]  # ... and over them the lime leans in to this slit (x0, z0, x1, z1)
const ROOF := 12.42                      # which goes up through the gate to its roof
const GAL := 3.66                        # the gallery
const EDGE := 8.20                       # its edge along the east wall ...
const SOUTH := 11.72                     # ... and along the south wall
const STAIR := Vector2(8.42, 4.22)       # the winding stair to it
const YEARS := 194                       # so many cords hang there: one for every year of the house
const BROWN := 61                        # and so many years back is the brown one


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var hatch := {"x": 8.0 - 5.90, "y": 0.98, "w": 1.5, "h": 1.35, "head": "persian", "orders": [[0.05, -0.02, "gilt"], [0.14, 0.04, "maho"]], "rev": "maho", "deep": 0.60}      # (the west wall's frame runs against z)
	var r := Rooms.dress(z, "gate.ward_e", {"floor": {"key": "laid.trav"}, "bands": [[0.0, 0.14, "cu.sl", 0.02], [0.14, 99.0, "ta.#1d4c52"]], "wall_h": HEAD, "ceil": {"k": "none"}, "door": {"o": PLAIN}}, {"more": {3: [hatch]}})
	k.sol_floor(r["poly"], 0.0)
	# the counter in the hatch, and the book on it, a metre broad: whoever goes in is in it
	k.bx("maho", 4.05, 0.94, 5.05, 5.75, 1.00, 6.75, 0.015)
	k.sb("maho", 5.2, 0.0, 5.05, 5.7, 0.95, 6.75, 0.02, "tb")
	k.put(House.book(k, "names_open", 0.49, 0.64, Vector2(0.075, 0.030), ["page.b", "page.b"], "le.#8e2a1a"), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, 0.12), Vector3(5.42, 1.045, 5.9)))
	# every book there has been, bound alike. The leather has gone from red to black, and it can be seen how long that takes: below is the younger half, above the older
	for q in 8:
		var hex: String = ["17100e", "20120f", "2d1511", "3c1812", "4b1b14", "5c1f17", "6c2419", "7c291c"][q]
		z.mats.call("like", "names.%d" % q, "tome", {"wash": [hex, hex, hex, hex, hex, hex, hex, hex], "gi": Color(hex).srgb_to_linear() * 0.8})
	_volumes(z, r, 1, 2.10, 9.48, 0.80, 0.50, 21)
	_volumes(z, r, 0, 0.12, 2.16, 0.98, 0.88, 22)
	_volumes(z, r, 2, 0.46, 4.08, 0.50, 0.58, 23)
	for run: Vector2 in Rooms.clear_of(float(r["walls"][3]["L"]), r["walls"][3]["ops"], 0.1, 3.4, 0.10):
		if run.y - run.x > 0.7:
			_volumes(z, r, 3, maxf(run.x, 0.46), minf(run.y, 9.14), 0.58 + 0.42 * run.x / 9.6, 0.58 + 0.42 * run.y / 9.6, int(run.x * 10.0))
	_volumes(z, r, 1, 1.96, 9.48, 0.32, 0.04, 31, GAL)
	_volumes(z, r, 2, 0.46, 4.08, 0.0, 0.05, 32, GAL)
	_volumes(z, r, 0, 0.12, 4.08, 0.46, 0.34, 33, GAL)
	_tallies(z, r)
	_gallery(z, k)
	_light(z, k)
	_cords(z, k)
	_desk(z, k)
	k.put(Craft.ladder(k, 3.2, 0.26), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(8.52, 0.0, 8.3)))
	k.put(Craft.ladder(k, 6.6, 0.84), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(6.50, 0.0, 7.62)))      # (for the loads)
	Sets.carpet(z, r, "rg.andes", 2.0, 3.0, -0.35, -0.3)
	# before the oldest books a bowl on an iron arm out of the wall over the shelves (nobody here takes a flame to a book)
	k.tube("fe", PackedVector3Array([Vector3(5.22, 3.62, 7.70), Vector3(5.60, 3.70, 7.70), Vector3(5.98, 3.66, 7.70), Vector3(6.10, 3.56, 7.70)]), 0.014, 7, true)
	k.put(Parts.bowl_lamp(k, 0.17, 1.02), Transform3D(Basis.IDENTITY, Vector3(6.10, 3.56, 7.70)))
	z.omni(Vector3(6.10, 2.32, 7.70), WARM, 1.3, 5.4, {"role": "eve", "by": 0.35, "gi": 1.0, "fog": 0.4})
	k.put(Parts.bowl_lamp(k, 0.19, 0.95), Transform3D(Basis.IDENTITY, Vector3(6.72, GAL - 0.20, SOUTH + 0.02)))
	z.omni(Vector3(6.72, GAL - 1.36, SOUTH - 0.04), WARM, 1.7, 6.5, {"role": "eve", "by": 0.25, "gi": 1.2, "fog": 0.4, "shadow": true})
	k.put(Parts.bowl_lamp(k, 0.17, 2.6), Transform3D(Basis.IDENTITY, Vector3(8.72, HEAD + 0.05, 9.4)))
	z.omni(Vector3(8.72, HEAD - 2.75, 9.4), WARM, 1.0, 6.0, {"role": "eve", "by": 0.15, "gi": 1.2, "fog": 0.4})
	z.probe(Vector3(7.3, 4.2, 8.0), Vector3(4.6, 8.8, 10.0), {"box": true, "interior": true, "ambc": Color(0.80, 0.78, 0.66), "ambe": 0.16, "off": Vector3(-0.8, -2.6, 0.6)})
	z.thing({"id": "gate.names", "p": Vector3(5.5, 1.15, 5.9), "kind": "read", "reach": 2.4})
	z.thing({"id": "gate.oldbooks", "p": Rooms.p3(r, 1.4, 1.6, -1.0), "kind": "read"})
	z.thing({"id": "gate.cords", "p": Vector3(7.62, 5.2, 8.6), "kind": "look", "reach": 4.6})
	z.thing({"id": "gate.tallies", "p": Vector3(5.45, 5.1, 7.0), "kind": "look", "reach": 4.4})
	z.thing({"id": "gate.desk", "p": Vector3(7.0, 0.9, 10.95), "kind": "read", "reach": 2.2})


## a wall of volumes from s0 to s1 along wall j, seven shelves of them, each a hand's breadth and the same height, standing at height `base`; t0, t1: how new they are at either end (0 the
## first there were, 1 this year's)
static func _volumes(z: Node3D, r: Dictionary, j: int, s0: float, s1: float, t0: float, t1: float, seed_: int, base := 0.0) -> void:
	const H := 3.45
	const D := 0.34
	var k: Cd = z.k
	Sets.on(z, r, j, func(L: float) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_
		var a := s0 - L * 0.5
		var b := s1 - L * 0.5
		var m := maxi(1, roundi((b - a) / 1.45))
		for q in m + 1:
			var x := a + (b - a) * q / m
			k.bx("oak.d", x - 0.025, 0.0, 0.01, x + 0.025, H, D, 0.0, "b")
		k.bx("oak.d", a - 0.03, H - 0.03, 0.0, b + 0.03, H + 0.03, D + 0.03, 0.0)
		for i in 7:
			var y := 0.09 + 0.475 * i
			k.bx("oak.d", a, y - 0.030, 0.012, b, y, D - 0.004, 0.0)
			for q in m:
				var x := a + (b - a) * q / m + 0.030
				var x1 := a + (b - a) * (q + 1) / m - 0.030
				while x < x1 - 0.062:
					var w := 0.08 if rng.randf() < 0.55 and x1 - x > 0.082 else 0.06
					if rng.randf() > 0.985:      # (one is out: somebody has asked)
						x += w
						continue
					var t := clampf(lerpf(t0, t1, (x + L * 0.5 - s0) / (s1 - s0)) + (3 - i) * 0.014, 0.0, 0.999)
					var age := clampi(int(t * 8.0 + rng.randf_range(-0.55, 0.55)), 0, 7)
					Craft._tome(k, "names.%d" % age, Vector3(x + w * 0.5, y, D * rng.randf_range(0.86, 0.94)), w - 0.002, 0.375, D * 0.82, 0.0, 3, rng.randi() % 128)
					x += w
		k.sol_box(a, 0.0, 0.0, b, H, D), base)


# ------------------------------------------------------------------ the loads
const CELL := 0.46
const DIPS := ["pt.#2c4470", "pt.#b3ac9a", "pt.#6d2f28", "pt.#2c4470", "pt.#93753c", "pt.#47593f", "pt.#2c4470", "pt.#2b2826", "endg"]      # blue, salt, cloth, blue, grain, tea, blue, iron, and what has not been dipped

## for every cart that came in half of a stick, notched across with the other half; the carter has that. Its end was dipped in the colour of the load
static func _tallies(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	Sets.on(z, r, 3, func(_L: float) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 88
		var n := 18
		var a := -n * CELL * 0.5
		var D := 0.30
		for i in 8:
			k.bx("oak.d", a - 0.02, CELL * i - 0.012, 0.01, -a + 0.02, CELL * i + 0.012, D, 0.0)
		for q in n + 1:
			k.bx("oak.d", a + CELL * q - 0.011, 0.012, 0.012, a + CELL * q + 0.011, CELL * 7 - 0.012, D - 0.004, 0.0, "tb")
		for i in 7:
			for q in n:
				if rng.randf() < 0.07:
					continue
				k.put(_pile(k, rng.randi() % (DIPS.size() * 2)), Transform3D(Basis.IDENTITY, Vector3(a + CELL * (q + 0.5), CELL * i + 0.012, 0.012)))
		k.sol_box(a, 0.0, 0.0, -a, CELL * 7, D), GAL + 0.05)


## a compartment of them: split halves, piled as firewood is; most of the ends have been dipped in one pot, and some were carried past it
static func _pile(k: Cd, j: int) -> String:
	var nm := "gn_pile_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 60 + j
	var rows := rng.randi_range(5, 11)
	for i in rows:
		var many := 6 if i < rows - 1 else rng.randi_range(2, 5)
		for q in many:
			var o := v2(-0.181 + 0.0690 * q + (0.0300 if i % 2 == 1 else 0.0) + rng.randf_range(-0.004, 0.004), 0.003 + 0.0318 * i + rng.randf_range(-0.002, 0.002))
			var turn := rng.randf_range(-0.10, 0.10)
			var s := rng.randf_range(0.0300, 0.0345)
			var half := PackedVector2Array()
			for e in 6:
				half.append(o + (Vector2.from_angle(PI * e / 5.0) * v2(1.0, 0.92)).rotated(turn) * s)
			var end := 0.262 + rng.randf_range(-0.016, 0.016)
			var dip: String = DIPS[j % DIPS.size()] if rng.randf() < 0.84 else "endg" if rng.randf() < 0.7 else DIPS[rng.randi() % DIPS.size()]
			p.plate(dip, half, end)
			var col := PackedVector3Array()
			var low := PackedVector3Array()
			for e in 7:
				col.append(Vector3(half[e % 6].x, half[e % 6].y, end))
				low.append(Vector3(half[e % 6].x, half[e % 6].y, end - 0.09))
			p.sheet("wd.#7a6648", [low, col], false, 1.0)
	p.plate("void", Cd.rect2(-0.212, 0.0, 0.212, 0.0318 * (rows - 1) + 0.004), 0.185)
	return nm


# ------------------------------------------------------------------ the gallery
static func _gallery(z: Node3D, k: Cd) -> void:
	var n0 := STAIR.y + 0.92
	k.bx("oak", EDGE, GAL - 0.05, n0, 9.40, GAL, 12.80, 0.0)
	k.bx("oak", 5.20, GAL - 0.05, SOUTH, EDGE, GAL, 12.80, 0.0)
	k.sol_box(EDGE, GAL - 0.12, n0, 9.40, GAL, 12.80)
	k.sol_box(5.20, GAL - 0.12, SOUTH, EDGE, GAL, 12.80)
	k.bx("oak.d", EDGE - 0.05, GAL - 0.22, n0, EDGE + 0.05, GAL + 0.02, SOUTH + 0.05, 0.010)
	k.bx("oak.d", 5.20, GAL - 0.22, SOUTH - 0.05, EDGE - 0.05, GAL + 0.02, SOUTH + 0.05, 0.010, "we")
	k.bx("oak.d", EDGE + 0.05, GAL - 0.22, n0, 9.40, GAL - 0.05, n0 + 0.09, 0.0)
	# what carries it: a scroll of iron on every second upright of the shelves
	for i in 6:
		var zz := 5.42 + 1.42 * i
		k.tube("fe", PackedVector3Array([Vector3(9.05, GAL - 0.98, zz), Vector3(8.98, GAL - 0.62, zz), Vector3(8.72, GAL - 0.30, zz), Vector3(8.32, GAL - 0.20, zz)]), 0.017, 7, true)
		k.tube("fe", PackedVector3Array([Vector3(9.05, GAL - 0.16, zz), Vector3(EDGE + 0.05, GAL - 0.16, zz)]), 0.015, 6)
	for i in 3:
		var x := 5.62 + 1.10 * i
		k.tube("fe", PackedVector3Array([Vector3(x, GAL - 0.98, 12.45), Vector3(x, GAL - 0.62, 12.38), Vector3(x, GAL - 0.30, 12.14), Vector3(x, GAL - 0.20, SOUTH + 0.08)]), 0.017, 7, true)
	k.handrail("fe", PackedVector3Array([Vector3(EDGE, GAL, n0 + 0.03), Vector3(EDGE, GAL, SOUTH), Vector3(5.24, GAL, SOUTH)]), 0.24, 0.020, 0.98)
	# the winding stair to it, its last step at the gallery's edge
	var n := 21
	var to := deg_to_rad(65.0)
	var dth := deg_to_rad(575.0) / n
	var from := to - dth * n
	k.helix("oak", STAIR, 0.06, 0.95, 0.0, from, dth, GAL / n, n, {"thick": 0.045})
	k.helix_head("oak", STAIR, 0.06, 0.98, GAL, to, 0.80, {"thick": 0.045})
	k.tube("fe", PackedVector3Array([Vector3(STAIR.x, 0, STAIR.y), Vector3(STAIR.x, GAL + 1.05, STAIR.y)]), 0.060, 14, true)
	k.ball("fe", Vector3(STAIR.x, GAL + 1.09, STAIR.y), 0.075, 12)
	k.helix_guard(STAIR, 0.93, 0.95, 0.0, from, dth, GAL / n, 1, n - 3, 1)
	k.helix_rail("fe", STAIR, 0.92, 0.0, from, dth, GAL / n, 0, n - 2, 0.94, 1, 0.015)


# ------------------------------------------------------------------ the light
## over the walls the lime leans in to a slit no wider than a man's arm is long, and the slit goes up through the gate to its roof
static func _light(z: Node3D, k: Cd) -> void:
	var slit := Cd.rect2(SLIT[0], SLIT[1], SLIT[2], SLIT[3])
	k.taper("ta.#1a4147", Cd.rect2(5.2, 3.2, 9.4, 12.8), HEAD, slit, HEAD + 0.80, {"in": true, "top": false, "bot": false})
	k.bx("oak.d", SLIT[0] - 0.05, HEAD + 0.76, SLIT[1] - 0.05, SLIT[0] + 0.01, HEAD + 0.86, SLIT[3] + 0.05, 0.004)
	k.bx("oak.d", SLIT[2] - 0.01, HEAD + 0.76, SLIT[1] - 0.05, SLIT[2] + 0.05, HEAD + 0.86, SLIT[3] + 0.05, 0.004)
	k.bx("oak.d", SLIT[0], HEAD + 0.76, SLIT[1] - 0.05, SLIT[2], HEAD + 0.86, SLIT[1] + 0.01, 0.004)
	k.bx("oak.d", SLIT[0], HEAD + 0.76, SLIT[3] - 0.01, SLIT[2], HEAD + 0.86, SLIT[3] + 0.05, 0.004)
	k.prism("lime.w", slit, HEAD + 0.80, ROOF, {"in": true, "top": false, "bot": false})
	k.flat("gl.sky", slit, ROOF, false)
	k.bx("oak.d", 5.2, HEAD - 0.05, 3.2, 9.4, HEAD + 0.03, 3.26, 0.0)
	k.bx("oak.d", 5.2, HEAD - 0.05, 12.74, 9.4, HEAD + 0.03, 12.8, 0.0)
	k.bx("oak.d", 5.2, HEAD - 0.05, 3.26, 5.26, HEAD + 0.03, 12.74, 0.0)
	k.bx("oak.d", 9.34, HEAD - 0.05, 3.26, 9.4, HEAD + 0.03, 12.74, 0.0)
	Rooms.shade_top(z, Cd.rect2(5.2, 3.2, 9.4, 12.8), ROOF + 0.05)
	z.area(Vector3(7.3, HEAD + 0.86, 8.0), Vector3.DOWN, 0.80, 7.2, DAY, 2.45, 12.5, {"role": "day", "shadow": true, "gi": 1.5, "fog": 2.2, "spec": 0.20, "name": "Slit"})
	z.area(Vector3(7.3, ROOF - 0.12, 8.0), Vector3.DOWN, 0.70, 7.2, DAY, 7.0, 4.6, {"role": "day", "gi": 0.6, "fog": 0.0, "spec": 0.0, "name": "SlitTop"})


## what of it shows on the gate's roof: a kerb of slate, and on it a little roof of glass in bars of bronze
static func outside(k: Cd, deck := 12.5) -> void:
	var a := v2(SLIT[0] - 0.22, SLIT[1] - 0.22)
	var b := v2(SLIT[2] + 0.22, SLIT[3] + 0.22)
	k.sb("cu.sl", a.x, deck - 0.1, a.y, b.x, deck + 0.42, b.y, 0.02, "b")
	var top := deck + 0.92
	var mid := (a.x + b.x) * 0.5
	for s: float in [-1.0, 1.0]:
		var x := a.x if s < 0.0 else b.x
		k.quad("gl.frost.o", Vector3(x, deck + 0.42, a.y), Vector3(x, deck + 0.42, b.y), Vector3(mid, top, b.y), Vector3(mid, top, a.y), Vector3(s * 0.7, 0.7, 0.0).normalized())
		for i in 15:
			var zz := lerpf(a.y, b.y, i / 14.0)
			k.tube("bron.d", PackedVector3Array([Vector3(x, deck + 0.42, zz), Vector3(mid, top + 0.01, zz)]), 0.018, 5)
	for zz: float in [a.y, b.y]:
		k.face("cu.sl", PackedVector3Array([Vector3(a.x, deck + 0.42, zz), Vector3(b.x, deck + 0.42, zz), Vector3(mid, top, zz)]), Vector3(0, 0, signf(zz - 8.0)))
	k.tube("bron.d", PackedVector3Array([Vector3(mid, top + 0.01, a.y - 0.04), Vector3(mid, top + 0.01, b.y + 0.04)]), 0.040, 8, true)


# ------------------------------------------------------------------ the children
const RODS := [6.22, 6.58, 6.94, 7.30, 7.66, 8.02]
const DYES := ["wo.#8f8571", "wo.#c2b79d", "wo.#2b3f6b", "wo.#7c2c28", "wo.#a5762c", "wo.#3c5a48", "wo.#8a3f52", "wo.#3f6a74", "wo.#57304f", "wo.#b0602e", "wo.#1f2a3c"]
static var knots := 0                    # how many are on the brown one (the words speak of them: a test counts)

## a cord for every year, over rods of bronze under the slit, the youngest nearest the gallery; and on each a knot for every child who came in by the gate in that year
static func _cords(z: Node3D, k: Cd) -> void:
	var y := HEAD - 0.12
	for zz: float in [4.52, 8.0, 11.48]:
		k.tube("bron.m", PackedVector3Array([Vector3(5.2, y + 0.03, zz), Vector3(9.4, y + 0.03, zz)]), 0.020, 8)
	for x: float in RODS:
		k.tube("bron.m", PackedVector3Array([Vector3(x, y, 4.40), Vector3(x, y, 11.60)]), 0.011, 7, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = YEARS
	var part := {}
	for j in YEARS:
		var rod := int(j * 6.0 / YEARS)
		var first := ceili(rod * YEARS / 6.0)
		var many := ceili((rod + 1) * YEARS / 6.0) - first
		var at := Vector3(RODS[5 - rod], y, 4.62 + 6.80 * (j - first + 0.5) / many)
		var n := int(36 + 17 * sin(j * 0.21) + 13 * sin(j * 0.057 + 1.0) + rng.randf_range(-9, 10) + 10.0 * (1.0 - float(j) / YEARS))
		var key: String = DYES[(j * 5 + int(j / 11.0) * 3) % DYES.size()]
		if j == BROWN:
			n = 117
			key = "wo.#4a2a18"
			knots = n
		if not part.has(key):
			part[key] = k.piece("gn_cords_%d" % part.size(), 60.0)
		_cord(part[key], key, at, n, rng)
	for i in part.size():
		k.put("gn_cords_%d" % i, Transform3D.IDENTITY)


## a cord looped over its rod, twisted, as thick as a little finger, n knots a thumb's breadth and a half apart, and a tail
static func _cord(p: Cd, key: String, at: Vector3, n: int, rng: RandomNumberGenerator) -> void:
	const GAP := 0.050
	var pts := PackedVector3Array([at + Vector3(0.010, -0.03, 0), at + Vector3(0.012, 0.012, 0), at + Vector3(-0.012, 0.012, 0), at + Vector3(-0.006, -0.05, 0), at + Vector3(0, -0.10, 0)])
	var rr := PackedFloat32Array([0.004, 0.0045, 0.0045, 0.005, 0.0055])
	var w := rng.randf() * TAU
	var from := 0.16
	for i in n:
		var d := from + GAP * i
		var sway := Vector3(sin(d * 0.9 + w), 0, cos(d * 1.3 + w)) * 0.008
		pts.append(at + sway + Vector3(0, -d + 0.009, 0))
		rr.append(0.0046)
		pts.append(at + sway + Vector3(0, -d + rng.randf_range(-0.002, 0.002), 0))
		rr.append(rng.randf_range(0.0085, 0.0112))
		pts.append(at + sway + Vector3(0, -d - 0.009, 0))
		rr.append(0.0046)
	pts.append(at + Vector3(0, -from - GAP * n - 0.10, 0))
	rr.append(0.003)
	p.tube(key, pts, rr, 4, true)


# ------------------------------------------------------------------ the desk
## where today is written: the day's book, still wet, slips with names on them, a list one is not shown; whoever sits there sees the door, the hatch and the light
static func _desk(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(7.0, 0.0, 10.95)))
	k.bx("wd.#4c3020", -1.02, 0.725, -0.40, 1.02, 0.775, 0.40, 0.010)
	var board := PackedVector2Array([v2(-0.33, 0.06), v2(0.33, 0.06), v2(0.30, 0.16), v2(0.17, 0.26), v2(0.13, 0.40), v2(0.17, 0.54), v2(0.31, 0.64), v2(0.33, 0.725), v2(-0.33, 0.725), v2(-0.31, 0.64), v2(-0.17, 0.54), v2(-0.13, 0.40), v2(-0.17, 0.26), v2(-0.30, 0.16)])
	for s: float in [-0.74, 0.74]:      # it stands on two boards, cut like jars
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s, 0.0, 0.0)))
		for e: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis(Vector3.UP, 0.0 if e > 0.0 else PI), Vector3.ZERO))
			k.plate("wd.#4c3020", board, 0.028)
			k.pop()
		for i in board.size():
			var a := board[i]
			var b := board[(i + 1) % board.size()]
			k.quad("wd.#4c3020", Vector3(a.x, a.y, 0.028), Vector3(b.x, b.y, 0.028), Vector3(b.x, b.y, -0.028), Vector3(a.x, a.y, -0.028), Vector3(b.y - a.y, a.x - b.x, 0.0).normalized())
		k.pop()
		k.bx("wd.#4c3020", s - 0.05, 0.0, -0.36, s + 0.05, 0.06, 0.36, 0.010, "b")
	k.bx("wd.#4c3020", -0.86, 0.36, -0.045, 0.86, 0.42, 0.045, 0.006)
	k.sol_box(-1.02, 0.0, -0.40, 1.02, 0.775, 0.40)
	# a small press of pigeonholes at its left end, for the slips of the week
	for i in 5:
		k.bx("wd.#4c3020", -0.99 + 0.150 * i, 0.775, -0.39, -0.976 + 0.150 * i, 0.905, -0.19, 0.0, "b")
	k.bx("wd.#4c3020", -1.00, 0.902, -0.395, -0.366, 0.918, -0.185, 0.004)
	k.bx("wd.#4c3020", -0.99, 0.775, -0.392, -0.376, 0.905, -0.384, 0.0, "b")
	var slips := RandomNumberGenerator.new()
	slips.seed = 7
	for i in 4:
		for q in slips.randi_range(3, 14):
			var x := -0.968 + 0.150 * i
			var y := 0.777 + 0.004 * q
			k.bx("pp.#cfc4a6" if q % 3 else "pp.#b9ab88", x, y, -0.37, x + 0.115 + slips.randf_range(-0.012, 0.010), y + 0.0026, -0.196 + slips.randf_range(-0.014, 0.012), 0.0, "bn")
	k.put(House.book(k, "names_today", 0.31, 0.42, Vector2(0.040, 0.030), ["page.b", "page.c"], "le.#8e2a1a"), Transform3D(Basis.IDENTITY, Vector3(-0.02, 0.775, 0.06)))
	# the last line of the night: it begins like the others, goes downhill, leaves the page and ends on the wood, and there lies the pen
	var l := PackedVector3Array()
	var r := PackedVector3Array()
	for i in 34:
		var t := i / 33.0
		var u := minf(1.0, 0.24 + 0.98 * t)
		var y := 0.775 + 0.0065 + 0.030 * (0.55 + 0.45 * sin(PI * sqrt(u))) * (1.0 - 0.35 * u)
		var at := Vector3(-0.02 + 0.31 * (0.24 + 0.98 * t), y, 0.06 + 0.128 + 0.115 * t * t + 0.0035 * sin(i * 2.4) * (1.0 - t))
		if 0.24 + 0.98 * t > 1.0:
			at.y = 0.7757 + maxf(0.0, 0.004 - 0.10 * (0.24 + 0.98 * t - 1.0))
		l.append(at + Vector3(0, 0, 0.0009))
		r.append(at - Vector3(0, 0, 0.0009))
	k.ribbon("pt.#14110f", l, r, Vector3.UP, 1.0)
	k.tube("horn", PackedVector3Array([l[33] + Vector3(0.002, 0.003, 0.0), l[33] + Vector3(0.15, 0.004, 0.055)]), 0.0034, 6, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for i in 11:      # the slips from the hatch, on their spike or beside it
		var c := v2(0.66 + rng.randf_range(-0.05, 0.08), -0.15 + rng.randf_range(-0.09, 0.09))
		k.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)), Vector3(c.x, 0.7762 + 0.0012 * i, c.y)))
		k.piece_of("page.d", Vector3(-0.055, 0, 0.080), Vector3(0.055, 0, 0.080), Vector3(0.055, 0, -0.080), Vector3(-0.055, 0, -0.080), Rect2(float(i * 3 + 1), 0.0, 1.0, 1.0))
		k.pop()
	k.lathe_at("gz.nv", v2(0.40, -0.18), PackedVector2Array([v2(0.0, 0.775), v2(0.040, 0.776), v2(0.046, 0.800), v2(0.040, 0.826), v2(0.020, 0.832), v2(0.018, 0.842), v2(0.0, 0.838)]), 18)
	k.lathe_at("brass", v2(-0.50, 0.14), PackedVector2Array([v2(0.0, 0.775), v2(0.036, 0.775), v2(0.034, 0.812), v2(0.026, 0.822), v2(0.0, 0.822)]), 16)      # (sand)
	k.put(Parts.cup(k, "gz.#8f8878", 0.075), Transform3D(Basis.IDENTITY, Vector3(-0.72, 0.775, 0.02)))
	k.tube("steel", PackedVector3Array([Vector3(0.86, 0.775, 0.06), Vector3(0.86, 0.90, 0.06)]), 0.0022, 5, true)
	k.lathe_at("brass", v2(0.86, 0.06), PackedVector2Array([v2(0.0, 0.775), v2(0.040, 0.775), v2(0.036, 0.785), v2(0.0, 0.790)]), 16)
	k.pop()
	# a chair with arms, and on it a blanket for the hour between four and five in the morning
	k.push(Transform3D(Basis(Vector3.UP, PI + 0.06), Vector3(7.0, 0.0, 11.72)))
	for q: Array in [[-0.25, -0.22, 1.02], [0.25, -0.22, 1.02], [-0.25, 0.22, 0.66], [0.25, 0.22, 0.66]]:
		k.bx("oak.d", q[0] - 0.020, 0.0, float(q[1]) - 0.020, q[0] + 0.020, q[2], float(q[1]) + 0.020, 0.004)
	k.bx("oak.d", -0.25, 0.40, -0.22, 0.25, 0.44, 0.24, 0.006)
	for y: float in [0.62, 0.80, 0.94]:
		k.bx("oak.d", -0.25, y, -0.232, 0.25, y + 0.07, -0.208, 0.004)
	for s: float in [-0.25, 0.25]:
		k.bx("oak.d", s - 0.028, 0.66, -0.22, s + 0.028, 0.69, 0.27, 0.006)
	k.put(Parts.folded(k, "wo.#3f5a5c", 0.46, 0.38, 2, 0.022), Transform3D(Basis.IDENTITY, Vector3(0, 0.44, 0.01)))
	k.sol_box(-0.26, 0.0, -0.24, 0.26, 0.45, 0.24)
	k.pop()
