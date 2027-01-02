extends RefCounted
## THE LAND ROUND THE CITADEL (2026-12-24), for the scene that stands by itself: *so twice five miles of fertile ground*. The bluff it stands on, the bench half way down, the
## lake a hundred and seventy metres below, the Alph on its way there past the east wall, the town on its slopes (cd_town.gd: every lot in its place), the mountains
## over the water as the scale model has them. In the open world all this is there already, and the mount leaves this file out.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Town := preload("res://citadel/cd_town.gd")
const Place := preload("res://citadel/cd_place.gd")
const Steps := preload("res://citadel/cd_steps.gd")
const Andenes := preload("res://citadel/cd_andenes.gd")
const White := preload("res://citadel/cd_white.gd")
const Quarters := preload("res://citadel/cd_quarters.gd")
const Squares := preload("res://citadel/cd_squares.gd")
const Plants := preload("res://citadel/cd_plants.gd")
const SHADER := preload("res://citadel/shaders/cd_land.gdshader")
const TEX := "res://data/ground_layers/xanadu/tex/"
const FINE := Rect2(-240, -140, 480, 144)
# where the hill is terraced the ground is as solid as it is drawn, metre by metre: before the walls, on either side of the forebuilding, and under the shelf
const NEAR := [Rect2(-236, -104, 472, 66), Rect2(-236, -38, 202, 26), Rect2(34, -38, 202, 26), Rect2(-236, -240, 472, 72)]
const LOW := Rect2(-240, -240, 480, 68)          # the terraces under the shelf: as fine as those over it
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
				["red_a", "rock.sandstone.red", "albedo"], ["red_n", "rock.sandstone.red", "normal"], ["slate_a", "rock.rock_boulder_dry", "albedo"], ["slate_n", "rock.rock_boulder_dry", "normal"],
				["leaf_a", "foliage.tea.clipped", "albedo"], ["bush_a", "ground.jungle.canopy", "albedo"], ["petal_a", "organic.flower.marigold_cluster", "albedo"]]:      # (the library's own)
			var im := Image.new()
			if im.load(ProjectSettings.globalize_path("res://").path_join("../core/materials/library/%s/%s.jpg" % [q[1], q[2]])) != OK:
				push_warning("cd_land: no picture %s (git lfs pull)" % q[1])
				continue
			im.generate_mipmaps(str(q[2]) == "normal")
			_mat.set_shader_parameter(q[0], ImageTexture.create_from_image(im))
		Quarters.told(_mat)
	if not far:
		return _mat
	var m: ShaderMaterial = _mat.duplicate()
	m.set_shader_parameter("far_land", 1.0)
	return m


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var t0 := Time.get_ticks_msec()
	var lived := Town.cover()
	var col := func(x: float, zz: float) -> Color:
		var b := Town.green(x, zz)
		var g := Town.lived(lived, x, zz) * (1.0 - b)
		return Color(0.0, g, _tilth(x, zz, g) * (1.0 - b), 1.0 - b)
	var fine_: Callable = func(x: float, zz: float) -> Vector3: return _cliff(x, zz)
	add(z, "Bluff", Ground.patch(FINE.position.x, FINE.position.y, FINE.end.x, FINE.end.y, 1.0, [FORE, WALLS], fine_, col), stuff())
	add(z, "Lower", Ground.patch(LOW.position.x, LOW.position.y, LOW.end.x, LOW.end.y, 1.0, [], fine_, col), stuff())
	add(z, "Slopes", Ground.patch(MID.position.x, MID.position.y, MID.end.x, MID.end.y, 4.0, [FINE.grow(-8.0), LOW.grow(-8.0), WALLS, GATE, TOWER], func(x: float, zz: float) -> Vector3:
		return Vector3(x, Ground.town(x, zz) - (1.2 if FINE.grow(-0.5).has_point(v2(x, zz)) or LOW.grow(-0.5).has_point(v2(x, zz)) else 0.0), zz), col), stuff())
	Andenes.draw(z, k, stuff(), add)
	add(z, "Hills", Ground.patch(-1600, -2004, 1600, 1196, 16.0, [MID.grow(-24.0)], func(x: float, zz: float) -> Vector3:
		return Vector3(x, Ground.far(x, zz) - (3.5 if MID.grow(-1.0).has_point(v2(x, zz)) else 0.0), zz), col), stuff())
	var known := Rect2(-1600, -2004, 3200, 3200)
	add(z, "Mountains", Ground.patch(-8000, -8404, 8000, 7596, 64.0, [known.grow(-96.0)], func(x: float, zz: float) -> Vector3:
		return Vector3(x, Ground.far(x, zz) - (18.0 if known.grow(-1.0).has_point(v2(x, zz)) else 0.0), zz), func(_x: float, _z: float) -> Color: return Color(0, 0, 0)), stuff(true))
	_solid(z)
	if z.host != null and z.host.has_method("add_water_plane"):
		z.host.call("add_water_plane", "LakeErehwon", Vector3(0, Ground.LAKE, -3200), Vector2(16000, 10000), Vector3(0.016, 0.075, 0.095), 0.06)
	_alph(k)
	Steps.draw(z, k)
	White.draw(z, k)
	Quarters.draw(z, k)
	Squares.draw(z, k)
	_kerbs(k)
	_balks(k)
	var got := Town.build(z)
	_trees(z)
	_standards(z, k)
	_fields(z)
	z.set_meta("plants_off", 1500.0)
	z.set_meta("plants_far", 3.4)
	_boats(k)
	print("  land: %d houses, %d garden trees; %d ms" % [got["houses"], got["trees"], Time.get_ticks_msec() - t0])


## where the hill is terraced and sown: as far from the houses as one cares to carry a basket, and where it is not a cliff
## ... and how much of that the houses leave (g: how trodden it is): where the hill is too steep to walk on, it is planted, houses or no houses
static func _tilth(x: float, zz: float, g: float) -> float:
	var st := v2(Ground.town(x + 3, zz) - Ground.town(x - 3, zz), Ground.town(x, zz + 3) - Ground.town(x, zz - 3)).length() / 6.0
	return _sown(x, zz) * lerpf(1.0 - minf(1.0, g * 2.2), 1.0, smoothstep(0.26, 0.44, st)) * smoothstep(8.9, 12.1, v2(x, zz + 174.0).length())


static func _sown(x: float, z: float) -> float:
	if WALLS.grow(26.0).has_point(v2(x, z)) or absf(x) < 9.0 and z > -110.0 and z < 10.0 or Place.on_steps(x, z) or Andenes.held(x, z) or White.over(x, z):
		return 0.0
	if v2(x, z + 174.0).length() < 10.5:      # (round the basin over the White Water everybody walks who comes for a drink)
		return 0.0
	if x > Andenes.WEST and x < Andenes.EAST and z < -16.0 and z > -238.0 and not (z < -94.0 and z > -175.0):      # (between the terraced banks run the lanes: trodden, and grass where nobody treads)
		return 0.0
	if absf(x) < 34.0 and z > -60.0 and z < 10.0:      # (either side of the great stairs nothing is sown, but what is steep is planted)
		return smoothstep(0.34, 0.56, v2(Ground.town(x + 3, z) - Ground.town(x - 3, z), Ground.town(x, z + 3) - Ground.town(x, z - 3)).length() / 6.0)
	var y := Ground.town(x, z)
	if y < Ground.LAKE + 3.0:
		return 0.0
	var steep := v2(Ground.town(x + 4, z) - Ground.town(x - 4, z), Ground.town(x, z + 4) - Ground.town(x, z - 4)).length() / 8.0
	var far := Town.away(x, z)
	# below the gate, where everybody who comes has nothing to do but look at it, every bank is planted, down to the edge of the road
	var front := smoothstep(170.0, 140.0, absf(x)) * smoothstep(-190.0, -160.0, z) * smoothstep(-8.0, -22.0, z) * smoothstep(0.40, 0.62, steep)
	if front > 0.0 and (steep > 0.62 or not Town.on_way(x, z)):
		return front
	return maxf(smoothstep(0.78, 0.56, steep) * smoothstep(300.0, 170.0, far), maxf(smoothstep(1.7, 1.3, steep) * smoothstep(75.0, 45.0, far), smoothstep(5.0, 4.0, steep) * smoothstep(34.0, 24.0, far))) * (0.0 if Town.on_way(x, z) else 1.0)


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
	var flat := Andenes.under(x, z)
	if flat != INF:
		return Vector3(x, flat, z)
	if z < -140.0:
		return Vector3(x, Ground.town(x, z), z)
	if _n == null:
		_n = FastNoiseLite.new()
		_n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		_n.frequency = 1.0
		_n.seed = 21
	var y := Ground.town(x, z)
	var g := v2(Ground.town(x + 3.0, z) - Ground.town(x - 3.0, z), Ground.town(x, z + 3.0) - Ground.town(x, z - 3.0)) / 6.0
	var steep := smoothstep(0.5, 1.4, g.length())
	var edge := minf(minf(x - FINE.position.x, FINE.end.x - x), minf(z - FINE.position.y, FINE.end.y - z))
	steep *= smoothstep(0.0, 12.0, edge) * smoothstep(0.0, 5.0, absf(x) - (14.2 if z > -108.0 else 6.0))
	if absf(x) < 17.2 and z > -44.9:      # (under the floor before the porch, and the two basins)
		y = minf(y, -30.4)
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
			var deep := 9.0 if NEAR.any(func(r: Rect2) -> bool: return r.grow(-1.0).has_point(v2(x, zz))) else 0.0      # (there the finer maps below are the ground)
			h[j * nx + i] = (-60.0 if WALLS.grow(-1.0).has_point(v2(x, zz)) or FORE.has_point(v2(x, zz)) else -1.0 if GATE.grow(-1.0).has_point(v2(x, zz)) or TOWER.grow(-1.0).has_point(v2(x, zz)) else Ground.town(x, zz) - deep) / 4.0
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
	# and where the great map above is too coarse: the benches as they are drawn; the terraces between them have bodies of their own (cd_andenes.gd)
	for n in NEAR.size():
		var r: Rect2 = NEAR[n]
		var g := PackedFloat32Array()
		var wx := int(r.size.x) + 1
		var wz := int(r.size.y) + 1
		g.resize(wx * wz)
		for j in wz:
			for i in wx:
				g[j * wx + i] = _cliff(r.position.x + i, r.position.y + j).y
		var s2 := HeightMapShape3D.new()
		s2.map_width = wx
		s2.map_depth = wz
		s2.map_data = g
		var c2 := CollisionShape3D.new()
		c2.name = "Foot%d" % n
		c2.shape = s2
		c2.position = Vector3(r.get_center().x, 0.0, r.get_center().y)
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
			# piece_of assigns uv.end.y to upstream row r and uv.position.y to downstream row q;
			# using (L + l, -l) makes UV.y increase continuously downstream (L -> L + l) so wa.brook flows downhill!
			k.piece_of("wa.brook", r[i], r[i + 1], q[i + 1], q[i], Rect2(i * 1.1 - 3.3, L + l, 1.1, -l))
		L += l


# ------------------------------------------------------------------ what grows and what swims
## Dark cedars in groves where nobody sows; in the fields and between the houses single trees in flower, so that the hill is spotted with them like a cloth; on the bluff under the walls
## what can live on a cliff.
static func _trees(z: Node3D) -> void:
	z.grow().tile = 128.0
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
		if _sown(c.x, c.y) > 0.5 and rng.randf() < 0.8:
			continue
		var low := Ground.town(c.x, c.y) < Ground.LAKE + 46.0
		var keys: Array = [["pagfir", "cedar.s", "ginkgo"], ["cedar", "cedar.s", "cedar"], ["cedar.s", "cedar.s", "ginkgo"], ["pagfir", "cedar", "larch"], ["cedar", "cedar.s", "cedar.s"]][0 if low else 1 + rng.randi() % 4]
		for i in rng.randi_range(2, 7):
			var p := c + v2(rng.randfn(0.0, 7.5), rng.randfn(0.0, 7.5))
			if Place.taken(p.x, p.y, 10.0, 10.0, 0.0) or absf(p.x) < 23.0 and p.y < 0.0:
				continue
			var y := Ground.town(p.x, p.y)
			if y < Ground.LAKE + 2.0 or float(steep.call(p.x, p.y)) > 1.0 or Town.lived(cov, p.x, p.y) > 0.25 or Town.on_way(p.x, p.y) or Town.on_alph(p.x, p.y, 2.8) or Quarters.over(p.x, p.y, 2.0):
				continue
			z.grow().put(str(keys[0 if i < 3 else rng.randi() % 3]), Vector3(p.x, y - 0.3, p.y), INF, rng.randf_range(0.7, 1.2))
			n += 1
	n = 0
	tries = 0
	while n < 330 and tries < 9000:      # in the fields
		tries += 1
		var a := rng.randf() * TAU
		var r := lerpf(150.0, 640.0, sqrt(rng.randf()))
		var p := v2(cos(a) * r, 122.0 + sin(a) * r)
		if p.y > 330.0 or White.near(p.x, p.y) or Quarters.over(p.x, p.y, 2.0) or Town.on_alph(p.x, p.y, 2.8) or _sown(p.x, p.y) < 0.6 or Place.taken(p.x, p.y, 7.0, 7.0, 0.0) or Town.on_way(p.x, p.y) or Town.lived(cov, p.x, p.y) > 0.3:
			continue
		var trees := Town.blossom(p.x, p.y)
		z.grow().put(str(trees[rng.randi() % trees.size()]), Vector3(p.x, Ground.town(p.x, p.y) - 0.2, p.y), INF, rng.randf_range(0.7, 1.15))
		n += 1
	for i in 900:      # on the bluff
		var p := v2(rng.randf_range(-232.0, 232.0), rng.randf_range(-128.0, -4.0))
		if absf(p.x) < 42.0 and p.y > -56.0 or absf(p.x) < 19.5 or Andenes.held(p.x, p.y) or Town.lived(cov, p.x, p.y) > 0.2 or Town.on_way(p.x, p.y) or Town.on_alph(p.x, p.y, 2.8):
			continue
		var at := _cliff(p.x, p.y)
		var s: float = steep.call(p.x, p.y)
		if s > 1.5 or fposmod(p.x * 0.031 + p.y * 0.017 + sin(p.x * 0.05) * 0.3, 1.0) > 0.62:
			continue
		z.grow().put(["cedar.s", "bush", "bush", "cypress.s", "bush"][rng.randi() % 5], at - Vector3(0, 0.25 + 0.3 * s, 0), INF, rng.randf_range(0.55, 1.15))


static func _h3(x: int, y: int, z: int) -> float:
	var q := ((x * 1597334673) ^ (y * 3812015801) ^ (z * 2798796415)) & 0xFFFFFFFF
	return float(((q * 1597334673) & 0xFFFFFFFF) >> 8) / 16777215.0


## the shader's own noise (shaders/cd_land.gdshader `vn`): so that what stands on a bank is of the colour that has been painted under it
static func _vn(p: Vector3) -> float:
	var f := p.floor()
	var t := p - f
	t = Vector3(t.x * t.x * t.x * (t.x * (t.x * 6.0 - 15.0) + 10.0), t.y * t.y * t.y * (t.y * (t.y * 6.0 - 15.0) + 10.0), t.z * t.z * t.z * (t.z * (t.z * 6.0 - 15.0) + 10.0))
	var i := Vector3i(f)
	var out := 0.0
	for j in 8:
		var a := j & 1
		var b := (j >> 1) & 1
		var c := j >> 2
		out += _h3(i.x + a, i.y + b, i.z + c) * (t.x if a else 1.0 - t.x) * (t.y if b else 1.0 - t.y) * (t.z if c else 1.0 - t.z)
	return out


## where a street comes into the road a pair of them stands beside its mouth
static func _clear_of_streets(zz: float) -> float:
	for i in 100:
		var to := zz + 0.15 * ceilf(i * 0.5) * (1.0 if i % 2 == 1 else -1.0)
		if not (Town.on_way(-6.1, to) or Town.on_way(6.1, to)):
			return to
	return zz


## THE ROAD TO THE STEPS: eight standards on either side of it, one for each of the Orders, long silks that are held by a pole from hem to head. From the lake it begins with the white
## one; the colours come down the road to crimson, and from there the storeys of the stair go up through the same ones again
const ORDERS := ["98242e", "c8641c", "cf9a22", "347a42", "128089", "2246a0", "5c2f88", "e6dfcf"]
static func _standards(z: Node3D, k: Cd) -> void:
	var at := 0.0
	Town.silks.clear()
	for j in ORDERS.size():
		var nm := "standard_%d" % j
		var p := k.piece(nm, 200.0)
		p.tube("wd.#3a2b22", PackedVector3Array([Vector3(0, -0.4, 0), Vector3(0.02, 3.4, 0.01), Vector3(-0.01, 7.0, 0.0)]), [0.062, 0.050, 0.034], 8, true)
		p.loft("poly", [[Cd.ring(7, 0.42, v2(0, 0)), -0.3], [Cd.ring(7, 0.36, v2(0, 0)), 0.22], [Cd.ring(7, 0.22, v2(0, 0)), 0.40]], false)
		p.lathe("gilt", PackedVector2Array([v2(0.0, 7.0), v2(0.055, 7.02), v2(0.032, 7.08), v2(0.075, 7.17), v2(0.030, 7.27), v2(0.012, 7.42), v2(0.0, 7.62)]), 10)
		z.mats.call("like", "std.%d" % j, "std", {"tint": ORDERS[j]})
		Parts.cloth(p, "std.%d" % j, 5.2, 0.62, 26, 7, func(u: float, v: float) -> Vector3:
			return Vector3(0.045 + 0.60 * v, lerpf(1.55, 6.80, u) - 0.05 * v * sin(u * 21.0 + j), 0.045 * v * sin(u * 13.0 + j * 1.7)), false, true)
		for q in 9:      # (tied to it at every ell)
			p.lathe("wo.#54201a", PackedVector2Array([v2(0.058, 1.60 + 0.64 * q), v2(0.064, 1.62 + 0.64 * q), v2(0.058, 1.64 + 0.64 * q)]), 8)
		var zz := _clear_of_streets(-112.6 - 7.55 * j)
		at = zz      # (of the last, the white one)
		for s: float in [-1.0, 1.0]:
			var c := v2(s * 6.1, zz)
			var y := Ground.town(c.x, c.y)
			Town.silks.append(Vector3(c.x, y, c.y))
			k.put(nm, Transform3D(Basis(Vector3.UP, (0.10 * sin(j * 2.3) + (0.0 if s > 0.0 else PI))), Vector3(c.x, y, c.y)))
			k.sol_cyl(Vector3(c.x, y, c.y), 0.12, 6.0)
			if j % 2 == 0:
				k.tube("iron", PackedVector3Array([Vector3(c.x, y + 3.02, c.y), Vector3(c.x - s * 0.34, y + 3.16, c.y), Vector3(c.x - s * 0.56, y + 3.10, c.y)]), 0.013, 5)
				k.put(Parts.talc_lamp(k, 1.6, 0.60, "talc.s"), Transform3D(Basis.IDENTITY, Vector3(c.x - s * 0.56, y + 3.10, c.y)))
				z.omni(Vector3(c.x - s * 0.62, y + 2.2, c.y), Color(1.0, 0.78, 0.50), 1.6, 10.0, {"role": "soon", "by": 0.0, "nogi": true})
	z.thing({"id": "land.silks", "p": Vector3(-6.1, Ground.town(-6.1, at) + 1.5, at), "kind": "look", "reach": 3.2})


## THE FIELDS AT THE FOOT OF THE STEPS (2026-12-28): from the wall they are what the ground is painted as, plots of one crop each, in drills, with walks between the beds. Whoever comes
## along the road walks between them; so near it every drill is sown with what the paint means there (the same plots: this is the shader's own reckoning)
const CROP := [["greens", 0.9, 2], ["greens", 1.0, 2], ["amar", 0.60, 4], ["quin.or", 0.56, 4], ["quin.st", 0.58, 4], ["quin.st", 0.54, 4], ["fireweed", 0.80, 3], ["lupin", 0.95, 3], ["flaxb", 0.95, 4], ["flax", 1.0, 4], ["tea", 1.0, 2], ["greens", 1.1, 2],
	["grain", 0.80, 4], ["tea", 1.1, 2], ["clover", 2.0, 4], ["beans", 0.50, 2], ["indigo", 0.8, 3], ["grain", 0.85, 4]]
static func _fields(z: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 906
	var cov := Town.cover()
	var g := Plants.new(906)
	g.tile = 96.0
	var n := 0
	var at_: Array = []
	for q: Array in [[-92.0, 92.0, -178.0, -103.0], [-36.0, 36.0, -279.4, -236.0]]:      # (either side of the road, and of the drum under the white water as far as the crossing of the ways)
		var x: float = q[0]
		while x < float(q[1]):
			x += 0.62
			var zz: float = q[2]
			while zz < float(q[3]):
				zz += 0.62
				at_.append(v2(x, zz))
	for q0: Vector2 in at_:
		if true:
			var x := q0.x
			var zz := q0.y
			var p := v2(x + rng.randf_range(-0.2, 0.2), zz + rng.randf_range(-0.2, 0.2))
			var y := Ground.town(p.x, p.y)
			var w := Vector3(p.x, y, p.y)
			var m1 := _vn(w * 0.011)
			var m2 := _vn(w * 0.07 + Vector3(7, 7, 7))
			var m3 := _vn(w * 0.45 + Vector3(3, 3, 3))
			var q := v2((p.x + 0.35 * p.y) / 33.0, (p.y - 0.35 * p.x) / 23.0)
			var qi := q.floor()
			var b1 := 9.0
			var b2 := 9.0
			var id := qi
			for i in range(-1, 2):
				for j in range(-1, 2):
					var c := qi + v2(i, j)
					var o := c + v2(0.5, 0.5) + 0.76 * (v2(_h3(int(c.x), 7, int(c.y)), _h3(int(c.x), 16, int(c.y))) - v2(0.5, 0.5)) - q
					var dd := o.length_squared()
					if dd < b1:
						b2 = b1
						b1 = dd
						id = c
					elif dd < b2:
						b2 = dd
			var side := sqrt(b2) - sqrt(b1)
			if side < 0.07:      # (the hedge)
				if side < 0.042 and rng.randf() < 0.24 and _may(cov, p):
					g.put(["sh.gloss", "sh.fig", "sh.sage", "sh.gloss", "bl.wh", "sh.cloud"][rng.randi() % 6], Vector3(p.x, y - 0.14, p.y), INF, rng.randf_range(0.55, 0.95))
					n += 1
				continue
			var ln := floorf(y / 2.4 + (m1 - 0.5) * 2.6 + (m2 - 0.5) * 0.55)
			var plot := Vector3i(int(id.x), int(floorf(ln * 0.5)) + 300, int(id.y))
			var who := _h3(plot.x, plot.y, plot.z)
			var ang := TAU * _h3(plot.x + 5, plot.y + 5, plot.z + 5)
			var r := p.dot(v2(cos(ang), sin(ang))) + (m3 - 0.5) * 0.7
			if cos(r * 4.4) < 0.25:      # (between the drills)
				continue
			var bd := r / 6.4
			if absf(fposmod(bd, 1.0) - 0.5) > 0.44:      # (the walk)
				continue
			if _h3(int(floorf(bd)), plot.x + plot.z * 31, plot.y) > 0.86 and p.y > -244.0:      # (a bed that is cut: stubble, and a tuft that was missed; never bare mud beside the lower crossing)
				if _may(cov, p):
					for i in 3:
						var c := p + v2(rng.randf_range(-0.26, 0.26), rng.randf_range(-0.26, 0.26))
						if not _may(cov, c):
							continue
						g.put("grain", Vector3(c.x, Ground.town(c.x, c.y) - 0.02, c.y), INF, rng.randf_range(0.17, 0.30) if rng.randf() > 0.04 else 0.62)
						n += 1
				continue
			if not _may(cov, p):
				continue
			var crop: Array = CROP[int(who * 17.99)]
			for i in int(crop[2]):
				var c := p + (v2(rng.randf_range(-0.26, 0.26), rng.randf_range(-0.26, 0.26)) if i > 0 else Vector2.ZERO)
				if i > 0 and not _may(cov, c):
					continue
				g.put(crop[0], Vector3(c.x, Ground.town(c.x, c.y) - 0.03, c.y), INF, float(crop[1]) * rng.randf_range(0.68, 1.18))
				n += 1
			if float(crop[1]) < 0.7 and rng.randf() < 0.5 and _may(cov, p + v2(0.12, 0.0)):      # (what is tall has leaves about its feet)
				g.put("greens", Vector3(p.x + 0.12, y - 0.05, p.y), INF, rng.randf_range(0.55, 0.9))
	n += _banks(g, rng)
	var bed_n := _parterres(g, cov, rng)
	var got: Dictionary = g.build(z, z.call("layers"), null, 1.9, 260.0)
	print("  the fields at the foot of the steps: %d plants (%d in town flowerbeds) in %d meshes" % [got["plants"], bed_n, got["nodes"]])


## 3D flowers & clipped borders on the outer public gardens (matching cd_land.gdshader's 24 m 4-quarter BED[0..11] parterres)
const PARTERRE_BEDS := [
	["cup.cr", "poppy", "cup.cr", "bl.cr", "quin.cr"],
	["cup.go", "saffron", "cup.go", "bl.go", "quin.go"],
	["cup.wh", "daisy", "cup.wh", "bl.wh", "snow"],
	["cup.mg", "fireweed", "cup.mg", "bl.mg", "penst"],
	["cup.wh", "daisy", "edel", "bl.wh", "cup.wh"],
	["cup.vi", "lupin", "salvia", "bl.vi", "cup.vi"],
	["cup.or", "firelily", "poppy", "bl.or", "cup.or"],
	["cup.go", "eve", "saffron", "bl.go", "quin.go"],
	["cup.bl", "flag", "lupin", "bl.bl", "cup.bl"],
	["cup.pk", "penst", "cushion", "bl.pk", "cup.pk"],
	["cup.wh", "daisy", "snow", "bl.wh", "cup.wh"],
	["cup.vi", "aster", "salvia", "bl.vi", "cup.vi"],
]
static func _parterres(g: Plants, cov: Dictionary, rng: RandomNumberGenerator) -> int:
	Town.cover()
	var n := 0
	for cell_v: Variant in Town._green.keys():
		var cell: Vector2i = cell_v
		var cx := (float(cell.x) + 0.5) * Town.CELL
		var cz := (float(cell.y) + 0.5) * Town.CELL
		var dist_c := v2(cx, cz - 122.0).length()
		if dist_c > 520.0:
			continue
		var sub := 15 if dist_c < 390.0 else 9
		var step := Town.CELL / float(sub)
		var jit := step * 0.34
		var x0 := float(cell.x) * Town.CELL
		var z0 := float(cell.y) * Town.CELL
		for ix in sub:
			for iz in sub:
				var px := x0 + (float(ix) + 0.5) * step + rng.randf_range(-jit, jit)
				var pz := z0 + (float(iz) + 0.5) * step + rng.randf_range(-jit, jit)
				# cd_land.gdshader paints 24m parterres where `not ours` and `Town.green > 0.5`
				if absf(px) <= 175.0 and pz >= -430.0 and pz <= -96.0:
					continue
				if Town.green(px, pz) < 0.46:
					continue
				if Quarters.over(px, pz, 1.5) or White.over(px, pz) or Town.on_alph(px, pz, 3.8) or Place.taken(px, pz, 1.4, 1.4, 0.0):
					continue
				if Town.lived(cov, px, pz) > 0.42 or Town.on_way(px, pz) or Town.on_path(px, pz, 0.65):
					continue
				var y := Ground.town(px, pz)
				if y < Ground.LAKE + 0.9:
					continue
				var gx := fposmod(px, 24.0) - 12.0
				var gz := fposmod(pz, 24.0) - 12.0
				var ax := absf(gx)
				var az := absf(gz)
				var xw := minf(ax, az)
				var ew := minf(12.0 - ax, 12.0 - az)
				var pool := v2(ax, az).length()
				if xw <= 1.94 or ew <= 0.99 or pool < 5.05:
					continue
				if xw < 3.53 or ew < 2.48:
					var set_i := clampi(int(_h3(floori(px / 118.0), 3, floori(pz / 92.0)) * 3.99), 0, 3) * 3
					var wi := 0 if xw < 3.53 else (1 if fposmod(ax / 6.0, 1.0) > 0.5 else 2)
					var pal: Array = PARTERRE_BEDS[set_i + wi]
					var f0 := _vn(Vector3(px * 0.9, y * 0.2, pz * 0.9)) * 0.65 + _vn(Vector3(px * 2.6, 4.0, pz * 2.6)) * 0.35
					var pick_r := rng.randf()
					var key: String = str(pal[0 if pick_r < 0.38 else (1 if pick_r < 0.72 else (2 if pick_r < 0.90 else (3 if f0 > 0.52 and pick_r < 0.96 else 4)))])
					var sc := rng.randf_range(0.54, 0.78) if key.begins_with("bl.") else (rng.randf_range(0.58, 0.84) if key.begins_with("quin.") else rng.randf_range(0.96, 1.42))
					g.put(key, Vector3(px, y - (0.06 if key.begins_with("bl.") else 0.02), pz), INF, sc)
					n += 1
				elif (xw >= 3.55 and xw < 3.95) or (ew >= 2.50 and ew < 2.90):
					if rng.randf() < 0.88:
						g.put("box" if ((ix + iz) % 2 == 0) else "sprig", Vector3(px, y - 0.02, pz), INF, rng.randf_range(0.92, 1.24))
						n += 1
	return n


static func _may(cov: Dictionary, p: Vector2) -> bool:
	if absf(p.x) < 19.0 and p.y > -108.2 or White.over(p.x, p.y) or Quarters.over(p.x, p.y, 0.9) or Town.on_alph(p.x, p.y, 2.4) or Town.on_path(p.x, p.y, 0.85) or _sown(p.x, p.y) < 0.5 or Town.lived(cov, p.x, p.y) > 0.25 or Place.taken(p.x, p.y, 1.0, 1.0, 0.0):
		return false
	for d: Vector2 in [Vector2.ZERO, v2(0.70, 0.0), v2(-0.70, 0.0), v2(0.0, 0.70), v2(0.0, -0.70)]:
		if Town.on_way(p.x + d.x, p.y + d.y):
			return false
	return true


## round the public gardens a kerb of stone, wherever one comes near them: what is sown on this side of it and what grows by itself on that ends at a line, and a line in a town is somebody's
## work. The line is where cd_town.gd's green() is half
static func _kerbs(k: Cd) -> int:
	const REACH := Rect2(-96, -196, 192, 100)
	const STEP := 2.0
	const W := 0.13
	const H := 0.20
	var n := 0
	var at := func(p: Vector2, y: float) -> Vector3: return Vector3(p.x, Ground.town(p.x, p.y) + y, p.y)
	for i in int(REACH.size.x / STEP):
		for j in int(REACH.size.y / STEP):
			var o := REACH.position + Vector2(i, j) * STEP
			var c: Array = [o, o + Vector2(STEP, 0), o + Vector2(STEP, STEP), o + Vector2(0, STEP)]
			var v: Array = []
			for p: Vector2 in c:
				v.append(Town.green(p.x, p.y) - 0.5)
			var cut: Array = []
			for e in 4:
				var a: float = v[e]
				var b: float = v[(e + 1) % 4]
				if (a > 0.0) != (b > 0.0):
					cut.append((c[e] as Vector2).lerp(c[(e + 1) % 4], a / (a - b)))
			if cut.size() != 2 or Place.taken((cut[0] as Vector2).x, (cut[0] as Vector2).y, 1.0, 1.0, 0.0):
				continue
			var a: Vector2 = cut[0]
			var b: Vector2 = cut[1]
			if a.distance_to(b) < 0.02 or Town.on_way(a.x, a.y) or Town.on_way(b.x, b.y) or Town.on_alph(a.x, a.y, 2.4) or Town.on_alph(b.x, b.y, 2.4) or White.over(a.x * 0.9, a.y) or White.over(b.x * 0.9, b.y):
				continue
			var s := (b - a).orthogonal().normalized() * W
			for e: float in [-1.0, 1.0]:
				k.quad("cu.#8a8073", at.call(a + s * e, -0.25), at.call(b + s * e, -0.25), at.call(b + s * e, H), at.call(a + s * e, H), Vector3(s.x * e, 0, s.y * e))
			k.quad("cu.#8a8073", at.call(a - s, H), at.call(b - s, H), at.call(b + s, H), at.call(a + s, H), Vector3.UP)
			n += 1
	return n


## where a field near the road ends and a yard begins: the stones that were picked out of the one, laid along the other. Somebody has set each of them down by hand, and the
## children have carried a few of them off
static func _balks(k: Cd) -> int:
	const REACH := Rect2(-96, -192, 192, 100)
	const STEP := 2.0
	for j in 4:
		var p := k.piece("fieldstone_%d" % j, 90.0)
		var ns := FastNoiseLite.new()
		ns.seed = 70 + j
		ns.frequency = 0.9
		var rows: Array = []
		for r in 6:
			var a := -0.50 + (PI * 0.5 + 0.50) * r / 5.0
			var row := PackedVector3Array()
			for c in 11:
				var b := TAU * c / 10.0
				var d := Vector3(cos(b) * cos(a), sin(a), sin(b) * cos(a))
				var out := 1.0 + 0.55 * ns.get_noise_3dv(d * 1.4 + Vector3(j * 3.0, 0, 0))
				row.append(Vector3(d.x * 0.29, d.y * 0.17, d.z * 0.19) * out)
			rows.append(row)
		p.rock("boul", rows)
	var lived := Town.cover()
	var rng := RandomNumberGenerator.new()
	rng.seed = 9107
	var f := func(p: Vector2) -> float:
		var b := Town.green(p.x, p.y)
		return _tilth(p.x, p.y, Town.lived(lived, p.x, p.y) * (1.0 - b)) * (1.0 - b) - 0.43
	var nx := int(REACH.size.x / STEP)
	var nz := int(REACH.size.y / STEP)
	var v := PackedFloat32Array()
	for j in nz + 1:
		for i in nx + 1:
			v.append(f.call(REACH.position + Vector2(i, j) * STEP))
	var n := 0
	for i in nx:
		for j in nz:
			var o := REACH.position + Vector2(i, j) * STEP
			var c: Array = [o, o + Vector2(STEP, 0), o + Vector2(STEP, STEP), o + Vector2(0, STEP)]
			var at: Array = [j * (nx + 1) + i, j * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i]
			var cut: Array = []
			for e in 4:
				var a := v[at[e]]
				var b := v[at[(e + 1) % 4]]
				if (a > 0.0) != (b > 0.0):
					cut.append((c[e] as Vector2).lerp(c[(e + 1) % 4], a / (a - b)))
			if cut.size() != 2:
				continue
			var p0: Vector2 = cut[0]
			var p1: Vector2 = cut[1]
			var m := (p0 + p1) * 0.5
			if Town.lived(lived, m.x, m.y) < 0.06 and m.y > -171.0 and m.y < -97.0 or Town.green(m.x, m.y) > 0.2 or Place.taken(m.x, m.y, 1.0, 1.0, 0.0) or Town.on_way(p0.x, p0.y) or Town.on_way(p1.x, p1.y) or Town.on_alph(m.x, m.y, 2.4):
				continue
			var long := p0.distance_to(p1)
			var way := (p1 - p0).normalized()
			var s := rng.randf_range(0.0, 0.3)
			while s < long:
				var big := rng.randf_range(0.62, 1.15)
				if rng.randf() < 0.93:
					var q := p0 + way * s + way.orthogonal() * rng.randf_range(-0.09, 0.09)
					k.put("fieldstone_%d" % (rng.randi() % 4), Transform3D(Basis(Vector3.UP, atan2(-way.y, way.x) + rng.randf_range(-0.45, 0.45)).scaled(Vector3(big, big * rng.randf_range(0.8, 1.25), big)), Vector3(q.x, Ground.town(q.x, q.y) - 0.01, q.y)))
					n += 1
				s += 0.50 * big + rng.randf_range(0.0, 0.10)
	return n


## the last banks above the boulevard, either side of the drum: too steep to sow, so they are painted as hanging gardens; and here one stands before them with one's jar. The bushes that
## stand on them are of the colour that is painted under them (the shader's own swathes)
static func _banks(g: Plants, rng: RandomNumberGenerator) -> int:
	var n := 0
	var x := -46.0
	while x < 46.0:
		x += 0.60
		var zz := -262.0
		while zz < -232.0:
			zz += 0.60
			var p := v2(x + rng.randf_range(-0.26, 0.26), zz + rng.randf_range(-0.26, 0.26))
			if White.over(p.x, p.y) or absf(p.x) < 5.9 or Andenes.held(p.x, p.y) or Andenes.in_house(p.x, p.y, 0.75) or Quarters.over(p.x, p.y, 0.6) or Town.on_path(p.x, p.y, 0.3) or Town.on_alph(p.x, p.y, 2.4):
				continue
			var steep := v2(Ground.town(p.x + 1.5, p.y) - Ground.town(p.x - 1.5, p.y), Ground.town(p.x, p.y + 1.5) - Ground.town(p.x, p.y - 1.5)).length() / 3.0
			if steep < 0.34:
				continue
			var y := Ground.town(p.x, p.y)
			if steep < 0.50:      # (its foot runs out into the grass: low things, close together)
				if rng.randf() < 0.80:
					g.put(["clover", "ferng", "lupin", "clover", "poppy", "sprig"][rng.randi() % 6], Vector3(p.x, y - 0.05, p.y), INF, rng.randf_range(0.6, 1.1))
					n += 1
				continue
			var hq := Vector3(p.x, y * 0.42, p.y)
			var t1 := _vn(hq * 0.62 + Vector3(5, 5, 5))
			var t2 := _vn(hq * 1.90 + Vector3(15, 15, 15))
			var kind := _vn(hq * 0.105 + Vector3(33, 33, 33)) + (t2 - 0.5) * 0.16 + (t1 - 0.5) * 0.14
			var fall := Vector3(p.x, y * 0.16, p.y)
			var drift := _vn(fall * 0.15 + Vector3(71, 71, 71)) * 0.42 + _vn(fall * 0.55 + Vector3(12, 12, 12)) * 0.26 + _vn(fall * 1.9 + Vector3(40, 40, 40)) * 0.16 + _vn(hq * 0.05 + Vector3(23, 23, 23)) * 0.16
			var hue := "mg" if kind < 0.40 else "or" if kind < 0.52 else "wh" if kind < 0.62 else "vi"
			var s := rng.randf_range(0.62, 1.05)
			var at := Vector3(p.x, y - 0.16, p.y)
			if drift > 0.565:
				if rng.randf() < 0.66:
					g.put("bl." + hue, at, INF, s)
					n += 1
				if rng.randf() < 0.20:      # (and spikes that stand up out of them)
					g.put({"mg": "fireweed", "or": "amar", "wh": "stipa", "vi": "lupin"}[hue], at + Vector3(0.18, 0.02, 0.14), INF, s * (0.95 if hue != "or" else 0.62))
					n += 1
				if rng.randf() < 0.30:
					g.put(["sh.gloss", "ferng", "sh.fig"][rng.randi() % 3], at, INF, s * 0.9)
					n += 1
			elif rng.randf() < 0.42:
				g.put(["sh.gloss", "ferng", "sh.sage", "sh.fig", "clover", "sh.cloud"][clampi(int(t1 * 7.0 - 0.5), 0, 5)], at, INF, s * rng.randf_range(0.8, 1.15))
				n += 1
	return n


static func _boats(k: Cd) -> void:
	k.put(Craft.barge(k), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3.ONE * 3.2), Vector3(-20, Ground.LAKE + 0.1, -888)))
	for q: Array in [[-175, -446, 1.51], [85, -446, -1.63], [12, -644, 0.04], [-42, -442, 0.15], [42, -442, -0.15], [210, -760, 0.9], [-330, -930, 2.2]]:
		k.put(Craft.barge(k), Transform3D(Basis(Vector3.UP, q[2]) * Basis.from_scale(Vector3.ONE * 2.0), Vector3(q[0], Ground.LAKE + 0.1, q[1])))
