extends RefCounted
## THE SULTAN'S BATH (axes: the Sultan's storey's, cd_z_sultan.gd).
## The inside of a wave. One skin of glazed scales goes from the floor over the ceiling to the crown, black at its foot and white at its head, with the colours of a deep place between
## them, and in the white of it are stars of glass. Under them a pool in green stone, always warm, and a chair on a crane.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Bath := preload("res://citadel/cd_z_bath.gd")
const Physic := preload("res://citadel/cd_wheel_physic.gd")
const Works := preload("res://citadel/cd_temple_works.gd")
const Twin := preload("res://citadel/cd_twin.gd")
const DAY := Color(1.0, 0.97, 0.91)
const SEA := Vector2(-17.9, 16.2)        # the pool's middle, and the crown's
const BROW := 4.30                       # up to here its walls are walls
const COVE := 1.40                       # then they lean over: so far, and so high
const CROWN := Vector2(2.50, 2.10)       # the dome's radius, and how far it goes up from the ceiling
const SCALE := Vector2(0.150, 0.082)     # (cd_scale.gdshader's own measure)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var eve := {"role": "eve", "by": 0.12}
	var frame := [[0.05, -0.03, "gilt.2"], [0.16, 0.05, "serp"]]
	var r := Rooms.dress(z, "sultan.bath", {
		"floor": {"key": "wet.deep", "border": [[0.34, "basp"]]},
		"bands": [[0.0, 0.2, "basp"], [0.2, 99.0, "scale.t"]], "wall_h": BROW,
		"door": {"h": {"orders": [[0.05, -0.05, "gilt.2"], [0.20, 0.05, "serp"], [0.03, 0.05, "gilt.2"]], "rev": "scale.t"}},
		"wall": [], "ceil": {"k": "none"}},
		{"win": {3: [{"x": 0.0, "y": 1.2, "w": 2.4, "h": 2.6, "head": "persian", "orders": frame, "rev": "scale.t", "fill": "gl.river", "fill_d": 0.36, "pic": true, "lamp": [Color(0.66, 0.90, 1.0), 1.6, 10.0, 0.8]}],
			2: [{"x": 0.0, "y": 1.2, "w": 2.0, "h": 2.6, "head": "persian", "orders": frame, "rev": "scale.t", "fill": "gl.cool", "fill_d": 0.36, "pic": true, "lamp": [Color(0.60, 0.72, 1.0), 1.2, 9.0, 0.8]}]}})
	z.glass_sun("SeaWindow", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-22.34, 2.5, 15.6)), 2.4, 2.6, "gl_river", 130.0, Vector3(-22.0, 0.0, 9.2), Vector3(-13.2, BROW + COVE, 22.0),
		{"k": 0.0016, "sat": 1.2, "mean": Color(0.55, 0.85, 0.95), "back": 0.4, "back_r": 8.0, "spec": 0.0})
	_wave(z, r)
	var c := Vector3(SEA.x, 0.0, SEA.y)
	# the pool: three steps up, wide enough to turn him in
	var st := k.piece("seastone")      # (by itself: the eye that looks up at the room out of the water stands behind these steps, and has to see through them)
	var out := Cd.ring(8, 2.95, Vector2.ZERO, PI / 8)
	for q: Array in [[2.95, 0.0, 0.17], [2.70, 0.17, 0.34], [2.45, 0.34, 0.51]]:
		var a := Cd.ring(8, q[0], Vector2.ZERO, PI / 8)
		st.prism("serp", a, q[1], q[2], {"top": false})
		st.band("serp", a, Cd.ring(8, float(q[0]) - 0.27, Vector2.ZERO, PI / 8), q[2])
	var rim := Cd.ring(8, 1.95, Vector2.ZERO, PI / 8)
	st.band("serp", Cd.ring(8, 2.2, Vector2.ZERO, PI / 8), rim, 0.51)
	for j in 8:
		var a := rim[j]
		var b := rim[(j + 1) % 8]
		var n := Vector3(-(a.x + b.x), 0, -(a.y + b.y)).normalized()
		st.quad("serp", Vector3(a.x, -0.40, a.y), Vector3(b.x, -0.40, b.y), Vector3(b.x, 0.51, b.y), Vector3(a.x, 0.51, a.y), n)
		st.quad("sint", Vector3(a.x, 0.36, a.y) + n * 0.006, Vector3(b.x, 0.36, b.y) + n * 0.006, Vector3(b.x, 0.448, b.y) + n * 0.006, Vector3(a.x, 0.448, a.y) + n * 0.006, n)      # (how high it stands)
		st.sol_hull(PackedVector3Array([Vector3(a.x, -0.4, a.y), Vector3(b.x, -0.4, b.y), Vector3(a.x, 0.51, a.y), Vector3(b.x, 0.51, b.y), Vector3(out[j].x, 0.0, out[j].y), Vector3(out[(j + 1) % 8].x, 0.0, out[(j + 1) % 8].y)]))
	st.flat("mbro", rim, -0.40)
	k.put("seastone", Transform3D(Basis.IDENTITY, c))
	k.push(Transform3D(Basis.IDENTITY, c))
	# what fills it: a pipe up through the steps, with a beard of lime at its mouth
	k.lathe_at("bron.v", Vector2(-2.13, 0.0), PackedVector2Array([v2(0.13, 0.51), v2(0.12, 0.55), v2(0.07, 0.57), v2(0.06, 0.63)]), 18)
	k.tube("bron.v", PackedVector3Array([Vector3(-2.13, 0.51, 0), Vector3(-2.13, 1.02, 0), Vector3(-2.11, 1.16, 0), Vector3(-2.02, 1.27, 0), Vector3(-1.88, 1.32, 0), Vector3(-1.73, 1.29, 0), Vector3(-1.63, 1.20, 0), Vector3(-1.60, 1.10, 0)]),
		PackedFloat32Array([0.052, 0.046, 0.044, 0.043, 0.042, 0.043, 0.047, 0.056]), 12, true)
	k.tube("sint", PackedVector3Array([Vector3(-1.612, 1.14, 0), Vector3(-1.60, 1.085, 0), Vector3(-1.60, 1.04, 0.004)]), PackedFloat32Array([0.060, 0.063, 0.050]), 10)
	for y: float in [0.80, 1.02]:
		k.lathe_at("bron.m", Vector2(-2.13, 0.0), PackedVector2Array([v2(0.045, y - 0.02), v2(0.062, y - 0.01), v2(0.062, y + 0.01), v2(0.045, y + 0.02)]), 14)
	k.pop()
	var f := Flow.new()
	f.arc(c + Vector3(-1.60, 1.06, 0.0), Vector3(0.10, -0.55, 0.0), 0.40, 0.040, 0.052, 8, 12, 0.60, 0.30)
	f.build(z, "Fills")
	Flow.foam(z, c + Vector3(-1.56, 0.405, 0.0), 0.34)
	# deep green, and so still that the wave and the crane stand in it head down
	Twin.pool(z, "Sea", Cd.moved(rim, SEA), 0.40, [Vector3(c.x - 1.56, c.z, 0.55)], ["sultan"], {"inside": true, "far": 16.0, "near": 3.4, "share": 1.0, "deep": Vector3(0.0022, 0.0200, 0.0175), "but": "P_seastone"})
	for q: Vector2 in [v2(-0.7, 0.5), v2(0.8, -0.3)]:
		Garden.steam(z, c + Vector3(q.x, 0.75, q.y), 1.1, {"n": 12, "size": 2.1, "up": 0.24, "a": 0.070, "life": 8.0, "far": 34.0, "level": c.y + 0.40})
	# somebody has been at the roses, and the water has carried them to one side
	var rng := RandomNumberGenerator.new()
	rng.seed = 417
	for j in 3:
		var p := k.piece("rosy%d" % j, 14.0)
		var rows: Array = []
		for i in 5:
			var v := i / 4.0
			var w := 0.0125 * pow(sin(PI * lerpf(0.10, 0.80, v)), 0.8)
			var up := 0.010 * pow(absf(v - 0.45) * 2.0, 1.7) + 0.001 * j
			rows.append(PackedVector3Array([Vector3(-w, up + 0.006, 0.027 * (0.5 - v)), Vector3(-w * 0.5, up + 0.0016, 0.027 * (0.5 - v)), Vector3(w * 0.1, up, 0.027 * (0.5 - v)), Vector3(w * 0.6, up + 0.002, 0.027 * (0.5 - v)), Vector3(w, up + 0.005, 0.027 * (0.5 - v))]))
		p.sheet(["sk.#7c1f2e", "sk.#a2545a", "sk.#561320"][j], rows, false, 1.0, true)
	for j in 260:
		var a := 0.62 + rng.randfn(0.0, 0.34)
		var d := 1.755 - absf(rng.randfn(0.0, 0.11 + 0.16 * exp(-pow((a - 0.62) / 0.3, 2.0))))
		k.put("rosy%d" % (0 if rng.randf() < 0.55 else rng.randi() % 3), Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randfn(0.0, 0.10)), Vector3(SEA.x + cos(a) * d, 0.401 + 0.002 * (j % 3), SEA.y + sin(a) * d)))
	_jib(z, c)
	Rooms.furnish(z, r, [["xanadu_bath_lacquer_privy", 3.6, 5.7, 180.0]], {"lacquer": "wal", "gold": "gilt.2"})
	_towels(z, r)
	_bench(k, Rooms.p3(r, 0.4, 0.0, -3.75))
	k.put(Physic.linen_screen(k, 3, 0.62, "bron.v", "mu.#b9ae98", 0.35), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.10), Rooms.p3(r, 2.55, 0.0, 5.0)))
	k.sol_box(Rooms.p3(r, 2.42, 0, 0).x, 0.0, Rooms.p3(r, 0, 0, 4.15).z, Rooms.p3(r, 2.68, 0, 0).x, 1.8, Rooms.p3(r, 0, 0, 5.85).z)
	Sets.on(z, r, 0, func(_L: float) -> void: _wash(z, k, -2.35))
	# what grows where it is always warm and wet: in bronze, and dark against the black foot of the wave
	for q: Array in [["paddle.d", 3.3, 3.5, 0.95], ["fern.d", -3.75, 5.5, 1.5], ["paddle.d", -3.65, -3.9, 0.80], ["fern.d", 3.75, 1.1, 1.2]]:
		var at := Rooms.p3(r, q[1], 0.0, q[2])
		k.put(_urn(k), Transform3D(Basis(Vector3.UP, float(q[2])), at))
		k.sol_cyl(at, 0.24, 0.55)
		var g: RefCounted = z.grow()
		for i in (3 if str(q[0]).begins_with("paddle") else 7):
			var a := TAU * i / 7.0 + float(q[1])
			g.put(q[0], at + Vector3(cos(a) * 0.09, 0.50, sin(a) * 0.09), a, float(q[3]) * (0.85 + 0.09 * (i % 3)))
	for q: Vector2 in [v2(-2.9, -4.3), v2(2.9, -4.3), v2(-2.9, 4.9), v2(2.9, 4.9)]:
		Sets.hung(z, r, "bowl", q.x, q.y, BROW + COVE, 2.5, 2.4, 8.0, {"role": eve, "s": 0.9, "stone": "al.o"})
	Sets.arm(z, r, 1, -3.9, 2.2, 1.3, 7.0, {"role": eve})
	Sets.arm(z, r, 1, 4.2, 2.2, 1.3, 7.0, {"role": eve})
	z.probe(Rooms.p3(r, 0, 2.8, 0), Vector3(9.0, 5.8, 13.0), {"box": true, "interior": true, "off": Vector3(2.0, -0.8, -3.0)})
	# on wet pebbles one goes on boards
	for q: Array in [[-14.05, 13.2, 0.0], [-14.05, 14.55, 0.02], [-14.35, 17.75, -0.03], [-14.35, 19.1, 0.05], [-17.55, 10.75, PI * 0.5 + 0.03], [-15.95, 10.95, PI * 0.5 - 0.05]]:
		k.put(_duckboard(k), Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.0, q[1])))
	z.thing({"id": "sultan.bath", "p": c + Vector3(0, 0.7, 0), "kind": "look", "reach": 4.4})


## where one washes before one is let in: a trough of black stone, always full, and three dippers of cedar over it. The water comes out of the wave by itself
static func _wash(z: Node3D, k: Cd, x: float) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0.0, 0.0)))
	for s: float in [-0.95, 0.95]:
		k.bx("basp", s - 0.17, 0.0, 0.07, s + 0.17, 0.30, 0.47, 0.012, "b")
	var l := Cd.rect2(-1.32, 0.02, 1.32, 0.58)
	var i := Cd.rect2(-1.22, 0.11, 1.22, 0.49)
	k.prism("basp", l, 0.30, 0.72, {"top": false, "bot": true})
	k.band("basp", l, i, 0.72)
	for j in 4:
		var a := i[j]
		var b := i[(j + 1) % 4]
		var n := Vector3(-(a.x + b.x) * 0.5, 0, 0.30 - (a.y + b.y) * 0.5).normalized()
		k.quad("basp", Vector3(a.x, 0.42, a.y), Vector3(b.x, 0.42, b.y), Vector3(b.x, 0.72, b.y), Vector3(a.x, 0.72, a.y), n)
	k.flat("basp", i, 0.42)
	k.flat("wash.water", i, 0.690)
	k.sol_box(-1.32, 0.0, 0.0, 1.32, 0.95, 0.60)
	for s: float in [-0.62, 0.62]:      # two mouths of old bronze, and under each a beard of lime
		k.lathe_z("bron.v", Vector3(s, 1.06, 0.004), 0.085, 0.022, 20)
		k.tube("bron.v", PackedVector3Array([Vector3(s, 1.06, 0.01), Vector3(s, 1.075, 0.09), Vector3(s, 1.055, 0.18), Vector3(s, 1.015, 0.215)]), [0.040, 0.032, 0.030, 0.036], 12, true)
		k.tube("sint", PackedVector3Array([Vector3(s, 1.03, 0.205), Vector3(s, 1.005, 0.219), Vector3(s, 0.980, 0.221)]), [0.037, 0.040, 0.030], 9, true)
		var at: Vector3 = (k.xf as Transform3D) * Vector3(s, 0.995, 0.217)
		var f := Flow.new()
		f.arc(at, Vector3(0.0, -0.2, 0.04).rotated(Vector3.UP, (k.xf as Transform3D).basis.get_euler().y), (k.xf as Transform3D).origin.y + 0.690, 0.013, 0.016, 7, 8, 0.45, 0.25)
		f.build(z, "Wash%d" % int(s * 10.0))
	for q: Array in [[-1.02, 0.16], [0.10, -0.10], [0.98, 0.05]]:
		k.put(_dipper(k), Transform3D(Basis(Vector3.UP, float(q[1])), Vector3(q[0], 0.722, 0.52)))
	k.pop()


## a dipper: a cup turned from cedar, a stick through it
static func _dipper(k: Cd) -> String:
	if k.has_part("sb_dipper"):
		return "sb_dipper"
	var p := k.piece("sb_dipper", 16.0)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.05)))
	p.lathe("scrub", PackedVector2Array([v2(0.0, 0.0), v2(0.043, 0.0), v2(0.046, 0.004), v2(0.050, 0.074), v2(0.046, 0.076), v2(0.042, 0.010), v2(0.0, 0.009)]), 18)
	p.lathe("wick", PackedVector2Array([v2(0.0475, 0.018), v2(0.0505, 0.020), v2(0.0510, 0.028), v2(0.0485, 0.031)]), 18)
	p.pop()
	p.tube("scrub", PackedVector3Array([Vector3(0.0, 0.050, 0.085), Vector3(0.0, 0.052, -0.02), Vector3(0.0, 0.050, -0.33)]), 0.0065, 7, true)
	return "sb_dipper"


## boards to go on where the floor is wet: seven slats of cedar on two bearers, grey from water
static func _duckboard(k: Cd) -> String:
	if k.has_part("sb_duck"):
		return "sb_duck"
	var p := k.piece("sb_duck", 40.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 61
	for s: float in [-0.24, 0.24]:
		p.bx("scrub.d", s - 0.022, 0.0, -0.60, s + 0.022, 0.030, 0.60, 0.004, "b")
	for j in 13:
		var zc := -0.57 + 0.095 * j + rng.randf_range(-0.002, 0.002)
		var w := rng.randf_range(0.032, 0.036)
		p.bx("scrub", -0.31 + rng.randf_range(-0.004, 0.004), 0.030, zc - w, 0.31 + rng.randf_range(-0.004, 0.004), 0.047, zc + w, 0.004, "")
	return "sb_duck"


## a jar of old bronze, the earth in it dark
static func _urn(k: Cd) -> String:
	if k.has_part("sb_urn"):
		return "sb_urn"
	var p := k.piece("sb_urn", 40.0)
	p.lathe("bron.v", PackedVector2Array([v2(0.0, 0.0), v2(0.15, 0.0), v2(0.165, 0.02), v2(0.14, 0.05), v2(0.20, 0.16), v2(0.245, 0.30), v2(0.225, 0.42), v2(0.17, 0.50), v2(0.185, 0.54), v2(0.215, 0.56), v2(0.205, 0.572), v2(0.16, 0.545), v2(0.155, 0.51)]), 32)
	p.flat("soil.k", Cd.ring(20, 0.162, Vector2.ZERO), 0.515)
	return "sb_urn"


## a plank of cedar on two blocks of the black stone; on it what one needs: a brush, a stone, a pot of soap
static func _bench(k: Cd, at: Vector3) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.05), at))
	for s: float in [-0.62, 0.62]:
		k.bx("basp", s - 0.11, 0.0, -0.17, s + 0.11, 0.37, 0.17, 0.010, "b")
	k.bx("scrub", -0.90, 0.37, -0.22, 0.90, 0.43, 0.22, 0.010, "")
	k.put(Parts.folded(k, "wo.#aca08a", 0.42, 0.32, 5, 0.021), Transform3D(Basis(Vector3.UP, 0.12), Vector3(-0.60, 0.43, 0.0)))
	k.lathe_at("copp.k", v2(0.28, 0.02), PackedVector2Array([v2(0.0, 0.43), v2(0.055, 0.43), v2(0.075, 0.47), v2(0.078, 0.505), v2(0.071, 0.507), v2(0.066, 0.475), v2(0.0, 0.450)]), 22)
	k.ball("arga", Vector3(0.52, 0.452, -0.04), 0.040, 12, 0.55)
	k.bx("scrub.d", 0.60, 0.43, 0.02, 0.76, 0.448, 0.07, 0.005, "b")
	k.bx("hay", 0.605, 0.448, 0.024, 0.755, 0.476, 0.066, 0.0, "b")
	k.sol_box(-0.90, 0.0, -0.22, 0.90, 0.43, 0.22)
	k.pop()


## what he is dried with: three long cloths over a rail of bronze, woven of raw linen, a stripe of indigo before the fringe; the others lie folded on a stool beside them
static func _towels(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Rooms.p3(r, 4.05, 0.0, -4.2)))
	for s: float in [-0.92, 0.92]:
		k.lathe_at("basp", v2(s, 0.0), PackedVector2Array([v2(0.0, 0.0), v2(0.15, 0.0), v2(0.15, 0.05), v2(0.05, 0.08), v2(0.0, 0.08)]), 20)
		k.tube("bron.v", PackedVector3Array([Vector3(s, 0.06, 0), Vector3(s, 1.62, 0)]), 0.020, 10)
		k.ball("bron.v", Vector3(s, 1.645, 0), 0.034, 12, 0.9)
	k.tube("bron.v", PackedVector3Array([Vector3(-0.92, 1.56, 0), Vector3(0.92, 1.56, 0)]), 0.016, 10)
	for q: Array in [["wo.#aca08a", -0.57, 0.46, 1.16, 0.2, -0.02], ["wo.#bdb39f", 0.02, 0.50, 1.02, 1.7, 0.03], ["wo.#a3967e", 0.60, 0.44, 1.22, 3.1, -0.03]]:
		var w: float = q[2]
		for s: float in [-1.0, 1.0]:
			var drop: float = float(q[3]) * (1.0 if s > 0.0 else 0.66)
			var hang := func(u: float, v: float) -> Vector3:
				var y := v * drop
				var x: float = float(q[1]) + (u - 0.5) * w * (1.0 - 0.16 * smoothstep(0.0, 0.5, v)) + float(q[5]) * v
				var fold := 0.026 * sin(u * 15.0 + float(q[4])) + 0.014 * sin(u * 31.0 + float(q[4]) * 2.0 + v * 2.0)
				return Vector3(x, 1.579 - y - 0.012 * sin(u * 5.0 + float(q[4])) * v, s * (0.018 + 0.046 * smoothstep(0.0, 0.6, v) + fold * smoothstep(0.0, 0.35, v)))
			Parts.cloth(k, q[0], w, drop, 18, 14, hang, true, true)
			for e: Array in [[0.885, 0.925], [0.940, 0.950]]:
				Parts.cloth(k, "wo.#26395a", w, 0.05, 18, 1, func(u: float, v: float) -> Vector3:
					return (hang.call(u, lerpf(e[0], e[1], v)) as Vector3) + Vector3(0, 0, s * 0.0022), true, true)
			for i in 23:      # (the fringe)
				var p: Vector3 = hang.call((i + 0.5) / 23.0, 1.0)
				k.tube(q[0], PackedVector3Array([p, p + Vector3(0.004 * sin(i * 2.3), -0.045, 0.003 * cos(i * 1.7))]), [0.0022, 0.0014], 4)
	k.sol_box(-1.0, 0.0, -0.20, 1.0, 1.5, 0.20)
	k.push(Transform3D(Basis(Vector3.UP, 0.2), Vector3(1.42, 0.0, 0.02)))
	k.put(Works.stool(k), Transform3D.IDENTITY)
	k.put(Parts.folded(k, "wo.#aca08a", 0.40, 0.30, 6, 0.020), Transform3D(Basis(Vector3.UP, 0.10), Vector3(0, 0.436, 0)))
	k.put(Parts.folded(k, "wo.#bdb39f", 0.38, 0.29, 5, 0.020), Transform3D(Basis(Vector3.UP, -0.08), Vector3(0.01, 0.556, 0)))
	k.pop()
	k.pop()


## what is over it: the walls lean in, lie down for a little and go up again into the crown, and every row of scales goes on from the one below it
static func _wave(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	var top := BROW + COVE
	var b := k.buf("scale.t")
	var c := Vector3(SEA.x, top, SEA.y)
	var put := func(p: Vector3, n: Vector3, t: Vector3, uv: Vector2) -> void:
		b.v.append(k.xf * p)
		b.n.append((k.xf.basis * n).normalized())
		var T := (k.xf.basis * t).normalized()
		b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
		b.u.append(uv)
	var web := func(base: int, rows: int, m: int) -> void:
		for i in rows - 1:
			for q in m - 1:
				var a := base + i * m + q
				b.i.append_array(PackedInt32Array([a, a + m, a + 1, a + 1, a + m, a + m + 1]))
	for w: Dictionary in r["walls"]:
		var fr: Transform3D = w["fr"]
		var L: float = w["L"]
		var X := fr.basis.x
		var base := b.v.size()
		for i in 11:
			var f := PI * 0.5 * i / 10.0
			var d := COVE * (1.0 - cos(f))
			var n := fr.basis * Vector3(0, -sin(f), cos(f))
			for x: float in [d, L - d]:
				var p := fr * Vector3(x, BROW + COVE * sin(f), d)
				put.call(p, n, X, Vector2(p.dot(X), -(BROW + COVE * f)))
		web.call(base, 11, 2)
		# the ceiling: from this wall's lean to the ring
		var A := fr * Vector3(COVE, top, COVE)
		var B := fr * Vector3(L - COVE, top, COVE)
		var a0 := Vector2(B.x - c.x, B.z - c.z).angle()
		var a1 := Vector2(A.x - c.x, A.z - c.z).angle()
		var pts := PackedVector3Array([A, B])
		for q in 13:
			var a := a0 + wrapf(a1 - a0, -PI, PI) * q / 12.0
			pts.append(c + Vector3(cos(a), 0, sin(a)) * (CROWN.x + 0.03))
		var uvs := PackedVector2Array()
		for p in pts:
			uvs.append(Vector2(p.dot(X), -(BROW + COVE * PI * 0.5 + (p - fr.origin).dot(fr.basis.z) - COVE)))
		base = b.v.size()
		for q in pts.size():
			put.call(pts[q], Vector3.DOWN, X, uvs[q])
		var tri := Geometry2D.triangulate_polygon(uvs)
		for q in range(0, tri.size(), 3):
			var one := pts[tri[q]]
			var turned := (pts[tri[q + 1]] - one).cross(pts[tri[q + 2]] - one).y > 0.0      # (as they must run for whoever looks up)
			b.i.append_array(PackedInt32Array([base + tri[q], base + tri[q + 1 if turned else q + 2], base + tri[q + 2 if turned else q + 1]]))
		# a thread of gold where two of them meet
		var line := PackedVector3Array()
		var nr := PackedVector3Array()
		for i in 11:
			var f := PI * 0.5 * i / 10.0
			var d := COVE * (1.0 - cos(f))
			line.append(fr * Vector3(d, BROW + COVE * sin(f), d))
			nr.append(fr.basis * Vector3(cos(f), -sin(f) * 1.2 - 0.01, cos(f)).normalized())
		line.append(c + Vector3(cos(a1), 0, sin(a1)) * CROWN.x)
		nr.append(Vector3.DOWN)
		k.strap("gilt.2", line, nr, 0.018, 0.010)
	# the crown
	var G := 16
	var on := func(f: float, a: float, lift := 0.0) -> Vector3: return c + Vector3((CROWN.x - lift) * sin(f) * cos(a), (CROWN.y - lift) * cos(f), (CROWN.x - lift) * sin(f) * sin(a))
	var inward := func(f: float, a: float) -> Vector3: return -Vector3(sin(f) * cos(a) / CROWN.x, cos(f) / CROWN.y, sin(f) * sin(a) / CROWN.x).normalized()
	for g in G:
		var base := b.v.size()
		var far := SCALE.y * 110.0
		var was: Vector3 = on.call(PI * 0.5, 0.0)
		var line := PackedVector3Array()
		var nr := PackedVector3Array()
		for i in 15:
			var f := lerpf(PI * 0.5, 0.11, i / 14.0)
			far += was.distance_to(on.call(f, 0.0))
			was = on.call(f, 0.0)
			for q in 7:
				var a := TAU * (g + q / 6.0) / G
				put.call(on.call(f, a), inward.call(f, a), Vector3(-sin(a), 0, cos(a)), Vector2((q / 6.0 - 0.5) * TAU / G * CROWN.x * sin(f) + SCALE.x * 23.0 * g, -far))
			line.append(on.call(f, TAU * g / G, 0.004))
			nr.append(inward.call(f, TAU * g / G))
		web.call(base, 15, 7)
		k.strap("gilt.2", line, nr, 0.013, 0.008)
	var round_ := PackedVector3Array()
	for j in 65:
		round_.append(c + Vector3(cos(TAU * j / 64.0), 0, sin(TAU * j / 64.0)) * (CROWN.x + 0.01))
	k.tube("gilt.2", round_, 0.034, 8)
	# its stars: one great one, and three rings that wind about it, the glass by turns
	var list: Array = []
	var glass := ["am", "aq", "sk", "ro", "go", "am", "sk", "ro"]
	for q: Array in [[0.0, 1, 0.42, 0.0], [0.47, 8, 0.150, 0.5], [0.80, 16, 0.125, 0.5], [1.12, 16, 0.100, 0.5]]:
		for i: int in range(int(q[1])):
			var a: float = TAU * (i * (G / float(q[1])) + float(q[3])) / G
			var hue: String = "wh" if float(q[0]) == 0.0 else glass[(i * (8 / mini(8, int(q[1]))) + int(float(q[0]) * 9.0)) % 8]
			var R: float = q[2]
			var nm := "deep_%s_%d" % [hue, roundi(R * 1000)]
			if not k.has_part(nm):
				var p := k.piece(nm)
				var l := Bath.star8(R)
				p.plate("lens." + ("gn" if hue == "wh" else hue), l, 0.030, {"pic": true, "metres": false})
				p.mould("gilt.2", l, Cd.prof_flat(0.0, 0.014 + R * 0.10, 0.046, 0.008), true)
			var n: Vector3 = inward.call(q[0], a)
			k.put(nm, Transform3D(Basis.looking_at(-n, Vector3.UP if absf(n.y) < 0.97 else Vector3.FORWARD), on.call(q[0], a)))
			list.append([on.call(q[0], a, 0.05), n, R, Bath.TINT[hue]])
	z.stars("Deep", list, {"mid": r["c"], "floor": 0.0, "n": 4, "ap": 6.4, "half": v2(4.4, 6.4), "turn": 0.0, "top": top + CROWN.y}, {"air": 0.19, "spot": 1.05, "breath": 0.11})
	z.area(c + Vector3(0, 1.5, 0), Vector3(0, -1, 0), 3.0, 3.0, Color(0.82, 0.96, 1.0), 1.5, 12.0, {"role": "day", "gi": 1.6, "fog": 0.7, "spec": 0.25})
	# (the box that carries the bounced light ends below its crown, as it ends at every roof: up there this stands in for it, and goes with the day)
	var air: ReflectionProbe = z.probe(c + Vector3(0, 1.25, 0), Vector3(5.6, 2.7, 5.6), {"box": false, "interior": true, "ambc": Color(0.74, 0.93, 0.87), "ambe": 0.5, "blend": 0.5, "k": 0.6, "off": Vector3(0, -1.2, 0)})
	z.tick(func(_dt: float) -> void:
		var now: Variant = z.host.get("daylight") if z.host != null else null
		air.ambient_color_energy = lerpf(0.035, 0.62, clampf(float((now as Dictionary).get("day", 1.0)) if now is Dictionary else 1.0, 0.0, 1.0)))
	Rooms.shade_top(z, r["poly"], top + 0.30)
	(z.sh as Cd).lathe_at("shade", SEA, PackedVector2Array([v2(CROWN.x + 0.7, top + 0.1), v2(CROWN.x + 0.6, top + CROWN.y * 0.7), v2(CROWN.x * 0.6, top + CROWN.y + 0.35), v2(0.0, top + CROWN.y + 0.6)]), 24)


## the chair on its crane: a post of bronze, an arm that leans out over the water and a stay that holds it back, and on a cord of silk a seat which one upholsterer after another has made
## softer, each over the last one's work. It hangs where it is wanted, a hand over the water; whoever turns the winch lets it down, and it comes up again by itself.
static func _jib(z: Node3D, c: Vector3) -> void:
	var k: Cd = z.k
	var at := Transform3D(Basis(Vector3.UP, -PI * 0.75), c + Vector3(2.35, 0.0, -2.35))      # (+x: toward the middle of the water)
	var far := 3.323
	k.push(at)
	k.lathe("basp", PackedVector2Array([v2(0.36, 0.0), v2(0.36, 0.09), v2(0.29, 0.15), v2(0.29, 0.21), v2(0.0, 0.21)]), 28)
	k.lathe("bron.v", PackedVector2Array([v2(0.17, 0.21), v2(0.15, 0.27), v2(0.095, 0.34), v2(0.080, 0.50), v2(0.074, 1.92), v2(0.066, 2.0), v2(0.058, 3.82), v2(0.0, 3.84)]), 20)
	for y: float in [0.56, 1.52, 1.98, 2.96, 3.66]:
		k.lathe("gilt.2", PackedVector2Array([v2(0.060, y - 0.040), v2(0.092, y - 0.022), v2(0.100, y), v2(0.092, y + 0.022), v2(0.060, y + 0.040)]), 20)
	k.lathe("gilt.2", PackedVector2Array([v2(0.058, 3.82), v2(0.085, 3.86), v2(0.040, 3.92), v2(0.062, 4.00), v2(0.030, 4.12), v2(0.0, 4.24)]), 16)
	var arm := PackedVector3Array()
	var thick := PackedFloat32Array()
	for j in 25:
		var t := j / 24.0
		arm.append(Vector3(0.05 + (far - 0.05) * t, 1.98 + 1.86 * sin(PI * 0.5 * pow(t, 0.86)) - 0.10 * smoothstep(0.86, 1.0, t), 0.0))
		thick.append(lerpf(0.050, 0.030, t))
	k.tube("bron.v", arm, thick, 12, true)
	for j: int in [6, 12, 18, 23]:
		var d := (arm[j + 1] - arm[j - 1]).normalized()
		k.push(Transform3D(Basis(Quaternion(Vector3.UP, d)), arm[j]))
		k.lathe("gilt.2", PackedVector2Array([v2(thick[j], -0.030), v2(thick[j] + 0.018, -0.012), v2(thick[j] + 0.018, 0.012), v2(thick[j], 0.030)]), 14)
		k.pop()
	k.tube("bron.v", PackedVector3Array([Vector3(0.05, 3.66, 0), arm[18] + Vector3(0, 0.05, 0)]), 0.013, 8)
	k.tube("bron.v", PackedVector3Array([Vector3(0.05, 2.96, 0), arm[10] + Vector3(0, 0.04, 0)]), 0.011, 8)
	k.lathe_z("gilt.2", arm[24] + Vector3(0.0, -0.045, -0.018), 0.062, 0.036, 18)
	# the winch: a drum, a toothed wheel, and the cord that goes from it over the post to the end of the arm
	k.bx("bron.v", 0.05, 1.00, -0.15, 0.20, 1.03, 0.15, 0.004)
	k.lathe_z("maho", Vector3(0.17, 1.14, -0.12), 0.066, 0.24, 18)
	k.put(k.wheel_part("gilt", 8), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.125), Vector3(0.17, 1.14, 0.135)))
	for s: float in [-1.0, 1.0]:
		k.bx("bron.v", 0.14, 1.03, s * 0.145 - 0.008, 0.20, 1.18, s * 0.145 + 0.008, 0.003)
	k.tube("sk.#6e1626", PackedVector3Array([Vector3(0.105, 1.15, 0.0), Vector3(0.098, 3.44, 0.0), Vector3(0.13, 3.50, 0.0), arm[17] + Vector3(0, 0.10, 0), arm[24] + Vector3(0.0, 0.020, 0.0)]), 0.009, 7)
	k.sol_cyl(Vector3.ZERO, 0.34, 1.9)
	k.pop()
	var handle := Cd.new()
	handle.tube("bron.m", PackedVector3Array([Vector3(0, 0, -0.01), Vector3(0, 0, 0.05), Vector3(0.0, 0.0, 0.055), Vector3(0.17, 0.0, 0.06), Vector3(0.18, 0.0, 0.065), Vector3(0.18, 0.0, 0.16)]), 0.011, 8, true)
	handle.lathe_z("maho", Vector3(0.18, 0.0, 0.07), 0.020, 0.10, 12)
	for q: String in handle.bufs:
		z.wants.append(q)
	var crank: Node3D = z.mover("BathCrank", handle, k.xf * at * Transform3D(Basis.IDENTITY, Vector3(0.17, 1.14, 0.17)), false)
	# the seat, and what it hangs by
	var up := Cd.new()
	up.bx("wal", -0.54, -0.045, -0.44, 0.54, 0.0, 0.42, 0.016)
	for s: float in [-1.0, 1.0]:
		up.tube("gilt.2", PackedVector3Array([Vector3(s * 0.55, -0.02, 0.44), Vector3(s * 0.55, -0.02, -0.46), Vector3(s * 0.55, 0.10, -0.55), Vector3(s * 0.54, 0.96, -0.70)]), 0.020, 8, true)
	var y := 0.0
	for q: Array in [["felt.w", 1.00, 0.84, 0.050, "felt.w"], ["wo.#6a5f4c", 1.03, 0.86, 0.060, "wo.#6a5f4c"], ["le.#3f2616", 1.06, 0.88, 0.075, "le.#3f2616"], ["br.purp", 1.08, 0.90, 0.120, "gilt.2"]]:
		up.put(Parts.cushion(up, q[0], q[1], q[2], q[3], q[4]), Transform3D(Basis.IDENTITY, Vector3(0, y, 0)))
		y += float(q[3]) * 0.80
	var back := 0.0
	for q: Array in [["wo.#6a5f4c", 0.98, 0.62, 0.060, "wo.#6a5f4c"], ["le.#3f2616", 1.00, 0.64, 0.070, "le.#3f2616"], ["br.purp", 1.02, 0.66, 0.110, "gilt.2"]]:
		up.put(Parts.cushion(up, q[0], q[1], q[2], q[3], q[4]), Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.17), Vector3(0, y + 0.31 - back * 0.1, -0.56 + back)))
		back += float(q[3]) * 0.80
	for s: float in [-1.0, 1.0]:
		up.put(Parts.bolster(up, "br.purp", 0.095, 0.74, "gilt.2"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.47, y + 0.02, 0.02)))
	const HOOK := 1.72
	for q: Vector3 in [Vector3(-0.55, -0.02, 0.42), Vector3(0.55, -0.02, 0.42), Vector3(-0.54, 0.95, -0.70), Vector3(0.54, 0.95, -0.70)]:
		up.tube("sk.#6e1626", PackedVector3Array([q, Vector3(q.x * 0.05, HOOK, 0.0)]), 0.010, 7)
	up.lathe("gilt.2", PackedVector2Array([v2(0.0, HOOK - 0.05), v2(0.045, HOOK - 0.03), v2(0.050, HOOK), v2(0.030, HOOK + 0.04), v2(0.0, HOOK + 0.06)]), 14)
	for q: String in up.bufs:
		z.wants.append(q)
	var over := k.xf * c
	var turn := Basis(Vector3.UP, PI * 0.31)      # (it looks at whoever comes in)
	var seat: Node3D = z.mover("BathSeat", up, Transform3D(turn, over + Vector3(0, 1.10, 0)), false)
	var cord := Cd.new()
	cord.tube("sk.#6e1626", PackedVector3Array([Vector3.ZERO, Vector3(0, -1, 0)]), 0.011, 7)
	z.wants.append("sk.#6e1626")
	var tip := over + Vector3(0, 3.70, 0)
	var line: Node3D = z.mover("BathCord", cord, Transform3D(Basis.IDENTITY, tip), false)
	var st := {"t": 1000.0}
	var place := func(low: float, a: float) -> void:
		var h := lerpf(1.10, 0.46, low)
		seat.transform = Transform3D(turn, over + Vector3(0, h, 0))
		line.transform = Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, tip.y - over.y - h - HOOK - 0.04, 1.0)), tip)
		crank.transform = k_turn(at, a)
	place.call(0.0, 0.0)
	z.tick(func(dt: float) -> void:
		if float(st["t"]) > 30.0:
			return
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		var low := smoothstep(0.0, 9.0, t) - smoothstep(16.0, 28.0, t)
		place.call(low, low * 21.0))
	z.thing({"id": "sultan.crane", "p": at * Vector3(0.25, 1.15, 0.2), "kind": "use", "reach": 2.6, "nodes": [seat, crank], "act": func() -> void:
		if float(st["t"]) > 30.0:
			st["t"] = 0.0})


static func k_turn(at: Transform3D, a: float) -> Transform3D:
	return at * Transform3D(Basis(Vector3.BACK, a), Vector3(0.17, 1.14, 0.17))
