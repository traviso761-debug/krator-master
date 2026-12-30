extends RefCounted
## THE WATER ONE STANDS UNDER (2026-12-28): the ceiling of the porch at the foot of the way up (cd_fore.gd) is a hand of water on panes of the Ancients' glass, in ribs of bronze. It comes up
## in two pipes at the back, goes out at the front, over the door, and from there down to the carriers and the steps' seven basins (cd_water.gd: keel). On it lie the boats: whoever has come over the
## lake in bad weather, and got out at the right end of it, puts one there *(p)*. Each is moored by its bow to a stone, and so they all point inward, for that is where the water comes from; and one
## sees them as the lake does. By day the daylight that comes in over the water's edge throws them, and the ribs, on the floor and the walls; by night there is a light in each. World axes.
const Cd := preload("res://citadel/cd_kit.gd")
const Life := preload("res://citadel/cd_life.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const BOATS := 38
const PANE := 5.10                    # the glass, over the porch's floor
const WATER := 5.29
const RIBS := 7
const BRONZE := "bron.d"
const WARM := Color(1.0, 0.72, 0.42)
## how many of each: of reeds; ferries, red, blue and white below; the long one, tarred; punts, bare and green; out of a tin; folded from a form; half a nut; a round one of hide
const MANY := [7, 5, 4, 3, 3, 4, 3, 5, 1, 1, 2]
const LONG := [0.54, 0.60, 0.60, 0.60, 0.66, 0.50, 0.50, 0.40, 0.26, 0.09, -0.44]
static var boats := 0                 # how many found room (the words test holds the note to it)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func v3(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func m0(zn: float, zs: float) -> float:
	return (zn + zs) * 0.5


## over the room x -a..a, z zn..zs, its floor at y0
static func draw(z: Node3D, k: Cd, a: float, y0: float, zn: float, zs: float) -> void:
	_frame(k, a, y0, zn, zs)
	k.flat("keel", Cd.rect2(-a + 0.05, zn + 0.18, a - 0.05, zs - 0.05), y0 + WATER, false)
	_vault(k, a, y0, zn, zs)
	_spill(z, k, y0, zn)
	_fleet(z, k, a, y0, zn, zs)
	Life.carp(z, v3(0, y0 + WATER - 0.02, (zn + zs) * 0.5), 3, {"half": v2(a - 0.4, (zs - zn) * 0.5 - 0.5), "size": v2(0.34, 0.52), "deep": 0.0, "pace": 0.13, "coats": [Life.RED_AND_WHITE, Life.WHITE, Life.SLATE]})
	z.area(v3(0, y0 + WATER + 0.10, m0(zn, zs) - 1.6), Vector3.UP, a * 1.7, 5.0, Color(1.0, 0.98, 0.93), 1.1, 6.0, {"role": "day", "spec": 0.0, "nogi": true})      # (the sun off the water: the vault over it is as bright as snow)
	# the day: from the vault, through the water; and the same once more from one place, so that there are shadows
	var m := (zn + zs) * 0.5
	z.area(v3(0, y0 + WATER + 0.35, m), Vector3.DOWN, a * 1.8, (zs - zn) * 0.9, Color(0.70, 1.0, 0.94), 0.16, 9.5, {"role": "day", "spec": 0.0, "nogi": true})
	z.spot(v3(0.35, y0 + 8.0, m - 1.3), v3(-0.1, y0, m + 0.5), Color(0.80, 1.0, 0.95), 4.4, 14.0, 58.0, {"role": "day", "shadow": true, "size": 0.05, "edge": 0.7, "spec": 0.12, "nogi": true, "fog": 0.6})
	z.area(v3(0, y0 + 0.35, m), Vector3.UP, 5.0, 6.4, Color(1.0, 0.93, 0.82), 0.20, 8.5, {"nogi": true, "spec": 0.0, "role": "day"})      # (and off the paving, so that one sees the hulls)
	z.probe(v3(0, y0 + 2.62, m), v3(2.0 * a + 0.3, 5.5, zs - zn + 0.5), {"box": true, "interior": true, "ambc": Color(0.42, 0.80, 0.82), "ambe": 0.17, "off": v3(0, -0.6, 0), "blend": 0.25})      # (in here it is as light as it is under water)
	# the night: what falls down between the hulls
	z.spot(v3(-0.4, y0 + 7.4, m + 0.6), v3(0.1, y0, m - 0.2), WARM, 3.0, 13.0, 62.0, {"role": "eve", "by": 0.0, "shadow": true, "size": 0.12, "edge": 0.7, "spec": 0.05, "nogi": true, "fog": 0.8})
	for q: float in [m - 2.2, m + 2.0]:
		z.omni(v3(0, y0 + 3.9, q), WARM, 0.85, 7.5, {"role": "eve", "by": 0.0, "nogi": true, "spec": 0.0})


# ------------------------------------------------------------------ bronze
static func _frame(k: Cd, a: float, y0: float, zn: float, zs: float) -> void:
	var gy := y0 + PANE
	var wy := y0 + WATER
	# the ribs: deepest in the middle, like a fish, and their ends lie on the cornice
	for j in range(1, RIBS + 1):
		var zz := lerpf(zn + 0.10, zs, float(j) / (RIBS + 1))
		var rows: Array = []
		for i in 25:
			var x := lerpf(-a - 0.02, a + 0.02, i / 24.0)
			var low := gy - 0.055 - 0.165 * (1.0 - pow(absf(x) / a, 2.0))
			rows.append(PackedVector3Array([v3(x, gy, zz - 0.030), v3(x, gy, zz + 0.030), v3(x, gy - 0.022, zz + 0.030), v3(x, gy - 0.034, zz + 0.012), v3(x, low + 0.030, zz + 0.010), v3(x, low + 0.016, zz + 0.026), v3(x, low, zz + 0.016),
				v3(x, low - 0.006, zz), v3(x, low, zz - 0.016), v3(x, low + 0.016, zz - 0.026), v3(x, low + 0.030, zz - 0.010), v3(x, gy - 0.034, zz - 0.012), v3(x, gy - 0.022, zz - 0.030)]))
		_ringed(k, BRONZE, rows)
		for s: float in [-1.0, 1.0]:      # (its shoe)
			k.bx("bron", s * a - 0.10 if s > 0.0 else -a, gy - 0.115, zz - 0.07, a if s > 0.0 else -a + 0.10, gy - 0.05, zz + 0.07, 0.012, "")
	for i in 7:      # and across them the bars that carry the panes' edges
		var x := -2.7 + 0.9 * i
		k.bx(BRONZE, x - 0.020, gy - 0.012, zn + 0.16, x + 0.020, gy + 0.004, zs, 0.0, "tns")
		k.bx(BRONZE, x - 0.007, gy - 0.050, zn + 0.16, x + 0.007, gy - 0.012, zs, 0.0, "tns")
	# the water's edge: along the walls a kerb, over the door a beam with a line of the Song on it, for whoever comes up from the lake
	for s: float in [-1.0, 1.0]:
		k.bx("bron", minf(s * a, s * (a - 0.06)), gy - 0.07, zn + 0.1, maxf(s * a, s * (a - 0.06)), wy + 0.09, zs, 0.010, "ns" + ("e" if s > 0.0 else "w"))
	k.bx("bron", -a, gy - 0.07, zs - 0.06, a, wy + 0.09, zs, 0.010, "sew")
	k.sb("bron", -a, gy - 0.30, zn + 0.02, a, wy + 0.10, zn + 0.18, 0.025, "ew")
	for y: float in [gy - 0.235, wy + 0.035]:
		k.tube("gilt.2", PackedVector3Array([v3(-a, y, zn + 0.020), v3(a, y, zn + 0.020)]), 0.013, 8)
	k.push(Cd.wall_frame(v2(2.28, zn + 0.018), v2(-2.28, zn + 0.018), v2(0, zn - 30.0), 0.0))
	k.frieze("ink.b", ["sea"], 0.0, 4.56, gy - 0.205, 0.34, 0.006, {"gold": "gilt", "mark": "star"})
	k.pop()
	# up the corners at the back it comes
	for s: float in [-1.0, 1.0]:
		var c := v3(s * (a - 0.12), 0, zs - 0.13)
		k.tube("bron", PackedVector3Array([c + v3(0, y0 + 0.02, 0), c + v3(0, wy + 0.03, 0)]), 0.042, 14, true)
		for y: float in [0.05, 1.36, 2.55, 3.74, PANE - 0.10]:
			var h := y0 + y
			k.lathe_at("bron", v2(c.x, c.z), PackedVector2Array([v2(0.042, h - 0.045), v2(0.062, h - 0.030), v2(0.064, h), v2(0.062, h + 0.030), v2(0.042, h + 0.045)]), 16)
		k.sol_cyl(c + v3(0, y0, 0), 0.05, 2.4)


## and at the front it goes: over two lips of bronze in the corners of the arch, a thread of it on each side of the door, into a stone at the foot of the jamb and from there under the paving
static func _spill(z: Node3D, k: Cd, y0: float, zn: float) -> void:
	var f := Flow.new()
	for s: float in [-1.0, 1.0]:
		var c := v3(s * 1.98, y0 + WATER - 0.02, zn - 0.02)
		k.bx("bron", c.x - 0.050, c.y - 0.035, c.z - 0.16, c.x + 0.050, c.y - 0.012, c.z + 0.06, 0.006, "s")
		for e: float in [-1.0, 1.0]:
			k.bx("bron", c.x + e * 0.050 - 0.008, c.y - 0.035, c.z - 0.15, c.x + e * 0.050 + 0.008, c.y + 0.035, c.z + 0.06, 0.004, "s")
		for j in 3:
			f.arc(c + v3((j - 1) * 0.021, -0.006, -0.15), v3((j - 1) * 0.012, 0.0, -0.10 - 0.02 * j), y0 + 0.235, 0.010, 0.006, 5, 22, 0.42, 0.55)
		var foot := v3(s * 1.98, y0, zn - 0.30)
		k.lathe_at("cu.sl", v2(foot.x, foot.z), PackedVector2Array([v2(0.27, y0), v2(0.28, y0 + 0.10), v2(0.265, y0 + 0.25), v2(0.255, y0 + 0.27), v2(0.215, y0 + 0.27), v2(0.195, y0 + 0.24), v2(0.165, y0 + 0.18), v2(0.0, y0 + 0.17)]), 22)
		k.flat("wa.basin", Cd.ring(18, 0.196, v2(foot.x, foot.z)), y0 + 0.232)
		k.sol_cyl(foot, 0.28, 0.27)
		z.hears("rill", foot + v3(0, 0.3, 0), 44.0)
	f.build(z, "Overflow", {"rate": 1.7, "far": 50.0})


## rows, each of them a closed ring round a bar
static func _ringed(k: Cd, key: String, rows: Array) -> void:
	var a: PackedVector3Array = rows[0]
	var b: PackedVector3Array = rows[1]
	var mid := Vector3.ZERO
	for q in a:
		mid += q / a.size()
	var n := (a[1] - a[0]).cross(b[0] - a[0])
	var shut: Array = rows if a[0].is_equal_approx(a[-1]) else rows.map(func(r: PackedVector3Array) -> PackedVector3Array: return r + PackedVector3Array([r[0]]))
	k.sheet(key, shut, true, 1.0 if n.dot(a[0] - mid) > 0.0 else -1.0)


# ------------------------------------------------------------------ over it
## the vault, white; what the water throws up plays on it, and what comes down through it on the walls and the floor
static func _vault(k: Cd, a: float, y0: float, zn: float, zs: float) -> void:
	k.barrel("lime.w", "persian", a, y0 + 5.0, zn, zs, {})
	for j in 6:
		var zz := lerpf(zn, zs, (j + 0.5) / 6.0)
		var line := PackedVector3Array()
		for q: Vector2 in Cd._vault_line("persian", a - 0.012, y0 + 5.0, 12):
			line.append(v3(q.x, q.y, zz))
		k.tube("gilt.2", line, 0.034, 8)
	var l := Cd._vault_line("persian", a - 0.02, y0 + 5.0, 12)
	var b := k.buf("cau.keel")
	var run := 0.0
	for j in l.size() - 1:
		var p := l[j]
		var q := l[j + 1]
		if minf(p.y, q.y) < y0 + WATER + 0.1:
			continue
		var from := b.v.size()
		k.quad("cau.keel", v3(p.x, p.y, zn + 0.2), v3(p.x, p.y, zs - 0.02), v3(q.x, q.y, zs - 0.02), v3(q.x, q.y, zn + 0.2), v3(p.y - q.y, q.x - p.x, 0) * -1.0)
		for i in range(from, b.v.size()):
			var w := b.v[i]
			b.u[i] = v2(w.z, run if absf(w.y - p.y) + absf(w.x - p.x) < 1e-3 else run + p.distance_to(q))
		run += p.distance_to(q)


## the net of light on a wall of the room (in the wall's own frame, with its openings)
static func net(k: Cd, x0: float, x1: float, h0: float, h1: float, holes: Array, out := 0.012) -> void:
	k.skin("net.keel", x0, x1, h0, h1, holes, out)


# ------------------------------------------------------------------ the boats
static func _fleet(z: Node3D, k: Cd, a: float, y0: float, zn: float, zs: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7741
	var mid := v3(0, y0 + WATER, (zn + zs) * 0.5)
	var kinds: Array = []
	for j in MANY.size():
		for q in int(MANY[j]):
			kinds.append(j)
	for i in range(kinds.size() - 1, 0, -1):      # (as they came)
		var j := rng.randi() % (i + 1)
		var t: int = kinds[i]
		kinds[i] = kinds[j]
		kinds[j] = t
	# each at its stone: the stone lies on the glass, a boat's length to the south
	var stones: Array[Vector3] = []
	var sizes := PackedFloat32Array()
	for i in kinds.size():
		var kind: int = kinds[i]
		var size := rng.randf_range(1.35, 1.95) if kind < 8 else 1.35
		var l := absf(float(LONG[kind])) * size
		for turn in 900:
			var p := v3(rng.randf_range(-a + 0.42, a - 0.42), 0, rng.randf_range(zn + 0.55 + l, zs - 0.35))
			var ok := true
			for j in stones.size():
				var d := (p - v3(0, 0, l * 0.5)) - (stones[j] - v3(0, 0, sizes[j] * 0.5))
				if v2(d.x * 2.1, d.z).length() < (l + sizes[j]) * 0.5 + 0.16:
					ok = false
					break
			if ok:
				stones.append(p)
				sizes.append(l)
				break
	boats = stones.size()
	for i in stones.size():
		k.push(Transform3D(Basis(Vector3.UP, i * 1.3).scaled(v3(1.0, 0.62, 0.8)), stones[i] + v3(0, y0 + PANE + 0.030, 0.0)))
		k.ball("river", Vector3.ZERO, 0.030 + 0.010 * sin(i * 2.1), 8, 1.0)
		k.pop()
	# a kind, a mesh; they swing at their moorings, and stir a little
	var of: Array = []
	for kind in MANY.size():
		var p := Cd.new()
		_boat(p, kind)
		var one: Node3D = z.mover("Votive%d" % kind, p, Transform3D.IDENTITY, false)
		var mine: Array = []
		for i in boats:
			if int(kinds[i]) == kind:
				mine.append(i)
		var got: Array = []
		for c: Node in one.get_children():
			var g := c as MeshInstance3D
			if g == null or g.mesh == null or g.has_meta("shade"):
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = g.mesh
			mm.instance_count = mine.size()
			var n := MultiMeshInstance3D.new()
			n.name = "Votive%d_%d" % [kind, got.size()]
			n.multimesh = mm
			n.material_override = g.material_override
			n.layers = z.call("layers")
			n.custom_aabb = AABB(v3(-a, y0 + PANE, zn), v3(2.0 * a, 1.2, zs - zn))
			n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			n.set_meta("moves", true)
			z.add_child(n)
			got.append(mm)
		one.visible = false
		of.append([mine, got])
	var water := z.mats.mat("keel") as ShaderMaterial
	var web := z.mats.mat("net.keel") as ShaderMaterial
	for m: ShaderMaterial in [water, web]:
		m.set_shader_parameter("mid", mid)
		m.set_shader_parameter("half_", v2(a - 0.05, (zs - zn) * 0.5))
	web.set_shader_parameter("ribs", (zs - zn - 0.10) / (RIBS + 1))
	web.set_shader_parameter("first", 0.10)
	web.set_shader_parameter("from", v3(0.35, 8.0 - WATER, -1.3))
	var clock := [0.0]
	var here := PackedVector4Array()
	here.resize(BOATS)
	for i in BOATS:
		here[i] = Vector4(90.0 + i, 90.0, 0.0, 0.5)
	z.tick(func(dt: float) -> void:
		clock[0] = fmod(float(clock[0]) + dt, 36000.0)
		var T: float = clock[0]
		var d: Dictionary = z.host.get("daylight") if z.host != null else {}
		var day := clampf(float(d.get("day", 1.0)), 0.0, 1.0)
		for q: Array in of:
			var mine: Array = q[0]
			for n in mine.size():
				var i: int = mine[n]
				var yaw := 0.12 * sin(T * 0.13 + i * 1.7) + 0.06 * sin(T * 0.31 + i * 2.9) + 0.05 * sin(i * 5.1)
				var l := sizes[i]
				var b := Basis(Vector3.UP, yaw)
				var p := stones[i] + b * v3(0, 0, -0.5 * l - 0.05 - 0.015 * sin(T * 0.4 + i)) + v3(0, y0 + WATER - 0.044 * l / absf(float(LONG[int(kinds[i])])) + 0.004 * sin(T * 1.3 + i * 2.2), 0)
				var s := l / absf(float(LONG[int(kinds[i])]))
				var xf := Transform3D((b * Basis(Vector3.BACK, 0.035 * sin(T * 0.9 + i * 1.1)) * Basis(Vector3.RIGHT, 0.018 * sin(T * 1.1 + i * 0.7))).scaled(Vector3.ONE * s), p)
				for mm: MultiMesh in q[1]:
					mm.set_instance_transform(n, xf)
				here[i] = Vector4(p.x - mid.x, p.z - mid.z, yaw, l * signf(float(LONG[int(kinds[i])])))
		water.set_shader_parameter("boat", here)
		web.set_shader_parameter("boat", here)
		if d.has("to"):
			var to: Vector3 = (z.global_transform.basis.inverse() * (d["to"] as Vector3)).normalized() if z.is_inside_tree() else d["to"]
			web.set_shader_parameter("to_sun", to)
			water.set_shader_parameter("to_sun", to)
		water.set_shader_parameter("flames", clampf(float(d.get("dark", 0.0)), 0.0, 1.0))
		water.set_shader_parameter("sky", Vector3(0.50, 0.72, 1.0) * (0.02 + 1.55 * day))
		water.set_shader_parameter("lime", Vector3(0.84, 0.90, 0.86) * (0.010 + 0.95 * day)))
	# how deep the lake is: a line with a lead on it, and a knot for every hundred metres; the wall behind it is painted by it
	var x := 2.62
	var c := v3(x, 0, zs - 0.075)
	k.tube("rope", PackedVector3Array([c + v3(0, y0 + 4.93, 0.05), c + v3(0, y0 + 4.90, 0), c + v3(0.004, y0 + 2.4, 0.004), c + v3(0, y0 + 0.34, 0)]), 0.0042, 6)
	for j in 9:
		k.ball("rope", c + v3(0.002, y0 + 1.36 + 0.3233 * (j + 1) - 0.02, 0.002), 0.013, 8, 0.8)
	k.lathe_at("rf.pb", v2(c.x, c.z), PackedVector2Array([v2(0.0, y0 + 0.13), v2(0.030, y0 + 0.14), v2(0.034, y0 + 0.17), v2(0.024, y0 + 0.31), v2(0.008, y0 + 0.345), v2(0.0, y0 + 0.35)]), 10)
	z.thing({"id": "fore.depth", "p": v3(2.4, y0 + 2.2, zs - 0.1), "kind": "look", "reach": 3.2})
	z.thing({"id": "fore.boats", "p": v3(0.0, y0 + 4.3, zn + 2.5), "kind": "look", "reach": 4.4})


## a hull half a metre long, bow to the south: L, B, H its length, breadth and height, up how much its ends rise, full how broad it stays towards them
static func _hull(p: Cd, out: String, inn: String, L: float, B: float, H: float, up: float, full: float) -> void:
	for side: float in [1.0, -1.0]:
		var rows: Array = []
		for j in 19:
			var u := -1.0 + j / 9.0
			var b := B * 0.5 * pow(maxf(0.0, 1.0 - pow(absf(u), full)), 0.62) * (1.0 if side > 0.0 else 0.86)
			var y0 := up * 0.72 * pow(absf(u), 3.2) + (0.0 if side > 0.0 else 0.008)
			var y1 := H + up * pow(absf(u), 2.6)
			var row := PackedVector3Array()
			for i in 11:
				var v := -1.0 + i / 5.0
				row.append(Vector3(signf(v) * b * pow(absf(v), 0.55), lerpf(y0, y1, pow(absf(v), 2.2)), u * L * 0.5))
			rows.append(row)
		p.sheet(out if side > 0.0 else inn, rows, false, side)


## how they are made (their length along z, the bow to the south, their keel at 0). One sees them from below: so it is the hulls that are done well, and over the rim only what shows past it
static func _boat(p: Cd, what: int) -> void:
	match what:
		0:      # of reeds, as they build them on the high lake: two bundles, bound, and both ends turned up
			for q: Array in [[-0.040, 0.0, 0.038], [0.040, 0.0, 0.038], [0.0, 0.028, 0.030]]:
				var pts := PackedVector3Array()
				var rr := []
				for j in 15:
					var u := -1.0 + j / 7.0
					pts.append(Vector3(float(q[0]) * (1.0 - pow(absf(u), 3.0)), 0.036 + float(q[1]) + 0.13 * pow(absf(u), 3.4), u * 0.27))
					rr.append(maxf(float(q[2]) * sqrt(maxf(0.0, 1.0 - pow(absf(u), 2.6))), 0.007))
				p.tube("reedm", pts, rr, 12, true)
			for j in 11:
				var u := -0.86 + 0.172 * j
				var ring := PackedVector3Array()
				for i in 17:
					var t := TAU * i / 16.0
					ring.append(Vector3(cos(t) * 0.081 * sqrt(1.0 - 0.78 * u * u), 0.046 + 0.13 * pow(absf(u), 3.4) + sin(t) * 0.047 * sqrt(1.0 - 0.72 * u * u), u * 0.27))
				p.tube("rope", ring, 0.0032, 5)
			_candle(p, 0.0, 0.075, 0.02)
		1, 2, 3:      # ferries: a plank keel, painted under the water's line, each its own colour
			var under: String = ["wd.#6e2a20", "wd.#24465c", "wd.#b8ab8c"][what - 1]
			_hull(p, under, "oak", 0.60, 0.165, 0.072, 0.080, 2.8)
			_keel(p, "oak.d", 0.60, 0.080)
			_strakes(p, "oak.d", 0.60, 0.165, 0.072, 0.080, 2.8, [0.42, 0.70])
			p.bx("oak.d", -0.006, 0.030, 0.262, 0.006, 0.135, 0.318, 0.001)      # (the rudder, on its post)
			_candle(p, 0.0, 0.020, -0.08)
		4:      # the long one, tarred, and its oars are out
			_hull(p, "blkw", "wd.#6e2a20", 0.66, 0.122, 0.066, 0.085, 3.0)
			_keel(p, "blkw", 0.66, 0.085)
			_strakes(p, "oak", 0.66, 0.122, 0.066, 0.085, 3.0, [0.94])
			for e: float in [-1.0, 1.0]:
				for j in 7:
					var zz := -0.195 + 0.062 * j
					p.tube("oak", PackedVector3Array([Vector3(e * 0.035, 0.074, zz + 0.010), Vector3(e * 0.150, 0.020, zz - 0.010)]), 0.0026, 5)
					p.bx("oak", minf(e * 0.142, e * 0.186), 0.004, zz - 0.0215, maxf(e * 0.142, e * 0.186), 0.022, zz - 0.0095, 0.002)
			_candle(p, 0.0, 0.020, 0.10)
		5, 6:      # a fisher's punt, flat below, its pole laid in it
			_hull(p, "wal.p" if what == 5 else "wd.#3c5a44", "wal.p", 0.50, 0.165, 0.046, 0.030, 7.0)
			for j in 3:
				p.bx("oak.d", -0.052 + 0.045 * j, -0.004, -0.17, -0.038 + 0.045 * j, 0.004, 0.17, 0.001)
			p.tube("oak.d", PackedVector3Array([Vector3(0.05, 0.052, 0.22), Vector3(-0.03, 0.066, -0.33)]), 0.0042, 6)
			p.bx("oak.d", -0.070, 0.034, -0.09, 0.070, 0.042, -0.055, 0.001)
			_candle(p, 0.02, 0.014, 0.03)
		7:      # cut out of a tin, and its seam runs where the keel would be
			_hull(p, "tin", "copp", 0.40, 0.130, 0.052, 0.045, 2.2)
			p.bx("copp.k", -0.003, -0.003, -0.10, 0.003, 0.003, 0.11, 0.001)
			_candle(p, 0.0, 0.012, 0.0)
		8:      # folded out of a form, and waxed
			for e: float in [-1.0, 1.0]:
				p.panel("page.f", Vector3(e * 0.002, 0.0, e * 0.075), Vector3(e * 0.002, 0.0, -e * 0.075), Vector3(e * 0.052, 0.076, -e * 0.130), Vector3(e * 0.052, 0.076, e * 0.130), Vector3(e, -0.4, 0))
				p.panel("page.f", Vector3(e * 0.0015, 0.0, -e * 0.075), Vector3(e * 0.0015, 0.0, e * 0.075), Vector3(e * 0.0515, 0.076, e * 0.130), Vector3(e * 0.0515, 0.076, -e * 0.130), Vector3(-e, 0.4, 0))
				p.face("page.f", PackedVector3Array([Vector3(e * 0.001, 0.012, 0.060), Vector3(e * 0.001, 0.012, -0.060), Vector3(e * 0.001, 0.120, 0.0)]), Vector3(e, 0, 0))
		9:      # half a nut
			var bowl := PackedVector2Array()
			for j in 7:
				var t := j / 6.0
				bowl.append(Vector2(0.022 * sin(t * PI * 0.5), 0.022 * (1.0 - cos(t * PI * 0.5))))
			p.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 1.9)), Vector3.ZERO))
			p.lathe("wal", bowl, 18)
			bowl.reverse()
			for j in bowl.size():
				bowl[j] = bowl[j] * 0.90 + Vector2(0.0, 0.0022)
			p.lathe("oak", bowl, 14, 0.0, TAU, true)
			p.pop()
		_:      # a round one, of willow with a hide drawn over it, as they fish the reeds with
			var rows := [PackedVector2Array(), PackedVector2Array()]
			for j in 9:
				var t := j / 8.0
				var q := Vector2(0.200 * pow(sin(t * PI * 0.5), 0.72), 0.090 * pow(t, 2.6))
				rows[0] = _with2(rows[0], q)
				rows[1] = _with2(rows[1], Vector2(q.x * 0.965, q.y + 0.005))
			p.lathe("hide.#4a3524", rows[0], 30)
			var inn: PackedVector2Array = rows[1]
			inn.reverse()
			p.lathe("oak", inn, 24, 0.0, TAU, true)
			for j in 8:      # (its ribs press through)
				var arc := PackedVector3Array()
				var x := -0.150 + 0.0429 * j
				var half := sqrt(maxf(0.0, 0.190 * 0.190 - x * x))
				for i in 11:
					var w := -1.0 + i / 5.0
					var r := Vector2(x, w * half).length() / 0.200
					arc.append(Vector3(x, 0.090 * pow(r, 3.4) - 0.0012, w * half))
				p.tube("hide.#4a3524", arc, 0.0030, 5)
			p.tube("wick", _hoop(0.200, 0.092), 0.007, 6)
			_candle(p, 0.0, 0.010, 0.0)


static func _with2(a: PackedVector2Array, p: Vector2) -> PackedVector2Array:
	a.append(p)
	return a


static func _hoop(r: float, y: float) -> PackedVector3Array:
	var l := PackedVector3Array()
	for j in 29:
		l.append(Vector3(cos(TAU * j / 28.0) * r, y, sin(TAU * j / 28.0) * r))
	return l


## the end of a candle, for the night
static func _candle(p: Cd, x: float, y: float, zz: float) -> void:
	p.lathe_at("candle", Vector2(x, zz), PackedVector2Array([Vector2(0.014, y), Vector2(0.013, y + 0.050), Vector2(0.0, y + 0.052)]), 8)


static func _keel(p: Cd, key: String, L: float, up: float) -> void:
	var l := PackedVector3Array()
	for j in 19:
		var u := -1.0 + j / 9.0
		l.append(Vector3(0.0, up * 0.72 * pow(absf(u), 3.2) - 0.004, u * L * 0.5 * 1.012))
	p.tube(key, l, 0.0066, 6, true)


## where one plank laps over the next: lines along the hull, at these shares of the way from the keel to the rim
static func _strakes(p: Cd, key: String, L: float, B: float, H: float, up: float, full: float, at: Array) -> void:
	for v: float in at:
		for s: float in [-1.0, 1.0]:
			var l := PackedVector3Array()
			for j in 19:
				var u := -1.0 + j / 9.0
				var b := B * 0.5 * pow(maxf(0.0, 1.0 - pow(absf(u), full)), 0.62)
				l.append(Vector3(s * (b * pow(v, 0.55) + 0.0008), lerpf(up * 0.72 * pow(absf(u), 3.2), H + up * pow(absf(u), 2.6), pow(v, 2.2)) - 0.0006, u * L * 0.5))
			p.tube(key, l, 0.0024, 5)
