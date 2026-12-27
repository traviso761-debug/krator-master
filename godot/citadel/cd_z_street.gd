extends RefCounted
## THE STREET, THE ORCHARD AND THE LANES (2026-12-24; its colours and its wit taken in hand 2026-12-25, PLAN.md 2a). One image for all four: what hangs over
## one's head. Over the Counting Street the accounts of the realm are hung out to air, a rope a year, a cord a village, and what is owed is red: from the court to
## the Bowl the sky over the street turns from wool to red. Under it, in brass in the pavement, lies the pace, which is the length the Treasury says it is. Behind the
## wall hang oranges, in rows, over a meadow; then come the kitchen's fields, seven of them, with water standing between them as the south does it, so that no
## night's frost gets at them. Over the bath walk hangs the linen, and under it runs the hot pipe, which the cats know. Over Smoke Lane hang hams, fish and
## peppers. One light: the noon through whatever is hanging. Axes: (100, -1.2, 80): x east, z south; the street at 0, the gardens at 0.3, the walk at 0.9, the
## lane at 1.2.
const Cd := preload("res://citadel/cd_kit.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Life := preload("res://citadel/cd_life.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")

const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const WARM := Color(1.0, 0.78, 0.50)
const APRICOT := "pt.#b88a78"            # the orchard's walls: they are what makes the leaves so green
const LANE := "pt.#bb8630"
# the eight counters: [its lime, its awning]. No two who sit next to one another have asked each other
const SHOP := [["pt.#c48a2e", "mu.#2a3f78"], ["pt.#a1483a", "mu.#c98a2a"], ["pt.#2f7a58", "mu.#8f2f22"], ["pt.#8f9a3c", "mu.#b0532a"], ["pt.#6c5a86", "mu.#d2bd86"], ["pt.#2c8290", "mu.#c4b088"],
	["pt.#3a4f95", "mu.#b5586a"], ["pt.wh", "mu.#24767c"]]
const LAMP := "ln.cm"
const POT := "cu.#7d4a30"
const BAND := [[0.10, -0.05, "trav"], [0.32, 0.10, "haft.s"], [0.05, 0.04, "trav"]]      # what goes round a garden's gate
const WALL := -7.6                       # the orchard's wall, along the street
const MID := -14.6                       # the street's middle
const NORTH := -20.0
const PITCH := 1.1
const FIELD := 42.4                      # the week's fields begin here: seven of three beds
const DAY := 7.6
const BED := 1.56
const WATER := 0.10


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func ground(x: float, z: float) -> float:
	if z < -7.95:
		return 0.0 if x > -31.6 and x < 46.5 and z > -20.6 else -100.0
	if x > 33.4 and x < 43.6 and z > 17.0 and z < 62.6:
		return lerpf(0.3, 0.9, clampf((z - 17.6) / 6.0, 0.0, 1.0)) + lerpf(0.0, 0.3, clampf((z - 59.4) / 3.0, 0.0, 1.0))
	if z < -6.95:
		return lerpf(0.0, 0.3, z + 7.95) if absf(x) < 1.8 else 0.3 if x > -11.4 and x < 107.6 and z > -7.4 else -100.0
	if z < 17.4:
		return 0.3 if x > -11.4 and x < 107.6 else -100.0
	if z < 18.7 and absf(x + 6.5) < 1.8:
		return 0.3
	if z < 23.6 and x > 1.4 and x < 33.4:
		return lerpf(0.3, 0.9, clampf((z - 17.6) / 5.0, 0.0, 1.0))
	if z > 62.4 and z < 69.6 and x > -2.4 and x < 64.4:
		return 1.2 + 0.4 * clampf((x - 57.0) / 5.0, 0.0, 1.0)
	return -100.0


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	z.set_meta("plants_far", 1.4)
	z.set_meta("start", [Vector3(-29.0, 0.0, -15.0), -90.0])
	Garden.floor_(z, -32.0, -21.0, 108.0, 70.0, 0.5, func(x: float, w: float) -> float: return ground(x, w), "Street")
	_street(z, k)
	_cords(z, k)
	for j in 8:
		_counter(z, k, j, [-27.4, -21.0, -14.6, -8.2, 8.2, 14.6, 21.0, 27.4][j])
	_walls(z, k)
	_orchard(z, k)
	_week(z, k)
	_tower(z, k)
	_bath_walk(z, k)
	_smoke(z, k)
	_things(z, k)
	Life.flutter(z, 120, {"kinds": [Life.PALE, Life.SWALLOWTAIL, Life.FRITILLARY, Life.PALE]})


# ------------------------------------------------------------------ the Counting Street
static func _street(z: Node3D, k: Cd) -> void:
	k.flat("cobb", Cd.rect2(-31.6, NORTH - 0.7, 38.4, -7.9), 0.0)
	# the pace, in brass, sixty-four times, with its quarters: nobody can say that his was longer
	var slab := k.piece("tally", 90.0)
	slab.bx("cu.sl", -0.545, -0.05, -1.05, 0.545, 0.004, 1.05, 0.006, "b")
	for n in 64:
		var x := -31.05 + PITCH * n
		k.put("tally", Transform3D(Basis.IDENTITY, Vector3(x + PITCH * 0.5, 0, MID)))
		var half: float = 1.02 if n % 8 == 0 else (0.62 if n % 4 == 0 else 0.30)
		k.bx("bron", x - 0.007, -0.01, MID - half, x + 0.007, 0.0065, MID + half, 0.0, "b")
	for s: float in [-1.0, 1.0]:
		k.bx("trav", -31.6, -0.05, MID + s * 1.17 - 0.09, 38.4, 0.012, MID + s * 1.17 + 0.09, 0.0, "b")
	# where one waits
	for x: float in [-25.3, -9.9, 1.1, 12.1, 23.1]:
		k.put(Garden.bench(k, 2.2, "cu.sl"), Transform3D(Basis.IDENTITY, Vector3(x, 0, NORTH + 0.55)))
	z.thing({"id": "street.stones", "p": Vector3(-23.6, 0.3, MID), "kind": "look", "reach": 2.2})


## how red a year was
static func _red(j: int) -> float:
	return clampf(0.02 + 0.98 * pow(j / 50.0, 1.7) + 0.05 * sin(j * 1.7), 0.02, 1.0)


static func _rope(k: Cd, j: int) -> String:
	var nm := "year_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 140.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 400 + j
	var red := _red(j)
	var L := WALL - NORTH - 0.1
	var top := func(t: float) -> float: return lerpf(6.62, 6.30, t) - 1.9 * t * (1.0 - t)
	var line := PackedVector3Array()
	for i in 17:
		line.append(Vector3(0, top.call(i / 16.0), L * i / 16.0))
	p.tube("rope", line, 0.020, 5)
	var n := 86
	var block := 0
	var hue := "vt.cm"
	for i in n:
		var t := (i + 0.5) / n
		if block <= 0:
			block = rng.randi_range(3, 8)
			hue = "sk.cr" if rng.randf() < red else ["vt.cm", "vt.oc", "vt.cm", "vt.br", "vt.gy"][rng.randi() % 5]
		block -= 1
		if rng.randf() < 0.05:
			continue
		var y: float = top.call(t)
		var low := 3.0 + 1.55 * pow(sin(PI * t), 0.8) + 0.28 * sin(j * 0.55 + t * 8.0) + 0.55 * rng.randf()
		var zz := L * t
		var a := Vector3(rng.randf_range(-0.03, 0.03), y, zz)
		var b := Vector3(a.x + rng.randf_range(-0.05, 0.05), lerpf(y, low, 0.5), zz + rng.randf_range(-0.03, 0.03))
		var c := Vector3(b.x + rng.randf_range(-0.04, 0.04), low, zz + rng.randf_range(-0.04, 0.04))
		p.tube(hue, PackedVector3Array([a, b, c]), 0.020, 3)
		for q in rng.randi_range(1, 4):
			var u := rng.randf_range(0.25, 0.97)
			var m := a.lerp(b, u * 2.0) if u < 0.5 else b.lerp(c, u * 2.0 - 1.0)
			p.push(Transform3D(Basis.IDENTITY, m))
			p.lathe(hue, PackedVector2Array([v2(0.016, -0.045), v2(0.043, 0.0), v2(0.016, 0.045)]), 4)
			p.pop()
	return nm


## the accounts, hung out to air: a rope a year, a cord a village; the oldest by the court, this year's by the Bowl
static func _cords(z: Node3D, k: Cd) -> void:
	var post := k.piece("cordpost")
	post.bx("cu.sl", -0.24, -0.05, -0.24, 0.24, 0.55, 0.24, 0.03, "b")
	post.lathe("beam.k", PackedVector2Array([v2(0.15, 0.55), v2(0.13, 0.9), v2(0.105, 6.42)]), 10)
	for y: float in [0.62, 2.7, 6.2]:
		post.lathe("iron", PackedVector2Array([v2(0.11, y - 0.05), v2(0.150, y - 0.03), v2(0.150, y + 0.03), v2(0.11, y + 0.05)]), 12)
	post.lathe("bron", PackedVector2Array([v2(0.10, 6.66), v2(0.11, 6.72), v2(0.05, 6.86), v2(0.0, 6.90)]), 10)
	post.sol_cyl(Vector3.ZERO, 0.22, 3.0)
	for i in 14:
		var x := -27.55 + 4.4 * i
		for zz: float in [NORTH, WALL]:
			if zz == WALL and absf(x) < 2.6:
				continue
			k.put("cordpost", Transform3D(Basis.IDENTITY, Vector3(x, 0, zz)))
			if i < 13:
				k.bx("beam.k", x + 0.02, 6.44, zz - 0.09, x + 4.38, 6.66, zz + 0.09, 0.015)
				for s: float in [0.02, 4.38]:      # brackets
					k.tube("beam.k", PackedVector3Array([Vector3(x + s, 5.75, zz), Vector3(x + s + (0.62 if s < 1.0 else -0.62), 6.46, zz)]), 0.045, 6)
	k.bx("beam.k", -1.13, 6.44, WALL - 0.09, 3.3, 6.66, WALL + 0.09, 0.015)
	for j in 51:
		k.put(_rope(k, j), Transform3D(Basis.IDENTITY, Vector3(-27.5 + PITCH * j, 0, NORTH + 0.05)))
	for i in 7:      # between the years a lantern
		var p := Vector3(-23.15 + 8.8 * i, 5.55, MID)
		if i < 6:
			k.put(Parts.glass_lamp(k, 0.9, 1.25, LAMP, "bron"), Transform3D(Basis.IDENTITY, p))
			z.omni(p - Vector3(0, 1.3, 0), WARM, 1.5, 9.0, EVE)
	z.thing({"id": "street.cords", "p": Vector3(-19.0, 3.2, MID), "kind": "read", "reach": 4.6})
	z.thing({"id": "street.thisyear", "p": Vector3(27.0, 3.2, MID), "kind": "read", "reach": 4.0})


## THE EIGHT COUNTERS against the orchard's wall: what is owed is owed in eight things. Each has its window, its slab, its awning, its clerk's door from the orchard
static func _counter(z: Node3D, k: Cd, j: int, x: float) -> void:
	var W := 2.0
	var D := 2.0
	var H := 3.5
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0, WALL - 0.36)))      # (x' runs west, z' out into the street)
	for s: float in [-1.0, 1.0]:
		k.bx(SHOP[j][0], minf(s * W, s * (W - 0.26)), -0.1, 0.0, maxf(s * W, s * (W - 0.26)), H, D - 0.01, 0.0, "b")
		k.bx("poly", minf(s * (W + 0.05), s * (W - 0.2)), -0.1, 0.012, maxf(s * (W + 0.05), s * (W - 0.2)), 0.5, D + 0.05, 0.02, "b")
		k.sol_box(minf(s * W, s * (W - 0.26)), 0.0, 0.0, maxf(s * W, s * (W - 0.26)), H, D)
	# (four of them have their clerk's way in from the orchard: the others' boys come over the counter)
	var way := j in [3, 4, 5, 7]
	for q: Array in ([[-W + 0.2, 0.0, 0.70, H], [1.60, 0.0, W - 0.2, H], [0.70, 2.12, 1.60, H]] if way else [[-W + 0.2, 0.0, W - 0.2, H]]):
		k.quad("ta.#5d4632", Vector3(q[0], q[1], 0.03), Vector3(q[2], q[1], 0.03), Vector3(q[2], q[3], 0.03), Vector3(q[0], q[3], 0.03), Vector3.BACK)
	if way:      # down two steps
		k.bx("poly", 0.71, -0.1, -0.74, 1.59, 0.302, -0.30, 0.012, "b")
		k.bx("poly", 0.71, -0.1, -0.30, 1.59, 0.165, 0.10, 0.012, "b")
		k.sol_hull(PackedVector3Array([Vector3(0.70, -0.2, -0.74), Vector3(1.60, -0.2, -0.74), Vector3(0.70, 0.302, -0.74), Vector3(1.60, 0.302, -0.74), Vector3(0.70, 0.302, -0.42), Vector3(1.60, 0.302, -0.42), Vector3(0.70, 0.02, 0.42), Vector3(1.60, 0.02, 0.42), Vector3(0.70, -0.2, 0.42), Vector3(1.60, -0.2, 0.42)]))
	k.flat("floorw", Cd.rect2(-W + 0.2, 0.0, W - 0.2, D), 0.02)
	k.flat("maho", Cd.rect2(-W + 0.2, 0.0, W - 0.2, D), H - 0.25, false)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, D)))
	var op := {"s": 0.0, "y": 1.04, "w": 2.7, "h": 1.62, "head": "trap", "n": 2, "orders": [[0.17, -0.04, "pt.bk"]], "rev": "pt.bk", "deep": 0.25, "sill": ""}
	k.skin(SHOP[j][0], -W, W, 0.0, H, [Cd.hole(op)])
	k.opening(op)
	k.bx("trav.f", -1.60, 0.97, -0.55, 1.60, 1.06, 0.28, 0.015)
	for s: float in [-1.35, 0.0, 1.35]:
		k.bx("trav", s - 0.07, 0.62, -0.02, s + 0.07, 0.98, 0.22, 0.02)
	k.plate("haft.s", PackedVector2Array([v2(-1.62, 0.16), v2(1.62, 0.16), v2(1.62, 0.86), v2(-1.62, 0.86)]), 0.008)
	k.lathe_z("basp", Vector3(0, 0.51, 0.0), 0.29, 0.03, 32)
	k.put(Craft.sign_of(k, j, "bron", 0.22, 0.02, "bron"), Transform3D(Basis.IDENTITY, Vector3(0, 0.51, 0.030)))      # what is taken here
	k.sol_box(-1.7, 0.0, -0.5, 1.7, 1.05, 0.26)
	k.bx("pt.ma", -W - 0.03, H - 0.40, -0.05, W + 0.03, H, 0.05, 0.01)
	k.pop()
	k.bx("cu.bk", -W - 0.10, H - 0.01, -0.05, W + 0.10, H + 0.12, D + 0.14, 0.02)
	# the awning: sailcloth, dyed at home
	var nm := "awning%d" % j
	if not k.has_part(nm):
		var p := k.piece(nm)
		Parts.cloth(p, SHOP[j][1], 3.5, 1.4, 14, 6, func(u: float, v: float) -> Vector3: return Vector3((u - 0.5) * 3.5, 3.12 - 0.42 * v - 0.10 * sin(PI * v) - 0.03 * sin(u * PI * 6.0) * v, 0.06 + 1.28 * v), true, true)
		Parts.valance(p, "mu.#8a7a5c", 3.5, 0.24, Vector3(0, 2.70, 1.35))
		for s: float in [-1.7, 1.7]:
			p.tube("iron", PackedVector3Array([Vector3(s, 2.45, 0.02), Vector3(s, 2.68, 1.34)]), 0.012, 6)
	k.put(nm, Transform3D(Basis.IDENTITY, Vector3(0, 0, D)))
	_goods(z, k, j, D)
	k.put(Craft.abacus(k, 0.62, 0.34, 9, 20 + j), Transform3D(Basis(Vector3.UP, -0.25) * Basis(Vector3.RIGHT, -0.30), Vector3(-1.04, 1.06, D - 0.20)))
	k.pop()
	z.thing({"id": "street.counter.%d" % (j + 1), "p": Vector3(x, 1.3, WALL - 2.7), "kind": "look", "reach": 2.3})
	if j % 2 == 1:
		z.omni(Vector3(x, 2.6, WALL - 1.5), WARM, 0.9, 5.0, EVE)


## what lies on the counter and behind it (in the counter's frame: the slab's top at 1.06)
static func _goods(z: Node3D, k: Cd, j: int, D: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 60 + j
	var on := func(x: float, y: float, zz: float) -> Vector3: return k.xf * Vector3(x, y, zz)
	match j:
		0:      # work, by the week: a split stick for each that is owed. The other half is in the village
			var stick := k.piece("tallystick", 40.0)
			stick.bx("wal", -0.013, -0.34, 0.0, 0.013, 0.0, 0.012, 0.002)
			for i in 7:
				stick.bx("blkw", -0.0135, -0.06 - 0.033 * i, 0.006, 0.006 if i % 3 != 0 else 0.0135, -0.054 - 0.033 * i, 0.0125, 0.0)
			k.shadeless("tallystick")
			for h in 3:
				k.bx("wal", -1.55, 1.52 + 0.50 * h, 0.03, 1.55, 1.56 + 0.50 * h, 0.07, 0.004, "n")
				for i in 58:
					if rng.randf() < 0.86:
						k.put("tallystick", Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.05, 0.05)), Vector3(-1.5 + 0.0526 * i, 1.52 + 0.50 * h, 0.055 + rng.randf() * 0.012)))
			for i in 9:      # and those that are being settled, on the slab
				k.put("tallystick", Transform3D(Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.45 + 0.09 * i, 1.075, D - 0.34)))
		1:      # wool
			for i in 9:
				k.put(Parts.cushion(k, ["vt.cm", "vt.oc", "vt.br"][i % 3], 0.72, 0.52, 0.40), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.1, 0.1)), Vector3(-1.2 + 0.80 * (i % 4 if i < 4 else (i - 4) % 3 + 0.5 if i < 7 else i - 7 + 1.0), 0.04 + 0.36 * (0 if i < 4 else 1 if i < 7 else 2), 0.42)))
			for i in 5:
				k.lathe_at(["sk.ox", "vt.cm", "sk.oc", "vt.br", "sk.nv"][i], v2(0.35 + 0.24 * i, D - 0.26), PackedVector2Array([v2(0.03, 1.06), v2(0.085, 1.10), v2(0.085, 1.26), v2(0.03, 1.30), v2(0.0, 1.30)]), 14)
		2:      # coin
			var c := k.piece("qud", 30.0)
			c.lathe("gilt", PackedVector2Array([v2(0.0, 0.0), v2(0.021, 0.0), v2(0.021, 0.004), v2(0.0, 0.004)]), 12)
			k.shadeless("qud")
			for i in 14:
				for h in rng.randi_range(3, 16):
					k.put("qud", Transform3D(Basis.IDENTITY, Vector3(0.20 + 0.07 * (i % 7) + rng.randf_range(-0.002, 0.002), 1.062 + 0.0042 * h, D - 0.16 - 0.08 * (i / 7))))
			z.prop("xanadu_court_strongbox", on.call(-0.9, 0.02, 0.5), PI, 0.9)
			z.prop("xanadu_works_weigh_scale", on.call(1.05, 1.06, D - 0.22), PI, 0.42)
		3:      # tea, in bricks
			for i in 26:
				var row := i / 5
				k.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.04, 0.04)), Vector3(-1.45 + 0.42 * (i % 5) + 0.1 * (row % 2), 0.03 + 0.17 * row, 0.34)))
				k.bx("cu.#3a3220", -0.19, 0.0, -0.13, 0.19, 0.16, 0.13, 0.012)
				k.bx("sk.oc", -0.05, -0.002, -0.133, 0.05, 0.163, 0.133, 0.0)
				k.pop()
			for i in 3:
				k.bx("cu.#3a3220", 0.35 + 0.02 * i, 1.06 + 0.11 * i, D - 0.36, 0.75 + 0.02 * i, 1.165 + 0.11 * i, D - 0.10, 0.012)
			k.put(Parts.ewer(k, 0.34, "copp"), Transform3D(Basis(Vector3.UP, 1.0), Vector3(1.15, 1.06, D - 0.24)))
		4:      # opals: every fifth is the Sultan's
			for q in 2:
				k.bx("vt.bk", 0.02 + 0.66 * q, 1.06, D - 0.42, 0.62 + 0.66 * q, 1.085, D - 0.04, 0.008)
				for i in 15:
					var fifth := i % 5 == 4
					k.ball("opal" if not fifth else "opal.m", Vector3(0.09 + 0.66 * q + 0.115 * (i % 5), 1.098, D - 0.36 + 0.12 * (i / 5)), 0.024 if not fifth else 0.036, 10, 0.8)
			for i in 4:
				for h in 3:
					k.bx("wal", -1.5 + 0.5 * i, 0.9 + 0.42 * h, 0.04, -1.04 + 0.5 * i, 1.26 + 0.42 * h, 0.24, 0.01)
					k.ball("bron", Vector3(-1.27 + 0.5 * i, 1.08 + 0.42 * h, 0.25), 0.022, 8)
		5:      # water, by the hour
			z.prop("xanadu_common_water_clock", on.call(-1.22, 0.02, 0.62), PI, 0.9)
			for i in 6:
				k.put(Parts.ewer(k, 0.30 + 0.03 * (i % 3), ["copp", "bron", "silv"][i % 3]), Transform3D(Basis(Vector3.UP, 0.6 * i), Vector3(-0.35 + 0.30 * i, 1.06, D - 0.22)))
		6:      # dreams: one lies down behind the curtain and tells it
			z.prop("xanadu_common_dream_cot", on.call(0.4, 0.02, 0.62), PI * 0.5, 0.9, {"cr": "vi"})
			k.put(Parts.drapes(k, "sk.vi", 1.5, 2.6, {"line": "sk.nv"}), Transform3D(Basis.IDENTITY, Vector3(0.7, 0.06, D - 0.62)))
			for i in 9:
				k.tube("parch", PackedVector3Array([Vector3(0.20 + 0.13 * i, 1.09, D - 0.36), Vector3(0.20 + 0.13 * i, 1.09, D - 0.08)]), 0.026, 9, true)
		_:      # salt
			for i in 11:
				var p := Vector3(-1.42 + 0.31 * (i % 6) + (0.15 if i >= 6 else 0.0), 0.02, 0.36 if i < 6 else 0.72)
				k.push(Transform3D(Basis.IDENTITY, p))
				k.lathe("snow", PackedVector2Array([v2(0.20, 0.0), v2(0.17, 0.30), v2(0.09, 0.66), v2(0.04, 0.80), v2(0.0, 0.82)]), 16)
				k.pop()
			for i in 3:
				k.push(Transform3D(Basis.IDENTITY, Vector3(0.30 + 0.34 * i, 1.06, D - 0.22)))
				k.lathe("snow", PackedVector2Array([v2(0.13, 0.0), v2(0.11, 0.18), v2(0.05, 0.42), v2(0.0, 0.50)]), 14)
				k.pop()
			z.prop("xanadu_works_weigh_scale", on.call(1.36, 1.06, D - 0.22), PI, 0.36)
			k.tube("iron", PackedVector3Array([Vector3(-0.50, 2.22, 0.03), Vector3(-0.50, 2.224, 0.075), Vector3(-0.50, 2.236, 0.082)]), 0.004, 6, true)
			k.put(Craft.sock(k, "kn.#6a675f", 0.34), Transform3D(Basis(Vector3(0, 0, 1), 0.04), Vector3(-0.505, 2.225, 0.038)))      # it is a large one
			var a := PackedVector2Array()      # a crack in the slab, filled in with what there was
			var b := PackedVector2Array()
			for i in 17:
				var x := -0.98 + 0.05 * sin(i * 0.9) + 0.022 * sin(i * 2.3)
				var w := 0.0022 + 0.0016 * absf(sin(i * 1.7))
				a.append(v2(x - w, D - 0.55 + 0.83 * i / 16.0))
				b.append(v2(x + w, D - 0.55 + 0.83 * i / 16.0))
			for i in 16:
				k.flat("snow", PackedVector2Array([a[i], b[i], b[i + 1], a[i + 1]]), 1.0606, true)


# ------------------------------------------------------------------ the walls round the gardens
static func _walls(z: Node3D, k: Cd) -> void:
	var W := {"t": 0.7, "cap": "cu.bk"}
	# along the street, with the clerks' eight doors
	var doors: Array = []
	for x: float in [-27.4, -21.0, -14.6, -8.2, 8.2, 14.6, 21.0, 27.4]:
		doors.append(x - 1.15)
	var from := -31.4
	var stops: Array = doors.duplicate()
	stops.append(0.0)
	stops.sort()
	for x: float in stops:
		var hw := 2.35 if x == 0.0 else 0.45
		Garden.wall(z, v2(from, WALL), v2(x - hw, WALL), 0.15, 2.9, APRICOT, W)
		if x != 0.0:
			k.bx(APRICOT, x - hw - 0.01, 2.12, WALL - 0.35, x + hw + 0.01, 3.05, WALL + 0.35, 0.0)
			k.bx("cu.bk", x - hw - 0.02, 3.05, WALL - 0.45, x + hw + 0.02, 3.17, WALL + 0.45, 0.02)
			k.bx("pt.bk", x - hw - 0.12, 2.10, WALL + 0.33, x + hw + 0.12, 2.26, WALL + 0.42, 0.01)
			if doors.find(x) in [3, 4, 5, 7]:      # (the clerks whose way in this is; the others' has been nailed up: `_counter`)
				k.push(Transform3D(Basis(Vector3.UP, -1.9), Vector3(x + hw, 0.3, WALL + 0.36)))
				k.bx("maho", -0.86, 0.02, -0.025, 0.0, 1.80, 0.025, 0.01)
				k.pop()
			else:
				k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0.0, WALL + 0.12)))
				k.sb("maho", -hw - 0.01, 0.12, -0.03, hw + 0.01, 2.14, 0.03, 0.01, "tb")
				for yy: float in [0.62, 1.66]:
					k.bx("beam", -hw + 0.04, yy - 0.05, 0.03, hw - 0.04, yy + 0.05, 0.062, 0.008, "n")
				k.push(Transform3D(Basis(Vector3.BACK, 0.09), Vector3(0.0, 1.16, 0.062)))
				k.bx("beam", -hw - 0.10, -0.06, 0.0, hw + 0.14, 0.06, 0.03, 0.006, "n")
				k.pop()
				for q: Vector2 in [Vector2(-0.38, 1.125), Vector2(-0.36, 1.155), Vector2(0.39, 1.195)]:
					k.ball("iron", Vector3(q.x, q.y, 0.094), 0.012, 7, 0.7)
				k.pop()
		from = x + hw
	Garden.wall(z, v2(from, WALL), v2(52.0, WALL), 0.15, 2.9, APRICOT, W)
	Garden.wall(z, v2(52.0, WALL + 0.35), v2(52.0, -5.75), 0.3, 2.75, APRICOT, W)
	Garden.wall(z, v2(52.35, -6.1), v2(107.4, -6.1), 0.3, 2.75, APRICOT, W)
	Garden.wall(z, v2(-11.4, 17.35), v2(-11.4, -7.25), 0.3, 2.75, APRICOT, W)
	var S := 17.3
	for q: Array in [[-11.4, -8.9], [-4.1, 9.3], [12.7, 35.6], [40.4, 44.2]]:
		Garden.wall(z, v2(q[0], S), v2(q[1], S), 0.3, 2.75, APRICOT, W)
	# the gates: to the street, to the hill, to the seals, to the baths. All alike, in small tiles; only the first is as tall as a cart
	var g := {"w": 3.0, "h": 3.45, "head": "persian", "n": 12, "orders": BAND.duplicate(true), "rev": "trav", "sill": "cu.sl"}
	Garden.arch(k, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.0, WALL + 0.05)), 2.4, 4.7, 1.1, g, {"key": APRICOT, "crest": ["step", APRICOT, 0.86, 0.6]})
	var plain := {"w": 3.0, "h": 3.05, "head": "persian", "n": 9, "orders": BAND.duplicate(true), "rev": "pt.wh", "sill": "cu.sl"}
	Garden.arch(k, Transform3D(Basis.IDENTITY, Vector3(-6.5, 0.3, S)), 2.4, 4.0, 0.9, plain)
	plain["w"] = 2.4
	Garden.arch(k, Transform3D(Basis.IDENTITY, Vector3(11.0, 0.3, S)), 1.75, 3.9, 0.9, plain)
	plain["w"] = 3.0
	Garden.arch(k, Transform3D(Basis.IDENTITY, Vector3(38.0, 0.3, S)), 2.4, 4.0, 0.9, plain)
	z.thing({"id": "orchard.gate", "p": Vector3(1.9, 2.4, WALL - 0.8), "kind": "look", "reach": 2.8})


# ------------------------------------------------------------------ the orchard
## how far out the head of a clipped tree is in the direction d: nobody's shears are true
static func _clip(d: Vector3, j: int) -> float:
	return 1.0 + 0.10 * sin(d.x * 3.1 + j * 1.7) + 0.09 * sin(d.z * 3.7 - j * 2.3) + 0.07 * sin(d.y * 4.3 + d.x * 2.0 + j) + 0.035 * sin(d.x * 9.0 + d.z * 7.0 + j)


## an orange tree: its trunk limed against the sun, a head clipped every autumn and never quite round, the fruit half hidden in it
static func _orange(z: Node3D, k: Cd, p: Vector3, j: int) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var nm := "orange_%d" % (j % 4)
	var c := Vector3(0.05 * (j % 4 - 1.5), 2.52, 0.04 * (j % 3 - 1))
	var wide := Vector3(1.16, 0.84, 1.10)      # broader than it is high, and it comes down to one's shoulder
	if not k.has_part(nm):
		var q := k.piece(nm)
		var r2 := RandomNumberGenerator.new()
		r2.seed = 90 + j
		q.tube("bark.c", PackedVector3Array([Vector3(0, -0.1, 0), Vector3(0.03, 0.6, 0.02), Vector3(-0.02, 1.2, 0.0), Vector3(c.x, 1.9, c.z)]), [0.135, 0.100, 0.090, 0.084], 10)
		q.tube("pt.wh", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0.03, 0.6, 0.02), Vector3(-0.005, 1.02, 0.01)]), [0.132, 0.106, 0.099], 10)
		for i in 6:
			var a := TAU * i / 6.0 + 0.3 * j
			q.tube("bark.c", PackedVector3Array([Vector3(c.x, 1.55, c.z), Vector3(cos(a) * 0.52, 1.98, sin(a) * 0.52), Vector3(cos(a) * 0.86, 2.42, sin(a) * 0.86)]), [0.052, 0.036, 0.02], 6)
		var rows: Array = []      # (what is dark inside it: a lump of the same shape)
		for v in 9:
			var y := lerpf(-0.97, 0.97, v / 8.0)
			var ring := PackedVector3Array()
			for a in 17:
				var d := Vector3(cos(TAU * a / 16.0) * sqrt(1.0 - y * y), y, sin(TAU * a / 16.0) * sqrt(1.0 - y * y))
				ring.append(c + d * wide * 0.90 * _clip(d, j % 4))
			rows.append(ring)
		q.sheet("leafdark", rows, true, -1.0)
		for i in 40:      # (they hang in twos and threes)
			var y := r2.randf_range(-0.80, 0.55)
			var a := r2.randf() * TAU
			for n in r2.randi_range(1, 3):
				var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
				q.ball("pt.#a9561c" if r2.randf() < 0.7 else "pt.#8d6420", c + d * wide * _clip(d, j % 4) * r2.randf_range(0.92, 1.03), r2.randf_range(0.036, 0.046), 8)
				a += r2.randf_range(-0.10, 0.10)
				y = clampf(y - r2.randf_range(0.03, 0.09), -0.9, 0.7)
	k.put(nm, Transform3D(Basis(Vector3.UP, 1.7 * j), p))
	k.sol_cyl(p, 0.16, 2.0)
	if not g.at.has("sprig"):
		g.at["sprig"] = []
	var L: Array = g.at["sprig"]
	var fr := Transform3D(Basis(Vector3.UP, 1.7 * j), p)
	const N := 640
	for i in N:
		var y := 1.0 - 2.0 * (i + 0.5) / N
		var a := i * 2.39996 + j
		var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		var up := (d + Vector3(rng.randf_range(-0.45, 0.45), rng.randf_range(-0.25, 0.5), rng.randf_range(-0.45, 0.45))).normalized()
		var bs := Basis(Quaternion(Vector3.UP, up)) if up.y > -0.98 else Basis(Vector3.RIGHT, PI)
		L.append(Transform3D(fr.basis * (bs * Basis(Vector3.UP, rng.randf() * TAU)).scaled(Vector3.ONE * (rng.randf_range(0.55, 0.92) if i % 9 else rng.randf_range(1.0, 1.3))), fr * (c + d * wide * _clip(d, j % 4) * rng.randf_range(0.80, 1.0))))


static func _orchard(z: Node3D, k: Cd) -> void:
	var y := 0.3
	# the ways
	k.flat("cobb", Cd.rect2(-1.6, -7.05, 1.6, 3.8), y)
	k.flat("cobb", Cd.rect2(-11.0, 3.8, 40.2, 6.2), y)
	k.flat("cobb", Cd.rect2(-8.1, 6.2, -4.9, 18.6), y)
	k.flat("cobb", Cd.rect2(9.8, 6.2, 12.2, 17.75), y)
	k.flat("cobb", Cd.rect2(36.2, 6.2, 39.8, 17.75), y)
	k.quad("cu.sl", Vector3(-1.5, 0.0, -8.1), Vector3(1.5, 0.0, -8.1), Vector3(1.5, 0.3, -6.98), Vector3(-1.5, 0.3, -6.98), Vector3(0, 1, -0.27).normalized())
	for q: Array in [[1.6, -7.2, 40.2, 3.8], [-11.2, -7.2, -1.6, 3.8], [-11.2, 6.2, -8.1, 17.2], [-4.9, 6.2, 9.8, 17.2], [12.2, 6.2, 36.2, 17.2], [39.8, 6.2, 42.0, 17.2], [40.2, -7.2, 42.0, 3.8]]:
		k.flat("lawn", Cd.rect2(q[0], q[1], q[2], q[3]), y - 0.005)
		for e: Array in [[q[0], q[1], q[2], q[1]], [q[0], q[3], q[2], q[3]], [q[0], q[1], q[0], q[3]], [q[2], q[1], q[2], q[3]]]:
			if absf(float(e[1])) < 7.0 or absf(float(e[3])) < 7.0 or float(e[0]) == float(e[2]):
				k.bx("cu.gy", minf(e[0], e[2]) - 0.05, y - 0.05, minf(e[1], e[3]) - 0.05, maxf(e[0], e[2]) + 0.05, y + 0.035, maxf(e[1], e[3]) + 0.05, 0.01, "b")
	var n := 0
	for q: Array in [[4.4, -4.4, 9], [6.4, 0.6, 9], [15.0, 9.0, 5], [17.2, 14.0, 5]]:
		for i in int(q[2]):
			_orange(z, k, Vector3(float(q[0]) + 4.0 * i, y, q[1]), n)
			n += 1
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	# under the trees what comes up by itself: clover, and through the clover in drifts all that was ever thrown away here
	var meadow := func(x: float, w: float) -> Variant:
		var t := rng.randf()
		if t < 0.30:
			return ["clover", 1.1] if t < 0.16 else ["bent", 0.75]
		var u := sin(x * 0.46 + 1.9 * sin(w * 0.37)) + 0.8 * sin(w * 0.71 - x * 0.19) + rng.randf_range(-0.40, 0.40)
		if t > 0.90:
			return ["daisy", 0.7]
		return ["salvia", 0.62] if u > 0.75 else ["poppy", 0.72] if u > 0.15 else ["flaxb", 0.72] if u > -0.55 else ["saffron", 0.8] if u > -1.05 else ["lupin", 0.60]
	Garden.field(z, Rect2(1.8, -6.9, 34.0, 10.5), 0.40, meadow, y)
	Garden.field(z, Rect2(12.4, 6.4, 23.6, 10.6), 0.40, meadow, y)
	# flowers for the vases, in rows a pace wide: what is white by the wall, what is dark by the way
	var rows := ["eve", "eve", "iris", "aster", "lupin", "salvia", "lupin", "flag", "blood", "penst", "blood", "stipa.go"]
	for i in rows.size():
		var w := 6.75 + 0.86 * i
		for s in 34:
			if rng.randf() < 0.93:
				g.put(rows[i], Vector3(-4.5 + 0.41 * s + rng.randf_range(-0.08, 0.08), y - 0.02, w + rng.randf_range(-0.12, 0.12)), INF, 0.95)
	k.flat("till", Cd.rect2(-4.8, 6.35, 9.7, 17.0), y + 0.012)
	# the gardeners' house, what they carry, what they are bringing on under glass
	k.push(Transform3D(Basis.IDENTITY, Vector3(-8.7, y, -4.0)))      # (a pace clear of the wall: the tea counter's clerk goes in behind it)
	k.bx("poly", -2.2, -0.2, -1.95, 2.2, 0.5, 1.95, 0.02, "b")
	k.bx("ad.oc", -2.12, 0.5, -1.87, 2.12, 2.72, 1.87, 0.02, "b")
	k.bx("cu.bk", -2.32, 2.70, -2.07, 2.32, 2.84, 2.07, 0.02)
	k.crest("ad.oc", PackedVector2Array([v2(-2.1, 1.8), v2(2.1, 1.8)]), 2.84, 0.7, 0.42, {"kind": "step", "t": 0.2})
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.7, 0, 1.96)))
	k.plate("pt.bk", Cd.outline("trap", 1.35, 2.2, 2), 0.005)
	k.plate("maho", Cd.outline("trap", 1.0, 2.02, 2), 0.02)
	k.pop()
	k.sol_box(-2.2, 0.0, -1.95, 2.2, 2.8, 1.95)
	k.pop()
	z.prop("xanadu_common_tool_rack", Vector3(-9.9, y, -1.65), 0.0)
	z.prop("xanadu_common_ladder", Vector3(-6.2, y, -3.7), PI * 0.5)
	for i in 9:
		Garden.pot(z, Vector3(-10.4 + 0.62 * i, y, 2.9 - 0.5 * (i % 2)), ["fern", "iris", "berry", "aloe", "osmanthus"][i % 5], 0.34 + 0.05 * (i % 3), POT, POT, 0.7, false)
	for i in 3:
		_frame(z, k, Vector3(-4.4, y, -5.8 + 2.4 * i), [["cabb.vi", 0.34], ["greens", 0.42], ["beans", 0.40]][i], i == 1)
	# seats under the trees, and a ladder with nobody on it
	for q: Array in [[9.4, 3.2, PI], [25.4, 3.2, PI], [19.2, 6.9, 0.0], [31.2, 6.9, 0.0]]:
		k.put(Garden.bench(k, 1.9, "wal"), Transform3D(Basis(Vector3.UP, float(q[2])), Vector3(q[0], y, q[1])))
	var up := Transform3D(Basis(Vector3.UP, 0.5), Vector3(13.4, y, -3.4))
	k.put(Craft.ladder(k, 2.6), up)
	k.put(Craft.hat(k), up * Transform3D(Basis(Vector3(1, 0, 0), 0.20) * Basis(Vector3(0, 0, 1), 0.10), Vector3(0.03, 2.275 - 0.088, -0.545)))      # (on its top rung)
	z.thing({"id": "orchard.tree", "p": Vector3(8.4, 2.4, -4.4), "kind": "take", "reach": 2.8})
	z.thing({"id": "orchard.bench", "p": Vector3(9.4, 1.0, 3.0), "kind": "sit", "reach": 2.0})
	z.thing({"id": "orchard.flowers", "p": Vector3(2.0, 0.9, 6.9), "kind": "take", "reach": 2.6})
	for x: float in [2.4, 21.4]:
		Garden.lamp(z, Vector3(x, y, 3.3), 1.7, LAMP, "bron", 1.0, 7.0)


## a bed under glass: four boards, low towards the sun, black earth, what comes up in it, and a sash over it that is propped of a morning
static func _frame(z: Node3D, k: Cd, at: Vector3, what: Array, open: bool) -> void:
	var W := 0.75
	var L := 0.95
	k.push(Transform3D(Basis.IDENTITY, at))
	k.bx("maho", -W, 0.0, -L, W, 0.27, -L + 0.04, 0.006, "b")
	k.bx("maho", -W, 0.0, L - 0.04, W, 0.46, L, 0.006, "b")
	for s: float in [-1.0, 1.0]:      # (the side boards run up with the sash)
		k.push(Transform3D(Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT), Vector3(s * (W - 0.02), 0.0, 0.0)))
		k.plate("maho", PackedVector2Array([v2(-L + 0.04, 0.0), v2(L - 0.04, 0.0), v2(L - 0.04, 0.455), v2(-L + 0.04, 0.275)]), 0.02)
		k.plate("maho", PackedVector2Array([v2(-L + 0.04, 0.0), v2(L - 0.04, 0.0), v2(L - 0.04, 0.455), v2(-L + 0.04, 0.275)]), -0.02, {"back": true})
		k.pop()
	k.flat("till", Cd.rect2(-W + 0.03, -L + 0.03, W - 0.03, L - 0.03), 0.17)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.26 if open else -0.098), Vector3(0.0, 0.468, L)))
	var D := 1.94
	for q: Array in [[-W - 0.01, -W + 0.05], [-0.022, 0.022], [W - 0.05, W + 0.01]]:
		k.bx("maho", q[0], 0.0, -D, q[1], 0.040, 0.0, 0.004)
	for q: Array in [[-D, -D + 0.06], [-D * 0.5 - 0.02, -D * 0.5 + 0.02], [-0.06, 0.0]]:
		k.bx("maho", -W, 0.002, q[0], W, 0.038, q[1], 0.004)
	k.bx("glass", -W + 0.03, 0.016, -D + 0.03, W - 0.03, 0.022, -0.03, 0.0)
	k.pop()
	if open:
		k.tube("maho", PackedVector3Array([Vector3(0.52, 0.26, -L + 0.02), Vector3(0.50, 0.95, -L + 0.05)]), 0.014, 6, true)
	k.pop()
	k.sol_box(at.x - W, at.y, at.z - L, at.x + W, at.y + 0.45, at.z + L)
	var g: RefCounted = z.grow()
	for i in 4:
		for j in 6:
			if (i * 7 + j * 5) % 13 != 0:      # (one or two have not come up)
				g.put(what[0], at + Vector3(-0.52 + 0.345 * i, 0.165, -0.72 + 0.29 * j), INF, float(what[1]))


# ------------------------------------------------------------------ the week
## THE KITCHEN'S SEVEN FIELDS, a day's dinner to each. Beds of black earth walled with fitted stone, water standing between them: by day it takes the sun's
## warmth, by night it gives it back, and no frost comes near. The bath's cold pool fills them at the south end, a grating lets out what is over
static func _week(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var x1 := FIELD + 7.0 * DAY
	k.flat("wa.tarn", Cd.rect2(FIELD - 0.4, -5.72, x1 + 0.1, 16.9), WATER)
	for q: Array in [[FIELD - 0.62, -5.75, FIELD - 0.38, 3.85], [FIELD - 0.62, 6.15, FIELD - 0.38, 17.0], [x1 + 0.05, -5.75, x1 + 0.30, 3.85], [x1 + 0.05, 6.15, x1 + 0.30, 17.0]]:
		k.bx("poly", q[0], -0.2, q[1], q[2], 0.50, q[3], 0.02, "b")
		k.sol_box(q[0], 0.0, q[1], q[2], 0.55, q[3])
	# the dam between them, that one walks on
	k.bx("cu.wh", FIELD - 2.2, -0.1, 3.8, x1 + 0.3, 0.302, 6.2, 0.0, "b")
	for w: float in [3.72, 6.12]:
		k.bx("cal", FIELD - 0.4, 0.28, w, x1 + 0.1, 0.46, w + 0.16, 0.02, "b")
		k.sol_box(FIELD - 0.4, 0.2, w, x1 + 0.1, 0.50, w + 0.16)
	var days := [["wh", [["quin", 0.44, 1.0, 0.0], ["thule.pk", 0.42, 1.0, -0.37], ["quin", 0.44, 1.0, 0.0]]], ["gr", [["beans", 0.50, 0.9, 0.0], ["greens", 0.36, 1.1, 0.0], ["umbra", 0.62, 0.8, 0.0]]],
		["cr", [["quin.cr", 0.42, 1.1, 0.0], ["annatto", 0.60, 1.0, 0.0], ["quin.cr", 0.42, 1.0, 0.0]]], ["go", [["rice", 0.30, 1.0, 0.0], ["thule.go", 0.42, 1.0, -0.40], ["quin.go", 0.42, 1.0, 0.0]]],
		["vi", [["quin.vi", 0.42, 1.0, 0.0], ["cabb.vi", 0.38, 1.2, 0.0], ["thule.vi", 0.44, 1.0, -0.36]]], ["sf", [["quin.sf", 0.42, 1.0, 0.0], ["melon", 0.52, 1.1, 0.0], ["saffron", 0.19, 1.2, 0.0]]],
		["bl", [["flaxb", 0.27, 1.0, 0.0], ["cabb.bl", 0.38, 1.2, 0.0], ["flaxb", 0.27, 1.05, 0.0]]]]
	for d in 7:
		for b in 3:
			var x := FIELD + d * DAY + b * DAY / 3.0 + 0.5
			var what: Array = days[d][1][b]
			for q: Array in [[-4.9, 3.0], [7.0, 15.9]]:
				k.bx("poly", x, -0.2, q[0], x + BED, 0.56, q[1], 0.03, "b")
				k.flat("soil", Cd.rect2(x + 0.13, float(q[0]) + 0.13, x + BED - 0.13, float(q[1]) - 0.13), 0.566)
				k.sol_box(x, -0.2, q[0], x + BED, 0.60, q[1])
				var gap: float = what[1]
				var nx := maxi(1, roundi((BED - 0.32) / gap))
				var nz := roundi((float(q[1]) - float(q[0]) - 0.4) / gap)
				for i in nx:
					for w in nz:
						if rng.randf() < 0.97:
							g.put(what[0], Vector3(x + 0.16 + (BED - 0.32) * (i + 0.5) / nx + rng.randf_range(-0.05, 0.05), 0.55 + float(what[3]), float(q[0]) + 0.2 + (w + 0.5) * gap + rng.randf_range(-0.05, 0.05)), INF, what[2])
		# the day's post, by the way: its bead, as many pips as its place in the week
		var P := Vector3(FIELD + d * DAY + DAY * 0.5 + 0.02, 0.3, 6.5)
		k.put(_daypost(k), Transform3D(Basis.IDENTITY, P))
		for i in d + 1:
			k.bx("trav", P.x - 0.055, P.y + 0.92 + 0.050 * i, P.z - 0.104, P.x + 0.055, P.y + 0.938 + 0.050 * i, P.z - 0.085, 0.0)
		z.thing({"id": "week.%d" % (d + 1), "p": P + Vector3(0, 1.2, 0), "kind": "read", "reach": 2.4})
	# where the water comes in, out of a clay mouth in the south wall, and where it goes out
	var f := Flow.new()
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(FIELD + 2.2, 1.35, 17.0)))
	k.lathe_z("trav", Vector3(0, 0, -0.02), 0.34, 0.10, 24)
	k.tube("trav", PackedVector3Array([Vector3(0, 0, 0.0), Vector3(0, 0.02, 0.22), Vector3(0, -0.06, 0.36)]), [0.13, 0.115, 0.13], 14)
	k.pop()
	f.arc(Vector3(FIELD + 2.2, 1.27, 16.62), Vector3(0, -0.1, -0.7), WATER, 0.055, 0.07, 8, 14)
	f.build(z, "GardenFeed", {"rate": 1.3, "opacity": 0.8, "far": 70.0})
	Flow.foam(z, Vector3(FIELD + 2.2, WATER + 0.01, 16.2), 0.4)
	k.bx("bron", x1 - 0.72, WATER - 0.02, -5.6, x1 - 0.02, WATER + 0.05, -5.02, 0.01)
	for i in 6:
		k.bx("blk", x1 - 0.66 + 0.105 * i, WATER + 0.045, -5.54, x1 - 0.60 + 0.105 * i, WATER + 0.056, -5.08, 0.0, "b")
	# the sweep, for the watering pots
	var s := Vector3(40.9, 0.3, 11.0)
	for e: float in [-0.42, 0.42]:
		k.tube("maho", PackedVector3Array([s + Vector3(-0.2, -0.1, e), s + Vector3(-0.2, 2.5, e * 0.8)]), 0.07, 8, true)
	k.tube("bron", PackedVector3Array([s + Vector3(-0.2, 2.35, -0.4), s + Vector3(-0.2, 2.35, 0.4)]), 0.028, 8, true)
	k.tube("maho", PackedVector3Array([s + Vector3(-1.05, 1.45, 0.0), s + Vector3(-0.2, 2.42, 0.0), s + Vector3(2.05, 4.75, 0.0)]), [0.075, 0.065, 0.035], 8, true)
	k.ball("ad.br", s + Vector3(-1.05, 1.38, 0.0), 0.27, 14, 0.85)
	k.tube("rope", PackedVector3Array([s + Vector3(2.05, 4.75, 0), s + Vector3(2.1, 0.95, 0)]), 0.011, 5)
	k.push(Transform3D(Basis.IDENTITY, s + Vector3(2.1, 0.42, 0)))
	k.lathe("leath", PackedVector2Array([v2(0.0, 0.0), v2(0.14, 0.0), v2(0.19, 0.30), v2(0.175, 0.30), v2(0.13, 0.05), v2(0.0, 0.05)]), 16)
	k.tube("bron", PackedVector3Array([Vector3(-0.18, 0.29, 0), Vector3(-0.10, 0.46, 0), Vector3(0, 0.52, 0), Vector3(0.10, 0.46, 0), Vector3(0.18, 0.29, 0)]), 0.010, 6)
	k.pop()
	k.bx("cu.gy", 39.95, 0.25, 12.2, 41.4, 0.78, 13.0, 0.03, "b")
	k.flat("wa.pool", Cd.rect2(40.07, 12.32, 41.28, 12.88), 0.785)
	k.sol_box(39.95, 0.3, 12.2, 41.4, 0.8, 13.0)
	z.thing({"id": "week.sweep", "p": s + Vector3(0.2, 1.4, 0), "kind": "use", "reach": 2.4})
	# the last Sultan's robe of state, on two sticks. It has kept off nothing but the rain
	var c := Vector3(FIELD + 3.0 * DAY + DAY / 3.0 + 0.5 + BED * 0.5, 0.56, 11.4)
	k.tube("willow", PackedVector3Array([c + Vector3(0, -0.2, 0), c + Vector3(0.01, 2.32, 0)]), 0.032, 8, true)
	k.tube("willow", PackedVector3Array([c + Vector3(-1.06, 1.76, 0.02), c + Vector3(1.08, 1.86, 0.02)]), 0.024, 8, true)
	k.put(Craft.robe(k, "da.#6e5a34", "sk.br", 1.55), Transform3D(Basis.IDENTITY.scaled(Vector3(1.75, 1.0, 1.75)), c + Vector3(0, 1.90, 0)))
	for e: float in [-1.0, 1.0]:      # the sleeves
		var rows: Array = []
		for i in 6:
			var row := PackedVector3Array()
			var t := i / 5.0
			for q in 13:
				var a := TAU * q / 12.0
				row.append(c + Vector3(e * lerpf(0.20, 0.92, t), 1.82 + 0.04 * e * t - 0.16 * t * (1.0 - sin(a)) - 0.05, 0.0) + Vector3(0, sin(a) * lerpf(0.13, 0.20, t), cos(a) * lerpf(0.12, 0.17, t)))
			rows.append(row)
		k.sheet("da.#6e5a34", rows, true, -e, true)
	for q: Array in [[-0.98, 1.79, 0.4], [1.02, 1.88, -0.6]]:
		k.put(Sets.bird(k, "cu.bk", "cu.bk"), Transform3D(Basis(Vector3.UP, q[2]).scaled(Vector3.ONE * 1.9), c + Vector3(q[0], q[1], 0.02)))
	z.thing({"id": "week.scarecrow", "p": Vector3(c.x, 1.9, 7.4), "kind": "look", "reach": 3.6})


static func _daypost(k: Cd) -> String:
	var nm := "daypost"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.taper("cu.sl", Cd.rect2(-0.11, -0.10, 0.11, 0.10), -0.1, Cd.rect2(-0.085, -0.085, 0.085, 0.085), 1.62, {"top": true})
	p.sol_cyl(Vector3.ZERO, 0.12, 2.0)
	return nm


# ------------------------------------------------------------------ the pigeons and the bees
## THE PIGEON TOWER: nine hundred holes, as many as the Ledger Hall has. Nobody has ever found out which was built to match which
static func _tower(z: Node3D, k: Cd) -> void:
	var y := 0.3
	k.flat("grav", Cd.rect2(FIELD + 7.0 * DAY + 0.3, -5.8, 107.4, 17.0), y)
	k.push(Transform3D(Basis.IDENTITY, Vector3(101.8, y, 0.6)))
	k.lathe("poly", PackedVector2Array([v2(2.95, -0.2), v2(2.82, 1.1), v2(2.70, 1.1)]), 48)
	k.lathe("haz", PackedVector2Array([v2(2.70, 1.1), v2(2.40, 7.55)]), 48)
	k.lathe("lime", PackedVector2Array([v2(2.415, 7.50), v2(2.40, 8.10)]), 48)      # (snakes cannot climb it)
	k.honey(["haz", "lime", "haz"], "lime", Cd.ring(48, 2.40), 8.06, 3, 0.31, 0.20, 0.15, {"closed": true, "outs": PackedFloat32Array([-0.15, -0.15, -0.15])})
	k.lathe("haz", PackedVector2Array([v2(2.40, 8.05), v2(2.40, 8.64)]), 48)
	k.lathe("haz", PackedVector2Array([v2(2.86, 8.62), v2(2.86, 9.34), v2(2.62, 9.34), v2(2.62, 8.70)]), 48)
	k.lathe("clay", PackedVector2Array([v2(2.64, 8.72), v2(0.0, 8.84)]), 48)
	# the little tower on it, by whose windows they come and go
	k.lathe("haz", PackedVector2Array([v2(1.30, 8.75), v2(1.24, 10.70), v2(1.40, 10.78), v2(1.40, 10.95), v2(1.30, 11.0)]), 32)
	k.lathe("lime", PackedVector2Array([v2(1.31, 11.0), v2(1.16, 11.42), v2(0.72, 11.80), v2(0.0, 11.95)]), 32)
	for i in 12:
		var a := TAU * (i + 0.5) / 12.0
		k.push(Transform3D(Basis(Vector3.UP, -a + PI * 0.5) * Basis(Vector3.RIGHT, -0.03), Vector3(cos(a) * 1.262, 9.30, sin(a) * 1.262)))
		k.plate("blk", Cd.outline("persian", 0.34, 0.86, 6), 0.012)
		k.pop()
	var nest := k.piece("nest", 70.0)
	nest.lathe_z("blk", Vector3(0, 0, -0.012), 0.070, 0.014, 9)
	nest.bx("haz", -0.10, -0.105, 0.0, 0.10, -0.075, 0.09, 0.0)
	k.shadeless("nest")
	for r in 25:
		var h := 1.75 + 0.235 * r
		var R := lerpf(2.70, 2.40, (h - 1.1) / 6.45)
		for i in 36:
			var a := TAU * (i + 0.5 * (r % 2)) / 36.0
			k.put("nest", Transform3D(Basis(Vector3.UP, -a + PI * 0.5) * Basis(Vector3.RIGHT, -0.047), Vector3(cos(a) * R, h, sin(a) * R)))
	k.bx("lime", -0.72, -0.1, 2.2, 0.72, 2.06, 3.04, 0.02, "bn")      # a door for one who stoops, in a thickness of its own
	k.bx("beam.k", -0.82, 2.02, 2.2, 0.82, 2.20, 3.12, 0.015, "n")
	k.bx("trav", -0.62, -0.1, 2.9, 0.62, 0.10, 3.34, 0.02, "b")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.10, 3.04)))
	k.plate("pt.bk", Cd.outline("trap", 1.02, 1.78, 2), 0.008)
	k.plate("wal", Cd.outline("trap", 0.78, 1.62, 2), 0.016)
	k.pop()
	k.sol_cyl(Vector3.ZERO, 2.85, 9.0)
	k.pop()
	var rng := RandomNumberGenerator.new()
	rng.seed = 900
	for i in 46:
		var a := rng.randf() * TAU
		var up := i < 22
		var r := 2.74 if up else rng.randf_range(3.4, 5.0)
		k.put(Sets.bird(k, ["pt.gy", "pt.wh", "pt.gy", "cu.bk"][i % 4], "cu.bk"), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * 1.9), Vector3(101.8 + cos(a) * r, y + (9.34 if up else 0.0), 0.6 + sin(a) * r)))
	z.thing({"id": "tower.pigeons", "p": Vector3(101.8, 1.8, 4.0), "kind": "look", "reach": 3.4})
	# the bees live in clay pipes, laid like firewood
	var pipe := k.piece("hive")
	pipe.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	pipe.lathe("ad.oc", PackedVector2Array([v2(0.0, -0.95), v2(0.17, -0.93), v2(0.18, 0.0), v2(0.15, 0.02), v2(0.0, 0.02)]), 14)
	pipe.pop()
	pipe.lathe_z("blk", Vector3(0, -0.04, 0.016), 0.028, 0.006, 8)
	for i in 38:
		var row := 0 if i < 14 else 1 if i < 27 else 2
		var c: int = i - [0, 14, 27][row]
		k.put("hive", Transform3D(Basis(Vector3.UP, PI), Vector3(99.0 + 0.385 * c + 0.19 * row, y + 0.36 + 0.34 * row, 15.4)))
	k.bx("poly", 98.7, y - 0.1, 15.3, 104.6, y + 0.18, 16.5, 0.02, "b")
	k.bx("clay", 98.6, y + 1.38, 15.1, 104.7, y + 1.50, 16.6, 0.03)
	k.sol_box(98.7, y, 15.3, 104.6, y + 1.4, 16.5)
	z.thing({"id": "tower.bees", "p": Vector3(101.6, 1.2, 15.0), "kind": "look", "reach": 2.6})
	z.thing({"id": "tower.honey", "p": Vector3(98.2, 0.9, 14.0), "kind": "take", "reach": 2.0})
	k.put(Parts.jar(k, 0.5, "gz.#96691c", "cu.#54402f"), Transform3D(Basis.IDENTITY, Vector3(98.2, y, 14.0)))
	k.put(Garden.bench(k, 1.9, "cu.sl"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(97.0, y, 10.0)))


# ------------------------------------------------------------------ the bath walk
static func _bath_walk(z: Node3D, k: Cd) -> void:
	var a := 33.3
	var b := 43.7
	# it climbs a little at either end; a strip of copper shows where the pipe is
	for q: Array in [[17.6, 23.6, 0.3, 0.9], [23.6, 59.4, 0.9, 0.9], [59.4, 62.4, 0.9, 1.2]]:
		var n := Vector3(0, float(q[1]) - float(q[0]), -(float(q[3]) - float(q[2]))).normalized()
		for s: Array in [[a, 37.65, "brk", 0.0], [38.35, b, "brk", 0.0], [37.65, 38.35, "copp", 0.006]]:
			k.quad(s[2], Vector3(s[0], float(q[2]) + float(s[3]), q[0]), Vector3(s[1], float(q[2]) + float(s[3]), q[0]), Vector3(s[1], float(q[3]) + float(s[3]), q[1]), Vector3(s[0], float(q[3]) + float(s[3]), q[1]), n)
	for i in 7:
		var w := 25.6 + 5.6 * i
		k.bx("bron", 37.7, 0.88, w - 0.30, 38.3, 0.925, w + 0.30, 0.01, "b")
		for s in 5:
			k.bx("blk", 37.78 + 0.10 * s, 0.92, w - 0.25, 37.82 + 0.10 * s, 0.931, w + 0.25, 0.0, "b")
		if i % 2 == 0:
			Garden.steam(z, Vector3(38.0, 0.95, w), 0.3, {"n": 12, "size": 1.1, "up": 0.5, "a": 0.10, "life": 4.0, "far": 60.0})
	# the lines: towels, as they come out of the wash
	var pole := k.piece("washpole")
	pole.bx("cu.gy", -0.2, -0.3, -0.2, 0.2, 0.45, 0.2, 0.03, "b")
	pole.lathe("willow", PackedVector2Array([v2(0.085, 0.45), v2(0.062, 5.36), v2(0.0, 5.40)]), 9)
	pole.sol_cyl(Vector3.ZERO, 0.18, 3.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for w: float in [24.4, 26.7, 29.0, 31.3, 49.9, 52.2, 54.5, 56.8]:      # (before the bath's front there is nothing over one's head but sky)
		for x: float in [a + 0.55, b - 0.55]:
			k.put("washpole", Transform3D(Basis.IDENTITY, Vector3(x, 0.9, w)))
		var line := PackedVector3Array()
		for q in 13:
			var t := q / 12.0
			line.append(Vector3(lerpf(a + 0.55, b - 0.55, t), 6.1 - 1.5 * t * (1.0 - t), w))
		k.tube("rope", line, 0.012, 5)
		var x := a + 1.15
		while x < b - 1.9:
			var wide := rng.randf_range(0.9, 1.3)
			var t := (x + wide * 0.5 - a - 0.55) / (b - a - 1.1)
			k.put(_towel(k, rng.randi() % 5), Transform3D(Basis.IDENTITY.scaled(Vector3(wide, 1.0, 1.0)), Vector3(x + wide * 0.5, 6.1 - 1.5 * t * (1.0 - t), w)))
			x += wide + rng.randf_range(0.08, 0.35)
	# the cats
	for i in 13:
		var w := 24.6 + 2.7 * i + rng.randf_range(-0.9, 0.9)
		k.put(_cat(k, i % 6), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.85, 1.12)), Vector3(38.0 + rng.randf_range(-0.42, 0.42), 0.906, w)))
	# the drinking fountain, two seats, the clogs one goes in with
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(a + 0.02, 0.9, 33.9)))
	k.bx("trav", -1.15, -0.2, 0.0, 1.15, 2.6, 0.22, 0.03, "b")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.225)))
	var arch := Cd.moved(Cd.outline("persian", 1.5, 1.9, 9), v2(0, 0.5))
	k.plate("haft.s", arch, 0.004)
	k.mould("trav", arch, Cd.prof_flat(0.0, 0.07, 0.035, 0.01), false)
	k.pop()
	k.lathe("trav.f", PackedVector2Array([v2(0.0, 0.45), v2(0.35, 0.50), v2(0.62, 0.72), v2(0.66, 0.80), v2(0.58, 0.80), v2(0.36, 0.62), v2(0.0, 0.58)]), 24, 0.0, PI)
	k.flat("wa.still", Cd.ring(24, 0.55), 0.755)
	k.tube("bron", PackedVector3Array([Vector3(0, 1.3, 0.2), Vector3(0, 1.34, 0.36), Vector3(0, 1.26, 0.44)]), 0.022, 8, true)
	k.sol_box(-1.15, 0.0, 0.0, 1.15, 2.6, 0.25)
	k.pop()
	var f := Flow.new()
	f.arc(Vector3(a + 0.47, 2.15, 33.9), Vector3(0.25, 0, 0), 1.66, 0.016, 0.018, 6, 10)
	f.build(z, "Drink", {"rate": 1.2, "far": 40.0})
	z.thing({"id": "baths.drink", "p": Vector3(a + 0.6, 1.9, 33.9), "kind": "use", "reach": 2.0})
	for w: float in [28.6, 46.6]:
		k.put(Garden.bench(k, 2.2, "trav"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(a + 0.45, 0.9, w)))
	for i in 24:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 + rng.randf_range(-0.06, 0.06)), Vector3(b - 0.35, 0.9 + 0.02, 41.9 + 0.28 * (i % 12)) + Vector3(-0.34 * (i / 12), 0.0, 0.0)))
		k.bx("plank", -0.045, 0.05, -0.13, 0.045, 0.075, 0.13, 0.008)
		k.bx("plank", -0.045, 0.0, -0.09, 0.045, 0.05, -0.06, 0.0, "b")
		k.bx("plank", -0.045, 0.0, 0.05, 0.045, 0.05, 0.08, 0.0, "b")
		k.tube("leath", PackedVector3Array([Vector3(-0.045, 0.075, 0.05), Vector3(0, 0.11, 0.045), Vector3(0.045, 0.075, 0.05)]), 0.009, 5)
		k.pop()
	z.thing({"id": "baths.clogs", "p": Vector3(b - 0.7, 1.2, 43.4), "kind": "take", "reach": 2.4})
	z.thing({"id": "baths.cats", "p": Vector3(38.0, 1.1, 31.0), "kind": "look", "reach": 2.6})
	z.thing({"id": "baths.towels", "p": Vector3(38.0, 3.4, 38.6), "kind": "look", "reach": 4.0})
	for w: float in [22.6, 48.0]:
		Garden.lamp(z, Vector3(a + 0.6, 0.9, w), 1.9, LAMP, "bron", 1.1, 7.0)
	# the gate to the lane
	var g := {"w": 3.0, "h": 3.05, "head": "flat", "n": 2, "orders": [[0.18, -0.03, "pt.bk"]], "rev": "maho", "sill": "cu.sl"}
	Garden.arch(k, Transform3D(Basis.IDENTITY, Vector3(38.0, 1.2, 62.5)), 2.2, 3.8, 0.7, g, {"foot": "cu.gy"})
	Garden.wall(z, v2(33.2, 62.5), v2(35.8, 62.5), 1.1, 3.4, LANE, {"t": 0.6, "cap": "cu.bk"})
	Garden.wall(z, v2(40.2, 62.5), v2(62.4, 62.5), 1.1, 3.4, LANE, {"t": 0.6, "cap": "cu.bk"})
	Garden.wall(z, v2(43.8, 62.2), v2(43.8, 49.2), 0.85, 2.7, LANE, {"t": 0.6, "cap": "cu.bk"})


static func _towel(k: Cd, j: int) -> String:
	var nm := "towel_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var h: float = [2.1, 1.7, 2.4, 1.9, 2.2][j]
	for s: float in [-1.0, 1.0]:      # over the line, one end longer than the other
		var L := h if s > 0.0 else h * 0.62
		Parts.cloth(p, "fl.wh", 1.0, L, 6, 7, func(u: float, v: float) -> Vector3: return Vector3(u - 0.5, 0.012 - v * L, s * (0.014 + 0.03 * v) + 0.02 * sin(u * 9.0 + j) * v), true, true)
		if j % 2 == 0:
			for t: float in [0.10, 0.17]:
				Parts.cloth(p, "fl.nv", 1.0, 0.035, 6, 1, func(u: float, v: float) -> Vector3:
					var y := L - t - v * 0.035
					return Vector3(u - 0.5, 0.012 - y, s * (0.018 + 0.03 * y / L) + 0.02 * sin(u * 9.0 + j) * y / L), true, true)
	return nm


## a cat, asleep: 34 cm of it
static func _cat(k: Cd, j: int) -> String:
	var nm := "cat_%d" % j
	if k.has_part(nm):
		return nm
	var coat: String = ["vt.#8a5c36", "vt.bk", "vt.#c9bfac", "vt.#5a5853", "vt.#9c8764", "vt.#46331f"][j]
	var p := k.piece(nm, 60.0)
	if j % 3 != 2:      # rolled up
		var body := PackedVector3Array()
		var r: Array = []
		for i in 12:
			var t := i / 11.0
			var a := 0.5 + 4.4 * t
			body.append(Vector3(cos(a) * 0.105, 0.062 + 0.012 * sin(PI * t), sin(a) * 0.105))
			r.append(0.045 + 0.042 * sin(PI * clampf(t * 1.15, 0.0, 1.0)))
		p.tube(coat, body, r, 12, true)
		p.ball(coat, Vector3(0, 0.055, 0), 0.075, 10, 0.9)
		var tail := PackedVector3Array()
		for i in 9:
			var a := 4.7 + 2.3 * i / 8.0
			tail.append(Vector3(cos(a) * lerpf(0.13, 0.165, i / 8.0), 0.028, sin(a) * lerpf(0.13, 0.165, i / 8.0)))
		p.tube(coat, tail, [0.026, 0.025, 0.024, 0.023, 0.022, 0.021, 0.019, 0.016, 0.009], 8, true)
		_cathead(p, coat, Vector3(cos(0.35) * 0.115, 0.082, sin(0.35) * 0.115), 1.9)
	else:      # on its side, as long as it goes
		p.tube(coat, PackedVector3Array([Vector3(-0.17, 0.055, 0), Vector3(-0.10, 0.068, 0.01), Vector3(0.0, 0.070, 0.0), Vector3(0.11, 0.062, 0.0), Vector3(0.17, 0.052, 0.0)]), [0.045, 0.066, 0.070, 0.058, 0.040], 12, true)
		for q: Array in [[-0.12, 0.10], [-0.08, 0.13], [0.11, 0.14], [0.14, 0.11]]:
			p.tube(coat, PackedVector3Array([Vector3(q[0], 0.035, 0.03), Vector3(float(q[0]) * 1.15, 0.022, float(q[1]) + 0.06)]), [0.024, 0.016], 7, true)
		p.tube(coat, PackedVector3Array([Vector3(-0.19, 0.03, 0), Vector3(-0.27, 0.02, 0.05), Vector3(-0.35, 0.02, 0.03), Vector3(-0.40, 0.02, -0.03)]), [0.022, 0.020, 0.018, 0.009], 7, true)
		_cathead(p, coat, Vector3(0.225, 0.052, 0.01), 0.3)
	return nm


static func _cathead(p: Cd, coat: String, at: Vector3, turn: float) -> void:
	p.push(Transform3D(Basis(Vector3.UP, turn), at))
	p.ball(coat, Vector3.ZERO, 0.047, 12, 0.88)
	p.ball("vt.cm", Vector3(0, -0.014, 0.034), 0.022, 8, 0.8)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.BACK, -s * 0.28), Vector3(s * 0.026, 0.030, 0.002)))
		p.lathe(coat, PackedVector2Array([v2(0.018, 0.0), v2(0.010, 0.020), v2(0.0, 0.036)]), 5)
		p.pop()
	p.pop()


# ------------------------------------------------------------------ Smoke Lane
static func _smoke(z: Node3D, k: Cd) -> void:
	var y := 1.2
	k.flat("cobb", Cd.rect2(-2.2, 62.3, 57.0, 69.4), y)
	k.quad("cobb", Vector3(57.0, y, 62.3), Vector3(64.4, y + 0.592, 62.3), Vector3(64.4, y + 0.592, 69.4), Vector3(57.0, y, 69.4), Vector3(-0.08, 1, 0).normalized())
	Garden.wall(z, v2(-1.2, 69.5), v2(62.4, 69.5), y, 3.6, LANE, {"t": 0.7, "cap": "cu.bk", "foot": "poly"})
	var g := {"w": 3.0, "h": 3.05, "head": "round", "n": 9, "orders": [[0.24, 0.10, "cu.gy"]], "rev": "cu.gy", "sill": "cu.sl"}
	Garden.arch(k, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-1.4, y, 66.0)), 2.3, 3.9, 0.8, g, {"foot": "poly", "key": LANE})
	for q: Array in [[60.6, 63.75], [68.25, 69.8]]:
		Garden.wall(z, v2(-1.4, q[0]), v2(-1.4, q[1]), y, 3.3, LANE, {"t": 0.6, "cap": "cu.bk"})
	g["h"] = 4.05
	g["orders"] = [[0.24, 0.10, "cu.bk"]]
	Garden.arch(k, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(62.8, y + 0.4, 66.6)), 2.4, 5.0, 0.8, g, {"foot": "poly", "key": LANE})
	Garden.wall(z, v2(62.8, 62.3), v2(62.8, 64.25), y, 3.8, LANE, {"t": 0.6, "cap": "cu.bk"})
	# the winter's wood, ends outward
	var rng := RandomNumberGenerator.new()
	rng.seed = 63
	for i in 3:
		var p := k.piece("log_%d" % i, 90.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe("bark.c" if i != 1 else "bark.r", PackedVector2Array([v2(1.0, -1.0), v2(1.0, 0.0)]), 11)
		p.pop()
		p.lathe_z("endg", Vector3(0, 0, -0.012), 0.99, 0.014, 11)
	for bay in 7:
		var x0 := -0.2 + 4.75 * bay
		var n := 0
		var h := 0.0
		while h < 1.95:
			var x := x0 + (0.10 if n % 2 == 1 else 0.0)
			var row := 0.0
			while x < x0 + 4.15:
				var r := rng.randf_range(0.075, 0.125)
				k.put("log_%d" % (rng.randi() % 3), Transform3D(Basis.IDENTITY.scaled(Vector3(r, r, 0.95)), Vector3(x + r, y + 0.10 + h + 0.10, 62.18 + rng.randf_range(-0.03, 0.03))))
				x += r * 2.0 + 0.004
				row = maxf(row, r)
			h += 0.192
			n += 1
		for e: float in [x0 - 0.09, x0 + 4.24]:
			k.bx("maho", e - 0.06, y - 0.1, 61.2, e + 0.06, y + 2.55, 62.2, 0.01, "b")
		k.bx("maho", x0 - 0.2, y + 2.46, 61.15, x0 + 4.35, y + 2.56, 62.45, 0.01)
		k.push(Transform3D(Basis(Vector3.RIGHT, 0.16), Vector3(x0 + 2.07, y + 2.66, 61.8)))
		k.bx("brk", -2.35, 0.0, -0.8, 2.35, 0.07, 0.75, 0.01)
		k.pop()
		k.sol_box(x0 - 0.15, y, 61.2, x0 + 4.3, y + 2.5, 62.24)
	# the three smokehouses, and over the lane whatever is ready
	for i in 3:
		var c := Vector3([9.0, 21.0, 49.0][i], y, 68.0)
		k.push(Transform3D(Basis.IDENTITY, c))
		k.lathe("poly", PackedVector2Array([v2(1.52, -0.1), v2(1.46, 0.6), v2(1.40, 0.6)]), 32)
		k.lathe("adobe", PackedVector2Array([v2(1.42, 0.6), v2(1.40, 1.5), v2(1.22, 2.5), v2(0.80, 3.35), v2(0.42, 3.7), v2(0.42, 4.05), v2(0.30, 4.05), v2(0.28, 3.7)]), 32)
		k.lathe("cu.bk", PackedVector2Array([v2(0.42, 3.98), v2(0.50, 4.02), v2(0.50, 4.12), v2(0.28, 4.12)]), 24)
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -1.40)))
		k.bx("cu.bk", -0.52, 0.0, -0.10, 0.52, 1.75, 0.06, 0.03, "b")
		k.bx("iron", -0.40, 0.06, 0.05, 0.40, 1.62, 0.09, 0.01)
		for s in 5:
			k.bx("g.ember", -0.26, 0.30 + 0.09 * s, 0.085, 0.26, 0.335 + 0.09 * s, 0.096, 0.0)
		k.pop()
		k.sol_cyl(Vector3.ZERO, 1.46, 3.0)
		k.pop()
		Garden.steam(z, c + Vector3(0, 4.1, 0), 0.25, {"n": 22, "size": 2.2, "up": 1.0, "a": 0.16, "life": 6.0, "col": Color(0.62, 0.60, 0.60), "far": 160.0})
		z.omni(c + Vector3(0, 0.8, -2.1), Color(1.0, 0.40, 0.14), 0.7, 3.6, {"nogi": true})
	for i in 21:
		var x := 1.6 + 2.9 * i
		if x > 60.5:
			break
		var gate := absf(x - 38.0) < 5.0
		k.tube("maho", PackedVector3Array([Vector3(x, y + 3.95, 60.9 if x < 33.0 else 62.5), Vector3(x, y + 3.95, 69.5)]), 0.075, 8, true)
		if gate and i % 2 == 0:
			continue
		var what := i % 5
		for q in 9:
			var w := 63.5 + 0.62 * q + rng.randf_range(-0.06, 0.06)
			if w > 66.6 and absf(x - 9.0) < 1.5 or w > 66.6 and absf(x - 21.0) < 1.5 or w > 66.6 and absf(x - 49.0) < 1.5:
				continue
			k.put(_hung(k, what if q % 4 != 3 else (what + 2) % 5, q % 2), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x, y + 3.89, w)))
	z.thing({"id": "smoke.hams", "p": Vector3(16.1, 3.6, 65.0), "kind": "take", "reach": 3.0})
	z.thing({"id": "smoke.house", "p": Vector3(21.0, 2.4, 66.4), "kind": "look", "reach": 2.4})
	z.thing({"id": "smoke.wood", "p": Vector3(11.0, 2.4, 62.6), "kind": "look", "reach": 2.4})
	# ash, charcoal, pots to scour
	for i in 4:
		var x := 44.6 + 2.6 * i
		k.bx("cu.gy", x, y - 0.1, 62.85, x + 2.2, y + 0.75, 64.0, 0.03, "b")
		k.bx(["cu.bk", "pt.gy", "cu.bk", "sand"][i], x + 0.14, y + 0.60, 62.99, x + 2.06, y + 0.70, 63.86, 0.0, "b")
		k.sol_box(x, y, 62.85, x + 2.2, y + 0.8, 64.0)
	for i in 7:
		k.put(Parts.jar(k, 0.55 + 0.1 * (i % 3), [POT, "gz.br", "ad.oc"][i % 3], "ad.br"), Transform3D(Basis.IDENTITY, Vector3(27.0 + 0.62 * i, y, 68.75 - 0.2 * (i % 2))))
	for x: float in [14.0, 42.2, 56.0]:
		k.put(Parts.glass_lamp(k, 0.5, 1.2, LAMP, "iron"), Transform3D(Basis.IDENTITY, Vector3(x, y + 3.9, 66.0)))
		z.omni(Vector3(x, y + 2.9, 66.0), WARM, 1.2, 8.0, EVE)
	for q: Array in [[25.4, 67.6, 1, 0.4], [44.0, 66.0, 0, 2.0], [57.4, 68.6, 3, 1.0]]:
		k.put(_cat(k, q[2]), Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], y + 0.006, q[1])))


## what hangs over the lane: a ham, a fish, a string of peppers, onions, sausages
static func _hung(k: Cd, what: int, v: int) -> String:
	var nm := "hung_%d_%d" % [what, v]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 80.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = what * 7 + v
	p.tube("rope", PackedVector3Array([Vector3.ZERO, Vector3(0, -0.24, 0)]), 0.007, 4)
	match what:
		0:
			p.push(Transform3D(Basis(Vector3.BACK, 0.12 * (v * 2 - 1)), Vector3(0, -0.22, 0)))
			p.lathe("ad.br" if v == 0 else "leath", PackedVector2Array([v2(0.0, -0.74), v2(0.09, -0.72), v2(0.150, -0.58), v2(0.152, -0.44), v2(0.105, -0.26), v2(0.045, -0.12), v2(0.032, -0.02), v2(0.0, 0.0)]), 14)
			p.lathe("cream", PackedVector2Array([v2(0.0, -0.744), v2(0.055, -0.735), v2(0.096, -0.722)]), 12)
			p.pop()
		1:
			p.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.42)), Vector3(0, -0.24, 0)))
			p.lathe("copr" if v == 0 else "silv", PackedVector2Array([v2(0.0, -0.62), v2(0.05, -0.58), v2(0.105, -0.42), v2(0.095, -0.24), v2(0.03, -0.06), v2(0.0, -0.03)]), 12)
			p.pop()
			p.quad("copr" if v == 0 else "silv", Vector3(-0.09, -0.16, 0.0), Vector3(0.09, -0.16, 0.0), Vector3(0.02, -0.28, 0.0), Vector3(-0.02, -0.28, 0.0), Vector3.BACK)
			p.quad("copr" if v == 0 else "silv", Vector3(0.09, -0.16, 0.0), Vector3(-0.09, -0.16, 0.0), Vector3(-0.02, -0.28, 0.0), Vector3(0.02, -0.28, 0.0), Vector3.FORWARD)
		2:
			for i in 40:
				var a := i * 2.4
				var y := -0.22 - 0.017 * i
				var r := 0.05 + 0.03 * sin(PI * i / 40.0)
				p.tube("gz.cr", PackedVector3Array([Vector3(cos(a) * 0.012, y, sin(a) * 0.012), Vector3(cos(a) * r, y - 0.03, sin(a) * r), Vector3(cos(a) * (r + 0.015), y - 0.095, sin(a) * (r + 0.015))]), [0.011, 0.014, 0.004], 5)
		3:
			for i in 13:
				var a := i * 2.1
				p.ball("copp" if v == 0 else "pt.vi", Vector3(cos(a) * 0.055, -0.24 - 0.052 * i, sin(a) * 0.055), 0.043, 9, 0.88)
		_:
			for i in 4:
				var a := i * 1.57 + 0.3
				var l := PackedVector3Array()
				for q in 7:
					l.append(Vector3(cos(a) * 0.05 * sin(PI * q / 6.0) + 0.02 * cos(a), -0.2 - 0.52 * q / 6.0, sin(a) * 0.05 * sin(PI * q / 6.0) + 0.02 * sin(a)))
				p.tube("pt.ma" if v == 0 else "ad.br", l, [0.012, 0.028, 0.031, 0.031, 0.031, 0.028, 0.010], 7, true)
	return nm


# ------------------------------------------------------------------ between things
static func _things(z: Node3D, k: Cd) -> void:
	# trees behind the street's north side, where the Treasury ends
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	Garden.wall(z, v2(17.3, NORTH - 0.75), v2(37.6, NORTH - 0.75), 0.0, 2.6, "pt.wh", {"t": 0.6, "cap": "cu.bk"})
	k.flat("lawn", Cd.rect2(16.6, -75.0, 39.0, -21.0), -0.02)
	for q: Array in [[20.6, -24.6, "parrotia", 0.8], [28.0, -27.0, "flame", 0.62], [35.2, -24.8, "maple", 0.85], [22.4, -34.0, "maple", 0.8], [32.6, -36.4, "parrotia", 0.95], [21.0, -45.0, "flame", 0.7],
			[30.0, -48.0, "maple", 0.95], [23.0, -58.0, "parrotia", 0.95], [33.6, -61.0, "flame", 0.66]]:
		g.put(q[2], Vector3(q[0], -0.05, q[1]), INF, q[3])
	for i in 420:
		var p := v2(rng.randf_range(17.2, 38.4), rng.randf_range(-74.0, -22.0))
		if v2(p.x + 100.0 - 168.0, p.y + 80.0 - 43.0).length() > 32.0:
			g.put(["themeda", "firelily", "fern", "stipa.go", "poppy", "themeda"][rng.randi() % 6], Vector3(p.x, -0.02, p.y), INF, 1.05)
	# before the Chancellery: eight paths, one to each door. They begin at the wall, all but one, and nobody has ever worn them
	k.quad("lawn", Vector3(1.4, 0.3, 17.7), Vector3(33.2, 0.3, 17.7), Vector3(33.2, 0.9, 22.6), Vector3(1.4, 0.9, 22.6), Vector3(0, 1, -0.122).normalized())
	k.flat("trav", Cd.rect2(1.4, 22.58, 33.2, 23.4), 0.9)
	var tilt := Transform3D(Basis(Vector3.RIGHT, -atan2(0.6, 4.9)), Vector3(0, 0.3, 17.7))
	var doors := [4.0, 7.6, 11.0, 14.6, 18.4, 22.2, 26.0, 29.8]
	k.push(tilt)
	for j in 8:
		var x: float = doors[j]
		if j == 2:
			k.flat("cobb", Cd.rect2(x - 1.0, 0.0, x + 1.0, 4.95), 0.010)
			continue
		for i in 7:
			k.bx("cu.#a39a88", x - 0.62, -0.05, 0.08 + 0.70 * i, x + 0.62, 0.016, 0.72 + 0.70 * i, 0.008, "b")
	k.pop()
	var edge := [1.5]
	for x: float in doors:
		edge.append(x - 0.92)
		edge.append(x + 0.92)
	edge.append(33.1)
	var level := func(_x: float, w: float) -> float: return 0.3 + (w - 17.7) * 0.6 / 4.9
	for j in 9:
		var a: float = edge[2 * j]
		var b: float = edge[2 * j + 1]
		if j == 3:
			a += 0.12
		if j == 2:
			b -= 0.12
		for w: float in [18.15, 22.15]:
			g.hedge(k, Vector3(a, level.call(a, w) - 0.05, w), Vector3(b, level.call(b, w) - 0.05, w), 0.42, 0.44, "sprig", true)
		g.bed(["eve", "sprig", "cup.wh", "eve", "silver", "cup.wh"], Cd.rect2(a + 0.05, 18.4, b - 0.05, 21.9), level, 0.30, {"drift": 1.4, "s": 0.85})
		g.put("cypress", Vector3((a + b) * 0.5, level.call(0.0, 20.9) - 0.06, 20.9), INF, 0.42)
	z.thing({"id": "seals.paths", "p": Vector3(7.6, 0.8, 20.4), "kind": "look", "reach": 2.6})
