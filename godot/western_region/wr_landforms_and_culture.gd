extends RefCounted
## Godot-Native 1K-PBR Geological Landforms, Hero Ancient Ruins, Waterfalls, Hydrated Cultural
## Architecture (`hayrant`, `dalab`, `eternian`, `hueru-kuran`, `dzagh-vardzi`, `hush-kin`,
## `timpar-kuran`), 5 Canonical Trade Goods & `KScript` Stele Plaques across all 16 stations of
## W Outer Wall (`wouterwall`), Farside (`farside`), The Crook (`crook`), and Veiled Mountains
## (`veiledmountains`) (`godot/western_region/wr_landforms_and_culture.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const WrSharedFlora := preload("res://western_region/wr_shared_flora.gd")
const AncientShipHulks := preload("res://krator/ancient_ship_hulks.gd")
const WATERFALL_SHADER := preload("res://shaders/water_fall.gdshader")

static var _puff_tex: Texture2D = null


static func _soft_puff_tex() -> Texture2D:
	if _puff_tex != null:
		return _puff_tex
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for py: int in range(sz):
		var dy := (float(py) + 0.5) / float(sz) * 2.0 - 1.0
		for px: int in range(sz):
			var dx := (float(px) + 0.5) / float(sz) * 2.0 - 1.0
			var r2 := dx * dx + dy * dy
			var a := pow(clampf(1.0 - r2, 0.0, 1.0), 2.3)
			img.set_pixel(px, py, Color(1.0, 1.0, 1.0, a))
	img.generate_mipmaps()
	_puff_tex = ImageTexture.create_from_image(img)
	return _puff_tex


static func _make_soft_puff_mat(tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_color = tint
	m.albedo_texture = _soft_puff_tex()
	m.roughness = 0.96
	m.metallic = 0.0
	m.metallic_specular = 0.05
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


static func _add_mist_or_smoke_emitter(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	tint: Color,
	amount: int,
	lifetime: float,
	vel_up: float,
	spread_r: float,
	quad_sz: float
) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = node_name
	p.position = pos
	p.amount = amount
	p.lifetime = lifetime
	p.preprocess = 1.4
	var qm := QuadMesh.new()
	qm.size = Vector2(quad_sz, quad_sz)
	qm.material = _make_soft_puff_mat(tint)
	p.mesh = qm
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = spread_r
	p.direction = Vector3(0.18, 1.0, 0.14).normalized()
	p.spread = 24.0
	p.gravity = Vector3(0.28, 0.35, 0.22)
	p.initial_velocity_min = vel_up * 0.7
	p.initial_velocity_max = vel_up * 1.25
	p.scale_amount_min = 0.75
	p.scale_amount_max = 1.65
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.0),
		Color(1.0, 1.0, 1.0, 0.42),
		Color(0.96, 0.97, 0.98, 0.24),
		Color(0.94, 0.96, 0.98, 0.0),
	])
	p.color_ramp = grad
	parent.add_child(p)
	return p


static func _min_footprint_terrain_y(sampler: RefCounted, cx: float, cz: float, radius_m: float) -> float:
	## Samples `terrain_h` across center + 8 mid-ring + 12 outer-perimeter points so rocks/spires on steep
	## slopes ALWAYS extend below the lowest downhill point of their entire XZ footprint (`0` floating/undercut edges!).
	var ymin := float(sampler.call("terrain_h", cx, cz))
	if radius_m <= 0.15:
		return ymin
	for i8: int in range(8):
		var a8 := float(i8) * TAU / 8.0
		var r8 := radius_m * 0.56
		ymin = minf(ymin, float(sampler.call("terrain_h", cx + cos(a8) * r8, cz + sin(a8) * r8)))
	for i12: int in range(12):
		var a12 := float(i12) * TAU / 12.0
		var r12 := radius_m * 1.06
		ymin = minf(ymin, float(sampler.call("terrain_h", cx + cos(a12) * r12, cz + sin(a12) * r12)))
	return ymin


static func _build_tapered_crag_spire(
	node_name: String,
	sampler: RefCounted,
	vx: float,
	vz: float,
	base_w: float,
	height_m: float,
	extra_bury_m: float,
	lean_xz: Vector2,
	mat: Material,
	segs: int = 7
) -> Node3D:
	## Builds a slope-anchored, multi-ribbed angular mountain pinnacle / sea-stack / crag spire
	## whose lower root plunges `extra_bury_m` deeper than the lowest downhill terrain point across `base_w * 1.45`!
	var vy := float(sampler.call("terrain_h", vx, vz))
	var ymin := _min_footprint_terrain_y(sampler, vx, vz, base_w * 1.45)
	var slope_drop := maxf(0.0, vy - ymin)
	var bury_m := slope_drop + maxf(extra_bury_m, 4.5)
	var c_lo := Color(0.42, 0.41, 0.40)
	var c_mid := Color(0.54, 0.52, 0.50)
	var c_hi := Color(0.62, 0.60, 0.57)
	var grp := Node3D.new()
	grp.name = node_name
	var s_main := maxi(5, mini(segs, 7))
	var mi := OrganicLoft.loft_organic_body([
		[Vector3(0.0, -bury_m, 0.0), base_w * 1.54, maxf(2.5, bury_m * 0.35), base_w * 1.42, c_lo, c_lo],
		[Vector3(0.0, -slope_drop * 0.55 - 1.2, 0.0), base_w * 1.28, maxf(2.0, slope_drop * 0.32 + 1.4), base_w * 1.16, c_lo, c_lo],
		[Vector3(0.0, 0.0, 0.0), base_w * 1.02, height_m * 0.14, base_w * 0.88, c_mid, c_lo],
		[Vector3(lean_xz.x * 0.24, height_m * 0.34, lean_xz.y * 0.24), base_w * 0.68, height_m * 0.18, base_w * 0.56, c_mid, c_lo],
		[Vector3(lean_xz.x * 0.62, height_m * 0.70, lean_xz.y * 0.62), base_w * 0.38, height_m * 0.15, base_w * 0.30, c_mid, c_mid],
		[Vector3(lean_xz.x * 0.90, height_m * 0.92, lean_xz.y * 0.90), base_w * 0.16, height_m * 0.07, base_w * 0.13, c_hi, c_mid],
		[Vector3(lean_xz.x, height_m, lean_xz.y), base_w * 0.05, 0.35, base_w * 0.04, c_hi, c_hi],
	], mat, s_main, 1)
	mi.name = "MainHorn"
	grp.add_child(mi)
	# Two welded angular lateral rock-buttress gendarmes so spires read as jagged eroded crags rather than smooth cones!
	for si_r: int in range(2):
		var ang_r := 0.85 + float(si_r) * 2.45
		var off_r := Vector2(cos(ang_r), sin(ang_r)) * (base_w * 0.46)
		var h_sub := height_m * (0.56 if si_r == 0 else 0.40)
		var w_sub := base_w * (0.56 if si_r == 0 else 0.46)
		var sub := OrganicLoft.loft_organic_body([
			[Vector3(off_r.x * 1.15, -bury_m, off_r.y * 1.15), w_sub * 1.45, maxf(2.0, bury_m * 0.3), w_sub * 1.32, c_lo, c_lo],
			[Vector3(off_r.x, 0.0, off_r.y), w_sub, h_sub * 0.20, w_sub * 0.84, c_mid, c_lo],
			[Vector3(off_r.x * 0.72 + lean_xz.x * 0.25, h_sub * 0.68, off_r.y * 0.72 + lean_xz.y * 0.25), w_sub * 0.44, h_sub * 0.18, w_sub * 0.36, c_mid, c_mid],
			[Vector3(off_r.x * 0.52 + lean_xz.x * 0.38, h_sub, off_r.y * 0.52 + lean_xz.y * 0.38), w_sub * 0.08, 0.30, w_sub * 0.07, c_hi, c_hi],
		], mat, 6, 1)
		sub.name = "CragRib_%d" % si_r
		sub.rotation.y = float(si_r) * 0.7
		grp.add_child(sub)
	return grp


static func _add_waterfall_curtain(
	parent: Node3D,
	node_name: String,
	lip_center: Vector3,
	fwd_xz: Vector2,
	lip_width: float,
	drop_h: float,
	arc_out: float,
	tint_lin: Vector3
) -> MeshInstance3D:
	var dir := fwd_xz.normalized() if fwd_xz.length_squared() > 1e-5 else Vector2(1.0, 0.0)
	var right := Vector3(-dir.y, 0.0, dir.x)
	var fwd3 := Vector3(dir.x, 0.0, dir.y)
	var cols_u := 14
	var rows_v := 18
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for iv: int in range(rows_v):
		var v0 := float(iv) / float(rows_v)
		var v1 := float(iv + 1) / float(rows_v)
		var w0 := lip_width * (1.0 + 0.24 * v0)
		var w1 := lip_width * (1.0 + 0.24 * v1)
		var y0 := -drop_h * (v0 * v0 * 0.72 + v0 * 0.28)
		var y1 := -drop_h * (v1 * v1 * 0.72 + v1 * 0.28)
		var r0 := -1.15 * (1.0 - smoothstep(0.0, 0.16, v0)) + arc_out * pow(v0, 0.78)
		var r1 := -1.15 * (1.0 - smoothstep(0.0, 0.16, v1)) + arc_out * pow(v1, 0.78)
		for iu: int in range(cols_u):
			var u0 := float(iu) / float(cols_u)
			var u1 := float(iu + 1) / float(cols_u)
			var bow0 := sin(u0 * PI) * 0.65
			var bow1 := sin(u1 * PI) * 0.65
			var p00 := lip_center + right * ((u0 - 0.5) * w0) + fwd3 * (r0 + bow0 * v0) + Vector3(0.0, y0, 0.0)
			var p10 := lip_center + right * ((u1 - 0.5) * w0) + fwd3 * (r0 + bow1 * v0) + Vector3(0.0, y0, 0.0)
			var p01 := lip_center + right * ((u0 - 0.5) * w1) + fwd3 * (r1 + bow0 * v1) + Vector3(0.0, y1, 0.0)
			var p11 := lip_center + right * ((u1 - 0.5) * w1) + fwd3 * (r1 + bow1 * v1) + Vector3(0.0, y1, 0.0)
			var nrm := (fwd3 + Vector3(0.0, 0.32, 0.0)).normalized()
			for tv: Array in [
				[p00, p01, p10, Vector2(u0, v0), Vector2(u0, v1), Vector2(u1, v0)],
				[p10, p01, p11, Vector2(u1, v0), Vector2(u0, v1), Vector2(u1, v1)],
			]:
				for k: int in range(3):
					st.set_normal(nrm)
					st.set_uv(tv[3 + k] as Vector2)
					st.add_vertex(tv[k] as Vector3)

	var sm := ShaderMaterial.new()
	sm.shader = WATERFALL_SHADER
	sm.set_shader_parameter("colour", tint_lin)
	sm.set_shader_parameter("opacity", 0.94)
	sm.set_shader_parameter("lip_w", lip_width)
	sm.set_shader_parameter("side_margin", 0.0)
	sm.set_shader_parameter("side_edge", maxf(0.85, lip_width * 0.14))
	sm.set_shader_parameter("lip_k", 0.88)
	sm.set_shader_parameter("foot_k", 0.94)

	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = st.commit()
	mi.material_override = sm
	mi.set_meta("is_waterfall", true)
	mi.set_meta("lip_y", lip_center.y)
	parent.add_child(mi)
	return mi


static func _build_disc_mesh(rad: float, segs: int, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(segs):
		var a0 := float(i) * TAU / float(segs)
		var a1 := float(i + 1) * TAU / float(segs)
		var p0 := Vector3.ZERO
		var p1 := Vector3(cos(a0) * rad, 0.0, sin(a0) * rad)
		var p2 := Vector3(cos(a1) * rad, 0.0, sin(a1) * rad)
		for vp: Array in [[p0, Vector2(0.5, 0.5)], [p2, Vector2(0.5 + 0.5 * cos(a1), 0.5 + 0.5 * sin(a1))], [p1, Vector2(0.5 + 0.5 * cos(a0), 0.5 + 0.5 * sin(a0))]]:
			st.set_normal(Vector3.UP)
			st.set_uv(vp[1] as Vector2)
			st.add_vertex(vp[0] as Vector3)
	var m := st.commit()
	if m.get_surface_count() > 0 and mat != null:
		m.surface_set_material(0, mat)
	return m


static func _build_rim_collar_mesh(
	r_inner: float,
	r_outer: float,
	lip_h: float,
	skirt_depth: float,
	segs: int,
	mat: Material,
	scallop_amp: float = 0.08
) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prof: Array = [
		[r_inner * 0.92, -0.35, Vector2(-0.8, 0.4)],
		[r_inner, lip_h * 0.85, Vector2(-0.5, 0.85)],
		[lerpf(r_inner, r_outer, 0.45), lip_h, Vector2(0.0, 1.0)],
		[r_outer, lip_h * 0.55, Vector2(0.65, 0.75)],
		[r_outer + skirt_depth * 0.24, -skirt_depth, Vector2(0.92, 0.35)],
	]
	for iseg: int in range(segs):
		var a0 := float(iseg) * TAU / float(segs)
		var a1 := float(iseg + 1) * TAU / float(segs)
		var w0 := 1.0 + scallop_amp * sin(a0 * 5.0)
		var w1 := 1.0 + scallop_amp * sin(a1 * 5.0)
		for ip: int in range(prof.size() - 1):
			var pr0: Array = prof[ip]
			var pr1: Array = prof[ip + 1]
			var r00 := float(pr0[0]) * w0
			var r10 := float(pr0[0]) * w1
			var r01 := float(pr1[0]) * w0
			var r11 := float(pr1[0]) * w1
			var y0 := float(pr0[1])
			var y1 := float(pr1[1])
			var q00 := Vector3(cos(a0) * r00, y0, sin(a0) * r00)
			var q10 := Vector3(cos(a1) * r10, y0, sin(a1) * r10)
			var q01 := Vector3(cos(a0) * r01, y1, sin(a0) * r01)
			var q11 := Vector3(cos(a1) * r11, y1, sin(a1) * r11)
			var nr0: Vector2 = pr0[2]
			var nr1: Vector2 = pr1[2]
			var n00 := Vector3(cos(a0) * nr0.x, nr0.y, sin(a0) * nr0.x).normalized()
			var n10 := Vector3(cos(a1) * nr0.x, nr0.y, sin(a1) * nr0.x).normalized()
			var n01 := Vector3(cos(a0) * nr1.x, nr1.y, sin(a0) * nr1.x).normalized()
			var n11 := Vector3(cos(a1) * nr1.x, nr1.y, sin(a1) * nr1.x).normalized()
			for tri: Array in [
				[q00, q01, q10, n00, n01, n10, Vector2(float(iseg) * 0.25, float(ip) * 0.35), Vector2(float(iseg) * 0.25, float(ip + 1) * 0.35), Vector2(float(iseg + 1) * 0.25, float(ip) * 0.35)],
				[q10, q01, q11, n10, n01, n11, Vector2(float(iseg + 1) * 0.25, float(ip) * 0.35), Vector2(float(iseg) * 0.25, float(ip + 1) * 0.35), Vector2(float(iseg + 1) * 0.25, float(ip + 1) * 0.35)],
			]:
				for k: int in range(3):
					st.set_normal(tri[3 + k] as Vector3)
					st.set_uv(tri[6 + k] as Vector2)
					st.add_vertex(tri[k] as Vector3)
	var m := st.commit()
	if m.get_surface_count() > 0 and mat != null:
		m.surface_set_material(0, mat)
	return m


static func _hits_avoid(px: float, pz: float, avoid_2d: Array, pad_scale: float = 0.85) -> bool:
	for av: Vector3 in avoid_2d:
		if Vector2(px - av.x, pz - av.y).length() < av.z * pad_scale:
			return true
	return false


static func _seat_kit(
	parent: Node3D,
	kit: Dictionary,
	proto_key: String,
	node_name: String,
	x: float,
	z: float,
	yaw: float,
	scale_f: float,
	sampler: RefCounted,
	plinth_mat: Material,
	avoid_2d: Array,
	avoid_r: float = 15.0
) -> Node3D:
	var key_use := proto_key
	if not kit.has(key_use):
		for k_cand: Variant in kit.keys():
			if str(k_cand).begins_with(proto_key.split("#")[0]):
				key_use = str(k_cand)
				break
	if not kit.has(key_use) and not kit.is_empty():
		key_use = str(kit.keys()[0])
	var inst := KitPbrHydrator.spawn_seated_kit_proto(
		parent, kit, key_use, node_name, x, z, yaw, scale_f, sampler, plinth_mat, 0.16
	)
	if inst != null:
		avoid_2d.append(Vector3(x, z, avoid_r))
	return inst


static func _spawn_trade_and_stele(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	tx0: float,
	tz0: float,
	sampler: RefCounted,
	mats: Dictionary,
	avoid_2d: Array
) -> int:
	var goods_by_biome: Dictionary = {
		"wouterwall": [
			["loess_millet_sack", Vector2(-1.3, -0.7), Vector3(0.76, 0.56, 0.62), "loess_earth"],
			["cured_furlarch_plank", Vector2(0.0, -0.9), Vector3(1.42, 0.34, 0.58), "cedar_bark"],
			["puya_pith_bale", Vector2(1.4, -0.6), Vector3(0.84, 0.62, 0.68), "moss_turf"],
			["hayrant_totem_brass", Vector2(-0.8, 0.8), Vector3(0.58, 0.68, 0.54), "verdigris_bronze"],
			["dried_trench_char", Vector2(0.9, 0.8), Vector3(0.88, 0.46, 0.58), "megabreccia"],
		],
		"farside": [
			["calcined_kelp_soda_cask", Vector2(-1.4, -0.7), Vector3(0.74, 0.88, 0.74), "cedar_bark"],
			["iodine_crystal_jar", Vector2(-0.1, -0.9), Vector3(0.56, 0.74, 0.56), "verdigris_bronze"],
			["dried_landkelp_bale", Vector2(1.4, -0.6), Vector3(1.18, 0.62, 0.78), "moss_turf"],
			["spraycoral_lime_sack", Vector2(-0.8, 0.8), Vector3(0.78, 0.58, 0.66), "spray_coral"],
			["cured_lungoctopus_mantle", Vector2(0.9, 0.8), Vector3(0.86, 0.48, 0.68), "travertine"],
		],
		"crook": [
			["sawn_nephrite_jade_slab", Vector2(-1.4, -0.7), Vector3(1.08, 0.44, 0.68), "nephrite_jade"],
			["baleen_spring_coil", Vector2(0.0, -0.9), Vector3(0.76, 0.64, 0.76), "kanopi_concrete"],
			["pressed_fogsponge_cake", Vector2(1.4, -0.6), Vector3(0.84, 0.54, 0.66), "travertine"],
			["qvevri_mountain_wine_jar", Vector2(-0.8, 0.8), Vector3(0.66, 0.92, 0.66), "loess_earth"],
			["hush_bronze_bell_ingot", Vector2(0.9, 0.8), Vector3(0.62, 0.68, 0.62), "verdigris_bronze"],
		],
		"veiledmountains": [
			["attus_elm_bark_cloth_bolt", Vector2(-1.4, -0.7), Vector3(1.14, 0.48, 0.62), "loess_earth"],
			["smoked_veil_salmon_rack", Vector2(0.0, -0.9), Vector3(1.06, 0.56, 0.58), "cedar_bark"],
			["carved_inau_prayer_bundle", Vector2(1.4, -0.6), Vector3(0.68, 0.84, 0.56), "kanopi_concrete"],
			["amber_fogsponge_oil_flask", Vector2(-0.8, 0.8), Vector3(0.58, 0.76, 0.58), "travertine"],
			["kanopi_verdigris_relic_chime", Vector2(0.9, 0.8), Vector3(0.72, 0.64, 0.58), "verdigris_bronze"],
		],
	}
	var specs: Array = goods_by_biome.get(biome_id, goods_by_biome["wouterwall"])
	var grp := Node3D.new()
	grp.name = "WrTradeAndSteleDepot"
	parent.add_child(grp)
	avoid_2d.append(Vector3(tx0, tz0, 7.5))

	var placed := 0
	for si: int in range(specs.size()):
		var sr: Array = specs[si]
		var off: Vector2 = sr[1]
		var sz: Vector3 = sr[2]
		var px := tx0 + off.x
		var pz := tz0 + off.y
		var py := float(sampler.call("terrain_h", px, pz))
		var m_use := mats.get(str(sr[3]), mats["megabreccia"]) as Material
		var mi := MeshInstance3D.new()
		mi.name = "WrTradeCargo_%s" % str(sr[0])
		# `build_bevelled_rock_mesh` ALREADY places `y = 0` at its bottom base! Seat `-0.08 m` into terrain (`0` floating!):
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.08, m_use, 9401 + si * 17, 10, 6)
		mi.material_override = m_use
		mi.position = Vector3(px, py - 0.08, pz)
		mi.set_meta("trade_good", str(sr[0]))
		grp.add_child(mi)
		placed += 1

	var sx := tx0 - 2.15
	var sz_p := tz0 + 0.45
	var sy := float(sampler.call("terrain_h", sx, sz_p))
	var stele_m := mats.get("nephrite_jade" if biome_id == "crook" else "megabreccia") as Material
	var stele := MeshInstance3D.new()
	stele.name = "WrKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.84, 1.82, 0.38), 0.06, stele_m, 9499, 10, 8)
	stele.material_override = stele_m
	stele.position = Vector3(sx, sy - 0.14, sz_p)
	grp.add_child(stele)

	var pq := MeshInstance3D.new()
	pq.name = "WrKScriptPlaque"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.58, 0.40)
	pq.mesh = qm
	pq.material_override = KScript.qori_plaque_mat(biome_id + " " + station_id)
	pq.position = Vector3(sx, sy + 1.04, sz_p + 0.22)
	grp.add_child(pq)
	return placed


static func build_station_landforms_and_culture(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	flora_protos: Dictionary,
	water_pool_mat: Material,
	kits: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var root := Node3D.new()
	root.name = "WrLandformsAndCulture"
	parent.add_child(root)

	var rng := KRand.Stream.new(0x57524C46 + (biome_id + "/" + station_id).hash())
	var buildings_placed := 0
	var hero_landforms := 0
	var waterfalls_built := 0
	var warning_stelae := 0
	var spraycoral_heads := 0
	var rimstone_pool_ys: Array[float] = []
	var hearthring_wells := 0
	var nurse_logs := 0
	var chasm_spans := 0
	var oculus_built := 0
	var oculus_diameter_m := 0.0
	var drawdown_float_rod: Node3D = null
	var min_building_y := 1e9
	var hero_veilcomb_positions: Array[Vector3] = []
	var trade_anchor := Vector2(18.0, 22.0)

	# ==========================================================================
	# 1. W OUTER WALL (`tablelands`, `slumps`, `sturzstrom`, `edge`)
	# ==========================================================================
	if biome_id == "wouterwall":
		var hayrant_kit: Dictionary = kits.get("hayrant", {})
		var dalab_kit: Dictionary = kits.get("dalab", {})

		if station_id == "tablelands":
			# Seat `hayrant` buildings FIRST so `avoid_2d` keeps earth pillars & mounds clear!
			for bs: Array in [
				["hy_loess_yaodong#0", "WrHayrantYaodong", -24.0, -34.0, 0.05, 1.0],
				["hy_terrace_row_poor#0", "WrHayrantTerraceRow", 24.0, 62.0, -0.35, 1.0],
				["hy_grand_cyber_totem#0", "WrHayrantCyberTotem", -6.0, 56.0, 0.20, 1.0],
				["hy_spring_stepwell#0", "WrHayrantStepwell", 14.0, -14.0, 1.57, 1.0],
			]:
				var inst := _seat_kit(root, hayrant_kit, str(bs[0]), str(bs[1]), float(bs[2]), float(bs[3]), float(bs[4]), float(bs[5]), sampler, mats["loess_earth"] as Material, avoid_2d)
				if inst != null:
					buildings_placed += 1
			trade_anchor = Vector2(4.0, 52.0)

			# A. 5 Recessed *Yaodong* Loess Cave-Dwelling Arch Portals along the gully wall (`z ~ -30 m`)
			for yi: int in range(5):
				var yx := -68.0 + float(yi) * 29.0
				if absf(yx - (-24.0)) < 11.0:
					yx += 13.0
				var yz := 7.0 * sin(yx * 0.011) - 29.0
				var yy := float(sampler.call("terrain_h", yx, yz))
				var arch := OrganicLoft.loft_organic_body([
					[Vector3(-2.3, -1.2, 0.0), 0.72, 1.8, 0.95, Color(0.76, 0.66, 0.48), Color(0.68, 0.58, 0.40)],
					[Vector3(-1.5, 2.2, 0.0), 0.62, 0.95, 0.88, Color(0.78, 0.68, 0.50), Color(0.70, 0.60, 0.42)],
					[Vector3(0.0, 3.1, 0.0), 0.58, 0.75, 0.88, Color(0.80, 0.70, 0.52), Color(0.72, 0.62, 0.44)],
					[Vector3(1.5, 2.2, 0.0), 0.62, 0.95, 0.88, Color(0.78, 0.68, 0.50), Color(0.70, 0.60, 0.42)],
					[Vector3(2.3, -1.2, 0.0), 0.72, 1.8, 0.95, Color(0.76, 0.66, 0.48), Color(0.68, 0.58, 0.40)],
				], mats["loess_earth"] as Material, 14, 3)
				arch.name = "WrYaodongPortal_%d" % yi
				arch.position = Vector3(yx, yy - 0.25, yz)
				root.add_child(arch)
				var door := MeshInstance3D.new()
				door.name = "WrYaodongDoor_%d" % yi
				door.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(2.5, 2.7, 0.55), 0.05, mats["cedar_bark"] as Material, 8100 + yi, 8, 6)
				door.material_override = mats["cedar_bark"] as Material
				door.position = Vector3(yx, yy - 0.35, yz - 0.35)
				root.add_child(door)
				avoid_2d.append(Vector3(yx, yz, 6.5))
				hero_landforms += 1

			# B. 10 Boulder-Capped Loess Earth Pillars (`9-18 m` tall) inside the trunk gully slopes
			for pi: int in range(10):
				var px := -96.0 + float(pi) * 21.5 + (rng.next() - 0.5) * 5.0
				var side_s := -1.0 if (pi % 2 == 0) else 1.0
				var pz := 7.0 * sin(px * 0.011) + side_s * (13.0 + rng.next() * 11.0)
				if _hits_avoid(px, pz, avoid_2d, 0.9):
					pz += side_s * 12.0
				var py := float(sampler.call("terrain_h", px, pz))
				var ph := 9.0 + rng.next() * 8.5
				var pr := 1.45 + rng.next() * 0.60
				var pillar := OrganicLoft.loft_organic_body([
					[Vector3(0.0, -3.2, 0.0), pr * 1.48, 1.4, pr * 1.42, Color(0.72, 0.62, 0.44), Color(0.64, 0.54, 0.38)],
					[Vector3(0.0, ph * 0.48, 0.0), pr * 0.92, ph * 0.30, pr * 0.88, Color(0.78, 0.68, 0.50), Color(0.70, 0.60, 0.42)],
					[Vector3(0.0, ph, 0.0), pr * 0.58, 0.65, pr * 0.56, Color(0.82, 0.74, 0.56), Color(0.74, 0.64, 0.46)],
				], mats["loess_earth"] as Material, 14, 3)
				pillar.name = "WrLoessEarthPillar_%d" % pi
				pillar.position = Vector3(px, py, pz)
				root.add_child(pillar)
				var cap := MeshInstance3D.new()
				cap.name = "WrEarthPillarCap_%d" % pi
				cap.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(pr * 1.90, pr * 0.95, pr * 1.70), 0.11, mats["megabreccia"] as Material, 8150 + pi, 12, 8)
				cap.material_override = mats["megabreccia"] as Material
				cap.position = Vector3(px, py + ph - 0.25, pz)
				cap.rotation.y = rng.next() * TAU
				root.add_child(cap)
				avoid_2d.append(Vector3(px, pz, pr * 2.2))
				hero_landforms += 1

			# C. 7 Fluted Colonial `dusttower` Mounds (`6-13 m` tall) on the flat *yuan* table
			for di: int in range(7):
				var dx := -96.0 + float(di) * 31.0
				var dz := (-76.0 - float(di % 3) * 14.0) if (di < 4) else (68.0 + float(di % 3) * 12.0)
				var dy := float(sampler.call("terrain_h", dx, dz))
				var dh := 6.8 + float(di % 4) * 1.85
				var dt := OrganicLoft.loft_organic_body([
					[Vector3(0.0, -1.6, 0.0), 2.45, 0.9, 2.35, Color(0.24, 0.20, 0.18), Color(0.18, 0.16, 0.15)],
					[Vector3(0.0, dh * 0.52, 0.0), 1.38, dh * 0.28, 1.32, Color(0.62, 0.34, 0.16), Color(0.28, 0.22, 0.18)],
					[Vector3(0.0, dh, 0.0), 0.42, 0.55, 0.40, Color(0.74, 0.42, 0.18), Color(0.32, 0.24, 0.18)],
				], mats["travertine"] as Material, 14, 3)
				dt.name = "WrDustTowerMound_%d" % di
				dt.position = Vector3(dx, dy, dz)
				root.add_child(dt)
				avoid_2d.append(Vector3(dx, dz, 4.6))
				hero_landforms += 1

		elif station_id == "slumps":
			for bs2: Array in [
				["hy_scarp_cellar_poor#0", "WrHayrantScarpCellar", 58.0, -22.0, -1.2, 1.0],
				["hy_larch_chise_poor#0", "WrHayrantFisheryChise", 66.0, 18.0, -1.5, 1.0],
				["hy_cyber_totem_obelisk#0", "WrHayrantLakeObelisk", 52.0, 4.0, -1.4, 1.0],
			]:
				var inst2 := _seat_kit(root, hayrant_kit, str(bs2[0]), str(bs2[1]), float(bs2[2]), float(bs2[3]), float(bs2[4]), float(bs2[5]), sampler, mats["megabreccia"] as Material, avoid_2d)
				if inst2 != null:
					buildings_placed += 1
			trade_anchor = Vector2(56.0, -6.0)

			# 14 Storr-Like Back-Tilted Tapered `megabreccia` Landslip Pinnacles (`16-29 m` tall, slope-anchored!)
			var scarp_xs: Array[float] = [-108.0, -32.0, 36.0]
			for si_p: int in range(14):
				var sx_c := scarp_xs[si_p % 3] + (rng.next() - 0.5) * 14.0
				var sz_c := -88.0 + float(si_p) * 13.0 + (rng.next() - 0.5) * 7.0
				if _hits_avoid(sx_c, sz_c, avoid_2d, 0.9):
					continue
				var sy_c := float(sampler.call("terrain_h", sx_c, sz_c))
				var sh := 16.0 + rng.next() * 13.0
				var sw := 3.8 + rng.next() * 2.2
				var pin := _build_tapered_crag_spire("WrSlumpPinnacle_%d" % si_p, sampler, sx_c, sz_c, sw, sh, 6.0, Vector2(-2.2, (rng.next() - 0.5) * 1.4), mats["megabreccia"] as Material, 10)
				pin.position = Vector3(sx_c, sy_c, sz_c)
				pin.rotation.y = rng.next() * 0.45
				root.add_child(pin)
				avoid_2d.append(Vector3(sx_c, sz_c, sw * 1.35))
				hero_landforms += 1

		elif station_id == "sturzstrom":
			for bs3: Array in [
				["hy_larch_chise_poor#0", "WrHayrantLobeChise", -34.0, -32.0, 0.45, 1.0],
				["hy_ancestor_barrow#0", "WrHayrantAncestorBarrow", 18.0, -42.0, 0.10, 1.0],
				["hy_cyber_totem_obelisk#0", "WrHayrantRampartTotem", 74.0, -18.0, -1.35, 1.0],
			]:
				var inst3 := _seat_kit(root, hayrant_kit, str(bs3[0]), str(bs3[1]), float(bs3[2]), float(bs3[3]), float(bs3[4]), float(bs3[5]), sampler, mats["megabreccia"] as Material, avoid_2d)
				if inst3 != null:
					buildings_placed += 1
			trade_anchor = Vector2(-22.0, -28.0)

			# 10 Angular Rafted `megabreccia` Megablocks (`10-18 m`) deeply embedded below min footprint Y on Fresh Lobe + 10 Old-Lobe Boulders
			for mi_b: int in range(10):
				var fx := -88.0 + float(mi_b) * 16.5 + (rng.next() - 0.5) * 6.0
				var fz := 14.0 + rng.next() * 72.0
				var fsz := Vector3(10.5 + rng.next() * 7.5, 8.2 + rng.next() * 5.2, 9.2 + rng.next() * 6.5)
				var f_ymin := _min_footprint_terrain_y(sampler, fx, fz, maxf(fsz.x, fsz.z) * 0.52)
				var mb := MeshInstance3D.new()
				mb.name = "WrFreshSturzstromMegablock_%d" % mi_b
				mb.mesh = OrganicLoft.build_bevelled_rock_mesh(fsz, 0.10, mats["megabreccia"] as Material, 8250 + mi_b, 14, 10)
				mb.material_override = mats["megabreccia"] as Material
				mb.position = Vector3(fx, f_ymin - 1.45, fz)
				mb.rotation = Vector3((rng.next() - 0.5) * 0.14, rng.next() * TAU, (rng.next() - 0.5) * 0.14)
				root.add_child(mb)
				avoid_2d.append(Vector3(fx, fz, maxf(fsz.x, fsz.z) * 0.72))
				hero_landforms += 1

				var ox := -82.0 + float(mi_b) * 16.0
				var oz := -18.0 - rng.next() * 64.0
				if not _hits_avoid(ox, oz, avoid_2d, 0.9):
					var osz := Vector3(4.2 + rng.next() * 2.8, 2.8 + rng.next() * 1.4, 3.8 + rng.next() * 2.4)
					var o_ymin := _min_footprint_terrain_y(sampler, ox, oz, maxf(osz.x, osz.z) * 0.50)
					var ob := MeshInstance3D.new()
					ob.name = "WrOldLobeRoundedBoulder_%d" % mi_b
					ob.mesh = OrganicLoft.build_bevelled_rock_mesh(osz, 0.12, mats["moss_turf"] as Material, 8280 + mi_b, 12, 8)
					ob.material_override = mats["moss_turf"] as Material
					ob.position = Vector3(ox, o_ymin - 0.55, oz)
					ob.rotation.y = rng.next() * TAU
					root.add_child(ob)

		else: # `edge`
			for bs4: Array in [
				["dalab_compound#0", "WrDalabEscarpmentCompound", -104.0, 58.0, 0.35, 1.0],
				["dalab_hut_a#0", "WrDalabGuardHut", -82.0, 74.0, -0.25, 1.0],
				["dalab_warehouse#0", "WrDalabCaravanStore", -118.0, 36.0, 0.65, 1.0],
			]:
				var inst4 := _seat_kit(root, dalab_kit, str(bs4[0]), str(bs4[1]), float(bs4[2]), float(bs4[3]), float(bs4[4]), float(bs4[5]), sampler, mats["loess_earth"] as Material, avoid_2d)
				if inst4 != null:
					buildings_placed += 1
			trade_anchor = Vector2(-92.0, 48.0)

			var x_lip := -52.0
			for step_i: int in range(85):
				var xc := -92.0 + float(step_i) * 1.0
				var hc := float(sampler.call("terrain_h", xc, 0.0))
				if hc <= 3607.5:
					x_lip = xc
					break
			var y_lip := minf(3607.8, float(sampler.call("terrain_h", x_lip, 0.0)) - 0.35)
			var y_foot := float(sampler.call("terrain_h", x_lip + 22.0, 0.0))
			var drop_e := maxf(18.0, y_lip - y_foot + 0.8)
			_add_waterfall_curtain(
				root, "WrMidWallContactSpringWaterfall",
				Vector3(x_lip, y_lip, 0.0), Vector2(1.0, 0.0),
				8.5, drop_e, 10.5, Vector3(0.44, 0.64, 0.68)
			)
			_add_mist_or_smoke_emitter(
				root, "WrContactSpringPlungeMist",
				Vector3(x_lip + 11.0, y_foot + 1.4, 0.0),
				Color(0.88, 0.93, 0.96, 0.55), 26, 2.8, 2.4, 4.2, 5.5
			)
			waterfalls_built += 1

			for di2: int in range(6):
				var dx2 := -152.0 + float(di2) * 11.0
				var dz2 := -78.0 + float(di2 % 3) * 56.0
				if _hits_avoid(dx2, dz2, avoid_2d, 0.9):
					dz2 -= 22.0
				var dy2 := float(sampler.call("terrain_h", dx2, dz2))
				var dh2 := 7.2 + float(di2 % 3) * 2.1
				var dt2 := OrganicLoft.loft_organic_body([
					[Vector3(0.0, -1.5, 0.0), 2.3, 0.9, 2.2, Color(0.24, 0.20, 0.18), Color(0.18, 0.16, 0.15)],
					[Vector3(0.0, dh2 * 0.5, 0.0), 1.3, dh2 * 0.28, 1.25, Color(0.62, 0.34, 0.16), Color(0.28, 0.22, 0.18)],
					[Vector3(0.0, dh2, 0.0), 0.44, 0.55, 0.44, Color(0.74, 0.42, 0.18), Color(0.32, 0.24, 0.18)],
				], mats["travertine"] as Material, 14, 3)
				dt2.name = "WrEdgeDustTower_%d" % di2
				dt2.position = Vector3(dx2, dy2, dz2)
				root.add_child(dt2)
				avoid_2d.append(Vector3(dx2, dz2, 4.5))
				hero_landforms += 1

	# ==========================================================================
	# 2. FARSIDE (`farport`, `front`, `strand`, `cloud`)
	# ==========================================================================
	elif biome_id == "farside":
		var eternian_kit: Dictionary = kits.get("eternian", {})

		if station_id == "farport":
			for fbs: Array in [
				["et_quay#0", "WrFarportHarbourQuay", -24.0, -26.0, -1.57, 1.0],
				["et_factory_quarter#0", "WrFarportSodaFactory", -24.0, 108.0, 3.14, 1.0],
				["et_mod_farport_upper#0", "WrFarportUpperHouse", 24.0, 114.0, 3.10, 1.0],
				["et_kelp_kiln#0", "WrFarportKelpKiln", 46.0, 96.0, 2.8, 1.0],
				["et_lime_kiln#0", "WrFarportLimeKiln", -56.0, 98.0, -2.9, 1.0],
				["et_kelp_rack#0", "WrFarportKelpRack", 10.0, 92.0, 0.2, 1.0],
			]:
				var finst := _seat_kit(root, eternian_kit, str(fbs[0]), str(fbs[1]), float(fbs[2]), float(fbs[3]), float(fbs[4]), float(fbs[5]), sampler, mats["megabreccia"] as Material, avoid_2d)
				if finst != null:
					buildings_placed += 1
			_add_mist_or_smoke_emitter(root, "WrKelpKilnSmoke", Vector3(46.0, float(sampler.call("terrain_h", 46.0, 96.0)) + 4.2, 96.0), Color(0.76, 0.78, 0.80, 0.48), 22, 3.4, 2.2, 1.2, 3.8)
			_add_mist_or_smoke_emitter(root, "WrLimeKilnSmoke", Vector3(-56.0, float(sampler.call("terrain_h", -56.0, 98.0)) + 4.4, 98.0), Color(0.82, 0.82, 0.80, 0.46), 20, 3.2, 2.1, 1.2, 3.6)
			trade_anchor = Vector2(2.0, 104.0)

			# A. Timber Shipwright Slipway & Carvel Hull-in-Frame beside drowned `Ling-Ma` Harbour (`(-34, -8)`)
			var sx_h := -34.0
			var sz_h := -8.0
			var sy_h := maxf(0.4, float(sampler.call("terrain_h", sx_h, sz_h)))
			var hull_frame := OrganicLoft.loft_organic_body([
				[Vector3(0.0, 0.4, -6.5), 0.35, 0.85, 0.45, Color(0.46, 0.32, 0.20), Color(0.36, 0.24, 0.15)],
				[Vector3(0.0, 0.7, -2.5), 1.85, 1.15, 1.2, Color(0.50, 0.35, 0.22), Color(0.38, 0.26, 0.16)],
				[Vector3(0.0, 0.8, 2.2), 2.05, 1.25, 1.2, Color(0.50, 0.35, 0.22), Color(0.38, 0.26, 0.16)],
				[Vector3(0.0, 1.2, 6.8), 0.28, 1.35, 0.45, Color(0.46, 0.32, 0.20), Color(0.36, 0.24, 0.15)],
			], mats["cedar_bark"] as Material, 16, 3)
			hull_frame.name = "WrFarportSlipwayHull"
			hull_frame.position = Vector3(sx_h, sy_h - 0.35, sz_h)
			hull_frame.rotation.y = -0.55
			root.add_child(hull_frame)
			avoid_2d.append(Vector3(sx_h, sz_h, 9.0))
			hero_landforms += 1

			# B. 8 V-Chevron Megatsunami Boulder Ridges & 16 Emergent `spraycoral` Reef Mounds (`y = 0` base tucked `-0.28 m` into bench!)
			for ci: int in range(8):
				var cx_v := -8.0 + float(ci) * 16.0
				var cz_v := -56.0 + float(ci % 3) * 24.0
				if _hits_avoid(cx_v, cz_v, avoid_2d, 0.85):
					continue
				var cy_v := float(sampler.call("terrain_h", cx_v, cz_v))
				if cy_v > 1.5 and cy_v < 60.0 and float(sampler.call("water_h", cx_v, cz_v)) < cy_v - 0.3:
					for arm_s: float in [-1.0, 1.0]:
						var ax := cx_v + arm_s * 1.9
						var az := cz_v - 1.6
						var ay_min := _min_footprint_terrain_y(sampler, ax, az, 2.7)
						var chev := MeshInstance3D.new()
						chev.name = "WrTsunamiBoulderChevron_%d_%s" % [ci, "L" if arm_s < 0.0 else "R"]
						chev.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.8, 1.45, 5.4), 0.10, mats["megabreccia"] as Material, 8301 + ci, 10, 8)
						chev.material_override = mats["megabreccia"] as Material
						chev.position = Vector3(ax, ay_min - 0.30, az)
						chev.rotation.y = arm_s * 0.48
						root.add_child(chev)
					hero_landforms += 1

			for sci: int in range(16):
				var scx := -12.0 + (rng.next() * 2.0 - 0.5) * 92.0
				var scz := -78.0 + rng.next() * 94.0
				if _hits_avoid(scx, scz, avoid_2d, 0.85):
					continue
				var scy := float(sampler.call("terrain_h", scx, scz))
				if scy < 1.2 or scy > 58.0 or float(sampler.call("water_h", scx, scz)) > scy - 0.25:
					continue
				var cr_sz := Vector3(1.6 + rng.next() * 1.4, 1.15 + rng.next() * 0.75, 1.5 + rng.next() * 1.3)
				var sc_ymin := _min_footprint_terrain_y(sampler, scx, scz, maxf(cr_sz.x, cr_sz.z) * 0.50)
				var cm := MeshInstance3D.new()
				cm.name = "WrFarportSprayCoralHead_%d" % sci
				cm.mesh = OrganicLoft.build_bevelled_rock_mesh(cr_sz, 0.12, mats["spray_coral"] as Material, 8340 + sci, 12, 8)
				cm.material_override = mats["spray_coral"] as Material
				cm.position = Vector3(scx, sc_ymin - 0.24, scz)
				cm.rotation.y = rng.next() * TAU
				root.add_child(cm)
				spraycoral_heads += 1

			# C. 5 Carved `+100 m` Megatsunami Run-Up Warning Stelae (`y = 0` base buried below min footprint Y!)
			for wi: int in range(5):
				var wx := -76.0 + float(wi) * 38.0
				var wz := 68.0
				for zs_i: int in range(70):
					var zc := 25.0 + float(zs_i) * 2.0
					if float(sampler.call("terrain_h", wx, zc)) >= 99.0:
						wz = zc
						break
				var wy := float(sampler.call("terrain_h", wx, wz))
				var wy_min := _min_footprint_terrain_y(sampler, wx, wz, 0.75)
				var st_m := MeshInstance3D.new()
				st_m.name = "WrTsunamiRunupStele_%d" % wi
				st_m.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.05, 3.10 + (wy - wy_min), 0.48), 0.06, mats["megabreccia"] as Material, 8380 + wi, 10, 8)
				st_m.material_override = mats["megabreccia"] as Material
				st_m.position = Vector3(wx, wy_min - 0.30, wz)
				st_m.set_meta("tsunami_warning_stele", true)
				st_m.set_meta("runup_elev_m", wy)
				root.add_child(st_m)
				var wpq := MeshInstance3D.new()
				wpq.name = "WrTsunamiStelePlaque_%d" % wi
				var wqm := QuadMesh.new()
				wqm.size = Vector2(0.68, 0.92)
				wpq.mesh = wqm
				wpq.material_override = KScript.qori_plaque_mat("ling ma tsunami " + str(wi))
				wpq.position = Vector3(wx, wy + 1.45, wz - 0.27)
				wpq.rotation.y = PI
				root.add_child(wpq)
				avoid_2d.append(Vector3(wx, wz, 4.0))
				warning_stelae += 1

		elif station_id == "front":
			for fbs2: Array in [
				["et_goat_fold#0", "WrFrontGoatDefenseFold", -14.0, 20.0, 0.4, 1.0],
				["et_terraces#0", "WrFrontEastTerraces", 64.0, -22.0, -1.5, 1.0],
				["et_kelp_kiln#0", "WrFrontBurnKiln", -26.0, -32.0, 1.1, 1.0],
				["et_wrack_cart#0", "WrFrontWrackCart", -6.0, -12.0, 0.8, 1.0],
			]:
				var finst2 := _seat_kit(root, eternian_kit, str(fbs2[0]), str(fbs2[1]), float(fbs2[2]), float(fbs2[3]), float(fbs2[4]), float(fbs2[5]), sampler, mats["megabreccia"] as Material, avoid_2d)
				if finst2 != null:
					buildings_placed += 1
			_add_mist_or_smoke_emitter(root, "WrFrontBurnSmoke", Vector3(-26.0, float(sampler.call("terrain_h", -26.0, -32.0)) + 4.0, -32.0), Color(0.68, 0.68, 0.70, 0.45), 22, 3.4, 2.0, 1.4, 4.0)
			trade_anchor = Vector2(-10.0, 4.0)

			for li: int in range(14):
				var lx := -34.0 + rng.next() * 64.0
				var lz := -96.0 + float(li) * 14.5 + (rng.next() - 0.5) * 6.0
				if _hits_avoid(lx, lz, avoid_2d, 0.85):
					continue
				var ly := float(sampler.call("terrain_h", lx, lz))
				if float(sampler.call("water_h", lx, lz)) > ly - 0.3:
					continue
				var nrm_l: Vector3 = sampler.call("terrain_normal", lx, lz, 2.0)
				var log_m := OrganicLoft.loft_organic_body([
					[Vector3(-4.2, 0.18, 0.0), 0.56, 0.48, 0.56, Color(0.14, 0.13, 0.13), Color(0.10, 0.10, 0.10)],
					[Vector3(0.0, 0.24, 0.2), 0.48, 0.42, 0.48, Color(0.18, 0.16, 0.15), Color(0.11, 0.11, 0.11)],
					[Vector3(4.4, 0.16, -0.1), 0.34, 0.28, 0.34, Color(0.16, 0.14, 0.14), Color(0.10, 0.10, 0.10)],
				], mats["charred_bark"] as Material, 10, 2)
				log_m.name = "WrDeadBeltCharredLog_%d" % li
				log_m.transform = WrSharedFlora.grounded_xform(lx, ly - 0.12, lz, nrm_l, rng.next() * TAU, 1.0, 0.85)
				root.add_child(log_m)
				hero_landforms += 1

		elif station_id == "strand":
			for fbs3: Array in [
				["et_kelp_kiln#0", "WrStrandKelpKiln", -26.0, 28.0, 3.0, 1.0],
				["et_kelp_rack#0", "WrStrandKelpRack", -8.0, 22.0, 0.1, 1.0],
				["et_wrack_heap#0", "WrStrandWrackHeap", 14.0, 16.0, 0.5, 1.0],
				["et_goat_fold#0", "WrStrandGoatFold", 38.0, 36.0, -2.7, 1.0],
			]:
				var finst3 := _seat_kit(root, eternian_kit, str(fbs3[0]), str(fbs3[1]), float(fbs3[2]), float(fbs3[3]), float(fbs3[4]), float(fbs3[5]), sampler, mats["megabreccia"] as Material, avoid_2d)
				if finst3 != null:
					buildings_placed += 1
			_add_mist_or_smoke_emitter(root, "WrStrandKilnSmoke", Vector3(-26.0, float(sampler.call("terrain_h", -26.0, 28.0)) + 4.1, 28.0), Color(0.78, 0.80, 0.82, 0.45), 20, 3.2, 2.1, 1.2, 3.6)
			trade_anchor = Vector2(4.0, 26.0)

			# 24 Emergent Terrestrial `spraycoral` Reef Heads seated firmly below min footprint Y on dry low-tide sand!
			for sci2: int in range(24):
				var sx2 := -52.0 + float(sci2 % 8) * 19.5 + (rng.next() - 0.5) * 6.0
				var sz2 := -44.0 + float(int(sci2 / 8)) * 11.0 + (rng.next() - 0.5) * 3.5
				var sy2 := float(sampler.call("terrain_h", sx2, sz2))
				if float(sampler.call("water_h", sx2, sz2)) > sy2 - 0.12:
					continue
				var csz := Vector3(1.6 + rng.next() * 1.5, 1.05 + rng.next() * 0.95, 1.5 + rng.next() * 1.4)
				var sy2_min := _min_footprint_terrain_y(sampler, sx2, sz2, maxf(csz.x, csz.z) * 0.50)
				var sc_mi := MeshInstance3D.new()
				sc_mi.name = "WrStrandSprayCoralReef_%d" % sci2
				sc_mi.mesh = OrganicLoft.build_bevelled_rock_mesh(csz, 0.12, mats["spray_coral"] as Material, 8420 + sci2, 14, 8)
				sc_mi.material_override = mats["spray_coral"] as Material
				sc_mi.position = Vector3(sx2, sy2_min - 0.24, sz2)
				sc_mi.rotation.y = rng.next() * TAU
				sc_mi.set_meta("emergent_spraycoral", true)
				root.add_child(sc_mi)
				spraycoral_heads += 1
				hero_landforms += 1

			# 6 Grounded Tapered Hex-Basalt Surf-Rock Stacks at the western headland (`(-96, -62)`)
			for bsi: int in range(6):
				var bx_s := -110.0 + float(bsi) * 6.5
				var bz_s := -68.0 + float(bsi % 3) * 8.5
				var by_s := float(sampler.call("terrain_h", bx_s, bz_s))
				var bst := _build_tapered_crag_spire("WrStrandSurfBasaltStack_%d" % bsi, sampler, bx_s, bz_s, 2.4 + float(bsi % 2) * 0.8, 5.8 + float(bsi % 3) * 2.2, 3.2, Vector2(0.4, -0.3), mats["hex_basalt"] as Material, 6)
				bst.position = Vector3(bx_s, by_s, bz_s)
				root.add_child(bst)

			# Rare Far-Inland Megatsunami-Castaway Ancient Ship Hulk (`172 m` inland at `(-74, 112)`, `+9.0 m` dry scour plain, state 4 rolled bilge hulk!)
			AncientShipHulks.place_tsunami_inland_castaway_hulk(
				root, sampler, -74.0, 112.0, 1.57, 29.0, 0.86, 4, Vector2(0.0, -1.0),
				mats["megabreccia"] as Material, {}, avoid_2d, "WrFarsideInlandTsunamiHulk_State4"
			)
			hero_landforms += 1

		else: # `cloud`
			# Seat Yith buildings FIRST so tors NEVER overlap `WrYithWalledTerraces`!
			for fbs4: Array in [
				["et_terraces#0", "WrYithWalledTerraces", -34.0, 18.0, 0.15, 1.0],
				["et_reed_house#0", "WrYithRidgeHouse", 8.0, 24.0, -0.35, 1.0],
				["et_goat_fold#0", "WrYithGoatFold", 36.0, 14.0, -1.2, 1.0],
				["et_kelp_rack#0", "WrYithSpongeDryingRack", -12.0, 32.0, 0.0, 1.0],
			]:
				var finst4 := _seat_kit(root, eternian_kit, str(fbs4[0]), str(fbs4[1]), float(fbs4[2]), float(fbs4[3]), float(fbs4[4]), float(fbs4[5]), sampler, mats["megabreccia"] as Material, avoid_2d, 18.0)
				if finst4 != null:
					buildings_placed += 1
			trade_anchor = Vector2(-4.0, 16.0)

			# 10 Grounded Fog-Sponge-Encrusted Granite Tors along Yith Ridge (`0` overlap with buildings, `0` floating!)
			for ti_c: int in range(10):
				var tx_c := -108.0 + float(ti_c) * 23.5
				var tz_c := 16.0 + 10.0 * sin(tx_c * 0.012) + (rng.next() - 0.5) * 18.0
				if _hits_avoid(tx_c, tz_c, avoid_2d, 1.0):
					tz_c -= 24.0
				var tsz := Vector3(5.0 + rng.next() * 3.0, 4.4 + rng.next() * 2.4, 4.6 + rng.next() * 2.8)
				var ty_min := _min_footprint_terrain_y(sampler, tx_c, tz_c, maxf(tsz.x, tsz.z) * 0.52)
				var tor := MeshInstance3D.new()
				tor.name = "WrYithSpongeTor_%d" % ti_c
				tor.mesh = OrganicLoft.build_bevelled_rock_mesh(tsz, 0.11, mats["moss_turf"] as Material, 8480 + ti_c, 14, 8)
				tor.material_override = mats["moss_turf"] as Material
				tor.position = Vector3(tx_c, ty_min - 0.85, tz_c)
				tor.rotation.y = rng.next() * TAU
				root.add_child(tor)
				avoid_2d.append(Vector3(tx_c, tz_c, 4.8))
				hero_landforms += 1

	# ==========================================================================
	# 3. THE CROOK (`shore`, `wash`, `head`)
	# ==========================================================================
	elif biome_id == "crook":
		var hk_kit: Dictionary = kits.get("hueru-kuran", {})
		var dv_kit: Dictionary = kits.get("dzagh-vardzi", {})
		var hs_kit: Dictionary = kits.get("hush-kin", {})

		if station_id == "shore":
			# A. Seated `hueru-kuran` Buildings STRICTLY Above `+65.0 m` (`z >= 44 m` -> `py ~ +78..+102 m`!)
			for cbs: Array in [
				["hk_nuraghe_complesso#0", "WrHueruNuraghe", 16.0, 68.0, 3.14],
				["hk_stepwell_sanctuary#0", "WrHueruDrawdownSanctuary", -28.0, 52.0, 2.95],
				["hk_nautical_totem_quay#0", "WrHueruTotemTerrace", -56.0, 58.0, 2.80],
				["hk_house_mid_harpooneer#0", "WrHueruHarpooneerHouse", 52.0, 62.0, -2.90],
				["hk_jade_sawmill#0", "WrHueruJadeSawmill", -8.0, 88.0, 3.10],
			]:
				var bx_h := float(cbs[2])
				var bz_h := float(cbs[3])
				while float(sampler.call("terrain_h", bx_h, bz_h)) < 66.5 and bz_h < 180.0:
					bz_h += 6.0
				var by_h := float(sampler.call("terrain_h", bx_h, bz_h))
				var hk_inst := _seat_kit(root, hk_kit, str(cbs[0]), str(cbs[1]), bx_h, bz_h, float(cbs[4]), 1.0, sampler, mats["hex_basalt"] as Material, avoid_2d)
				if hk_inst != null:
					buildings_placed += 1
					min_building_y = minf(min_building_y, by_h)
			trade_anchor = Vector2(2.0, 56.0)

			# B. Interactive `HueruKuranDrawdownFloatRod` Nephrite Tsunami-Warning Gauge at `(0.0, 44.0)` (`>= +65 m`, centered in open overlook!)
			var gx_g := 0.0
			var gz_g := 44.0
			var gy_g := float(sampler.call("terrain_h", gx_g, gz_g))
			var well_collar := MeshInstance3D.new()
			well_collar.name = "HueruKuranDrawdownWellCollar"
			well_collar.mesh = _build_rim_collar_mesh(0.95, 1.65, 1.05, 1.4, 18, mats["hex_basalt"] as Material, 0.02)
			well_collar.position = Vector3(gx_g, gy_g, gz_g)
			root.add_child(well_collar)

			var rod := MeshInstance3D.new()
			rod.name = "HueruKuranDrawdownFloatRod"
			rod.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.42, 3.60, 0.42), 0.04, mats["nephrite_jade"] as Material, 8512, 10, 6)
			rod.material_override = mats["nephrite_jade"] as Material
			var rest_y := gy_g - 0.45
			rod.position = Vector3(gx_g, rest_y, gz_g)
			rod.set_meta("rest_y", rest_y)
			root.add_child(rod)
			drawdown_float_rod = rod
			avoid_2d.append(Vector3(gx_g, gz_g, 4.0))

			# C. 2 Hexagonal Columnar-Basalt Sea-Stacks (extending down to `-16 m` submarine pedestals for `-12 m` drawdown!) + 14 Sponges
			for ssi: int in range(2):
				var ssx := -42.0 if ssi == 0 else 28.0
				var ssz := -84.0 if ssi == 0 else -88.0
				var ssy := float(sampler.call("terrain_h", ssx, ssz))
				var stack_m := _build_tapered_crag_spire("WrCrookHexBasaltSeaStack_%d" % ssi, sampler, ssx, ssz, 7.2, 21.0, 16.0, Vector2(0.8, -0.6), mats["hex_basalt"] as Material, 6)
				stack_m.position = Vector3(ssx, maxf(ssy, 0.0), ssz)
				root.add_child(stack_m)
				avoid_2d.append(Vector3(ssx, ssz, 9.0))
				hero_landforms += 1

			# Submarine wave-planed hex-basalt reef bench at `y = -3.8 m` along `z in [-118, -76]` that emerges dramatically when sea drops `-12 m`!
			for rbi: int in range(5):
				var rbx := -72.0 + float(rbi) * 34.0
				var rbz := -94.0 - float(rbi % 2) * 14.0
				var reef_b := MeshInstance3D.new()
				reef_b.name = "WrSubtidalDrawdownBasaltBench_%d" % rbi
				reef_b.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(28.0, 9.5, 22.0), 0.08, mats["hex_basalt"] as Material, 8520 + rbi, 12, 8)
				reef_b.material_override = mats["hex_basalt"] as Material
				reef_b.position = Vector3(rbx, -12.8, rbz) # Top sits at `y = -3.3 m` (underwater at `0 m`, high and dry at `-12 m` drawdown!)
				root.add_child(reef_b)

			for spi: int in range(14):
				var spx := -82.0 + float(spi) * 13.0 + (rng.next() - 0.5) * 4.0
				var spz := -56.0 + float(spi % 4) * 16.0
				var spy := float(sampler.call("terrain_h", spx, spz))
				if spy < 1.2 or spy >= 64.0 or float(sampler.call("water_h", spx, spz)) > spy - 0.3:
					continue
				var sp_cl := OrganicLoft.loft_organic_body([
					[Vector3(0.0, -0.65, 0.0), 1.08, 0.45, 1.02, Color(0.30, 0.36, 0.44), Color(0.24, 0.28, 0.34)],
					[Vector3(0.0, 1.15, 0.0), 0.78, 0.65, 0.74, Color(0.58, 0.44, 0.26), Color(0.34, 0.40, 0.46)],
					[Vector3(0.0, 2.15, 0.0), 0.56, 0.35, 0.54, Color(0.70, 0.52, 0.28), Color(0.42, 0.44, 0.46)],
				], mats["travertine"] as Material, 10, 2)
				sp_cl.name = "WrLithistidSpongeCluster_%d" % spi
				sp_cl.position = Vector3(spx, spy, spz)
				sp_cl.set_meta("below_trimline_sponge", true)
				root.add_child(sp_cl)
				if spi % 3 == 0:
					_add_mist_or_smoke_emitter(root, "WrSpongeMistPuff_%d" % spi, Vector3(spx, spy + 2.2, spz), Color(0.86, 0.90, 0.94, 0.38), 12, 2.4, 1.1, 0.45, 2.1)
				hero_landforms += 1

			# Rare Far-Inland Megatsunami-Castaway Ancient Ship Skeleton (`(-112, 42)`, flat inland headland bench above rampart, state 3!)
			AncientShipHulks.place_tsunami_inland_castaway_hulk(
				root, sampler, -112.0, 42.0, 1.57, 27.0, -0.14, 3, Vector2(0.0, -1.0),
				mats["hex_basalt"] as Material, {}, avoid_2d, "WrCrookInlandTsunamiHulk_State3"
			)
			hero_landforms += 1

		elif station_id == "wash":
			for dv_s: Array in [
				["dv-tower-vovnashki#0", "WrVardziVovnashkiTower", -24.0, 42.0, 3.14],
				["dv-aul-house-koshki#0", "WrVardziKoshkiHouse", 12.0, 48.0, 3.00],
				["dv-sanctuary-gumbat#0", "WrVardziGumbatSanctuary", 48.0, 54.0, -2.95],
				["dv-tavern-qvevri#0", "WrVardziQvevriTavern", -56.0, 38.0, 2.85],
				["dv-bridge-duel#0", "WrVardziDuelBridge", -14.0, 5.0 * sin(-14.0 * 0.015), 1.57],
			]:
				var dv_inst := _seat_kit(root, dv_kit, str(dv_s[0]), str(dv_s[1]), float(dv_s[2]), float(dv_s[3]), float(dv_s[4]), 1.0, sampler, mats["megabreccia"] as Material, avoid_2d)
				if dv_inst != null:
					buildings_placed += 1
			trade_anchor = Vector2(-6.0, 38.0)

			var collar_cache_m := _build_rim_collar_mesh(2.6, 3.55, 0.72, 3.6, 22, mats["travertine"] as Material, 0.07)
			var disc_cache_m := _build_disc_mesh(2.95, 22, water_pool_mat)
			var prev_pool_y := 1e9
			for pi_w: int in range(16):
				var u_p := float(pi_w) / 15.0
				var px_p := lerpf(-88.0, 18.0, u_p)
				var gz_p := lerpf(-58.0, -16.5, u_p)
				var pz_p := gz_p + 5.0 * sin(px_p * 0.015)
				var gy_p := float(sampler.call("terrain_h", px_p, pz_p))
				var py_p := gy_p + 0.52
				if py_p >= prev_pool_y - 0.32:
					py_p = prev_pool_y - 0.42
				prev_pool_y = py_p
				rimstone_pool_ys.append(py_p)

				var rim_mi := MeshInstance3D.new()
				rim_mi.name = "WrRimstoneTravertineDam_%d" % pi_w
				rim_mi.mesh = collar_cache_m
				rim_mi.material_override = mats["travertine"] as Material
				var sc_p := 0.85 + 0.35 * sin(float(pi_w) * 1.3 + 0.8)
				rim_mi.scale = Vector3(sc_p, 1.0, sc_p * 0.88)
				rim_mi.position = Vector3(px_p, py_p - 0.42, pz_p)
				rim_mi.rotation.y = float(pi_w) * 0.45
				root.add_child(rim_mi)

				var wat_mi := MeshInstance3D.new()
				wat_mi.name = "WrRimstonePoolWater_%d" % pi_w
				wat_mi.mesh = disc_cache_m
				wat_mi.material_override = water_pool_mat
				wat_mi.scale = Vector3(sc_p, 1.0, sc_p * 0.88)
				wat_mi.position = Vector3(px_p, py_p, pz_p)
				wat_mi.set_meta("rimstone_pool_idx", pi_w)
				wat_mi.set_meta("pool_water_y", py_p)
				root.add_child(wat_mi)
				avoid_2d.append(Vector3(px_p, pz_p, 4.6 * sc_p))
				hero_landforms += 1

			var p0_x := -88.0
			var p0_z := -58.0 + 5.0 * sin(p0_x * 0.015)
			var top_sk_z := p0_z - 18.0
			var top_sk_y := float(sampler.call("terrain_h", p0_x, top_sk_z))
			_add_waterfall_curtain(
				root, "WrSkarnFeederWaterfall",
				Vector3(p0_x, top_sk_y - 0.3, top_sk_z), Vector2(0.0, 1.0),
				4.2, maxf(6.0, top_sk_y - rimstone_pool_ys[0]), 6.5, Vector3(0.36, 0.62, 0.58)
			)
			waterfalls_built += 1

			for ji: int in range(8):
				var jx := -76.0 + float(ji) * 16.5
				var jz := -22.0 - float(ji % 3) * 14.0 + 5.0 * sin(jx * 0.015)
				if _hits_avoid(jx, jz, avoid_2d, 0.85):
					continue
				var jy_min := _min_footprint_terrain_y(sampler, jx, jz, 1.8)
				var jb := MeshInstance3D.new()
				jb.name = "WrNephriteSkarnBoulder_%d" % ji
				jb.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(3.4, 2.8, 2.8), 0.11, mats["nephrite_jade"] as Material, 8540 + ji, 12, 8)
				jb.material_override = mats["nephrite_jade"] as Material
				jb.position = Vector3(jx, jy_min - 0.55, jz)
				jb.rotation.y = float(ji) * 0.9
				root.add_child(jb)

		else: # `head`
			for hs_s: Array in [
				["hs_palm_gate#0", "WrGreatHushPalmGate", 98.0, 0.0, 1.57],
				["hs_hush_pylon_shrine#0", "WrHushPylonShrine", 118.0, -24.0, -1.57],
				["hs_bianzhong_belfry#0", "WrHushSilentBelfry", 136.0, 22.0, -1.75],
				["hs_heliograph_beacon#0", "WrHushHeliographBeacon", 156.0, -8.0, -1.57],
			]:
				var hs_inst := _seat_kit(root, hs_kit, str(hs_s[0]), str(hs_s[1]), float(hs_s[2]), float(hs_s[3]), float(hs_s[4]), 1.0, sampler, mats["kanopi_concrete"] as Material, avoid_2d)
				if hs_inst != null:
					buildings_placed += 1
			trade_anchor = Vector2(106.0, 14.0)

			# 48 Slope-Conforming Circular `hearthring` Thermogenic Snow-Melt Wells (`grounded_xform` aligned to local normal!)
			var snow_collar_m := _build_rim_collar_mesh(1.15, 1.92, 0.32, 0.65, 20, mats["snow_collar"] as Material, 0.06)
			var peat_disc_m := _build_disc_mesh(1.22, 18, mats["charred_bark"] as Material)
			var hr_stages: Array = flora_protos.get("hearthring", [])
			for hi_w: int in range(48):
				var hx_w := -36.0 + float(hi_w % 8) * 18.0 + (rng.next() - 0.5) * 5.5
				var hz_w := -44.0 + float(int(hi_w / 8)) * 16.5 + (rng.next() - 0.5) * 5.5
				var hy_w := float(sampler.call("terrain_h", hx_w, hz_w))
				if float(sampler.call("water_h", hx_w, hz_w)) > hy_w - 0.25:
					continue
				var nrm_hw: Vector3 = sampler.call("terrain_normal", hx_w, hz_w, 2.0)
				var sc_hw := 0.92 + rng.next() * 0.42
				var sw_c := MeshInstance3D.new()
				sw_c.name = "WrHearthRingSnowWell_%d" % hi_w
				sw_c.mesh = snow_collar_m
				sw_c.material_override = mats["snow_collar"] as Material
				sw_c.transform = WrSharedFlora.grounded_xform(hx_w, hy_w - 0.02, hz_w, nrm_hw, 0.0, sc_hw, 0.94)
				root.add_child(sw_c)

				var pd_c := MeshInstance3D.new()
				pd_c.name = "WrHearthRingWarmPeat_%d" % hi_w
				pd_c.mesh = peat_disc_m
				pd_c.material_override = mats["charred_bark"] as Material
				pd_c.transform = WrSharedFlora.grounded_xform(hx_w, hy_w + 0.08, hz_w, nrm_hw, 0.0, sc_hw, 0.94)
				pd_c.set_meta("hearthring_melt_well", true)
				root.add_child(pd_c)

				if hr_stages.size() > 3:
					var hr_mi := MeshInstance3D.new()
					hr_mi.name = "WrHearthRingRosette_%d" % hi_w
					hr_mi.mesh = hr_stages[3] as Mesh
					hr_mi.transform = WrSharedFlora.grounded_xform(hx_w, hy_w + 0.10, hz_w, nrm_hw, rng.next() * TAU, sc_hw * 0.85, 0.94)
					root.add_child(hr_mi)
				if hi_w % 8 == 0:
					_add_mist_or_smoke_emitter(root, "WrHearthRingVapor_%d" % hi_w, Vector3(hx_w, hy_w + 0.22, hz_w), Color(0.90, 0.94, 0.96, 0.34), 10, 2.2, 0.75, 0.45, 1.8)
				hearthring_wells += 1
				hero_landforms += 1

	# ==========================================================================
	# 4. VEILED MOUNTAINS (`hall`, `gorge`, `kanopi`, `veilpass`, `southvale`)
	# ==========================================================================
	elif biome_id == "veiledmountains":
		var tk_kit: Dictionary = kits.get("timpar-kuran", {})
		var spruce_stages: Array = flora_protos.get("sitkaspruce", [])
		var cedar_stages: Array = flora_protos.get("benihi_veilcedar", [])
		var fern_stages: Array = flora_protos.get("swordfern", [])
		var vc_stages: Array = flora_protos.get("veilcomb", [])
		var veilcomb_bracket_mesh: Mesh = (vc_stages[3] as Mesh) if vc_stages.size() > 3 else null

		if station_id == "hall":
			for tbs: Array in [
				["tk_chieftain_totem_hall#0", "WrTimparChieftainHall", 86.0, -48.0, -2.4],
				["tk_timpar_cise_rich#0", "WrTimparElderCise", 62.0, -62.0, -2.1],
				["tk_salmon_weir_smokehouse#0", "WrTimparSalmonSmokehouse", 42.0, 18.0, 3.10],
				["tk_iomante_bear_court#0", "WrTimparIomanteCourt", 108.0, -32.0, -2.6],
			]:
				var t_inst := _seat_kit(root, tk_kit, str(tbs[0]), str(tbs[1]), float(tbs[2]), float(tbs[3]), float(tbs[4]), 1.0, sampler, mats["megabreccia"] as Material, avoid_2d)
				if t_inst != null:
					buildings_placed += 1
			trade_anchor = Vector2(72.0, -38.0)

			# 10 Colossal Moss-Velvet Fallen Nurse-Log Colonnades with tall multi-stage textured spruce/cedar stilt-trees, ferns & nocturnal `veilcomb`!
			var nl_table: Array = [
				[-38.0, 22.0, 0.22, 24.0],
				[-12.0, -16.0, -0.32, 25.0],
				[18.0, 26.0, 0.16, 23.0],
				[48.0, -14.0, -0.22, 24.0],
				[-64.0, -22.0, 0.40, 22.0],
				[-28.0, 48.0, -0.18, 26.0],
				[6.0, -44.0, 0.28, 25.0],
				[34.0, 52.0, -0.26, 23.0],
				[-54.0, 6.0, -0.12, 24.0],
				[22.0, 4.0, 0.34, 22.0],
			]
			for nli: int in range(nl_table.size()):
				var nl_specs: Array = nl_table[nli]
				var nx_l := float(nl_specs[0])
				var nz_l := float(nl_specs[1])
				var nyaw := float(nl_specs[2])
				var nlen := float(nl_specs[3])
				var ny_l := float(sampler.call("terrain_h", nx_l, nz_l))
				if float(sampler.call("water_h", nx_l, nz_l)) > ny_l - 0.35:
					nz_l += 11.0
					ny_l = float(sampler.call("terrain_h", nx_l, nz_l))
				var nrm_nl: Vector3 = sampler.call("terrain_normal", nx_l, nz_l, 3.0)
				var nlog := OrganicLoft.loft_organic_body([
					[Vector3(-nlen * 0.5, 0.52, 0.0), 0.92, 0.84, 0.92, Color(0.26, 0.48, 0.20), Color(0.28, 0.20, 0.14)],
					[Vector3(-nlen * 0.16, 0.60, 0.28), 0.82, 0.76, 0.82, Color(0.28, 0.52, 0.22), Color(0.30, 0.22, 0.15)],
					[Vector3(nlen * 0.18, 0.56, -0.22), 0.72, 0.68, 0.72, Color(0.28, 0.52, 0.22), Color(0.30, 0.22, 0.15)],
					[Vector3(nlen * 0.5, 0.42, 0.0), 0.56, 0.52, 0.56, Color(0.22, 0.42, 0.18), Color(0.26, 0.18, 0.13)],
				], mats["moss_turf"] as Material, 14, 3)
				nlog.name = "WrNurseLogColonnade_%d" % nli
				nlog.transform = WrSharedFlora.grounded_xform(nx_l, ny_l - 0.18, nz_l, nrm_nl, nyaw, 1.0, 0.78)
				nlog.set_meta("nurse_log_colonnade", true)
				root.add_child(nlog)

				# 5 Multi-Age Colonnade Stilt-Trees (`sapling`, `juvenile`, AND towering `16-26 m` `mature` spruce & cedar!) straddling the nurse log!
				for spi_n: int in range(5):
					var lx_loc := lerpf(-nlen * 0.38, nlen * 0.38, float(spi_n) / 4.0)
					var stg_pick: int = int([1, 2, 3, 2, 1][(spi_n + nli) % 5])
					var use_cedar := ((spi_n + nli) % 2 == 1)
					var stg_arr: Array = cedar_stages if (use_cedar and cedar_stages.size() > stg_pick) else spruce_stages
					var sap := Node3D.new()
					sap.name = "WrColonnadeStiltTree_%d" % spi_n
					sap.position = Vector3(lx_loc, 1.02, 0.0)
					sap.rotation.y = float(spi_n * 17 + nli * 7) * 0.63
					nlog.add_child(sap)
					var r_root_t := 0.10 + 0.07 * float(stg_pick)
					for sr_i: int in [-1, 1]:
						for dx_r: float in [-0.28, 0.28]:
							OrganicLoft.build_continuous_limb(
								sap,
								[
									Vector3(dx_r * 0.4, 0.42, 0.0),
									Vector3(dx_r, -0.22, float(sr_i) * 0.88),
									Vector3(dx_r * 1.4, -1.35, float(sr_i) * 1.24),
								],
								[r_root_t, r_root_t * 0.78, r_root_t * 0.55],
								[Color(0.54, 0.38, 0.28), Color(0.46, 0.34, 0.24), Color(0.36, 0.28, 0.20)],
								mats["cedar_bark"] as Material, 6, 2
							)
					if stg_arr.size() > stg_pick:
						var sap_mi := MeshInstance3D.new()
						sap_mi.mesh = stg_arr[stg_pick] as Mesh
						sap_mi.scale = Vector3.ONE * (0.68 + 0.10 * float((spi_n + nli) % 3))
						sap.add_child(sap_mi)

				# Epiphytic `swordfern` tufts & pleated celadon-violet `veilcomb` brackets clinging along the nurse-log flanks!
				if fern_stages.size() > 2:
					for fni: int in range(4):
						var fx_loc := lerpf(-nlen * 0.34, nlen * 0.34, float(fni) / 3.0) + 0.6
						var fmi := MeshInstance3D.new()
						fmi.name = "WrNurseLogFern_%d" % fni
						fmi.mesh = fern_stages[2] as Mesh
						fmi.position = Vector3(fx_loc, 0.96, (0.35 if fni % 2 == 0 else -0.35))
						fmi.rotation.y = float(fni) * 1.4
						fmi.scale = Vector3.ONE * 0.95
						nlog.add_child(fmi)

				if veilcomb_bracket_mesh != null:
					for vbi: int in range(3):
						var vx_loc := lerpf(-nlen * 0.28, nlen * 0.28, float(vbi) / 2.0)
						var side_v := 1.0 if (vbi % 2 == 0) else -1.0
						var vmi := MeshInstance3D.new()
						vmi.name = "WrNurseLogVeilcomb_%d" % vbi
						vmi.mesh = veilcomb_bracket_mesh
						vmi.position = Vector3(vx_loc, 0.68, side_v * 0.78)
						vmi.rotation.y = 0.0 if side_v > 0.0 else PI
						vmi.scale = Vector3.ONE * 1.35
						nlog.add_child(vmi)
						if nli < 4 and vbi == 1:
							hero_veilcomb_positions.append(nlog.transform * Vector3(vx_loc, 1.15, side_v * 1.05))

				avoid_2d.append(Vector3(nx_l, nz_l, 4.2))
				nurse_logs += 1
				hero_landforms += 1

		elif station_id == "gorge":
			for tbs2: Array in [
				["tk_chasi_noow_fort#0", "WrTimparChasiNoowFort", 80.0, -68.0, -2.4],
				["tk_trophy_stockade_gate#0", "WrTimparStockadeGate", 58.0, -54.0, -2.2],
				["tk_plank_cise_mid#0", "WrTimparGorgeCise", 98.0, -52.0, -2.6],
			]:
				var t_inst2 := _seat_kit(root, tk_kit, str(tbs2[0]), str(tbs2[1]), float(tbs2[2]), float(tbs2[3]), float(tbs2[4]), 1.0, sampler, mats["megabreccia"] as Material, avoid_2d)
				if t_inst2 != null:
					buildings_placed += 1
			trade_anchor = Vector2(68.0, -44.0)

			var y_up := float(sampler.call("terrain_h", -45.0, 0.0))
			var y_mid := float(sampler.call("terrain_h", -26.0, 0.0))
			var y_pool := maxf(float(sampler.call("water_h", 18.0, 0.0)), float(sampler.call("terrain_h", 18.0, 0.0)))
			_add_waterfall_curtain(root, "WrSolCleftUpperFall", Vector3(-42.0, y_up + 0.35, 0.0), Vector2(1.0, 0.0), 10.5, maxf(10.0, y_up - y_mid + 0.8), 5.5, Vector3(0.34, 0.62, 0.56))
			_add_waterfall_curtain(root, "WrSolCleftMainFall", Vector3(-12.0, y_mid + 0.35, 0.0), Vector2(1.0, 0.0), 12.5, maxf(11.0, y_mid - y_pool + 0.8), 6.8, Vector3(0.32, 0.64, 0.58))
			_add_mist_or_smoke_emitter(root, "WrSolCleftPlungeMist", Vector3(-5.0, y_pool + 1.5, 0.0), Color(0.86, 0.94, 0.92, 0.50), 28, 2.8, 2.5, 4.5, 5.8)
			waterfalls_built += 2

			# 2 Giant Wedged `KSPAN` Chasm Nurse-Logs high across the mossy slot walls (`z = -44..+44`) + Split-Cedar Bridge!
			for csi: int in range(2):
				var cx_s := -24.0 if csi == 0 else -4.0
				var yn_wall := float(sampler.call("terrain_h", cx_s, -38.0))
				var ys_wall := float(sampler.call("terrain_h", cx_s, 38.0))
				var span_y := minf(yn_wall, ys_wall) - 1.2
				var clog := OrganicLoft.loft_organic_body([
					[Vector3(0.0, -0.3, -44.0), 1.05, 1.00, 1.05, Color(0.22, 0.42, 0.18), Color(0.28, 0.20, 0.14)],
					[Vector3(0.4, 0.25, -14.0), 0.88, 0.84, 0.88, Color(0.24, 0.46, 0.20), Color(0.30, 0.22, 0.15)],
					[Vector3(-0.3, 0.20, 14.0), 0.84, 0.80, 0.84, Color(0.24, 0.46, 0.20), Color(0.30, 0.22, 0.15)],
					[Vector3(0.0, -0.3, 44.0), 0.74, 0.72, 0.74, Color(0.22, 0.42, 0.18), Color(0.28, 0.20, 0.14)],
				], mats["moss_turf"] as Material, 12, 3)
				clog.name = "WrChasmWedgedNurseLog_%d" % csi
				clog.position = Vector3(cx_s, span_y, 0.0)
				clog.set_meta("chasm_span", true)
				root.add_child(clog)
				chasm_spans += 1
				nurse_logs += 1
				hero_landforms += 1

			var bx_br := -54.0
			var by_br := minf(float(sampler.call("terrain_h", bx_br, -34.0)), float(sampler.call("terrain_h", bx_br, 34.0))) - 0.8
			var deck := MeshInstance3D.new()
			deck.name = "WrSplitCedarChasmBridge"
			deck.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(2.8, 0.52, 74.0), 0.05, mats["cedar_bark"] as Material, 8640, 10, 6)
			deck.material_override = mats["cedar_bark"] as Material
			deck.position = Vector3(bx_br, by_br, 0.0)
			deck.set_meta("chasm_span", true)
			root.add_child(deck)
			chasm_spans += 1

		elif station_id == "kanopi":
			for tbs3: Array in [
				["tk_kanopi_shrine#0", "WrKanopiNeutralShrine", 82.0, -46.0, -2.35],
				["tk_cousin_truce_lodge#0", "WrKanopiCousinTruceLodge", 98.0, -32.0, -2.55],
				["tk_plank_cise_mid#0", "WrKanopiPilgrimHostel", 68.0, -58.0, -2.10],
			]:
				var t_inst3 := _seat_kit(root, tk_kit, str(tbs3[0]), str(tbs3[1]), float(tbs3[2]), float(tbs3[3]), float(tbs3[4]), 1.0, sampler, mats["megabreccia"] as Material, avoid_2d)
				if t_inst3 != null:
					buildings_placed += 1
			trade_anchor = Vector2(74.0, -36.0)

			# COLOSSAL `95 m`-DIAMETER (`R = 47.5 m`) TILTED ANCIENT WEEPING OCULUS OF `KANOPI`!
			var tarn_y := 2648.62
			var R_oc := 47.5
			var tube_r := 4.8
			var tilt_rad := deg_to_rad(24.0)
			var oculus_grp := Node3D.new()
			oculus_grp.name = "WrKanopiWeepingOculus"
			var inner_r := R_oc - tube_r
			var lip_y_target := tarn_y + 65.0
			var center_y := lip_y_target + inner_r * cos(tilt_rad)
			var center_x := -54.0
			oculus_grp.position = Vector3(center_x, center_y, 0.0)
			oculus_grp.rotation.z = -tilt_rad
			oculus_grp.set_meta("ancient_oculus", true)
			oculus_grp.set_meta("diameter_m", R_oc * 2.0)
			root.add_child(oculus_grp)

			var st_oc := SurfaceTool.new()
			st_oc.begin(Mesh.PRIMITIVE_TRIANGLES)
			var ring_segs := 40
			var tube_segs := 14
			var r_torus := R_oc - tube_r * 0.5
			for ir: int in range(ring_segs):
				var a0 := float(ir) * TAU / float(ring_segs)
				var a1 := float(ir + 1) * TAU / float(ring_segs)
				for it: int in range(tube_segs):
					var b0 := float(it) * TAU / float(tube_segs)
					var b1 := float(it + 1) * TAU / float(tube_segs)
					var p00 := Vector3(sin(b0) * tube_r * 1.35, (r_torus + cos(b0) * tube_r) * sin(a0), (r_torus + cos(b0) * tube_r) * cos(a0))
					var p10 := Vector3(sin(b0) * tube_r * 1.35, (r_torus + cos(b0) * tube_r) * sin(a1), (r_torus + cos(b0) * tube_r) * cos(a1))
					var p01 := Vector3(sin(b1) * tube_r * 1.35, (r_torus + cos(b1) * tube_r) * sin(a0), (r_torus + cos(b1) * tube_r) * cos(a0))
					var p11 := Vector3(sin(b1) * tube_r * 1.35, (r_torus + cos(b1) * tube_r) * sin(a1), (r_torus + cos(b1) * tube_r) * cos(a1))
					var c0 := Vector3(0.0, r_torus * sin(a0), r_torus * cos(a0))
					var c1 := Vector3(0.0, r_torus * sin(a1), r_torus * cos(a1))
					var n00 := (p00 - c0).normalized()
					var n10 := (p10 - c1).normalized()
					var n01 := (p01 - c0).normalized()
					var n11 := (p11 - c1).normalized()
					for tri_o: Array in [
						[p00, p01, p10, n00, n01, n10],
						[p10, p01, p11, n10, n01, n11],
					]:
						for k_o: int in range(3):
							var vp_o: Vector3 = tri_o[k_o]
							st_oc.set_normal(tri_o[3 + k_o] as Vector3)
							st_oc.set_uv(Vector2(vp_o.z * 0.08, vp_o.y * 0.08))
							st_oc.add_vertex(vp_o)
			var ring_mi := MeshInstance3D.new()
			ring_mi.name = "WrKanopiOculusConcreteRing"
			ring_mi.mesh = st_oc.commit()
			ring_mi.material_override = mats["kanopi_concrete"] as Material
			oculus_grp.add_child(ring_mi)

			var throat_mi := MeshInstance3D.new()
			throat_mi.name = "WrKanopiOculusDarkThroat"
			throat_mi.mesh = _build_disc_mesh(inner_r * 0.99, 36, mats["hex_basalt"] as Material)
			throat_mi.material_override = mats["hex_basalt"] as Material
			throat_mi.rotation.z = -PI * 0.5
			throat_mi.position = Vector3(-4.2, 0.0, 0.0)
			oculus_grp.add_child(throat_mi)

			# Central weathered bronze turbine hub + 16 radial verdigris-bronze stator vanes radiating cleanly out to the concrete ring!
			var hub_mi := MeshInstance3D.new()
			hub_mi.name = "WrKanopiCentralTurbineHub"
			hub_mi.mesh = _build_rim_collar_mesh(3.2, 8.8, 3.6, 4.2, 24, mats["verdigris_bronze"] as Material, 0.03)
			hub_mi.material_override = mats["verdigris_bronze"] as Material
			hub_mi.rotation.z = -PI * 0.5
			hub_mi.position = Vector3(-1.8, 0.0, 0.0)
			oculus_grp.add_child(hub_mi)

			for vi_r: int in range(16):
				var va := float(vi_r) * TAU / 16.0
				var p_in := Vector3(-1.6, sin(va) * 7.8, cos(va) * 7.8)
				var p_out := Vector3(-0.8, sin(va) * (inner_r + 1.2), cos(va) * (inner_r + 1.2))
				OrganicLoft.build_continuous_limb(
					oculus_grp,
					[p_in, p_in.lerp(p_out, 0.5) + Vector3(0.6, 0.0, 0.0), p_out],
					[1.15, 0.95, 1.35],
					[Color(0.28, 0.58, 0.48), Color(0.34, 0.64, 0.54), Color(0.26, 0.54, 0.44)],
					mats["verdigris_bronze"] as Material, 8, 2
				)

			# 2 Lateral Recessed Headwall Buttress Cheeks seated from `-8 m` below tarn into the outer flanks of the Oculus (`0` occlusion of ring or waterfall!)
			for sgn_b: float in [-1.0, 1.0]:
				var pylon := MeshInstance3D.new()
				pylon.name = "WrKanopiHeadwallButtress_%s" % ("N" if sgn_b < 0.0 else "S")
				pylon.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(24.0, 74.0, 11.5), 0.10, mats["kanopi_concrete"] as Material, 8690 + int(sgn_b + 2.0), 12, 8)
				pylon.material_override = mats["kanopi_concrete"] as Material
				pylon.position = Vector3(center_x - 14.0, tarn_y - 6.0, sgn_b * 34.0)
				root.add_child(pylon)

			# The `65 m` Roaring Weeping Oculus Waterfall pouring directly from the front lower inner lip into the `+2,648.6 m` tarn!
			var lip_world := oculus_grp.transform * Vector3(3.4, -inner_r + 1.4, 0.0)
			_add_waterfall_curtain(
				root, "WrKanopiOculusWaterfall",
				lip_world, Vector2(1.0, 0.0),
				22.5, maxf(63.0, lip_world.y - tarn_y + 1.2), 24.0, Vector3(0.46, 0.68, 0.66)
			)
			_add_mist_or_smoke_emitter(
				root, "WrKanopiOculusPlungeMist",
				Vector3(lip_world.x + 23.0, tarn_y + 2.4, 0.0),
				Color(0.88, 0.95, 0.94, 0.56), 38, 3.6, 3.4, 9.0, 9.5
			)
			waterfalls_built += 1
			oculus_built = 1
			oculus_diameter_m = R_oc * 2.0
			hero_landforms += 1
			avoid_2d.append(Vector3(center_x, 0.0, 52.0))

			# 7 Half-Submerged Fallen Verdigris-Bronze Stator-Rib Arcs emerging from the `+2,648.6 m` tarn!
			for sri: int in range(7):
				var rx_s := 2.0 + float(sri) * 7.2
				var rz_s := (-18.0 + float(sri % 3) * 18.0) + (rng.next() - 0.5) * 6.0
				var rib_arc := OrganicLoft.loft_organic_body([
					[Vector3(-3.8, -2.6, 0.0), 0.55, 0.45, 0.65, Color(0.24, 0.52, 0.44), Color(0.18, 0.38, 0.32)],
					[Vector3(-1.4, 2.2, 0.0), 0.50, 0.42, 0.60, Color(0.28, 0.58, 0.48), Color(0.20, 0.42, 0.36)],
					[Vector3(1.8, 3.3, 0.0), 0.44, 0.38, 0.55, Color(0.32, 0.62, 0.52), Color(0.22, 0.44, 0.38)],
					[Vector3(4.2, -1.8, 0.0), 0.40, 0.34, 0.50, Color(0.24, 0.52, 0.44), Color(0.18, 0.38, 0.32)],
				], mats["verdigris_bronze"] as Material, 10, 3)
				rib_arc.name = "WrTarnSubmergedStatorRib_%d" % sri
				rib_arc.position = Vector3(rx_s, tarn_y, rz_s)
				rib_arc.rotation.y = float(sri) * 0.85
				root.add_child(rib_arc)
				hero_landforms += 1

		elif station_id == "veilpass":
			for tbs4: Array in [
				["tk_rockfall_trap_crib#0", "WrTimparAmbushCrib", -18.0, -30.0, 0.15],
				["tk_signal_pyre_tower#0", "WrTimparPassSignalTower", 44.0, 34.0, 3.00],
				["tk_bark_cise_poor#0", "WrTimparPassWatchHut", -52.0, 26.0, -1.4],
			]:
				var t_inst4 := _seat_kit(root, tk_kit, str(tbs4[0]), str(tbs4[1]), float(tbs4[2]), float(tbs4[3]), float(tbs4[4]), 1.0, sampler, mats["megabreccia"] as Material, avoid_2d)
				if t_inst4 != null:
					buildings_placed += 1
			trade_anchor = Vector2(-36.0, 20.0)

			# 4 Towering `54-66 m` Slope-Anchored Tapered `megabreccia` Crag Spires (`_min_footprint_terrain_y` + flaring bedrock pedestal, `0` floating!)
			for spi_v: int in range(4):
				var sp_coords: Array = [
					[-54.0, -48.0, 54.0],
					[14.0, 52.0, 60.0],
					[62.0, -46.0, 64.0],
					[108.0, 48.0, 56.0],
				][spi_v]
				var vx := float(sp_coords[0])
				var vz := float(sp_coords[1])
				var vh := float(sp_coords[2])
				var vy := float(sampler.call("terrain_h", vx, vz))
				var spire := _build_tapered_crag_spire("WrVeilPassCragSpire_%d" % spi_v, sampler, vx, vz, 12.5, vh, 14.0, Vector2(2.2, -1.5 if vz > 0.0 else 1.5), mats["megabreccia"] as Material, 12)
				spire.position = Vector3(vx, vy, vz)
				spire.rotation.y = float(spi_v) * 1.1
				root.add_child(spire)
				avoid_2d.append(Vector3(vx, vz, 16.5))
				hero_landforms += 1

		else: # `southvale`
			for tbs5: Array in [
				["tk_spur_stilt_mid#0", "WrSouthvaleWatchHouse", -86.0, 50.0, 2.3],
				["tk_shaman_sweat_lodge#0", "WrSouthvaleSweatLodge", -64.0, 36.0, 2.0],
				["tk_plank_cise_mid#0", "WrSouthvaleBorderCise", -102.0, 30.0, 1.8],
			]:
				var t_inst5 := _seat_kit(root, tk_kit, str(tbs5[0]), str(tbs5[1]), float(tbs5[2]), float(tbs5[3]), float(tbs5[4]), 1.0, sampler, mats["megabreccia"] as Material, avoid_2d)
				if t_inst5 != null:
					buildings_placed += 1
			trade_anchor = Vector2(-74.0, 42.0)

			# 28 Giant Grounded `pillowmoss`-Draped Erratic Boulder Domes (`pby_min - 0.45 m`, `warp_amp = 0.12`, `0` floating!)
			for pbi: int in range(28):
				var pbx := -82.0 + float(pbi % 7) * 26.0 + (rng.next() - 0.5) * 9.0
				var pbz := -68.0 + float(int(pbi / 7)) * 38.0 + (rng.next() - 0.5) * 9.0
				if _hits_avoid(pbx, pbz, avoid_2d, 0.85):
					continue
				var pby := float(sampler.call("terrain_h", pbx, pbz))
				if float(sampler.call("water_h", pbx, pbz)) > pby - 0.25 or absf(pbz - 14.0 * sin(pbx * 0.022)) < 5.5:
					continue
				var psz := Vector3(2.6 + rng.next() * 2.0, 1.85 + rng.next() * 1.05, 2.4 + rng.next() * 1.8)
				var pby_min := _min_footprint_terrain_y(sampler, pbx, pbz, maxf(psz.x, psz.z) * 0.50)
				var pm_b := MeshInstance3D.new()
				pm_b.name = "WrPillowMossBoulder_%d" % pbi
				pm_b.mesh = OrganicLoft.build_bevelled_rock_mesh(psz, 0.12, mats["moss_turf"] as Material, 8750 + pbi, 14, 8)
				pm_b.material_override = mats["moss_turf"] as Material
				pm_b.position = Vector3(pbx, pby_min - 0.45, pbz)
				pm_b.rotation.y = rng.next() * TAU
				root.add_child(pm_b)
				hero_landforms += 1

			for sni: int in range(3):
				var snx := -24.0 + float(sni) * 34.0
				var snz := 22.0 - float(sni % 2) * 38.0
				var sny := float(sampler.call("terrain_h", snx, snz))
				var sn_log := OrganicLoft.loft_organic_body([
					[Vector3(-8.5, 0.34, 0.0), 0.62, 0.58, 0.62, Color(0.22, 0.46, 0.20), Color(0.26, 0.20, 0.14)],
					[Vector3(0.0, 0.40, 0.2), 0.54, 0.50, 0.54, Color(0.24, 0.50, 0.22), Color(0.28, 0.22, 0.15)],
					[Vector3(8.5, 0.28, -0.1), 0.42, 0.40, 0.42, Color(0.20, 0.42, 0.18), Color(0.24, 0.18, 0.13)],
				], mats["moss_turf"] as Material, 12, 2)
				sn_log.name = "WrSouthvaleNurseLog_%d" % sni
				sn_log.position = Vector3(snx, sny - 0.12, snz)
				sn_log.rotation.y = float(sni) * 0.9
				root.add_child(sn_log)
				nurse_logs += 1

	var trade_placed := _spawn_trade_and_stele(
		root, biome_id, station_id, trade_anchor.x, trade_anchor.y, sampler, mats, avoid_2d
	)

	return {
		"buildings_placed": buildings_placed,
		"trade_cargo_placed": trade_placed,
		"hero_landforms": hero_landforms,
		"waterfalls_built": waterfalls_built,
		"warning_stelae": warning_stelae,
		"spraycoral_heads": spraycoral_heads,
		"rimstone_pool_ys": rimstone_pool_ys,
		"hearthring_wells": hearthring_wells,
		"nurse_logs": nurse_logs,
		"chasm_spans": chasm_spans,
		"oculus_built": oculus_built,
		"oculus_diameter_m": oculus_diameter_m,
		"drawdown_float_rod": drawdown_float_rod,
		"min_building_y": min_building_y,
		"hero_veilcomb_positions": hero_veilcomb_positions,
	}
