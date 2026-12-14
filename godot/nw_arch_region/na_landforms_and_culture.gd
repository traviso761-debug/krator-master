extends RefCounted
## Godot-Native 1K-PBR Geological Landforms, Lost-City Brucite Chimneys, Abiotic H2/CH4 Flames,
## Two-Faced Nernst Curtain, Mineralized Snaggrove/Visor-Oyster Forest, Rotating 3-Legged Ancient
## `ecof_soil_auger` Terra-Doser Rig, Hydrated Cultural Kits (`arcoforte`, `shore-kin`, `hueru-kuran`,
## `kulanewa`), Embedded-PBR Fleet-Born & Kulaneva Vessels, Trade Goods & `KScript` Stele Plaques
## across all 18 stations of `arch`, `steaming-seamounts`, `drownlands`, and `arcflow`
## (`godot/nw_arch_region/na_landforms_and_culture.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const NaSharedFlora := preload("res://nw_arch_region/na_shared_flora.gd")
const AncientShipHulks := preload("res://krator/ancient_ship_hulks.gd")
const WATERFALL_SHADER := preload("res://shaders/water_fall.gdshader")

static var _puff_tex: Texture2D = null
static var _flame_tex: Texture2D = null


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


static func _soft_flame_tex() -> Texture2D:
	if _flame_tex != null:
		return _flame_tex
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for py: int in range(sz):
		var v := float(py) / float(sz - 1) # 0 top, 1 bottom
		for px: int in range(sz):
			var u := (float(px) / float(sz - 1)) * 2.0 - 1.0
			var taper := lerpf(0.18, 0.92, pow(v, 0.65))
			var rx := absf(u) / maxf(0.05, taper)
			var vert := sin(clampf(v, 0.0, 1.0) * PI)
			var a := pow(clampf(1.0 - rx, 0.0, 1.0), 1.8) * pow(clampf(vert * 1.25, 0.0, 1.0), 0.85)
			img.set_pixel(px, py, Color(1.0, 1.0, 1.0, a))
	img.generate_mipmaps()
	_flame_tex = ImageTexture.create_from_image(img)
	return _flame_tex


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


static func _add_steam_or_mist_emitter(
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
	p.preprocess = 1.6
	var qm := QuadMesh.new()
	qm.size = Vector2(quad_sz, quad_sz)
	qm.material = _make_soft_puff_mat(tint)
	p.mesh = qm
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = spread_r
	p.direction = Vector3(0.16, 1.0, 0.12).normalized()
	p.spread = 22.0
	p.gravity = Vector3(0.24, 0.38, 0.18)
	p.initial_velocity_min = vel_up * 0.72
	p.initial_velocity_max = vel_up * 1.28
	p.scale_amount_min = 0.78
	p.scale_amount_max = 1.72
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.22, 0.74, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.0),
		Color(1.0, 1.0, 1.0, 0.48),
		Color(0.96, 0.98, 1.0, 0.26),
		Color(0.94, 0.97, 1.0, 0.0),
	])
	p.color_ramp = grad
	parent.add_child(p)
	return p


static func _min_footprint_terrain_y(sampler: RefCounted, cx: float, cz: float, radius_m: float) -> float:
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
		[r_inner * 0.90, -0.45, Vector2(-0.8, 0.4)],
		[r_inner, lip_h * 0.85, Vector2(-0.5, 0.85)],
		[lerpf(r_inner, r_outer, 0.45), lip_h, Vector2(0.0, 1.0)],
		[r_outer, lip_h * 0.55, Vector2(0.65, 0.75)],
		[r_outer + skirt_depth * 0.26, -skirt_depth, Vector2(0.92, 0.35)],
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
		var w0 := lip_width * (1.0 + 0.22 * v0)
		var w1 := lip_width * (1.0 + 0.22 * v1)
		var y0 := -drop_h * (v0 * v0 * 0.72 + v0 * 0.28)
		var y1 := -drop_h * (v1 * v1 * 0.72 + v1 * 0.28)
		var r0 := -1.10 * (1.0 - smoothstep(0.0, 0.16, v0)) + arc_out * pow(v0, 0.78)
		var r1 := -1.10 * (1.0 - smoothstep(0.0, 0.16, v1)) + arc_out * pow(v1, 0.78)
		for iu: int in range(cols_u):
			var u0 := float(iu) / float(cols_u)
			var u1 := float(iu + 1) / float(cols_u)
			var bow0 := sin(u0 * PI) * 0.62
			var bow1 := sin(u1 * PI) * 0.62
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


static func _build_lost_city_brucite_stack(
	parent: Node3D,
	node_name: String,
	sampler: RefCounted,
	cx: float,
	cz: float,
	base_r: float,
	height_m: float,
	brucite_mat: Material,
	add_steam: bool,
	avoid_2d: Array,
	extra_bury_m: float = 0.0
) -> Node3D:
	## Slope-anchored Lost-City `brucitestack` carbonate-brucite chimney (`pH 9.5-11.5`):
	## main fluted white-cream aragonite/brucite tower + 3 welded beehive organ-flanges plunging
	## deep below `_min_footprint_terrain_y(...)` so ZERO edges ever float even at `-9.5 m` drawdown!
	var cy := float(sampler.call("terrain_h", cx, cz))
	var ymin := _min_footprint_terrain_y(sampler, cx, cz, base_r * 1.5)
	var bury := maxf(0.0, cy - ymin) + 3.6 + extra_bury_m
	var grp := Node3D.new()
	grp.name = node_name
	grp.position = Vector3(cx, cy, cz)
	grp.set_meta("is_brucite_stack", true)

	var c_lo := Color(0.76, 0.82, 0.80)
	var c_mid := Color(0.90, 0.93, 0.92)
	var c_hi := Color(0.97, 0.98, 0.99)
	var main_col := OrganicLoft.loft_organic_body([
		[Vector3(0, -bury, 0), base_r * 1.50, 1.4, base_r * 1.44, c_lo, c_lo],
		[Vector3(0, 0.0, 0), base_r * 1.12, height_m * 0.14, base_r * 1.06, c_mid, c_lo],
		[Vector3(0.06 * base_r, height_m * 0.38, 0), base_r * 0.90, height_m * 0.14, base_r * 0.86, c_mid, c_mid],
		[Vector3(-0.04 * base_r, height_m * 0.74, 0.04 * base_r), base_r * 0.62, height_m * 0.10, base_r * 0.59, c_hi, c_mid],
		[Vector3(0, height_m, 0), base_r * 0.22, height_m * 0.05, base_r * 0.21, c_hi, c_hi],
	], brucite_mat, 12, 2)
	main_col.name = "BruciteMainSpire"
	grp.add_child(main_col)

	for fi: int in range(3):
		var fa := float(fi) * TAU / 3.0 + 0.42
		var off := Vector2(cos(fa), sin(fa)) * (base_r * 0.62)
		var fh := height_m * (0.68 - 0.14 * float(fi))
		var fr := base_r * 0.54
		var sub := OrganicLoft.loft_organic_body([
			[Vector3(off.x * 1.15, -bury, off.y * 1.15), fr * 1.38, 1.2, fr * 1.32, c_lo, c_lo],
			[Vector3(off.x, 0.0, off.y), fr, fh * 0.18, fr * 0.95, c_mid, c_lo],
			[Vector3(off.x * 0.86, fh * 0.62, off.y * 0.86), fr * 0.68, fh * 0.14, fr * 0.64, c_hi, c_mid],
			[Vector3(off.x * 0.76, fh, off.y * 0.76), fr * 0.22, fh * 0.06, fr * 0.21, c_hi, c_hi],
		], brucite_mat, 10, 2)
		sub.name = "BruciteBeehiveRib_%d" % fi
		grp.add_child(sub)

	if add_steam:
		_add_steam_or_mist_emitter(grp, "AlkalineVentMist", Vector3(0, height_m + 0.3, 0), Color(0.86, 0.95, 0.98, 0.52), 14, 2.8, 1.8, base_r * 0.45, 2.4)
	parent.add_child(grp)
	avoid_2d.append(Vector3(cx, cz, base_r * 1.8 + 1.4))
	return grp


static func _add_abiotic_gas_flame(
	parent: Node3D,
	node_name: String,
	sampler: RefCounted,
	fx: float,
	fz: float,
	is_cold_blue: bool,
	collar_mat: Material,
	out_flames: Array,
	avoid_2d: Array
) -> Node3D:
	## Builds a strictly ABIOTIC serpentinization `H2/CH4` Chimaera rock-flame (`arch`) or *Jumala-Tuli*
	## pale-blue cold-flame (`arcflow/seep`) with `is_abiotic_flame = true` metadata and an `OmniLight3D`
	## whose `light_volumetric_fog_energy == 0.0` (`0` ecological bioluminescence, `0` night sky fog glow!).
	var fy := float(sampler.call("terrain_h", fx, fz))
	var ymin := _min_footprint_terrain_y(sampler, fx, fz, 2.2)
	var grp := Node3D.new()
	grp.name = node_name
	grp.position = Vector3(fx, fy, fz)
	grp.set_meta("is_abiotic_flame", true)

	var col_mi := MeshInstance3D.new()
	col_mi.name = "SinteredThroatCollar"
	col_mi.mesh = _build_rim_collar_mesh(0.48, 1.65, 0.42, maxf(1.4, fy - ymin + 1.0), 14, collar_mat, 0.12)
	grp.add_child(col_mi)

	var fm := StandardMaterial3D.new()
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	fm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.cull_mode = BaseMaterial3D.CULL_DISABLED
	fm.albedo_texture = _soft_flame_tex()
	fm.albedo_color = Color(0.36, 0.72, 1.0, 0.88) if is_cold_blue else Color(0.48, 0.76, 1.0, 0.85)
	fm.set_meta("is_abiotic_flame", true)

	var plume_holder := Node3D.new()
	plume_holder.name = "AbioticFlamePlume"
	plume_holder.set_meta("is_abiotic_flame", true)
	for qi: int in range(3):
		var qmi := MeshInstance3D.new()
		qmi.name = "FlameSheet_%d" % qi
		var qm := QuadMesh.new()
		qm.size = Vector2(1.15, 2.05 if is_cold_blue else 1.75)
		qmi.mesh = qm
		qmi.material_override = fm
		qmi.position = Vector3(0.0, 0.95, 0.0)
		qmi.rotation.y = float(qi) * PI / 3.0
		qmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		qmi.set_meta("is_abiotic_flame", true)
		plume_holder.add_child(qmi)
	grp.add_child(plume_holder)

	var omni := OmniLight3D.new()
	omni.name = "AbioticH2FlameLight"
	omni.position = Vector3(0.0, 1.35, 0.0)
	omni.light_color = Color(0.42, 0.74, 1.0) if is_cold_blue else Color(0.56, 0.78, 1.0)
	omni.light_energy = 0.65
	omni.light_volumetric_fog_energy = 0.0
	omni.omni_range = 16.5
	omni.omni_attenuation = 1.35
	omni.shadow_enabled = false
	omni.set_meta("is_abiotic_flame", true)
	grp.add_child(omni)

	_add_steam_or_mist_emitter(grp, "FlameHeatWisp", Vector3(0, 1.4, 0), Color(0.76, 0.88, 0.98, 0.28), 8, 1.8, 1.4, 0.25, 1.3)
	parent.add_child(grp)
	avoid_2d.append(Vector3(fx, fz, 3.6))
	out_flames.append({"node": grp, "plume": plume_holder, "light": omni, "mat": fm, "cold_blue": is_cold_blue})
	return grp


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
	avoid_r: float = 14.0
) -> Node3D:
	if kit.is_empty():
		return null
	var key_use := proto_key
	if not kit.has(key_use):
		var base_prefix := proto_key.split("#")[0]
		for k_cand: Variant in kit.keys():
			if str(k_cand).begins_with(base_prefix):
				key_use = str(k_cand)
				break
	if not kit.has(key_use):
		key_use = str(kit.keys()[0])
	var inst := KitPbrHydrator.spawn_seated_kit_proto(
		parent, kit, key_use, node_name, x, z, yaw, scale_f, sampler, plinth_mat, 0.16
	)
	if inst != null:
		inst.set_meta("is_land_building", true)
		avoid_2d.append(Vector3(x, z, avoid_r))
	return inst


static func _spawn_floating_vessel(
	parent: Node3D,
	vessel_pack: Dictionary,
	proto_key: String,
	node_name: String,
	x: float,
	z: float,
	water_y: float,
	yaw: float,
	scale_f: float,
	sampler: RefCounted,
	floating_list: Array,
	avoid_2d: Array,
	draft_sink_m: float = 0.42
) -> Node3D:
	if vessel_pack.is_empty():
		return null
	var key_use := proto_key
	if not vessel_pack.has(key_use):
		key_use = str(vessel_pack.keys()[0])
	var src := vessel_pack[key_use] as Node3D
	if src == null:
		return null
	var inst := src.duplicate() as Node3D
	inst.name = node_name
	var aabb := KitPbrHydrator.compute_local_aabb(inst)
	var bed_y := float(sampler.call("terrain_h", x, z)) if sampler != null else -10.0
	var keel_off := -aabb.position.y * scale_f
	var eff_water_y := maxf(water_y, bed_y + 0.12)
	inst.scale = Vector3.ONE * scale_f
	inst.rotation.y = yaw
	inst.position = Vector3(x, eff_water_y + keel_off - draft_sink_m, z)
	inst.set_meta("is_vessel", true)
	inst.set_meta("vessel_proto", key_use)
	parent.add_child(inst)
	floating_list.append({
		"node": inst,
		"x": x,
		"z": z,
		"bed_y": bed_y,
		"base_water_y": water_y,
		"keel_off": keel_off,
		"draft_sink": draft_sink_m,
		"yaw": yaw,
	})
	avoid_2d.append(Vector3(x, z, 9.5))
	return inst


static func _spawn_trailside_prop(
	parent: Node3D,
	prop_pack: Dictionary,
	proto_key: String,
	node_name: String,
	x: float,
	z: float,
	yaw: float,
	scale_f: float,
	sampler: RefCounted,
	on_water: bool,
	water_y: float,
	floating_list: Array,
	avoid_2d: Array
) -> Node3D:
	if prop_pack.is_empty() or not prop_pack.has(proto_key):
		return null
	var src := prop_pack[proto_key] as Node3D
	if src == null:
		return null
	var inst := src.duplicate() as Node3D
	inst.name = node_name
	var aabb := KitPbrHydrator.compute_local_aabb(inst)
	if on_water:
		# Water trailside props (`DW_SubmergedHydrophoneBuoy`, `DW_DriftwoodHarvestBoom`) have their anchor
		# & tether in the bottom `66%` of `aabb.size.y` and their floating bell/boom in the top `34%`!
		var bed_y := float(sampler.call("terrain_h", x, z)) if sampler != null else -10.0
		var keel_off := -aabb.position.y * scale_f
		var draft_sink := aabb.size.y * 0.66 * scale_f
		var eff_wy := maxf(water_y, bed_y + 0.12)
		inst.scale = Vector3.ONE * scale_f
		inst.rotation.y = yaw
		inst.position = Vector3(x, eff_wy + keel_off - draft_sink, z)
		inst.set_meta("is_trailside_prop", true)
		parent.add_child(inst)
		floating_list.append({
			"node": inst,
			"x": x,
			"z": z,
			"bed_y": bed_y,
			"base_water_y": water_y,
			"keel_off": keel_off,
			"draft_sink": draft_sink,
			"yaw": yaw,
		})
		avoid_2d.append(Vector3(x, z, 7.5))
		return inst
	var ymin := _min_footprint_terrain_y(sampler, x, z, maxf(1.2, maxf(aabb.size.x, aabb.size.z) * 0.45 * scale_f))
	inst.scale = Vector3.ONE * scale_f
	inst.rotation.y = yaw
	inst.position = Vector3(x, ymin - aabb.position.y * scale_f - 0.14, z)
	inst.set_meta("is_trailside_prop", true)
	parent.add_child(inst)
	avoid_2d.append(Vector3(x, z, 5.5))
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
		"arch": [
			["paktong_cu_ni_zn_ingot", Vector2(-1.4, -0.7), Vector3(0.84, 0.46, 0.56), "paktong_metal"],
			["teal_pycnandra_ni_latex_jar", Vector2(0.0, -0.9), Vector3(0.62, 0.84, 0.62), "tealsap_bark"],
			["golden_penshell_byssus_skein", Vector2(1.4, -0.6), Vector3(0.88, 0.54, 0.64), "amber_gold"],
			["calcined_brucite_lime_cask", Vector2(-0.8, 0.8), Vector3(0.76, 0.86, 0.76), "brucite"],
			["chrysotile_firecloth_bolt", Vector2(0.9, 0.8), Vector3(1.10, 0.48, 0.62), "serpentinite"],
		],
		"steaming-seamounts": [
			["native_caldera_sulphur_block", Vector2(-1.4, -0.7), Vector3(0.88, 0.58, 0.68), "sulphur"],
			["pumice_polishing_stone_crate", Vector2(0.0, -0.9), Vector3(0.94, 0.62, 0.66), "palagonite"],
			["warm_sand_brooder_egg_basket", Vector2(1.4, -0.6), Vector3(0.72, 0.64, 0.72), "basalt"],
			["cured_pillow_kelp_bale", Vector2(-0.8, 0.8), Vector3(1.12, 0.56, 0.72), "serpentinite"],
			["hydrophone_paktong_bell_plate", Vector2(0.9, 0.8), Vector3(0.68, 0.72, 0.54), "paktong_metal"],
		],
		"drownlands": [
			["sacrificial_22pct_nickel_ash_urn", Vector2(-1.4, -0.7), Vector3(0.68, 0.88, 0.68), "tealsap_bark"],
			["nacreous_visoroyster_shell_chest", Vector2(0.0, -0.9), Vector3(0.96, 0.58, 0.66), "oyster"],
			["sawn_drown_nephrite_ring_blank", Vector2(1.4, -0.6), Vector3(1.04, 0.46, 0.68), "nephrite"],
			["coal_measure_anthracite_hod", Vector2(-0.8, 0.8), Vector3(0.86, 0.56, 0.64), "coal_rock"],
			["cured_scurvygrass_provision_cask", Vector2(0.9, 0.8), Vector3(0.74, 0.84, 0.74), "brucite"],
		],
		"arcflow": [
			["merevaik_baltic_amber_casket", Vector2(-1.4, -0.7), Vector3(0.86, 0.56, 0.62), "amber_gold"],
			["raha_maak_penny_ore_ingot_stack", Vector2(0.0, -0.9), Vector3(0.92, 0.50, 0.64), "bogore"],
			["valgevask_white_brass_coil", Vector2(1.4, -0.6), Vector3(0.74, 0.68, 0.74), "paktong_metal"],
			["kukersite_shale_oil_amphora", Vector2(-0.8, 0.8), Vector3(0.64, 0.92, 0.64), "palagonite"],
			["kulaneva_woad_indigo_cake", Vector2(0.9, 0.8), Vector3(0.84, 0.48, 0.62), "ancient_bronze"],
		],
	}
	var specs: Array = goods_by_biome.get(biome_id, goods_by_biome["arch"])
	var grp := Node3D.new()
	grp.name = "NaTradeAndSteleDepot"
	parent.add_child(grp)
	avoid_2d.append(Vector3(tx0, tz0, 7.5))

	var placed := 0
	for si: int in range(specs.size()):
		var sr: Array = specs[si]
		var off: Vector2 = sr[1]
		var sz: Vector3 = sr[2]
		var px := tx0 + off.x
		var pz := tz0 + off.y
		var ymin := _min_footprint_terrain_y(sampler, px, pz, maxf(sz.x, sz.z) * 0.55)
		var m_use := mats.get(str(sr[3]), mats["serpentinite"]) as Material
		var mi := MeshInstance3D.new()
		mi.name = "NaTradeCargo_%s" % str(sr[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.08, m_use, 9601 + si * 19, 10, 6)
		mi.material_override = m_use
		mi.position = Vector3(px, ymin - 0.10, pz)
		mi.set_meta("trade_good", str(sr[0]))
		grp.add_child(mi)
		placed += 1

	var sx := tx0 - 2.2
	var sz_p := tz0 + 0.45
	var sy := _min_footprint_terrain_y(sampler, sx, sz_p, 0.65)
	var stele_m := mats.get("nephrite" if biome_id == "drownlands" else ("tufa" if biome_id == "arcflow" else "serpentinite")) as Material
	var stele := MeshInstance3D.new()
	stele.name = "NaKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.86, 1.88, 0.40), 0.06, stele_m, 9699, 10, 8)
	stele.material_override = stele_m
	stele.position = Vector3(sx, sy - 0.16, sz_p)
	grp.add_child(stele)

	var pq := MeshInstance3D.new()
	pq.name = "NaKScriptPlaque"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.60, 0.42)
	pq.mesh = qm
	pq.material_override = KScript.qori_plaque_mat(biome_id + " " + station_id)
	pq.position = Vector3(sx, sy + 1.06, sz_p + 0.23)
	grp.add_child(pq)
	return placed


static func _build_nernst_curtain_membrane(
	parent: Node3D,
	sampler: RefCounted,
	mats: Dictionary,
	avoid_2d: Array
) -> MeshInstance3D:
	## Builds the 88 m two-faced living Nernst proton-gradient `curtain` membrane (`x in [6, 94], z ~ 0`)
	## dividing `z < 0` milky-cerulean `pH 11.5` water from `z > 0` rust-orange `pH 2.5` water (~540 mV)!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs_x := 44
	for ix: int in range(segs_x):
		var f0 := float(ix) / float(segs_x)
		var f1 := float(ix + 1) / float(segs_x)
		var x0 := lerpf(6.0, 94.0, f0)
		var x1 := lerpf(6.0, 94.0, f1)
		var z0 := 1.15 * sin(x0 * 0.14)
		var z1 := 1.15 * sin(x1 * 0.14)
		var wy0 := float(sampler.call("water_h", x0, 0.0))
		var wy1 := float(sampler.call("water_h", x1, 0.0))
		if wy0 < -1e8:
			wy0 = 184.3 - 0.042 * x0
		if wy1 < -1e8:
			wy1 = 184.3 - 0.042 * x1
		var crest0 := wy0 + 1.35 + 0.42 * sin(x0 * 0.35)
		var crest1 := wy1 + 1.35 + 0.42 * sin(x1 * 0.35)
		var bot0 := wy0 - 2.6
		var bot1 := wy1 - 2.6
		var hw := 0.24
		# `-z` face: alkaline `pH 11.5` electric teal-cerulean
		var c_alk := Color(0.24, 0.78, 0.74)
		# `+z` face: acid `pH 2.5` warm rust-crimson
		var c_acd := Color(0.84, 0.36, 0.20)
		for side: int in [-1, 1]:
			var sgn := float(side)
			var col := c_alk if side < 0 else c_acd
			var p00 := Vector3(x0, bot0, z0 + sgn * hw)
			var p10 := Vector3(x1, bot1, z1 + sgn * hw)
			var p01 := Vector3(x0, crest0, z0 + sgn * hw * 0.35)
			var p11 := Vector3(x1, crest1, z1 + sgn * hw * 0.35)
			var nrm := Vector3(0.0, 0.25, sgn * 0.96).normalized()
			var tris: Array = [[p00, p01, p10], [p10, p01, p11]] if side > 0 else [[p00, p10, p01], [p10, p11, p01]]
			for tri: Array in tris:
				for k: int in range(3):
					var vp := tri[k] as Vector3
					st.set_color(col)
					st.set_normal(nrm)
					st.set_uv(Vector2(vp.x * 0.25, vp.y * 0.35))
					st.add_vertex(vp)
		# Top ridge cap blending both halves
		var t0n := Vector3(x0, crest0, z0 - hw * 0.35)
		var t1n := Vector3(x1, crest1, z1 - hw * 0.35)
		var t0p := Vector3(x0, crest0, z0 + hw * 0.35)
		var t1p := Vector3(x1, crest1, z1 + hw * 0.35)
		for tri2: Array in [
			[t0n, t0p, t1n, c_alk, c_acd, c_alk],
			[t1n, t0p, t1p, c_alk, c_acd, c_acd],
		]:
			for k2: int in range(3):
				st.set_color(tri2[3 + k2] as Color)
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(float(ix + k2) * 0.2, 0.5))
				st.add_vertex(tri2[k2] as Vector3)

	var mi := MeshInstance3D.new()
	mi.name = "NernstProtonGradientCurtain"
	mi.mesh = st.commit()
	mi.material_override = mats.get("nernst_curtain", mats["tealsap_bark"]) as Material
	mi.set_meta("is_nernst_curtain", true)
	parent.add_child(mi)

	# Rust-orange `pH 2.5` acid stream surface ribbon (`z > 0`) so both streams show distinct hydrochemistry!
	var st_a := SurfaceTool.new()
	st_a.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ia: int in range(36):
		var u0 := float(ia) / 36.0
		var u1 := float(ia + 1) / 36.0
		var ax0 := lerpf(-88.0, 94.0, u0)
		var ax1 := lerpf(-88.0, 94.0, u1)
		var sep0 := 25.0 * (1.0 - smoothstep(-92.0, 8.0, ax0)) if ax0 < 8.0 else 4.4
		var sep1 := 25.0 * (1.0 - smoothstep(-92.0, 8.0, ax1)) if ax1 < 8.0 else 4.4
		var hw0 := 5.8 if ax0 < 8.0 else 4.1
		var hw1 := 5.8 if ax1 < 8.0 else 4.1
		var ay0 := 184.74 - 0.042 * ax0
		var ay1 := 184.74 - 0.042 * ax1
		var q00 := Vector3(ax0, ay0, sep0 - hw0)
		var q10 := Vector3(ax1, ay1, sep1 - hw1)
		var q01 := Vector3(ax0, ay0, sep0 + hw0)
		var q11 := Vector3(ax1, ay1, sep1 + hw1)
		for tv: Vector3 in [q00, q01, q10, q10, q01, q11]:
			st_a.set_normal(Vector3.UP)
			st_a.set_uv(Vector2(tv.x, tv.z) * 0.15)
			st_a.add_vertex(tv)
	var acid_mi := MeshInstance3D.new()
	acid_mi.name = "AcidGossanStreamSurface"
	acid_mi.mesh = st_a.commit()
	acid_mi.material_override = mats.get("acid_water") as Material
	parent.add_child(acid_mi)

	for ix2: int in range(6, 95, 10):
		avoid_2d.append(Vector3(float(ix2), 0.0, 3.5))
	return mi


static func _build_ancient_soil_auger_rig(
	parent: Node3D,
	sampler: RefCounted,
	mats: Dictionary,
	avoid_2d: Array
) -> Node3D:
	## Builds the monumental 28 m 3-legged Ancient `ecof_soil_auger` Terra-Doser Rig at `(64.0, -28.0)`
	## on `arcflow/auger`: weathered white `ancient.ceramic` + `works.bronze` planetary chassis +
	## continuously rotating helical `AugerRotatingBit` (`is_auger_drill = true`) injecting crushed Ca-lime!
	var cx := NaSharedFlora.AUGER_CENTER.x
	var cz := NaSharedFlora.AUGER_CENTER.y
	var cy := float(sampler.call("terrain_h", cx, cz))
	var rig := Node3D.new()
	rig.name = "AncientEcofSoilAugerRig"
	rig.position = Vector3(cx, cy, cz)
	rig.set_meta("is_ancient_auger_rig", true)

	var m_cer := mats.get("ancient_ceramic", mats["brucite"]) as Material
	var m_brz := mats.get("ancient_bronze", mats["paktong_metal"]) as Material
	var m_lime := mats.get("brucite") as Material

	# Ground-level crushed-limestone injection borehole collar
	var bore := MeshInstance3D.new()
	bore.name = "LimestoneInjectionCollar"
	bore.mesh = _build_rim_collar_mesh(1.85, 5.4, 0.95, 2.8, 20, m_lime, 0.05)
	rig.add_child(bore)

	# 3 splayed articulated ceramic-and-bronze tripod legs (`r = 13.5 m` foot circle -> `y = +18.5 m` crown)
	for li: int in range(3):
		var la := float(li) * TAU / 3.0 + 0.35
		var fx := cos(la) * 13.5
		var fz := sin(la) * 13.5
		var f_ymin := _min_footprint_terrain_y(sampler, cx + fx, cz + fz, 2.6) - cy
		var foot := MeshInstance3D.new()
		foot.name = "AugerTripodFoot_%d" % li
		foot.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(3.8, 2.6, 3.8), 0.14, m_brz, 9710 + li, 8, 5)
		foot.material_override = m_brz
		foot.position = Vector3(fx, f_ymin - 0.6, fz)
		rig.add_child(foot)

		var leg := OrganicLoft.loft_organic_body([
			[Vector3(fx, f_ymin + 0.6, fz), 1.25, 1.4, 1.25, Color.WHITE, Color(0.88, 0.88, 0.86)],
			[Vector3(fx * 0.64, 9.2, fz * 0.64), 1.05, 1.8, 1.05, Color.WHITE, Color(0.90, 0.90, 0.88)],
			[Vector3(fx * 0.24, 18.2, fz * 0.24), 0.88, 1.2, 0.88, Color.WHITE, Color(0.92, 0.92, 0.90)],
		], m_cer, 8, 1)
		leg.name = "AugerCeramicStrut_%d" % li
		rig.add_child(leg)

		# Bronze knee-joint collar
		var knee := OrganicLoft.loft_organic_body([
			[Vector3(fx * 0.66, 8.2, fz * 0.66), 1.32, 0.8, 1.32, Color.WHITE, Color.WHITE],
			[Vector3(fx * 0.62, 10.2, fz * 0.62), 1.28, 0.8, 1.28, Color.WHITE, Color.WHITE],
		], m_brz, 8, 1)
		knee.name = "AugerBronzeKnee_%d" % li
		rig.add_child(knee)

	# Upper 18..28 m hexagonal Ca-lime hopper & bronze planetary drive crown
	var hopper := OrganicLoft.loft_organic_body([
		[Vector3(0, 16.8, 0), 3.2, 1.4, 3.2, Color.WHITE, Color(0.90, 0.90, 0.88)],
		[Vector3(0, 21.5, 0), 4.6, 2.2, 4.6, Color.WHITE, Color.WHITE],
		[Vector3(0, 25.8, 0), 3.4, 1.6, 3.4, Color.WHITE, Color.WHITE],
		[Vector3(0, 28.0, 0), 1.4, 0.8, 1.4, Color.WHITE, Color.WHITE],
	], m_cer, 8, 1)
	hopper.name = "CeramicLimeHopper"
	rig.add_child(hopper)

	var gear_ring := MeshInstance3D.new()
	gear_ring.name = "BronzePlanetaryCrown"
	gear_ring.mesh = _build_rim_collar_mesh(2.9, 4.9, 1.45, 0.9, 16, m_brz, 0.09)
	gear_ring.position = Vector3(0, 17.6, 0)
	rig.add_child(gear_ring)

	# Rotating vertical drill spindle + continuous 5-turn helical auger flighting!
	var bit := Node3D.new()
	bit.name = "AugerRotatingBit"
	bit.set_meta("is_auger_drill", true)

	var shaft := OrganicLoft.loft_organic_body([
		[Vector3(0, -3.2, 0), 0.58, 1.2, 0.58, Color.WHITE, Color.WHITE],
		[Vector3(0, 8.5, 0), 0.76, 3.5, 0.76, Color.WHITE, Color.WHITE],
		[Vector3(0, 17.4, 0), 0.84, 1.5, 0.84, Color.WHITE, Color.WHITE],
	], m_brz, 10, 1)
	shaft.name = "AugerDriveSpindle"
	bit.add_child(shaft)

	var st_h := SurfaceTool.new()
	st_h.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 90
	var turns := 5.5
	for i_h: int in range(steps):
		var t0 := float(i_h) / float(steps)
		var t1 := float(i_h + 1) / float(steps)
		var a0 := t0 * turns * TAU
		var a1 := t1 * turns * TAU
		var y0 := lerpf(-2.4, 15.6, t0)
		var y1 := lerpf(-2.4, 15.6, t1)
		var r_in := 0.62
		var r_out0 := lerpf(1.45, 2.35, sin(clampf(t0 * 0.85 + 0.12, 0.0, 1.0) * PI * 0.85))
		var r_out1 := lerpf(1.45, 2.35, sin(clampf(t1 * 0.85 + 0.12, 0.0, 1.0) * PI * 0.85))
		var p_i0 := Vector3(cos(a0) * r_in, y0, sin(a0) * r_in)
		var p_o0 := Vector3(cos(a0) * r_out0, y0 - 0.22, sin(a0) * r_out0)
		var p_i1 := Vector3(cos(a1) * r_in, y1, sin(a1) * r_in)
		var p_o1 := Vector3(cos(a1) * r_out1, y1 - 0.22, sin(a1) * r_out1)
		for sgn_f: float in [1.0, -1.0]:
			var nrm := Vector3(0.0, sgn_f, 0.0)
			var tris_h: Array = [[p_i0, p_o0, p_i1], [p_i1, p_o0, p_o1]] if sgn_f > 0.0 else [[p_i0, p_i1, p_o0], [p_i1, p_o1, p_o0]]
			for th: Array in tris_h:
				for kh: int in range(3):
					st_h.set_normal(nrm)
					st_h.set_uv(Vector2(t0 * 6.0, float(kh) * 0.5))
					st_h.add_vertex(th[kh] as Vector3)
	var helix_mi := MeshInstance3D.new()
	helix_mi.name = "HelicalAugerFlighting"
	helix_mi.mesh = st_h.commit()
	helix_mi.material_override = m_brz
	bit.add_child(helix_mi)
	rig.add_child(bit)

	_add_steam_or_mist_emitter(rig, "LimeDustDispersion", Vector3(0, 1.2, 0), Color(0.92, 0.94, 0.90, 0.36), 16, 3.0, 1.5, 2.2, 2.8)
	parent.add_child(rig)
	avoid_2d.append(Vector3(cx, cz, 16.0))
	return bit


static func build_station_landforms_and_culture(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	water_pool_mat: Material,
	kits: Dictionary,
	embedded_packs: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var root := Node3D.new()
	root.name = "NaLandformsAndCulture"
	parent.add_child(root)

	var rng := KRand.Stream.new(0x4E414C46 + (biome_id + "/" + station_id).hash())
	var buildings_placed := 0
	var vessels_placed := 0
	var brucite_stacks := 0
	var waterfalls_built := 0
	var sinter_pool_min_y := 9999.0
	var sinter_pools_built := 0
	var snaggrove_trunks := 0
	var oyster_max_y := -9999.0
	var abiotic_flames: Array = []
	var floating_vessels: Array = []
	var perched_tide_pools := 0
	var auger_bit: Node3D = null

	var m_serp := mats.get("serpentinite") as Material
	var m_bruc := mats.get("brucite") as Material
	var m_lat := mats.get("laterite", m_serp) as Material
	var m_garn := mats.get("garnierite", m_serp) as Material
	var m_bas := mats.get("basalt", m_serp) as Material
	var m_palag := mats.get("palagonite", m_lat) as Material
	var m_sulph := mats.get("sulphur", m_palag) as Material
	var m_tufa := mats.get("tufa", m_bruc) as Material
	var m_cum := mats.get("cumulate", m_bas) as Material
	var m_coal := mats.get("coal_rock", m_bas) as Material

	var fb_vessels: Dictionary = embedded_packs.get("fb_vessels", {})
	var kl_vessels: Dictionary = embedded_packs.get("kl_vessels", {})
	var dw_props: Dictionary = embedded_packs.get("dw_props", {})
	var dw_retort: Dictionary = embedded_packs.get("dw_retort", {})
	var fb_gong: Dictionary = embedded_packs.get("fb_gong", {})

	var sk_kit: Dictionary = kits.get("shore-kin", {})
	var af_kit: Dictionary = kits.get("arcoforte", {})
	var hk_kit: Dictionary = kits.get("hueru-kuran", {})
	var kl_kit: Dictionary = kits.get("kulanewa", {})
	var et_kit: Dictionary = kits.get("eternian", {})

	var st_key := biome_id + "/" + station_id
	var trade_anchor := Vector2(-28.0, 22.0)

	match st_key:
		"arch/confluence":
			_build_nernst_curtain_membrane(root, sampler, mats, avoid_2d)
			# 5 boiling acid mud pots (`>= 62 C` bare thermal bench around `(-42, 46)`)
			for mp: Vector2 in [Vector2(-42.0, 46.0), Vector2(-48.0, 42.0), Vector2(-35.0, 49.0), Vector2(-44.0, 53.0), Vector2(-37.0, 40.0)]:
				var mpy := float(sampler.call("terrain_h", mp.x, mp.y))
				var m_ymin := _min_footprint_terrain_y(sampler, mp.x, mp.y, 3.0)
				var pot := MeshInstance3D.new()
				pot.name = "AcidMudPot"
				pot.mesh = _build_rim_collar_mesh(1.35, 2.85, 0.52, maxf(1.4, mpy - m_ymin + 0.9), 16, m_sulph, 0.10)
				pot.position = Vector3(mp.x, mpy, mp.y)
				root.add_child(pot)
				_add_steam_or_mist_emitter(root, "AcidMudSteam", Vector3(mp.x, mpy + 0.4, mp.y), Color(0.92, 0.90, 0.72, 0.48), 14, 2.6, 1.6, 0.9, 2.4)
			# 3 abiotic Chimaera H2/CH4 rock-flames along north serpentinite fractures
			for fp: Vector2 in [Vector2(-38.0, -32.0), Vector2(-8.0, -24.0), Vector2(26.0, -22.0)]:
				_add_abiotic_gas_flame(root, "ChimaeraRockFlame", sampler, fp.x, fp.y, false, m_serp, abiotic_flames, avoid_2d)
			if _seat_kit(root, sk_kit, "sk_serpentine_lodge#0", "SkConfluenceLodge", -58.0, -48.0, 0.65, 1.0, sampler, m_serp, avoid_2d) != null:
				buildings_placed += 1
			if _seat_kit(root, sk_kit, "sk_lime_kiln#0", "SkConfluenceKiln", -42.0, -54.0, 1.2, 1.0, sampler, m_serp, avoid_2d) != null:
				buildings_placed += 1
			trade_anchor = Vector2(-48.0, -40.0)

		"arch/dome":
			# 9-step chalk-white travertine gour collars & pools (`x in [-44, 30], z in [0, 34]`)
			for gi: int in range(9):
				var gz := lerpf(1.0, 33.0, float(gi) / 8.0)
				var gx := -8.0 + 9.0 * sin(float(gi) * 0.9)
				var gy := float(sampler.call("terrain_h", gx, gz))
				var g_ymin := _min_footprint_terrain_y(sampler, gx, gz, 5.5)
				var gour := MeshInstance3D.new()
				gour.name = "DomeTravertineGour_%d" % gi
				gour.mesh = _build_rim_collar_mesh(3.4, 5.2, 0.58, maxf(1.8, gy - g_ymin + 1.1), 18, m_bruc, 0.09)
				gour.position = Vector3(gx, gy, gz)
				root.add_child(gour)
				var pd := MeshInstance3D.new()
				pd.name = "DomeGourPool_%d" % gi
				pd.mesh = _build_disc_mesh(3.55, 18, water_pool_mat)
				pd.position = Vector3(gx, gy + 0.44, gz)
				root.add_child(pd)
				sinter_pools_built += 1
			# 4 eternal abiotic Chimaera H2/CH4 rock-flames along the chrysotile shear trench
			for fp2: Vector2 in [Vector2(-46.0, -8.0), Vector2(-18.0, -5.0), Vector2(14.0, -7.0), Vector2(36.0, -4.0)]:
				_add_abiotic_gas_flame(root, "DomeChimaeraFlame", sampler, fp2.x, fp2.y, false, m_serp, abiotic_flames, avoid_2d)
			_add_steam_or_mist_emitter(root, "DomeAlkalineSpringSteam", Vector3(-48.0, float(sampler.call("terrain_h", -48.0, -6.0)) + 0.8, -6.0), Color(0.88, 0.96, 1.0, 0.45), 18, 3.0, 1.8, 1.6, 2.8)
			if _seat_kit(root, sk_kit, "sk_serpentine_lodge#0", "SkDomeLodge", 52.0, -34.0, -0.8, 1.0, sampler, m_serp, avoid_2d) != null:
				buildings_placed += 1
			if _seat_kit(root, sk_kit, "sk_tide_shrine#0", "SkDomeFlameShrine", 36.0, -24.0, -1.1, 1.0, sampler, m_serp, avoid_2d) != null:
				buildings_placed += 1
			trade_anchor = Vector2(44.0, -28.0)

		"arch/barrens":
			# Jagged multi-ribbed garnierite-saprolite hoodoo spires capped with rust-red laterite inside the 6 lavaka amphitheatres
			var c_gbase := Color(0.54, 0.88, 0.66)
			var c_gmid := Color(0.76, 0.94, 0.80)
			var c_lcap := Color(0.86, 0.44, 0.30)
			for lv: Vector3 in [Vector3(-58, -42, 3.6), Vector3(12, -52, 3.9), Vector3(68, -36, 3.4), Vector3(-36, 48, 3.8), Vector3(34, 46, 3.5), Vector3(-96, 38, 3.2)]:
				for hi: int in range(3):
					var ha := float(hi) * 2.1 + 0.35
					var hx := lv.x + cos(ha) * (6.2 + float(hi) * 2.4)
					var hz := lv.y + sin(ha) * (5.4 + float(hi) * 2.0)
					var h_cur := float(sampler.call("terrain_h", hx, hz))
					var h_ymin := _min_footprint_terrain_y(sampler, hx, hz, lv.z * 1.15)
					var h_bury := maxf(0.0, h_cur - h_ymin) + 2.4
					var hh := 8.8 + float(hi) * 2.4
					var hr := lv.z * (0.72 - 0.11 * float(hi))
					var spire := OrganicLoft.loft_organic_body([
						[Vector3(0, -h_bury, 0), hr * 1.45, 1.8, hr * 1.25, c_gbase, c_gbase],
						[Vector3(0, 0.0, 0), hr * 1.10, hh * 0.22, hr * 0.92, c_gbase, c_gmid],
						[Vector3(0.18 * hr, hh * 0.48, -0.14 * hr), hr * 0.72, hh * 0.22, hr * 0.60, c_gmid, c_gmid],
						[Vector3(-0.12 * hr, hh * 0.78, 0.10 * hr), hr * 0.46, hh * 0.14, hr * 0.38, c_lcap, c_gmid],
						[Vector3(0, hh * 0.94, 0), hr * 0.22, hh * 0.06, hr * 0.18, c_lcap, c_lcap],
						[Vector3(0, hh, 0), hr * 0.08, 0.10, hr * 0.08, c_lcap, c_lcap],
					], m_garn, 7, 2)
					spire.name = "GarnieriteLavakaPillar"
					spire.position = Vector3(hx, h_cur, hz)
					spire.rotation.y = ha
					root.add_child(spire)
					avoid_2d.append(Vector3(hx, hz, hr + 1.8))
			if _seat_kit(root, sk_kit, "sk_paktong_foundry#0", "SkBarrensNiFoundry", -18.0, 22.0, 0.4, 1.0, sampler, m_lat, avoid_2d) != null:
				buildings_placed += 1
			if _seat_kit(root, sk_kit, "sk_serpentine_lodge#0", "SkBarrensCamp", -34.0, 26.0, 0.9, 1.0, sampler, m_lat, avoid_2d) != null:
				buildings_placed += 1
			trade_anchor = Vector2(-24.0, 14.0)

		"arch/sound":
			# 7 rootless littoral pseudocraters on Segment-9 black ropy pahoehoe bench
			for pc: Vector3 in [Vector3(-68, 12, 5.2), Vector3(-46, 22, 6.0), Vector3(-26, 8, 4.6), Vector3(-78, 38, 5.6), Vector3(-52, 48, 4.8), Vector3(-28, 36, 4.2), Vector3(-92, -4, 5.0)]:
				var py_pc := float(sampler.call("terrain_h", pc.x, pc.y))
				var p_ymin := _min_footprint_terrain_y(sampler, pc.x, pc.y, pc.z * 1.2)
				var cone := MeshInstance3D.new()
				cone.name = "Segment9Pseudocrater"
				cone.mesh = _build_rim_collar_mesh(pc.z * 0.52, pc.z, 2.4, maxf(1.8, py_pc - p_ymin + 1.2), 16, m_bas, 0.11)
				cone.position = Vector3(pc.x, py_pc, pc.y)
				root.add_child(cone)
				avoid_2d.append(Vector3(pc.x, pc.y, pc.z + 1.5))
			# 11 Lost-City brucitestack chimneys in the sound & flooded gjar mouths!
			for bs: Vector3 in [
				Vector3(-34, -36, 13.5), Vector3(-16, -28, 11.0), Vector3(4, -22, 15.5), Vector3(22, -34, 12.5),
				Vector3(42, -26, 14.0), Vector3(-52, -46, 10.5), Vector3(-6, -48, 16.5), Vector3(16, -52, 11.5),
				Vector3(56, -42, 13.0), Vector3(-2, -6, 9.5), Vector3(44, -8, 10.0),
			]:
				_build_lost_city_brucite_stack(root, "SoundLostCityStack_%d" % brucite_stacks, sampler, bs.x, bs.y, 2.1, bs.z, m_bruc, (brucite_stacks % 2 == 0), avoid_2d)
				brucite_stacks += 1
			# CO2 mofette bone-drift hollow at `(56, 38)`
			var co2_y := float(sampler.call("terrain_h", 56.0, 38.0))
			_add_steam_or_mist_emitter(root, "CO2MofetteGroundLayer", Vector3(56.0, co2_y + 0.35, 38.0), Color(0.84, 0.88, 0.84, 0.34), 16, 3.4, 0.45, 5.5, 3.4)
			for bi_b: int in range(6):
				var ba := float(bi_b) * TAU / 6.0 + 0.3
				var bx := 56.0 + cos(ba) * 4.8
				var bz := 38.0 + sin(ba) * 4.2
				var by := _min_footprint_terrain_y(sampler, bx, bz, 0.7)
				var bone := MeshInstance3D.new()
				bone.name = "MofetteBoneDrift_%d" % bi_b
				bone.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.15, 0.42, 0.58), 0.06, mats.get("oyster", m_bruc) as Material, 9840 + bi_b, 8, 5)
				bone.position = Vector3(bx, by - 0.08, bz)
				bone.rotation.y = ba
				root.add_child(bone)
			if _seat_kit(root, sk_kit, "sk_stilt_cot#0", "SkSoundCot", 22.0, 18.0, -0.5, 1.0, sampler, m_serp, avoid_2d) != null:
				buildings_placed += 1
			if _spawn_floating_vessel(root, fb_vessels, "skByssusProa", "SoundByssusProa", -24.0, -40.0, 0.0, 0.85, 1.0, sampler, floating_vessels, avoid_2d) != null:
				vessels_placed += 1
			trade_anchor = Vector2(26.0, 8.0)

		"arch/cove":
			# 1. `+77.5 m` tsunami-safe eastern ophiolite cliff-prow crowning `arcoforte_complex#0`!
			# (`arcoforte_complex` raw bounds are `576x600x226 m` with `y=0` portal plaza and `y=-88 m` cliff skirt;
			#  at `scale = 0.068` (`39x41x15.4 m`) at `(86.0, -18.0)` its entire plaza sits squarely on the `+77.5 m` pad!)
			if af_kit.has("arcoforte_complex#0"):
				var af_src := af_kit["arcoforte_complex#0"] as Node3D
				if af_src != null:
					var af_inst := af_src.duplicate() as Node3D
					af_inst.name = "ArcoforteCliffCitadel"
					var af_y := float(sampler.call("terrain_h", 91.0, -18.0))
					af_inst.scale = Vector3.ONE * 0.068
					af_inst.rotation.y = -2.35
					af_inst.position = Vector3(91.0, af_y - 0.55, -18.0)
					af_inst.set_meta("is_land_building", true)
					root.add_child(af_inst)
					avoid_2d.append(Vector3(91.0, -18.0, 24.0))
					buildings_placed += 1
			# 2. Shore-Kin harbour bench village (`x in [-106, -64], z in [-34, 34]`, `+13..+18 m` > `+7.1 m` spring flood!)
			for vb: Array in [
				["sk_paktong_foundry#0", "SkCovePaktongFoundry", -84.0, -18.0, 1.45],
				["sk_byssus_court#0", "SkCoveByssusCourt", -88.0, 4.0, 1.55],
				["sk_hex_lime_house#0", "SkCoveLimeHouse", -96.0, 24.0, 1.35],
				["sk_stilt_cot#0", "SkCoveStiltCot", -72.0, 18.0, 1.60],
				["sk_boat_grid_shed#0", "SkCoveBoatGrid", -68.0, -4.0, 1.50],
				["sk_tide_shrine#0", "SkCoveTideShrine", -74.0, -34.0, 1.10],
			]:
				if _seat_kit(root, sk_kit, str(vb[0]), str(vb[1]), float(vb[2]), float(vb[3]), float(vb[4]), 1.0, sampler, m_serp, avoid_2d, 11.5) != null:
					buildings_placed += 1
			_spawn_trailside_prop(root, dw_props, "DW_DoubleDarkTideGaugePillar", "CoveMacrotideGauge", -52.0, 8.0, 1.2, 1.0, sampler, false, 0.0, floating_vessels, avoid_2d)
			# 3. 5 full-height white travertine waterfall draperies plunging continuously from north crest (`z = -76`) into harbour floor (`y < -12 m`)!
			for wi: int in range(5):
				var wx := -26.0 + float(wi) * 13.0
				var wz_lip := -76.0
				var wy_lip := float(sampler.call("terrain_h", wx, wz_lip))
				var wy_mid := float(sampler.call("terrain_h", wx, -56.0))
				var drop := maxf(24.0, wy_lip + 8.6)
				var drape := _build_lost_city_brucite_stack(root, "CoveTravertineDrapery_%d" % wi, sampler, wx, -56.0, 2.8, maxf(14.0, wy_lip - wy_mid + 1.2), m_bruc, false, avoid_2d, 23.5)
				drape.scale = Vector3(1.15, 1.0, 0.78)
				drape.rotation.x = -0.44
				_add_waterfall_curtain(root, "CoveDraperyFalls_%d" % wi, Vector3(wx, wy_lip - 0.35, wz_lip + 2.0), Vector2(0.0, 1.0), 4.8, drop, 28.5, Vector3(0.84, 0.95, 0.98))
				_add_steam_or_mist_emitter(root, "CoveFallsMist_%d" % wi, Vector3(wx, 1.1, -46.0), Color(0.90, 0.97, 1.0, 0.42), 14, 2.6, 1.6, 2.6, 3.4)
				waterfalls_built += 1
			for cfp: Vector2 in [Vector2(-36.0, -52.0), Vector2(4.0, -54.0), Vector2(34.0, -48.0)]:
				_add_abiotic_gas_flame(root, "CoveChimaeraFlame", sampler, cfp.x, cfp.y, false, m_bruc, abiotic_flames, avoid_2d)
			# 4. 14 Tidal Lost-City brucitestack chimneys (`bed_y in [-8.5, -1.5 m]`) exposed at `-7.2 m` Great Ebb & awash at `+7.1 m` Great Flood!
			for cs: Vector3 in [
				Vector3(-34, -18, 12.5), Vector3(-18, -28, 14.5), Vector3(2, -24, 16.0), Vector3(22, -26, 13.5),
				Vector3(36, -10, 11.5), Vector3(-38, 6, 10.5), Vector3(-20, 2, 15.0), Vector3(16, 4, 14.0),
				Vector3(34, 14, 12.0), Vector3(-28, 28, 11.0), Vector3(-6, 26, 16.5), Vector3(18, 30, 13.0),
				Vector3(-12, 46, 12.5), Vector3(14, 48, 13.5),
			]:
				_build_lost_city_brucite_stack(root, "CoveTidalLostCityStack_%d" % brucite_stacks, sampler, cs.x, cs.y, 1.95, cs.z, m_bruc, (brucite_stacks % 3 == 0), avoid_2d)
				brucite_stacks += 1
			# 5. 4 Moored Fleet-Born vessels dynamically riding `set_cove_tide_m` (`-7.2..+7.1 m`)!
			for fv: Array in [
				["arkBellScow", "CoveArkBellScow", -8.0, 12.0, 0.45],
				["arkCisternHulk", "CoveArkCisternHulk", 10.0, 18.0, -0.75],
				["arkHydroSkiff", "CoveArkHydroSkiff", -24.0, 16.0, 1.15],
				["skByssusProa", "CoveByssusProa", 4.0, 36.0, 0.25],
			]:
				if _spawn_floating_vessel(root, fb_vessels, str(fv[0]), str(fv[1]), float(fv[2]), float(fv[3]), 0.0, float(fv[4]), 1.0, sampler, floating_vessels, avoid_2d) != null:
					vessels_placed += 1
			trade_anchor = Vector2(-60.0, 12.0)

		"arch/lakes":
			# 16 cascading Pamukkale white travertine rimstone gours across the `x in [-26, 26]` sill (`+14.4 -> +6.2 m`)
			for li_g: int in range(16):
				var gf := float(li_g) / 15.0
				var gx2 := lerpf(-25.0, 25.0, gf)
				var gz2 := 11.0 * sin(float(li_g) * 1.15)
				var gy2 := float(sampler.call("terrain_h", gx2, gz2))
				var g_ymin2 := _min_footprint_terrain_y(sampler, gx2, gz2, 5.2)
				var gm := MeshInstance3D.new()
				gm.name = "PamukkaleSillGour_%d" % li_g
				gm.mesh = _build_rim_collar_mesh(3.2, 4.9, 0.56, maxf(1.8, gy2 - g_ymin2 + 1.0), 18, m_bruc, 0.09)
				gm.position = Vector3(gx2, gy2, gz2)
				root.add_child(gm)
				var pm := MeshInstance3D.new()
				pm.name = "PamukkalePool_%d" % li_g
				pm.mesh = _build_disc_mesh(3.35, 18, water_pool_mat)
				pm.position = Vector3(gx2, gy2 + 0.42, gz2)
				root.add_child(pm)
				sinter_pools_built += 1
			_add_waterfall_curtain(root, "LakesSillCascadeA", Vector3(26.5, 9.2, -4.0), Vector2(1.0, 0.0), 9.5, 3.4, 2.2, Vector3(0.84, 0.96, 0.99))
			_add_waterfall_curtain(root, "LakesSillCascadeB", Vector3(26.5, 9.2, 8.0), Vector2(1.0, 0.0), 8.5, 3.4, 2.2, Vector3(0.84, 0.96, 0.99))
			waterfalls_built += 2
			for lfp: Vector2 in [Vector2(-16.0, -28.0), Vector2(14.0, -26.0)]:
				_add_abiotic_gas_flame(root, "LakesChimaeraFlame", sampler, lfp.x, lfp.y, false, m_bruc, abiotic_flames, avoid_2d)
			if _seat_kit(root, sk_kit, "sk_serpentine_lodge#0", "SkLakesRelayLodge", -18.0, 42.0, 2.6, 1.0, sampler, m_serp, avoid_2d) != null:
				buildings_placed += 1
			if _spawn_floating_vessel(root, fb_vessels, "skByssusProa", "UpperLakeProa", -64.0, -6.0, 14.5, 0.4, 0.95, sampler, floating_vessels, avoid_2d) != null:
				vessels_placed += 1
			trade_anchor = Vector2(-6.0, 38.0)

		"steaming-seamounts/coast":
			# 1. 9 perched pillow-lava tide pools (`y in [+0.9, +1.8 m]`) that stay full even during `-5.8 m` tsunami drawdown!
			for pp: Vector3 in [
				Vector3(-24, -14, 4.2), Vector3(-8, -18, 4.8), Vector3(10, -16, 5.2), Vector3(26, -12, 4.4),
				Vector3(-16, -4, 3.8), Vector3(2, -6, 4.5), Vector3(18, -3, 4.0), Vector3(34, -18, 4.2), Vector3(-28, -22, 3.9),
			]:
				var py_t := maxf(0.85, float(sampler.call("terrain_h", pp.x, pp.y)))
				var p_ym := _min_footprint_terrain_y(sampler, pp.x, pp.y, pp.z * 1.15)
				var collar := MeshInstance3D.new()
				collar.name = "PillowLavaTidePool_%d" % perched_tide_pools
				collar.mesh = _build_rim_collar_mesh(pp.z * 0.68, pp.z, 0.62, maxf(1.8, py_t - p_ym + 1.2), 16, m_bas, 0.12)
				collar.position = Vector3(pp.x, py_t, pp.y)
				collar.set_meta("is_perched_tide_pool", true)
				root.add_child(collar)
				var wdisc := MeshInstance3D.new()
				wdisc.name = "PerchedTidePoolWater_%d" % perched_tide_pools
				wdisc.mesh = _build_disc_mesh(pp.z * 0.72, 16, water_pool_mat)
				wdisc.position = Vector3(pp.x, py_t + 0.46, pp.y)
				wdisc.set_meta("is_perched_tide_pool", true)
				root.add_child(wdisc)
				perched_tide_pools += 1
			# 2. 4 shallow offshore Lost-City vents exposed dramatically at `-5.8 m` tsunami drawdown!
			for sv: Vector3 in [Vector3(-18, -42, 8.5), Vector3(8, -46, 9.5), Vector3(28, -38, 7.8), Vector3(-36, -34, 8.0)]:
				_build_lost_city_brucite_stack(root, "SeamountShoalStack_%d" % brucite_stacks, sampler, sv.x, sv.y, 1.7, sv.z, m_bruc, true, avoid_2d)
				brucite_stacks += 1
			# 3. `55-62 C` warm geothermal `ash_brooder` nesting mounds at `(-46, 28)`
			for bm_i: int in range(7):
				var bma := float(bm_i) * TAU / 7.0 + 0.25
				var bmx := -46.0 + cos(bma) * (5.5 + 3.0 * float(bm_i % 2))
				var bmz := 28.0 + sin(bma) * (5.0 + 2.5 * float(bm_i % 2))
				var bmy := _min_footprint_terrain_y(sampler, bmx, bmz, 1.8)
				var mound := MeshInstance3D.new()
				mound.name = "AshBrooderNestMound_%d" % bm_i
				mound.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(2.8, 1.15, 2.6), 0.12, m_bas, 9860 + bm_i, 10, 6)
				mound.material_override = m_bas
				mound.position = Vector3(bmx, bmy - 0.18, bmz)
				mound.set_meta("is_brooder_mound", true)
				root.add_child(mound)
				if bm_i % 2 == 0:
					_add_steam_or_mist_emitter(root, "WarmSandSteam_%d" % bm_i, Vector3(bmx, bmy + 0.8, bmz), Color(0.90, 0.94, 0.96, 0.36), 10, 2.4, 1.2, 0.7, 2.0)
			# 4. `+70 m` golden palagonite tuff-ring tsunami refuge + hydrophone gong rig + offshore Surtseyan eruption plume!
			_spawn_trailside_prop(root, fb_gong, "fb_trench_hydrophone_tsunami_gong_rig", "SeamountTsunamiGongRig", 36.0, 68.0, 3.1, 1.0, sampler, false, 0.0, floating_vessels, avoid_2d)
			if _seat_kit(root, sk_kit, "sk_serpentine_lodge#0", "SkTuffRingRefugeLodge", 46.0, 78.0, 2.9, 1.0, sampler, m_palag, avoid_2d) != null:
				buildings_placed += 1
			_add_steam_or_mist_emitter(root, "OffshoreSurtseyanEruptionPlume", Vector3(-42.0, 2.0, -168.0), Color(0.86, 0.88, 0.90, 0.62), 34, 6.2, 11.5, 11.0, 24.0)
			# Rare Far-Inland Megatsunami-Stranded Ancient Ship Hulk (`182 m` inland at `(-84, 168)`, `+31.5 m` golden palagonite tuff apron, state 1!)
			AncientShipHulks.place_tsunami_inland_castaway_hulk(
				root, sampler, -84.0, 168.0, 4.71, 28.0, -0.20, 1, Vector2(0.0, -1.0),
				m_palag, {}, avoid_2d, "NaSeamountsInlandTsunamiHulk_State1"
			)
			trade_anchor = Vector2(-24.0, 20.0)

		"steaming-seamounts/caldera":
			# Resurgent blister islet `(0, -8)` & 6 yellow native-sulphur fumarole cones seated on gentle blister benches + caldera throat steam!
			for sf: Vector2 in [Vector2(-4, -11), Vector2(6, -6), Vector2(-9, -3), Vector2(8, -14), Vector2(0, -18), Vector2(-13, -10)]:
				var sfy := float(sampler.call("terrain_h", sf.x, sf.y))
				var sf_ym := _min_footprint_terrain_y(sampler, sf.x, sf.y, 2.8)
				var fcone := MeshInstance3D.new()
				fcone.name = "CalderaSulphurFumarole"
				fcone.mesh = _build_rim_collar_mesh(0.95, 2.35, 1.25, maxf(1.6, sfy - sf_ym + 0.9), 14, m_sulph, 0.12)
				fcone.position = Vector3(sf.x, sfy, sf.y)
				root.add_child(fcone)
				_add_steam_or_mist_emitter(root, "CalderaFumaroleSteam", Vector3(sf.x, sfy + 1.3, sf.y), Color(0.94, 0.94, 0.78, 0.54), 18, 3.4, 2.8, 0.8, 3.8)
				avoid_2d.append(Vector3(sf.x, sf.y, 4.5))
			_add_steam_or_mist_emitter(root, "CalderaThroatMist", Vector3(0.0, 1.2, 22.0), Color(0.84, 0.95, 0.94, 0.38), 24, 4.2, 1.6, 22.0, 9.5)
			if _seat_kit(root, et_kit, "et_block_hut#0", "CalderaRimWatchHut", -76.0, -76.0, 0.75, 0.95, sampler, m_palag, avoid_2d) != null:
				buildings_placed += 1
			trade_anchor = Vector2(-62.0, -60.0)

		"steaming-seamounts/laze-shoal":
			# 9 billowing white corrosive HCl + glass-shard `laze` plumes along the `z_front` quenching lava-delta bench!
			for li_z: int in range(9):
				var lx := -64.0 + float(li_z) * 15.5
				var lz := -14.0 + 11.0 * sin(lx * 0.042)
				_add_steam_or_mist_emitter(root, "CorrosiveHClLazePlume_%d" % li_z, Vector3(lx, 0.6, lz), Color(0.96, 0.97, 0.99, 0.64), 24, 4.0, 3.8, 3.2, 7.5)
			# 5 rootless littoral spatter cones on the vesicular basalt delta
			for spc: Vector3 in [Vector3(-48, -32, 4.8), Vector3(-18, -28, 5.4), Vector3(12, -30, 4.6), Vector3(-34, -52, 5.0), Vector3(4, -48, 4.4)]:
				var spy := float(sampler.call("terrain_h", spc.x, spc.y))
				var sp_ym := _min_footprint_terrain_y(sampler, spc.x, spc.y, spc.z * 1.2)
				var scone := MeshInstance3D.new()
				scone.name = "LittoralSpatterCone"
				scone.mesh = _build_rim_collar_mesh(spc.z * 0.42, spc.z, 2.8, maxf(1.8, spy - sp_ym + 1.2), 16, m_bas, 0.12)
				scone.position = Vector3(spc.x, spy, spc.y)
				root.add_child(scone)
				avoid_2d.append(Vector3(spc.x, spc.y, spc.z + 1.8))
			# 8 Lost-City brucitestack chimneys on the eastern serpentinite shoal `(72, 24)`
			for lbs: Vector3 in [
				Vector3(56, 14, 10.5), Vector3(68, 10, 12.5), Vector3(82, 18, 11.0), Vector3(62, 28, 13.5),
				Vector3(76, 32, 12.0), Vector3(88, 28, 9.5), Vector3(50, 26, 8.5), Vector3(70, 42, 10.0),
			]:
				_build_lost_city_brucite_stack(root, "LazeShoalBruciteStack_%d" % brucite_stacks, sampler, lbs.x, lbs.y, 1.8, lbs.z, m_bruc, (brucite_stacks % 2 == 0), avoid_2d)
				brucite_stacks += 1
			trade_anchor = Vector2(54.0, 20.0)

		"drownlands/shoal":
			# STRICTLY ZERO LAND COTTAGES! 9 Lost-City brucitestack chimneys + 3 perched `>= +0.36 m` pH 11.4 sinter pools!
			for dbs: Vector3 in [
				Vector3(-42, -24, 12.5), Vector3(-28, -18, 14.0), Vector3(24, -22, 15.5), Vector3(38, -18, 11.5),
				Vector3(-6, 22, 13.5), Vector3(12, 24, 12.0), Vector3(54, 20, 14.5), Vector3(-52, 18, 11.0), Vector3(4, -56, 13.0),
			]:
				_build_lost_city_brucite_stack(root, "ShoalBruciteStack_%d" % brucite_stacks, sampler, dbs.x, dbs.y, 1.9, dbs.z, m_bruc, (brucite_stacks % 2 == 0), avoid_2d)
				brucite_stacks += 1
			# 3 perched `pH 11.4` milky-blue sinter pools seated right on the `+1.15 m` shoreline brucite toes (`>= +0.36 m` above sea level)!
			for sk_c: Vector2 in [Vector2(-68.0, -36.0), Vector2(52.0, -40.0), Vector2(-22.0, 46.0)]:
				var dir_to_trench := (-sk_c).normalized()
				var d_lo := 10.0
				var d_hi := 48.0
				for _bs_s: int in range(12):
					var dm := 0.5 * (d_lo + d_hi)
					var cand := sk_c + dir_to_trench * dm
					if float(sampler.call("terrain_h", cand.x, cand.y)) > 1.15:
						d_lo = dm
					else:
						d_hi = dm
				var sp_pt := sk_c + dir_to_trench * (0.5 * (d_lo + d_hi))
				var spy2 := clampf(float(sampler.call("terrain_h", sp_pt.x, sp_pt.y)), 0.75, 1.85)
				var sp_ym2 := _min_footprint_terrain_y(sampler, sp_pt.x, sp_pt.y, 4.2)
				var scol := MeshInstance3D.new()
				scol.name = "ShoalPerchedSinterGour_%d" % sinter_pools_built
				scol.mesh = _build_rim_collar_mesh(2.7, 4.1, 0.54, maxf(1.8, spy2 - sp_ym2 + 1.1), 18, m_bruc, 0.09)
				scol.position = Vector3(sp_pt.x, spy2, sp_pt.y)
				root.add_child(scol)
				var p_y := spy2 + 0.42
				var sdisc := MeshInstance3D.new()
				sdisc.name = "ShoalPerchedSinterPool_%d" % sinter_pools_built
				sdisc.mesh = _build_disc_mesh(2.85, 18, water_pool_mat)
				sdisc.position = Vector3(sp_pt.x, p_y, sp_pt.y)
				sdisc.set_meta("is_sinter_pool", true)
				root.add_child(sdisc)
				sinter_pool_min_y = minf(sinter_pool_min_y, p_y)
				sinter_pools_built += 1
			# 5 Fleet-Born twin/triple-hull vessels moored directly over the `-84 m` Ark-Ward trench (`z ~ 0`)!
			for sfv: Array in [
				["arkBellScow", "ShoalArkBellScow", -18.0, 2.0, 0.35],
				["arkCisternHulk", "ShoalArkCisternHulk", 6.0, -2.0, -0.55],
				["arkHydroSkiff", "ShoalArkHydroSkiff", 26.0, 4.0, 0.95],
				["arkBarterLighter", "ShoalArkBarterLighter", -38.0, -3.0, 0.15],
				["skByssusProa", "ShoalByssusProa", 44.0, 2.0, -0.25],
			]:
				if _spawn_floating_vessel(root, fb_vessels, str(sfv[0]), str(sfv[1]), float(sfv[2]), float(sfv[3]), 0.0, float(sfv[4]), 1.0, sampler, floating_vessels, avoid_2d) != null:
					vessels_placed += 1
			# Cyclopean nephrite mooring rings, 260 Hz hydrophone buoy & tide gauge!
			for mr: Vector2 in [Vector2(-46.0, -20.0), Vector2(28.0, -22.0), Vector2(-12.0, 26.0), Vector2(56.0, 24.0)]:
				_spawn_trailside_prop(root, dw_props, "DW_CyclopeanNephriteMooringRing", "ShoalNephriteMooringRing", mr.x, mr.y, 0.6, 1.0, sampler, false, 0.0, floating_vessels, avoid_2d)
			_spawn_trailside_prop(root, dw_props, "DW_SubmergedHydrophoneBuoy", "Shoal260HzHydrophoneBuoy", -4.0, -8.0, 0.0, 1.0, sampler, true, 0.0, floating_vessels, avoid_2d)
			_spawn_trailside_prop(root, dw_props, "DW_DoubleDarkTideGaugePillar", "ShoalDrawdownTideGauge", -34.0, -16.0, 0.8, 1.0, sampler, false, 0.0, floating_vessels, avoid_2d)
			trade_anchor = Vector2(-58.0, -32.0)

		"drownlands/bar":
			# Rare Megatsunami-Castaway Broken-Backed Ancient Ship Hulk (`(42, -32)`, `+20.3 m` serpentinite boulder V-chevron crest, state 2!)
			AncientShipHulks.place_tsunami_inland_castaway_hulk(
				root, sampler, 42.0, -32.0, 2.36, 30.0, 0.18, 2, Vector2(-0.707, -0.707),
				m_serp, {}, avoid_2d, "NaDrownlandsInlandTsunamiHulk_State2"
			)
			# 44 imbricated angular 4-10 m megatsunami serpentinite & basalt megablocks armoring the V-chevron bar!
			for mb_i: int in range(44):
				var arm_b := (mb_i % 2 == 0)
				var bt := float(mb_i / 2) / 21.0
				var bx0 := lerpf(-16.0, 96.0 if arm_b else 90.0, bt) + (float(rng.next()) - 0.5) * 14.0
				var bz0 := lerpf(-4.0, 58.0 if arm_b else -66.0, bt) + (float(rng.next()) - 0.5) * 14.0
				if Vector2(bx0 + 14.0, bz0 + 4.0).length() < 16.0 or Vector2(bx0 - 10.0, bz0 - 10.0).length() < 12.0:
					continue
				if Vector2(bx0 - 42.0, bz0 + 32.0).length() < 18.5 or Vector2(bx0 - 20.0, bz0 + 14.0).length() < 12.0:
					continue
				var bsz := Vector3(4.2 + 4.5 * float(rng.next()), 2.8 + 3.4 * float(rng.next()), 3.8 + 4.0 * float(rng.next()))
				var b_ym := _min_footprint_terrain_y(sampler, bx0, bz0, maxf(bsz.x, bsz.z) * 0.6)
				var blk := MeshInstance3D.new()
				blk.name = "ChevronMegaboulder_%d" % mb_i
				var m_blk := m_serp if (mb_i % 3 != 0) else m_bas
				blk.mesh = OrganicLoft.build_bevelled_rock_mesh(bsz, 0.14, m_blk, 9910 + mb_i, 9, 6)
				blk.material_override = m_blk
				blk.position = Vector3(bx0, b_ym - 0.65, bz0)
				blk.rotation = Vector3(0.18 * (float(rng.next()) - 0.5), float(rng.next()) * TAU, -0.22)
				root.add_child(blk)
				avoid_2d.append(Vector3(bx0, bz0, maxf(bsz.x, bsz.z) * 0.55))
			# Knife-prowed `hk_prou_torre#0` tsunami inundation refuge keep + wave-splitter beacon + sacrificial 22%-Ni ash retort!
			if _seat_kit(root, hk_kit, "hk_prou_torre#0", "ProuTorreTsunamiRefugeKeep", -14.0, -4.0, 3.14, 1.0, sampler, m_serp, avoid_2d, 14.0) != null:
				buildings_placed += 1
			_spawn_trailside_prop(root, dw_props, "DW_ProuTorreWaveSplitterBeacon", "BarWaveSplitterBeacon", -28.0, -4.0, 3.14, 1.0, sampler, false, 0.0, floating_vessels, avoid_2d)
			_spawn_trailside_prop(root, dw_retort, "dw_sacrificial_nickel_ash_retort_rig", "SacrificialNickelAshRetort", 10.0, 10.0, 0.6, 1.0, sampler, false, 0.0, floating_vessels, avoid_2d)
			_add_steam_or_mist_emitter(root, "NickelAshRetortSmoke", Vector3(10.0, float(sampler.call("terrain_h", 10.0, 10.0)) + 3.4, 10.0), Color(0.76, 0.82, 0.80, 0.42), 14, 3.0, 1.8, 0.6, 2.4)
			_spawn_trailside_prop(root, dw_props, "DW_TealcoppiceCoppiceBoundaryPost", "BarCoppiceBoundaryPost", 18.0, 18.0, 0.4, 1.0, sampler, false, 0.0, floating_vessels, avoid_2d)
			for bfv: Array in [["arkBarterLighter", "BarLagoonLighter", 38.0, -6.0, 0.5], ["skByssusProa", "BarLagoonProa", 52.0, 6.0, -0.4]]:
				if _spawn_floating_vessel(root, fb_vessels, str(bfv[0]), str(bfv[1]), float(bfv[2]), float(bfv[3]), 0.0, float(bfv[4]), 1.0, sampler, floating_vessels, avoid_2d) != null:
					vessels_placed += 1
			trade_anchor = Vector2(2.0, 4.0)

		"drownlands/drowned":
			# STRICTLY ZERO LAND BUILDINGS & ZERO ULTRAMAFICS!
			# Build 148 mineralized bone-white `snaggrove` drowned trunks + `<= +1.8 m` nacreous `visoroyster` collars!
			var snag_mesh := _build_snaggrove_trunk_mesh(mats.get("snag", m_bruc) as Material)
			var oys_mesh := _build_rim_collar_mesh(0.44, 1.04, 0.46, 1.75, 14, mats.get("oyster", m_bruc) as Material, 0.16)
			var snag_xfs: Array[Transform3D] = []
			var oys_xfs: Array[Transform3D] = []
			var s_tries := 0
			while snag_xfs.size() < 148 and s_tries < 1100:
				s_tries += 1
				var sx0 := (float(rng.next()) * 2.0 - 1.0) * 145.0
				var sz0 := (float(rng.next()) * 2.0 - 1.0) * 135.0
				# Keep mooring channel around vessels clear
				if Vector2(sx0 - 6.0, sz0 - 4.0).length() < 22.0:
					continue
				var sy0 := float(sampler.call("terrain_h", sx0, sz0))
				var sw0 := float(sampler.call("water_h", sx0, sz0))
				if sw0 < -1e8 or sy0 > -0.35 or sy0 < -4.5:
					continue
				var ssc := 0.72 + 0.78 * float(rng.next())
				var syaw := float(rng.next()) * TAU
				snag_xfs.append(Transform3D(Basis.IDENTITY.rotated(Vector3.UP, syaw).scaled(Vector3(ssc, ssc * (0.85 + 0.45 * float(rng.next())), ssc)), Vector3(sx0, sy0 - 0.55, sz0)))
				# Collar straddling the `0.0 m` waterline (`oy in [+0.16, +0.50 m]`, skirt down to `-1.3 m`, top `<= +1.05 m <= +1.80 m` notch!)
				var osc := clampf(ssc * 0.92, 0.65, 1.15)
				var oy := 0.16 + 0.34 * float(rng.next())
				oyster_max_y = maxf(oyster_max_y, oy + 0.46 * osc)
				oys_xfs.append(Transform3D(Basis.IDENTITY.rotated(Vector3.UP, syaw).scaled(Vector3.ONE * osc), Vector3(sx0, oy, sz0)))
			if not snag_xfs.is_empty():
				var smm := MultiMesh.new()
				smm.transform_format = MultiMesh.TRANSFORM_3D
				smm.mesh = snag_mesh
				smm.instance_count = snag_xfs.size()
				for i_s: int in range(snag_xfs.size()):
					smm.set_instance_transform(i_s, snag_xfs[i_s])
				var smmi := MultiMeshInstance3D.new()
				smmi.name = "MineralizedSnaggroveForest"
				smmi.multimesh = smm
				smmi.set_meta("is_snaggrove", true)
				root.add_child(smmi)
				snaggrove_trunks = snag_xfs.size()

				var omm := MultiMesh.new()
				omm.transform_format = MultiMesh.TRANSFORM_3D
				omm.mesh = oys_mesh
				omm.instance_count = oys_xfs.size()
				for i_o: int in range(oys_xfs.size()):
					omm.set_instance_transform(i_o, oys_xfs[i_o])
				var ommi := MultiMeshInstance3D.new()
				ommi.name = "VisorOysterIntertidalCollars"
				ommi.multimesh = omm
				ommi.set_meta("is_visoroyster", true)
				root.add_child(ommi)
			# 3 driftwood harvest booms + 4 moored Fleet-Born vessels (`0` land buildings!)
			for dbp: Vector2 in [Vector2(-18.0, 14.0), Vector2(24.0, -14.0), Vector2(-28.0, -22.0)]:
				_spawn_trailside_prop(root, dw_props, "DW_DriftwoodHarvestBoom", "SnaggroveDriftwoodBoom", dbp.x, dbp.y, 0.5, 1.0, sampler, true, 0.0, floating_vessels, avoid_2d)
			_spawn_trailside_prop(root, dw_props, "DW_UnshackledBrokenChainMarker", "DrownedUnshackledMarker", 68.0, -30.0, -0.8, 1.0, sampler, false, 0.0, floating_vessels, avoid_2d)
			for dfv: Array in [
				["arkBellScow", "DrownedArkBellScow", 4.0, 2.0, 0.65],
				["arkBarterLighter", "DrownedArkBarterLighter", 16.0, 10.0, -0.35],
				["arkCisternHulk", "DrownedArkCisternHulk", -6.0, -8.0, 1.25],
				["arkHydroSkiff", "DrownedArkHydroSkiff", 14.0, -4.0, 0.15],
			]:
				if _spawn_floating_vessel(root, fb_vessels, str(dfv[0]), str(dfv[1]), float(dfv[2]), float(dfv[3]), 0.0, float(dfv[4]), 1.0, sampler, floating_vessels, avoid_2d) != null:
					vessels_placed += 1
			trade_anchor = Vector2(64.0, -24.0)

		"drownlands/skerry":
			# STRICTLY ZERO LAND COTTAGES! Carved `+48.0 m` megatsunami trimline cairn ring + moored whaler cove!
			for ci_t: int in range(8):
				var ca_t := -2.6 + float(ci_t) * 0.36
				# Search radial distance from `(16, -12)` where `terrain_h == +48.0 m`!
				var r_lo := 30.0
				var r_hi := 145.0
				for _bs: int in range(12):
					var rm := 0.5 * (r_lo + r_hi)
					var th_m := float(sampler.call("terrain_h", 16.0 + cos(ca_t) * rm, -12.0 + sin(ca_t) * rm))
					if th_m > 48.0:
						r_lo = rm
					else:
						r_hi = rm
				var r48 := 0.5 * (r_lo + r_hi)
				var cx48 := 16.0 + cos(ca_t) * r48
				var cz48 := -12.0 + sin(ca_t) * r48
				var cy48 := _min_footprint_terrain_y(sampler, cx48, cz48, 1.4)
				var cairn := MeshInstance3D.new()
				cairn.name = "Trimline48mMarkerCairn_%d" % ci_t
				cairn.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.9, 2.8, 1.7), 0.10, m_bruc, 9950 + ci_t, 9, 6)
				cairn.material_override = m_bruc
				cairn.position = Vector3(cx48, cy48 - 0.35, cz48)
				cairn.set_meta("is_trimline_cairn", true)
				root.add_child(cairn)
				avoid_2d.append(Vector3(cx48, cz48, 3.5))
			_spawn_trailside_prop(root, dw_props, "DW_DoubleDarkTideGaugePillar", "SkerryTrimlineGauge", -66.0, 22.0, 0.9, 1.0, sampler, false, 0.0, floating_vessels, avoid_2d)
			_spawn_trailside_prop(root, dw_props, "DW_CyclopeanNephriteMooringRing", "SkerryWhalerMooring", -68.0, 32.0, 0.5, 1.0, sampler, false, 0.0, floating_vessels, avoid_2d)
			for kfv: Array in [["arkBellScow", "SkerryWhalerScow", -84.0, 38.0, 0.7], ["arkHydroSkiff", "SkerryWhalerSkiff", -76.0, 44.0, -0.3]]:
				if _spawn_floating_vessel(root, fb_vessels, str(kfv[0]), str(kfv[1]), float(kfv[2]), float(kfv[3]), 0.0, float(kfv[4]), 1.0, sampler, floating_vessels, avoid_2d) != null:
					vessels_placed += 1
			trade_anchor = Vector2(-58.0, 18.0)

		"arcflow/klint":
			# 55.0 m 3-curtain undercut *kukersite* horseshoe waterfall (`z_lip ~ -38..-24` -> `+3.6 m` plunge pool!)
			for w_c: Array in [
				["KlintMainHorseshoeFalls", Vector3(0.0, 58.6, -37.2), Vector2(0.0, 1.0), 16.5, 55.2, 7.5],
				["KlintWestWingFalls", Vector3(-16.0, 58.6, -32.2), Vector2(0.32, 0.95), 9.5, 55.2, 6.2],
				["KlintEastWingFalls", Vector3(16.0, 58.6, -32.2), Vector2(-0.32, 0.95), 9.5, 55.2, 6.2],
			]:
				_add_waterfall_curtain(root, str(w_c[0]), w_c[1] as Vector3, w_c[2] as Vector2, float(w_c[3]), float(w_c[4]), float(w_c[5]), Vector3(0.88, 0.95, 0.97))
				waterfalls_built += 1
			_add_steam_or_mist_emitter(root, "KlintPlungeMistCenter", Vector3(0.0, 5.2, -26.0), Color(0.92, 0.96, 0.99, 0.50), 26, 3.6, 2.6, 9.5, 8.5)
			# Kulaneva *Karum* Free-Town (`mill_bridge`, `crane_quay`, `kura_granary`, `amber_press`) + moored river cog & barge!
			for kb: Array in [
				["kl_karum_mill_bridge#0", "KlKarumMillBridge", 0.0, -54.0, 0.0],
				["kl_karum_crane_quay#0", "KlKarumCraneQuay", 32.0, 24.0, -1.55],
				["kl_karum_kura_granary#0", "KlKarumKuraGranary", 48.0, 20.0, -1.55],
				["kl_karum_amber_press#0", "KlKarumAmberPress", -28.0, 30.0, 1.45],
			]:
				if _seat_kit(root, kl_kit, str(kb[0]), str(kb[1]), float(kb[2]), float(kb[3]), float(kb[4]), 1.0, sampler, m_tufa, avoid_2d, 13.0) != null:
					buildings_placed += 1
			for kv: Array in [["kl_karum_river_cog", "KlintKarumRiverCog", 4.0, 32.0, 3.55, 0.15], ["kl_suudme_treaty_barge", "KlintTreatyBarge", -4.0, 52.0, 3.55, -0.10]]:
				if _spawn_floating_vessel(root, kl_vessels, str(kv[0]), str(kv[1]), float(kv[2]), float(kv[3]), float(kv[4]), float(kv[5]), 1.0, sampler, floating_vessels, avoid_2d, 0.35) != null:
					vessels_placed += 1
			trade_anchor = Vector2(24.0, 16.0)

		"arcflow/koski":
			# 3-step Bushveld zebra-cumulate whitewater *koski* cataract + 4 `Hiidenkirnu` amber potholes!
			for ks_c: Array in [
				["KoskiUpperCataract", Vector3(-54.0, 113.8, -1.5), 21.0, 7.8],
				["KoskiMiddleCataract", Vector3(-7.0, 105.8, 1.5), 21.0, 7.8],
				["KoskiLowerCataract", Vector3(41.0, 97.6, -1.0), 21.0, 6.2],
			]:
				_add_waterfall_curtain(root, str(ks_c[0]), ks_c[1] as Vector3, Vector2(1.0, 0.0), float(ks_c[2]), float(ks_c[3]), 4.8, Vector3(0.90, 0.95, 0.98))
				var lp_v := ks_c[1] as Vector3
				_add_steam_or_mist_emitter(root, str(ks_c[0]) + "_Spray", Vector3(lp_v.x + 4.0, lp_v.y - float(ks_c[3]) + 1.0, lp_v.z), Color(0.92, 0.96, 0.99, 0.44), 16, 2.4, 1.8, 4.5, 4.2)
				waterfalls_built += 1
			# 4 cylindrical wave-drilled `Hiidenkirnu` giant's-kettle potholes trapping golden `merevaik` amber nodules!
			var m_amb := mats.get("amber_gold", m_palag) as Material
			for hk_p: Vector3 in [Vector3(-32.0, -17.0, 2.4), Vector3(-2.0, 18.0, 2.7), Vector3(18.0, -18.0, 2.5), Vector3(48.0, 17.0, 2.2)]:
				var hky := float(sampler.call("terrain_h", hk_p.x, hk_p.y))
				var hk_ym := _min_footprint_terrain_y(sampler, hk_p.x, hk_p.y, hk_p.z * 1.25)
				var kettle := MeshInstance3D.new()
				kettle.name = "HiidenkirnuAmberPothole"
				kettle.mesh = _build_rim_collar_mesh(hk_p.z * 0.65, hk_p.z, 0.65, maxf(1.8, hky - hk_ym + 1.1), 18, m_cum, 0.04)
				kettle.position = Vector3(hk_p.x, hky, hk_p.y)
				kettle.set_meta("is_hiidenkirnu", true)
				root.add_child(kettle)
				var kw := MeshInstance3D.new()
				kw.mesh = _build_disc_mesh(hk_p.z * 0.68, 16, water_pool_mat)
				kw.position = Vector3(hk_p.x, hky + 0.42, hk_p.y)
				root.add_child(kw)
				for an_i: int in range(3):
					var ana := float(an_i) * TAU / 3.0 + 0.4
					var amb := MeshInstance3D.new()
					amb.name = "MerevaikAmberNodule_%d" % an_i
					amb.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.55, 0.38, 0.46), 0.06, m_amb, 9970 + an_i, 8, 5)
					amb.material_override = m_amb
					amb.position = Vector3(hk_p.x + cos(ana) * hk_p.z * 0.38, hky + 0.22, hk_p.y + sin(ana) * hk_p.z * 0.38)
					root.add_child(amb)
			# Kulaneva *Sampo* hydro-forge, bell foundry & amber press
			for ksb: Array in [
				["kl_ikki_hydro_forge#0", "KlSampoHydroForge", -20.0, -28.0, 0.0],
				["kl_ikki_bell_foundry#0", "KlKoskiBellFoundry", 14.0, -34.0, 0.1],
				["kl_karum_amber_press#0", "KlKoskiAmberPress", -46.0, -32.0, 0.2],
			]:
				if _seat_kit(root, kl_kit, str(ksb[0]), str(ksb[1]), float(ksb[2]), float(ksb[3]), float(ksb[4]), 1.0, sampler, m_cum, avoid_2d, 13.0) != null:
					buildings_placed += 1
			trade_anchor = Vector2(30.0, -24.0)

		"arcflow/seep":
			# 6-tread chalk-white pH 11.5 cerulean travertine gour cascade + 4 abiotic *Jumala-Tuli* pale-blue H2/CH4 cold-flames!
			for ti: int in range(6):
				var tz_g := lerpf(-18.0, 34.0, float(ti) / 5.0)
				var tx_g := 1.0 + 4.5 * sin(float(ti) * 1.1)
				var ty_g := float(sampler.call("terrain_h", tx_g, tz_g))
				var t_ym := _min_footprint_terrain_y(sampler, tx_g, tz_g, 7.2)
				var tg := MeshInstance3D.new()
				tg.name = "SeepCeruleanTufaGour_%d" % ti
				tg.mesh = _build_rim_collar_mesh(4.8, 6.8, 0.68, maxf(2.0, ty_g - t_ym + 1.2), 20, m_tufa, 0.08)
				tg.position = Vector3(tx_g, ty_g, tz_g)
				root.add_child(tg)
				var tp := MeshInstance3D.new()
				tp.name = "SeepCeruleanPool_%d" % ti
				tp.mesh = _build_disc_mesh(4.45, 20, water_pool_mat)
				tp.position = Vector3(tx_g, ty_g + 0.50, tz_g)
				root.add_child(tp)
				sinter_pools_built += 1
			for jfp: Vector2 in [Vector2(-20.0, -14.0), Vector2(18.0, -12.0), Vector2(-14.0, 10.0), Vector2(22.0, 14.0)]:
				_add_abiotic_gas_flame(root, "JumalaTuliColdFlame", sampler, jfp.x, jfp.y, true, m_tufa, abiotic_flames, avoid_2d)
			for spb: Array in [
				["kl_ikki_covenant_citadel#0", "KlIkkiCovenantCitadel", -46.0, 24.0, 1.35],
				["kl_ikki_covered_weir#0", "KlIkkiCoveredWeir", 38.0, 20.0, -1.45],
				["kl_ikki_brotherhood_hall#0", "KlIkkiBrotherhoodHall", -52.0, -2.0, 1.55],
			]:
				if _seat_kit(root, kl_kit, str(spb[0]), str(spb[1]), float(spb[2]), float(spb[3]), float(spb[4]), 1.0, sampler, m_tufa, avoid_2d, 14.0) != null:
					buildings_placed += 1
			trade_anchor = Vector2(-28.0, 32.0)

		"arcflow/neva":
			# Discoidal rust-metallic `raha-maak` Fe-Ni penny-ore concretion beds + sawmill, trestle cottage & treaty barge!
			var m_ore := mats.get("bogore", m_lat) as Material
			for op: Vector2 in [Vector2(-10.0, -12.0), Vector2(-28.0, 10.0), Vector2(12.0, -14.0), Vector2(30.0, 8.0), Vector2(-24.0, -38.0), Vector2(-38.0, -48.0)]:
				var opy := _min_footprint_terrain_y(sampler, op.x, op.y, 2.2)
				var ore_m := MeshInstance3D.new()
				ore_m.name = "RahaMaakPennyOreConcretion"
				ore_m.mesh = _build_rim_collar_mesh(0.6, 2.2, 0.34, 1.2, 14, m_ore, 0.14)
				ore_m.position = Vector3(op.x, opy, op.y)
				ore_m.set_meta("is_penny_ore", true)
				root.add_child(ore_m)
			for nvb: Array in [
				["kl_ikki_timber_sawmill#0", "KlNevaTimberSawmill", 42.0, 8.0, -1.8],
				["kl_karum_trestle_cottage#0", "KlNevaTrestleCottage", 56.0, -8.0, -2.1],
			]:
				if _seat_kit(root, kl_kit, str(nvb[0]), str(nvb[1]), float(nvb[2]), float(nvb[3]), float(nvb[4]), 1.0, sampler, m_serp, avoid_2d, 12.0) != null:
					buildings_placed += 1
			if _spawn_floating_vessel(root, kl_vessels, "kl_suudme_treaty_barge", "NevaOreTreatyBarge", 4.0, -6.0, 48.25, 0.22, 0.95, sampler, floating_vessels, avoid_2d, 0.32) != null:
				vessels_placed += 1
			trade_anchor = Vector2(26.0, 14.0)

		"arcflow/auger":
			# 1. Monumental 28 m 3-legged Ancient `ecof_soil_auger` Terra-Doser Rig at `(64.0, -28.0)` with rotating helical bit!
			auger_bit = _build_ancient_soil_auger_rig(root, sampler, mats, avoid_2d)
			# 2. 36 petrified bone-white chitinous Carnelian skeletons scattered across the sterile 68 m Orbital Bleach-Swath!
			var m_bleach := mats.get("ancient_ceramic", m_bruc) as Material
			var skel_placed := 0
			var sk_tries := 0
			while skel_placed < 36 and sk_tries < 400:
				sk_tries += 1
				var bx2 := (float(rng.next()) * 2.0 - 1.0) * 165.0
				var bz2 := (float(rng.next()) * 2.0 - 1.0) * 165.0
				if NaSharedFlora.bleach_swath_dist(bx2, bz2) > 29.0:
					continue
				if Vector2(bx2, bz2).distance_to(NaSharedFlora.AUGER_CENTER) < NaSharedFlora.AUGER_OASIS_R + 4.0:
					continue
				var by2 := _min_footprint_terrain_y(sampler, bx2, bz2, 1.4)
				var skel := OrganicLoft.loft_organic_body([
					[Vector3(0, -0.6, 0), 0.55, 0.6, 0.50, Color.WHITE, Color.WHITE],
					[Vector3(0.25, 1.2, 0), 0.36, 0.9, 0.34, Color.WHITE, Color.WHITE],
					[Vector3(0.55, 2.8 + 1.8 * float(rng.next()), 0.15), 0.16, 0.5, 0.15, Color.WHITE, Color.WHITE],
				], m_bleach, 7, 1)
				skel.name = "PetrifiedCarnelianSkeleton_%d" % skel_placed
				skel.position = Vector3(bx2, by2, bz2)
				skel.rotation = Vector3(0.35, float(rng.next()) * TAU, 0.25)
				skel.set_meta("is_petrified_skeleton", true)
				root.add_child(skel)
				skel_placed += 1
			# 3. Kulaneva `kl_karum_watch_frustum#0` observation tower outside the bleach-swath!
			if _seat_kit(root, kl_kit, "kl_karum_watch_frustum#0", "KlAugerWatchFrustum", -48.0, 52.0, -0.65, 1.0, sampler, m_serp, avoid_2d, 13.0) != null:
				buildings_placed += 1
			trade_anchor = Vector2(36.0, -40.0)

	var trade_placed := _spawn_trade_and_stele(root, biome_id, station_id, trade_anchor.x, trade_anchor.y, sampler, mats, avoid_2d)

	return {
		"buildings_placed": buildings_placed,
		"vessels_placed": vessels_placed,
		"brucite_stacks": brucite_stacks,
		"waterfalls_built": waterfalls_built,
		"sinter_pools_built": sinter_pools_built,
		"sinter_pool_min_y": sinter_pool_min_y,
		"snaggrove_trunks": snaggrove_trunks,
		"oyster_max_y": oyster_max_y,
		"perched_tide_pools": perched_tide_pools,
		"trade_goods_placed": trade_placed,
		"abiotic_flames": abiotic_flames,
		"floating_vessels": floating_vessels,
		"auger_bit": auger_bit,
	}


static func _build_snaggrove_trunk_mesh(snag_mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c0 := Color(0.84, 0.85, 0.82)
	var c1 := Color(0.95, 0.95, 0.93)
	NaSharedFlora.add_tube(
		st,
		[Vector3(0, -0.8, 0), Vector3(0.12, 3.8, -0.08), Vector3(-0.16, 8.6, 0.14), Vector3(0.10, 13.2, -0.05)],
		[0.64, 0.44, 0.30, 0.11],
		[c0, c1, c1, c1],
		8
	)
	for sb: int in range(3):
		var sa := float(sb) * 2.15 + 0.4
		var sy := 5.8 + float(sb) * 2.2
		var p0 := Vector3(0, sy, 0)
		var p1 := p0 + Vector3(cos(sa) * 2.1, 1.35, sin(sa) * 2.1)
		NaSharedFlora.add_tube(st, [p0, p1], [0.20, 0.05], [c1, c1], 5)
	var m := st.commit()
	if m.get_surface_count() > 0 and snag_mat != null:
		m.surface_set_material(0, snag_mat)
	return m
