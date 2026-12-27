extends RefCounted
## THE GUARD (second draft, 2026-12-24): *And all should cry, Beware! Beware!* They are called the Biwēr after their cry, and for a hundred and ninety years there has been nothing
## to beware of. They have not let it make a difference *(p)*: the drill is done at seven and at six, three times round, with lowered eyes, and has worn a hand's breadth into the
## ground; what stands in the middle of it is a square of long grass, which nobody has ever stepped on, and nobody knows why. In the barrack twenty-four beds lie behind felt, at the
## foot of each its armour, facing its neighbour across the fire. The last of them is made up every evening; the company has twenty-three men.
## Local axes: x east, z south, y 0 = the rooms' floor (world 1.4). The yard and the lane are open: their walls are the outsides of the houses (cd_shell_guard.gd).
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Gate := preload("res://citadel/cd_z_gate.gd")
const Arms := preload("res://citadel/cd_guard_arms.gd")
const Stable := preload("res://citadel/cd_guard_stable.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const House := preload("res://citadel/cd_house.gd")
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(0.90, 0.955, 1.0)
const EVE := {"role": "eve", "by": 0.0}
const YARD := -0.1                                   # the drill yard's floor
const C := Vector3(8.9, YARD, -8.0)                  # its middle
const SMOKE := [-25.6, -18.0, -10.4]                 # the three smoke holes over the fire: their z (x -11.5)
const MIDDLE := -11.5
const W := 0.85                                      # half a smoke hole
const BED := 1.22                                    # how far a bed comes out of the wall


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_yard(z)
	_barrack(z)
	Arms.build(z)
	Stable.build(z)
	z.bounce(Vector3(-11.5, 2.5, -18.0), Vector3(13.6, 6.2, 24.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(6.7, 3.6, -23.0), Vector3(21.2, 8.2, 14.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-2.0, 3.9, 9.0), Vector3(38.6, 9.0, 18.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("airs", [{"box": AABB(Vector3(-4.3, -1.0, -15.2), Vector3(31.0, 21.0, 14.5)), "out": true, "exp": 1.0, "fog": 0.4},
		{"box": AABB(Vector3(-32.0, -1.0, -14.6), Vector3(13.4, 21.0, 13.9)), "out": true, "exp": 1.0, "fog": 0.4},
		{"box": AABB(Vector3(-19.0, -1.0, -5.3), Vector3(14.8, 21.0, 4.5)), "out": true, "exp": 1.0, "fog": 0.4}])
	z.set_meta("start", [Vector3(23.6, 0.05, -8.0), 90.0])


# ------------------------------------------------------------------ the drill yard
static func _yard(z: Node3D) -> void:
	var k: Cd = z.k
	var c := v2(C.x, C.z)
	var P := Cd.rect2(-3.6, -14.6, 21.0, -1.4)
	k.sol_floor(P, YARD)
	for q: PackedVector2Array in Rooms.cut(P, [Cd.ring(96, 6.04, c)]):
		k.flat("brk", q, YARD, true)
	# the ground: beaten earth, and in it three rings where feet have gone; a hand's breadth deep, and as smooth as a bowl
	var ring := func(key: String, prof: Array) -> void:
		var l := PackedVector2Array()
		for q: Array in prof:
			l.append(v2(q[0], YARD + float(q[1])))
		k.lathe_at(key, c, l, 96)
	ring.call("cu.gy", [[6.06, 0.004], [5.78, 0.004]])
	var edge := 5.78
	for r: float in [4.85, 3.70, 2.55]:
		ring.call("lawn", [[edge, 0.0], [r + 0.48, 0.0]])
		ring.call("track", [[r + 0.50, 0.004], [r + 0.38, -0.012], [r + 0.22, -0.045], [r, -0.062], [r - 0.22, -0.045], [r - 0.38, -0.012], [r - 0.50, 0.004]])
		edge = r - 0.48
	ring.call("lawn", [[edge, 0.0], [1.40, 0.0]])
	z.grow().bed(["bent", "clover", "bent"], Cd.ring(48, 5.7, c), YARD, 0.20, {"drift": 0.8, "s": 0.8, "keep": func(x: float, w: float) -> bool:
		var d := v2(x, w).distance_to(c)
		return d < 1.05 or absf(d - 4.85) < 0.52 or absf(d - 3.70) < 0.52 or absf(d - 2.55) < 0.52})
	# the middle: four stones, and grass that has never been stepped on
	var sq := Cd.rect2(c.x - 1.0, c.y - 1.0, c.x + 1.0, c.y + 1.0)
	for q: PackedVector2Array in Rooms.cut(Cd.ring(96, 1.42, c), [sq]):
		k.flat("lawn", q, YARD, true)
	for e in 4:
		k.on_wall(sq[e], sq[(e + 1) % 4], c + (sq[e] + sq[(e + 1) % 4] - c * 2.0) * 3.0, YARD)
		k.sb("cu.gy", -0.10, 0.0, -0.14, 2.02, 0.17 + 0.012 * (e % 3), 0.06, 0.03)
		k.pop()
	k.flat("moss", sq, YARD + 0.05, true)
	z.grow().bed(["themeda", "tussock", "stipa.go", "tussock", "themeda"], Cd.inset(sq, 0.12), YARD + 0.05, 0.20, {"drift": 0.5, "s": 1.05})
	z.grow().bed(["poppy", "daisy"], Cd.inset(sq, 0.3), YARD + 0.05, 0.62, {"drift": 1.0, "s": 0.95})
	k.sol_cyl(C, 1.15, 0.9)
	# sixteen poles with horses' tails; the oldest is white
	for j in 16:
		var x: float = [-2.3, 0.3, 2.9, 5.5, 12.3, 14.9, 17.5, 20.1][j % 8]
		var p := Vector3(x, YARD, -13.95 if j < 8 else -2.05)
		k.put(Gate.hair(k, j % 3, 5.6, ["hair.cr", "hair.sf", "hair", "hair.bl", "hair.gr", "hair.cr", "hair.sf", "hairw", "hair.bl", "hair.gr", "hair", "hair.sf", "hair.cr", "hair.gr", "hair.bl", "hair.sf"][j]), Transform3D(Basis(Vector3.UP, 0.4 * sin(j * 1.9)), p))
		k.sol_cyl(p, 0.16, 5.4)
	# THE LIZARDMEN'S STONE, from the fortress by Kold-Lod: with its face to the wall, a hand from it, so that one can see that there is writing and cannot read it
	k.put(House.lizard(k), Transform3D(Basis(Vector3.UP, PI), Vector3(1.6, YARD, -2.10)))
	k.put(House.scratches(k), Transform3D(Basis(Vector3.UP, PI), Vector3(1.6, YARD, -2.10)))
	z.thing({"id": "guard.lizard", "p": Vector3(1.6, YARD + 1.45, -2.0), "kind": "look", "reach": 3.0})
	# three butts of plaited straw in timber frames
	for j in 3:
		var x := 13.6 + 2.6 * j
		k.put(_butt(k), Transform3D(Basis(Vector3.UP, PI), Vector3(x, YARD, -2.75)))
		k.sol_box(x - 0.75, YARD, -3.0, x + 0.75, YARD + 1.9, -2.4)
	var rng := RandomNumberGenerator.new()
	rng.seed = 190
	for i in 21:
		var a := rng.randf() * TAU
		var d := 0.36 * sqrt(rng.randf()) + (0.14 if i % 7 == 0 else 0.0)
		var way := Vector3(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.12, 0.02), 1.0).normalized()
		k.put(_arrow(k, i % 2), Transform3D(Basis.looking_at(way, Vector3.UP), Vector3(13.6 + 2.6 * (i % 3) + cos(a) * d, YARD + 1.30 + sin(a) * d, -2.92)))
	# the drum that calls them, under a roof of its own
	var D := Vector3(-2.3, YARD, -6.5)
	k.put(_kettle(k), Transform3D(Basis(Vector3.UP, 0.3), D + Vector3(0, 0.18, 0)))
	k.push(Transform3D(Basis.IDENTITY, D))
	k.sb("cu.gy", -1.12, 0.0, -1.12, 1.12, 0.18, 1.12, 0.03, "b")
	for q: Array in [[-0.86, -0.86], [0.86, -0.86], [0.86, 0.86], [-0.86, 0.86]]:
		k.sb("cu.gy", float(q[0]) - 0.15, 0.17, float(q[1]) - 0.15, float(q[0]) + 0.15, 0.34, float(q[1]) + 0.15, 0.03, "b")
		k.bx("lq.cr", float(q[0]) - 0.075, 0.33, float(q[1]) - 0.075, float(q[0]) + 0.075, 2.62, float(q[1]) + 0.075, 0.012, "b")
		k.sol_cyl(Vector3(q[0], 0.0, q[1]), 0.12, 2.6)
	for e in 4:
		k.push(Transform3D(Basis(Vector3.UP, e * PI * 0.5), Vector3.ZERO))
		k.bx("pt.bl", -1.16, 2.46, 0.80, 1.16, 2.64, 0.92, 0.012)
		for s: float in [-1.0, 1.0]:
			k.tube("beam", PackedVector3Array([Vector3(s * 0.84, 1.98, 0.86), Vector3(s * 0.42, 2.47, 0.86)]), 0.036, 6, true)
		k.pop()
	Shell.hipped(k, "rf.tq", Vector3(0, 2.62, 0), 1.42, 1.42, 0.86, {"under": "pt.oc", "gold": "cu.bk", "lift": 0.10, "shut": true})
	k.pop()
	k.sol_cyl(D, 0.62, 1.1)
	for q: Array in [[3.4, -14.25], [15.6, -14.25]]:      # two benches of stone
		k.push(Transform3D(Basis.IDENTITY, Vector3(q[0], YARD, q[1])))
		k.sb("cu.gy", -1.3, 0.38, -0.22, 1.3, 0.47, 0.22, 0.02)
		for s: float in [-1.0, 1.0]:
			k.sb("cu.gy", s * 1.0 - 0.13, 0.0, -0.17, s * 1.0 + 0.13, 0.38, 0.17, 0.02, "b")
		k.sol_box(-1.3, 0.0, -0.22, 1.3, 0.47, 0.22)
		k.pop()
	for q: Array in [[20.6, -11.7, PI * -0.5], [20.6, -4.3, PI * -0.5]]:
		k.put(_rack(k), Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], YARD, q[1])))
		k.sol_box(float(q[0]) - 0.22, YARD, float(q[1]) - 0.95, float(q[0]) + 0.22, YARD + 1.9, float(q[1]) + 0.95)
	for q: Array in [[-3.1, -1.95], [20.5, -14.1], [-3.1, -14.1]]:
		Garden.lamp(z, Vector3(q[0], YARD, q[1]), 2.7, "g.amber", "iron", 4.2, 15.0, WARM)
	# where one comes in from the forest
	var G := PackedVector2Array([v2(21.0, -9.6), v2(26.4, -9.6), v2(26.4, -6.4), v2(21.0, -6.4)])
	var rise := func(x: float) -> float: return lerpf(YARD, -0.56, smoothstep(21.0, 26.4, x))
	var rows: Array = []
	for j in 7:
		var w := -9.6 + 3.2 * j / 6.0
		var row := PackedVector3Array()
		for i in 13:
			var x := lerpf(21.0, 26.4, i / 12.0)
			row.append(Vector3(x, rise.call(x), w))
		rows.append(row)
	k.sheet("cu.sl", rows, false, -1.0)
	for q: Array in [[20.9, 23.7], [23.7, 26.6]]:
		var pts := PackedVector3Array()
		for x: float in q:
			for w: float in [G[0].y, G[2].y]:
				pts.append(Vector3(x, float(rise.call(x)) + 0.005, w))
				pts.append(Vector3(x, -1.4, w))
		k.sol_hull(pts)
	z.thing({"id": "guard.ring", "p": C + Vector3(3.4, 0.2, 0), "kind": "look", "reach": 3.4})
	z.thing({"id": "guard.grass", "p": C + Vector3(1.2, 0.5, 0), "kind": "look", "reach": 2.6})
	z.thing({"id": "guard.tails", "p": Vector3(20.1, 3.6, -13.9), "kind": "look", "reach": 7.0})
	z.thing({"id": "guard.butts", "p": Vector3(16.2, 1.3, -2.9), "kind": "look", "reach": 5.0})
	z.thing({"id": "guard.bench", "p": Vector3(3.4, 0.4, -14.2), "kind": "sit", "reach": 2.2})
	z.thing({"id": "guard.drum", "p": D + Vector3(0, 0.9, 0), "kind": "use", "reach": 2.4})
	z.use(D + Vector3(0, 1.0, 0), "Strike the drum", func() -> bool:
		z.host.sound("drum_low", z.to_global(D + Vector3(0, 1.0, 0)), 0.0)
		return true, {"reach": 2.4, "sub": "somebody will come"})


static func _butt(k: Cd) -> String:
	var nm := "butt"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 80.0)
	# nothing painted on it: one sees where to shoot by where the straw is gone
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.30, 0.0)))
	p.lathe("plait.o", PackedVector2Array([v2(0.0, 0.0), v2(0.62, 0.0), v2(0.635, 0.05), v2(0.635, 0.15), v2(0.62, 0.20), v2(0.40, 0.205), v2(0.26, 0.190), v2(0.17, 0.165)]), 40)
	p.lathe("straw.k", PackedVector2Array([v2(0.17, 0.165), v2(0.10, 0.130), v2(0.0, 0.112)]), 24)
	p.pop()
	for s: float in [-1.0, 1.0]:
		p.tube("beam", PackedVector3Array([Vector3(s * 0.74, 0.0, 0.16), Vector3(s * 0.58, 2.06, -0.04)]), 0.042, 8, true)
	p.tube("beam", PackedVector3Array([Vector3(0, 0.0, -0.75), Vector3(0, 1.96, -0.06)]), 0.040, 8, true)
	for y: float in [0.62, 1.95]:
		p.tube("beam", PackedVector3Array([Vector3(-0.72, y, 0.09 if y < 1.0 else -0.03), Vector3(0.72, y, 0.09 if y < 1.0 else -0.03)]), 0.034, 8, true)
	return nm


## an arrow, its point at the origin and in the wall, its feathers toward +z
static func _arrow(k: Cd, j: int) -> String:
	var nm := "arrow_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.tube("wood", PackedVector3Array([Vector3(0, 0, -0.03), Vector3(0, 0, 0.74)]), 0.0048, 6, true)
	for i in 3:
		p.push(Transform3D(Basis(Vector3.BACK, TAU * i / 3.0), Vector3.ZERO))
		for s: float in [-1.0, 1.0]:
			p.quad("mu.br" if j == 0 else "mu.cm", Vector3(0, 0.004, 0.56), Vector3(0, 0.030, 0.62), Vector3(0, 0.034, 0.73), Vector3(0, 0.004, 0.73), Vector3(s, 0, 0))
		p.pop()
	return nm


static func _kettle(k: Cd) -> String:
	var nm := "kettle_drum"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.lathe("bron", PackedVector2Array([v2(0.0, 0.20), v2(0.22, 0.22), v2(0.44, 0.38), v2(0.555, 0.62), v2(0.575, 0.86)]), 40)
	p.lathe("brass", PackedVector2Array([v2(0.575, 0.85), v2(0.605, 0.86), v2(0.605, 0.92), v2(0.56, 0.935)]), 40)
	p.lathe("hide.#b9a582", PackedVector2Array([v2(0.57, 0.925), v2(0.0, 0.93)]), 40)
	p.lathe("hide.#8d7656", PackedVector2Array([v2(0.16, 0.9335), v2(0.0, 0.934)]), 24)
	for i in 8:
		var a := TAU * i / 8.0
		p.tube("rope", PackedVector3Array([Vector3(cos(a) * 0.60, 0.88, sin(a) * 0.60), Vector3(cos(a + 0.2) * 0.56, 0.58, sin(a + 0.2) * 0.56), Vector3(cos(a + 0.4) * 0.30, 0.27, sin(a + 0.4) * 0.30)]), 0.009, 5)
		p.ball("brass", Vector3(cos(a) * 0.61, 0.89, sin(a) * 0.61), 0.022, 8)
	for i in 3:
		var a := TAU * i / 3.0
		p.tube("iron", PackedVector3Array([Vector3(cos(a) * 0.56, 0.0, sin(a) * 0.56), Vector3(cos(a) * 0.30, 0.26, sin(a) * 0.30)]), 0.035, 8, true)
	for s: float in [-1.0, 1.0]:
		p.tube("wal", PackedVector3Array([Vector3(s * 0.12, 0.945, 0.30), Vector3(s * 0.05, 0.955, -0.12)]), 0.011, 6, true)
		p.ball("wo.br", Vector3(s * 0.05, 0.965, -0.14), 0.034, 9)
	return nm


# ------------------------------------------------------------------ the barrack
static func _barrack(z: Node3D) -> void:
	var k: Cd = z.k
	var P := Cd.rect2(-18.0, -30.0, -5.0, -6.0)
	var holes: Array = []
	for w: float in SMOKE:
		holes.append(Cd.rect2(MIDDLE - W, w - W, MIDDLE + W, w + W))
	var r := Rooms.dress(z, "guard.barrack", {
		"bands": [[0.0, 0.30, "cu.bk", 0.02], [0.30, 99.0, "pt.#574a3a"]],
		"door": {"o": {"head": "flat", "orders": [[0.16, -0.05, "beam"], [0.05, 0.04, "bron"]], "rev": "beam", "sill": "cu.bk"}},
		"ceil": {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "beam.k", "board": "beam.k", "gap": 1.9, "h": 0.36, "w": 0.26, "wells": holes}}, {})
	# the fire: a trench down the middle, as long as the room is comfortable
	var T := Cd.rect2(MIDDLE - 0.62, -26.6, MIDDLE + 0.62, -9.4)
	for q: PackedVector2Array in Rooms.cut(P, [Cd.inset(T, -0.34)]):
		k.flat("scrub.d", q, 0.0, true)
	k.sol_floor(P, 0.0)
	k.band("cu.gy", Cd.inset(T, -0.34), T, 0.15, true)
	k.prism("cu.gy", Cd.inset(T, -0.34), -0.02, 0.15, {"top": false, "bot": false})
	for e in 4:
		k.on_wall(T[e], T[(e + 1) % 4], v2(MIDDLE, -18.0), 0.0)
		k.quad("cu.bk", Vector3(0, -0.24, 0), Vector3(T[e].distance_to(T[(e + 1) % 4]), -0.24, 0), Vector3(T[e].distance_to(T[(e + 1) % 4]), 0.15, 0), Vector3(0, 0.15, 0), Vector3.BACK)
		k.pop()
	k.sol_box(T[0].x - 0.34, 0.0, T[0].y - 0.34, T[2].x + 0.34, 0.16, T[2].y + 0.34)
	var rng := RandomNumberGenerator.new()
	rng.seed = 24
	var rows: Array = []
	for j in 60:      # ash, heaped where there is fire under it
		var zz := lerpf(T[0].y, T[2].y, j / 59.0)
		var row := PackedVector3Array()
		var heap := 0.0
		for w: float in SMOKE:
			heap = maxf(heap, exp(-pow((zz - w) / 1.1, 2.0)))
		for i in 9:
			var x := lerpf(T[0].x, T[2].x, i / 8.0)
			row.append(Vector3(x, -0.20 + 0.15 * heap * cos((i / 4.0 - 1.0) * PI * 0.5) + 0.022 * sin(zz * 5.1 + i * 1.7) + 0.012 * sin(zz * 13.0 - i * 2.9), zz))
		rows.append(row)
	k.sheet("ashe", rows, false, -1.0)
	for w: float in SMOKE:
		for i in 34:      # what glows, and what will
			var a := rng.randf() * TAU
			var d := 0.62 * sqrt(rng.randf())
			var q := Vector3(MIDDLE + cos(a) * d * 0.62, -0.065 + rng.randf_range(-0.02, 0.03) - 0.10 * d * d, w + sin(a) * d * 1.3)
			k.push(Transform3D(Basis(Vector3(rng.randf(), rng.randf(), rng.randf()).normalized(), rng.randf() * 3.0), q))
			var s := rng.randf_range(0.022, 0.055)
			k.bx("g.ember" if d < 0.40 and i % 3 else "cu.bk", -s, -s * 0.6, -s * 0.7, s, s * 0.6, s * 0.7, 0.0)
			k.pop()
		for i in 3:      # three logs, their ends in it
			var a := TAU * i / 3.0 + 0.5
			var l := PackedVector3Array()
			var th: Array = []
			for q in 8:      # (split and burnt: no two hands of it are of one thickness, and the end that lies in the fire is coal)
				var t := q / 7.0
				l.append(Vector3(MIDDLE + cos(a) * lerpf(0.06, 0.46, t) + rng.randf_range(-0.007, 0.007), lerpf(0.0, 0.10, t) + rng.randf_range(-0.006, 0.006), w + sin(a) * lerpf(0.14, 0.99, t)))
				th.append(lerpf(0.030, 0.058, smoothstep(0.0, 0.45, t)) * rng.randf_range(0.86, 1.12))
			k.tube("cu.bk", l.slice(0, 5), th.slice(0, 5), 7, true)
			k.tube("gnarl.d", l.slice(4), th.slice(4), 9, true)
		z.omni(Vector3(MIDDLE, 0.42, w), Color(1.0, 0.50, 0.21), 2.1, 9.5, {"gi": 1.7, "fog": 0.8, "flick": 0.35})
		# its kettle, on a chain from the roof
		k.tube("iron", PackedVector3Array([Vector3(MIDDLE - 1.0, 4.52, w + 0.30), Vector3(MIDDLE + 1.0, 4.52, w + 0.30)]), 0.022, 7, true)
		k.tube("iron", PackedVector3Array([Vector3(MIDDLE, 4.52, w + 0.30), Vector3(MIDDLE, 1.16, w + 0.30)]), 0.009, 6)
		k.push(Transform3D(Basis.IDENTITY, Vector3(MIDDLE, 0.72, w + 0.30)))
		k.lathe("iron", PackedVector2Array([v2(0.0, -0.02), v2(0.15, 0.0), v2(0.22, 0.09), v2(0.215, 0.20), v2(0.15, 0.27), v2(0.17, 0.295), v2(0.13, 0.30), v2(0.05, 0.33), v2(0.02, 0.36), v2(0.0, 0.36)]), 24)
		k.tube("iron", PackedVector3Array([Vector3(-0.19, 0.24, 0), Vector3(-0.13, 0.40, 0), Vector3(0, 0.46, 0), Vector3(0.13, 0.40, 0), Vector3(0.19, 0.24, 0)]), 0.008, 6)
		k.pop()
		# and the hole it smokes from
		_smoke(z, k, w)
	_beds(z, k, r, rng)
	_ends(z, k, r)
	for q: Array in [[MIDDLE, -28.2], [MIDDLE, -7.7]]:
		Sets.hung(z, r, "glass", float(q[0]) - (r["c"] as Vector2).x, float(q[1]) - (r["c"] as Vector2).y, 4.6, 1.6, 1.7, 11.0, {"s": 0.8, "glow": "g.amber", "key": "iron", "gi": 1.5, "fog": 0.5})
	z.probe(Vector3(MIDDLE, 2.3, -24.0), Vector3(13.4, 5.6, 12.4), {"interior": true, "box": true})
	z.probe(Vector3(MIDDLE, 2.3, -12.0), Vector3(13.4, 5.6, 12.4), {"interior": true, "box": true})
	z.dust(Vector3(MIDDLE, 2.6, -18.0), Vector3(6.0, 4.0, 20.0), 170, Color(1.0, 0.90, 0.76), 0.008)
	z.thing({"id": "guard.fire", "p": Vector3(MIDDLE + 0.9, 0.3, -18.0), "kind": "look", "reach": 2.8})
	z.thing({"id": "guard.armour", "p": Vector3(-15.6, 1.3, -17.0), "kind": "look", "reach": 2.6})
	z.thing({"id": "guard.last", "p": Vector3(MIDDLE, 1.2, -28.6), "kind": "look", "reach": 3.0})


## eight staves of ash, for the drill: worn thin where the hands go
static func _rack(k: Cd) -> String:
	if k.has_part("guard_rack"):
		return "guard_rack"
	var p := k.piece("guard_rack", 90.0)
	for s: float in [-0.88, 0.88]:
		p.bx("beam.k", s - 0.05, 0.0, -0.06, s + 0.05, 1.62, 0.04, 0.008, "b")
		p.bx("beam.k", s - 0.06, 0.0, -0.24, s + 0.06, 0.09, 0.26, 0.01, "b")
	p.bx("beam.k", -0.94, 1.30, -0.05, 0.94, 1.39, 0.03, 0.006)
	p.bx("beam.k", -0.88, 0.14, -0.02, 0.88, 0.20, 0.20, 0.006)
	for i in 8:
		if i == 5:      # (one is out)
			continue
		var x := -0.70 + 0.20 * i
		p.tube("floorw", PackedVector3Array([Vector3(x, 0.20, 0.12), Vector3(x + 0.004, 0.95, 0.092), Vector3(x + 0.01, 1.35, 0.058), Vector3(x + 0.015, 2.12 + 0.03 * (i % 3), 0.02)]), [0.020, 0.016, 0.017, 0.019], 8, true)
		p.bx("iron", x - 0.03, 1.33, 0.03, x - 0.022, 1.36, 0.10, 0.0)
		p.bx("iron", x + 0.040, 1.33, 0.03, x + 0.048, 1.36, 0.10, 0.0)
	return "guard_rack"


## a smoke hole: a shaft of black boards through the roof, open under its little roof on all sides
static func _smoke(z: Node3D, k: Cd, w: float) -> void:
	var h := Cd.rect2(MIDDLE - W, w - W, MIDDLE + W, w + W)
	for e in 4:
		k.on_wall(h[e], h[(e + 1) % 4], v2(MIDDLE, w), 0.0)
		k.quad("beam.k", Vector3(0, 4.6, 0), Vector3(2.0 * W, 4.6, 0), Vector3(2.0 * W, 6.55, 0), Vector3(0, 6.55, 0), Vector3.BACK)
		k.pop()
	k.flat("beam.k", Cd.inset(h, -0.3), 7.34, false)
	var way := Vector3(0.0, -0.93, 0.37)
	z.area(Vector3(MIDDLE, 6.5, w - 0.1), way, 1.5, 1.5, DAY, 5.0, 9.0, {"role": "day", "gi": 1.6, "fog": 0.8, "name": "Smoke"})
	z.beam("Shaft%d" % int(-w), Transform3D(Basis.looking_at(-way, Vector3.BACK), Vector3(MIDDLE, 6.2, w - 0.2)), 1.35, 1.3, 6.2, 1.5, {"k": 0.05, "dust": 0.9, "col": DAY, "round": false})


## the beds: a wall of dark wood with a felt before every hole in it, the armour at its foot, and along the wall over them the horses' tails that are not on duty
static func _beds(z: Node3D, k: Cd, r: Dictionary, rng: RandomNumberGenerator) -> void:
	for e: int in [3, 1]:
		var sg := 1.0 if e == 1 else -1.0      # (the wall's x runs south on the east side and north on the west)
		var at: Array = []
		for i in 12:
			at.append(-28.45 + 1.9 * i if e == 3 else -29.05 + 1.9 * i if i < 10 else -7.45)
		if e == 1:      # (where the door is there is no bed)
			at.pop_back()
		Sets.on(z, r, e, func(L: float) -> void:
			for i in at.size():
				var a := Vector3((float(at[i]) + 18.0) * sg, 0, 0)
				k.put(_box(k), Transform3D(Basis.IDENTITY, a))
				var how := rng.randi() % 6
				k.put(_felt(k, 0 if how < 4 else how - 3), Transform3D(Basis.IDENTITY, a + Vector3(0, 0, BED - 0.10)))
				z.bed(a + Vector3(0.0, 0.62, 0.53), Vector3.RIGHT, {"shut": how < 4})
				k.put(Regalia.armour(k, "bk", "bron"), Transform3D(Basis(Vector3.UP, 0.06 * sin(i * 2.7 + e)), a + Vector3(0.95 * sg if i < at.size() - 1 else 0.5 * sg, 0, BED + 0.92)))
				if how % 2 == 1:
					k.put(_roll(k), Transform3D(Basis.IDENTITY, a + Vector3(0.3, 2.42, 0.55)))
			k.tube("iron", PackedVector3Array([Vector3(-L * 0.5 + 0.2, 4.36, 0.24), Vector3(L * 0.5 - 0.2, 4.36, 0.24)]), 0.012, 6, true)
			for i in 52:
				k.put(Arms._hank(k, "bk"), Transform3D(Basis(Vector3.UP, i * 1.9).scaled(Vector3(1.15, 0.92 + 0.08 * sin(i * 2.1), 1.15)), Vector3(-L * 0.5 + 0.5 + (L - 1.0) * i / 51.0, 4.32, 0.24))))
	for q: Array in [[-18.0, 1.0, -29.4, -6.6], [-5.0, -1.0, -30.0, -11.0], [-5.0, -1.0, -8.4, -6.5]]:      # what one walks against: the beds, and before them the armours
		var x: float = q[0]
		var o: float = q[1]
		k.sol_box(minf(x, x + o * (BED + 0.46)), 0.0, q[2], maxf(x, x + o * (BED + 0.46)), 2.4, q[3])
		k.sol_box(minf(x, x + o * (BED + 1.18)), 0.0, float(q[2]) + 0.6, maxf(x, x + o * (BED + 1.18)), 1.5, float(q[3]) + (0.3 if float(q[3]) > -7.0 else 0.0))


## one bed's front, 1.9 m broad, x along the wall, z out of it
static func _box(k: Cd) -> String:
	var nm := "boxbed"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var F := BED
	for s: float in [-1.0, 1.0]:
		p.bx("wal", minf(s * 0.95, s * 0.92), 0.0, 0.0, maxf(s * 0.95, s * 0.92), 2.36, F, 0.0, "tb")
		p.bx("wal", minf(s * 0.95, s * 0.81), 0.0, F - 0.02, maxf(s * 0.95, s * 0.81), 2.36, F + 0.05, 0.01, "b")
	p.bx("wal", -0.92, 0.0, F - 0.10, 0.92, 0.50, F, 0.0, "bew")
	p.bx("wal", -0.92, 1.96, F - 0.10, 0.92, 2.36, F, 0.0, "tew")
	p.bx("smok.w", -0.74, 2.04, F - 0.01, 0.74, 2.28, F + 0.022, 0.008, "n")
	p.bx("wal", -0.95, 2.36, 0.0, 0.95, 2.42, F + 0.12, 0.012, "nbew")
	p.flat("wal", Cd.rect2(-0.95, 0.0, 0.95, F + 0.10), 2.355, false)
	p.quad("beam", Vector3(-0.92, 0.5, 0.012), Vector3(0.92, 0.5, 0.012), Vector3(0.92, 1.96, 0.012), Vector3(-0.92, 1.96, 0.012), Vector3.BACK)
	# mattress, blanket folded to the width of a hand and a half, a hard round pillow
	p.sb("wo.br", -0.87, 0.44, 0.02, 0.87, 0.62, F - 0.11, 0.05, "b")
	p.sb("wo.gy", 0.36, 0.60, 0.10, 0.82, 0.76, F - 0.22, 0.035, "b")
	p.put_flat(Parts.pillow(k, "mu.cm", 0.60, 0.30, 0.10), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.72, 0.612, 0.53)), k)
	# the step before it, which is his chest
	p.sb("wal", -0.91, 0.0, F, 0.91, 0.40, F + 0.44, 0.015, "bn")
	for s: float in [-1.0, 1.0]:
		p.bx("iron", s * 0.62 - 0.03, 0.10, F + 0.435, s * 0.62 + 0.03, 0.402, F + 0.452, 0.004, "bn")
	p.bx("iron", -0.055, 0.22, F + 0.435, 0.055, 0.34, F + 0.455, 0.006, "n")
	return nm


## the felt before a bed: drawn, half open, thrown back
static func _felt(k: Cd, how: int, key := "wo.ma") -> String:
	var nm := "felt_%d_%s" % [how, key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var w: float = [1.68, 1.00, 0.40][how]
	var n: int = [10, 9, 7][how]
	var deep: float = [0.026, 0.040, 0.052][how]
	p.tube("iron", PackedVector3Array([Vector3(-0.84, 1.915, 0.03), Vector3(0.84, 1.915, 0.03)]), 0.010, 6)
	Parts.cloth(p, key, w, 1.42, n * 8, 8, func(u: float, v: float) -> Vector3:
		return Vector3(-0.84 + w * u + 0.02 * v * sin(u * 9.0), 1.90 - 1.44 * v, 0.03 + deep * sin(u * n * TAU) * (0.55 + 0.45 * v) + 0.02 * v), true, true)
	return nm


static func _roll(k: Cd) -> String:
	var nm := "bedroll"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.tube("wo.gy", PackedVector3Array([Vector3(-0.42, 0.14, 0), Vector3(0.42, 0.14, 0)]), 0.14, 16, true)
	for s: float in [-0.24, 0.24]:
		p.tube("leath", PackedVector3Array([Vector3(s - 0.015, 0.14, 0), Vector3(s + 0.015, 0.14, 0)]), 0.146, 16, true)
	return nm


## the two ends of the room. North: the twenty-fourth bed, on a step, its felt white. South: the table, the cups, and the board that says who is on the wall
static func _ends(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 0, func(_L: float) -> void:
		k.sb("cu.gy", -1.5, 0.0, 0.0, 1.5, 0.14, BED + 0.85, 0.02, "b")
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.14, 0)))
		k.put(_box(k), Transform3D.IDENTITY)
		k.put(_felt(k, 1, "wo.wh"), Transform3D(Basis.IDENTITY, Vector3(0, 0, BED - 0.10)))
		z.bed(Vector3(0.0, 0.62, 0.53), Vector3.RIGHT, {"first": true})
		k.pop()
		for s: float in [-1.0, 1.0]:
			k.put(Gate.hair(k, 0, 3.6, "hairw"), Transform3D(Basis(Vector3.UP, 0.8 * s), Vector3(s * 1.95, 0, 0.42))))
	k.sol_box(MIDDLE - 1.05, 0.0, -30.0, MIDDLE + 1.05, 2.4, -28.3)
	k.sol_box(MIDDLE - 1.5, 0.0, -30.0, MIDDLE + 1.5, 0.14, -27.93)
	Sets.on(z, r, 2, func(_L: float) -> void:
		k.sb("beam", -2.1, 1.30, 0.0, 2.1, 1.36, 0.24, 0.01, "n")
		for i in 24:      # as many cups; one is upside down
			var p := Vector3(-1.95 + 3.9 * i / 23.0, 1.36, 0.12)
			var up := Basis.IDENTITY if i != 20 else Basis(Vector3.RIGHT, PI)
			k.push(Transform3D(up, p if i != 20 else p + Vector3(0, 0.072, 0)))
			k.lathe("copr", PackedVector2Array([v2(0.026, 0.0), v2(0.036, 0.03), v2(0.041, 0.072), v2(0.038, 0.072), v2(0.032, 0.030), v2(0.0, 0.012)]), 14)
			k.pop()
		# the board: a peg to a man, a tag of horn on it when he is on the wall
		k.sb("wal", -1.15, 1.72, 0.0, 1.15, 2.62, 0.05, 0.012, "n")
		for i in 24:
			var c := Vector3(-0.99 + 0.18 * (i % 12), 2.42 - 0.40 * (i / 12), 0.05)
			k.lathe_z("bron", c, 0.012, 0.045, 8)
			if i % 3 != 1 and i != 20:
				k.plate("alab", PackedVector2Array([v2(c.x - 0.035, c.y - 0.20), v2(c.x + 0.035, c.y - 0.20), v2(c.x + 0.030, c.y - 0.02), v2(c.x, c.y + 0.02), v2(c.x - 0.030, c.y - 0.02)]), 0.078, {"back": true})
		)
	z.prop("xanadu_common_table", Vector3(MIDDLE, 0.0, -7.7), 0.0)
	z.prop("xanadu_common_bench", Vector3(MIDDLE, 0.0, -8.6), 0.0)
	# the book that has to be signed on the last day of every year; and what one signs with
	z.mats.call("like", "nobody.a", "page.c", {"size": Vector2(0.20, 0.28), "edge": Vector4(0.022, 0.030, 0.018, 0.030), "pitch": 0.0150, "high": 0.0105, "written": 0.34, "fresh": 40.0})
	z.mats.call("like", "nobody.b", "page.b", {"size": Vector2(0.20, 0.28), "edge": Vector4(0.020, 0.024, 0.020, 0.026), "pitch": 0.0130, "high": 0.0092, "written": 0.78, "fresh": 40.0})
	k.put(House.book(k, "nobody_book", 0.20, 0.28, Vector2(0.016, 0.022), ["nobody.a", "nobody.b"], "le.#2f2119"), Transform3D(Basis(Vector3.UP, PI + 0.14), Vector3(MIDDLE + 0.42, 0.799, -7.72)))
	z.thing({"id": "guard.ninth", "p": Vector3(MIDDLE + 0.42, 0.95, -7.72), "kind": "read", "reach": 2.0})
	_table(z, k, Vector3(MIDDLE, 0.7985, -7.7))
	z.thing({"id": "guard.watch", "p": Vector3(MIDDLE, 2.1, -6.1), "kind": "read", "reach": 2.8})
	z.thing({"id": "guard.cups", "p": Vector3(MIDDLE + 1.4, 1.4, -6.1), "kind": "look", "reach": 2.4})


## what lies on the barrack's table when the watch has gone out: a lamp of brass, the ink and the pen for the book; half a loaf with the knife in the board, an onion cut in two; a strap that somebody
## is sewing, with the awl still in it
static func _table(z: Node3D, k: Cd, o: Vector3) -> void:
	if not k.has_part("watch_table"):
		var p := k.piece("watch_table", 26.0)
		# the lamp: a shallow cup with a beak, on a foot
		p.push(Transform3D(Basis(Vector3.UP, 0.5), Vector3(0.12, 0.0, 0.17)))
		p.lathe("brass", PackedVector2Array([v2(0.0, 0.0), v2(0.058, 0.0), v2(0.060, 0.006), v2(0.026, 0.020), v2(0.014, 0.050), v2(0.019, 0.066), v2(0.013, 0.084), v2(0.020, 0.150), v2(0.048, 0.166), v2(0.062, 0.186), v2(0.058, 0.188), v2(0.040, 0.176), v2(0.0, 0.174)]), 24)
		p.tube("brass", PackedVector3Array([Vector3(0.050, 0.180, 0.0), Vector3(0.082, 0.188, 0.0), Vector3(0.100, 0.200, 0.0)]), [0.018, 0.012, 0.009], 10)
		p.tube("wick", PackedVector3Array([Vector3(0.088, 0.194, 0.0), Vector3(0.106, 0.206, 0.0)]), 0.0042, 6, true)
		p.lathe("li.honey", PackedVector2Array([v2(0.0, 0.180), v2(0.052, 0.180)]), 20)
		p.pop()
		# the ink: a stone with a hollow, and a reed across it
		p.push(Transform3D(Basis(Vector3.UP, -0.35), Vector3(0.70, 0.0, 0.10)))
		p.lathe("basp", PackedVector2Array([v2(0.0, 0.0), v2(0.040, 0.0), v2(0.044, 0.008), v2(0.042, 0.030), v2(0.034, 0.034), v2(0.026, 0.026), v2(0.0, 0.020)]), 20)
		p.lathe("obs", PackedVector2Array([v2(0.0, 0.0255), v2(0.027, 0.0255)]), 16)
		p.tube("reedm", PackedVector3Array([Vector3(-0.115, 0.004, 0.012), Vector3(-0.02, 0.038, 0.004), Vector3(0.062, 0.067, -0.004)]), [0.0022, 0.0042, 0.0044], 7, true)
		p.pop()
		# the board, the loaf, the knife, the onion
		p.push(Transform3D(Basis(Vector3.UP, 0.22), Vector3(-0.42, 0.0, -0.06)))
		p.bx("oak", -0.20, 0.0, -0.13, 0.20, 0.018, 0.13, 0.005)
		var rows: Array = []
		for i in 9:      # (half a round loaf: its cut side to the left)
			var u := i / 8.0
			var row := PackedVector3Array()
			for j in 17:
				var a := lerpf(-PI * 0.5, PI * 0.5, j / 16.0)
				var r := 0.108 * sin(PI * 0.5 * (1.0 - u) + 0.02) * (1.0 + 0.03 * sin(a * 5.0))
				row.append(Vector3(cos(a) * r, 0.018 + 0.074 * sin(PI * 0.5 * u) * (1.0 + 0.04 * sin(a * 3.0)), sin(a) * r))
			rows.append(row)
		p.sheet("food.crust", rows, false, -1.0)
		var cut := PackedVector3Array()
		for i in 17:
			var a := PI * i / 16.0
			cut.append(Vector3(0.0, 0.018 + 0.074 * sin(a), cos(a) * 0.108))
		p.face("food.bread", cut, Vector3.LEFT)
		for s: float in [-1.0, 1.0]:      # the onion's halves, one on its face
			p.push(Transform3D(Basis(Vector3.RIGHT, 0.0 if s < 0.0 else PI), Vector3(-0.135, 0.018 + (0.0 if s < 0.0 else 0.030), 0.07 * s)))
			p.lathe("food.onion", PackedVector2Array([v2(0.0, 0.0), v2(0.033, 0.0), v2(0.036, 0.006), v2(0.028, 0.022), v2(0.010, 0.030), v2(0.0, 0.034)]), 16)
			for q in 4:
				p.band("food.white", Cd.ring(18, 0.032 - 0.007 * q), Cd.ring(18, 0.0275 - 0.007 * q), -0.0006, false)
			p.pop()
		p.push(Transform3D(Basis(Vector3.BACK, 0.42) * Basis(Vector3.UP, 0.3), Vector3(-0.055, 0.016, 0.02)))      # (the knife stands in the board)
		p.prism("steel", PackedVector2Array([v2(-0.0012, -0.012), v2(0.0012, -0.012), v2(0.0004, 0.013), v2(-0.0004, 0.013)]), 0.0, 0.125)
		p.bx("horn", -0.008, 0.125, -0.012, 0.008, 0.225, 0.012, 0.004)
		p.pop()
		p.pop()
		# the strap, in a loop that hangs over the edge; on the table the awl in it, and a ball of waxed thread
		p.strap("le.#4a2c1a", PackedVector3Array([Vector3(-0.70, -0.30, 0.476), Vector3(-0.70, 0.004, 0.472), Vector3(-0.69, 0.0075, 0.42), Vector3(-0.64, 0.005, 0.25), Vector3(-0.60, 0.005, 0.14), Vector3(-0.67, 0.006, 0.02)]), PackedVector3Array([Vector3.BACK, Vector3(0, 0.7, 0.7).normalized(), Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP]), 0.034, 0.005)
		p.tube("steel", PackedVector3Array([Vector3(-0.625, 0.004, 0.20), Vector3(-0.655, 0.062, 0.225)]), 0.0014, 5)
		p.tube("wal", PackedVector3Array([Vector3(-0.652, 0.056, 0.2225), Vector3(-0.668, 0.088, 0.236), Vector3(-0.690, 0.128, 0.254)]), [0.006, 0.013, 0.008], 9, true)
		p.ball("thread.d", Vector3(-0.52, 0.022, 0.30), 0.022, 12)
	k.put("watch_table", Transform3D(Basis.IDENTITY, o))
	var fl := o + Vector3(0.12, 0.0, 0.17) + Basis(Vector3.UP, 0.5) * Vector3(0.108, 0.208, 0.0)
	k.shadeless("watch_table_fl")
	var f := k.piece("watch_table_fl", 26.0)
	f.lathe("g.flame", PackedVector2Array([v2(0.0, 0.0), v2(0.0050, 0.008), v2(0.0056, 0.016), v2(0.0030, 0.032), v2(0.0, 0.046)]), 8)
	k.put("watch_table_fl", Transform3D(Basis.IDENTITY, fl))
	z.omni(fl + Vector3(0, 0.10, -0.06), Color(1.0, 0.77, 0.49), 0.75, 4.5, {"shadow": true, "spec": 0.4, "gi": 0.8, "flick": 0.4})


# ------------------------------------------------------------------ what one sees of it through its windows when nobody is in
static func stand_in(k: Cd) -> void:
	k.flat("beam", Cd.rect2(-18.0, -30.0, -5.0, -6.0), -0.01, true)
