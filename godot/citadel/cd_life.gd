extends RefCounted
## WHAT LIVES IN THE GROUNDS: carp in the pools, butterflies over the beds, swallows over the courts, and the two storks of the Keeper's day book ("Storks: two."). Every swarm is one
## MultiMesh and all of its going about is in its shader, so that nothing here costs the processor anything. All of them have the size they have in life. By night only the carp are there.
## Off: --fx-off=cd_life

const CS := "res://citadel/shaders/"
const Plants := preload("res://citadel/cd_plants.gd")
## the coats of the carp (cd_carp.gdshader)
const RED_AND_WHITE := 0
const GOLD := 1
const RED := 2
const WHITE := 3
const SLATE := 4
const BLACK_AND_GOLD := 5
const WILD := 6
## the wings (data/art/fly.png)
const MORPHO := 0
const SWALLOWTAIL := 1
const FRITILLARY := 2
const PALE := 3
const HELICON := 4
const BIRDWING := 5
## what a butterfly sits down on (a key of cd_plants.gd's CARDS, or how such keys begin)
const FLOWERS := ["cup.", "quin", "thule.", "boon.", "lupin", "penst", "poppy", "daisy", "eve", "salvia", "aster", "firelily", "fireweed", "spike", "lobelia", "spider", "flax", "indigo", "woad", "saffron", "osmanthus", "orchid", "iris", "treelily", "clover"]


static var _fly: ImageTexture = null


## the six right wings (tools/make_wings.py), read as the other pictures of data/art are: without an import
static func _wings() -> ImageTexture:
	if _fly == null:
		var im := Image.load_from_file(ProjectSettings.globalize_path("res://citadel/data/art/fly.png"))
		im.convert(Image.FORMAT_RGBA8)
		im.fix_alpha_edges()
		im.generate_mipmaps()
		_fly = ImageTexture.create_from_image(im)
	return _fly


static func _on() -> bool:
	return KFxSwitch.on("cd_life")


static func _mesh(V: PackedVector3Array, U: PackedVector2Array, I: PackedInt32Array) -> ArrayMesh:
	var N := PackedVector3Array()
	N.resize(V.size())
	for j in range(0, I.size(), 3):      # (clockwise is the front)
		var n := -(V[I[j + 1]] - V[I[j]]).cross(V[I[j + 2]] - V[I[j]])
		for q in 3:
			N[I[j + q]] += n
	for j in N.size():
		N[j] = N[j].normalized() if N[j].length() > 1e-9 else Vector3.UP
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = V
	a[Mesh.ARRAY_NORMAL] = N
	a[Mesh.ARRAY_TEX_UV] = U
	a[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


## a spindle along z: [[z, radius]...], n sides; every point of it with the UV that `uv` gives for its angle's sine (1 its back, -1 its belly)
static func _spindle(V: PackedVector3Array, U: PackedVector2Array, I: PackedInt32Array, line: Array, n: int, uv: Callable) -> void:
	var from := V.size()
	for q: Array in line:
		for j in n:
			var a := TAU * j / n
			V.append(Vector3(cos(a) * float(q[1]), sin(a) * float(q[1]) + (float(q[2]) if q.size() > 2 else 0.0), q[0]))
			U.append(uv.call(sin(a), q[0]))
	for i in line.size() - 1:
		for j in n:
			var a := from + i * n + j
			var b := from + i * n + (j + 1) % n
			I.append_array(PackedInt32Array([a, b, a + n, b, b + n, a + n]))


static func _swarm(z: Node3D, nm: String, mesh: ArrayMesh, shader: String, spots: PackedVector3Array, kinds: Array, of: int, room: AABB, set_: Dictionary, seed_: int) -> MultiMeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = spots.size()
	for j in spots.size():
		mm.set_instance_transform(j, Transform3D(Basis.IDENTITY, spots[j]))
		mm.set_instance_color(j, Color((float(kinds[j % kinds.size()]) + 0.5) / of, 0.0, 0.0))
		mm.set_instance_custom_data(j, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	var m := ShaderMaterial.new()
	m.shader = load(CS + shader + ".gdshader")
	for k: String in set_:
		m.set_shader_parameter(k, set_[k])
	var n := MultiMeshInstance3D.new()
	n.name = nm
	n.multimesh = mm
	n.material_override = m
	n.custom_aabb = room
	n.layers = z.call("layers")
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	n.set_meta("homes", spots)
	n.add_to_group("no_twin")      # (too small, or too high, to be drawn a second time under a black water)
	z.add_child(n)
	return n


## n carp in a pool whose water lies at c. o: half = half its sides, or ring = Vector2(r0, r1) round something that stands in it; coats, size = Vector2(least, greatest) in metres,
## deep, water = what a hand of it lets through
static func carp(z: Node3D, c: Vector3, n: int, o := {}) -> void:
	if not _on():
		return
	var V := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	const N := 16
	for j in N + 1:
		var s := float(j) / N
		for x: float in [-1.0, 1.0]:
			V.append(Vector3(x * 0.24, 0.0, s - 0.5))
			U.append(Vector2(x, s))
		if j < N:
			I.append_array(PackedInt32Array([2 * j, 2 * j + 1, 2 * j + 2, 2 * j + 1, 2 * j + 3, 2 * j + 2]))
	var half: Vector2 = o.get("half", Vector2(2.0, 2.0))
	var ring: Vector2 = o.get("ring", Vector2.ZERO)
	var w := half if ring.y <= 0.0 else Vector2.ONE * ring.y
	var spots := PackedVector3Array()
	spots.resize(n)
	spots.fill(c)
	var mi := _swarm(z, "Carp", _mesh(V, U, I), "cd_carp", spots, o.get("coats", [RED_AND_WHITE, GOLD, WILD, RED, SLATE, WHITE, WILD, BLACK_AND_GOLD]), 7,
		AABB(c - Vector3(w.x + 0.7, 0.1, w.y + 0.7), Vector3(2.0 * w.x + 1.4, 0.2, 2.0 * w.y + 1.4)),
		{"half_": half - Vector2.ONE * 0.12, "ring": ring, "size": o.get("size", Vector2(0.28, 0.62)), "deep": o.get("deep", 0.16), "pace": o.get("pace", 0.17), "water": o.get("water", Vector3(0.62, 0.86, 0.80))}, hash(str(z.get("id")) + str(c)))
	(mi.material_override as ShaderMaterial).render_priority = 2      # (after the water it lies in)


## n butterflies at home on flowers the zone has sown so far (z.grow()): to be called when its beds are done. o: kinds, wide = how far they go, inside = Rect2 of the plan, size
static func flutter(z: Node3D, n: int, o := {}) -> void:
	if not _on():
		return
	var g: RefCounted = z.call("grow")
	var on: Dictionary = g.get("at")
	var inside: Rect2 = o.get("inside", Rect2(-1e4, -1e4, 2e4, 2e4))
	var homes := PackedVector3Array()
	for key: String in on:
		if not Plants.CARDS.has(key) or not FLOWERS.any(func(q: String) -> bool: return key.begins_with(q)):
			continue
		var h: float = Plants.CARDS[key][3]
		for t: Transform3D in on[key]:
			if inside.has_point(Vector2(t.origin.x, t.origin.z)):
				homes.append(t.origin + t.basis.y * h * 0.90)
	if homes.is_empty():
		push_warning("cd_life: no flowers in %s for a butterfly to sit on" % str(z.get("id")))
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(z.get("id")) + "fly")
	var spots := PackedVector3Array()
	var room := AABB(homes[0], Vector3.ZERO)
	var by := 0      # (a plant they like, and its neighbours in the same bed: four to nine of them there, and none on the next)
	var left := 0
	for j in n:
		if left <= 0:
			by = rng.randi() % homes.size()
			left = rng.randi_range(4, 9)
		left -= 1
		var p := homes[clampi(by + rng.randi_range(-9, 9), 0, homes.size() - 1)]
		spots.append(p)
		room = room.expand(p)
	var V := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	for s: float in [1.0, -1.0]:
		var q := V.size()
		V.append_array(PackedVector3Array([Vector3(0, 0, -0.48), Vector3(s, 0, -0.48), Vector3(s, 0, 0.52), Vector3(0, 0, 0.52)]))
		U.append_array(PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]))
		I.append_array(PackedInt32Array([q, q + 1, q + 2, q, q + 2, q + 3] if s > 0.0 else [q, q + 2, q + 1, q, q + 3, q + 2]))
	_spindle(V, U, I, [[-0.32, 0.018], [-0.27, 0.040], [-0.20, 0.036], [-0.06, 0.052], [0.08, 0.034], [0.42, 0.010]], 5, func(_a: float, _z: float) -> Vector2: return Vector2(-1.0, 0.0))
	for s: float in [1.0, -1.0]:      # (its feelers)
		var q := V.size()
		V.append_array(PackedVector3Array([Vector3(s * 0.012, 0.012, -0.31), Vector3(s * 0.034, 0.012, -0.30), Vector3(s * 0.19, 0.07, -0.62)]))
		U.append_array(PackedVector2Array([Vector2(-1, 0), Vector2(-1, 0), Vector2(-1, 0)]))
		I.append_array(PackedInt32Array([q, q + 1, q + 2]))
	var wide: Vector3 = o.get("wide", Vector3(2.6, 1.2, 2.6))
	var kinds: Array = o.get("kinds", [MORPHO, SWALLOWTAIL, FRITILLARY, PALE, HELICON, BIRDWING, PALE, FRITILLARY])
	_swarm(z, "Butterflies", _mesh(V, U, I), "cd_flutter", spots, kinds, 6, room.grow(maxf(wide.x, wide.z) * 1.4),
		{"wings": _wings(), "wide": wide, "size": o.get("size", Vector2(0.036, 0.064))}, hash(str(z.get("id")) + "own"))


## the half of a wing from [[span, fore, hind, up]...], and its mirror; k: its colour, tip: another one from that span on
static func _wing(V: PackedVector3Array, U: PackedVector2Array, I: PackedInt32Array, line: Array, k: float, tip := 2.0, kt := 0.0, trail := 0.0) -> void:
	for s: float in [1.0, -1.0]:
		for j in line.size() - 1:
			var a: Array = line[j]
			var b: Array = line[j + 1]
			for part in (2 if trail > 0.0 else 1):      # (the flight feathers behind may have a colour of their own)
				var q := V.size()
				for e: Array in [a, b]:
					var fore: float = e[1]
					var hind: float = e[2]
					var mid := lerpf(fore, hind, 1.0 - trail)
					var z0 := fore if part == 0 else mid
					var z1 := (mid if trail > 0.0 else hind) if part == 0 else hind
					for zz: float in [z0, z1]:
						V.append(Vector3(s * float(e[0]), e[3], zz))
						U.append(Vector2(maxf(float(e[0]), 0.001), kt if part == 1 or float(a[0]) >= tip else k))
				I.append_array(PackedInt32Array([q, q + 2, q + 3, q, q + 3, q + 1] if s > 0.0 else [q, q + 3, q + 2, q, q + 1, q + 3]))


## n swallows in a room 2 × wide about c
static func swallows(z: Node3D, c: Vector3, wide: Vector3, n: int, o := {}) -> void:
	if not _on():
		return
	var V := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	_spindle(V, U, I, [[-0.46, 0.004], [-0.40, 0.030], [-0.32, 0.066], [-0.20, 0.084], [-0.02, 0.092], [0.14, 0.074], [0.32, 0.036], [0.44, 0.010]], 7,
		func(a: float, zz: float) -> Vector2: return Vector2(0.0, 0.0 if a > -0.15 else 3.0 if zz < -0.25 else 1.0))
	_wing(V, U, I, [[0.05, -0.20, 0.10, 0.03], [0.28, -0.30, 0.03, 0.04], [0.52, -0.25, 0.04, 0.03], [0.78, -0.02, 0.17, 0.02], [1.0, 0.33, 0.345, 0.0]], 2.0)
	for s: float in [1.0, -1.0]:      # the fork of its tail
		var q := V.size()
		V.append_array(PackedVector3Array([Vector3(s * 0.008, 0.0, 0.30), Vector3(s * 0.060, 0.0, 0.40), Vector3(s * 0.170, 0.0, 0.95), Vector3(s * 0.020, 0.0, 0.56)]))
		U.append_array(PackedVector2Array([Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]))
		I.append_array(PackedInt32Array([q, q + 1, q + 2, q, q + 2, q + 3] if s > 0.0 else [q, q + 2, q + 1, q, q + 3, q + 2]))
	var spots := PackedVector3Array()
	spots.resize(n)
	spots.fill(c)
	_swarm(z, "Swallows", _mesh(V, U, I), "cd_bird", spots, [0], 1, AABB(c - wide * 1.05, wide * 2.1),
		{"wide": wide, "pace": o.get("pace", 9.0), "size": 0.170, "rate": 40.0, "beats": 0.80, "glide": 0.48, "col0": Color("141a34"), "col1": Color("cdbda6"), "col2": Color("1a1c28"), "col3": Color("6e2f1c")}, hash(str(z.get("id")) + "swallow" + str(c)))


## the storks, going round over the tower on the warm air: 2.1 m from tip to tip, white, the hands and the hinder edge of the wings black, beak and legs red
static func storks(z: Node3D, c: Vector3, wide: Vector3, n := 2) -> void:
	if not _on():
		return
	var V := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	_spindle(V, U, I, [[-0.72, 0.003], [-0.55, 0.013]], 5, func(_a: float, _z: float) -> Vector2: return Vector2(0.0, 3.0))
	_spindle(V, U, I, [[-0.55, 0.020], [-0.50, 0.034], [-0.42, 0.024], [-0.28, 0.034], [-0.16, 0.078], [0.02, 0.096], [0.20, 0.060], [0.36, 0.020]], 8, func(_a: float, _z: float) -> Vector2: return Vector2(0.0, 0.0))
	for s: float in [1.0, -1.0]:
		var q := V.size()
		V.append_array(PackedVector3Array([Vector3(s * 0.014, -0.01, 0.26), Vector3(s * 0.030, -0.01, 0.26), Vector3(s * 0.030, -0.02, 0.74), Vector3(s * 0.016, -0.02, 0.74)]))
		U.append_array(PackedVector2Array([Vector2(0, 3), Vector2(0, 3), Vector2(0, 3), Vector2(0, 3)]))
		I.append_array(PackedInt32Array([q, q + 1, q + 2, q, q + 2, q + 3]))
	_wing(V, U, I, [[0.05, -0.18, 0.16, 0.04], [0.30, -0.20, 0.17, 0.05], [0.55, -0.18, 0.18, 0.05], [0.72, -0.15, 0.17, 0.05]], 0.0, 2.0, 2.0, 0.45)
	for s: float in [1.0, -1.0]:      # (the hand: five feathers, spread)
		for j in 5:
			var a := lerpf(-0.10, 0.62, j / 4.0)
			var root := Vector3(s * 0.71, 0.05, lerpf(-0.13, 0.13, j / 4.0))
			var tip := root + Vector3(s * cos(a), 0.10, sin(a)) * lerpf(0.30, 0.22, j / 4.0)
			var w := Vector3(-s * sin(a), 0, cos(a)) * 0.034
			var q := V.size()
			V.append_array(PackedVector3Array([root - w, tip - w * 0.4, tip + w * 0.4, root + w]))
			U.append_array(PackedVector2Array([Vector2(0.72, 2), Vector2(1, 2), Vector2(1, 2), Vector2(0.72, 2)]))
			I.append_array(PackedInt32Array([q, q + 1, q + 2, q, q + 2, q + 3] if s > 0.0 else [q, q + 2, q + 1, q, q + 3, q + 2]))
	var spots := PackedVector3Array()
	spots.resize(n)
	spots.fill(c)
	_swarm(z, "Storks", _mesh(V, U, I), "cd_bird", spots, [0], 1, AABB(c - wide * 1.3, wide * 2.6),
		{"wide": wide, "pace": 8.0, "size": 1.05, "rate": 9.0, "beats": 0.42, "glide": 0.88, "round_": 1.0, "col0": Color("d8d4c8"), "col1": Color("d8d4c8"), "col2": Color("15151a"), "col3": Color("8e2f1c")}, hash("stork"))
