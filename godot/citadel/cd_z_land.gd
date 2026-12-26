extends RefCounted
## THE LAND ROUND THE CITADEL (2026-12-24), for the scene that stands by itself: *so twice five miles of fertile ground*. The bluff it stands on, the bench half way down, the
## lake a hundred and seventy metres below, the Alph on its way there past the east wall, the town on its slopes (cd_town.gd: every lot in its place), the mountains
## over the water as the scale model has them. In the open world all this is there already, and the mount leaves this file out.
const Cd := preload("res://citadel/cd_kit.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Town := preload("res://citadel/cd_town.gd")
const Place := preload("res://citadel/cd_place.gd")
const SHADER := preload("res://citadel/shaders/cd_land.gdshader")
const TEX := "res://data/ground_layers/xanadu/tex/"
const FINE := Rect2(-240, -140, 480, 144)
const MID := Rect2(-400, -420, 800, 940)
const FORE := Rect2(-32, -38, 64, 47)        # under the great stairs there is no need of ground (from the face of the lower flight on: any further and it lies in the porch's mouth)
const WALLS := Rect2(-206, 0, 412, 242)
const GATE := Rect2(168, 240, 12, 8)          # nor under the Gate of Loads, whose floor lies lower (cd_z_yard.gd draws it)
const TOWER := Rect2(-8, 240, 20, 8)          # nor under the Water Tower's gate (cd_shell_tower.gd draws what lies before it)
const ALPH := [[315, 476], [292, 276], [268, 86], [252, -39], [232, -199], [208, -319], [195, -428]]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static var _mat: ShaderMaterial = null
static func stuff(far := false) -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = SHADER
		for q: Array in [["grass_a", "layer_0_valley_floor.albedo", true], ["grass_n", "layer_0_valley_floor.nr", false], ["shingle_a", "layer_1_lake_shore.albedo", true]]:
			var im: Image = KratorCook.image_file(TEX + str(q[1]) + ".webp", "albedo" if q[2] else "data", true)
			if im == null or im.is_empty():
				push_warning("cd_land: no picture %s (git lfs pull)" % q[1])
				continue
			if not im.has_mipmaps():
				im.generate_mipmaps()
			_mat.set_shader_parameter(q[0], ImageTexture.create_from_image(im))
		for q: Array in [["yard_a", "ground.grass_path_3", "albedo"], ["step_a", "ground.steppe", "albedo"], ["step_n", "ground.steppe", "normal"],
				["puna_a", "ground.puna", "albedo"], ["puna_n", "ground.puna", "normal"], ["turf_a", "ground.turf.native", "albedo"], ["lime_a", "rock.limestone.karst", "albedo"], ["lime_n", "rock.limestone.karst", "normal"],
				["red_a", "rock.sandstone.red", "albedo"], ["red_n", "rock.sandstone.red", "normal"], ["slate_a", "rock.rock_boulder_dry", "albedo"], ["slate_n", "rock.rock_boulder_dry", "normal"]]:      # (the library's own)
			var im := Image.new()
			if im.load(ProjectSettings.globalize_path("res://").path_join("../core/materials/library/%s/%s.jpg" % [q[1], q[2]])) != OK:
				push_warning("cd_land: no picture %s (git lfs pull)" % q[1])
				continue
			im.generate_mipmaps(str(q[2]) == "normal")
			_mat.set_shader_parameter(q[0], ImageTexture.create_from_image(im))
	if not far:
		return _mat
	var m: ShaderMaterial = _mat.duplicate()
	m.set_shader_parameter("far_land", 1.0)
	return m


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var t0 := Time.get_ticks_msec()
	var lived := Town.cover()
	var col := func(x: float, zz: float) -> Color: return Color(0.0, Town.lived(lived, x, zz), 0.0)
	var fine_: Callable = func(x: float, zz: float) -> Vector3: return _cliff(x, zz)
	add(z, "Bluff", Ground.patch(FINE.position.x, FINE.position.y, FINE.end.x, FINE.end.y, 1.0, [FORE, WALLS], fine_, col), stuff())
	add(z, "Slopes", Ground.patch(MID.position.x, MID.position.y, MID.end.x, MID.end.y, 4.0, [FINE.grow(-8.0), WALLS, GATE, TOWER], func(x: float, zz: float) -> Vector3:
		return Vector3(x, Ground.town(x, zz) - (1.2 if FINE.grow(-0.5).has_point(v2(x, zz)) else 0.0), zz), col), stuff())
	add(z, "Hills", Ground.patch(-1600, -2004, 1600, 1196, 16.0, [MID.grow(-24.0)], func(x: float, zz: float) -> Vector3:
		return Vector3(x, Ground.far(x, zz) - (3.5 if MID.grow(-1.0).has_point(v2(x, zz)) else 0.0), zz), col), stuff())
	var known := Rect2(-1600, -2004, 3200, 3200)
	add(z, "Mountains", Ground.patch(-8000, -8404, 8000, 7596, 64.0, [known.grow(-96.0)], func(x: float, zz: float) -> Vector3:
		return Vector3(x, Ground.far(x, zz) - (18.0 if known.grow(-1.0).has_point(v2(x, zz)) else 0.0), zz), func(_x: float, _z: float) -> Color: return Color(0, 0, 0)), stuff(true))
	_solid(z)
	if z.host != null and z.host.has_method("add_water_plane"):
		z.host.call("add_water_plane", "LakeErehwon", Vector3(0, Ground.LAKE, -3200), Vector2(16000, 10000), Vector3(0.016, 0.075, 0.095), 0.06)
	_alph(k)
	_golden_way(z, k)
	var got := Town.build(z)
	_trees(z)
	z.set_meta("plants_off", 1500.0)
	_boats(k)
	print("  land: %d houses, %d garden trees; %d ms" % [got["houses"], got["trees"], Time.get_ticks_msec() - t0])


static func add(z: Node3D, nm: String, mesh: Mesh, m: Material, cast := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh
	mi.material_override = m
	mi.layers = z.call("layers")
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(mi)
	return mi


static var _n: FastNoiseLite = null
## the bluff's face: buttresses and gullies, ledges where a hard bed crops out; plain at the patch's edges, on the bench and along the road
static func _cliff(x: float, z: float) -> Vector3:
	if _n == null:
		_n = FastNoiseLite.new()
		_n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		_n.frequency = 1.0
		_n.seed = 21
	var y := Ground.town(x, z)
	var g := v2(Ground.town(x + 3.0, z) - Ground.town(x - 3.0, z), Ground.town(x, z + 3.0) - Ground.town(x, z - 3.0)) / 6.0
	var steep := smoothstep(0.5, 1.4, g.length())
	var edge := minf(minf(x - FINE.position.x, FINE.end.x - x), minf(z - FINE.position.y, FINE.end.y - z))
	steep *= smoothstep(0.0, 12.0, edge) * smoothstep(0.0, 5.0, absf(x) - 6.0)
	if absf(x) < 44.0:
		steep *= smoothstep(-43.0, -52.0, z) + smoothstep(33.0, 44.0, absf(x))
	if steep <= 0.001:
		return Vector3(x, y, z)
	var way := -g.normalized()
	var big := _n.get_noise_2d(x * 0.045, y * 0.012) * 4.2 + _n.get_noise_2d(x * 0.16 + 40.0, y * 0.05) * 1.6
	var bed := _n.get_noise_1d(y * 0.16 + _n.get_noise_1d(x * 0.02) * 0.6) * 2.4
	var d := (big + bed + _n.get_noise_3d(x * 0.5, y * 0.5, z * 0.5) * 0.7) * minf(1.0, steep)
	return Vector3(x + way.x * d, y + _n.get_noise_2d(x * 0.3, z * 0.3) * 0.5 * minf(1.0, steep), z + way.y * d)


static func _solid(z: Node3D) -> void:
	var nx := int(MID.size.x / 4.0) + 1
	var nz := int(MID.size.y / 4.0) + 1
	var h := PackedFloat32Array()
	h.resize(nx * nz)
	for j in nz:
		for i in nx:
			var x := MID.position.x + i * 4.0
			var zz := MID.position.y + j * 4.0
			h[j * nx + i] = (-60.0 if WALLS.grow(-1.0).has_point(v2(x, zz)) or FORE.has_point(v2(x, zz)) else -1.0 if GATE.grow(-1.0).has_point(v2(x, zz)) or TOWER.grow(-1.0).has_point(v2(x, zz)) else Ground.town(x, zz)) / 4.0
	var sh := HeightMapShape3D.new()
	sh.map_width = nx
	sh.map_depth = nz
	sh.map_data = h
	var cs := CollisionShape3D.new()
	cs.name = "Ground"
	cs.shape = sh
	cs.scale = Vector3.ONE * 4.0
	cs.position = Vector3(MID.get_center().x, 0.0, MID.get_center().y)
	solid(z, cs)
	# and at their foot, where the great map above is too coarse
	var g := PackedFloat32Array()
	for j in 9:
		for i in 81:
			g.append(_cliff(-40.0 + i, -46.0 + j).y)
	var s2 := HeightMapShape3D.new()
	s2.map_width = 81
	s2.map_depth = 9
	s2.map_data = g
	var c2 := CollisionShape3D.new()
	c2.name = "Foot"
	c2.shape = s2
	c2.position = Vector3(0.0, 0.0, -42.0)
	solid(z, c2)


static func solid(z: Node3D, cs: CollisionShape3D) -> void:
	var b := StaticBody3D.new()
	b.name = cs.name + "Body"
	b.add_child(cs)
	z.add_child(b)


# ------------------------------------------------------------------ the Alph
static func _alph(k: Cd) -> void:
	var line := PackedVector2Array()
	for j in ALPH.size() - 1:
		var a := v2(ALPH[j][0], ALPH[j][1])
		var b := v2(ALPH[j + 1][0], ALPH[j + 1][1])
		var n := int(a.distance_to(b) / 2.0)
		for i in n:
			var p := a.lerp(b, float(i) / n)
			line.append(p + (b - a).orthogonal().normalized() * (sin(line.size() * 0.06) * 1.6 + sin(line.size() * 0.17 + 1.0) * 0.5))
	# laid on the ground as it is, two metres by one: high in its middle, down to nothing at its banks (a straight strip dived under every swell of the hill)
	var rows: Array = []
	var y := 1e9
	for j in line.size():
		var d := (line[mini(j + 1, line.size() - 1)] - line[maxi(j - 1, 0)]).normalized().orthogonal() * -1.0
		var w := 3.3 + 0.9 * sin(j * 0.11) + 0.5 * sin(j * 0.31 + 2.0)
		var hs := PackedFloat32Array()
		var top := -1e9
		for i in 7:
			var p := line[j] + d * w * (i / 3.0 - 1.0)
			hs.append(Ground.town(p.x, p.y))
			top = maxf(top, hs[i])
		y = maxf(minf(y, top + 0.16), Ground.LAKE + 0.02)
		var row := PackedVector3Array()
		for i in 7:
			var p := line[j] + d * w * (i / 3.0 - 1.0)
			row.append(Vector3(p.x, maxf(y, hs[i] + 0.10), p.y))
		rows.append(row)
	var L := 0.0
	for j in rows.size() - 1:
		var r: PackedVector3Array = rows[j]
		var q: PackedVector3Array = rows[j + 1]
		var l := r[3].distance_to(q[3])
		for i in 6:
			k.piece_of("wa.brook", r[i], r[i + 1], q[i + 1], q[i], Rect2(i * 1.1 - 3.3, L, 1.1, l))
		L += l


## the last stretch of the Golden Way, as the town laid it: a stair as wide as a house, lamps down both its sides
static func _golden_way(z: Node3D, k: Cd) -> void:
	var top := Place.WAY_TOP
	var drop := Place.WAY_DROP
	var run := Place.WAY_RUN
	Sets.flight(z, top, v2(0, -1), 9.0, drop, run, {"key": "cu.sl"})
	var down := v2(-run, -drop).normalized()
	for s: float in [-1.0, 1.0]:
		var x := s * 4.5
		for q: Array in [[x, x + s * 0.7]]:      # its walls, a man high over the steps, down into the ground
			var a := PackedVector3Array()
			var b := PackedVector3Array()
			for t in 9:
				var p := top + Vector3(0, -drop, -run) * (t / 8.0)
				a.append(Vector3(q[0], p.y + 0.95, p.z))
				b.append(Vector3(q[1], p.y + 0.95, p.z))
			for t in 8:
				var low := Vector3(0, 12.0, 0)
				k.quad("pt.wh", a[t] - Vector3(0, 1.2, 0), a[t + 1] - Vector3(0, 1.2, 0), a[t + 1], a[t], Vector3(-s, 0, 0))
				k.quad("poly", b[t] - low, b[t + 1] - low, b[t + 1], b[t], Vector3(s, 0, 0))
				k.quad("pt.ma", a[t], a[t + 1], b[t + 1], b[t], Vector3(0, -down.x, down.y).abs())
				k.sol_hull(PackedVector3Array([a[t], b[t], a[t + 1], b[t + 1], a[t] - low, b[t] - low, a[t + 1] - low, b[t + 1] - low]))
		for t in 7:
			var p := top + Vector3(0, -drop, -run) * ((t + 0.5) / 7.0)
			k.put(Parts.stand_lamp(k, 1.5, "g.amber", "bron"), Transform3D(Basis.IDENTITY, Vector3(x + s * 0.35, p.y + 0.93, p.z)))


# ------------------------------------------------------------------ what grows and what swims
## Outside the walls the hill is earth and dark green: the riot is within them, and one is to see from the lake where it begins. Cedars, willows by the water, here
## and there a tree that has gone gold; on the bluff under the walls what can live on a cliff.
static func _trees(z: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1816
	var cov := Town.cover()
	var steep := func(x: float, zz: float) -> float:
		return v2(Ground.town(x + 3, zz) - Ground.town(x - 3, zz), Ground.town(x, zz + 3) - Ground.town(x, zz - 3)).length() / 6.0
	var n := 0
	var tries := 0
	while n < 420 and tries < 9000:      # groves: a place, and round it a handful
		tries += 1
		var a := rng.randf() * TAU
		var r := lerpf(215.0, 660.0, sqrt(rng.randf()))
		var c := v2(cos(a) * r, 122.0 + sin(a) * r)
		var low := Ground.town(c.x, c.y) < Ground.LAKE + 46.0
		var keys: Array = [["pagfir", "cedar.s", "ginkgo"], ["cedar", "cedar.s", "cedar"], ["cedar.s", "cedar.s", "ginkgo"], ["pagfir", "cedar", "larch"], ["cedar", "cedar.s", "cedar.s"]][0 if low else 1 + rng.randi() % 4]
		for i in rng.randi_range(2, 7):
			var p := c + v2(rng.randfn(0.0, 7.5), rng.randfn(0.0, 7.5))
			if Place.taken(p.x, p.y, 10.0, 10.0, 0.0) or absf(p.x) < 14.0 and p.y < 0.0:
				continue
			var y := Ground.town(p.x, p.y)
			if y < Ground.LAKE + 2.0 or float(steep.call(p.x, p.y)) > 1.0 or Town.lived(cov, p.x, p.y) > 0.25 or Town.on_way(p.x, p.y):
				continue
			z.grow().put(str(keys[0 if i < 3 else rng.randi() % 3]), Vector3(p.x, y - 0.3, p.y), INF, rng.randf_range(0.7, 1.2))
			n += 1
	for i in 900:      # on the bluff
		var p := v2(rng.randf_range(-232.0, 232.0), rng.randf_range(-128.0, -4.0))
		if absf(p.x) < 42.0 and p.y > -56.0 or absf(p.x) < 9.0 or Town.lived(cov, p.x, p.y) > 0.2 or Town.on_way(p.x, p.y):
			continue
		var at := _cliff(p.x, p.y)
		var s: float = steep.call(p.x, p.y)
		if s > 1.5 or fposmod(p.x * 0.031 + p.y * 0.017 + sin(p.x * 0.05) * 0.3, 1.0) > 0.62:
			continue
		z.grow().put(["cedar.s", "bush", "bush", "cypress.s", "bush"][rng.randi() % 5], at - Vector3(0, 0.25 + 0.3 * s, 0), INF, rng.randf_range(0.55, 1.15))


static func _boats(k: Cd) -> void:
	k.put(Craft.barge(k), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3.ONE * 3.2), Vector3(-20, Ground.LAKE + 0.1, -888)))
	for q: Array in [[-175, -446, 1.51], [85, -446, -1.63], [12, -644, 0.04], [-42, -442, 0.15], [42, -442, -0.15], [210, -760, 0.9], [-330, -930, 2.2]]:
		k.put(Craft.barge(k), Transform3D(Basis(Vector3.UP, q[2]) * Basis.from_scale(Vector3.ONE * 2.0), Vector3(q[0], Ground.LAKE + 0.1, q[1])))
