extends RefCounted
## THE BOWL OF CLIMATES. Seen from above, a target: seven rings of terraces and a steaming white eye. Whoever walks in it sees none of that, only that every
## ring has one colour, and that it gets warmer. One light: the noon on the seven rings; by night a row of glass beads along every brink, and the steam over it.
## Fitted stone, as the hill people of the south cut it, a metre a ring: Oidong's plants at the cool rim, Opal Valley's in the middle, the Rift's at the bottom,
## where the baths' hot waste goes round under the floor in pipes before it is let go. The rings: crimson, saffron, gold, green, turquoise, blue, violet; the rim
## is white. *(p)* The colder the ring the warmer its colour: the gardeners say the plants are showing off.
## Axes: the zone's own (168, -1.2, 43): x east, z south; the rim at 0, the bottom at -7. An angle a is the way (cos a, sin a): 0 east, 90 degrees south.
const Cd := preload("res://citadel/cd_kit.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")

const R := [28.0, 25.6, 22.4, 19.2, 16.0, 12.8, 9.6, 6.4]      # ring j lies between R[j + 1] and R[j], j metres down
const HUE := ["wh", "cr", "sf", "go", "gr", "tq", "bl", "vi"]
const LIT := {"wh": Color(1.0, 0.94, 0.84), "cr": Color(1.0, 0.24, 0.17), "sf": Color(1.0, 0.50, 0.14), "go": Color(1.0, 0.78, 0.28), "gr": Color(0.48, 1.0, 0.38), "tq": Color(0.28, 0.95, 0.86),
	"bl": Color(0.32, 0.52, 1.0), "vi": Color(0.68, 0.40, 1.0)}
const AXIS := 2.42601                    # the guests' stair comes down from the south-west,
const WATER := -0.785398                 # the water from over against it
const STEPS := [0.0, 124.0, 72.6, 21.1, -30.3, -81.7, -133.1, 184.0]      # where the gardeners' steps come up to the brink of each wall (degrees): once round, with the sun
const BENCH := [0.0, 200.0, 250.0, 285.0, 60.0, 20.0, 265.0, 275.0]
const POOL := 3.5
const WALL := 29.6                       # the white wall round it all: its inner face,
const BACK := 30.15
const TALL := 2.5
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
	_year(z, k)
	_stair(z, k)
	_flying(k)
	_eye(z, k)
	_water(z, k)
	_hand(z, k)
	_portal(z, k)
	_strangers(z, k)
	_things(z, k)
	_sown(z)


## the rings themselves: a metre of fitted stone, a strip of glaze in the ring's colour, a kerb at the brink; below it a bed, then the way
static func _rings(k: Cd) -> void:
	for j in range(1, 8):
		var r: float = R[j]
		var y1 := -float(j - 1)
		var y0 := -float(j)
		var hue: String = HUE[j]
		k.lathe("ln." + hue, PackedVector2Array([v2(r - 0.020, y1 - 0.18), v2(r - 0.026, y1 - 0.23), v2(r - 0.020, y1 - 0.28)]), SEG)      # (a line of glass, lit at dusk)
		k.lathe("tl." + hue, PackedVector2Array([v2(r - 0.012, y1 - 0.18), v2(r - 0.012, y1 - 0.48), v2(r, y1 - 0.48)]), SEG)
		k.lathe("poly", PackedVector2Array([v2(r, y1 - 0.48), v2(r, y0 - 0.02)]), SEG)
		var gap := 1.5 / r
		k.lathe("cal", PackedVector2Array([v2(r + 0.25, y1), v2(r + 0.25, y1 + 0.055), v2(r + 0.235, y1 + 0.07), v2(r - 0.035, y1 + 0.07), v2(r - 0.05, y1 + 0.055), v2(r - 0.05, y1 - 0.18), v2(r, y1 - 0.18)]), SEG, AXIS + gap, AXIS + TAU - gap)
		# the way, its border, the bed
		var b := _brink(j) + 0.25
		var w := 0.86 if j < 7 else 1.10
		var cut := 1.9 / (b + w)
		k.lathe("tl." + hue, PackedVector2Array([v2(b + w, y0), v2(b - 0.02, y0)]), SEG)
		k.lathe("cal", PackedVector2Array([v2(b + w + 0.12, y0 - 0.02), v2(b + w + 0.12, y0 + 0.08), v2(b + w, y0 + 0.08), v2(b + w, y0 - 0.02)]), SEG, AXIS + cut, AXIS + TAU - cut)
		cut = 1.96 / (b + w + 0.11)
		k.lathe("soil", PackedVector2Array([v2(r + 0.02, y0 + 0.03), v2(lerpf(b + w, r, 0.5), y0 + 0.045), v2(b + w + 0.11, y0 + 0.03)]), SEG, AXIS + cut, AXIS + TAU - cut)
		# in the kerb a boss of glass every metre and a half, whose lamp is lit at dusk
		var n := roundi(TAU * r / 1.5)
		for q in n:
			var a := TAU * (q + 0.5) / n
			if absf(angle_difference(a, AXIS)) * r > 1.7 and absf(angle_difference(a, WATER)) * r > 0.4:
				k.put(_boss(k, hue), rad(a, r + 0.10, y1 + 0.068))
	k.lathe("tl.wh", PackedVector2Array([v2(28.0, 0.0), v2(25.83, 0.0)]), SEG)
	k.lathe("cal", PackedVector2Array([v2(28.16, -0.02), v2(28.16, 0.012), v2(28.0, 0.012), v2(28.0, -0.02)]), SEG)
	k.lathe("cu.sl", PackedVector2Array([v2(WALL + 0.02, 0.0), v2(28.14, 0.0)]), SEG)


static func _boss(k: Cd, hue: String) -> String:
	var nm := "boss_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 120.0)
	p.lathe("ln." + hue, PackedVector2Array([v2(0.082, 0.0), v2(0.078, 0.020), v2(0.056, 0.040), v2(0.0, 0.050)]), 14)
	p.lathe("gilt", PackedVector2Array([v2(0.104, 0.0), v2(0.100, 0.010), v2(0.080, 0.012)]), 14)
	k.shadeless(nm)
	return nm


## THE YEAR, painted on the white wall: every day of it a hand wide, as high as the sun stood that noon, from the gate round to the gate with the sun. The paint lies
## in the rings' own colours, one over the other: at midwinter there is a line of crimson, at midsummer a hill of all seven. A gilt sun is moved on every morning
static func _noon(day: float) -> float:
	return 0.60 + 1.44 * (0.5 + 0.5 * sin(TAU * day / 364.0)) + 0.05


static func _day(day: float, y: float, out := 0.0) -> Vector3:
	var gap := 4.0 / WALL
	var a := AXIS - gap - (TAU - 2.0 * gap) * day / 364.0
	return Vector3(cos(a) * (WALL - out), y, sin(a) * (WALL - out))


static func _year(z: Node3D, k: Cd) -> void:
	var line := PackedVector3Array()
	for d in 364:
		var y0 := _noon(d)
		var y1 := _noon(d + 1.0)
		var way := atan2(_day(d + 0.5, 0).z, _day(d + 0.5, 0).x)
		if absf(angle_difference(way, WATER)) * WALL < 2.35:
			if line.size() > 1:
				k.tube("gilt", line, 0.013, 5)
			line = PackedVector3Array()
			continue
		var n := Vector3(-cos(way), 0, -sin(way))
		for h in 7:
			var a := 0.60 + 0.213 * h
			var b := a + 0.213
			if maxf(y0, y1) > a + 0.002:
				k.quad("pt." + str(HUE[h + 1]), _day(d, a, 0.024), _day(d + 1.0, a, 0.024), _day(d + 1.0, clampf(y1, a, b), 0.024), _day(d, clampf(y0, a, b), 0.024), n)
		if line.is_empty():
			line.append(_day(d, y0, 0.028))
		line.append(_day(d + 1.0, y1, 0.028))
		if d % 7 == 0:      # a mark for every Sande
			k.put(_week(k), Transform3D(Basis(Vector3.UP, -way - PI * 0.5), _day(d + 0.5, _noon(d + 0.5), 0.018)))
	k.tube("gilt", line, 0.013, 5)
	var kit := Cd.new()
	kit.lathe_z("gilt", Vector3(0, 0, 0.02), 0.115, 0.03, 20)
	for q in 12:
		var a := TAU * q / 12.0
		kit.tube("gilt", PackedVector3Array([Vector3(cos(a) * 0.10, sin(a) * 0.10, 0.03), Vector3(cos(a) * (0.25 if q % 2 == 0 else 0.19), sin(a) * (0.25 if q % 2 == 0 else 0.19), 0.02)]), 0.011, 5, true)
	var seat := func(d: int) -> Transform3D:
		var p := _day(d + 0.5, _noon(d + 0.5), 0.02)
		return Transform3D(Basis(Vector3.UP, -atan2(p.z, p.x) - PI * 0.5), p)
	var now := func() -> int: return posmod(int(z.host.sim_day), 364) if z.host != null else 0
	var sun: Node3D = z.mover("today", kit, seat.call(now.call()))
	var seen := [-1]
	z.tick(func(_dt: float) -> void:
		var d: int = now.call()
		if d != seen[0]:
			seen[0] = d
			sun.transform = seat.call(d))
	z.thing({"id": "bowl.year", "p": _day(352.0, 1.2, 0.3), "kind": "read", "reach": 2.6})


static func _week(k: Cd) -> String:
	var nm := "sande"
	if not k.has_part(nm):
		var p := k.piece(nm, 80.0)
		p.lathe_z("gilt", Vector3(0, 0, 0.004), 0.050, 0.014, 14)
		p.lathe_z("gz.wh", Vector3(0, 0, 0.016), 0.030, 0.010, 10)
		k.shadeless(nm)
	return nm


## the white wall, and the ground outside it under the firs: the Bowl's square is nobody else's
static func _round(z: Node3D, k: Cd) -> void:
	var gap := 3.32 / 29.9
	var a0 := AXIS + gap
	var a1 := AXIS + TAU - gap
	k.lathe("poly", PackedVector2Array([v2(WALL - 0.06, 0.52), v2(WALL - 0.06, 0.0)]), SEG, a0, a1)
	k.lathe("cal", PackedVector2Array([v2(WALL, 0.58), v2(WALL - 0.08, 0.56), v2(WALL - 0.08, 0.50), v2(WALL - 0.06, 0.50)]), SEG, a0, a1)
	k.lathe("pt.wh", PackedVector2Array([v2(WALL, TALL - 0.42), v2(WALL, 0.56)]), SEG, a0, a1)
	k.lathe("cu.cm", PackedVector2Array([v2(WALL, TALL), v2(WALL - 0.03, TALL), v2(WALL - 0.03, TALL - 0.42), v2(WALL, TALL - 0.42)]), SEG, a0, a1)
	k.lathe("poly", PackedVector2Array([v2(BACK + 0.06, -0.5), v2(BACK + 0.06, 0.52), v2(BACK, 0.56)]), SEG, a0, a1)
	k.lathe("pt.wh", PackedVector2Array([v2(BACK, 0.56), v2(BACK, TALL - 0.42)]), SEG, a0, a1)
	k.lathe("cu.cm", PackedVector2Array([v2(BACK, TALL - 0.42), v2(BACK + 0.03, TALL - 0.42), v2(BACK + 0.03, TALL), v2(BACK, TALL)]), SEG, a0, a1)
	k.lathe("rf.cel", PackedVector2Array([v2(BACK - 0.05, TALL - 0.02), v2(BACK + 0.22, TALL - 0.02), v2(BACK + 0.24, TALL + 0.03), v2((WALL + BACK) * 0.5 + 0.10, TALL + 0.34), v2((WALL + BACK) * 0.5, TALL + 0.40),
		v2((WALL + BACK) * 0.5 - 0.10, TALL + 0.34), v2(WALL - 0.24, TALL + 0.03), v2(WALL - 0.22, TALL - 0.02), v2(WALL + 0.05, TALL - 0.02)]), SEG, a0, a1)
	var m := 44
	for q in m:
		var b0 := lerpf(a0, a1, float(q) / m)
		var b1 := lerpf(a0, a1, float(q + 1) / m)
		var half := (b1 - b0) * 0.5 * BACK + 0.05
		k.push(rad((b0 + b1) * 0.5))
		k.sol_box(WALL, -0.5, -half, BACK + 0.1, TALL + 0.3, half)
		k.pop()
	# outside: needles, out to the edges of the square and a little under the ground beyond
	var rows: Array = []
	for t: Array in [[0.0, 0.0], [0.4, 0.0], [0.8, 0.0], [1.0, -0.02], [1.16, -0.55]]:
		var row := PackedVector3Array()
		for q in SEG + 1:
			var a := TAU * q / SEG
			var out := maxf(31.6, 28.3 / maxf(absf(cos(a)), absf(sin(a))))
			var p := pol(a, lerpf(BACK - 0.05, out, float(t[0])))
			row.append(Vector3(p.x, float(t[1]) - 0.015, p.y))
		rows.append(row)
	k.sheet("needl", rows, true, 1.0)
	# the place before the gate, at the end of the Counting Street
	var c := pol(AXIS, 35.2)
	k.flat("cobb", Cd.ring(40, 5.3, c), 0.0)
	k.flat("cobb", PackedVector2Array([v2(-30.6, 18.0), v2(c.x, c.y - 5.2), v2(c.x, c.y + 5.2), v2(-30.6, 29.0)]), 0.004)
	k.push(rad(AXIS))
	k.flat("cobb", Cd.rect2(29.9, -2.6, 33.0, 2.6), 0.004)
	k.pop()
	k.lathe_at("cal", c, PackedVector2Array([v2(5.55, -0.03), v2(5.55, 0.05), v2(5.30, 0.05), v2(5.30, -0.03)]), 48)
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	for q: Array in [[27.0, -27.0, "cedar", 0.62], [31.5, -22.0, "pagfir", 0.62], [22.0, -31.5, "larch", 0.95], [27.6, -20.4, "cedar.s", 0.9], [20.6, -27.4, "pagfir", 0.5], [33.2, -30.2, "pagfir", 0.7],
			[27.0, 27.0, "pagfir", 0.66], [31.4, 21.6, "cedar", 0.55], [21.4, 31.0, "cedar.s", 1.0], [27.6, 20.8, "larch", 0.9], [20.8, 27.4, "cedar", 0.5],
			[-27.0, -27.0, "cedar", 0.62], [-31.4, -22.0, "larch", 1.0], [-22.0, -31.4, "pagfir", 0.6], [-20.8, -27.2, "cedar.s", 0.85], [-27.6, -20.4, "pagfir", 0.52], [-32.4, -30.0, "cedar", 0.7],
			[-19.6, 32.0, "cedar.s", 0.8], [-15.6, 29.8, "larch", 0.7], [-31.6, 13.8, "cedar.s", 0.75], [-32.2, 8.6, "pagfir", 0.5]]:
		g.put(q[2], Vector3(clampf(q[0], -28.4, 28.4), -0.1, clampf(q[1], -28.4, 28.4)), INF, q[3])
	for q in 260:
		var p := v2(rng.randf_range(-28.0, 28.0), rng.randf_range(-28.0, 28.0))
		if p.length() > 31.2 and p.distance_to(c) > 6.2:
			g.put(["fern", "osmanthus", "ferng", "cotton", "berry"][rng.randi() % 5], Vector3(p.x, 0.0, p.y), INF, rng.randf_range(0.8, 1.3))


## what is planted where: nothing on the stairs, the gardeners' steps, the seats and the water's way
static func _kept(p: Vector2, j: int) -> bool:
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


static func _sown(z: Node3D) -> void:
	var low := [[], [["cup.cr", 1.4], ["boon.cr", 1.5], ["cup.cr", 1.5], ["coral", 0.9]], [["cup.or", 1.4], ["boon.sf", 1.5], ["jadeplant", 1.0]], [["boon.go", 1.5], ["cup.go", 1.4], ["snail", 0.8]],
		[["boon.gr", 1.5], ["prismfern", 0.24], ["clover", 1.4]], [["boon.tq", 1.5], ["cup.tq", 1.4], ["hyalite", 0.32]], [["boon.bl", 1.5], ["cup.bl", 1.4]], [["boon.vi", 1.5], ["cup.vi", 1.4]]]
	var mid := [[], [["poppy", 1.15], ["blood", 0.95], ["fan.r", 1.0], ["poppy", 1.2], ["coral", 1.2]], [["firelily", 1.0], ["fan.o", 1.0], ["ember", 1.1], ["crest", 0.9]], [["flax", 1.2], ["saffron", 1.1], ["snail", 1.1], ["flax", 1.2]],
		[["fan.g", 1.0], ["ferng", 0.8], ["cobra", 0.85], ["fern", 0.8]], [["fan.t", 1.0], ["hyalite", 0.75], ["fan.t", 1.1]], [["fan.b", 1.0], ["lupin", 1.1], ["lobelia", 1.0]], [["mistfern", 0.75], ["thornwhip", 0.6], ["crown", 0.8], ["lupin", 0.9]]]
	var tall := [[], [["maple", 0.33], ["arbutus", 0.34], ["flame", 0.18]], [["larch", 0.24], ["parrotia", 0.28]], [["sinter", 0.42], ["candelabra", 0.14]], [["opalbark", 0.28], ["nacre", 0.29], ["jade", 0.25]],
		[["cryo", 0.60], ["prism", 0.50]], [["frill", 0.12], ["comb", 0.24], ["beard", 0.16]], [["maw", 0.23], ["hood", 0.19], ["chimney", 0.25]]]
	var every := [0.0, 5.2, 4.8, 4.4, 4.0, 3.4, 3.0, 2.5]
	for j in range(1, 8):
		var a := _brink(j) + 1.36
		var b := float(R[j]) - 0.12
		if j == 7:
			a = POOL + 1.75
		_sow(z, j, a, a + 0.62, 0.27, low[j])
		_sow(z, j, a + 0.62, b, 0.40, mid[j], 3.4)
		_stand(z, j, every[j], 0.95 if j < 7 else 0.62, tall[j])


# ------------------------------------------------------------------ ways down
## the guests' stair: seven flights of six, the risers of each in the colour one is coming to
static func _stair(z: Node3D, k: Cd) -> void:
	k.push(rad(AXIS))
	for j in range(1, 8):
		var r: float = R[j]
		var y1 := -float(j - 1)
		var y0 := -float(j)
		var hue: String = HUE[j]
		k.bx("cal", r - 0.05, y1 - 0.20, -1.5, r + 0.26, y1 + 0.004, 1.5, 0.0, "be")
		var x := r - 0.05
		for i in 5:
			var y := y1 - (i + 1) / 6.0
			k.bx("cal", x - 0.33, y0 - 0.02, -1.5, x, y, 1.5, 0.012, "be")
			k.quad("tl." + hue, Vector3(x - 0.335, y - 1.0 / 6.0 + 0.012, -1.46), Vector3(x - 0.335, y - 1.0 / 6.0 + 0.012, 1.46), Vector3(x - 0.335, y - 0.02, 1.46), Vector3(x - 0.335, y - 0.02, -1.46), Vector3.LEFT)
			x -= 0.33
		k.quad("tl." + hue, Vector3(r - 0.055, y1 - 0.155, -1.46), Vector3(r - 0.055, y1 - 0.155, 1.46), Vector3(r - 0.055, y1 - 0.02, 1.46), Vector3(r - 0.055, y1 - 0.02, -1.46), Vector3.LEFT)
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
			_cheek(k, "cal", PackedVector2Array([v2(r + 0.0, y1 + 0.42), v2(r - 1.72, y0 + 0.47), v2(r - 2.05, y0 + 0.47)]), PackedVector2Array([v2(r + 0.0, y1 + 0.32), v2(r - 1.72, y0 + 0.39), v2(r - 2.05, y0 + 0.39)]), z0 - 0.04, z1 + 0.04)
			k.sol_hull(PackedVector3Array([Vector3(r, y0 - 0.2, z0), Vector3(r, y0 - 0.2, z1), Vector3(r - 2.0, y0 - 0.2, z0), Vector3(r - 2.0, y0 - 0.2, z1), Vector3(r, y1 + 0.42, z0), Vector3(r, y1 + 0.42, z1), Vector3(r - 2.0, y0 + 0.47, z0), Vector3(r - 2.0, y0 + 0.47, z1)]))
		var x0 := _brink(j) + (1.08 if j < 7 else 1.32)
		k.flat("cu.wh", Cd.rect2(x0, -1.9, r - 1.6, 1.9), y0 + 0.008)
		for s: float in [-1.0, 1.0]:
			k.bx("cal", x0 + 0.04, y0 - 0.02, minf(s * 1.9, s * 2.02), r, y0 + 0.08, maxf(s * 1.9, s * 2.02), 0.01, "be")
			k.flat("soil", Cd.rect2(x0 + 0.1, minf(s * 1.95, s * 2.8), r + 0.02, maxf(s * 1.95, s * 2.8)), y0 + 0.024)
	k.pop()
	for j in 8:
		var y := -float(j)
		var r := 26.4 if j == 0 else float(R[j]) - 2.12 if j < 7 else 4.9
		for s: float in [-1.0, 1.0]:
			var p := pol(AXIS, r) + pol(AXIS + PI * 0.5, s * (2.0 if j == 0 else 1.67 if j < 7 else 2.15))
			Garden.lamp(z, Vector3(p.x, y, p.y), 1.25, "ln." + str(HUE[j]), "gilt", 0.75 if s < 0.0 else 0.0, 5.5, LIT[HUE[j]])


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
	k.lathe("gz.wh", PackedVector2Array([v2(POOL + 0.30, -7.02), v2(POOL + 0.30, -6.78), v2(POOL + 0.26, -6.74), v2(POOL + 0.04, -6.74), v2(POOL, -6.78), v2(POOL, -7.5)]), 72)
	k.lathe("gz.vi", PackedVector2Array([v2(POOL + 0.312, -6.94), v2(POOL + 0.312, -6.86)]), 72)
	k.flat("wa.milk", Cd.ring(48, POOL + 0.02), -6.90)
	# the island: a boss of sinter the hot water has built, and on it the Rift's great tree
	var rows: Array = []
	for q: Array in [[2.25, -7.4], [2.02, -6.95], [1.80, -6.80], [1.77, -6.70], [1.46, -6.60], [1.42, -6.49], [0.75, -6.42], [0.02, -6.40]]:
		var row := PackedVector3Array()
		for i in 49:
			var a := TAU * i / 48.0
			var r: float = float(q[0]) * (1.0 + 0.07 * sin(a * 3.0 + 1.0) + 0.045 * sin(a * 7.0 + float(q[1]) * 9.0))
			row.append(Vector3(cos(a) * r, float(q[1]), sin(a) * r))
		rows.append(row)
	k.sheet("snow", rows, true, -1.0)
	z.grow().put("lacecap", Vector3(0, -7.05, 0), 0.9, 0.58)
	k.sol_cyl(Vector3(0, -6.7, 0), 0.42, 6.0)
	for q in 9:
		var a := TAU * q / 9.0 + 0.3
		z.grow().put(["rainbowlily", "victoria", "rainbowlily"][q % 3], Vector3(cos(a) * 2.75, -6.88, sin(a) * 2.75), INF, 0.8 if q % 3 != 1 else 0.5)
	for q in 26:
		var a := TAU * q / 26.0
		z.grow().put(["mistfern", "boon.vi", "cup.vi"][q % 3], Vector3(cos(a) * 1.58, -6.62, sin(a) * 1.58), INF, 0.5 if q % 3 == 0 else 1.1)
	Garden.steam(z, Vector3(0, -6.7, 0), 2.7, {"n": 34, "size": 3.4, "up": 0.40, "a": 0.105, "life": 10.0})
	Garden.steam(z, Vector3(0, -6.8, 0), 3.0, {"n": 26, "size": 1.8, "up": 0.22, "a": 0.13, "life": 7.0})
	for j in 3:
		k.flat("mist.%d" % (j + 1), Cd.ring(40, 6.35), -6.78 + 0.34 * j)
	z.omni(Vector3(1.9, -6.2, 0.6), Color(0.95, 0.86, 1.0), 2.2, 9.0, Garden.EVE)
	z.omni(Vector3(-1.7, -6.2, -1.0), Color(0.80, 0.70, 1.0), 1.6, 8.0, Garden.EVE)
	for q in 8:
		k.put(_boss(k, "wh"), rad(TAU * (q + 0.5) / 8.0, POOL + 0.15, -6.742))
	z.thing({"id": "bowl.pool", "p": Vector3(cos(AXIS) * 4.3, -5.8, sin(AXIS) * 4.3), "kind": "look", "reach": 2.6})
	z.thing({"id": "bowl.tree", "p": Vector3(0, -5.2, 0), "kind": "look", "reach": 5.0})


# ------------------------------------------------------------------ the water
## from the Hand across the rim, over seven brinks from a bronze lip into seven basins, and into the eye: three litres a second
static func _water(z: Node3D, k: Cd) -> void:
	var T := rad(WATER)
	var f := Flow.new()
	k.push(T)
	_basin(k, 27.0, 0.0, 1.06, 0.48, "gz.wh", false)
	Garden.channel(k, PackedVector2Array([v2(26.02, 0.0), v2(25.88, 0.0), v2(25.72, 0.0)]), 0.22, 0.09, {"kb": 0.11, "h": 0.12, "deep": 0.10, "water": 0.045})
	for j in range(1, 8):
		var r: float = R[j]
		var y1 := -float(j - 1)
		var y0 := -float(j)
		var hue: String = HUE[j]
		# the lip
		k.taper("bron", PackedVector2Array([v2(r - 0.30, -0.13), v2(r + 0.24, -0.17), v2(r + 0.24, 0.17), v2(r - 0.30, 0.13)]), y1 + 0.02, PackedVector2Array([v2(r - 0.34, -0.15), v2(r + 0.24, -0.19), v2(r + 0.24, 0.19), v2(r - 0.34, 0.15)]), y1 + 0.075, {"bot": true})
		var e := PackedVector3Array()
		for i in 7:
			e.append(T * Vector3(r - 0.33, y1 + 0.085, lerpf(-0.13, 0.13, i / 6.0)))
		f.sheet(e, T.basis * Vector3(-0.42, 0.05, 0.0), y0 + 0.36, {"seg": 9, "dense": 0.85, "air": 0.20, "grain": 1.2})
		Flow.foam(z, T * Vector3(r - 0.52, y0 + 0.375, 0.0), 0.34)
		_basin(k, r, y0, 0.86, 0.44, "gz." + hue)
		var to := _brink(j) + 0.10 if j < 7 else POOL + 0.18
		var line := PackedVector2Array()
		for i in 5:
			line.append(v2(lerpf(r - 0.80, to, i / 4.0), 0.0))
		z.omni(T * Vector3(r - 1.1, y0 + 0.9, 0.0), LIT[hue], 0.8, 5.0, Garden.EVE)
		Garden.channel(k, line, 0.22, y0 + 0.09, {"kb": 0.11, "h": 0.12, "deep": 0.10, "water": 0.045, "lining": "gz." + hue})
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
	k.flat("wa.pool", o, h - 0.075)
	var pts := PackedVector3Array()
	for i in 9:
		var t := lerpf(a0, a1, i / 8.0)
		pts.append(Vector3(cos(t) * a, 0.0, sin(t) * a))
		pts.append(Vector3(cos(t) * a, h, sin(t) * a))
	k.sol_hull(pts)
	k.pop()


## the Hand: it comes out of the wall in its sleeve and holds up what it has, and what it has runs through its fingers
static func _hand(z: Node3D, k: Cd) -> void:
	k.push(look_in(WATER, WALL - 0.17))      # the slab it comes out of: the gate's twin
	k.bx("poly", -2.3, -0.2, -0.95, 2.3, 5.3, 0.0, 0.03)
	k.bx("cu.cm", -2.38, 5.28, -1.03, 2.38, 5.50, 0.08, 0.02)
	k.crest("poly", PackedVector2Array([v2(-2.2, -0.47), v2(2.2, -0.47)]), 5.50, 1.1, 0.78, {"kind": "step", "t": 0.5})
	var night := Cd.moved(Cd.outline("trap", 3.3, 4.1, 2), v2(0, 0.62))
	k.plate("tl.bl", night, 0.012)
	k.mould("cal", night, Cd.prof_flat(0.0, 0.16, 0.06, 0.012), true)
	for q in 16:      # the giant's ring behind the sleeve
		var a := TAU * q / 16.0
		k.push(Transform3D(Basis(Vector3.BACK, a), Vector3(0, 3.02, 0.016)))
		k.plate("gilt", PackedVector2Array([v2(1.08, -0.06), v2(1.44 if q % 2 == 0 else 1.28, 0.0), v2(1.08, 0.06)]), 0.0)
		k.pop()
	k.sol_box(-2.3, -0.2, -0.95, 2.3, 5.5, 0.02)
	k.pop()
	var H := look_in(WATER, WALL - 0.17, 3.02) * Transform3D(Basis.from_scale(Vector3.ONE * 1.7), Vector3.ZERO)
	k.push(H)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))      # (y is the way it points)
	k.lathe("gz.bl", PackedVector2Array([v2(0.62, -0.05), v2(0.60, 0.05), v2(0.47, 0.13), v2(0.42, 0.22), v2(0.40, 0.30), v2(0.36, 0.30), v2(0.30, 0.16), v2(0.0, 0.10)]), 36)
	k.lathe("gilt", PackedVector2Array([v2(0.402, 0.22), v2(0.43, 0.24), v2(0.43, 0.29), v2(0.402, 0.31), v2(0.36, 0.31)]), 36)
	k.pop()
	var skin := "cal"
	k.tube(skin, PackedVector3Array([Vector3(0, -0.02, 0.06), Vector3(0, -0.05, 0.40), Vector3(0, -0.09, 0.62), Vector3(0, -0.10, 0.74)]), [0.235, 0.195, 0.165, 0.175], 20)
	for t: Array in [[0.56, 0.178], [0.60, 0.172]]:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.082, t[0])))
		k.lathe("gilt", PackedVector2Array([v2(float(t[1]) - 0.01, -0.016), v2(float(t[1]) + 0.016, -0.012), v2(float(t[1]) + 0.022, 0.0), v2(float(t[1]) + 0.016, 0.012), v2(float(t[1]) - 0.01, 0.016)]), 28)
		k.pop()
	# the palm: hollow above, full below
	var rows: Array = []
	for i in 17:
		var t := i / 16.0
		var zz := lerpf(0.66, 1.36, t)
		var half := lerpf(0.17, 0.375, smoothstep(0.0, 0.42, t)) * (1.0 - 0.10 * smoothstep(0.75, 1.0, t))
		var row := PackedVector3Array()
		for c in 33:
			var a := TAU * c / 32.0
			var y := sin(a) * lerpf(0.165, 0.135, t)
			if sin(a) > 0.0:      # the hollow
				y = sin(a) * 0.135 * (1.0 - 0.85 * exp(-pow(cos(a) / 0.62, 2.0)) * smoothstep(0.05, 0.35, t) * (1.0 - 0.6 * smoothstep(0.8, 1.0, t)))
			row.append(Vector3(cos(a) * half, y - 0.10, zz))
		rows.append(row)
	k.sheet(skin, rows, true, 1.0)
	var o := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		o.append(v2(cos(a) * 0.29, 1.04 + sin(a) * 0.26))
	k.flat("wa.pool", o, -0.005)
	for q: Array in [[-0.285, 0.92, 0.074, 0.9], [-0.098, 1.06, 0.080, 1.0], [0.095, 1.02, 0.079, 1.0], [0.275, 0.80, 0.068, 0.85]]:
		var x: float = q[0]
		var l: float = q[1]
		var r: float = q[2]
		var pts := PackedVector3Array([Vector3(x * 0.96, -0.115, 1.24), Vector3(x, -0.105, 1.36), Vector3(x * 1.05, -0.07, 1.36 + 0.24 * l), Vector3(x * 1.07, 0.02, 1.36 + 0.42 * l), Vector3(x * 1.06, 0.13, 1.36 + 0.53 * l), Vector3(x * 1.04, 0.20, 1.36 + 0.55 * l)])
		var line := Cd.bend(pts, 0.05, 3)
		var rr: Array = []
		for i in line.size():
			var t := float(i) / (line.size() - 1)
			rr.append(r * (1.12 - 0.34 * t + 0.10 * exp(-pow((t - 0.42) / 0.09, 2.0)) + 0.07 * exp(-pow((t - 0.72) / 0.08, 2.0))))
		k.tube(skin, line, rr, 14)
		k.ball(skin, line[-1], rr[-1], 14)
	k.tube(skin, PackedVector3Array([Vector3(0.25, -0.11, 0.80), Vector3(0.38, -0.05, 0.96), Vector3(0.47, 0.04, 1.12), Vector3(0.49, 0.13, 1.26), Vector3(0.475, 0.19, 1.34)]), [0.12, 0.105, 0.088, 0.080, 0.060], 14)
	k.ball(skin, Vector3(0.475, 0.19, 1.34), 0.060, 14)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.15), Vector3(-0.099, -0.088, 1.45)))
	k.lathe("gilt", PackedVector2Array([v2(0.082, -0.02), v2(0.103, -0.012), v2(0.103, 0.012), v2(0.082, 0.02)]), 22)
	k.pop()
	k.ball("opal", Vector3(-0.099, 0.022, 1.45), 0.048, 16)
	k.pop()
	var f := Flow.new()
	for q: Array in [[-0.19, 0.050], [0.0, 0.060], [0.186, 0.050], [-0.38, 0.030]]:
		for i in 5:
			var u := (i * 0.618) - floorf(i * 0.618)
			f.arc(H * Vector3(float(q[0]) + 0.016 * (i - 2.0), -0.015 - 0.01 * u, 1.29 + 0.02 * u), H.basis.orthonormalized() * Vector3(0.05 * (i - 2.0), 0.05 * u, 0.04 + 0.34 * u), 0.41, 0.014 + 0.008 * u, 0.007 + 0.010 * u, 5, 20)
	f.build(z, "HandWater", {"rate": 1.2, "opacity": 0.62, "far": 90.0})
	Flow.foam(z, look_in(WATER, 27.0, 0.42).origin, 0.62)
	Flow.spray(z, look_in(WATER, 27.0, 0.46).origin, 0.5, {"amount": 26, "wide": 0.35, "size": 0.8, "far": 40.0})
	z.omni(look_in(WATER, 26.4, 1.4).origin, Garden.WARM, 1.6, 6.5, Garden.EVE)
	z.thing({"id": "bowl.hand", "p": look_in(WATER, 27.6, 1.8).origin, "kind": "look", "reach": 3.4})


# ------------------------------------------------------------------ the gate
## fitted stone, the jambs in two steps, a stepped cross over the lintel: the south's way of making a door. The eight colours lie on it in a row, unrolled
static func _portal(z: Node3D, k: Cd) -> void:
	const W := 3.5
	const H := 6.1
	const T := 1.6
	for side in 2:
		var fr := look_out(AXIS, 30.7) if side == 0 else look_in(AXIS, 30.7 - T)
		k.push(fr)
		var door := {"s": 0.0, "w": 2.8, "h": 3.3, "head": "trap", "n": 2, "orders": [[0.34, 0.16, "cu.gy"], [0.26, 0.15, "cu.sl"]], "rev": "cu.sl", "deep": T * 0.5, "sill": "cu.sl"}
		var eye := {"s": 0.0, "y": 4.18, "w": 1.24, "h": 1.24, "head": "chak", "orders": [[0.13, 0.12, "cu.sl"]], "rev": "cu.bk", "deep": T * 0.5}
		k.skin("poly", -W, W, -0.2, H, [Cd.hole(door), Cd.hole(eye)], 0.0)
		k.opening(door)
		k.opening(eye)
		for q in 8:
			var x := (float(q) - 3.5) * 0.46 + (0.72 if q > 3 else -0.72)
			k.lathe_z("gz." + str(HUE[q] if side == 0 else HUE[7 - q]), Vector3(x, 4.80, 0.0), 0.165, 0.05, 24)
			k.lathe_z("gilt", Vector3(x, 4.80, 0.035), 0.055, 0.035, 14)
		k.pop()
	k.push(look_out(AXIS, 30.7))
	for s: float in [-1.0, 1.0]:
		k.quad("poly", Vector3(s * W, -0.2, 0), Vector3(s * W, -0.2, -T), Vector3(s * W, H, -T), Vector3(s * W, H, 0), Vector3(s, 0, 0))
		k.sol_box(minf(s * W, s * 1.32), -0.3, -T, maxf(s * W, s * 1.32), H, 0.0)
	k.sol_box(-1.4, 3.3, -T, 1.4, H, 0.0)
	k.bx("cu.cm", -W - 0.08, H - 0.02, -T - 0.08, W + 0.08, H + 0.20, 0.08, 0.02)
	k.crest("poly", PackedVector2Array([v2(-W + 0.1, -T * 0.5), v2(W - 0.1, -T * 0.5)]), H + 0.20, 1.12, 0.78, {"kind": "step", "t": 0.5})
	k.pop()
	for s: float in [-1.0, 1.0]:      # a pot on either hand, as yellow as anything in there
		Garden.pot(z, look_out(AXIS, 30.7) * Vector3(s * 2.6, 0.0, 0.75), "spiral" if s < 0.0 else "claw", 0.95, "gz.go", "gz.nv", 1.7)
	var c := pol(AXIS, 33.2)
	z.omni(Vector3(c.x, 3.0, c.y), Garden.WARM, 1.3, 8.0, Garden.EVE)
	var g := pol(AXIS, 33.0)
	z.thing({"id": "bowl.gate", "p": Vector3(g.x, 1.6, g.y), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the strangers
## eleven who come from farther than anybody has mapped, each in its pot against the white wall with what the gardeners have tried on it
static func _strangers(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var i := 0
	for q: Array in [[164.0, "puya", 0.95], [184.0, "claw", 1.5], [205.0, "hand", 1.5], [226.0, "spiral", 1.5], [248.0, "sunthorn", 0.95], [270.0, "peyote", 1.5], [292.0, "seapen", 1.2], [336.0, "photon", 1.2], [358.0, "lure", 1.2], [20.0, "orchid", 1.5], [44.0, "aloe", 1.0]]:
		i += 1
		var a := deg_to_rad(q[0])
		var P := look_in(a, 28.72)
		var key: String = q[1]
		var h := 0.72
		k.push(P)
		match key:
			"puya":      # it wants more sun: three mirrors stand about it and throw it theirs
				for s: float in [-1.0, 0.0, 1.0]:
					k.put(_heliostat(k), Transform3D(Basis(Vector3.UP, atan2(-s * 0.95, 0.42)), Vector3(s * 0.95, 0.0, -0.42 if s != 0.0 else -0.62)))
			"claw":      # it is cold: a pan of coals on either hand
				for s: float in [-1.0, 1.0]:
					k.put(_brazier(k), Transform3D(Basis.IDENTITY, Vector3(s * 0.80, 0.0, 0.22)))
			"hand":      # somebody thought it was a king: a carpet, two cushions
				k.put(Parts.rug(k, "rg.andes", 1.5, 2.1, "rp.cr", "mu.cm"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0.012, 0.10)))
				for s: float in [-1.0, 1.0]:
					k.put(Parts.cushion(k, "vt.mg" if s < 0.0 else "vt.nv", 0.48, 0.48, 0.16), Transform3D(Basis(Vector3.UP, s * 0.4), Vector3(s * 0.72, 0.02, 0.30)))
			"spiral":      # it follows the sun and tires itself: so it is turned
				k.lathe("wd.cr", PackedVector2Array([v2(0.70, 0.05), v2(0.72, 0.07), v2(0.72, 0.12), v2(0.70, 0.14), v2(0.0, 0.14)]), 32)
				k.lathe("bron", PackedVector2Array([v2(0.86, 0.0), v2(0.86, 0.05), v2(0.60, 0.05), v2(0.60, 0.0)]), 32)
				for s in 8:
					k.tube("gilt", PackedVector3Array([Vector3(cos(s * PI / 4.0) * 0.70, 0.105, sin(s * PI / 4.0) * 0.70), Vector3(cos(s * PI / 4.0) * 0.92, 0.12, sin(s * PI / 4.0) * 0.92)]), 0.018, 7, true)
			"sunthorn":      # it is not to be rained on
				k.tube("gilt", PackedVector3Array([Vector3(0.52, 0.0, -0.45), Vector3(0.52, 2.36, -0.45), Vector3(0.44, 2.58, -0.38), Vector3(0.20, 2.68, -0.16), Vector3(0.0, 2.66, 0.0)]), 0.022, 8, true)
				k.put(Regalia.umbrella(k, 0.95, "sk.vi", "sk.go"), Transform3D(Basis.from_scale(Vector3(1.0, 0.62, 1.0)), Vector3(0, 2.66 + 0.46, 0)))
			"peyote":      # it is not to be breathed on
				k.lathe("glass", PackedVector2Array([v2(0.40, 0.70), v2(0.40, 1.02), v2(0.34, 1.22), v2(0.20, 1.34), v2(0.04, 1.38)]), 32)
				k.ball("gilt", Vector3(0, 1.42, 0), 0.05, 12)
				k.lathe("gilt", PackedVector2Array([v2(0.42, 0.69), v2(0.42, 0.73), v2(0.385, 0.73)]), 32)
			"seapen":      # it wants the sea: it has a tub, and salt is put in on the first of the month
				h = 0.0
			"photon":      # it cannot bear a draught
				k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.52)))
				for s: float in [-1.0, 0.0, 1.0]:
					k.push(Transform3D(Basis(Vector3.UP, -s * 0.55), Vector3(s * 0.62, 0, 0.12 * absf(s))))
					k.bx("wd.gr", -0.32, 0.10, -0.02, 0.32, 1.75, 0.02, 0.01)
					k.plate("da.gr", Cd.moved(Cd.outline("persian", 0.46, 1.3), v2(0, 0.28)), 0.024)
					for t: float in [-0.32, 0.32]:
						k.bx("gilt", t - 0.02, 0.0, -0.025, t + 0.02, 1.80, 0.025, 0.0)
					k.pop()
				k.pop()
			"lure":      # it has had a glove, and wants the other one
				for s in 14:
					var t := TAU * s / 14.0
					k.tube("gilt", PackedVector3Array([Vector3(cos(t) * 0.52, 0.0, sin(t) * 0.52), Vector3(cos(t) * 0.52, 1.45, sin(t) * 0.52), Vector3(cos(t) * 0.42, 1.76, sin(t) * 0.42), Vector3(cos(t) * 0.20, 1.98, sin(t) * 0.20), Vector3(0, 2.05, 0)]), 0.011, 6)
				for y: float in [0.03, 0.75, 1.45]:
					k.lathe("gilt", PackedVector2Array([v2(0.505, y - 0.018), v2(0.54, y - 0.018), v2(0.54, y + 0.018), v2(0.505, y + 0.018)]), 28)
				k.put(Parts.finial(k, 0.34, "gilt", false), Transform3D(Basis.IDENTITY, Vector3(0, 2.04, 0)))
				k.sol_cyl(Vector3.ZERO, 0.54, 2.0)
			"orchid":      # it used to live in a tree in the wind: it is swung, a hundred times in the morning and a hundred at dusk
				for s: float in [-1.0, 1.0]:
					k.tube("wd.pk", PackedVector3Array([Vector3(s * 0.85, 0.0, -0.36), Vector3(s * 0.72, 2.3, 0.0), Vector3(s * 0.85, 0.0, 0.36)]), 0.035, 8, true)
					k.tube("rope", PackedVector3Array([Vector3(s * 0.34, 2.28, 0.0), Vector3(s * 0.30, 0.74, 0.0)]), 0.012, 6)
				k.tube("wd.pk", PackedVector3Array([Vector3(-0.92, 2.28, 0.0), Vector3(0.92, 2.28, 0.0)]), 0.040, 8, true)
				k.bx("plank", -0.40, 0.68, -0.18, 0.40, 0.74, 0.18, 0.01)
			"aloe":      # it has caught a chill
				var row0: Array = []
				for t: Array in [[0.40, 0.10], [0.405, 0.30], [0.43, 0.48], [0.44, 0.66], [0.40, 0.74]]:
					var row := PackedVector3Array()
					for s in 41:
						var u := lerpf(0.35, TAU - 0.35, s / 40.0) + PI * 0.5
						row.append(Vector3(cos(u) * float(t[0]) * (1.0 + 0.03 * sin(u * 9.0)), float(t[1]), sin(u) * float(t[0]) * (1.0 + 0.03 * sin(u * 9.0))))
					row0.append(row)
				k.sheet("da.mg", row0, false, -1.0, true)
				k.lathe("sk.go", PackedVector2Array([v2(0.42, 0.36), v2(0.45, 0.38), v2(0.45, 0.45), v2(0.42, 0.47)]), 32)
		k.pop()
		var at := P * Vector3(0, 0.14 if key == "spiral" else 0.0, 0)
		if key == "seapen":
			z.prop("xanadu_bath_copper_tub", at, -a - PI * 0.5, 0.8)
			k.sol_box(at.x - 0.5, 0.0, at.z - 0.5, at.x + 0.5, 0.7, at.z + 0.5)
			for s: float in [-0.30, 0.0, 0.30]:
				g.put("seapen", P * Vector3(s, 0.42, 0.0), INF, q[2])
		elif key == "orchid":
			Garden.pot(z, at + Vector3(0, 0.74, 0), key, 0.36, "gz.go", "gz.nv", 1.0, false)
			k.sol_cyl(at, 0.45, 1.2)
		else:
			var flat := Garden.lies(key)
			Garden.pot(z, at, "" if flat or key == "lure" else key, h, "gz.go", "gz.nv", q[2])
			if flat:
				if not g.at.has(key):
					g.at[key] = []
				for t: float in ([0.0, 1.3, 2.6] if key != "spiral" else [0.0]):
					(g.at[key] as Array).append(P * Transform3D((Basis(Vector3.RIGHT, 0.75) * Basis(Vector3.UP, t)).scaled(Vector3.ONE * float(q[2]) * 1.25), Vector3(0, h * 1.02 + 0.10 + (0.14 if key == "spiral" else 0.0) + 0.05 * t, 0.02)))
			elif key == "lure":
				g.put("cobra", at + Vector3(0, h * 0.92, 0), INF, 0.7)
				for t: float in [0.0, 2.1, 4.2]:
					g.put("lure", at + Vector3(cos(t) * 0.16, 1.92, sin(t) * 0.16), t, 1.0)
			elif key == "claw":
				g.put(key, at + Vector3(0.08, h * 0.92, 0.06), INF, float(q[2]) * 0.8)
		z.thing({"id": "bowl.stranger.%d" % i, "p": P * Vector3(0, 1.0, 0.3), "kind": "look", "reach": 2.4})


## a round mirror on three legs, tilted to throw the sun at what stands before it
static func _heliostat(k: Cd) -> String:
	var nm := "heliostat"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		p.tube("gilt", PackedVector3Array([Vector3(cos(a) * 0.20, 0.0, sin(a) * 0.20), Vector3(0, 0.55, 0)]), 0.012, 6, true)
	p.tube("gilt", PackedVector3Array([Vector3(0, 0.52, 0), Vector3(0, 1.02, 0)]), 0.016, 8)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.32), Vector3(0, 1.24, 0)))
	p.lathe_z("gilt", Vector3(0, 0, -0.02), 0.26, 0.03, 32)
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
		p.tube("iron", PackedVector3Array([Vector3(cos(a) * 0.22, 0.0, sin(a) * 0.22), Vector3(cos(a) * 0.13, 0.20, sin(a) * 0.13), Vector3(cos(a) * 0.19, 0.42, sin(a) * 0.19)]), 0.012, 6, true)
	p.lathe("copr", PackedVector2Array([v2(0.0, 0.33), v2(0.12, 0.35), v2(0.21, 0.43), v2(0.24, 0.48), v2(0.26, 0.48), v2(0.255, 0.46)]), 24)
	p.lathe("g.ember", PackedVector2Array([v2(0.215, 0.455), v2(0.12, 0.475), v2(0.0, 0.485)]), 16)
	p.sol_cyl(Vector3.ZERO, 0.24, 0.5)
	return nm


# ------------------------------------------------------------------ small things
static func _things(z: Node3D, k: Cd) -> void:
	# on every ring a seat let into the bed, of glazed stone in the ring's colour: the physicians send the homesick to sit in their own country
	for j in range(1, 8):
		var a := deg_to_rad(BENCH[j])
		var b := _brink(j) + (1.08 if j < 7 else 1.32)
		var r: float = R[j]
		k.push(rad(a))
		k.flat("cu.wh", Cd.rect2(b, -1.15, r + 0.02, 1.15), -float(j) + 0.055)
		for s: float in [-1.0, 1.0]:
			k.bx("cal", b, -float(j) - 0.02, s * 1.22 - 0.07, r, -float(j) + 0.14, s * 1.22 + 0.07, 0.01, "b")
		k.pop()
		var P := look_in(a, r - 0.36, -float(j) + 0.055)
		k.put(Garden.bench(k, 1.7, "gz." + str(HUE[j])), P)
		k.put(Parts.cushion(k, "vt." + str(HUE[j]), 0.46, 0.46, 0.12), P * Transform3D(Basis(Vector3.UP, 0.2), Vector3(-0.42, 0.45, 0.0)))
		z.thing({"id": "bowl.bench.%d" % j, "p": P * Vector3(0, 0.8, 0.2), "kind": "sit", "reach": 2.0})
	# by the stair, on every ring, a glass with a red thread in it, longer the lower one comes
	for j in 8:
		var y := -float(j)
		var r := float(R[j]) - (1.86 if j < 7 else 1.1) if j > 0 else 26.9
		var p := pol(AXIS, r) + pol(AXIS + PI * 0.5, 2.24 if j > 0 else 2.6)
		k.push(Transform3D(Basis(Vector3.UP, -AXIS + PI * 0.5), Vector3(p.x, y, p.y)))
		k.bx("cu.sl", -0.13, 0.0, -0.07, 0.13, 0.62, 0.07, 0.02, "b")
		k.bx("brass", -0.10, 0.62, -0.02, 0.10, 1.62, 0.02, 0.008)
		k.lathe_z("gz." + str(HUE[j]), Vector3(0, 1.56, 0.02), 0.045, 0.012, 16)
		var h := 0.16 + 0.085 * j
		k.tube("glass", PackedVector3Array([Vector3(0, 0.68, 0.045), Vector3(0, 1.48, 0.045)]), 0.022, 10, true)
		k.tube("gz.cr", PackedVector3Array([Vector3(0, 0.69, 0.045), Vector3(0, 0.72 + h, 0.045)]), 0.012, 8, true)
		k.ball("gz.cr", Vector3(0, 0.70, 0.045), 0.030, 12)
		for q in 9:
			k.bx("blk", 0.035, 0.735 + 0.085 * q, 0.019, 0.075 if q % 2 == 0 else 0.055, 0.742 + 0.085 * q, 0.024, 0.0, "n")
		k.sol_box(-0.14, 0.0, -0.08, 0.14, 1.6, 0.08)
		k.pop()
		if j % 2 == 0:
			z.thing({"id": "bowl.gauge", "p": Vector3(p.x, y + 1.2, p.y), "kind": "look", "reach": 2.0})
	# glass bells over what has not made up its mind, on the green ring
	for q in 7:
		var a := deg_to_rad(92.0 + 3.1 * q)
		var r := 14.55 + 0.25 * (q % 2)
		var nm := "cloche"
		if not k.has_part(nm):
			var c := k.piece(nm)
			c.lathe("glass", PackedVector2Array([v2(0.23, 0.0), v2(0.235, 0.16), v2(0.20, 0.29), v2(0.10, 0.36), v2(0.02, 0.375)]), 24)
			c.ball("glass", Vector3(0, 0.41, 0), 0.035, 10)
		k.put(nm, rad(a, r, -3.94))
		var t := pol(a, r)
		z.grow().put(["cobra", "snail", "fan.g"][q % 3], Vector3(t.x, -3.94, t.y), INF, 0.32)
	var mid := pol(deg_to_rad(101.0), 13.6)
	z.thing({"id": "bowl.cloches", "p": Vector3(mid.x, -3.4, mid.y), "kind": "look", "reach": 2.4})
	# the weather book, under a copper parasol just inside the gate; the gardeners' tools
	var B := look_out(AXIS + 0.135, 27.0)
	k.push(B)
	k.tube("brass", PackedVector3Array([Vector3(0, 0, -0.45), Vector3(0, 2.75, -0.45)]), 0.025, 10)
	var up := PackedVector2Array()
	for t: Array in [[1.02, 2.36], [0.72, 2.52], [0.36, 2.66], [0.10, 2.76], [0.0, 2.80]]:
		up.append(v2(t[0], t[1]))
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.45)))
	k.lathe("copr", up, 32)
	up.reverse()
	var dn := PackedVector2Array()
	for t in up:
		dn.append(t - v2(0, 0.012))
	k.lathe("copr", dn, 32)
	for t in 16:
		var a := TAU * t / 16.0
		k.tube("copr", PackedVector3Array([Vector3(cos(a) * 1.01, 2.36, sin(a) * 1.01), Vector3(cos(a) * 1.02, 2.27, sin(a) * 1.02)]), 0.010, 5, true)
		k.ball("brass", Vector3(cos(a) * 1.02, 2.25, sin(a) * 1.02), 0.024, 8)
	k.put(Parts.finial(k, 0.42, "gilt", false), Transform3D(Basis.IDENTITY, Vector3(0, 2.78, 0)))
	k.pop()
	k.pop()
	z.prop("xanadu_book_lectern", B.origin, -AXIS - 0.135 + PI * 0.5)
	z.thing({"id": "bowl.book", "p": B * Vector3(0, 1.2, 0.1), "kind": "read", "reach": 2.2})
	var rack := look_in(deg_to_rad(100.0), 29.2)
	z.prop("xanadu_common_tool_rack", rack.origin, -deg_to_rad(100.0) - PI * 0.5)
	z.thing({"id": "bowl.tools", "p": rack * Vector3(0, 1.0, 0.3), "kind": "look", "reach": 2.2})
	z.thing({"id": "bowl.steps", "p": Vector3(cos(deg_to_rad(122.0)) * 25.0, -0.4, sin(deg_to_rad(122.0)) * 25.0), "kind": "look", "reach": 2.6})
