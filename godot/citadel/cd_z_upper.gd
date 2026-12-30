extends RefCounted
## THE UPPER GARDEN (zone "upper"; origin (0, 4.5, 224.5) of the citadel, x east, z south; under the sky): between the palace's back and the city's wall, in the palace's
## shadow for most of the year. THE PHYSICIANS LAID IT OUT FOR ONE PERSON, TO BE WALKED UP AND DOWN: a path a hundred and twenty metres long, no bench. He said that it went
## uphill; so they laid water beside it, which is level, at the height of a hand that hangs down. He said that the water went uphill as well.
##   on the near bank what is good for him grows, all of it blue, with the dose on a pin
##   on the far one stand sixteen cypresses in a row, each planted in the week in which there was a new Sultan (cd_z_decree.gd REIGNS): so the older the taller, and only the
##   old ones have their heads in the sun. The seventeenth place is dug. It lies at the end of the walk, and that is why he has walked it once
## One bridge goes over, to the gate by which Sultans are carried out (cd_z_tower.gd). Chord: dark old stone, black water, blue; and against it yellow pots
## along the water, and round the foot of each cypress the flower that its Sultan was fond of.

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Life := preload("res://citadel/cd_life.gd")
const Twin := preload("res://citadel/cd_twin.gd")
const Old := preload("res://citadel/cd_old.gd")
const Water := preload("res://citadel/cd_water.gd")

const END := 60.6                 # how far the garden goes, either way
const N := -1.92                  # the old wall's two faces
const S := 1.92
const RIM := 0.30
const HIGH := 0.66                # its head
const BANK := 0.60                # the far bank's ground
const BACK := 15.7                # the city wall's inner face
const WEST := -11.0               # the court before the tower lies between the two halves of the far bank
const EAST := 14.6
const TREES := [-57.0, -50.8, -44.6, -38.4, -32.2, -26.0, -19.8, -13.6, 17.4, 22.4, 27.4, 32.4, 37.4, 42.4, 47.4, 52.4]
const HOLE := 57.4
const ROW := 7.4                  # they stand in this line
const YEARS := 3.44               # a metre of thread in the Hall of the Decree (cd_z_decree.gd)
const COOL := Color(0.86, 0.92, 1.0)
const FOND := ["firelily", "cup.vi", "poppy", "cup.go", "salvia", "cabb.vi", "cup.mg", "saffron", "snow", "cup.or", "lobelia", "cup.cr", "aster", "cup.pk", "eve", "cup.tq"]      # what each of the sixteen was fond of
const BLUE_BACK := ["sprig.n", "flaxb", "pleat.d", "lupin", "sprig.n", "lupin", "sprig.d", "flaxb"]
const BLUE_FRONT := ["sprig.d", "flaxb", "sprig.n", "sprig.d", "lupin", "sprig.n"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the water's height, in the zone
static func level() -> float:
	return Water.y("upper") - 4.5


static func build(z: Node3D) -> void:
	_ground(z)
	_water(z)
	_bridge(z)
	_prints(z)
	_cypresses(z)
	_moss(z)
	_fall(z)
	_blue(z)
	_pears(z)
	_orders(z)
	_ends(z)
	Life.carp(z, Vector3(0.0, level(), 0.0), 1, {"half": Vector2(34.0, 1.35), "coats": [Life.WHITE], "size": Vector2(0.88, 0.88), "deep": 0.22})      # (one, and old)
	Life.swallows(z, Vector3(0.0, 3.4, 0.6), Vector3(50.0, 2.5, 5.6), 9)
	Life.flutter(z, 70, {"kinds": [Life.PALE, Life.SWALLOWTAIL, Life.PALE, Life.MORPHO]})
	z.set_meta("start", [Vector3(0.0, 0.05, -5.6), 180.0])


# ------------------------------------------------------------------ the ground
static func _ground(z: Node3D) -> void:
	var k: Cd = z.k
	# the near bank: a bed under the palace's wall, the walk of trodden clay
	for q: Array in [[-END, -2.4], [2.4, 6.6], [11.4, END]]:
		k.flat("soil", Cd.rect2(q[0], -6.92, q[1], -5.36), 0.02)
		k.bx("cu.#8b8475", q[0], -0.1, -5.36, q[1], 0.07, -5.20, 0.012, "b")
	k.flat("cu.#8b8475", Cd.rect2(-2.4, -6.92, 2.4, -5.20), 0.0)
	k.flat("cu.#8b8475", Cd.rect2(-1.62, -8.18, 1.62, -6.92), 0.0)      # (up to the sill of the Room of Dreams: the palace's plinth leaves its doors out)
	k.flat("cu.#8b8475", Cd.rect2(6.6, -6.92, 11.4, -5.20), 0.0)
	const EDGE := 0.5333      # along either side a vine laid in river pebbles; between them trodden clay, for his feet
	for q: Array in [[-END, -2.4], [2.4, 6.6], [11.4, END]]:
		k.flat("pb.vine", Cd.rect2(q[0], -5.20, q[1], -5.20 + EDGE), 0.0, true, v2(0.0, 5.20))
	k.flat("pb.vine", Cd.rect2(-END, N + 0.04 - EDGE, END, N + 0.04), 0.0, true, v2(0.0, EDGE - N - 0.04))
	k.flat("trod.p", Cd.rect2(-END, -5.20 + EDGE, END, N + 0.04 - EDGE), 0.0)
	for q: Array in [[-2.4, 2.4], [6.6, 11.4]]:
		k.flat("trod.p", Cd.rect2(q[0], -5.20, q[1], -5.20 + EDGE), 0.0)
	k.sol_floor(Cd.rect2(-END, -7.0, END, N + 0.1), 0.0, 0.5)
	# the court before the gate
	k.flat("flag", Cd.rect2(WEST, S - 0.1, EAST, 6.6), 0.0)
	k.sol_floor(Cd.rect2(WEST, S - 0.1, EAST, 6.6), 0.0, 0.5)
	# the far bank: moss. Nobody has been told to walk on it
	for p: PackedVector2Array in [PackedVector2Array([v2(-END, S - 0.1), v2(WEST, S - 0.1), v2(WEST, 6.5), v2(-9.5, 6.5), v2(-9.5, BACK), v2(-END, BACK)]),
			PackedVector2Array([v2(EAST, S - 0.1), v2(END, S - 0.1), v2(END, BACK), v2(12.9, BACK), v2(12.9, 6.5), v2(EAST, 6.5)])]:
		var holes := [_dug()] if p[0].x > 0.0 else []
		for q: PackedVector2Array in Rooms.cut(p, holes):
			k.flat("moss.d", q, BANK)
			k.sol_floor(q, BANK, 0.4)
	for q: Array in [[v2(WEST, S), v2(WEST, 6.6), 1.0], [v2(EAST, 6.6), v2(EAST, S), -1.0]]:      # what holds it up towards the court
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		k.push(Cd.wall_frame(b, a, a + v2(float(q[2]) * 5.0, 0.0), 0.0))
		Old.lay(k, 4.68, HIGH - 0.06, 77 + int(q[2]), [], {"big": 0.6, "ragged": false, "back": true})
		k.bx("old.h", 0.0, HIGH - 0.10, -0.30, 4.68, HIGH, 0.06, 0.015, "ew")
		k.pop()


# ------------------------------------------------------------------ the water in the head of the old wall
static func _water(z: Node3D) -> void:
	var k: Cd = z.k
	var y := level()
	var both := k.piece("canal")      # (its two walls, by themselves: from the path one's second eye stands behind the near one, and has to see through it)
	for s: float in [-1.0, 1.0]:
		both.push(Cd.wall_frame(v2(-END * -s, N if s < 0.0 else S), v2(END * -s, N if s < 0.0 else S), v2(0, s * 20.0), 0.0) if s < 0.0 else Cd.wall_frame(v2(-END, S), v2(END, S), v2(0, 20.0), 0.0))
		Old.lay(both, END * 2.0, HIGH - 0.06, 91 + int(s), [], {"big": 0.62, "ragged": false, "back": true})
		both.pop()
		# its head, rubbed smooth: block after block, no two of a length
		var rng := RandomNumberGenerator.new()
		rng.seed = 12 + int(s)
		var x := -END
		while x < END - 0.01:
			var w := minf(rng.randf_range(1.5, 3.4), END - x)
			if END - x - w < 0.9:
				w = END - x
			var z0 := N - 0.03 if s < 0.0 else S - RIM
			both.bx("old.h", x + 0.003, HIGH - 0.24, z0, x + w - 0.003, HIGH + rng.randf_range(-0.006, 0.006), z0 + RIM + 0.03, 0.018, "")
			x += w
		k.quad("noir", Vector3(-END, y - 0.5, s * (S - RIM + 0.006)), Vector3(END, y - 0.5, s * (S - RIM + 0.006)), Vector3(END, y + 0.02, s * (S - RIM + 0.006)), Vector3(-END, y + 0.02, s * (S - RIM + 0.006)), Vector3(0, 0, -s))
	for s: float in [-1.0, 1.0]:
		k.bx("old.d", minf(s * END, s * (END - 0.4)), 0.0, N, maxf(s * END, s * (END - 0.4)), HIGH, S, 0.02, "b")
	k.put("canal", Transform3D.IDENTITY)
	k.sol_box(-END, 0.0, N, END, HIGH, N + RIM)
	k.sol_box(-END, 0.0, S - RIM, END, HIGH, S)
	k.sol_box(-END, 0.0, N + RIM, END, y - 0.42, S - RIM)
	Twin.pool(z, "Level", Cd.rect2(-END + 0.4, N + RIM, END - 0.4, S - RIM), y, [], ["upper", "tower", "shells", "walls", "land"], {"but": "P_canal"})
	z.thing({"id": "upper.water", "p": Vector3(-6.0, y, N + 0.2), "kind": "look", "reach": 3.0})


## how the water gets here: it comes down the tower, in the blind arch (cd_shell_tower.gd), over a black stone that has been leaned back until it could no longer be heard. The
## trough at its foot stands higher than the channel: from there a lead pipe brings it across under the flags
static func _fall(z: Node3D) -> void:
	var k: Cd = z.k
	const Z0 := 6.30                 # the arch's back
	const HW := 1.12
	const Y0 := 0.78                 # the trough's water
	const Y1 := 4.05
	const LEAN := 0.30
	k.quad("wa.sheet", Vector3(HW, Y0 - 0.10, Z0 - LEAN - 0.10), Vector3(-HW, Y0 - 0.10, Z0 - LEAN - 0.10), Vector3(-HW, Y1, Z0 - 0.10), Vector3(HW, Y1, Z0 - 0.10), Vector3(0, LEAN / (Y1 - Y0), -1).normalized())
	for s: float in [-1.0, 1.0]:      # its two cheeks, and the lip it comes over
		k.sol_hull(PackedVector3Array([Vector3(s * HW, 0, Z0), Vector3(s * (HW + 0.22), 0, Z0), Vector3(s * HW, 0, Z0 - LEAN - 0.22), Vector3(s * (HW + 0.22), 0, Z0 - LEAN - 0.22), Vector3(s * HW, Y1, Z0), Vector3(s * (HW + 0.22), Y1, Z0), Vector3(s * HW, Y1, Z0 - 0.2), Vector3(s * (HW + 0.22), Y1, Z0 - 0.2)]))
		var a := Vector3(s * HW, Y0 - 0.15, Z0 - LEAN - 0.20)
		var b := Vector3(s * (HW + 0.22), Y0 - 0.15, Z0 - LEAN - 0.20)
		var c := Vector3(s * (HW + 0.22), Y1 + 0.30, Z0 - 0.17)
		var d := Vector3(s * HW, Y1 + 0.30, Z0 - 0.17)
		k.quad("old.p", a, b, c, d, Vector3(0, 0.09, -1).normalized())
		k.quad("old.p", a, d, Vector3(s * HW, Y1 + 0.30, Z0 + 0.05), Vector3(s * HW, Y0 - 0.15, Z0 + 0.05), Vector3(-s, 0, 0))
		k.quad("old.p", b, c, Vector3(c.x, c.y, Z0 + 0.05), Vector3(b.x, b.y, Z0 + 0.05), Vector3(s, 0, 0))
	k.bx("old.p", -HW - 0.22, Y1 + 0.30, Z0 - 0.26, HW + 0.22, Y1 + 0.62, Z0 + 0.05, 0.02, "s")
	k.quad("void", Vector3(HW, Y1, Z0 - 0.08), Vector3(-HW, Y1, Z0 - 0.08), Vector3(-HW, Y1 + 0.30, Z0 - 0.08), Vector3(HW, Y1 + 0.30, Z0 - 0.08), Vector3(0, 0, -1))
	k.bx("bron.d", -HW, Y1 - 0.035, Z0 - 0.15, HW, Y1 + 0.012, Z0 + 0.02, 0.006, "s")
	# the trough
	var z1 := Z0 - LEAN - 0.92
	k.bx("old.h", -HW - 0.34, 0.0, z1 - 0.20, HW + 0.34, Y0 + 0.09, z1, 0.055, "b")
	for s: float in [-1.0, 1.0]:
		k.bx("old.h", minf(s * (HW + 0.10), s * (HW + 0.34)), 0.0, z1 - 0.06, maxf(s * (HW + 0.10), s * (HW + 0.34)), Y0 + 0.088, Z0 + 0.05, 0.055, "bn")
	k.flat("wa.basin", Cd.rect2(-HW - 0.11, z1 - 0.01, HW + 0.11, Z0 - LEAN - 0.09), Y0)
	k.sol_box(-HW - 0.34, 0.0, z1 - 0.20, HW + 0.34, Y0 + 0.09, Z0)
	# where the pipe lies: a seam of lead in the paving, dressed down flush
	k.flat("rf.pb", Cd.rect2(-0.10, S + 0.02, 0.10, z1 - 0.19), 0.004)
	for s: float in [-1.0, 1.0]:
		k.quad("rf.pb", Vector3(s * 0.10, 0.0, S + 0.02), Vector3(s * 0.10, 0.0, z1 - 0.19), Vector3(s * 0.10, 0.004, z1 - 0.19), Vector3(s * 0.10, 0.004, S + 0.02), Vector3(s, 0, 0))
	z.thing({"id": "upper.fall", "p": Vector3(0.0, 1.6, z1), "kind": "look", "reach": 4.0})


## four slabs up, one across, and down again: as wide as six people with something between them
static func _bridge(z: Node3D) -> void:
	var k: Cd = z.k
	const X0 := 7.7
	const X1 := 10.3
	const Y := 1.05
	for s: float in [-1.0, 1.0]:
		Sets.flight(z, Vector3(9.0, Y, s * 2.10), v2(0, s), 2.6, Y, 1.92, {"key": "old.d"})
	k.bx("old.d", X0, 0.80, -2.12, X1, Y, 2.12, 0.02)
	k.sol_box(X0, 0.80, -2.12, X1, Y, 2.12)
	for x: float in [X0 + 0.09, X1 - 0.09]:      # a rail of pierced marble on either hand, white, so that the black water has something to show
		k.parapet("cal.o", "ja.wh", PackedVector3Array([Vector3(x, 0.0, -4.02), Vector3(x, Y, -2.06), Vector3(x, Y, 2.06), Vector3(x, 0.0, 4.02)]), 0.88, {"bay": 1.05, "gold": "bron"})
		k.sol_box(x - 0.08, 0.0, -4.05, x + 0.08, Y + 0.9, 4.05)
	z.thing({"id": "upper.bridge", "p": Vector3(9.0, Y, 0.0), "kind": "look", "reach": 3.4})


# ------------------------------------------------------------------ he has walked it once
## the middle of the walk, which goes round the bridge's foot
static func way(x: float) -> float:
	return -3.54 - 1.08 * smoothstep(3.8, 6.8, x) * (1.0 - smoothstep(11.2, 14.2, x))


## a thing that has been set down in wet clay: what it stood on (seen from above, x the way it points), and the edge it has pushed up round itself. Drawn on the whole ground:
## its floor is the ground, its brim a finger high, steep within and shallow without
static func _dent(k: Cd, line: PackedVector2Array, at: Transform3D, seed_: int, high := 0.015, wide := 0.052) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var n := line.size()
	var out := PackedVector2Array()
	for j in n:
		var d := (line[(j + 1) % n] - line[(j + n - 1) % n]).normalized()
		out.append(v2(d.y, -d.x))
	if Cd.area2(line) < 0.0:
		for j in n:
			out[j] = -out[j]
	var up := PackedFloat32Array()
	var far := PackedFloat32Array()
	var a := rng.randf() * TAU
	for j in n:
		var t := TAU * j / n
		up.append(high * (0.72 + 0.28 * sin(t * 2.0 + a) + rng.randf_range(-0.16, 0.16)))
		far.append(wide * (1.0 + 0.30 * sin(t * 3.0 + a * 2.0) + rng.randf_range(-0.12, 0.12)))
	# [how far out, how high, the way it faces: out, up]
	var rings: Array = [[-0.004, 0.0, -0.75, 0.65], [0.006, 0.80, -0.70, 0.72], [0.012, 1.0, 0.0, 1.0], [0.026, 0.80, 0.42, 0.90], [0.55, 0.22, 0.20, 0.98], [1.0, 0.0, 0.06, 1.0]]
	k.push(at)
	var b: Variant = k.buf("trod")
	var base: int = b.v.size()
	for q: Array in rings:
		for j in n:
			var r := float(q[0]) * (1.0 if float(q[0]) < 0.05 else far[j])
			var p := line[j] + out[j] * r
			b.v.append(k.xf * Vector3(p.x, up[j] * float(q[1]) + 0.0012, p.y))
			b.n.append((k.xf.basis * Vector3(out[j].x * float(q[2]), float(q[3]), out[j].y * float(q[2]))).normalized())
			b.t.append_array(PackedFloat32Array([1, 0, 0, 1]))
			var w: Vector3 = k.xf * Vector3(p.x, 0, p.y)
			b.u.append(v2(w.x, w.z))
	for i in rings.size() - 1:
		for j in n:
			var p0 := base + i * n + j
			var p1 := base + i * n + (j + 1) % n
			for t: Array in [[p0, p1, p0 + n], [p1, p1 + n, p0 + n]]:
				var A: Vector3 = b.v[t[0]]
				if (b.v[t[1]] - A).cross(b.v[t[2]] - A).y > 0.0:      # (front faces run clockwise)
					b.i.append_array(PackedInt32Array([t[0], t[2], t[1]]))
				else:
					b.i.append_array(PackedInt32Array([t[0], t[1], t[2]]))
	k.flat("trod.d", line, 0.0022)
	k.pop()


## where he went while the clay was wet: seventy-eight steps, and then a chair was brought. The boot of a man who has been let out three times
static func _prints(z: Node3D) -> void:
	var k: Cd = z.k
	var sole := PackedVector2Array([v2(-0.168, 0.004), v2(-0.158, 0.034), v2(-0.128, 0.052), v2(-0.086, 0.052), v2(-0.040, 0.047), v2(0.010, 0.053), v2(0.056, 0.067), v2(0.102, 0.073), v2(0.143, 0.063), v2(0.174, 0.038), v2(0.186, 0.004),
		v2(0.176, -0.029), v2(0.147, -0.052), v2(0.104, -0.060), v2(0.056, -0.050), v2(0.010, -0.033), v2(-0.040, -0.029), v2(-0.086, -0.040), v2(-0.128, -0.044), v2(-0.158, -0.028)])
	var other := PackedVector2Array()
	for j in range(sole.size() - 1, -1, -1):
		other.append(v2(sole[j].x, -sole[j].y))
	var x := 1.2 - 0.60
	for j in 78:
		var side := 1.0 if j % 2 == 0 else -1.0
		x += 0.60 if j <= 30 else lerpf(0.60, 0.466, (j - 30) / 47.0)      # (by the thirtieth they come closer together)
		var th := atan2(way(x + 0.2) - way(x - 0.2), 0.4) + side * (0.20 + 0.05 * sin(j * 1.9))
		var c := v2(x + 0.03 * sin(j * 5.1), way(x) + side * (0.165 + 0.02 * sin(j * 3.3)) + 0.07 * sin(j * 0.21))
		_dent(k, sole if side > 0.0 else other, Transform3D(Basis(Vector3.UP, -th), Vector3(c.x, 0.0, c.y)), 100 + j)
	var foot := PackedVector2Array()
	for j in 12:
		var d := Vector2.from_angle(TAU * j / 12.0)
		foot.append(d * 0.034 / maxf(absf(d.x), absf(d.y)) * (0.90 if j % 3 == 0 else 0.97))
	for q: Array in [[44.72, -4.02], [44.72, -3.06], [45.5, -4.02], [45.5, -3.06]]:
		_dent(k, foot, Transform3D(Basis(Vector3.UP, 0.1), Vector3(q[0], 0.0, q[1])), 900 + int(float(q[0]) * 7.0 + float(q[1]) * 11.0), 0.019, 0.045)
	z.thing({"id": "upper.prints", "p": Vector3(3.4, 0.1, -3.5), "kind": "look", "reach": 3.0})
	z.thing({"id": "upper.bay", "p": Vector3(0.0, 6.6, -6.9), "kind": "look", "reach": 8.0})      # (what is drawn of it is the shells': cd_bay.gd)
	z.thing({"id": "upper.chair", "p": Vector3(45.1, 0.1, -3.5), "kind": "look", "reach": 2.6})


# ------------------------------------------------------------------ the far bank
## how old the j-th tree is (0..15): as long as it is since that Sultan was carried out
static func age(j: int) -> float:
	var R: Array = (load("res://citadel/cd_z_decree.gd") as GDScript).get_script_constant_map()["REIGNS"]
	return (float(R[17][0]) - float(R[j + 1][0])) * YEARS


static func skirt(j: int) -> float:      # how far out the flowers round it go
	return 1.05 + 0.055 * tall(j)


static func tall(j: int) -> float:
	return 14.6 * (1.0 - exp(-age(j) / 52.0))


## the line the spade went: seven cuts to a side, none of them quite where the last one was
static func _dug() -> PackedVector2Array:
	var l := PackedVector2Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	var c := [v2(-0.7, -0.7), v2(0.7, -0.7), v2(0.7, 0.7), v2(-0.7, 0.7)]
	for i in 4:
		var a: Vector2 = c[i]
		var b: Vector2 = c[(i + 1) % 4]
		var out := v2((b - a).y, -(b - a).x).normalized()
		for j in 7:
			l.append(v2(HOLE, ROW) + a.lerp(b, j / 7.0) + (out * rng.randf_range(-0.014, 0.014) if j > 0 else Vector2.ZERO))
	return l


## moss in cushions: where nobody goes it does not lie, it grows
static func _moss(z: Node3D) -> void:
	var k: Cd = z.k
	var rng := RandomNumberGenerator.new()
	rng.seed = 616
	for t in 3:
		for key: String in ["moss.d", "moss.o"]:      # (never darker than what they lie on: a dark one is a hole in the lawn)
			var p := k.piece("moss%d%s" % [t, key.right(1)], 70.0)
			var R: float = [0.42, 0.66, 0.95][t]
			var H: float = [0.085, 0.115, 0.125][t]
			var rows: Array = []
			for i in 8:
				var u := i / 7.0
				var row := PackedVector3Array()
				for j in 25:
					var a := TAU * j / 24.0
					var r := R * u * (1.0 + 0.13 * sin(a * 2.0 + t) + 0.08 * sin(a * 5.0 + t * 2.0))
					var h := H * pow(maxf(1.0 - u * u, 0.0), 0.62) * (1.0 + 0.16 * sin(a * 3.0 + u * 5.0 + t) + 0.10 * sin(a * 7.0 - u * 9.0))
					row.append(Vector3(cos(a) * r, h - 0.022, sin(a) * r))
				rows.append(row)
			p.sheet(key, rows, false, 1.0)
			var b: Variant = p.buf(key)      # (moss grows as it lies: its picture is the plan's, not wound about the middle)
			for i in b.u.size():
				b.u[i] = v2(b.v[i].x + 3.0 * t, b.v[i].z)
				b.t[i * 4] = 1.0
				b.t[i * 4 + 1] = 0.0
				b.t[i * 4 + 2] = 0.0
				b.t[i * 4 + 3] = 1.0
	var put := func(at: Vector2, s: float) -> void:
		if at.x > WEST - 0.5 and at.x < EAST + 0.5 or absf(at.x) > END - 0.6 or at.y < S + 0.5 or at.y > BACK - 0.4:
			return
		for j in 16:
			if at.distance_to(v2(TREES[j], ROW)) < skirt(j) + 0.10:
				return
		if at.distance_to(v2(HOLE, ROW)) < 1.9 or at.distance_to(v2(HOLE + 0.35, ROW + 3.0)) < 2.6 or absf(at.y - ROW) < 0.7 and at.x > 53.0:
			return
		var u := rng.randf()
		k.put("moss%d%s" % [rng.randi() % 3, "d" if u < 0.55 else "o"], Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(at.x, BANK, at.y)))
	for j in 16:      # round the feet of the trees, outside of where the needles lie
		var h := tall(j)
		for i in 7:
			var a := rng.randf() * TAU
			put.call(v2(TREES[j], ROW) + Vector2.from_angle(a) * (0.75 + h * 0.10 + rng.randf() * 1.7), rng.randf_range(0.6, 1.15))
	for i in 210:     # ... along the water, and in the wall's shade
		var at := v2(rng.randf_range(-END, END), S + 0.55 + absf(rng.randfn(0.0, 1.5)) if i % 5 < 3 else BACK - 0.5 - absf(rng.randfn(0.0, 1.6)))
		put.call(at, rng.randf_range(0.5, 1.25))


static func _cypresses(z: Node3D) -> void:
	var k: Cd = z.k
	var G = z.grow()
	var needles := k.piece("cypressfall", 80.0)      # what has come down from it, in a ring
	var rng := RandomNumberGenerator.new()
	rng.seed = 16
	var ring := PackedVector2Array()
	for j in 36:
		var a := TAU * j / 36.0
		ring.append(v2(cos(a), sin(a)) * (1.0 + 0.16 * sin(a * 3.0 + 1.0) + 0.08 * sin(a * 7.0)))
	needles.flat("needl", ring, 0.012)
	for j in 16:
		var at := Vector3(TREES[j], BANK, ROW)
		var h := tall(j)
		var kind: Array = ["cypress.t", 14.0] if h > 11.4 else (["cypress", 9.6] if h > 6.4 else ["cypress.s", 4.4])
		G.put(kind[0], at, rng.randf() * TAU, h / float(kind[1]))
		k.put("cypressfall", Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(0.5 + h * 0.10, 1, 0.5 + h * 0.10)), at))
		k.sol_cyl(at, 0.16 + 0.02 * h, 2.4)
		var near := 0.34 + 0.030 * h
		var cup: bool = str(FOND[j]).begins_with("cup.")      # (these lie open and flat: small, and many)
		G.bed([FOND[j]], Cd.ring(24, skirt(j), v2(TREES[j], ROW)), BANK, 0.17 if cup else 0.27, {"s": 0.46 if cup else 0.85, "keep": func(x: float, w: float) -> bool: return v2(x, w).distance_to(v2(TREES[j], ROW)) < near})
	# along the far edge of the water, yellow pots: one sees each of them twice
	var pot := k.piece("yellowpot", 90.0)
	# (painted round in blue as the coast's jars are, and then dipped in yellow down to the foot, which is bare clay)
	pot.lathe("ta.#7d5240", PackedVector2Array([v2(0.0, 0.0), v2(0.148, 0.0), v2(0.158, 0.010), v2(0.150, 0.044), v2(0.164, 0.062)]), 32)
	var from := pot.buf("ja.y").u.size()
	Parts.turn(pot, "ja.y", [[0.164, 0.062], [0.206, 0.140], [0.250, 0.245], [0.266, 0.315], [0.254, 0.378], [0.232, 0.408]], 40)
	Parts._wrap(pot, "ja.y", from, 0.266)
	pot.lathe("gz.#7a4f17", PackedVector2Array([v2(0.232, 0.408), v2(0.240, 0.418), v2(0.234, 0.430), v2(0.256, 0.448), v2(0.272, 0.466), v2(0.272, 0.482), v2(0.256, 0.490), v2(0.240, 0.476), v2(0.232, 0.440)]), 40)
	pot.lathe("soil.k", PackedVector2Array([v2(0.234, 0.446), v2(0.12, 0.452), v2(0.0, 0.450)]), 24)
	for j in 30:
		var x := -END + 2.2 + 4.05 * j
		if x > END - 1.0 or x > WEST - 0.8 and x < EAST + 0.8 or absf(x - HOLE) < 3.4:
			continue
		k.put("yellowpot", Transform3D(Basis(Vector3.UP, j * 1.7), Vector3(x, BANK, S + 0.62)))
		k.sol_cyl(Vector3(x, BANK, S + 0.62), 0.26, 0.5)
		for i in 5:
			var a := TAU * i / 5.0 + j
			G.put("firelily" if j % 3 != 1 else "cup.or", Vector3(x + 0.11 * cos(a), BANK + 0.45, S + 0.62 + 0.11 * sin(a)), INF, 0.8)
	z.thing({"id": "upper.trees", "p": Vector3(-20.0, 2.4, ROW), "kind": "look", "reach": 14.0})
	# the place that is ready. It was cut with a spade, along a line, and nothing has been put round it
	var x := HOLE
	var line := _dug()
	var n := line.size()
	for j in n:
		var a := Vector3(line[j].x, BANK, line[j].y)
		var b := Vector3(line[(j + 1) % n].x, BANK, line[(j + 1) % n].y)
		var m := Vector3(x, BANK, ROW) - (a + b) * 0.5
		var d := (b - a).normalized()
		var nn := Vector3(-d.z, 0, d.x)
		if nn.dot(m) < 0.0:
			nn = -nn
		for q: Array in [["moss.k", 0.0, 0.035], ["soil", 0.035, 0.55], ["pt.#1b130d", 0.55, 0.95], ["pt.#0c0805", 0.95, 1.42]]:      # (the light does not get down to the bottom of it)
			k.quad(q[0], a - Vector3(0, q[2], 0), b - Vector3(0, q[2], 0), b - Vector3(0, q[1], 0), a - Vector3(0, q[1], 0), nn)
	k.flat("pt.#080504", line, BANK - 1.42)
	k.sol_box(x - 0.72, BANK, ROW - 0.72, x + 0.72, BANK + 0.30, ROW + 0.72)
	# what came out of it lies beside it, black, and a cloth over the half of it, so that it does not blow about; the moss has been set aside in squares, to be put back
	var heap := func(px: float, pz: float) -> float:
		var q := v2(px / (1.55 + 0.10 * sin(pz * 5.0)), pz / (1.10 + 0.08 * sin(px * 6.0)))
		return 0.86 * pow(maxf(1.0 - q.length_squared(), 0.0), 0.85) + 0.030 * sin(px * 9.0 + pz * 4.0) * sin(pz * 11.0) * clampf(1.4 - q.length(), 0.0, 1.0)
	var H0 := Vector3(x + 0.35, BANK, ROW + 3.0)
	var rows: Array = []
	for i in 25:
		var row := PackedVector3Array()
		for u in 33:
			var px := lerpf(-1.75, 1.75, u / 32.0)
			var pz := lerpf(-1.3, 1.3, i / 24.0)
			row.append(H0 + Vector3(px, float(heap.call(px, pz)) - 0.02, pz))
		rows.append(row)
	k.sheet("soil", rows, false, -1.0)
	rows = []
	for i in 21:      # (the cloth: it lies on it, hangs over its edge and is held down)
		var row := PackedVector3Array()
		for u in 25:
			var px := lerpf(-0.42, 1.95, u / 24.0) + 0.05 * sin(i * 0.9)
			var pz := lerpf(-1.32, 1.32, i / 20.0) + 0.05 * sin(u * 0.8)
			var on: float = heap.call(px, pz)
			row.append(H0 + Vector3(px, maxf(on, 0.0) + 0.022 + 0.016 * sin(px * 13.0 + 3.0 * sin(pz * 3.0)) * smoothstep(0.9, 0.2, on), pz))
		rows.append(row)
	k.sheet("wo.#a39a86", rows, false, -1.0, true)
	k.sol_hull(PackedVector3Array([H0 + Vector3(-1.4, 0, -0.9), H0 + Vector3(1.4, 0, -0.9), H0 + Vector3(-1.4, 0, 0.9), H0 + Vector3(1.4, 0, 0.9), H0 + Vector3(-0.6, 0.8, 0), H0 + Vector3(0.6, 0.8, 0)]))
	for q: Array in [[-0.30, -1.22], [1.80, -1.15], [1.86, 0.1], [1.72, 1.2], [-0.26, 1.22]]:
		k.push(Transform3D(Basis(Vector3.UP, float(q[0]) * 3.0), H0 + Vector3(q[0], 0.0, q[1])))
		k.bx("old.b", -0.13, -0.02, -0.09, 0.13, 0.13, 0.09, 0.03, "b")
		k.pop()
	for q: Array in [[0.0, 0.0, 4], [0.40, 0.03, 3], [0.02, 0.41, 2]]:
		for i in int(q[2]):
			var at := Vector3(x - 1.55 - float(q[0]) + 0.02 * sin(i * 3.0), BANK + 0.085 * i, ROW + 2.6 + float(q[1]) + 0.02 * cos(i * 5.0))
			k.bx("soil", at.x - 0.18, at.y, at.z - 0.18, at.x + 0.18, at.y + 0.070, at.z + 0.18, 0.012, "b")
			k.bx("moss.o", at.x - 0.182, at.y + 0.060, at.z - 0.182, at.x + 0.182, at.y + 0.084, at.z + 0.182, 0.012, "b")
	k.sol_box(x - 2.2, BANK, ROW + 2.4, x - 1.35, BANK + 0.35, ROW + 3.25)
	# the gardener's line, from the last of them to the middle of the place: a red one. He was given the end of it
	for q: Array in [[52.4 + 1.25, 0.0], [x + 1.25, 0.0]]:
		k.push(Transform3D(Basis(Vector3(0, 0, 1), 0.10 if float(q[0]) < x else -0.10), Vector3(q[0], BANK, ROW)))
		k.tube("wd.#6b5f4c", PackedVector3Array([Vector3(0, -0.1, 0), Vector3(0, 0.42, 0)]), 0.017, 8, true)
		for i in 4:
			k.lathe("wo.#6a1712", PackedVector2Array([v2(0.017, 0.272 + i * 0.011), v2(0.0225, 0.2775 + i * 0.011), v2(0.017, 0.283 + i * 0.011)]), 9)
		k.pop()
	k.tube("wo.#6a1712", PackedVector3Array([Vector3(52.4 + 1.21, BANK + 0.295, ROW + 0.02), Vector3(x, BANK + 0.283, ROW + 0.02), Vector3(x + 1.28, BANK + 0.295, ROW + 0.02)]), 0.0048, 6)
	z.thing({"id": "upper.line", "p": Vector3(x - 1.6, BANK + 0.3, ROW), "kind": "look", "reach": 6.0})
	z.thing({"id": "upper.hole", "p": Vector3(x, BANK, ROW), "kind": "look", "reach": 7.0})
	# the seventeenth is doing well. It stands in a pot behind the tower's corner
	z.grow().put("cypress.s", Vector3(-10.1, 0.60, 5.75), 1.0, 0.205)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-10.1, 0.0, 5.75)))
	k.lathe("terrw", PackedVector2Array([v2(0.0, 0.0), v2(0.27, 0.0), v2(0.30, 0.04), v2(0.36, 0.50), v2(0.41, 0.54), v2(0.41, 0.63), v2(0.36, 0.63), v2(0.34, 0.57), v2(0.0, 0.56)]), 24)
	k.sol_box(-0.36, 0, -0.36, 0.36, 0.63, 0.36)
	k.pop()
	z.thing({"id": "upper.pot", "p": Vector3(-10.1, 0.8, 5.75), "kind": "look"})


# ------------------------------------------------------------------ the near bank
static func _blue(z: Node3D) -> void:
	var k: Cd = z.k
	var G = z.grow()
	for q: Array in [[-END + 0.2, -2.6], [2.6, 6.4], [11.6, END - 0.2]]:
		G.bed(BLUE_BACK, Cd.rect2(q[0], -6.70, q[1], -5.95), 0.02, 0.29, {"drift": 2.2, "s": 1.0})
		G.bed(BLUE_FRONT, Cd.rect2(q[0], -5.98, q[1], -5.44), 0.02, 0.23, {"drift": 1.7, "s": 0.72})
	# what they have let fall. The wind comes along the wall, and leaves most of it in the lee of the kerb and at the water's foot
	var rng := RandomNumberGenerator.new()
	rng.seed = 1729
	for j in 4:
		var p := k.piece("letfall%d" % j, 13.0)
		var l := [0.026, 0.020, 0.032, 0.023][j] as float
		var rows: Array = []
		for i in 4:
			var v := i / 3.0
			var w := l * 0.40 * sin(PI * lerpf(0.16, 0.88, v))
			rows.append(PackedVector3Array([Vector3(-w, 0.005 + 0.010 * absf(v - 0.45), l * (v - 0.5)), Vector3(0, 0.002 + 0.008 * absf(v - 0.45), l * (v - 0.5)), Vector3(w, 0.004 + 0.004 * (j % 2) + 0.010 * absf(v - 0.45), l * (v - 0.5))]))
		p.sheet(["mu.#4a63b4", "mu.#7f92cf", "mu.#5b4a9c", "mu.#d9dbe6"][j], rows, false, -1.0, true)
	var x := -END + 1.0
	while x < END - 1.0:
		x += rng.randf_range(0.03, 0.34)
		if rng.randf() < 0.16:      # (a drift of them)
			for i in rng.randi_range(5, 14):
				k.put("letfall%d" % (rng.randi() % 4), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x + rng.randfn(0.0, 0.22), 0.0, -5.16 + absf(rng.randfn(0.0, 0.10)))))
		var zz := lerpf(-5.12, N, pow(rng.randf(), 1.7)) if rng.randf() < 0.8 else N - absf(rng.randfn(0.0, 0.12))
		k.put("letfall%d" % (rng.randi() % 4), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x, 0.0, zz)))
	# the dose, on a pin before every plant: so many beads, so many drops. The last has one, and it is red
	for j in 29:
		x = lerpf(-END + 2.0, END - 2.0, j / 28.0)
		if absf(x) < 2.8 or x > 6.2 and x < 11.8:
			continue
		var n := 1 + (j * 5) % 7 if j < 28 else 1
		k.tube("bron", PackedVector3Array([Vector3(x, 0.0, -5.40), Vector3(x + 0.015 * sin(j * 3.0), 0.44, -5.39)]), 0.0045, 6)
		for i in n:
			k.ball("sy.#7a1512" if j == 28 else "bron", Vector3(x + 0.015 * sin(j * 3.0), 0.44 - 0.034 * i, -5.39), 0.0155, 9, 0.9)
	z.thing({"id": "upper.blue", "p": Vector3(-5.0, 0.5, -5.6), "kind": "look", "reach": 3.0})
	z.thing({"id": "upper.dose", "p": Vector3(END - 2.0, 0.4, -5.4), "kind": "read"})


## pears trained flat against nothing, five upright arms to a tree. In this shade nothing ripens; the physicians think well of that
static func _pears(z: Node3D) -> void:
	var k: Cd = z.k
	var G = z.grow()
	var p := k.piece("palmette", 90.0)
	for x: float in [-1.4, -0.7, 0.0, 0.7, 1.4]:
		var y := 0.52 + 0.22 * (2.0 - absf(x) / 0.7)
		if x == 0.0:
			p.tube("bark", PackedVector3Array([Vector3(0, -0.05, 0), Vector3(0.01, 0.55, 0), Vector3(-0.01, 1.3, 0), Vector3(0, 2.62, 0)]), [0.055, 0.045, 0.028, 0.010], 8)
		else:
			p.tube("bark", Cd.bend(PackedVector3Array([Vector3(0, y - 0.03, 0), Vector3(x, y + 0.02, 0), Vector3(x, 2.58 - 0.04 * absf(x), 0)]), 0.16, 5), [0.030, 0.028, 0.026, 0.024, 0.022, 0.020, 0.018, 0.010], 7)
	for x: float in [-1.4, -0.7, 0.0, 0.7, 1.4]:      # (spurs, by turns to either side, each with its bend: what the leaves sit on)
		for q in 15:
			var y := 0.80 + 0.122 * q
			var e := 1.0 if q % 2 else -1.0
			var s := sin(q * 5.3 + x * 9.0)
			p.tube("bark", PackedVector3Array([Vector3(x, y, 0.004), Vector3(x + e * (0.045 + 0.012 * s), y + 0.020, 0.030 + 0.012 * s), Vector3(x + e * (0.085 + 0.030 * s), y + 0.058, 0.048 - 0.014 * s)]), [0.0062, 0.0046, 0.0028], 5)
	for y: float in [0.62, 1.30, 1.98, 2.60]:      # (the wires they are tied to)
		p.tube("iron", PackedVector3Array([Vector3(-1.98, y, -0.03), Vector3(1.98, y, -0.03)]), 0.0028, 4)
	p.bx("wal.o", -1.99, 0.0, -0.05, -1.93, 2.70, 0.01, 0.006, "b")
	for j in 30:
		var x := -END + 2.0 + 3.96 * j
		if x > END - 1.6:
			break
		if absf(x) < 4.0 or absf(x - 9.0) < 4.2:
			continue
		var fr := Transform3D(Basis.IDENTITY, Vector3(x, 0.02, -6.72))
		k.put("palmette", fr)
		for a: float in [-1.4, -0.7, 0.0, 0.7, 1.4]:
			G.climb(fr, PackedVector2Array([v2(a, 0.72), v2(a + 0.02, 1.6), v2(a, 2.56)]), 0.30, "sprig.d" if (j + int(a * 10.0)) % 3 == 0 else "sprig", {"green": "sprig", "gap": 0.105, "deep": 0.13, "share": 0.09, "s": 0.50})
		for i in 5:      # small, hard, green
			var s := sin(j * 7.0 + i * 3.7)
			k.push(Transform3D(Basis.IDENTITY, fr.origin + Vector3([-1.4, -0.7, 0.0, 0.7, 1.4][i] + 0.07 * s, 1.35 + 0.8 * absf(s), 0.12)))
			k.lathe("ad.#6d6a3a", PackedVector2Array([v2(0.0, -0.085), v2(0.026, -0.078), v2(0.037, -0.050), v2(0.030, -0.020), v2(0.014, 0.004), v2(0.0, 0.012)]), 9)
			k.pop()
	z.thing({"id": "upper.pears", "p": Vector3(-8.0, 1.5, -6.6), "kind": "look", "reach": 3.4})


## what the physicians have thought of
static func _orders(z: Node3D) -> void:
	var k: Cd = z.k
	# by the door: ten rods of ten beads, a bead a round. A hundred rounds are a cure
	k.push(Transform3D(Basis(Vector3.UP, 0.0), Vector3(-3.1, 0.0, -5.0)))
	k.prism("cu.#8b8475", Cd.rect2(-0.24, -0.13, 0.24, 0.13), 0.0, 0.86, {"ch": 0.02, "bot": false})
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.22), Vector3(0, 0.87, 0.02)))
	for x: float in [-0.30, 0.30]:
		k.bx("wal.o", x - 0.022, 0.0, -0.022, x + 0.022, 0.62, 0.022, 0.005)
	for y: float in [0.02, 0.60]:
		k.bx("wal.o", -0.32, y - 0.022, -0.024, 0.32, y + 0.022, 0.024, 0.005)
	for i in 10:
		var y := 0.080 + 0.049 * i
		k.tube("bron", PackedVector3Array([Vector3(-0.29, y, 0), Vector3(0.29, y, 0)]), 0.0028, 5)
		for j in 10:
			var x := -0.262 + 0.036 * j
			if i == 9 and j == 9:
				x = 0.262
			k.ball(["wd.#5d4a33", "wd.#4c3c2b", "wd.#6c573c"][(i * 7 + j * 3) % 3], Vector3(x, y, 0), 0.0170, 9, 0.86)
	k.pop()
	k.sol_box(-0.3, 0, -0.15, 0.3, 1.4, 0.15)
	k.pop()
	z.thing({"id": "upper.count", "p": Vector3(-3.1, 1.15, -5.0), "kind": "read"})
	# and on low stones along the water, cast, one and a half times as large as life, what whoever has come so far has walked off
	for q: Array in [[8, 1], [16, 2], [24, 3], [32, 4], [40, 5], [48, 6]]:
		var x := -float(q[0])
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0.0, N - 0.42)))
		k.prism("cu.#8b8475", Cd.rect2(-0.15, -0.15, 0.15, 0.15), 0.0, 0.34, {"ch": 0.015, "bot": false})
		match int(q[1]):
			1: k.ball("bron", Vector3(0, 0.352, 0), 0.0135, 10, 0.95)                    # a grape
			2:                                                                            # an almond
				k.push(Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5).scaled(Vector3(0.7, 1, 1)), Vector3(0, 0.350, 0)))
				k.lathe("bron", PackedVector2Array([v2(0.0, -0.024), v2(0.010, -0.018), v2(0.0145, -0.004), v2(0.011, 0.012), v2(0.0, 0.026)]), 10)
				k.pop()
			3:                                                                            # a date
				k.push(Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), Vector3(0, 0.356, 0)))
				k.lathe("bron", PackedVector2Array([v2(0.0, -0.034), v2(0.012, -0.030), v2(0.0165, -0.010), v2(0.0165, 0.012), v2(0.011, 0.030), v2(0.0, 0.034)]), 10)
				k.pop()
			4: k.lathe("bron", PackedVector2Array([v2(0.0, 0.340), v2(0.020, 0.341), v2(0.034, 0.356), v2(0.030, 0.378), v2(0.012, 0.396), v2(0.005, 0.410), v2(0.0, 0.411)]), 14)      # a fig
			5: k.lathe("bron", PackedVector2Array([v2(0.0, 0.340), v2(0.020, 0.342), v2(0.032, 0.360), v2(0.030, 0.384), v2(0.018, 0.404), v2(0.0, 0.411)]), 16)                           # an egg
			_: k.lathe("bron", PackedVector2Array([v2(0.0, 0.341), v2(0.062, 0.341), v2(0.066, 0.350), v2(0.064, 0.366), v2(0.050, 0.376), v2(0.0, 0.380)]), 22)                           # a small honey cake
		k.sol_box(-0.15, 0, -0.15, 0.15, 0.34, 0.15)
		k.pop()
	z.thing({"id": "upper.bronzes", "p": Vector3(-8.0, 0.4, N - 0.42), "kind": "look", "reach": 2.6})


## at the west end a table with something under a silver cover: a honey cake, every morning, to be walked to. At the east end, over the Chasm, only the rail
static func _ends(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, Vector3(-END + 1.1, 0.0, -3.6)))
	k.prism("cu.#8b8475", Cd.ring(8, 0.20), 0.0, 0.70, {"ch": 0.02, "bot": false})
	k.prism("cu.#8b8475", Cd.ring(24, 0.42), 0.70, 0.76, {"ch": 0.012})
	k.lathe("silv", PackedVector2Array([v2(0.0, 0.762), v2(0.24, 0.762), v2(0.25, 0.772), v2(0.21, 0.778), v2(0.21, 0.80), v2(0.195, 0.87), v2(0.13, 0.945), v2(0.03, 0.975), v2(0.026, 0.990), v2(0.034, 1.006), v2(0.022, 1.024), v2(0.0, 1.028)]), 32)
	k.sol_cyl(Vector3.ZERO, 0.40, 0.8)
	k.pop()
	z.thing({"id": "upper.cake", "p": Vector3(-END + 1.1, 0.9, -3.6), "kind": "use"})
	for s: float in [-1.0, 1.0]:
		k.parapet("cu.cm", "ja.w", PackedVector3Array([Vector3(s * 61.6, 0.0, -7.1), Vector3(s * 61.6, 0.0, BACK)]), 1.0, {"gold": "bron", "bay": 1.9})
		k.flat("cu.#8b8475", Cd.rect2(minf(s * END, s * 62.0), -7.0, maxf(s * END, s * 62.0), BACK), 0.0)
		k.sol_floor(Cd.rect2(minf(s * END, s * 62.0), -7.0, maxf(s * END, s * 62.0), BACK), 0.0, 0.5)
		k.push(Cd.wall_frame(v2(s * END, BACK if s > 0.0 else S), v2(s * END, S if s > 0.0 else BACK), v2(s * 70.0, 8.0), 0.0))      # (the far bank's end)
		Old.lay(k, BACK - S, BANK, 31 + int(s), [], {"big": 0.6, "ragged": false, "back": true})
		k.pop()
	z.thing({"id": "upper.roar", "p": Vector3(61.4, 1.0, -3.4), "kind": "look", "reach": 2.6})
