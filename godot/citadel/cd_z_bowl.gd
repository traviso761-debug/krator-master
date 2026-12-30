extends RefCounted
## THE BOWL OF CLIMATES (2026-12-24; again on 12-25, PLAN.md 2a). *An amphitheatre with nobody in the seats but plants, and nothing on the stage but steam.* Seven rings of
## fitted stone, a metre each, as the hill people of the south cut them for their corn: every ring its own weather. The upper two are Oidong's, rust and ox-blood; the
## three in the middle Opal Valley's, silver; the lowest two the Rift's, nearly black, where the baths' hot waste goes round under the floor in pipes before it is let
## go. At the bottom a white pool, and in it a white willow whose foot the water has turned to stone. One light: the noon, going down the rings.
## Across it all, from rim to rim, one line of bronze: at noon the shadow of a mast lies on it, near the rim at midsummer, on the fourth ring when day and night are
## equal, in the water once in the autumn and once in the spring, and in midwinter it climbs the third wall on the other side.
## In a bay of the white wall lies a marble hand as long as two men, its arm coming out of the wall. The wall was built round it. Nobody has the rest.
## One chord: grey stone, bronze, white; the colour is the plants'.
## Axes: the zone's own (168, -1.2, 43): x east, z south; the rim at 0, the bottom at -7. An angle a is the way (cos a, sin a): 0 east, 90 degrees south.
const Cd := preload("res://citadel/cd_kit.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Life := preload("res://citadel/cd_life.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Cast := preload("res://citadel/cd_cast.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")

const R := [28.0, 25.6, 22.4, 19.2, 16.0, 12.8, 9.6, 6.4]      # ring j lies between R[j + 1] and R[j], j metres down
const STONE := "cu.#8b8475"               # what is dressed: the brinks, the stairs
const DARK := "cu.#55514a"
const LIME := "pt.wh"
const GLOW := Color(1.0, 0.70, 0.38)
const AXIS := 2.42601                    # the guests' stair comes down from the south-west,
const WATER := -0.785398                 # the water from over against it
const STEPS := [0.0, 124.0, 72.6, 21.1, -30.3, -66.0, -133.1, 184.0]      # where the gardeners' steps come up to the brink of each wall (degrees): once round, with the sun
const BENCH := [0.0, 200.0, 246.0, 292.0, 62.0, 20.0, 240.0, 30.0]
const POOL := 3.5
const WALL := 29.6                       # the white wall round it all: its inner face,
const BACK := 30.15
const TALL := 2.5
const BAY := 2.55                        # half as wide as the Hand's bay,
const SLAB := 2.10                       # half as wide as the black wall it hangs over, and how high that is
const HIGH_ := 5.45
const DEEP := 3.85                       # and how far it goes back
const SIZE := 2.3                        # the Hand, from the wrist to the tip of the middle finger
const LINE := 0.24                       # half as wide as the stone the meridian lies in
const SEG := 96


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func pol(a: float, r: float) -> Vector2:
	return v2(cos(a) * r, sin(a) * r)


## a frame at the angle a, r from the middle: x outward, z toward the greater angle
static func rad(a: float, r := 0.0, y := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * r, y, sin(a) * r))


## ... and one that looks in (its z is the way to the middle) or out
static func look_in(a: float, r: float, y := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -a - PI * 0.5), Vector3(cos(a) * r, y, sin(a) * r))


static func look_out(a: float, r: float, y := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -a + PI * 0.5), Vector3(cos(a) * r, y, sin(a) * r))


static func _brink(j: int) -> float:      # the inner edge of ring j
	return float(R[j + 1]) if j < 7 else POOL + 0.05


static func ground(x: float, z: float) -> float:
	var r := v2(x, z).length()
	if r < 1.2:
		return -6.75
	if r < POOL - 0.1:
		return -7.5
	var j := 0
	while j < 7 and r < float(R[j + 1]) - 0.25:
		j += 1
	return -float(j)


# ------------------------------------------------------------------ the building of it
static func build(z: Node3D) -> void:
	var k: Cd = z.k
	z.set_meta("plants_far", 1.5)
	z.set_meta("start", [Vector3(-27.4, 0.0, 23.8), -49.0])
	Garden.floor_(z, -32.0, -32.0, 32.0, 32.0, 0.4, func(x: float, w: float) -> float: return ground(x, w), "Rings")
	_rings(k)
	_round(z, k)
	_meridian(z, k)
	_stair(z, k)
	_flying(k)
	_eye(z, k)
	_water(z, k)
	_hand(z, k)
	_portal(z, k)
	_strangers(z, k)
	_things(z, k)
	_sown(z)
	Life.flutter(z, 180, {"kinds": [Life.MORPHO, Life.HELICON, Life.BIRDWING, Life.MORPHO, Life.SWALLOWTAIL], "wide": Vector3(3.0, 1.5, 3.0), "size": Vector2(0.040, 0.074)})      # (where it is warm and wet)
	Life.swallows(z, Vector3(0.0, 7.0, 0.0), Vector3(26.0, 5.0, 26.0), 9)


## the rings themselves: a metre of fitted stone under a brink of dressed stone; at its foot a bed, then the way
static func _rings(k: Cd) -> void:
	for j in range(1, 8):
		var r: float = R[j]
		var y1 := -float(j - 1)
		var y0 := -float(j)
		k.lathe("poly", PackedVector2Array([v2(r, y1 - 0.16), v2(r, y0 - 0.02)]), SEG)
		var gap := 1.5 / r
		k.lathe(STONE, PackedVector2Array([v2(r + 0.36, y1), v2(r + 0.36, y1 + 0.055), v2(r + 0.345, y1 + 0.07), v2(r - 0.055, y1 + 0.07), v2(r - 0.07, y1 + 0.055), v2(r - 0.07, y1 - 0.16), v2(r, y1 - 0.16)]), SEG, AXIS + gap, AXIS + TAU - gap)
		# the way, its border, the bed
		var b := _brink(j) + 0.36
		var w := 0.86 if j < 7 else 1.10
		var cut := 1.9 / (b + w)
		k.lathe("surk", PackedVector2Array([v2(b + w, y0), v2(b - 0.02, y0)]), SEG)
		k.lathe(DARK, PackedVector2Array([v2(b + w + 0.10, y0 - 0.02), v2(b + w + 0.10, y0 + 0.06), v2(b + w, y0 + 0.06), v2(b + w, y0 - 0.02)]), SEG, AXIS + cut, AXIS + TAU - cut)
		cut = 1.96 / (b + w + 0.09)
		k.lathe("soil", PackedVector2Array([v2(r + 0.02, y0 + 0.03), v2(lerpf(b + w, r, 0.5), y0 + 0.045), v2(b + w + 0.09, y0 + 0.03)]), SEG, AXIS + cut, AXIS + TAU - cut)
		# on the brink a lamp every eight feet: a stone cup with butter in it
		var n := roundi(TAU * r / 2.45)
		for q in n:
			var a := TAU * (q + 0.5) / n
			var p := pol(a, r)
			if absf(angle_difference(a, AXIS)) * r > 1.9 and absf(angle_difference(a, WATER)) * r > 0.6 and absf(p.x) > 0.5:
				k.put(_cup(k), rad(a, r + 0.13, y1 + 0.068))
	k.lathe(STONE, PackedVector2Array([v2(28.0, 0.0), v2(25.94, 0.0)]), SEG)
	k.lathe(DARK, PackedVector2Array([v2(28.12, -0.02), v2(28.12, 0.012), v2(28.0, 0.012), v2(28.0, -0.02)]), SEG)
	k.lathe("surk", PackedVector2Array([v2(WALL + 0.02, 0.0), v2(28.10, 0.0)]), SEG)


static func _cup(k: Cd) -> String:
	var nm := "bcup"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 110.0)
	p.lathe(DARK, PackedVector2Array([v2(0.055, 0.0), v2(0.050, 0.02), v2(0.085, 0.055), v2(0.092, 0.085), v2(0.080, 0.088), v2(0.070, 0.070)]), 14)
	p.lathe("ln.#ffb765", PackedVector2Array([v2(0.072, 0.072), v2(0.020, 0.078), v2(0.017, 0.100), v2(0.0, 0.128)]), 10)
	k.shadeless(nm)
	return nm


## THE YEAR. A mast stands on the northern rim, with a bronze disc on it that has a hole in the middle; a strip of bronze in a strip of stone runs from its foot due south, down
## seven walls and up seven. At noon the shadow of the disc is on it. So the year goes once down through all the climates and up again; the gardeners say it is looking for
## the one it likes. A bar across for every four weeks: from the plan's own sun (latitude -59.47; the sun stands highest on day 91)
const MAST := Vector2(0.0, -28.32)
const HIGH := 4.25


static func noon(day: float) -> float:      # how high the sun stands
	return deg_to_rad(90.0 - 59.47 + 23.5 * sin(TAU * day / 364.0))


## where the shadow of the disc's middle falls that noon: z, y; and whether it is on a wall
static func shadow(day: float) -> Array:
	var t := tan(noon(day))
	var at := func(z_: float) -> float: return HIGH - (z_ - MAST.y) * t
	for j in range(1, 8):      # going down on the near side
		var z1 := -_brink(j)
		var z_ := MAST.y + (HIGH + j) / t
		if z_ > -float(R[j]) and z_ < z1:
			return [z_, -float(j), false]
	if at.call(-POOL) > -6.9 and at.call(POOL) < -6.9:
		return [MAST.y + (HIGH + 6.9) / t, -6.9, false]
	for j in range(7, 0, -1):      # and up on the far
		var r: float = R[j]
		var z_ := MAST.y + (HIGH + j) / t
		if z_ < r and z_ > _brink(j):
			return [z_, -float(j), false]
		if at.call(r) < 1.0 - j and at.call(r) >= -float(j):
			return [r, at.call(r), true]
	return [MAST.y + HIGH / t, 0.0, false]


static func _meridian(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		var lay := func(z0: float, z1: float, y: float) -> void:
			k.bx(STONE, -LINE, y - 0.05, minf(z0, z1), LINE, y + 0.012, maxf(z0, z1), 0.004, "b")
			k.flat("bron", Cd.rect2(-0.028, minf(z0, z1), 0.028, maxf(z0, z1)), y + 0.0145)
		lay.call(s * 25.95, s * (28.1 if s < 0.0 else 29.5), 0.004)
		for j in range(1, 8):
			var r: float = R[j]
			var y0 := -float(j)
			k.bx(STONE, -LINE, y0 + 0.02, s * r - 0.09, LINE, y0 + 1.0, s * r + 0.09, 0.004, "tb" + ("s" if s > 0.0 else "n"))
			k.bx(STONE, -LINE, y0 + 0.98, s * (r + 0.16) - 0.24, LINE, y0 + 1.080, s * (r + 0.16) + 0.24, 0.006, "b")
			var zz := s * (r - 0.0925)
			k.quad("bron", Vector3(-0.028, y0 + 0.02, zz), Vector3(0.028, y0 + 0.02, zz), Vector3(0.028, y0 + 1.082, zz), Vector3(-0.028, y0 + 1.082, zz), Vector3(0, 0, -s))
			k.flat("bron", Cd.rect2(-0.028, s * (r + 0.16) - 0.242, 0.028, s * (r + 0.16) + 0.242), y0 + 1.0835)
			lay.call(s * (_brink(j) + 0.35), s * (r - 0.05), y0 + (0.004 if j < 7 else 0.004))
		k.bx(STONE, -LINE, -7.0, minf(s * 3.4, s * 3.95), LINE, -6.70, maxf(s * 3.4, s * 3.95), 0.006, "b")
		k.flat("bron", Cd.rect2(-0.028, minf(s * 3.4, s * 3.95), 0.028, maxf(s * 3.4, s * 3.95)), -6.6975)
	for m in 14:      # (the bars: the two ends of the year are longer)
		var d := 91.0 + 14.0 * m
		var q: Array = shadow(d)
		var w := 0.17 if m == 0 or m == 13 else 0.10
		if q[2]:
			k.bx("bron", -w, float(q[1]) - 0.011, float(q[0]) - 0.096, w, float(q[1]) + 0.011, float(q[0]) - 0.085, 0.0, "s")
		elif float(q[1]) > -6.8:
			k.flat("bron", Cd.rect2(-w, float(q[0]) - 0.011, w, float(q[0]) + 0.011), float(q[1]) + 0.0195)
	# the mast
	k.push(Transform3D(Basis.IDENTITY, Vector3(MAST.x, 0, MAST.y)))
	k.bx(DARK, -0.30, -0.05, -0.30, 0.30, 0.42, 0.30, 0.02, "b")
	k.lathe("bron", PackedVector2Array([v2(0.11, 0.42), v2(0.10, 0.47), v2(0.052, 0.55), v2(0.036, 0.70), v2(0.026, HIGH - 0.46)]), 16)
	k.tube("bron", Cd.bend(PackedVector3Array([Vector3(-0.325, HIGH, 0.0), Vector3(-0.325, HIGH - 0.46, 0.0), Vector3(0.325, HIGH - 0.46, 0.0), Vector3(0.325, HIGH, 0.0)]), 0.30, 8), 0.013, 8, true)
	var ring := Cd.ring(40, 0.31)
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.RIGHT, (PI * 0.5 if s > 0.0 else -PI * 0.5) - 0.53), Vector3(0, HIGH, 0)))
		k.band("bron", ring, Cd.ring(40, 0.045), 0.006, true)
		k.pop()
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.53), Vector3(0, HIGH, 0)))
	k.lathe("bron", PackedVector2Array([v2(0.305, -0.012), v2(0.322, -0.012), v2(0.322, 0.012), v2(0.305, 0.012)]), 40)
	k.pop()
	k.pop()
	k.sol_box(-0.3, 0.0, MAST.y - 0.3, 0.3, 1.8, MAST.y + 0.3)
	z.thing({"id": "bowl.year", "p": Vector3(0, 1.2, MAST.y + 0.4), "kind": "look", "reach": 2.6})


## the white wall, and the ground outside it under the firs: the Bowl's square is nobody else's
static func _round(z: Node3D, k: Cd) -> void:
	var gap := 3.32 / 29.9
	var bay := asin(BAY / WALL)
	for arc: Array in [[AXIS + gap, WATER + TAU - bay], [WATER + TAU + bay, AXIS + TAU - gap]]:
		var a0: float = arc[0]
		var a1: float = arc[1]
		k.lathe("poly", PackedVector2Array([v2(WALL - 0.06, 0.52), v2(WALL - 0.06, 0.0)]), SEG, a0, a1)
		k.lathe(STONE, PackedVector2Array([v2(WALL, 0.58), v2(WALL - 0.08, 0.56), v2(WALL - 0.08, 0.50), v2(WALL - 0.06, 0.50)]), SEG, a0, a1)
		k.lathe(LIME, PackedVector2Array([v2(WALL, TALL), v2(WALL, 0.56)]), SEG, a0, a1)
		k.lathe("poly", PackedVector2Array([v2(BACK + 0.06, -0.5), v2(BACK + 0.06, 0.52), v2(BACK, 0.56)]), SEG, a0, a1)
		k.lathe(LIME, PackedVector2Array([v2(BACK, 0.56), v2(BACK, TALL)]), SEG, a0, a1)
		var cap := PackedVector2Array()
		for q: Vector2 in _cap():
			cap.append(v2(WALL - q.x, q.y))
		k.lathe("rf.sl", cap, SEG, a0, a1)
		var m := 22
		for q in m:
			var b0 := lerpf(a0, a1, float(q) / m)
			var b1 := lerpf(a0, a1, float(q + 1) / m)
			var half := (b1 - b0) * 0.5 * BACK + 0.05
			k.push(rad((b0 + b1) * 0.5))
			k.sol_box(WALL, -0.5, -half, BACK + 0.1, TALL + 0.3, half)
			k.pop()
	# the Hand's bay
	var H0 := look_in(WATER, WALL)
	var at := func(x: float, y: float) -> Vector2:
		var p := H0 * Vector3(x, 0, y)
		return v2(p.x, p.z)
	var t := BACK - WALL
	_straight(k, at.call(-BAY, 0.12), at.call(-BAY, -DEEP - t), at.call(0, -1))
	_straight(k, at.call(BAY, 0.12), at.call(BAY, -DEEP - t), at.call(0, -1))
	for s: float in [-1.0, 1.0]:
		_straight(k, at.call(minf(s * (BAY + t), s * (SLAB - 0.05)), -DEEP - 0.09), at.call(maxf(s * (BAY + t), s * (SLAB - 0.05)), -DEEP - 0.09), at.call(0, 0))
	k.push(H0)
	k.flat("grav", Cd.rect2(-BAY, -DEEP, BAY, 0.20), 0.006)
	k.pop()
	# outside: needles, out to the edges of the square and a little under the ground beyond
	var rows: Array = []
	for e: Array in [[0.0, 0.0], [0.4, 0.0], [0.8, 0.0], [1.0, -0.02], [1.10, -0.55]]:
		var row := PackedVector3Array()
		for q in SEG + 1:
			var a := TAU * q / SEG
			var out := maxf(33.4, 28.3 / maxf(absf(cos(a)), absf(sin(a))))      # (the ground between the places begins where its two-metre cells are clear of the Bowl)
			var p := pol(a, lerpf(BACK - 0.05, out, float(e[0])))
			row.append(Vector3(p.x, float(e[1]) - 0.015, p.y))
		rows.append(row)
	k.sheet("needl", rows, true, 1.0)
	# the place before the gate, at the end of the Counting Street
	var c := pol(AXIS, 35.2)
	k.flat("cobb", Cd.ring(40, 5.3, c), 0.0)
	k.flat("cobb", PackedVector2Array([v2(-30.6, 18.0), v2(c.x, c.y - 5.2), v2(c.x, c.y + 5.2), v2(-30.6, 29.0)]), 0.002)
	k.push(rad(AXIS))
	k.flat("cobb", Cd.rect2(29.9, -2.6, 33.0, 2.6), 0.002)
	k.pop()
	k.lathe_at(DARK, c, PackedVector2Array([v2(5.55, -0.03), v2(5.55, 0.05), v2(5.30, 0.05), v2(5.30, -0.03)]), 48)
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	for q: Array in [[28.4, -28.4, "cedar", 0.62], [31.5, -22.0, "pagfir", 0.62], [22.0, -31.5, "larch", 0.95], [27.6, -20.4, "cedar.s", 0.9], [20.6, -27.4, "pagfir", 0.5], [33.2, -30.2, "pagfir", 0.7],
			[27.0, 27.0, "pagfir", 0.66], [31.4, 21.6, "cedar", 0.55], [21.4, 31.0, "cedar.s", 1.0], [27.6, 20.8, "larch", 0.9], [20.8, 27.4, "cedar", 0.5],
			[-27.0, -27.0, "cedar", 0.62], [-31.4, -22.0, "larch", 1.0], [-22.0, -31.4, "pagfir", 0.6], [-20.8, -27.2, "cedar.s", 0.85], [-27.6, -20.4, "pagfir", 0.52], [-32.4, -30.0, "cedar", 0.7],
			[-19.6, 32.0, "cedar.s", 0.8], [-15.6, 29.8, "larch", 0.7], [-31.6, 13.8, "cedar.s", 0.75], [-32.2, 8.6, "pagfir", 0.5]]:
		g.put(q[2], Vector3(clampf(q[0], -28.4, 28.4), -0.1, clampf(q[1], -28.4, 28.4)), INF, q[3])
	for q in 260:
		var p := v2(rng.randf_range(-28.0, 28.0), rng.randf_range(-28.0, 28.0))
		if p.length() > 31.2 and p.distance_to(c) > 6.2:
			g.put(["fern", "osmanthus", "ferng", "cotton", "berry"][rng.randi() % 5], Vector3(p.x, 0.0, p.y), INF, rng.randf_range(0.8, 1.3))


## how the wall ends above: q.x from the inner face toward the middle, q.y its height
static func _cap() -> PackedVector2Array:
	var t := BACK - WALL
	return PackedVector2Array([v2(-t + 0.05, TALL - 0.02), v2(-t - 0.22, TALL - 0.02), v2(-t - 0.24, TALL + 0.03), v2(-t * 0.5 - 0.10, TALL + 0.34), v2(-t * 0.5, TALL + 0.40), v2(-t * 0.5 + 0.10, TALL + 0.34), v2(0.24, TALL + 0.03), v2(0.22, TALL - 0.02), v2(-0.05, TALL - 0.02)])


## the same wall, straight: its inner face from a to b (either way round), seen from `eye`
static func _straight(k: Cd, a: Vector2, b: Vector2, eye: Vector2) -> void:
	var L := k.on_wall(a, b, eye, 0.0)
	var t := BACK - WALL
	k.bx("poly", 0.0, -0.5, -t - 0.06, L, 0.52, 0.06, 0.02, "tb")
	k.bx(STONE, -0.02, 0.50, -t - 0.08, L + 0.02, 0.58, 0.08, 0.015, "")
	k.bx(LIME, 0.0, 0.56, -t, L, TALL, 0.0, 0.0, "tb")
	var c := _cap()
	for i in c.size() - 1:
		var p := c[i]
		var q := c[i + 1]
		k.quad("rf.sl", Vector3(-0.24, p.y, p.x), Vector3(L + 0.24, p.y, p.x), Vector3(L + 0.24, q.y, q.x), Vector3(-0.24, q.y, q.x), Vector3(0, p.x - q.x, q.y - p.y).normalized())
	for e: float in [-0.24, L + 0.24]:
		var o := PackedVector3Array()
		for p in c:
			o.append(Vector3(e, p.y, p.x))
		k.face("rf.sl", o, Vector3(signf(e), 0, 0))
	k.sol_box(0.0, -0.5, -t, L, TALL + 0.3, 0.0)
	k.pop()


## what is planted where: nothing on the stairs, the gardeners' steps, the seats and the water's way
static func _kept(p: Vector2, j: int) -> bool:
	if absf(p.x) < LINE + 0.10:
		return true
	var a := p.angle()
	var r := p.length()
	var u := p.dot(pol(AXIS, 1.0))
	if u > 0.0 and absf(p.dot(pol(AXIS + PI * 0.5, 1.0))) < 2.15:
		return true
	u = p.dot(pol(WATER, 1.0))
	var v := absf(p.dot(pol(WATER + PI * 0.5, 1.0)))
	if u > 0.0 and (v < 0.52 or v < 0.95 and u > float(R[j]) - 0.95):
		return true
	var s := angle_difference(deg_to_rad(STEPS[j]), a) * r
	if s > -3.2 and s < 0.6 and r > float(R[j]) - 1.05 or s > -3.3 and s < -1.95:
		return true
	if j == 4 and r < 15.05 and a > deg_to_rad(95.5) and a < deg_to_rad(119.5):      # (the glass bells)
		return true
	return absf(angle_difference(deg_to_rad(BENCH[j]), a)) * r < 1.35


static func _sow(z: Node3D, j: int, r0: float, r1: float, gap: float, keys: Array, drift := 2.4) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var ns := FastNoiseLite.new()
	ns.seed = j * 71 + int(r0 * 10.0)
	ns.frequency = 1.0 / drift
	var rows := maxi(1, roundi((r1 - r0) / gap))
	for i in rows:
		var r := lerpf(r0, r1, (i + 0.5) / rows)
		var n := int(TAU * r / gap)
		for q in n:
			var p := pol(TAU * (q + 0.5 * (i % 2) + rng.randf_range(-0.32, 0.32)) / n, r + rng.randf_range(-0.3, 0.3) * gap)
			if _kept(p, j):
				continue
			var e: Array = keys[int(clampf(ns.get_noise_2d(p.x, p.y) * 0.95 + 0.5, 0.0, 0.999) * keys.size())]
			g.put(e[0], Vector3(p.x, 0.06 - float(j), p.y), INF, e[1])


## what stands over the rest, every so many metres
static func _stand(z: Node3D, j: int, every: float, back: float, keys: Array) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var r := float(R[j]) - back
	var n := roundi(TAU * r / every)
	for q in n:
		var p := pol(TAU * (q + rng.randf_range(-0.25, 0.25)) / n + 0.13 * j, r + rng.randf_range(-0.2, 0.2))
		var far := true
		for t: float in [-0.7, 0.0, 0.7]:
			if _kept(p + pol(p.angle() + PI * 0.5, t), j):
				far = false
		if far:
			var e: Array = keys[q % keys.size()]
			g.put(e[0], Vector3(p.x, 0.02 - float(j), p.y), INF, e[1])


## what is planted along the brink, and has let itself down over it: here a fathom of one colour, there a fathom of the next, and between them the stones
static func _falls(z: Node3D, j: int, keys: Array) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var r := float(R[j])
	var a := 0.4 * j
	var q := 0
	while a < 0.4 * j + TAU - 0.05:
		var L := rng.randf_range(1.3, 3.0) / r
		var n := int(L * r / 0.17)
		for i in n:
			var t := (i + rng.randf_range(0.2, 0.8)) / n
			var p := pol(a + L * t, r - 0.05)
			if _kept(p, j) or absf(angle_difference(a + L * t, AXIS)) * r < 2.3:
				continue
			var s := (0.50 + 0.60 * sin(PI * t)) * rng.randf_range(0.8, 1.15)
			g.put(keys[q % keys.size()] if i % 5 > 0 else "sprig", Vector3(p.x, 0.02 - float(j - 1), p.y), INF, s)
		q += 1
		a += L + rng.randf_range(0.5, 1.7) / r


static func _sown(z: Node3D) -> void:
	# down from an autumn to a midsummer. Oidong's: ox-blood, fire and gold; Opal Valley's: silver under rose, turquoise and violet; the Rift's: nearly black, and what burns in it
	var low := [[], [["cup.cr", 1.3], ["blood", 0.42], ["cup.or", 1.2], ["mossh", 1.1]], [["cup.or", 1.3], ["sprig", 0.75], ["cup.go", 1.3], ["blood", 0.46]], [["cup.go", 1.2], ["silver", 0.40], ["cup.wh", 1.3]],
		[["cup.pk", 1.3], ["silver", 0.42], ["cup.mg", 1.3]], [["cup.bl", 1.3], ["silver", 0.42], ["cup.vi", 1.3]], [["cup.vi", 1.2], ["mondo", 1.1], ["cup.mg", 1.3]], [["night", 0.42], ["cup.mg", 1.3], ["mondo", 1.2], ["cup.cr", 1.3]]]
	var mid := [[], [["blood", 0.85], ["quin.cr", 0.62], ["themeda", 0.9], ["firelily", 0.95], ["blood", 1.0]], [["themeda", 0.95], ["quin.sf", 0.62], ["berry", 0.95], ["quin.go", 0.60], ["stipa.go", 0.9]], [["quin.go", 0.62], ["silver", 0.70], ["thule.go", 0.85], ["lobelia", 0.85]],
		[["thule.pk", 0.90], ["glassfin", 0.62], ["flag", 0.72], ["thule.pk", 1.05], ["silver", 0.72], ["lobelia", 0.85], ["glassfin", 0.70], ["penst", 0.86]], [["flag", 0.95], ["glassfin", 0.66], ["thule.vi", 0.90], ["salvia", 1.05], ["pleat", 0.62]], [["mistfern", 0.62], ["quin.vi", 0.62], ["crown", 0.55], ["lupin", 1.1], ["thornwhip", 0.50]],
		[["thornwhip", 0.50], ["firelily", 1.0], ["mistfern", 0.60], ["fireweed", 0.85], ["crown", 0.6]]]
	var tall := [[], [["parrotia", 0.30], ["arbutus", 0.36], ["larch", 0.30]], [["parrotia", 0.26], ["larch", 0.26], ["arbutus", 0.30]], [["haze", 0.21], ["prism", 0.52], ["opalbark", 0.28]], [["lattice", 0.17], ["prism", 0.48], ["haze", 0.18]],
		[["prism", 0.44], ["lattice", 0.15]], [["beard", 0.17], ["comb", 0.24], ["horst", 0.25]], [["horst", 0.22], ["beard", 0.14], ["comb", 0.19]]]
	# (and over the brink, down the stones of every ring, what flowers on it)
	var fall := [[], ["rac.cr", "rac.or"], ["rac.or", "rac.go"], ["rac.go", "rac.pk"], ["rac.pk", "rac.wh", "rac.mg"], ["rac.bl", "rac.vi"], ["rac.vi", "rac.mg"], ["rac.mg", "rac.cr"]]
	var every := [0.0, 5.6, 5.4, 5.0, 4.6, 4.2, 3.6, 3.1]
	for j in range(1, 8):
		var a := _brink(j) + 1.42
		var b := float(R[j]) - 0.12
		if j == 7:
			a = POOL + 1.80
		_sow(z, j, a, a + 0.62, 0.30, low[j])
		_sow(z, j, a + 0.62, b, 0.44, mid[j], 3.4)
		_stand(z, j, every[j], 0.95 if j < 7 else 0.62, tall[j])
		_falls(z, j, fall[j])


# ------------------------------------------------------------------ ways down
## the guests' stair: seven flights of six
static func _stair(z: Node3D, k: Cd) -> void:
	k.push(rad(AXIS))
	for j in range(1, 8):
		var r: float = R[j]
		var y1 := -float(j - 1)
		var y0 := -float(j)
		_tread(k, r - 0.05, r + 0.38, y1 + 0.004, y1 - 0.20, j * 7)      # (as far as the walk above begins, which is .34 off)
		var x := r - 0.05
		for i in 5:
			_tread(k, x - 0.33, x + 0.02, y1 - (i + 1) / 6.0, y0 - 0.02, j * 7 + i + 1)
			x -= 0.33
		var a := Vector3(r + 0.05, y1, 0.0)
		var b := Vector3(r - 1.78, y0, 0.0)
		k.sol_hull(PackedVector3Array([a + Vector3(0, 0, -1.5), a + Vector3(0, 0, 1.5), b + Vector3(0, 0, -1.5), b + Vector3(0, 0, 1.5), Vector3(a.x, y0 - 0.2, -1.5), Vector3(a.x, y0 - 0.2, 1.5), Vector3(b.x, y0 - 0.2, -1.5), Vector3(b.x, y0 - 0.2, 1.5)]))
		# its cheeks, and the landing's paving from bed to bed
		for s: float in [-1.0, 1.0]:
			var z0 := minf(s * 1.5, s * 1.84)
			var z1 := maxf(s * 1.5, s * 1.84)
			var top := PackedVector2Array([v2(r - 0.05, y1 + 0.34), v2(r - 1.72, y0 + 0.40), v2(r - 2.0, y0 + 0.40)])
			var foot := PackedVector2Array([v2(r - 0.05, y0 - 0.02), v2(r - 1.72, y0 - 0.02), v2(r - 2.0, y0 - 0.02)])
			_cheek(k, "poly", top, foot, z0, z1)
			_cheek(k, STONE, PackedVector2Array([v2(r + 0.0, y1 + 0.42), v2(r - 1.72, y0 + 0.47), v2(r - 2.05, y0 + 0.47)]), PackedVector2Array([v2(r + 0.0, y1 + 0.32), v2(r - 1.72, y0 + 0.39), v2(r - 2.05, y0 + 0.39)]), z0 - 0.04, z1 + 0.04)
			k.sol_hull(PackedVector3Array([Vector3(r, y0 - 0.2, z0), Vector3(r, y0 - 0.2, z1), Vector3(r - 2.0, y0 - 0.2, z0), Vector3(r - 2.0, y0 - 0.2, z1), Vector3(r, y1 + 0.42, z0), Vector3(r, y1 + 0.42, z1), Vector3(r - 2.0, y0 + 0.47, z0), Vector3(r - 2.0, y0 + 0.47, z1)]))
		var x0 := _brink(j) + (1.08 if j < 7 else 1.32)
		var rows := maxi(1, roundi((r - 1.68 - x0) / 0.62))      # the landing: slabs, every other row beginning with a half one
		for q in rows:
			var xa := lerpf(x0, r - 1.68, float(q) / rows)
			var xb := lerpf(x0, r - 1.68, float(q + 1) / rows) - 0.007
			var cuts := [-1.9, -0.95, 0.0, 0.95, 1.9] if (q + j) % 2 == 0 else [-1.9, -1.42, -0.48, 0.47, 1.43, 1.9]
			for c in cuts.size() - 1:
				k.bx("step.b", xa, y0 - 0.06, float(cuts[c]), xb, y0 + 0.008 + 0.003 * float((q * 5 + c * 3 + j) % 3), float(cuts[c + 1]) - 0.007, 0.007, "b")
		for s: float in [-1.0, 1.0]:
			k.bx(DARK, x0 + 0.04, y0 - 0.02, minf(s * 1.9, s * 2.02), r, y0 + 0.08, maxf(s * 1.9, s * 2.02), 0.01, "be")
			k.flat("soil", Cd.rect2(x0 + 0.1, minf(s * 1.95, s * 2.8), r + 0.02, maxf(s * 1.95, s * 2.8)), y0 + 0.024)
	k.pop()
	for j in 8:      # on either hand of every flight a post with a lamp in it
		var y := -float(j)
		var r := 26.4 if j == 0 else float(R[j]) - 2.12 if j < 7 else 4.9
		for s: float in [-1.0, 1.0]:
			var p := pol(AXIS, r) + pol(AXIS + PI * 0.5, s * (2.0 if j == 0 else 1.67 if j < 7 else 2.15))
			k.put(_post(k), Transform3D(Basis(Vector3.UP, -AXIS - PI * 0.5 + (0.0 if s < 0.0 else PI)) * Basis(Vector3.UP, 0.0), Vector3(p.x, y, p.y)))
			if s < 0.0:
				var q := pol(AXIS, r)
				z.omni(Vector3(q.x, y + 1.1, q.y), GLOW, 0.8, 5.5, Garden.EVE)


## one step: three slabs that stand out a thumb's breadth over the darker stone below them, and along their edge a strip of white let in, for whoever comes down here
## at dusk with their eyes on the flowers. x0 the edge, y the tread, y0 what it stands on
static func _tread(k: Cd, x0: float, x1: float, y: float, y0: float, sd: int) -> void:
	k.bx(DARK, x0, y0, -1.5, x0 + 0.05, y - 0.055, 1.5, 0.0, "tbe")
	for c in 3:
		var za := -1.5 + c + (0.003 if c > 0 else 0.0)
		var zb := -0.5 + c - (0.003 if c < 2 else 0.0)
		var up := y - 0.002 * float((sd + c * 2) % 3)
		k.bx("step.b", x0 + 0.030, y - 0.060, za, x1, up, zb, 0.005, "b")
		k.bx("step.w", x0 - 0.030, y - 0.060, za, x0 + 0.027, up + 0.001, zb, 0.010, "")


## the case of the glass that says how warm it is: bronze under a small roof of its own, a white enamelled face with a scale, and a stone foot
static func _gauge(k: Cd) -> String:
	if k.has_part("bgauge"):
		return "bgauge"
	var p := k.piece("bgauge", 60.0)
	p.bx(DARK, -0.150, 0.0, -0.110, 0.150, 0.09, 0.110, 0.015, "b")
	p.taper(STONE, Cd.rect2(-0.115, -0.080, 0.115, 0.080), 0.09, Cd.rect2(-0.090, -0.060, 0.090, 0.060), 0.56, {"bot": false, "top": false})
	p.bx(STONE, -0.112, 0.56, -0.080, 0.112, 0.62, 0.080, 0.012, "")
	p.bx("bron.d", -0.080, 0.62, -0.030, 0.080, 1.62, 0.018, 0.008, "b")
	var face := Cd.moved(Cd.outline("persian", 0.112, 0.90, 10), v2(0.0, 0.660))
	p.plate("gz.#d5ccb4", face, 0.0195)
	p.tube("brass", Cd.up3(face + PackedVector2Array([face[0]]), 0.020), 0.0045, 6)
	p.taper("bron.d", Cd.rect2(-0.115, -0.060, 0.115, 0.062), 1.62, Cd.rect2(-0.020, -0.012, 0.020, 0.012), 1.72, {"top": true, "bot": true})
	p.ball("brass", Vector3(0, 1.735, 0.0), 0.016, 10)
	p.tube("glass", PackedVector3Array([Vector3(0, 0.70, 0.034), Vector3(0, 1.47, 0.034)]), 0.013, 10, true)
	p.ball("gz.#7d1712", Vector3(0, 0.695, 0.034), 0.017, 12)
	for y: float in [0.76, 1.42]:      # (two clips that hold it)
		p.tube("brass", PackedVector3Array([Vector3(-0.018, y, 0.022), Vector3(-0.015, y, 0.045), Vector3(0.015, y, 0.045), Vector3(0.018, y, 0.022)]), 0.0022, 5)
	for q in 17:
		p.bx("blk", 0.020, 0.735 + 0.0425 * q, 0.019, 0.047 if q % 4 == 0 else 0.034, 0.738 + 0.0425 * q, 0.0205, 0.0, "n")
	return "bgauge"


## a stone post, a hand and a half square: a niche in it on two sides, a flame in the niche
static func _post(k: Cd) -> String:
	var nm := "bpost"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 140.0)
	p.bx(DARK, -0.17, 0.0, -0.17, 0.17, 0.10, 0.17, 0.015, "b")
	p.taper(STONE, Cd.rect2(-0.135, -0.135, 0.135, 0.135), 0.10, Cd.rect2(-0.115, -0.115, 0.115, 0.115), 0.98, {"bot": false, "top": false})
	p.bx(STONE, -0.15, 0.98, -0.15, 0.15, 1.05, 0.15, 0.015)
	for s: float in [0.0, PI]:
		p.push(Transform3D(Basis(Vector3.UP, s), Vector3.ZERO))
		p.plate("void", Cd.moved(Cd.outline("trap", 0.135, 0.20, 2), v2(0, 0.70)), 0.124)
		p.lathe("ln.#ffb765", PackedVector2Array([v2(0.0, 0.70), v2(0.022, 0.72), v2(0.018, 0.76), v2(0.0, 0.81)]), 8)
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.128)))
		p.lathe("ln.#ffb765", PackedVector2Array([v2(0.0, 0.71), v2(0.020, 0.73), v2(0.016, 0.77), v2(0.0, 0.82)]), 8)
		p.pop()
		p.pop()
	p.sol_box(-0.16, 0.0, -0.16, 0.16, 1.05, 0.16)
	return nm


## a wall as seen from its side: over `foot` up to `top` (points x, y), from z0 to z1
static func _cheek(k: Cd, key: String, top: PackedVector2Array, foot: PackedVector2Array, z0: float, z1: float) -> void:
	for i in top.size() - 1:
		var a := top[i]
		var b := top[i + 1]
		var c := foot[i + 1]
		var d := foot[i]
		for s: float in [-1.0, 1.0]:
			var w := z0 if s < 0.0 else z1
			k.quad(key, Vector3(a.x, a.y, w), Vector3(b.x, b.y, w), Vector3(c.x, c.y, w), Vector3(d.x, d.y, w), Vector3(0, 0, s))
		var n := Vector3(a.y - b.y, a.x - b.x, 0.0).normalized()
		k.quad(key, Vector3(a.x, a.y, z0), Vector3(a.x, a.y, z1), Vector3(b.x, b.y, z1), Vector3(b.x, b.y, z0), n if n.y > 0.0 else -n)
		k.quad(key, Vector3(d.x, d.y, z0), Vector3(d.x, d.y, z1), Vector3(c.x, c.y, z1), Vector3(c.x, c.y, z0), Vector3.DOWN)
	for q: Array in [[0, 1.0], [top.size() - 1, -1.0]]:
		var i: int = q[0]
		k.quad(key, Vector3(top[i].x, top[i].y, z0), Vector3(top[i].x, top[i].y, z1), Vector3(foot[i].x, foot[i].y, z1), Vector3(foot[i].x, foot[i].y, z0), Vector3(float(q[1]), 0, 0))


## the gardeners': slabs built into the wall and left sticking out of it, five to a wall
static func _flying(k: Cd) -> void:
	var nm := "sarunas"
	var p := k.piece(nm)
	p.bx("cu.gy", -0.78, -0.15, -0.22, 0.25, 0.0, 0.22, 0.02, "")
	for j in range(1, 8):
		var r: float = R[j]
		var y0 := -float(j)
		var at := deg_to_rad(STEPS[j])
		for i in 5:
			k.put(nm, rad(at - (4.62 - i) * 0.44 / r, r, y0 + (i + 1) / 6.0))
		var pts := PackedVector3Array()
		for q: Array in [[-2.62, -0.02], [-0.02, 1.0]]:
			for x: float in [r - 0.80, r + 0.06]:
				var a := at + float(q[0]) / r
				pts.append(Vector3(cos(a) * x, y0 + float(q[1]), sin(a) * x))
				pts.append(Vector3(cos(a) * x, y0 + float(q[1]) - 0.16, sin(a) * x))
		k.sol_hull(pts)
		if j % 2 == 1:      # on every second ring a hook in the wall beside them, for one's coat
			k.push(look_in(at + 0.42 / r, r, y0 + 0.86))
			k.lathe_z("bron", Vector3(0, 0, -0.01), 0.030, 0.030, 16)
			k.tube("bron", PackedVector3Array([Vector3(0, 0, 0.0), Vector3(0, -0.004, 0.075), Vector3(0, 0.012, 0.108), Vector3(0, 0.042, 0.116)]), [0.0095, 0.0085, 0.0080, 0.0075], 8, true)
			k.ball("bron", Vector3(0, 0.050, 0.117), 0.0125, 9)
			k.pop()
		var foot := at - 2.64 / r
		var b := _brink(j) + 1.23
		var n := maxi(2, roundi((r - 0.45 - b) / 0.52))
		for i in n:
			k.put(_flag(k, (i + j) % 3), rad(foot, lerpf(b + 0.12, r - 0.42, float(i) / maxi(1, n - 1)), y0 + 0.05))


static func _flag(k: Cd, j: int) -> String:
	var nm := "bflag_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var o := PackedVector2Array()
	for i in 9:
		var a := TAU * i / 9.0
		o.append(v2(cos(a) * (0.27 + 0.03 * sin(a * 3.0 + j * 2.1)), sin(a) * (0.34 + 0.04 * cos(a * 2.0 + j))))
	p.taper("cu.gy", Cd.scaled(o, 1.06), -0.10, o, 0.03, {"top": true})
	return nm


# ------------------------------------------------------------------ the eye
static func _eye(z: Node3D, k: Cd) -> void:
	# the pool's kerb is stone, and over the stone lies what the water has left there
	k.lathe(STONE, PackedVector2Array([v2(POOL + 0.36, -7.02), v2(POOL + 0.36, -6.78), v2(POOL + 0.33, -6.74), v2(POOL + 0.10, -6.74)]), 72)
	var rim: Array = []
	for q: Array in [[0.24, -6.738], [0.19, -6.722], [0.02, -6.722], [-0.10, -6.76], [-0.13, -6.84], [-0.10, -6.95], [-0.05, -7.5]]:
		var row := PackedVector3Array()
		for i in 145:
			var a := TAU * i / 144.0
			var w := 0.055 * sin(a * 9.0 + 1.0) + 0.040 * sin(a * 23.0) + 0.028 * sin(a * 41.0 + 2.0)
			var r: float = POOL + float(q[0]) + w * (1.0 if float(q[0]) < 0.1 else 1.6)
			row.append(Vector3(cos(a) * r, float(q[1]) + 0.008 * sin(a * 31.0), sin(a) * r))
		rim.append(row)
	k.sheet("sint", rim, true, -1.0)
	k.flat("wa.milk", Cd.ring(72, POOL + 0.02), -6.90)
	# the island: what the spring has built round the foot of a willow, a terrace to a century
	var rows: Array = []
	for q: Array in [[2.30, -7.4], [2.12, -6.94], [2.05, -6.86], [1.86, -6.84], [1.80, -6.70], [1.72, -6.675], [1.50, -6.665], [1.43, -6.50], [1.35, -6.475], [1.12, -6.465], [1.05, -6.30], [0.96, -6.275], [0.74, -6.26], [0.62, -6.06], [0.50, -5.80],
			[0.40, -5.50], [0.335, -5.20], [0.300, -4.95], [0.262, -4.80]]:
		var row := PackedVector3Array()
		for i in 97:
			var a := TAU * i / 96.0
			var f: float = 0.09 * sin(a * 3.0 + 1.0) + 0.055 * sin(a * 7.0 + float(q[1]) * 5.0) + 0.030 * sin(a * 17.0 + float(q[1]) * 11.0)
			var r: float = float(q[0]) * (1.0 + f * clampf(float(q[0]) * 0.8, 0.35, 1.0))
			row.append(Vector3(cos(a) * r, float(q[1]), sin(a) * r))
		rows.append(row)
	k.sheet("sint", rows, true, -1.0)
	z.grow().put("willow.g", Vector3(0, -6.62, 0), 0.9, 0.80)
	k.sol_cyl(Vector3(0, -6.7, 0), 0.42, 6.0)
	Garden.steam(z, Vector3(0, -6.7, 0), 2.7, {"n": 34, "size": 3.4, "up": 0.40, "a": 0.105, "life": 10.0, "level": -6.90})
	Garden.steam(z, Vector3(0, -6.8, 0), 3.0, {"n": 26, "size": 1.8, "up": 0.22, "a": 0.13, "life": 7.0, "level": -6.90})
	for j in 3:
		k.flat("mist.%d" % (j + 1), Cd.ring(40, 6.35), -6.78 + 0.34 * j)
	z.omni(Vector3(1.9, -6.2, 0.6), Color(1.0, 0.84, 0.62), 2.4, 9.0, Garden.EVE)
	z.omni(Vector3(-1.7, -6.2, -1.0), Color(1.0, 0.80, 0.56), 1.8, 8.0, Garden.EVE)
	for q in 9:      # lamps set down on the kerb
		k.put(_cup(k), rad(TAU * (q + 0.5) / 9.0, POOL + 0.25, -6.735))
	z.thing({"id": "bowl.pool", "p": Vector3(cos(AXIS) * 4.3, -5.8, sin(AXIS) * 4.3), "kind": "look", "reach": 2.6})
	z.thing({"id": "bowl.tree", "p": Vector3(0, -5.2, 0), "kind": "look", "reach": 5.0})


# ------------------------------------------------------------------ the water
## out of the Hand, across the rim under a grate, over seven brinks from a bronze lip into seven stone basins, and into the pool: three litres a second
const WET := "gz.#143e46"
static func _water(z: Node3D, k: Cd) -> void:
	var T := rad(WATER)
	var f := Flow.new()
	k.push(T)
	Garden.channel(k, PackedVector2Array([v2(TIPS - 1.02, 0.0), v2(WALL, 0.0), v2(25.70, 0.0)]), 0.24, 0.022, {"kb": 0.12, "h": 0.12, "deep": 0.11, "water": 0.055, "key": DARK, "lining": WET})
	for i in 13:      # (a bar of bronze every hand's breadth, where one walks over it)
		k.bx("bron", 26.05 + 0.13 * i, 0.012, -0.15, 26.09 + 0.13 * i, 0.028, 0.15, 0.004, "b")
	for j in range(1, 8):
		var r: float = R[j]
		var y1 := -float(j - 1)
		var y0 := -float(j)
		# the lip
		k.taper("bron", PackedVector2Array([v2(r - 0.30, -0.13), v2(r + 0.24, -0.17), v2(r + 0.24, 0.17), v2(r - 0.30, 0.13)]), y1 + 0.02, PackedVector2Array([v2(r - 0.34, -0.15), v2(r + 0.24, -0.19), v2(r + 0.24, 0.19), v2(r - 0.34, 0.15)]), y1 + 0.075, {"bot": true})
		var e := PackedVector3Array()
		for i in 7:
			e.append(T * Vector3(r - 0.33, y1 + 0.085, lerpf(-0.13, 0.13, i / 6.0)))
		f.sheet(e, T.basis * Vector3(-0.42, 0.05, 0.0), y0 + 0.36, {"seg": 9, "dense": 0.85, "air": 0.20, "grain": 1.2})
		Flow.foam(z, T * Vector3(r - 0.52, y0 + 0.375, 0.0), 0.34)
		_basin(k, r, y0, 0.86, 0.44, DARK)
		var to := _brink(j) + 0.10 if j < 7 else POOL + 0.18
		var line := PackedVector2Array()
		for i in 5:
			line.append(v2(lerpf(r - 0.80, to, i / 4.0), 0.0))
		Garden.channel(k, line, 0.22, y0 + 0.09, {"kb": 0.11, "h": 0.12, "deep": 0.10, "water": 0.045, "key": DARK, "lining": WET})
	k.taper("bron", PackedVector2Array([v2(POOL - 0.26, -0.12), v2(POOL + 0.34, -0.17), v2(POOL + 0.34, 0.17), v2(POOL - 0.26, 0.12)]), -6.735, PackedVector2Array([v2(POOL - 0.28, -0.14), v2(POOL + 0.34, -0.19), v2(POOL + 0.34, 0.19), v2(POOL - 0.28, 0.14)]), -6.69, {"bot": true})
	k.pop()
	var l := PackedVector3Array()
	for i in 5:
		l.append(T * Vector3(POOL - 0.27, -6.68, lerpf(-0.11, 0.11, i / 4.0)))
	f.sheet(l, T.basis * Vector3(-0.4, 0.0, 0.0), -6.90, {"seg": 4, "dense": 0.8, "air": 0.2, "grain": 1.4})
	f.build(z, "Falls", {"rate": 1.2, "opacity": 0.85, "far": 120.0})


## a round basin with its middle at x = r, its rim h over the floor y; or half of one, against a wall whose face is there
static func _basin(k: Cd, r: float, y: float, a: float, h: float, key: String, half := true) -> void:
	var a0 := PI * 0.5 if half else 0.0
	var a1 := PI * 1.5 if half else TAU
	k.push(Transform3D(Basis.IDENTITY, Vector3(r, y, 0)))
	k.lathe(key, PackedVector2Array([v2(a * 0.80, 0.0), v2(a * 0.90, h * 0.35), v2(a, h - 0.05), v2(a, h), v2(a - 0.09, h), v2(a - 0.11, h - 0.05), v2(a * 0.80, h - 0.26)]), 30 if half else 48, a0, a1)
	var o := PackedVector2Array()
	for i in (21 if half else 36):
		var t := lerpf(a0, a1, i / (20.0 if half else 36.0))
		o.append(v2(cos(t) * (a - 0.10), sin(t) * (a - 0.10)))
	k.flat("wa.basin", o, h - 0.075)
	var pts := PackedVector3Array()
	for i in 9:
		var t := lerpf(a0, a1, i / 8.0)
		pts.append(Vector3(cos(t) * a, 0.0, sin(t) * a))
		pts.append(Vector3(cos(t) * a, h, sin(t) * a))
	k.sol_hull(pts)
	k.pop()


## the Hand: an arm of marble, two men long from the elbow down, that hangs over a black wall from behind as one lets an arm hang over the side of a bed. Two of its fingers are
## gone and the end of the thumb; it has been in three pieces and is held by ten iron cramps. Water runs down it from the elbow and off the fingers into a basin that is always
## full. Whoever goes round to see the rest finds a broken stone on top of the wall and a pipe
const TIPS := WALL + 2.86                # how far out the fingers hang
static func arm() -> Transform3D:      # in the bay's axes: the hollow of the elbow lies on the wall's front edge, the back of the hand is turned to whoever comes
	var b := Basis(Vector3.UP, 0.20) * Basis(Vector3.RIGHT, -0.085) * Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0)).scaled(Vector3.ONE * SIZE)
	return Transform3D(b, Vector3(0.10, HIGH_, -DEEP) - b * Vector3(0.05, 0.265, -0.965))


static func _hand(z: Node3D, k: Cd) -> void:
	var H0 := look_in(WATER, WALL)
	var X := arm()
	# the wall: black stone in great blocks, honed, one upon the other
	k.push(H0)
	var y := 0.0
	for row: Array in [[0.62, [-SLAB, 0.35, SLAB]], [1.52, [-SLAB, -0.75, SLAB]], [1.60, [-SLAB, 0.90, SLAB]], [HIGH_ - 3.74, [-SLAB, SLAB]]]:
		var h: float = row[0]
		var e: Array = row[1]
		for i in e.size() - 1:
			k.bx("basp", e[i], y - (0.5 if y == 0.0 else 0.0), -DEEP - 1.15, e[i + 1], y + h, -DEEP + (0.05 if y == 0.0 else 0.0), 0.004, "b")
		y += h
	k.sol_box(-SLAB, -0.5, -DEEP - 1.15, SLAB, HIGH_, -DEEP + 0.05)
	Cast.solid(k, "hand_marble", X)
	for t: Transform3D in Cast.cramps("hand_marble", X):
		k.push(t)
		k.bx("fe", -0.15, -0.02, -0.018, 0.15, 0.014, 0.018, 0.005, "b")
		for s: float in [-1.0, 1.0]:
			k.bx("fe", s * 0.152 - 0.024, -0.03, -0.029, s * 0.152 + 0.024, 0.019, 0.029, 0.006, "b")
		k.pop()
	# how the water gets there: up the back of the wall, and in where the arm is broken off
	var b_ := X * Vector3(0.20, 0.585, -1.07)
	k.tube("bron", Cd.bend(PackedVector3Array([Vector3(b_.x, -0.4, -DEEP - 1.26), Vector3(b_.x, b_.y, -DEEP - 1.26), Vector3(b_.x, b_.y, b_.z + 0.10)]), 0.16, 6), 0.055, 14)
	for h: float in [0.9, 2.5, 4.1]:
		k.bx("fe", b_.x - 0.11, h - 0.03, -DEEP - 1.32, b_.x + 0.11, h + 0.03, -DEEP - 1.14, 0.006, "s")
	k.lathe_z("fe", b_ + Vector3(0, 0, -0.03), 0.11, 0.05, 20)
	k.pop()
	Cast.stand(z, "Arm", "hand_marble", H0 * X, {"ways": [
		[[0.06, -0.10, -1.24, 0.30], [0.02, -0.15, -0.95, 0.24], [-0.03, -0.17, -0.62, 0.21], [-0.08, -0.16, -0.30, 0.20], [-0.09, -0.15, 0.02, 0.21], [-0.05, -0.165, 0.24, 0.22], [0.0, -0.185, 0.42, 0.20], [0.055, -0.170, 0.62, 0.11], [0.087, -0.095, 0.96, 0.12]],
		[[-0.03, -0.185, 0.42, 0.17], [-0.04, -0.150, 0.72, 0.11], [-0.043, -0.02, 1.0, 0.11]],
		[[-0.05, -0.165, 0.30, 0.16], [-0.15, -0.165, 0.50, 0.14], [-0.186, -0.110, 0.72, 0.14]],
		[[-0.08, -0.155, 0.14, 0.12], [-0.23, -0.10, 0.48, 0.10], [-0.256, -0.06, 0.69, 0.10]]]})
	# where it lands: a round basin of the same black stone, full to the brim, that gives over into the channel
	var T := rad(WATER)
	k.push(T)
	_basin(k, TIPS, 0.0, 0.94, 0.56, "basp", false)
	k.taper("bron", PackedVector2Array([v2(TIPS - 1.04, -0.10), v2(TIPS - 0.80, -0.14), v2(TIPS - 0.80, 0.14), v2(TIPS - 1.04, 0.10)]), 0.50, PackedVector2Array([v2(TIPS - 1.08, -0.12), v2(TIPS - 0.80, -0.16), v2(TIPS - 0.80, 0.16), v2(TIPS - 1.08, 0.12)]), 0.555, {"bot": true})
	k.pop()
	var f := Flow.new()
	var W := H0 * X
	for q: Array in [[0.087, -0.083, 0.955, 0.013, 3], [-0.043, 0.026, 0.995, 0.014, 3], [-0.186, -0.091, 0.733, 0.008, 2], [-0.256, -0.042, 0.697, 0.007, 1], [0.323, 0.004, 0.578, 0.004, 1]]:      # a thread from every finger there is, and from where there is none
		var p := W * Vector3(q[0], q[1], q[2])
		for i in int(q[4]):
			var a := TAU * i / 3.0 + float(q[0]) * 9.0
			f.arc(p + Vector3(cos(a), 0, sin(a)) * 0.011, Vector3(cos(a) * 0.02, -0.55, sin(a) * 0.02), 0.485, q[3], float(q[3]) * 0.8, 6, 14, 0.95, 0.05)
		Flow.foam(z, Vector3(p.x, 0.492, p.z), 0.10 + 9.0 * float(q[3]))
	var e := PackedVector3Array()
	for i in 6:
		e.append(T * Vector3(TIPS - 1.075, 0.565, lerpf(-0.10, 0.10, i / 5.0)))
	f.sheet(e, T.basis * Vector3(-0.30, 0.0, 0.0), 0.07, {"seg": 6, "dense": 0.85, "air": 0.12, "grain": 1.2})
	f.build(z, "HandWater", {"rate": 1.2, "opacity": 0.70, "far": 90.0})
	# by night it is lit from below, by one lamp in a stone and three cups on the basin's rim
	z.omni(H0 * Vector3(1.30, 0.95, -1.75), GLOW, 2.4, 8.5, Garden.EVE)
	k.push(H0 * Transform3D(Basis(Vector3.UP, -0.75), Vector3(1.62, 0.0, -1.50)))
	k.put(_post(k), Transform3D.IDENTITY)
	k.pop()
	for i in 3:
		k.put(_cup(k), rad(0.0, 0.0) * Transform3D(Basis.IDENTITY, T * Vector3(TIPS + 0.89 * cos(1.2 + 0.36 * i), 0.56, 0.89 * sin(1.2 + 0.36 * i))))
	var g: RefCounted = z.grow()      # what grows where it is always wet
	for q: Array in [[-1.25, -3.55, "ferng", 0.75], [-1.85, -3.40, "fern", 0.42], [-2.25, -2.9, "ferng", 0.6], [1.35, -3.6, "ferng", 0.7], [1.95, -3.35, "fern", 0.40], [0.75, -3.62, "mossh", 1.0], [-0.70, -3.62, "mossh", 1.0], [1.05, -2.35, "mossh", 0.9],
			[-1.10, -2.5, "mossh", 0.9], [2.25, -2.6, "ferng", 0.55]]:
		g.put(q[2], H0 * Vector3(q[0], 0.0, q[1]), INF, q[3])
	for q: Array in [[0.75, -0.35, "mossh", 0.9], [1.25, -0.55, "mossh", 1.1], [0.95, -0.25, "ferng", 0.42], [-0.75, -0.55, "mossh", 1.0], [-1.35, -0.45, "mossh", 0.8]]:      # and on the wall's head
		g.put(q[2], H0 * Vector3(q[0], HIGH_ - 0.02, -DEEP + float(q[1])), INF, q[3])
	z.thing({"id": "bowl.hand", "p": H0 * Vector3(0.0, 1.5, -2.2), "kind": "look", "reach": 3.4})
	z.thing({"id": "bowl.hand.back", "p": H0 * Vector3(0.4, 1.5, -DEEP - 1.6), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the gate
## fitted stone, the jambs in two steps, a stepped cross cut through it over the lintel: the south's way of making a door
static func _portal(z: Node3D, k: Cd) -> void:
	const W := 3.5
	const H := 5.5
	const T := 1.6
	for side in 2:
		var fr := look_out(AXIS, 30.7) if side == 0 else look_in(AXIS, 30.7 - T)
		k.push(fr)
		var door := {"s": 0.0, "w": 2.8, "h": 3.3, "head": "trap", "n": 2, "orders": [[0.34, 0.16, STONE], [0.26, 0.15, DARK]], "rev": DARK, "deep": T * 0.5, "sill": DARK}
		var eye := {"s": 0.0, "y": 3.98, "w": 1.10, "h": 1.10, "head": "chak", "orders": [[0.13, 0.12, STONE]], "rev": DARK, "deep": T * 0.5}
		k.skin("poly", -W, W, -0.2, H, [Cd.hole(door), Cd.hole(eye)], 0.0)
		k.opening(door)
		k.opening(eye)
		k.pop()
	k.push(look_out(AXIS, 30.7))
	for s: float in [-1.0, 1.0]:
		k.quad("poly", Vector3(s * W, -0.2, 0), Vector3(s * W, -0.2, -T), Vector3(s * W, H, -T), Vector3(s * W, H, 0), Vector3(s, 0, 0))
		k.sol_box(minf(s * W, s * 1.32), -0.3, -T, maxf(s * W, s * 1.32), H, 0.0)
		k.bx(DARK, s * 2.62 - 0.80, -0.02, 0.02, s * 2.62 + 0.80, 0.44, 0.52, 0.02, "bn")      # a seat on either hand, worn by those who take their clogs off here
		k.sol_box(s * 2.62 - 0.80, 0.0, 0.0, s * 2.62 + 0.80, 0.44, 0.52)
		k.put(_post(k), Transform3D(Basis.IDENTITY, Vector3(s * 1.86, 0.0, 0.62)))
	k.put(Shed.bucket(k, "wal"), Transform3D(Basis(Vector3.UP, 0.6), Vector3(1.02, 0.0, -0.62)))      # a gardener's, who has gone in for something
	k.sol_cyl(Vector3(1.02, 0, -0.62), 0.18, 0.4)
	k.sol_box(-1.4, 3.3, -T, 1.4, H, 0.0)
	k.bx(STONE, -W - 0.08, H - 0.02, -T - 0.08, W + 0.08, H + 0.20, 0.08, 0.02)
	k.crest("poly", PackedVector2Array([v2(-W + 0.1, -T * 0.5), v2(W - 0.1, -T * 0.5)]), H + 0.20, 1.12, 0.78, {"kind": "step", "t": 0.5})
	k.pop()
	var c := pol(AXIS, 33.2)
	z.omni(Vector3(c.x, 2.4, c.y), GLOW, 1.2, 7.0, Garden.EVE)
	var g := pol(AXIS, 33.0)
	z.thing({"id": "bowl.gate", "p": Vector3(g.x, 1.6, g.y), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the strangers
## eleven who come from farther than anybody has mapped, each in its block of black stone before the white wall, with whatever the gardeners have found that it needs. At night
## a cup of butter burns on the ground behind every one of them, and what one sees is eleven shadows
static func _strangers(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var i := 0
	for q: Array in [[162.0, "puya", 0.80], [182.0, "claw", 1.35], [202.0, "hand", 1.35], [222.0, "cobra", 0.95], [242.0, "sunthorn", 0.85], [259.0, "peyote", 1.25], [281.0, "seapen", 1.25], [298.0, "photon", 1.05], [336.0, "ghost", 1.7], [357.0, "orchid", 1.35], [19.0, "aloe", 1.0]]:
		i += 1
		var a := deg_to_rad(q[0])
		var P := look_in(a, 28.52)
		var key: String = q[1]
		var h := 0.72
		k.push(P)
		k.put(_cup(k), Transform3D(Basis.IDENTITY, Vector3(0, 0.0, -0.62)))
		match key:
			"puya":      # it wants more sun: three mirrors stand about it and throw it theirs
				for s: float in [-1.0, 0.0, 1.0]:
					k.put(_heliostat(k), Transform3D(Basis(Vector3.UP, atan2(-s * 0.95, 0.42)), Vector3(s * 0.95, 0.0, -0.36 if s != 0.0 else -0.60)))
			"claw":      # it is cold: a pan of coals on either hand
				for s: float in [-1.0, 1.0]:
					k.put(_brazier(k), Transform3D(Basis.IDENTITY, Vector3(s * 0.80, 0.0, 0.22)))
			"hand":      # it has never asked for anything
				pass
			"cobra":      # it is fed on Fridays: a covered dish, and the tongs
				k.push(Transform3D(Basis.IDENTITY, Vector3(0.58, 0.0, 0.16)))
				k.bx(DARK, -0.14, 0.0, -0.14, 0.14, 0.46, 0.14, 0.015, "b")
				k.lathe("bron", PackedVector2Array([v2(0.05, 0.46), v2(0.10, 0.475), v2(0.115, 0.50), v2(0.118, 0.508), v2(0.09, 0.545), v2(0.04, 0.575), v2(0.012, 0.58), v2(0.012, 0.60), v2(0.0, 0.612)]), 22)
				for s: float in [-1.0, 1.0]:
					k.tube("bron", PackedVector3Array([Vector3(0.145, 0.46, 0.02), Vector3(0.16 + s * 0.010, 0.34, 0.02 + s * 0.022), Vector3(0.155, 0.20, 0.02 + s * 0.006)]), 0.005, 5, true)
				k.pop()
			"sunthorn":      # it is not to be rained on
				for s in 4:
					var x := -0.62 if s % 2 == 0 else 0.62
					var y := -0.50 if s < 2 else 0.50
					k.bx("fe", x - 0.022, 0.0, y - 0.022, x + 0.022, 2.42, y + 0.022, 0.004, "b")
				Shell.hipped(k, "rf.pb", Vector3(0, 2.42, 0), 0.92, 0.80, 0.52, {"under": "wal", "gold": "fe", "fin": 0.0, "ridge": 0.12, "shut": true})
			"peyote":      # it is not to be breathed on
				k.lathe("glass", PackedVector2Array([v2(0.33, 0.72), v2(0.33, 1.00), v2(0.29, 1.17), v2(0.17, 1.28), v2(0.03, 1.31)]), 32)
				k.ball("glass", Vector3(0, 1.335, 0), 0.030, 12)
				k.lathe("bron", PackedVector2Array([v2(0.345, 0.715), v2(0.345, 0.735), v2(0.325, 0.735)]), 32)
			"seapen":      # it wants the sea: a tub, and on the first of the month a sack of salt
				h = 0.0
				k.lathe("cu.#4a4a48", PackedVector2Array([v2(0.0, 0.0), v2(0.44, 0.0), v2(0.52, 0.06), v2(0.60, 0.40), v2(0.61, 0.62), v2(0.59, 0.64), v2(0.53, 0.64), v2(0.52, 0.60), v2(0.51, 0.40)]), 40)
				k.lathe("wa.black", PackedVector2Array([v2(0.522, 0.545), v2(0.0, 0.545)]), 40)
				k.sol_cyl(Vector3.ZERO, 0.60, 0.64)
				k.lathe("cu.#d9d5cb", PackedVector2Array([v2(0.605, 0.625), v2(0.600, 0.648), v2(0.560, 0.655), v2(0.522, 0.640), v2(0.517, 0.590)]), 40)
			"photon":      # it cannot bear a draught
				k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.40)))
				for s: float in [-1.0, 0.0, 1.0]:
					k.push(Transform3D(Basis(Vector3.UP, -s * 0.62), Vector3(s * 0.62, 0, 0.15 * absf(s))))
					for t in 13:
						k.bx("blkw", -0.31, 0.16 + 0.125 * t, -0.016, 0.31, 0.165 + 0.110 + 0.125 * t, 0.010, 0.0)
					for t: float in [-0.32, 0.32]:
						k.bx("wal", t - 0.022, 0.0, -0.028, t + 0.022, 1.84, 0.028, 0.004, "b")
					k.bx("wal", -0.31, 1.79, -0.026, 0.31, 1.83, 0.026, 0.004)
					k.pop()
				k.pop()
			"ghost":      # it cannot bear the light: a cupboard, opened for an hour at dusk
				k.bx("blkw", -0.72, 0.0, -0.46, 0.72, 0.07, 0.42, 0.01, "b")
				for s: float in [-1.0, 1.0]:
					k.sb("blkw", minf(s * 0.72, s * 0.68), 0.07, -0.46, maxf(s * 0.72, s * 0.68), 2.10, 0.38, 0.0)
					var turn := 2.25 if s < 0.0 else 1.05
					k.push(Transform3D(Basis(Vector3.UP, s * turn), Vector3(s * 0.70, 0.08, 0.40)))      # (one leaf wide open, the other not quite)
					k.bx("blkw", minf(0.0, -s * 0.69), 0.0, -0.018, maxf(0.0, -s * 0.69), 2.0, 0.018, 0.006)
					for y: float in [0.28, 1.0, 1.72]:
						k.bx("fe", minf(0.0, -s * 0.36), y - 0.022, 0.018, maxf(0.0, -s * 0.36), y + 0.022, 0.025, 0.0, "n")
					k.pop()
				k.sb("blkw", -0.68, 0.07, -0.46, 0.68, 2.10, -0.42, 0.0)
				k.bx("blkw", -0.80, 2.10, -0.52, 0.80, 2.18, 0.48, 0.015)
			"orchid":      # it used to live in a tree in the wind: it is swung, a hundred times in the morning and a hundred at dusk
				h = 0.0
				for s: float in [-1.0, 1.0]:
					k.tube("fe", PackedVector3Array([Vector3(s * 0.80, 0.0, -0.42), Vector3(s * 0.70, 2.25, 0.0), Vector3(s * 0.80, 0.0, 0.42)]), 0.018, 8, true)
					for t in 17:      # (a chain on either hand)
						k.push(Transform3D(Basis(Vector3.UP, 0.4 + PI * 0.5 * (t % 2)), Vector3(s * 0.30, 0.86 + 0.082 * t, 0.0)))
						k.mould("fe", Cd.moved(Cd.outline("oct", 0.026, 0.062, 1), v2(0, 0.0)), Cd.prof_flat(0.0, 0.007, 0.004, 0.0), true)
						k.pop()
				k.tube("fe", PackedVector3Array([Vector3(-0.86, 2.24, 0.0), Vector3(0.86, 2.24, 0.0)]), 0.020, 8, true)
				k.bx(DARK, -0.36, 0.56, -0.24, 0.36, 0.86, 0.24, 0.012)
				k.flat("soil", Cd.rect2(-0.31, -0.19, 0.31, 0.19), 0.866)
				k.sol_box(-0.36, 0.0, -0.24, 0.36, 1.2, 0.24)
			"aloe":      # it has caught a chill
				var row0: Array = []
				var uvs: Array = []
				for t: Array in [[0.420, 0.02], [0.412, 0.22], [0.405, 0.40], [0.418, 0.56], [0.440, 0.68], [0.465, 0.80]]:
					var row := PackedVector3Array()
					for s in 61:
						var u := TAU * s / 60.0
						var sq := 1.0 / maxf(absf(cos(u)), absf(sin(u)))      # (sacking tied round a square block)
						var r := float(t[0]) * lerpf(1.0, minf(sq, 1.24), 0.85) * (1.0 + (0.012 + 0.05 * maxf(0.0, float(t[1]) - 0.40)) * sin(u * 19.0 + float(t[1]) * 3.0))
						row.append(Vector3(cos(u) * r, float(t[1]), sin(u) * r))
					row0.append(row)
				k.sheet("bu.#7a664b", row0, true, -1.0, true)
				for y: float in [0.20, 0.42]:
					var cord := PackedVector3Array()
					for s in 25:
						var u := TAU * s / 24.0
						var r := 0.428 * minf(1.0 / maxf(absf(cos(u)), absf(sin(u))), 1.24)
						cord.append(Vector3(cos(u) * r, y + 0.012 * sin(u * 3.0), sin(u) * r))
					k.tube("rope", cord, 0.010, 6)
		if h > 0.0:
			k.bx(DARK, -0.36, 0.0, -0.36, 0.36, 0.08, 0.36, 0.0, "b")
			k.taper("cu.#3d3a36", Cd.rect2(-0.34, -0.34, 0.34, 0.34), 0.08, Cd.rect2(-0.36, -0.36, 0.36, 0.36), h, {"bot": false, "top": false})
			k.band("cu.#3d3a36", Cd.rect2(-0.36, -0.36, 0.36, 0.36), Cd.rect2(-0.31, -0.31, 0.31, 0.31), h, true)
			k.flat("soil", Cd.rect2(-0.312, -0.312, 0.312, 0.312), h - 0.02)
			k.sol_box(-0.36, 0.0, -0.36, 0.36, h, 0.36)
		k.pop()
		z.omni(P * Vector3(0, 0.34, -0.58), GLOW, 0.55, 3.0, Garden.EVE)
		match key:
			"seapen":
				for s: float in [-0.24, 0.0, 0.24]:
					g.put(key, P * Vector3(s, 0.42, 0.10 * cos(s * 9.0) - 0.05), INF, q[2])
			"orchid":
				for s: float in [-0.18, 0.18]:
					g.put(key, P * Vector3(s, 0.85, 0.0), INF, float(q[2]) * 0.8)
			"photon", "peyote":      # what lies flat is tipped a little toward whoever comes to see it
				if not g.at.has(key):
					g.at[key] = []
				(g.at[key] as Array).append(P * Transform3D((Basis(Vector3.RIGHT, 0.28) * Basis(Vector3.UP, 0.6)).scaled(Vector3.ONE * float(q[2]) * 0.92), Vector3(0, h + 0.05, 0.02)))
			_:
				g.put(key, P * Vector3(0, h - 0.04, 0), INF, q[2])
				if key in ["claw", "hand", "ghost", "cobra"]:
					g.put(key, P * Vector3(0.13, h - 0.04, 0.10), INF, float(q[2]) * 0.8)
					g.put(key, P * Vector3(-0.14, h - 0.04, 0.07), INF, float(q[2]) * 0.7)
		z.thing({"id": "bowl.stranger.%d" % i, "p": P * Vector3(0, 1.0, 0.3), "kind": "look", "reach": 2.4})


## a round mirror on three legs, tilted to throw the sun at what stands before it
static func _heliostat(k: Cd) -> String:
	var nm := "heliostat"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		p.tube("bron", PackedVector3Array([Vector3(cos(a) * 0.20, 0.0, sin(a) * 0.20), Vector3(0, 0.55, 0)]), 0.012, 6, true)
	p.tube("bron", PackedVector3Array([Vector3(0, 0.52, 0), Vector3(0, 1.02, 0)]), 0.016, 8)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.32), Vector3(0, 1.24, 0)))
	p.lathe_z("bron", Vector3(0, 0, -0.02), 0.245, 0.03, 32)
	p.lathe_z("mi", Vector3(0, 0, 0.012), 0.225, 0.004, 32)
	p.pop()
	return nm


static func _brazier(k: Cd) -> String:
	var nm := "bbrazier"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for j in 3:
		var a := TAU * j / 3.0
		p.tube("fe", PackedVector3Array([Vector3(cos(a) * 0.22, 0.0, sin(a) * 0.22), Vector3(cos(a) * 0.13, 0.20, sin(a) * 0.13), Vector3(cos(a) * 0.19, 0.42, sin(a) * 0.19)]), 0.012, 6, true)
	p.lathe("fe", PackedVector2Array([v2(0.0, 0.33), v2(0.12, 0.35), v2(0.21, 0.43), v2(0.24, 0.48), v2(0.26, 0.48), v2(0.255, 0.46)]), 24)
	p.lathe("g.ember", PackedVector2Array([v2(0.215, 0.455), v2(0.12, 0.475), v2(0.0, 0.485)]), 16)
	p.sol_cyl(Vector3.ZERO, 0.24, 0.5)
	return nm


# ------------------------------------------------------------------ small things
static func _things(z: Node3D, k: Cd) -> void:
	# on every ring a seat let into the bed: the physicians send the homesick to sit for an hour in their own weather
	for j in range(1, 8):
		var a := deg_to_rad(BENCH[j])
		var b := _brink(j) + (1.08 if j < 7 else 1.32)
		var r: float = R[j]
		k.push(rad(a))
		k.flat(STONE, Cd.rect2(b, -1.15, r + 0.02, 1.15), -float(j) + 0.055)
		for s: float in [-1.0, 1.0]:
			k.bx(DARK, b, -float(j) - 0.02, s * 1.22 - 0.07, r, -float(j) + 0.14, s * 1.22 + 0.07, 0.01, "b")
		k.pop()
		var P := look_in(a, r - 0.36, -float(j) + 0.055)
		k.put(_seat(k), P)
		k.put(Parts.cushion(k, "rp.#4d3a2a", 0.48, 0.46, 0.09, "rp.#33261c"), P * Transform3D(Basis(Vector3.UP, 0.16), Vector3(-0.42, 0.44, 0.02)))
		z.thing({"id": "bowl.bench.%d" % j, "p": P * Vector3(0, 0.8, 0.2), "kind": "sit", "reach": 2.0})
	# by the stair, on every ring, a glass with a thread of dark spirit in it, longer the lower one comes
	for j in 8:
		var y := -float(j)
		var r := float(R[j]) - (1.86 if j < 7 else 1.1) if j > 0 else 26.9
		var p := pol(AXIS, r) + pol(AXIS + PI * 0.5, 2.24 if j > 0 else 2.6)
		k.push(Transform3D(Basis(Vector3.UP, -AXIS + PI * 0.5), Vector3(p.x, y, p.y)))
		k.put(_gauge(k), Transform3D.IDENTITY)
		var h := 0.16 + 0.085 * j
		k.tube("gz.#7d1712", PackedVector3Array([Vector3(0, 0.70, 0.034), Vector3(0, 0.72 + h, 0.034)]), 0.007, 8, true)
		k.sol_box(-0.12, 0.0, -0.08, 0.12, 1.6, 0.08)
		k.pop()
		if j % 2 == 0:
			z.thing({"id": "bowl.gauge", "p": Vector3(p.x, y + 1.2, p.y), "kind": "look", "reach": 2.0})
	# glass bells over what has not made up its mind, on the fourth ring
	for q in 7:
		var a := deg_to_rad(98.0 + 3.1 * q)
		var r := 14.58 + 0.25 * (q % 2)
		var nm := "cloche"
		if not k.has_part(nm):
			var c := k.piece(nm)
			c.lathe("glass", PackedVector2Array([v2(0.23, 0.0), v2(0.235, 0.16), v2(0.20, 0.29), v2(0.10, 0.36), v2(0.02, 0.375)]), 24)
			c.ball("glass", Vector3(0, 0.41, 0), 0.035, 10)
		k.put(nm, rad(a, r, -3.94))
		var t := pol(a, r)
		if q == 4:      # under this one there is a stone, and a slip leans on it
			k.put(Garden.boulder(k, 2), Transform3D(Basis(Vector3.UP, 0.8).scaled(Vector3(0.14, 0.15, 0.14)), Vector3(t.x, -3.93, t.y)))
			k.push(Transform3D(Basis(Vector3.UP, -a - PI * 0.5) * Basis(Vector3.RIGHT, -0.42), Vector3(t.x, -3.935, t.y) + Vector3(-cos(a), 0, -sin(a)) * 0.095))
			k.bx("page.a", -0.034, 0.0, 0.0, 0.034, 0.046, 0.0008, 0.0)
			k.pop()
			continue
		z.grow().put(["cobra", "ghost", "pleat"][q % 3], Vector3(t.x, -3.94, t.y), INF, [0.30, 0.50, 0.24][q % 3])
	var mid := pol(deg_to_rad(107.0), 13.6)
	z.thing({"id": "bowl.cloches", "p": Vector3(mid.x, -3.4, mid.y), "kind": "look", "reach": 2.4})
	# the weather book, under a lead roof just inside the gate; the gardeners' tools
	var B := look_out(AXIS + 0.135, 27.1)
	k.push(B)
	for s in 4:
		var x := -0.62 if s % 2 == 0 else 0.62
		var y := -0.62 if s < 2 else 0.62
		k.bx(DARK, x - 0.09, 0.0, y - 0.09, x + 0.09, 0.14, y + 0.09, 0.01, "b")
		k.lathe_at("bron", v2(x, y), PackedVector2Array([v2(0.040, 0.14), v2(0.030, 0.22), v2(0.026, 2.30), v2(0.040, 2.38)]), 12)
		k.sol_cyl(Vector3(x, 0, y), 0.08, 2.4)
	Shell.hipped(k, "rf.pb", Vector3(0, 2.38, 0), 0.98, 0.98, 0.66, {"under": "wal", "gold": "bron", "fin": 0.34, "ridge": 0.0, "shut": true})
	k.pop()
	z.prop("xanadu_book_lectern", B.origin, -AXIS - 0.135 + PI * 0.5, 1.0, {"lacquer": "wal", "gold": "brass", "cr": "br"})
	z.thing({"id": "bowl.book", "p": B * Vector3(0, 1.2, 0.1), "kind": "read", "reach": 2.2})
	var rack := look_in(deg_to_rad(100.0), 29.2)
	z.prop("xanadu_common_tool_rack", rack.origin, -deg_to_rad(100.0) - PI * 0.5, 1.0, {"lacquer": "wal", "gold": "brass", "cr": "br"})
	z.thing({"id": "bowl.tools", "p": rack * Vector3(0, 1.0, 0.3), "kind": "look", "reach": 2.2})
	z.thing({"id": "bowl.steps", "p": Vector3(cos(deg_to_rad(122.0)) * 25.0, -0.4, sin(deg_to_rad(122.0)) * 25.0), "kind": "look", "reach": 2.6})


## a seat: one stone on two, hollowed by those who have sat on it
static func _seat(k: Cd) -> String:
	var nm := "bseat"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for s: float in [-1.0, 1.0]:
		p.bx(STONE, s * 0.62 - 0.13, 0.0, -0.20, s * 0.62 + 0.13, 0.34, 0.20, 0.015, "bt")
	var rows: Array = []
	for j in 9:
		var w := lerpf(-0.24, 0.24, j / 8.0)
		var row := PackedVector3Array()
		for i in 25:
			var x := lerpf(-0.90, 0.90, i / 24.0)
			row.append(Vector3(x, 0.455 - 0.016 * exp(-pow((x + 0.38) / 0.24, 2.0)) * (1.0 - pow(w / 0.24, 2.0)) - 0.020 * exp(-pow((x - 0.36) / 0.24, 2.0)) * (1.0 - pow(w / 0.24, 2.0)), w))
		rows.append(row)
	p.sheet(STONE, rows, false, -1.0)
	p.bx(STONE, -0.90, 0.33, -0.24, 0.90, 0.455, 0.24, 0.0, "t")
	p.sol_box(-0.90, 0.0, -0.24, 0.90, 0.45, 0.24)
	return nm
