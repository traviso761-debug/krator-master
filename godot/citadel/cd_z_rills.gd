extends RefCounted
## THE GARDEN OF THE RILLS (2026-12-24). *And there were gardens bright with sinuous rills, where blossomed many an incense-bearing tree.*
## One image: a table a hundred paces long, tilted by a hand, so that water let in at its upper edge finds its own way over it; and in each of its quarters it
## has been shown another way to go. As a snake goes. Down stairs, as the mountain people weave it. Into the ground, by a path that winds. And round eight almond
## lawns with a dark round basin in each, which lie under the windows of those who are kept waiting (nobody is told what they are like; one sits up there for three
## hours, and by the second one knows). Clipped box holds the flowers, cypress stands at the ways, the walls are one old red; each quarter has the flowers of
## one hour: fire along the snake, night round the basins, a dyed cloth on the stairs, and down the winding path from white to blood. In the middle a ring of
## wistaria that goes from white to night and back again, and in it a tree of bronze with gilt leaves, whose fruit is lit: *incense-bearing*, as the Song has it.
## Its walks are river pebbles set on edge: scales along the water, roses across it, stars round the tree. In the four corners outside the ring stands quinoa.
## One light: the day. Zone axes: x east, z south, y 0 the ground at the middle; it falls a hand in four metres to the north.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Life := preload("res://citadel/cd_life.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const WARM := Color(1.0, 0.78, 0.50)
const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const WALL := "pt.#8c4231"              # the old red of all its walls
const NOOK := "pt.#30518c"              # and the blue inside them
const GLAZE := "gz.#143e46"               # what lines the rills: one glaze, dark, so that the water has depth
const POT := "gz.#c08a1e"               # its pots: one yellow
const TILT := 0.0255
const X0 := -47.0
const X1 := 45.4
const Z1 := 27.0                     # the south wall's face
const POOL := 5.0
const LEVEL := 10.5                  # the middle is level, as far as this
const EAR := Vector2(-27.4, 13.2)
const EAR_R := 9.9
const EAR_Y := 0.3366
const HIGH := 4.9                    # the palace's floor, from here
const R0 := -10.0                    # the ramp's foot


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the ground's height
static func ground(x: float, z: float) -> float:
	if v2(x, z).distance_to(EAR) < EAR_R + 0.12:
		return EAR_Y
	return TILT * z * smoothstep(LEVEL, LEVEL + 3.0, v2(x, z).length())


## in this frame the garden's table is level
static func tilt() -> Transform3D:
	return Transform3D(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, TILT, 1), Vector3.ZERO)


## and in this one the short slope between the level middle and the table (s: 1 the south's, -1 the north's)
static func steep(s: float) -> Transform3D:
	var g := TILT * (LEVEL + 3.0) / 3.0
	return Transform3D(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, g, 1), Vector3(0, -s * LEVEL * g, 0))


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	z.set_meta("start", [Vector3(1.6, 0.0, 19.0), 0.0])
	z.set_meta("plants_far", 2.6)
	_ground(z, k)
	_middle(z, k)
	_golden(z, k)
	_ring(z, k)
	_ways(z, k)
	_snake(z, k)
	_eyes(z, k)
	_stairs(z, k)
	_ear(z, k)
	_avenue(z, k)
	_lampwall(z, k)
	_ramp(z, k)
	_loggia(z, k)
	_west(z, k)
	Life.carp(z, Vector3(0.0, -0.10, 0.0), 19, {"ring": Vector2(2.35, 4.70)})
	Life.flutter(z, 260)


static func _ground(z: Node3D, k: Cd) -> void:
	var out := LEVEL + 3.0
	k.push(tilt())
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(X0 - 2.0, -31.0, X1 + 0.6, 27.6), [Cd.ring(64, out), Cd.ring(48, EAR_R + 0.2, EAR)]):
		k.flat("soil", q, -0.17)
	k.pop()
	var rs := [POOL + 0.2, LEVEL, LEVEL + 0.75, LEVEL + 1.5, LEVEL + 2.25, out]
	for i in rs.size() - 1:
		for j in 64:
			var c: Array = []
			for q: Array in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]:
				var a := TAU * int(q[1]) / 64.0
				var p := v2(cos(a), sin(a)) * float(rs[int(q[0])])
				c.append(Vector3(p.x, ground(p.x, p.y) - 0.17, p.y))
			k.quad("soil", c[0], c[1], c[2], c[3], Vector3.UP)
	k.flat("soil", Cd.ring(48, EAR_R + 0.2, EAR), EAR_Y - 0.17)
	Garden.floor_(z, -49.0, -31.0, 46.0, 27.0, 1.0, func(x: float, w: float) -> float: return -100.0 if w < -28.9 and x > -24.5 and x < -16.6 else ground(x, w))      # (not in the bay of the wall)


## a kerb of glazed tile a hand high along a walk (in the current frame)
static func _kerb(k: Cd, x0: float, z0: float, x1: float, z1: float, key: String) -> void:
	k.bx(key, minf(x0, x1), -0.2, minf(z0, z1), maxf(x0, x1), 0.13, maxf(z0, z1), 0.02, "b")


## clipped box along a line, on the garden's slope: what holds the flowers in their places
static func _run(z: Node3D, k: Cd, line: PackedVector2Array, w := 0.38, h := 0.42, solid := true) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	if not g.at.has("sprig"):
		g.at["sprig"] = []
	var into: Array = g.at["sprig"]
	var a := w * 0.5 - 0.04
	k.push(tilt())
	k.sweep("leafdark", line, PackedVector2Array([v2(a, -0.10), v2(a, h - 0.10), v2(a - 0.05, h - 0.05), v2(0.05 - a, h - 0.05), v2(-a, h - 0.10), v2(-a, -0.10)]), 0.0, {"caps": true})
	k.pop()
	var rows := maxi(1, roundi(h / 0.14))
	var over := maxi(1, roundi(w / 0.13))
	var from := 0
	var run := 0.0
	for j in line.size() - 1:
		var p := line[j]
		var e := line[j + 1] - p
		var l := e.length()
		if l < 1e-4:
			continue
		var d := e / l
		var side := v2(-d.y, d.x)
		var n := l / 0.15
		for i in int(n) + (1 if rng.randf() < n - floorf(n) else 0):
			for q in rows * 2 + over:
				var t := 0.0 if q >= rows * 2 else (1.0 if q < rows else -1.0)
				var c := p + e * rng.randf() + side * w * (t * 0.5 if t != 0.0 else rng.randf_range(-0.5, 0.5))
				var y := h if t == 0.0 else (q % rows + rng.randf()) / rows * h
				var up := (Vector3(side.x * t, 1.0 if t == 0.0 else 0.2, side.y * t) + Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.1, 0.5), rng.randf_range(-0.5, 0.5))).normalized()
				into.append(Transform3D((Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, rng.randf() * TAU)).scaled(Vector3.ONE * rng.randf_range(0.5, 0.78)), Vector3(c.x, ground(c.x, c.y) + y - 0.02, c.y)))
		run += l
		if solid and (run > 2.4 or j == line.size() - 2):
			var pts := PackedVector3Array()
			var f := (line[j + 1] - line[from]).normalized()
			for c: Vector2 in [line[from], line[j + 1]]:
				for t: float in [-0.5, 0.5]:
					var b := c + v2(-f.y, f.x) * w * t
					pts.append(Vector3(b.x, ground(b.x, b.y) - 0.1, b.y))
					pts.append(Vector3(b.x, ground(b.x, b.y) + h, b.y))
			k.sol_hull(pts)
			from = j + 1
			run = 0.0


## the same from a to b, but where one goes through, or water does: gaps: [[where (its x or z, whichever runs), half as wide]...]
static func _box(z: Node3D, k: Cd, a: Vector2, b: Vector2, gaps := []) -> void:
	var L := a.distance_to(b)
	var d := (b - a) / L
	var list: Array = []
	for q: Array in gaps:
		list.append([(float(q[0]) - a.x) * signf(d.x) if absf(d.x) > 0.5 else (float(q[0]) - a.y) * signf(d.y), q[1]])
	list.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
	list.append([L + 9.0, 9.0])
	var s := 0.0
	for q: Array in list:
		var e := minf(L, float(q[0]) - float(q[1]))
		if e - s > 0.4:
			_run(z, k, PackedVector2Array([a + d * s, a + d * e]))
		s = float(q[0]) + float(q[1])


static func _cypress(z: Node3D, x: float, w: float, s := 0.5) -> void:
	z.grow().put("cypress", Vector3(x, ground(x, w) - 0.05, w), INF, s)


## what stands at a spot: q: [.., [what stands up], [what lies]]; a third of everything is green, so that no soil is seen and no two colours meet along a line
static func _pick(rng: RandomNumberGenerator, q: Array, green := 0.34, stand := 0.30) -> Array:
	var t := rng.randf()
	if t < green:
		return ["sprig", rng.randf_range(0.6, 0.95)]
	var up := t < green + stand
	var L: Array = q[1] if up else q[2]
	return [L[rng.randi() % L.size()], 0.92 if up else 0.74]


## sown along the water: far(x, z) -> how far a spot is from it (under 0: nothing grows there); rows: [as far as, [what stands], [what lies]]..., the last for
## all that is farther. loose: how roughly the colours run into each other
static func _sow(z: Node3D, r: Rect2, gap: float, far: Callable, rows: Array, loose := 0.30, green := 0.34, stand := 0.30) -> void:
	var rng: RandomNumberGenerator = z.grow().rng
	var ns := FastNoiseLite.new()
	ns.seed = 5
	ns.frequency = 0.23
	Garden.field(z, r, gap, func(x: float, w: float) -> Variant:
		var d: float = far.call(x, w)
		if d < 0.0:
			return ""
		d += ns.get_noise_2d(x, w) * loose + rng.randfn(0.0, loose * 0.33)
		var q: Array = rows[-1]
		for row: Array in rows:
			if d < float(row[0]):
				q = row
				break
		return _pick(rng, q, green, stand), ground)


# ------------------------------------------------------------------ the pool, the ring's floor
static func _middle(z: Node3D, k: Cd) -> void:
	var cuts: Array = [Cd.ring(48, POOL + 0.3)]
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			cuts.append(Cd.rect2(minf(s * 4.0, s * 11.5), t * 2.1 - 0.29, maxf(s * 4.0, s * 11.5), t * 2.1 + 0.29))
		cuts.append(Cd.rect2(-0.67, minf(s * 4.0, s * 11.5), 0.67, maxf(s * 4.0, s * 11.5)))
	for q: PackedVector2Array in Rooms.cut(Cd.ring(72, 10.7), cuts + [Cd.ring(72, 10.45)]) + Rooms.cut(Cd.ring(72, 7.75), cuts):
		k.flat("cu.cm", q, 0.0)
	for q: PackedVector2Array in Rooms.cut(Cd.ring(72, 10.45), cuts + [Cd.ring(72, 7.75)]):
		k.flat("pb.star", q, 0.0)
	k.lathe("trav", PackedVector2Array([v2(10.86, -0.2), v2(10.86, 0.10), v2(10.70, 0.12), v2(10.70, -0.02)]), 72)
	var gaps := [[-23.8, 3.6], [23.8, 3.6], [90.0, 7.6], [156.2, 3.6], [203.8, 3.6], [270.0, 7.6]]
	var rim := PackedVector2Array([v2(5.42, -0.18), v2(5.42, 0.30), v2(5.50, 0.34), v2(5.50, 0.43), v2(5.46, 0.45), v2(5.04, 0.45), v2(5.0, 0.43), v2(5.0, -0.25)])
	for j in 6:
		var a := deg_to_rad(float(gaps[j][0]) + float(gaps[j][1]))
		var b := deg_to_rad((float(gaps[j + 1][0]) if j < 5 else float(gaps[0][0]) + 360.0) - float(gaps[(j + 1) % 6][1]))
		k.lathe("haft.s", rim.slice(0, 2), maxi(6, int((b - a) * 11.0)), a, b)
		k.lathe("trav", rim.slice(1), maxi(6, int((b - a) * 11.0)), a, b)
		for e: float in [a, b]:
			k.push(Transform3D(Basis(Vector3.UP, -e), Vector3.ZERO))
			k.bx("trav", 4.94, -0.2, -0.10, 5.56, 0.52, 0.10, 0.025, "b")
			k.pop()
	k.sol_cyl(Vector3(0, -0.2, 0), 5.45, 0.65)
	k.flat("wa.still", Cd.ring(48, POOL + 0.06), -0.10)
	var g: RefCounted = z.grow()
	for q: Array in [[0.55, 3.9, 0.85], [0.80, 3.1, 0.6], [2.30, 3.8, 0.95], [2.62, 3.0, 0.55], [3.75, 3.7, 0.8], [5.35, 3.9, 0.9], [5.70, 3.0, 0.6]]:
		var p := Vector3(cos(float(q[0])) * float(q[1]), -0.075, sin(float(q[0])) * float(q[1]))      # (two fingers over the water: carp go under it)
		g.put("victoria", p, INF, q[2])
		g.put("lotus", p + Vector3(0.5, 0.0, 0.3) * float(q[2]), INF, 0.8)
	# brass let into the floor, a line to every step of the ring
	for j in 64:
		var a := TAU * (j + 0.5) / 64.0
		var d := v2(cos(a), sin(a))
		if absf(d.x) * 5.8 < 0.8 or absf(absf(d.y * 5.8) - 2.1) < 0.4 or absf(absf(d.y * 7.6) - 2.1) < 0.4 or absf(absf(d.y * 6.7) - 2.1) < 0.4:
			continue
		k.push(Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO))
		k.flat("brass", Cd.rect2(5.75, -0.011, 7.55, 0.011), 0.004)
		k.pop()
	z.thing({"id": "rills.tree", "p": Vector3(0, 1.4, 5.6), "kind": "use", "reach": 3.4})
	z.thing({"id": "rills.tree2", "p": Vector3(0, 1.4, -5.6), "kind": "use", "reach": 3.4, "act": "rills.tree"})


# ------------------------------------------------------------------ the golden tree
static func _golden(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	k.lathe("basp", PackedVector2Array([v2(2.0, -0.3), v2(2.0, 0.04), v2(1.94, 0.09), v2(1.58, 0.09)]), 32)
	k.lathe("trav", PackedVector2Array([v2(1.58, 0.09), v2(1.58, 0.27), v2(1.50, 0.31), v2(0.0, 0.36)]), 32)
	k.lathe("bron", PackedVector2Array([v2(1.60, 0.24), v2(1.64, 0.27), v2(1.60, 0.31), v2(1.54, 0.32)]), 32)
	var f := Flow.new()
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var d := Vector3(cos(a), 0, sin(a))
		k.tube("bron", PackedVector3Array([d * 1.40 + Vector3(0, 0.22, 0), d * 1.66 + Vector3(0, 0.25, 0), d * 1.80 + Vector3(0, 0.21, 0)]), [0.05, 0.045, 0.055], 8, true)
		f.arc(d * 1.80 + Vector3(0, 0.21, 0), d * 1.5 + Vector3(0, 0.5, 0), -0.10, 0.017, 0.05)
	f.build(z, "Roots", {"rate": 1.3, "far": 40.0})
	var leaf := k.piece("gleaf")
	for s: float in [-1.0, 1.0]:
		var pts := PackedVector3Array()
		for q: Vector2 in [v2(0, 0), v2(0.060, 0.022), v2(0.080, 0.070), v2(0.056, 0.125), v2(0.0, 0.195)]:
			pts.append(Vector3(s * q.x, q.x * 0.40, q.y))
		var n := Vector3(-s * 0.37, 0.93, 0)
		leaf.face("gilt", pts, n)
		leaf.face("gilt.2", pts, -n)
	var fruit := Garden.censer(k, 0.34)
	for j in 8:
		var a := TAU * j / 8.0
		var pts := PackedVector3Array()
		var rad: Array = []
		for q: Array in [[0.0, 1.36, 0.33, 0.05], [0.10, 0.92, 0.40, 0.085], [0.24, 0.52, 0.62, 0.115]]:
			pts.append(Vector3(cos(a + float(q[0])) * float(q[1]), q[2], sin(a + float(q[0])) * float(q[1])))
			rad.append(q[3])
		for q in 9:
			var t := q / 8.0
			var b := a + 0.45 + t * 2.7
			var r := lerpf(0.30, 0.17, t)
			pts.append(Vector3(cos(b) * r, lerpf(0.95, 2.75, t), sin(b) * r))
			rad.append(lerpf(0.12, 0.10, t))
		var b0 := a + 3.15
		var up := 2.7 if j % 2 == 0 else 1.55
		var reach := 1.75 if j % 2 == 0 else 2.65
		var bough := func(t: float) -> Vector3:
			var b := b0 + 0.35 * t
			var r := 0.17 + reach * pow(t, 1.15)
			return Vector3(cos(b) * r, 2.75 + up * t - 0.45 * t * t * t, sin(b) * r)
		for q in 8:
			var t := (q + 1) / 8.0
			pts.append(bough.call(t))
			rad.append(lerpf(0.095, 0.022, t))
		k.tube("bron", pts, rad, 9, true)
		for q: float in [0.34, 0.5, 0.64, 0.78, 0.90, 1.0]:      # its twigs
			var p: Vector3 = bough.call(q)
			var o := (bough.call(minf(q, 0.97) + 0.03) as Vector3) - (bough.call(minf(q, 0.97)) as Vector3)
			for s: float in [-1.0, 1.0]:
				var side := o.normalized().cross(Vector3.UP).normalized() * s
				var L := rng.randf_range(0.55, 0.95)
				var e := p + (o.normalized() * 0.55 + side * 0.85 + Vector3.UP * rng.randf_range(0.05, 0.55)).normalized() * L
				var m := p.lerp(e, 0.5) + Vector3(0, 0.07, 0)
				k.tube("bron", PackedVector3Array([p, m, e]), [0.022, 0.015, 0.007], 5)
				for i in 11:
					var t := rng.randf_range(0.2, 1.05)
					var c := p.lerp(m, minf(1.0, t * 2.0)) if t < 0.5 else m.lerp(e, t * 2.0 - 1.0)
					var way := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.7, 0.4), rng.randf_range(-1, 1)).normalized()
					k.put("gleaf", Transform3D(Basis.looking_at(-way, Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).scaled(Vector3.ONE * rng.randf_range(0.8, 1.35)), c))
				if q in [0.5, 0.78, 1.0] and s > 0.0:
					k.put(fruit, Transform3D(Basis(Vector3.UP, rng.randf() * TAU), e))
		var bp: Vector3 = bough.call(0.58)      # eight birds, that sing when the water is turned up
		k.put(Sets.bird(k, "gilt.2", "bron"), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * 2.0), bp + Vector3(0, 0.05, 0)))
	k.sol_cyl(Vector3.ZERO, 0.6, 4.0)
	z.omni(Vector3(0.0, 3.2, 0.0), WARM, 2.2, 11.0, EVE)


# ------------------------------------------------------------------ the ring
static func _ring(z: Node3D, k: Cd) -> void:
	# from the south, where it is all white, round either side to the north, where it is as dark as it will go
	var hang := [["rac.bl", "rac.vi", "rac.wh"], ["rac.wh", "rac.vi", "rac.bl"], ["rac.bl", "rac.vi", "rac.vi"], ["rac.vi", "rac.vi", "rac.bl"]]
	var over := [["boon.wh"], ["boon.wh"], ["boon.vi"], ["boon.vi"]]
	for q in 4:
		var line := PackedVector2Array()
		for j in 21:
			var a := deg_to_rad(90.0 * q + 14.5 + 61.0 * j / 20.0)
			line.append(v2(cos(a), sin(a)) * 9.1)
		Garden.tunnel(z, line, 0.0, 2.3, 3.2, hang[q], {"gap": 1.95, "over": over[q], "dens": 24.0, "per": 40.0})
	for q in 4:      # one comes to it through one arch
		var d := v2(cos(PI * 0.5 * q), sin(PI * 0.5 * q))
		Garden.tunnel(z, PackedVector2Array([d * 9.8, d * 11.2]), 0.0, 5.2, 4.5, ["rac.wh"], {"head": "persian", "gap": 2.0, "over": ["boon.wh"], "dens": 30.0, "per": 22.0})
	for j in 8:
		var a := deg_to_rad(45.0 * j + 22.5)
		z.omni(Vector3(cos(a) * 9.1, 2.0, sin(a) * 9.1), WARM, 0.8, 5.5, EVE)
		k.put(Parts.gourd_lamp(k, 1.5, 0.75), Transform3D(Basis.IDENTITY, Vector3(cos(a) * 9.1, 3.1, sin(a) * 9.1)))
	z.thing({"id": "rills.fish", "p": Vector3(1.6, ground(1.6, 17.0) + 0.05, 17.0), "kind": "look", "reach": 2.6})
	z.thing({"id": "rills.ring", "p": Vector3(6.6, 1.6, 6.6), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ ways and water
static func _ways(z: Node3D, k: Cd) -> void:
	var f := Flow.new()
	# down the middle: the axis, three frames either side
	for s: float in [-1.0, 1.0]:
		var ends: Array = [[13.5, 23.2 if s > 0.0 else 21.2, tilt()], [LEVEL, 13.5, steep(s)], [4.95, LEVEL, Transform3D.IDENTITY]]
		for q: Array in ends:
			var a: float = q[1]
			var b: float = q[0]
			k.push(q[2])
			var line := PackedVector2Array([v2(0, s * a), v2(0, s * b)] if s > 0.0 else [v2(0, s * b), v2(0, s * a)])
			var chute: bool = b == LEVEL
			Garden.channel(k, line, 1.0, 0.0, {"kb": 0.16, "deep": 0.26, "water": 0.10 if not chute else 0.07, "h": 0.22, "run": "wa.chute" if chute else "wa.rill", "key": "trav", "lining": GLAZE})
			if b >= LEVEL:
				for t: float in [-1.0, 1.0]:
					for e: Array in [[0.68, 0.80, "cu.cm"], [0.80, 2.40, "pb.scale"], [2.40, 2.5, "cu.cm"]]:      # one walks on a fish's back, the water in the middle of it
						k.flat(e[2], Cd.rect2(minf(t * float(e[0]), t * float(e[1])), minf(s * a, s * b), maxf(t * float(e[0]), t * float(e[1])), maxf(s * a, s * b)), -0.002)
					_kerb(k, t * 2.5, s * a, t * 2.62, s * b, "trav")
			k.pop()
		for j in 7:
			var zz := s * (6.4 + 2.35 * j)
			if absf(zz) > 10.0 and absf(zz) < 13.9:
				continue
			var y := ground(0, zz) - 0.10
			f.tulip(Vector3(0, y + 0.04, zz), 0.66, y, 8, 0.56)
			k.lathe_at("bron", v2(0, zz), PackedVector2Array([v2(0.07, y - 0.05), v2(0.05, y + 0.03), v2(0.02, y + 0.05)]), 10)
	f.build(z, "Jets", {"rate": 1.4, "far": 55.0, "opacity": 0.55})
	# across: from the envoys to the palace's stair, water on both hands: on the south's side it comes in, on the north's it goes out again
	for q: Array in [[10.6, 34.1], [-39.9, -10.6]]:
		for e: Array in [[-1.80, -1.60, "cu.cm"], [-1.60, 1.60, "pb.rose"], [1.60, 1.80, "cu.cm"]]:
			k.flat(e[2], Cd.rect2(q[0], e[0], q[1], e[1]), -0.002)
	var o := {"kb": 0.12, "deep": 0.22, "water": 0.09, "h": 0.2, "key": "trav", "lining": GLAZE}
	Garden.channel(k, PackedVector2Array([v2(4.72, -2.1), v2(39.5, -2.1)]), 0.32, 0.0, o)
	Garden.channel(k, PackedVector2Array([v2(-4.72, -2.1), v2(-39.6, -2.1)]), 0.32, 0.0, o)
	Garden.channel(k, PackedVector2Array([v2(33.6, 2.1), v2(4.72, 2.1)]), 0.32, 0.0, o)
	Garden.channel(k, PackedVector2Array([v2(-39.6, 2.1), v2(-4.72, 2.1)]), 0.32, 0.0, o)
	k.push(tilt())
	# the upper edge, where it is let in; the lower, where it is gathered
	Garden.channel(k, PackedVector2Array([v2(4.1, 23.35), v2(41.2, 23.35)]), 0.36, 0.0, o)
	Garden.channel(k, PackedVector2Array([v2(-4.1, 23.35), v2(EAR.x - 0.2, 23.35)]), 0.36, 0.0, o)
	Garden.channel(k, PackedVector2Array([v2(39.6, -23.15), v2(0.9, -23.15)]), 0.36, 0.0, o)
	Garden.channel(k, PackedVector2Array([v2(-44.6, -23.15), v2(-0.9, -23.15)]), 0.36, 0.0, o)
	for q: Array in [[4.1, 23.63, 44.8, 26.3], [-46.9, 23.63, -4.1, 26.3], [-46.9, -25.1, 44.8, -23.43], [43.1, -23.4, 44.8, -2.3], [43.1, 2.6, 44.8, 23.6]]:
		k.flat("surk", Cd.rect2(q[0], q[1], q[2], q[3]), -0.004)
	for q: Array in [[43.0, -22.9, 43.12, -2.4], [43.0, 2.6, 43.12, 23.0], [4.2, 26.3, 44.8, 26.42], [-46.9, 26.3, -4.2, 26.42], [-46.9, -25.22, 34.0, -25.1], [38.0, -25.22, 44.8, -25.1], [44.8, -25.0, 44.92, -2.0], [44.8, 2.6, 44.92, 26.3]]:
		_kerb(k, q[0], q[1], q[2], q[3], "trav")
	k.flat("cu.cm", Cd.rect2(-6.4, 21.0, -0.68, 23.05), 0.002)
	k.flat("cu.cm", Cd.rect2(0.68, 21.0, 6.4, 23.05), 0.002)
	for s: float in [-1.0, 1.0]:
		k.bx("trav", s * 5.5 - 0.8, -0.05, 23.02, s * 5.5 + 0.8, 0.025, 23.68, 0.02, "b")
	# at the bottom of it all a bowl with a sieve of bronze: from here it goes under the wall to the Dome's pool
	k.lathe_at("trav", v2(0, -22.4), PackedVector2Array([v2(1.62, -0.2), v2(1.62, 0.02), v2(1.56, 0.05), v2(1.30, 0.05), v2(1.28, -0.3)]), 40)
	k.pop()
	var yb := ground(0, -22.4)
	k.lathe_at("wa.swirl", v2(0, -22.4), PackedVector2Array([v2(1.29, yb - 0.10), v2(0.8, yb - 0.13), v2(0.34, yb - 0.24), v2(0.20, yb - 0.5)]), 32)
	k.sol_cyl(Vector3(0, yb - 0.3, -22.4), 1.5, 0.36)
	for j in 9:
		var x := -0.36 + 0.09 * j
		k.bx("bron", x - 0.012, yb - 0.20, -22.4 - 0.36, x + 0.012, yb - 0.17, -22.4 + 0.36)
	z.thing({"id": "rills.sieve", "p": Vector3(0, yb + 0.3, -21.2), "kind": "look", "reach": 2.4})


# ------------------------------------------------------------------ as a snake goes
static func _snake(z: Node3D, k: Cd) -> void:
	var rill := Garden.snake([v2(41.2, 23.35), v2(41.4, 21.6), v2(39.2, 19.8), v2(35.0, 20.0), v2(30.6, 21.4), v2(26.0, 19.8), v2(21.4, 21.3), v2(16.8, 20.4), v2(13.7, 18.0), v2(14.6, 15.2), v2(18.4, 14.5), v2(22.6, 15.6), v2(27.0, 14.0),
		v2(31.4, 15.5), v2(36.0, 14.4), v2(39.7, 12.2), v2(39.6, 9.4), v2(35.6, 7.8), v2(31.2, 9.1), v2(26.8, 7.6), v2(22.4, 9.0), v2(18.0, 7.8), v2(14.2, 6.2), v2(12.6, 4.2), v2(12.6, 2.42)], 0.32)
	var one := Garden.snake([v2(43.1, 17.0), v2(39.6, 16.9), v2(35.4, 17.2), v2(31.0, 18.5), v2(26.6, 16.9), v2(22.0, 18.5), v2(17.6, 17.5), v2(13.8, 16.7), v2(10.9, 16.5)], 0.6)
	var two := Garden.snake([v2(10.9, 10.4), v2(14.4, 10.7), v2(18.2, 11.2), v2(22.4, 12.3), v2(26.9, 10.8), v2(31.4, 12.3), v2(35.6, 11.1), v2(39.8, 10.7), v2(43.1, 10.3)], 0.6)
	k.push(tilt())
	Garden.channel(k, rill, 0.36, 0.0, {"kb": 0.11, "deep": 0.22, "water": 0.09, "h": 0.2, "key": "trav", "lining": GLAZE})
	k.pop()
	_box(z, k, v2(11.25, 2.72), v2(42.72, 2.72), [[12.6, 0.42]])
	_box(z, k, v2(11.25, 22.86), v2(42.72, 22.86), [[41.2, 0.42]])
	_box(z, k, v2(11.25, 2.72), v2(11.25, 22.86), [[10.4, 0.62], [16.5, 0.62]])
	_box(z, k, v2(42.72, 2.72), v2(42.72, 22.86), [[10.3, 0.62], [17.0, 0.62]])
	for x: float in [17.55, 25.45, 33.35, 41.3]:
		_cypress(z, x, 3.35)
	var a := Garden.Near.new(Rect2(10.4, 1.6, 34, 23), 0.2)
	a.add(rill, 6.0)
	var b := Garden.Near.new(Rect2(10.4, 1.6, 34, 23), 0.2)
	for p: PackedVector2Array in [one, two]:
		b.add(p, 2.0)
		_stones(k, p, tilt(), 0.0)
	_sow(z, Rect2(11.55, 3.0, 30.9, 19.6), 0.215, func(x: float, w: float) -> float: return -1.0 if b.at(x, w) < 0.52 else a.at(x, w) - 0.34, [
		[1.00, ["penst", "penst", "blood"], ["cup.cr", "boon.cr"]], [1.70, ["firelily", "penst"], ["cup.or", "boon.sf"]], [2.40, ["poppy", "poppy", "stipa.go"], ["cup.go", "boon.go"]],
		[99.0, ["osmanthus", "berry", "tea", "daisy"], ["sprig", "sprig", "cup.wh"]]], 0.55)
	z.thing({"id": "rills.snake", "p": Vector3(13.7, 0.6, 16.7), "kind": "look", "reach": 3.0})


## round stones to step on along a line; where the line crosses water they are long, and bridge it
static func _stones(k: Cd, line: PackedVector2Array, fr: Transform3D, y: float, key := "cu.cm") -> void:
	var L := Garden.long(line)
	var n := roundi(L / 0.78)
	k.push(fr)
	for j in n + 1:
		var q := Garden.along(line, L * j / n)
		var p: Vector2 = q[0]
		var d: Vector2 = q[1]
		k.push(Transform3D(Basis(Vector3.UP, atan2(d.x, d.y) + 0.3 * sin(j * 2.4)), Vector3(p.x, y, p.y)))
		k.taper(key, Cd.ring(9, 0.42), -0.12, Cd.ring(9, 0.38), 0.022 + 0.004 * (j % 3), {"bot": false})
		k.pop()
	k.pop()


# ------------------------------------------------------------------ eight almonds
const LOOK := [15.6, 23.5, 31.4, 39.3]      # where they lie in rows
const NODE := -2.4
const EYE := 9.9                            # an almond's length
const OPEN := 3.05                          # and half its width


static func _lid(t: float) -> float:
	return OPEN * pow(maxf(0.0, sin(PI * t)), 1.3)


static func _eyes(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var a := Garden.Near.new(Rect2(10.4, -24, 34, 23), 0.2)
	var o := {"kb": 0.10, "deep": 0.20, "water": 0.08, "h": 0.2, "key": "trav", "lining": GLAZE}
	k.push(tilt())
	for c: float in LOOK:
		for e in 2:
			for s: float in [-1.0, 1.0]:
				var l := PackedVector2Array()
				for j in 41:
					var t := j / 40.0
					var w := _lid(t)
					if w >= 0.36:
						l.append(v2(c + s * w, NODE - EYE * (e + t)))
				Garden.channel(k, l, 0.28, 0.0, o)
				a.add(l, 5.0)
		for j in 3:      # where the waters meet
			var z0 := NODE - EYE * j + (0.70 if j > 0 else 0.0)
			var z1 := NODE - EYE * j - (0.70 if j < 2 else 0.55)
			Garden.channel(k, PackedVector2Array([v2(c, z0), v2(c, z1)]), 0.40, -0.004, o)
			a.add(PackedVector2Array([v2(c, z0), v2(c, z1)]), 5.0)
		for e in 2:      # a mown lawn, as far as the water
			var p := PackedVector2Array()
			for s: float in [1.0, -1.0]:
				for j in 25:
					var t := (0.10 + 0.80 * j / 24.0) if s > 0.0 else (0.90 - 0.80 * j / 24.0)
					p.append(v2(c + s * maxf(0.05, _lid(t) - 0.23), NODE - EYE * (e + t)))
			for q: PackedVector2Array in Rooms.cut(p, [Cd.ring(28, 0.92, v2(c, NODE - EYE * (e + 0.5)))]):
				k.flat("lawn", q, -0.02)
	k.pop()
	# in each a dark round basin with clipped box about it, one flower open on it, and a ring of blue, each ring darker than the last. The eighth is dry
	for q in 8:
		var c := v2(LOOK[q / 2], NODE - EYE * (q % 2 + 0.5))
		var y := ground(c.x, c.y)
		k.lathe_at("basp", c, PackedVector2Array([v2(0.96, y - 0.2), v2(0.96, y + 0.05), v2(0.92, y + 0.09), v2(0.78, y + 0.09), v2(0.76, y - 0.2)]), 32)
		var ring := Cd.ring(33, 1.20, c)
		ring.append(ring[0])
		_run(z, k, ring, 0.26, 0.26, false)
		k.sol_cyl(Vector3(c.x, y, c.y), 1.2, 0.26)
		if q == 7:
			k.flat("grav.r", Cd.ring(28, 0.78, c), y - 0.03)
			k.put(Garden.boulder(k, 2, "cu.#6b665d"), Transform3D(Basis(Vector3.UP, 0.7), Vector3(c.x + 0.05, y - 0.06, c.y)))
			continue
		k.flat("wa.black", Cd.ring(28, 0.78, c), y - 0.02)
		g.put("lotus", Vector3(c.x + 0.20, y - 0.01, c.y - 0.26), INF, 0.55)
		g.put("pad", Vector3(c.x + 0.22, y - 0.012, c.y - 0.24), INF, 0.9)
	var blue := [["cup.tq", "cup.wh"], ["cup.tq", "cup.tq", "cup.bl"], ["cup.tq", "cup.bl"], ["cup.bl"], ["cup.bl", "cup.bl", "cup.vi"], ["cup.bl", "cup.vi"], ["cup.vi"], ["cup.wh"]]
	var ways := [19.55, 27.45, 35.35]
	var beside := [[0.95, ["eve", "eve", "silver"], ["cup.wh", "boon.wh"]], [2.0, ["lupin", "aster"], ["cup.vi", "boon.vi"]], [99.0, ["berry", "tea", "lupin"], ["sprig", "cup.bl"]]]
	var ns := FastNoiseLite.new()
	ns.seed = 11
	ns.frequency = 0.23
	Garden.field(z, Rect2(11.55, -22.6, 30.9, 19.7), 0.215, func(x: float, w: float) -> Variant:
		var d := a.at(x, w)
		if d < 0.32:
			return ""
		var row := clampi(roundi((x - float(LOOK[0])) / 7.9), 0, 3)
		var c: float = LOOK[row]
		var t := (NODE - w) / EYE
		if t > 0.0 and t < 2.0 and absf(x - c) < _lid(fposmod(t, 1.0)):
			var e := int(t)
			var r := v2(x - c, w - (NODE - EYE * (e + 0.5))).length()
			if r < 1.36 or r > 2.06 + 0.10 * ns.get_noise_2d(x * 3.0, w * 3.0):
				return ""
			var i: Array = blue[row * 2 + e]
			return _pick(rng, [0, ["lupin"] if row * 2 + e < 7 else ["eve"], i], 0.22, 0.24)
		for q: float in ways:
			if absf(x - q) < 0.56:
				return ""
		var u := d - 0.32 + 0.45 * ns.get_noise_2d(x, w) + rng.randfn(0.0, 0.15)
		return _pick(rng, beside[0 if u < 0.95 else (1 if u < 2.0 else 2)]), ground)
	for q: float in ways:
		_stones(k, PackedVector2Array([v2(q, -1.9), v2(q, -23.6)]), tilt(), 0.0)
	var in_ := []
	for q: float in ways:
		in_.append([q, 0.62])
	for q: float in LOOK:
		in_.append([q, 0.44])
	_box(z, k, v2(11.25, -2.66), v2(42.72, -2.66), in_)
	_box(z, k, v2(11.25, -22.84), v2(42.72, -22.84), in_)
	_box(z, k, v2(11.25, -2.66), v2(11.25, -22.84))
	_box(z, k, v2(42.72, -2.66), v2(42.72, -22.84))
	for x: float in [17.55, 25.45, 33.35, 41.3]:
		_cypress(z, x, -3.3)
	z.thing({"id": "rills.eyes", "p": Vector3(19.55, 0.6, -7.3), "kind": "look", "reach": 3.4})


# ------------------------------------------------------------------ down stairs
const COLS := [-16.9, -28.1, -39.3]
const HX := 5.6
const HZ := 5.05


## one side of a column of stepped islands, from the north walk's water to the gathering channel; s: which side
static func _flight(c: float, s: float) -> PackedVector2Array:
	var tr := HX / 4.5
	var ri := HZ / 4.5
	var l := PackedVector2Array([v2(c + s * tr * 0.5, NODE)])
	for d in 2:
		var x := tr * 0.5
		var w := NODE - 2.0 * HZ * d
		for j in 4:
			w -= ri
			l.append(v2(c + s * x, w))
			x += tr
			l.append(v2(c + s * x, w))
		w -= ri      # (half above the corner, half below)
		l.append(v2(c + s * x, w))
		for j in 4:
			x -= tr
			l.append(v2(c + s * x, w))
			w -= ri
			l.append(v2(c + s * x, w))
	return l


static func _stairs(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var o := {"kb": 0.10, "deep": 0.20, "water": 0.08, "h": 0.2, "key": "trav", "lining": GLAZE}
	var lines: Array = []
	var tr := HX / 4.5
	for i in 3:
		var c: float = COLS[i]
		lines.append(_flight(c, 1.0))
		var left := _flight(c, -1.0)
		if i == 2:
			lines.append(left)
		else:      # (its corners are the next column's)
			var part := PackedVector2Array()
			for p in left:
				if absf(p.x - (c - HX)) < 0.01:
					if part.size() > 0 and absf(part[-1].x - (c - HX)) > 0.01 and absf(part[-1].x - (c - HX + 0.25)) > 0.01:
						part.append(v2(c - HX + 0.25, p.y))
						lines.append(part)
						part = PackedVector2Array([v2(c - HX + 0.25, p.y - HZ / 4.5)])
					continue
				part.append(p)
			lines.append(part)
		for q in 3:
			lines.append(PackedVector2Array([v2(c + tr * 0.5 - 0.25, NODE - 2.0 * HZ * q), v2(c - tr * 0.5 + 0.25, NODE - 2.0 * HZ * q)]))
	k.push(tilt())
	for l: PackedVector2Array in lines:
		Garden.channel(k, l, 0.28, 0.0, o)
	k.pop()
	# (as they weave it: cochineal, indigo and a little ochre on the steps; between them undyed wool on green)
	var one := [[0.32, []], [0.58, ["mondo"], ["sprig"]], [1.18, ["penst", "blood"], ["cup.cr", "cup.mg"]], [1.72, ["lupin"], ["cup.vi", "cup.bl"]], [2.16, ["poppy"], ["cup.go", "cup.or"]], [9.0, ["blood", "tea"], ["sprig", "cup.mg"]]]
	var two := [[0.32, []], [0.58, ["mondo"], ["sprig"]], [1.30, ["berry", "tea"], ["sprig", "boon.gr"]], [1.80, ["eve", "eve"], ["cup.wh", "boon.wh"]], [9.0, ["berry", "osmanthus", "tea"], ["sprig", "sprig", "boon.wh"]]]
	var way := NODE - HZ
	var a := Garden.Near.new(Rect2(-46, -24, 36, 23), 0.15)
	for l: PackedVector2Array in lines:
		a.add(l, 5.0, 0, true)
	var paths: Array = [PackedVector2Array([v2(-11.0, way), v2(-15.4, way)])]
	for i in 3:      # past every island on its north side
		var c: float = COLS[i]
		paths.append(Garden.snake([v2(c + 1.6, way), v2(c + 1.2, way - 1.3), v2(c, way - 1.75), v2(c - 1.2, way - 1.3), v2(c - 1.6, way)], 0.4))
		paths.append(PackedVector2Array([v2(c - 1.6, way), v2(c - (9.6 if i < 2 else 6.0), way)]))
	var b := Garden.Near.new(Rect2(-46, -24, 36, 23), 0.2)
	for l: PackedVector2Array in paths:
		b.add(l, 2.0)
		_stones(k, l, tilt(), 0.0)
	Garden.field(z, Rect2(-44.7, -22.6, 33.2, 19.7), 0.215, func(x: float, w: float) -> Variant:
		if b.at(x, w) < 0.52:
			return ""
		var d := a.at(x, w)
		var row := clampi(roundi((float(COLS[0]) - x) / 11.2), 0, 2)
		var c: float = COLS[row]
		var t := fposmod((NODE - w) / (2.0 * HZ), 1.0) - 0.5
		var at := v2(x - c, t * 2.0 * HZ)
		var mine := absf(at.x) / HX + absf(at.y) / HZ < 1.0
		if d < 0.32 or mine and maxf(absf(at.x), absf(at.y)) < 1.25:
			return ""
		d += rng.randfn(0.0, 0.05)
		for q: Array in (one if mine else two):
			if d < float(q[0]) and q.size() > 2:
				return _pick(rng, q, 0.24, 0.26)
		return "sprig", ground)
	var in_ := []
	for c: float in COLS:
		in_.append([c, 1.02])
	_box(z, k, v2(-11.25, -2.66), v2(-44.9, -2.66), in_)
	_box(z, k, v2(-11.25, -22.84), v2(-44.9, -22.84), in_)
	_box(z, k, v2(-11.25, -2.66), v2(-11.25, -22.84), [[way, 0.62]])
	_box(z, k, v2(-44.9, -2.66), v2(-44.9, -22.84), [[way, 0.62]])
	for x: float in [-12.6, -22.5, -33.7]:
		_cypress(z, x, -3.35)
	# in the heart of every island a stepped stone: in the upper row to walk round, in the lower with a tree
	for i in 3:
		for e in 2:
			var c := v2(COLS[i], NODE - HZ * (2.0 * e + 1.0))
			var y := ground(c.x, c.y)
			for q: Array in [[1.20, 0.55, 0.0, 0.10], [0.92, 0.42, 0.10, 0.22], [0.64, 0.30, 0.22, 0.34]]:
				k.prism("poly" if float(q[2]) < 0.05 else "trav", Cd.cruci(q[0], q[0], 3, float(q[1]) * 0.33, c), y + float(q[2]) - 0.05, y + float(q[3]), {"bot": false})
			k.sol_cyl(Vector3(c.x, y, c.y), 0.95, 0.36)
			if e == 0:
				Garden.pot(z, Vector3(c.x, y + 0.34, c.y), ["puya", "aloe", "puya"][i], 0.95, POT, "bron", 0.8)
			else:
				g.put("arbutus", Vector3(c.x, y + 0.3, c.y), INF, 0.46)
	z.thing({"id": "rills.stairs", "p": Vector3(-22.5, 0.6, way), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ into an ear
const TURN := 2.6                    # from one coil to the next
const COILS := 2.45


static func _coil(from: float, to: float, r0: float) -> PackedVector2Array:
	var l := PackedVector2Array()
	var n := maxi(8, int(absf(to - from) * 44.0))
	for j in n + 1:
		var t := lerpf(from, to, float(j) / n)
		l.append(EAR + v2(cos(t * TAU), sin(t * TAU)) * (r0 - TURN * t))
	return l


static func _ear(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var way := _coil(0.0, COILS, 8.75)
	var rill := _coil(-0.80, COILS + 0.02, 7.45)
	# its wall to sit on: a ring, level, while the garden goes down past it
	var top := EAR_Y + 0.38
	var gate := 0.115
	var prof := PackedVector2Array([v2(EAR_R + 0.42, -0.4), v2(EAR_R + 0.42, top - 0.08), v2(EAR_R + 0.48, top - 0.05), v2(EAR_R + 0.48, top), v2(EAR_R - 0.02, top), v2(EAR_R - 0.02, top - 0.05), v2(EAR_R + 0.04, top - 0.08), v2(EAR_R + 0.04, EAR_Y - 0.2)])
	k.push(Transform3D(Basis.IDENTITY, Vector3(EAR.x, 0, EAR.y)))
	k.lathe("trav", prof.slice(0, 2), 84, gate, TAU - gate)
	k.lathe("trav", prof.slice(1, 7), 84, gate, TAU - gate)
	k.lathe("trav", prof.slice(6), 84, gate, TAU - gate)
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, -s * gate), Vector3.ZERO))
		k.bx("trav", EAR_R - 0.10, -0.4, -0.22, EAR_R + 0.56, top + 0.16, 0.22, 0.03, "b")
		k.pop()
	for j in 26:
		var a := gate + (TAU - 2.0 * gate) * (j + 0.5) / 26.0
		var w := (EAR_R + 0.23) * TAU / 26.0
		k.cols.append({"k": "box", "xf": k.xf * Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * (EAR_R + 0.23), top - 0.4, sin(a) * (EAR_R + 0.23))), "size": Vector3(0.46, 0.8, w)})
	k.pop()
	# the way in, and the water beside it
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, EAR_Y, 0)))
	Garden.walk(k, way, 0.98, 0.0, "surk", {"edge": "trav", "eb": 0.07})
	Garden.channel(k, rill, 0.30, 0.01, {"kb": 0.09, "deep": 0.20, "water": 0.08, "h": 0.2, "key": "trav", "lining": GLAZE})
	k.flat("trav", Cd.ring(40, 1.95, EAR), 0.006)
	k.lathe_at("basp", EAR, PackedVector2Array([v2(0.74, -0.1), v2(0.74, 0.40), v2(0.70, 0.46), v2(0.56, 0.46), v2(0.50, 0.40), v2(0.50, 0.30)]), 36)
	k.lathe_at("wa.swirl", EAR, PackedVector2Array([v2(0.51, 0.36), v2(0.30, 0.32), v2(0.14, 0.18), v2(0.08, -0.1)]), 28)
	k.pop()
	k.sol_cyl(Vector3(EAR.x, EAR_Y, EAR.y), 0.76, 0.5)
	# a seat like the inner edge of a shell, round one half of it
	var arc := PackedVector2Array()
	for j in 19:
		var a := TAU * (COILS + 0.12) + PI * 1.15 * j / 18.0
		arc.append(EAR + v2(cos(a), sin(a)) * 1.72)
	k.sweep("trav", arc, PackedVector2Array([v2(0.24, 0.0), v2(0.24, 0.40), v2(0.20, 0.45), v2(-0.20, 0.45), v2(-0.24, 0.40), v2(-0.24, 0.0)]), EAR_Y, {"caps": true})
	k.push(tilt())
	Garden.channel(k, PackedVector2Array([v2(EAR.x + 0.02, 23.0), v2(EAR.x + 0.02, 23.33)]), 0.30, 0.012, {"kb": 0.09, "deep": 0.2, "water": 0.08, "h": 0.2, "key": "trav", "lining": GLAZE})
	k.flat("surk", Cd.rect2(-17.2, EAR.y - 0.85, -2.5, EAR.y + 0.85), 0.0)
	_kerb(k, -16.6, EAR.y - 0.97, -2.62, EAR.y - 0.85, "trav")
	_kerb(k, -16.6, EAR.y + 0.85, -2.62, EAR.y + 0.97, "trav")
	k.pop()
	var a := Garden.Near.new(Rect2(-39, 2, 24, 23), 0.15)
	a.add(rill, 3.0)
	var b := Garden.Near.new(Rect2(-39, 2, 24, 23), 0.15)
	b.add(way, 3.0)
	# from white at the rim to blood at the bottom
	var deep := [[0, ["eve", "eve"], ["cup.wh", "boon.wh"]], [0, ["eve", "aster"], ["cup.wh", "cup.pk"]], [0, ["aster", "bulb"], ["cup.pk"]], [0, ["penst"], ["cup.pk", "cup.mg"]],
		[0, ["penst"], ["cup.mg", "boon.cr"]], [0, ["penst", "blood"], ["cup.cr", "boon.cr"]], [0, ["blood"], ["cup.cr"]], [0, ["blood", "mondo"], ["blood"]]]
	Garden.field(z, Rect2(EAR.x - 10, EAR.y - 10, 20, 20), 0.20, func(x: float, w: float) -> Variant:
		var r := v2(x, w).distance_to(EAR)
		if r > EAR_R - 0.16 or r < 2.15 or a.at(x, w) < 0.27 or b.at(x, w) < 0.60:
			return ""
		var u := (EAR_R - r) / (EAR_R - 2.0) * deep.size() + rng.randfn(0.0, 0.45)
		return _pick(rng, deep[clampi(int(u), 0, deep.size() - 1)], 0.24, 0.24), EAR_Y - 0.02)
	# and beyond its wall green, with thin rings of white that go out from it
	var ns := FastNoiseLite.new()
	ns.seed = 7
	ns.frequency = 0.2
	Garden.field(z, Rect2(-39.4, 3.0, 27.9, 19.6), 0.215, func(x: float, w: float) -> Variant:
		var r := v2(x, w).distance_to(EAR) - EAR_R - 0.55
		if r < 0.0 or x > EAR.x and absf(w - EAR.y) < 1.02 or absf(x - EAR.x) < 0.3 and w > 22.6:
			return ""
		for q: float in [0.9, 2.5, 4.5, 6.9]:
			if absf(r - q) < 0.17:
				return _pick(rng, [0, ["eve"], ["cup.wh", "boon.wh"]], 0.10, 0.14)
		return _pick(rng, [0, ["tea", "berry", "osmanthus"] if ns.get_noise_2d(x, w) > -0.1 else ["aster", "tea"], ["sprig"]], 0.55, 0.16), ground)
	_box(z, k, v2(-11.25, 2.72), v2(-39.4, 2.72))
	_box(z, k, v2(-11.25, 22.86), v2(-39.4, 22.86), [[EAR.x, 0.40]])
	_box(z, k, v2(-11.25, 2.72), v2(-11.25, 22.86), [[EAR.y, 1.05]])
	_box(z, k, v2(-39.4, 2.72), v2(-39.4, 22.86))
	for x: float in [-12.6, -22.5, -33.7]:
		_cypress(z, x, 3.4)
	for q: Array in [[-37.4, 20.9, "cherry", 0.50], [-37.2, 4.9, "cherry", 0.5], [-13.5, 20.6, "cherry", 0.52], [-13.7, 5.4, "cherry", 0.48]]:
		g.put(q[2], Vector3(q[0], ground(q[0], q[1]), q[1]), INF, q[3])
	z.thing({"id": "rills.ear", "p": Vector3(EAR.x, EAR_Y + 0.7, EAR.y), "kind": "use", "reach": 2.0})


# ------------------------------------------------------------------ the eight that bear incense
static func _avenue(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	# (in pairs across the water, as such things are planted)
	var kinds := [["wisteria", 0.60], ["wisteria", 0.60], ["cherry", 0.52], ["cherry", 0.52], ["haze", 0.46], ["haze", 0.46], ["wisteria", 0.62], ["wisteria", 0.62]]
	var beds := [[0, ["berry", "osmanthus", "tea"], ["sprig"]], [0, ["eve", "eve"], ["cup.wh", "boon.wh"]], [0, ["lupin", "aster"], ["cup.vi", "cup.bl"]]]
	for q in 8:
		var s := -1.0 if q % 2 == 0 else 1.0
		var t := -1.0 if q < 4 else 1.0
		var p := v2(s * 6.7, t * (13.4 if q % 4 < 2 else 18.9))
		var y := ground(p.x, p.y)
		g.put(kinds[q][0], Vector3(p.x, y, p.y), INF, kinds[q][1])
		Garden.collar(z, Vector3(p.x, y, p.y), 2.75, 1.25, 4, q * 0.4)
		k.lathe_at("trav", p, PackedVector2Array([v2(1.05, y - 0.2), v2(1.05, y + 0.34), v2(1.10, y + 0.36), v2(1.10, y + 0.42), v2(0.72, y + 0.42), v2(0.70, y + 0.1)]), 32)
		k.sol_cyl(Vector3(p.x, y, p.y), 1.08, 0.42)
	for q in 4:
		var s := -1.0 if q % 2 == 0 else 1.0
		var t := -1.0 if q < 2 else 1.0
		var ns := FastNoiseLite.new()
		ns.seed = 3
		ns.frequency = 0.17
		Garden.field(z, Rect2(3.2 if s > 0.0 else -10.9, 10.6 if t > 0.0 else -22.5, 7.7, 11.9), 0.215, func(x: float, w: float) -> Variant:
			if v2(x, w).length() < 11.0 or absf(w) > 20.8 and absf(x) < 6.5 and w > 0.0 or s < 0.0 and t > 0.0 and absf(w - EAR.y) < 1.02:
				return ""
			if v2(x - s * 6.7, w - t * 13.4).length() < 1.2 or v2(x - s * 6.7, w - t * 18.9).length() < 1.2:
				return ""
			var u := ns.get_noise_2d(absf(x) * 1.3, w) + rng.randf_range(-0.07, 0.07)
			return _pick(rng, beds[1 if u < -0.14 else (0 if u < 0.12 else 2)]), ground)
		var from := 11.2 * t
		var gaps: Array = [[EAR.y, 1.05]] if s < 0.0 and t > 0.0 else []
		_box(z, k, v2(s * 2.95, from), v2(s * 2.95, 20.7 if t > 0.0 else -22.5), gaps)
		if t < 0.0:
			_box(z, k, v2(s * 2.95, -22.6), v2(s * 10.9, -22.6))
		z.omni(Vector3(s * 6.7, 2.4 + ground(0, t * 16.0), t * 16.1), WARM, 1.1, 8.0, EVE)
	# the four corners the ring leaves over: quinoa, a colour to a corner, and always one that the wistaria beside it has not got
	var corn := [["quin.sf", "firelily", "saffron"], ["quin.go", "saffron", "osmanthus"], ["quin.vi", "lupin", "aster"], ["quin.cr", "poppy", "firelily"]]
	for q in 4:
		var s := -1.0 if q % 2 == 0 else 1.0
		var t := -1.0 if q < 2 else 1.0
		var c: Array = corn[q]
		Garden.field(z, Rect2(2.9 if s > 0.0 else -11.45, 2.55 if t > 0.0 else -10.6, 8.55, 8.05), 0.23, func(x: float, w: float) -> Variant:
			var r := v2(x, w).length()
			if r < 11.05 or absf(w) < 2.9 or absf(x) < 3.1:
				return ""
			var u := rng.randf()
			if u < 0.22:
				return ["sprig", rng.randf_range(0.7, 1.0)]
			if u < 0.70 and minf(r - 11.05, 11.45 - absf(x)) > 0.45:
				return [c[0], rng.randf_range(0.72, 1.0)]
			return [c[1 + rng.randi() % 2], rng.randf_range(0.8, 1.0)], ground)
	z.thing({"id": "rills.censers", "p": Vector3(6.7, 1.6, 13.4), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the wall to the forest, and lamps behind water
static func _lampwall(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var a := v2(X1 + 0.6, Z1)
	var b := v2(X0 - 2.0, Z1)
	var s := func(x: float) -> float: return a.x - x
	var y0 := 0.66
	var ops: Array = [{"s": s.call(28.0), "w": 3.0, "h": 3.4, "head": "persian", "n": 14, "orders": [[0.05, -0.05, "trav"], [0.34, 0.10, "haft.s"], [0.10, 0.05, "trav"]], "rev": "haft", "deep": 6.0, "sill": ""},
		{"s": s.call(0.0), "w": 7.4, "h": 3.5, "head": "flat", "orders": [[0.05, -0.05, "trav"], [0.36, 0.10, "haft.s"], [0.10, 0.05, "trav"]], "rev": "trav", "deep": 0.95, "sill": "", "shut": true}]
	var nooks := [-40.0, -31.0, -20.0, -10.5, 11.5, 19.0, 38.6]
	for x: float in nooks:
		ops.append({"s": s.call(x), "w": 2.3, "h": 2.7, "head": "persian", "n": 12, "orders": [[0.22, -0.04, "trav"], [0.03, 0.03, "brass"]], "rev": NOOK, "deep": 1.05, "fill": NOOK, "fill_d": 1.05, "pic": false, "sill": "", "shut": true})
	k.wall2(a, b, v2(0, 0), y0, HIGH - 0.1, ops, [[y0, 1.36, "poly", 0.07], [1.36, HIGH - 0.72, WALL], [HIGH - 0.72, HIGH - 0.66, "trav", 0.05], [HIGH - 0.66, HIGH - 0.1, "haft.s"]], {"t": 1.1})
	k.bx("trav", b.x, HIGH - 0.1, Z1 - 0.16, a.x, HIGH + 0.05, Z1 + 0.5, 0.03, "b")
	for x: float in nooks:      # a bench in each, a lamp over it
		k.put(Garden.bench(k, 1.8, "trav"), Transform3D(Basis(Vector3.UP, PI), Vector3(x, y0, Z1 + 0.62)))
		k.put(Parts.gourd_lamp(k, 1.2, 0.42), Transform3D(Basis.IDENTITY, Vector3(x, y0 + 2.4, Z1 + 0.5)))
		z.thing({"id": "rills.bench", "p": Vector3(x, y0 + 0.5, Z1 + 0.5), "kind": "sit", "reach": 1.9})
	for x: float in [-31.0, -10.5, 11.5, 38.6]:
		z.omni(Vector3(x, y0 + 1.9, Z1 + 0.2), WARM, 1.0, 5.5, EVE)
	# the lamps behind the water: two rows of small places, a flame in each, and a sheet of water let down in front of them
	var inner: Array = []
	for r in 2:
		for j in 14:
			inner.append({"s": 0.5 + 0.4923 * j + 0.05, "y": 0.14 + 0.46 * r, "w": 0.32, "h": 0.36, "head": "persian", "n": 6, "orders": [[0.03, -0.015, "brass"]], "rev": POT, "deep": 0.26, "fill": POT, "fill_d": 0.26, "pic": false, "sill": POT})
	k.wall2(v2(3.75, Z1 + 0.95), v2(-3.75, Z1 + 0.95), v2(0, 0), y0, 4.4, inner, [[y0, 1.72, "gz.nv"], [1.72, 4.4, "haft"]], {"solid": false})
	var L := k.on_wall(v2(3.75, Z1 + 0.95), v2(-3.75, Z1 + 0.95), v2(0, 0), y0)
	for r in 2:
		for j in 14:
			var x := 0.5 + 0.4923 * j + 0.05
			k.ball("g.flame", Vector3(x, 0.14 + 0.46 * r + 0.14, -0.12), 0.030, 8, 1.7)
			k.lathe_at("brass", v2(x, -0.12), PackedVector2Array([v2(0.0, 0.14 + 0.46 * r + 0.005), v2(0.05, 0.14 + 0.46 * r + 0.02), v2(0.06, 0.14 + 0.46 * r + 0.07), v2(0.0, 0.14 + 0.46 * r + 0.08)]), 10)
	for q: Array in [["rills", 2.72, 0.42], ["incense", 2.14, 0.42]]:
		var one: float = Cd.song_long(q[0], q[2])
		var rest := (L - 0.24 - one) * 0.5
		k.skin("gz.#1a3a9e", 0.12, L - 0.12, float(q[1]) - 0.05, float(q[1]) + float(q[2]) + 0.05, [], 0.012)
		k.song("ink.b", "", 0.12, q[1], q[2], 0.018, rest)
		k.song("ink.b", q[0], 0.12 + rest, q[1], q[2], 0.018)
		k.song("ink.b", "", 0.12 + rest + one, q[1], q[2], 0.018, rest)
	k.pop()
	var lip := 1.80
	k.bx("trav", -3.72, lip - 0.14, Z1 - 0.12, 3.72, lip + 0.02, Z1 + 0.94, 0.02, "")
	Flow.ribbon(k, "wa.run", PackedVector2Array([v2(0, Z1 + 0.9), v2(0, Z1 - 0.10)]), 7.2, lip + 0.028)
	var f := Flow.new()
	var edge := PackedVector3Array()
	for j in 41:
		edge.append(Vector3(lerpf(-3.6, 3.6, j / 40.0), lip + 0.03, Z1 - 0.12))
	f.sheet(edge, Vector3(0, 0, -0.42), 0.46, {"seg": 8, "dense": 0.42, "air": 0.16, "grain": 1.3})
	f.build(z, "LampFall", {"rate": 1.0, "far": 70.0})
	k.bx("trav", -4.1, 0.2, 23.62, 4.1, 0.62, 23.92, 0.025, "b")
	for t: float in [-1.0, 1.0]:
		k.bx("trav", minf(t * 3.8, t * 4.1), 0.2, 23.92, maxf(t * 3.8, t * 4.1), 0.66, Z1 - 0.05, 0.025, "b")
	k.flat("wa.pool", Cd.rect2(-3.82, 23.9, 3.82, Z1 + 0.96), 0.46)
	k.sol_box(-4.1, -0.2, 23.62, 4.1, 0.95, Z1 + 1.0)
	Flow.foam(z, Vector3(0, 0.47, Z1 - 0.42), 0.5)
	z.area(Vector3(0, 1.3, Z1 + 0.35), Vector3(0, -0.25, -1), 6.8, 1.0, Color(1.0, 0.70, 0.34), 1.1, 8.0, EVE)
	z.thing({"id": "rills.lamps", "p": Vector3(0, 1.4, 23.4), "kind": "look", "reach": 3.4})
	# what climbs the wall between the nooks, and what hangs over it from above
	var fr := Cd.wall_frame(a, b, v2(0, 0), y0)
	var kinds := ["rac.wh", "boon.wh", "rac.vi", "boon.wh", "rac.wh", "rac.wh", "boon.wh", "rac.vi", "rac.wh"]
	var at := [-44.6, -35.5, -25.6, -15.2, -6.6, 6.6, 15.2, 23.6, 33.4]
	for j in at.size():
		var x: float = s.call(at[j])
		g.climb(fr, PackedVector2Array([v2(x, 0.05), v2(x + 0.2, 1.5), v2(x - 0.3, 3.0), v2(x + 0.1, 4.1)]), 0.95, kinds[j], {"share": 0.5 if not str(kinds[j]).begins_with("rac") else 0.10, "deep": 0.22})
		if str(kinds[j]).begins_with("rac"):
			for q in 46:
				var u := g.rng.randf_range(-1.5, 1.5) as float
				g.put(kinds[j], Vector3(float(at[j]) + u, y0 + 4.2 - 0.7 * absf(u) - 1.6 * (g.rng.randf() as float), Z1 - 0.22), INF, 0.9)
	k.flat("soil", Cd.rect2(b.x, Z1 + 0.5, a.x, 32.6), HIGH - 0.12)
	for j in 230:
		var x := g.rng.randf_range(-46.5, 45.0) as float
		if absf(x) < 4.2 or absf(x - 28.0) < 1.9:
			continue
		g.put(["rac.wh", "curtain", "rac.vi", "curtain2"][int((x + 50.0) / 7.0) % 4], Vector3(x, HIGH + 0.06, Z1 - 0.20 + 0.10 * (g.rng.randf() as float)), INF, g.rng.randf_range(0.7, 1.2))
	for q: Array in [[-42.0, "cypress", 0.8], [-34.0, "arbutus", 0.6], [-25.5, "cypress", 0.8], [-15.0, "arbutus", 0.6], [-6.6, "cypress", 0.8], [6.6, "cypress", 0.8], [15.0, "arbutus", 0.6], [23.4, "cypress", 0.8], [33.4, "arbutus", 0.6], [42.0, "cypress", 0.8]]:
		g.put(q[1], Vector3(q[0], HIGH - 0.15, 30.0), INF, q[2])
	g.bed(["osmanthus", "fern", "aster", "tea", "eve"], Cd.rect2(-48.0, 27.8, 45.4, 32.4), HIGH - 0.13, 0.62, {"drift": 5.0})
	# the way through
	var y1 := 1.2
	k.quad("cu.cm", Vector3(26.5, y0 + 0.03, Z1), Vector3(29.5, y0 + 0.03, Z1), Vector3(29.5, y1, 33.0), Vector3(26.5, y1, 33.0), Vector3(0, 1, -0.08).normalized())
	k.sol_hull(PackedVector3Array([Vector3(26.4, y0 + 0.03, Z1 - 0.1), Vector3(29.6, y0 + 0.03, Z1 - 0.1), Vector3(26.4, y1, 33.1), Vector3(29.6, y1, 33.1), Vector3(26.4, -0.4, Z1 - 0.1), Vector3(29.6, -0.4, Z1 - 0.1), Vector3(26.4, -0.4, 33.1), Vector3(29.6, -0.4, 33.1)]))
	for t: float in [-1.0, 1.0]:
		var x := 28.0 + t * 1.5
		k.sol_box(minf(x, x + t * 0.5), 0.0, Z1, maxf(x, x + t * 0.5), HIGH, 33.0)
	z.omni(Vector3(28.0, 3.2, 30.0), WARM, 0.8, 5.0, EVE)


# ------------------------------------------------------------------ the ramp from the terrace, on the wall between this garden and the white one
const RN := -31.2
const RS := -25.8


## how high the ramp is at x
static func deck(x: float) -> float:
	return lerpf(HIGH, TILT * -28.5, clampf((46.0 - x) / (46.0 - R0), 0.0, 1.0))


static func _ramp(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var sx := (HIGH - TILT * -28.5) / (46.0 - R0)
	var slope := Transform3D(Vector3(1, sx, 0), Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(0, HIGH - 46.0 * sx, 0))
	# its two faces in lengths of four metres, a slanting band over their heads
	var ys := -0.70
	var yn := -0.83
	for j in 14:
		var xa := R0 + 4.0 * j
		var top := deck(xa)
		var ops: Array = []
		var nops: Array = []
		if j == 11:
			ops = [{"s": 2.0, "w": 3.0, "h": 3.4, "head": "persian", "n": 14, "orders": [[0.05, -0.05, "trav"], [0.32, 0.10, "haft.s"], [0.10, 0.05, "trav"]], "rev": "trav", "deep": 2.72, "sill": ""}]
			nops = [{"s": 2.0, "w": 3.0, "h": 3.4, "head": "persian", "n": 14, "orders": [[0.05, -0.05, "trav"], [0.32, 0.12, "basp"], [0.05, 0.05, "trav"]], "rev": "trav", "deep": 2.72, "sill": ""}]
		elif j == 12:
			ops = [{"s": 2.0, "w": 2.7, "h": 2.75, "head": "persian", "n": 12, "orders": [[0.24, -0.04, "trav"]], "rev": "lime", "deep": 1.7, "fill": "lime", "fill_d": 1.7, "pic": false, "sill": "", "shut": true}]
		else:
			for r in 2:
				for q in 2:
					var y := 0.62 + 1.55 * r
					if top - ys - y > 1.35:
						ops.append({"s": 1.0 + 2.0 * q, "y": y, "w": 0.66, "h": 1.0, "head": "persian", "n": 8, "orders": [[0.13, -0.03, "trav"]], "rev": NOOK, "deep": 0.44, "fill": NOOK, "fill_d": 0.44, "pic": false, "sill": "trav", "shut": true})
						var at := Vector3(xa + 1.0 + 2.0 * q, ys + y + 0.01, RS - 0.24)
						if (j + q + r) % 3 == 0:
							k.lathe_at("brass", v2(at.x, at.z), PackedVector2Array([v2(0.09, at.y), v2(0.03, at.y + 0.05), v2(0.03, at.y + 0.20), v2(0.10, at.y + 0.24), v2(0.11, at.y + 0.27)]), 12)
							k.ball("g.flame", at + Vector3(0, 0.32, 0), 0.035, 8, 1.8)
						else:
							Garden.pot(z, at, ["firelily", "", "osmanthus", "fern", ""][(j * 2 + q + r) % 5], 0.34, POT, "bron", 0.62, false)
		k.wall2(v2(xa, RS), v2(xa + 4.0, RS), v2(xa, 0.0), ys, maxf(top, ys + 0.02), ops, [[ys, minf(ys + 0.62, top), "poly", 0.06], [minf(ys + 0.62, top), top, WALL]] if top > ys + 0.7 else [[ys, maxf(top, ys + 0.02), "poly", 0.06]], {"solid": false})
		k.wall2(v2(xa + 4.0, RN), v2(xa, RN), v2(xa, -60.0), yn, maxf(top, yn + 0.02), nops, [[yn, minf(yn + 0.62, top), "blk", 0.06], [minf(yn + 0.62, top), top, "lime"]] if top > yn + 0.7 else [[yn, maxf(top, yn + 0.02), "blk", 0.06]], {"solid": false})
	k.push(slope)
	k.bx("trav", R0, -0.52, RS - 0.03, 46.0, 0.11, RS + 0.07, 0.0, "b")
	k.bx("trav", R0, -0.52, RN - 0.07, 46.0, 0.11, RN + 0.03, 0.0, "b")
	k.bx("basp", R0, -0.42, RS + 0.06, 46.0, -0.10, RS + 0.085, 0.0, "nb")
	k.bx("basp", R0, -0.42, RN - 0.085, 46.0, -0.10, RN - 0.06, 0.0, "sb")
	k.flat("cobb", Cd.rect2(R0, -30.62, 46.0, -26.38), 0.0)
	for q: Array in [[RN, -31.0], [-26.0, RS]]:
		k.flat("cu.cm", Cd.rect2(R0, q[0], 46.0, q[1]), 0.10)
	for j in 40:      # ribs for the bearers' feet
		var x := R0 + 0.7 + 1.4 * j
		k.bx("cu.cm", x - 0.06, -0.04, -30.6, x + 0.06, 0.018, -26.4, 0.008, "b")
	for w: float in [-30.82, -26.18]:      # and a little water down either side, for the sound of it
		Garden.channel(k, PackedVector2Array([v2(46.0, w), v2(R0, w)]), 0.18, 0.035, {"kb": 0.10, "deep": 0.12, "water": 0.045, "h": 0.05, "key": "trav", "lining": GLAZE, "run": "wa.chute"})
	for w: float in [-31.1, -25.9]:
		k.parapet("trav", "ja.c", PackedVector3Array([Vector3(R0 + 0.3, 0.09, w), Vector3(45.9, 0.09, w)]), 0.86, {"gold": "trav", "bay": 1.9, "solid": false})
	k.pop()
	var wedge := func(xa: float, xb: float, w0: float, w1: float, lift: float, foot: float) -> void:
		var pts := PackedVector3Array()
		for x: float in [xa, xb]:
			for w: float in [w0, w1]:
				pts.append(Vector3(x, deck(x) + lift, w))
				pts.append(Vector3(x, minf(foot, deck(x) + lift - 0.1), w))
		k.sol_hull(pts)
	wedge.call(R0, 34.5, RN, RS, 0.0, -1.5)
	wedge.call(37.5, 46.0, RN, RS, 0.0, -1.5)
	wedge.call(34.4, 37.6, RN, RS, 0.0, 2.62)
	for w: float in [-31.1, -25.9]:      # (nobody leans over the edge)
		for j in 14:
			var xa := R0 + 0.3 + (55.7 / 14.0) * j
			var xb := xa + 55.7 / 14.0
			k.sol_hull(PackedVector3Array([Vector3(xa, deck(xa), w - 0.1), Vector3(xa, deck(xa), w + 0.1), Vector3(xb, deck(xb), w - 0.1), Vector3(xb, deck(xb), w + 0.1),
				Vector3(xa, deck(xa) + 1.15, w - 0.1), Vector3(xa, deck(xa) + 1.15, w + 0.1), Vector3(xb, deck(xb) + 1.15, w - 0.1), Vector3(xb, deck(xb) + 1.15, w + 0.1)]))
	k.flat("cu.cm", Cd.rect2(34.45, RN - 0.2, 37.55, RS + 0.3), -0.70)
	z.omni(Vector3(36.0, 2.0, -28.5), WARM, 0.9, 5.0, EVE)
	# where it comes down
	k.push(tilt())
	k.flat("cobb", Cd.rect2(-16.6, -31.0, R0, -25.0), 0.0)
	for q: Vector2 in [v2(-16.4, -25.9), v2(R0 - 0.1, -31.0), v2(R0 - 0.1, -25.9)]:
		k.sb("trav", q.x - 0.26, -0.3, q.y - 0.26, q.x + 0.26, 1.25, q.y + 0.26, 0.03, "b")
	k.pop()
	# the gardeners' hole: shelves of pots, a line of tools
	var c := Vector3(40.0, ys, RS)
	for j in 3:
		k.bx("plank", c.x - 1.28, c.y + 0.50 + 0.52 * j, c.z - 1.66, c.x + 1.28, c.y + 0.54 + 0.52 * j, c.z - 1.22, 0.005)
		for q in 7:
			if (q * 5 + j * 3) % 7 == 1:
				continue
			Garden.pot(z, Vector3(c.x - 1.08 + 0.36 * q, c.y + 0.54 + 0.52 * j, c.z - 1.44), ["", "fern", "", "aster", "", "greens", ""][(q + j * 2) % 7], [0.26, 0.20, 0.30][(q + j) % 3], POT if q % 3 == 0 else "cu.#7d4a30", "cu.#7d4a30", 0.5, false)
	for q: Array in [[-1.16, 1.75, 0.10], [-1.02, 1.55, 0.16], [0.95, 1.7, 0.12], [1.12, 1.62, 0.07]]:      # a spade, a rake, a hoe, a long knife for the climbers
		var x := c.x + float(q[0])
		k.tube("plank", PackedVector3Array([Vector3(x, c.y + 0.02, c.z - 0.62), Vector3(x + 0.03, c.y + float(q[1]), c.z - 0.98)]), 0.018, 6, true)
		k.bx("iron", x - float(q[2]) + 0.03, c.y + float(q[1]) - 0.02, c.z - 1.02, x + float(q[2]) + 0.03, c.y + float(q[1]) + 0.18, c.z - 0.99)
	z.omni(c + Vector3(0, 2.1, -0.7), WARM, 0.7, 4.0, {"nogi": true})
	k.put(Parts.linen_lamp(k, 1.0, 0.38), Transform3D(Basis.IDENTITY, c + Vector3(0, 2.45, -0.7)))
	var nail := c + Vector3(0.36, 1.035, -1.22)      # on a nail by itself: a pair of scissors with a blue thread
	k.tube("iron", PackedVector3Array([nail, nail + Vector3(0, 0.002, 0.032), nail + Vector3(0, 0.010, 0.036)]), 0.0024, 6, true)
	k.put(Craft.scissors(k, 0.17, "steel", "wo.#23406e"), Transform3D(Basis(Vector3(0.06, -1, 0).normalized(), Vector3(0, 0, 1), Vector3(-1, -0.06, 0).normalized()), nail + Vector3(0.018, -0.072, 0.018)))
	z.thing({"id": "rills.tools", "p": c + Vector3(0, 1.0, -0.9), "kind": "look", "reach": 2.2})
	# fig and vine over the face, their feet in the bed
	var fr := Cd.wall_frame(v2(R0, RS), v2(46, RS), v2(0, 0), ys)
	for q: Array in [[14.0, 1.9, "boon.wh"], [30.0, 3.0, "boon.wh"], [43.0, 3.6, "boon.wh"], [54.6, 4.4, "boon.wh"]]:
		g.climb(fr, PackedVector2Array([v2(q[0], 0.0), v2(float(q[0]) + 0.2, float(q[1]) * 0.5), v2(float(q[0]) - 0.2, q[1])]), 0.55, q[2], {"share": 0.35, "deep": 0.2})


# ------------------------------------------------------------------ the stair to those who wait
static func _loggia(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	Sets.flight(z, Vector3(46.0, HIGH, 0.3), v2(-1, 0), 3.0, HIGH, 12.0, {"key": "cu.cm", "nose": "cu.cm"})
	# its cheeks go down in seven blocks, and on every block a pot of clipped green
	for j in 7:
		var x1 := 45.9 - 1.7 * j
		var x0 := x1 - 1.7
		var y := HIGH * (1.0 - (46.0 - x1) / 12.0) + 0.36
		for s: float in [-1.0, 1.0]:
			var w0 := 0.3 + s * 1.5
			var w1 := 0.3 + s * 2.05
			k.sb("trav", x0, -0.3, minf(w0, w1), x1, y, maxf(w0, w1), 0.02, "b")
			k.bx("trav", x0 - 0.05, y, minf(w0, w1) - 0.05, x1, y + 0.09, maxf(w0, w1) + 0.05, 0.02, "b")
			Garden.pot(z, Vector3((x0 + x1) * 0.5, y + 0.09, (w0 + w1) * 0.5), "osmanthus", 0.5, POT, "bron", 0.95, false)
	# at the wall's foot, low, so that nothing stands before the windows
	g.bed(["osmanthus", "tea", "fern", "aster"], Cd.rect2(44.95, 2.7, 45.5, 26.4), -0.05, 0.42, {"drift": 4.0})
	g.bed(["fern", "tea", "eve"], Cd.rect2(44.95, -25.0, 45.5, -2.2), -0.20, 0.42, {"drift": 4.0})
	for q: Array in [[8.0, "boon.wh"], [18.0, "rac.vi"], [-9.0, "boon.wh"], [-19.0, "rac.vi"]]:
		var fr := Cd.wall_frame(v2(45.5, -26), v2(45.5, 27), v2(0, 0), 0.0)
		var s := (float(q[0]) + 26.0) if fr.basis.x.z > 0.0 else (27.0 - float(q[0]))
		g.climb(fr, PackedVector2Array([v2(s, 0.0), v2(s + 0.3, 1.6), v2(s - 0.4, 3.0), v2(s + 0.8, 4.0)]), 0.8, q[1], {"share": 0.4, "deep": 0.18})


# ------------------------------------------------------------------ the envoys' side
static func _west(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	k.push(tilt())
	k.flat("cu.cm", Cd.rect2(-47.4, -2.4, -39.9, 14.8), 0.003)
	# a star in the paving, eight points: one half of each in slate, the other in white
	k.push(Transform3D(Basis.IDENTITY, Vector3(-43.4, 0.0, 9.0)))
	for j in 8:
		var a := TAU * j / 8.0
		var d := v2(cos(a), sin(a))
		var e := v2(cos(a + PI / 8), sin(a + PI / 8))
		var f := v2(cos(a - PI / 8), sin(a - PI / 8))
		k.flat("cu.#55524c", PackedVector2Array([v2(0, 0), f * 1.0, d * 2.4]), 0.008)
		k.flat("cu.#efe6d6", PackedVector2Array([v2(0, 0), d * 2.4, e * 1.0]), 0.008)
	k.pop()
	for q: Array in [[-39.9, -2.4, -39.78, -1.8], [-39.9, 2.4, -39.78, 14.8], [-47.0, 14.8, -39.78, 14.92], [-47.0, -2.52, -39.78, -2.4]]:
		_kerb(k, q[0], q[1], q[2], q[3], "cu.#6b665d")
	k.pop()
	# trees that are too large for the middle of a garden
	for q: Array in [[-43.6, 19.6, "cedar", 0.42], [-45.0, -28.2, "cypress", 1.0], [-41.0, -28.2, "parrotia", 0.80], [-36.6, -28.2, "cypress", 1.0], [-32.4, -28.2, "arbutus", 0.85], [-28.0, -28.2, "cypress", 1.0], [-24.4, -26.6, "parrotia", 0.75], [-19.6, -26.8, "cypress", 1.0]]:
		g.put(q[2], Vector3(q[0], ground(q[0], q[1]), q[1]), INF, q[3])
	g.bed(["fern", "osmanthus", "firelily", "tea"], PackedVector2Array([v2(-46.8, -30.5), v2(-25.7, -30.5), v2(-23.4, -28.2), v2(-17.2, -28.2), v2(-17.2, -25.4), v2(-46.8, -25.4)]), -0.75, 0.42, {"drift": 4.0})
	g.bed(["eve", "aster", "tea", "fern"], Cd.rect2(-46.8, 15.1, -40.0, 22.9), 0.30, 0.32, {"drift": 3.0})
	# the wall to the night garden. It gives way to one of the Dome's four towers, which stands close on it, so that the chair can be carried round between the two;
	# a pier where it turns, and where it ends
	var turns := [v2(-49.0, -31.0), v2(-25.4, -31.0), v2(-23.2, -28.8), v2(-16.7, -28.8)]
	for j in 3:
		Garden.wall(z, turns[j], turns[j + 1], -0.85, 3.6, WALL, {"back": "lime", "foot": "poly", "cap": "trav", "tiles": "rf.tq"})
		var q: Vector2 = turns[j + 1]
		k.sb("trav", q.x - 0.46, -1.1, q.y - 0.46, q.x + 0.46, 3.02, q.y + 0.46, 0.03, "b")
		k.bx("trav", q.x - 0.56, 3.02, q.y - 0.56, q.x + 0.56, 3.16, q.y + 0.56, 0.03)
		k.taper("rf.tq", Cd.rect2(q.x - 0.56, q.y - 0.56, q.x + 0.56, q.y + 0.56), 3.16, Cd.rect2(q.x - 0.05, q.y - 0.05, q.x + 0.05, q.y + 0.05), 3.60, {})
	for q: Array in [[-37.4, -1.5], [-37.4, 1.5], [-13.0, -1.5], [-13.0, 1.5], [13.0, -1.5], [13.0, 1.5], [24.0, -1.5], [24.0, 1.5], [-25.0, -1.5], [-25.0, 1.5]]:
		if q[1] > 0.0:
			Garden.lamp(z, Vector3(q[0], 0, q[1]), 1.0, "g.amber", "bron", 1.0, 7.0)
		else:
			Garden.lamp(z, Vector3(q[0], 0, q[1]), 1.0, "g.amber", "bron", 0.0)
