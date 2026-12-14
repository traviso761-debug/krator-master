extends RefCounted
## Dedicated Clivobredos Multi-Zone 1K-PBR Ground Shader Binder, Night-Dimmed `Uelos` Water,
## Diurnal `+1,250 m` Cloud-Sea Deck & 3D Micro-Relief Groundcover Pass (`godot/clivobredos/cb_ground_pass.gd`).
##
## Enforces:
##   - 6 verified hydrated 1K (`albedo + normal + roughness`) PBR sets on `Terrain` & `FarTerrain`
##   - Night-dimmed (`1.0 - 0.90 * night_k`, `0` emissive) C2-quintic rippled Beer-Lambert `uelos` / sump / stream water
##   - Diurnal `+1,250 m` Cloud-Sea Deck (`y = 1250.0 - 60.0 + 120.0 * BreathStates.lung_deck_k(hour)`, `0` emissive)
##   - 5 chamfer-bevelled & organic 3D micro-relief MultiMeshes (`megabreccia_clast`, `shed_husk_shard`,
##     `sloughed_skin_sheet`, `moss_hummock`, `cassiterite_cobble`)

const KRand := preload("res://tests/rand/krand.gd")
const BreathStates := preload("res://krator/hazard/states/breath.gd")
const CLIVOBREDOS_GROUND_SHADER := preload("res://shaders/clivobredos_ground.gdshader")

const STATION_MODES: Dictionary = {
	"mouths": 0,
	"bells": 1,
	"stair": 2,
	"husks": 3,
	"mariobredos": 4,
	"tin-flume": 5,
}

var _tex_sets: Dictionary = {}
var _detail_mats: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _water_shader: Shader = null
var _cloud_deck_shader: Shader = null
var _active_water_mat: ShaderMaterial = null
var _active_cloud_deck: MeshInstance3D = null
var _active_cloud_mat: ShaderMaterial = null


func ensure_resources(repo_root: String, tex_fn: Callable) -> void:
	if not _tex_sets.is_empty():
		return
	var lib := repo_root + "/core/materials/library/"
	for pair: Array in [
		["rock", "rock.megabreccia"],
		["ledge", "rock.lichen.ledges"],
		["moss", "bark.mossy"],
		["peat", "bark.coir"],
		["wet", "rock.wet.dark"],
		["scree", "rock.rubble.sturzstrom"],
		["husk", "bark.paperbark"],
		["cord", "bark.cord.braided"],
	]:
		var key := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[key] = {
			"alb": tex_fn.call(dir + "/albedo.jpg", "albedo") as Texture2D,
			"nrm": tex_fn.call(dir + "/normal.jpg", "normal") as Texture2D,
			"rgh": tex_fn.call(dir + "/roughness.png", "data") as Texture2D,
		}

	_detail_mats["megabreccia_clast"] = _make_pbr_mat("rock", Color(0.46, 0.44, 0.41), 0.88, Vector3(0.45, 0.45, 0.45))
	_detail_mats["shed_husk_shard"] = _make_pbr_mat("husk", Color(0.82, 0.78, 0.68), 0.92, Vector3(0.85, 0.85, 0.85))
	_detail_mats["sloughed_skin_sheet"] = _make_pbr_mat("cord", Color(0.62, 0.46, 0.36), 0.86, Vector3(1.10, 1.10, 1.10))
	_detail_mats["moss_hummock"] = _make_pbr_mat("moss", Color(0.24, 0.45, 0.16), 0.92, Vector3(0.65, 0.65, 0.65))
	_detail_mats["cassiterite_cobble"] = _make_pbr_mat("wet", Color(0.24, 0.24, 0.26), 0.74, Vector3(0.75, 0.75, 0.75))

	_detail_meshes["megabreccia_clast"] = _build_bevelled_clast_mesh(Vector3(0.96, 0.24, 0.74), 0.22, 0.11, _detail_mats["megabreccia_clast"], 101)
	_detail_meshes["shed_husk_shard"] = _build_curled_husk_shard_mesh(1.15, 0.58, _detail_mats["shed_husk_shard"], 209)
	_detail_meshes["sloughed_skin_sheet"] = _build_curled_husk_shard_mesh(0.82, 0.42, _detail_mats["sloughed_skin_sheet"], 313)
	_detail_meshes["moss_hummock"] = _build_hummock_cushion_mesh(0.88, 0.28, _detail_mats["moss_hummock"], 419)
	_detail_meshes["cassiterite_cobble"] = _build_bevelled_clast_mesh(Vector3(0.48, 0.19, 0.38), 0.28, 0.12, _detail_mats["cassiterite_cobble"], 523)


func _make_pbr_mat(set_key: String, tint: Color, rough_k: float, uv_sc: Vector3) -> StandardMaterial3D:
	var ts: Dictionary = _tex_sets[set_key]
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.albedo_texture = ts["alb"] as Texture2D
	if ts["nrm"] != null:
		m.normal_enabled = true
		m.normal_texture = ts["nrm"] as Texture2D
		m.normal_scale = 1.0
	if ts["rgh"] != null:
		m.roughness_texture = ts["rgh"] as Texture2D
	m.roughness = rough_k
	m.metallic = 0.0
	m.metallic_specular = 0.14
	m.emission_enabled = false
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = uv_sc
	return m


func apply_ground_shader(
	station_id: String,
	world_root: Node3D,
	far_root: Node3D,
	sampler: RefCounted
) -> Dictionary:
	var mode := int(STATION_MODES.get(station_id, 0))
	var upgraded := 0

	# 1. Core `Terrain` mesh (`2.0 m` grid)
	var gnode: Node3D = world_root.get_meta("ground") as Node3D if (world_root != null and world_root.has_meta("ground")) else null
	var t_mi: MeshInstance3D = gnode as MeshInstance3D if gnode is MeshInstance3D else (gnode.get_node_or_null("Terrain") as MeshInstance3D if gnode != null else null)
	if t_mi != null:
		var prev_mat := t_mi.material_override as ShaderMaterial
		if prev_mat == null and t_mi.mesh != null and t_mi.mesh.get_surface_count() > 0:
			prev_mat = t_mi.mesh.surface_get_material(0) as ShaderMaterial
		t_mi.material_override = _build_clivobredos_ground_material(mode, prev_mat, sampler, false)
		upgraded += 1

	# 2. Outer `FarTerrain` mesh (`32.0 m` collar + horizon)
	if far_root != null:
		var f_mi := far_root.get_node_or_null("FarTerrain") as MeshInstance3D
		if f_mi != null:
			var prev_f := f_mi.material_override as ShaderMaterial
			if prev_f == null and f_mi.mesh != null and f_mi.mesh.get_surface_count() > 0:
				prev_f = f_mi.mesh.surface_get_material(0) as ShaderMaterial
			f_mi.material_override = _build_clivobredos_ground_material(mode, prev_f, sampler, true)
			upgraded += 1

	# 3. Night-dimmed (`1.0 - 0.90 * night_k`, 0 emissive) rippled `uelos` condensate wells, sump pools & Gowld Bruk stream
	_active_water_mat = _build_clivobredos_water_material(station_id)
	if gnode != null:
		var w_mi := gnode.get_node_or_null("Water") as MeshInstance3D
		if w_mi != null:
			w_mi.material_override = _active_water_mat
			# On `tin-flume`, replace the discrete 2 m grid cell quads with our continuous smooth `GowldBrukStreamSheet`!
			w_mi.visible = (station_id != "tin-flume")
	if world_root != null:
		for w_path_str: String in ["Water", "PageFrame/Water"]:
			var w_holder := world_root.get_node_or_null(w_path_str)
			if w_holder == null:
				continue
			for ch_w: Node in w_holder.get_children():
				var mi_w := ch_w as MeshInstance3D
				if mi_w == null or not mi_w.has_meta("krator"):
					continue
				var km: Dictionary = mi_w.get_meta("krator")
				if str(km.get("kind", "")) != "fall" and not bool(km.get("bed", false)):
					mi_w.material_override = _active_water_mat
	if far_root != null:
		var fw_mi := far_root.get_node_or_null("FarWater") as MeshInstance3D
		if fw_mi != null:
			fw_mi.material_override = _active_water_mat

	return {"ground_surfaces_upgraded": upgraded, "station_mode": mode}


func build_smooth_stream_sheet(parent: Node3D, station_id: String, sampler: RefCounted) -> MeshInstance3D:
	if parent == null or sampler == null or station_id != "tin-flume" or _active_water_mat == null:
		return null
	# Continuous subdivided stream ribbon following `st_x = -22.0 + 16.0 * sin(z * 0.015)` (`z = -318..+54`)
	# so the water shoreline follows the continuous interpolated gravel bank with zero 2 m grid steps!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nz := 148
	var nx := 16
	var z0 := -318.0
	var z1 := 52.0
	var half_w := 14.5
	var grid: Array = []
	for iz: int in range(nz + 1):
		var uz := float(iz) / float(nz)
		var pz := lerpf(z0, z1, uz)
		var cx := -22.0 + 16.0 * sin(pz * 0.015)
		var wy := float(sampler.call("water_h", cx, pz))
		var ty_c := float(sampler.call("terrain_h", cx, pz))
		if wy < ty_c - 0.5:
			wy = ty_c + 0.42
		var row: Array[Vector3] = []
		for ix: int in range(nx + 1):
			var ux := (float(ix) / float(nx) - 0.5) * 2.0
			row.append(Vector3(cx + ux * half_w, wy, pz))
		grid.append(row)

	var up := Vector3.UP
	for iz2: int in range(nz):
		for ix2: int in range(nx):
			var p00: Vector3 = grid[iz2][ix2]
			var p10: Vector3 = grid[iz2][ix2 + 1]
			var p01: Vector3 = grid[iz2 + 1][ix2]
			var p11: Vector3 = grid[iz2 + 1][ix2 + 1]
			st.set_normal(up); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p00)
			st.set_normal(up); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p10)
			st.set_normal(up); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p01)
			st.set_normal(up); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p10)
			st.set_normal(up); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p11)
			st.set_normal(up); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p01)

	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "GowldBrukSmoothStreamSheet"
	mi.mesh = st.commit()
	mi.material_override = _active_water_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func build_cloud_sea_deck(parent: Node3D, station_id: String, hour: float, night_k: float) -> MeshInstance3D:
	_active_cloud_deck = null
	_active_cloud_mat = null
	if parent == null or station_id in ["bells", "tin-flume"]:
		# `bells` (+529 m) and `tin-flume` (+740 m) sit beneath the +1,250 m cloud-sea ceiling;
		# rim & mid-scarp stations (`mouths`, `mariobredos`, `husks`, `stair`) look down onto the billowing cloud ocean!
		return null

	if _cloud_deck_shader == null:
		_cloud_deck_shader = Shader.new()
		_cloud_deck_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform float night_k = 0.0;
uniform vec3 day_top_col = vec3(0.76, 0.80, 0.84);
uniform vec3 day_trough_col = vec3(0.42, 0.47, 0.54);

varying vec3 v_wp;
varying float v_billow;

float cd_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float cd_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(cd_hash(i), cd_hash(i + vec2(1.0, 0.0)), u.x),
		mix(cd_hash(i + vec2(0.0, 1.0)), cd_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float cd_fbm(vec2 p) {
	return 0.54 * cd_vn(p) + 0.30 * cd_vn(p * 2.13 + 4.7) + 0.16 * cd_vn(p * 4.37 - 2.1);
}

void vertex() {
	vec3 wp0 = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * 0.035;
	float b = cd_fbm(wp0.xz * 0.0028 + vec2(t * 0.62, t * 0.78));
	v_billow = b;
	VERTEX.y += (b - 0.5) * 44.0;
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float raw_d = texture(depth_tex, SCREEN_UV).r;
	vec4 ndc = vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
	vec4 view_bg = INV_PROJECTION_MATRIX * ndc;
	view_bg.xyz /= max(abs(view_bg.w), 1e-6);
	float contact_d = max(0.0, (-view_bg.z) - (-VERTEX.z));

	float edge_fade = 1.0 - smoothstep(1550.0, 2220.0, length(v_wp.xz));
	float shore_soft = smoothstep(0.0, 28.0, contact_d);
	float fine = cd_fbm(v_wp.xz * 0.011 + vec2(TIME * 0.02, 1.3));
	float crest = clamp(v_billow * 0.68 + fine * 0.32, 0.0, 1.0);

	// Strictly zero emissive & night-dimmed (`1.0 - 0.88 * night_k`) so the cloud deck NEVER glows against night sky!
	float dim = 1.0 - 0.88 * clamp(night_k, 0.0, 1.0);
	ALBEDO = mix(day_trough_col, day_top_col, smoothstep(0.28, 0.78, crest)) * dim;
	ROUGHNESS = 0.96;
	METALLIC = 0.0;
	SPECULAR = 0.04;
	ALPHA = clamp(0.84 * shore_soft * edge_fade * (0.65 + 0.35 * crest), 0.0, 0.90);
}
"""
	var pm := PlaneMesh.new()
	pm.size = Vector2(4400.0, 4400.0)
	pm.subdivide_width = 72
	pm.subdivide_depth = 72

	var cm := ShaderMaterial.new()
	cm.shader = _cloud_deck_shader
	cm.set_shader_parameter("night_k", night_k)

	var mi := MeshInstance3D.new()
	mi.name = "ClivobredosCloudSeaDeck"
	mi.mesh = pm
	mi.material_override = cm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var deck_y := 1250.0 - 60.0 + 120.0 * BreathStates.lung_deck_k(hour)
	mi.position = Vector3(0.0, deck_y, -180.0)
	parent.add_child(mi)

	_active_cloud_deck = mi
	_active_cloud_mat = cm
	return mi


func update_night_and_deck(hour: float, night_k: float) -> float:
	var nk := clampf(night_k, 0.0, 1.0)
	if _active_water_mat != null:
		_active_water_mat.set_shader_parameter("night_k", nk)
	var deck_y := 1250.0 - 60.0 + 120.0 * BreathStates.lung_deck_k(hour)
	if _active_cloud_deck != null and is_instance_valid(_active_cloud_deck):
		_active_cloud_deck.position.y = deck_y
	if _active_cloud_mat != null:
		_active_cloud_mat.set_shader_parameter("night_k", nk)
	return deck_y


func _build_clivobredos_water_material(station_id: String) -> ShaderMaterial:
	if _water_shader == null:
		_water_shader = Shader.new()
		_water_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 shallow_col = vec3(0.055, 0.115, 0.118);
uniform vec3 deep_col = vec3(0.014, 0.038, 0.046);
uniform float ripple_amp = 0.085;
uniform float rough_base = 0.095;
uniform float night_k = 0.0;

varying vec3 v_wp;

float cbw_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float cbw_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(cbw_hash(i), cbw_hash(i + vec2(1.0, 0.0)), u.x),
		mix(cbw_hash(i + vec2(0.0, 1.0)), cbw_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float cbw_wave(vec2 p, float t) {
	vec2 p1 = p * 1.40 + vec2(t * 0.24, -t * 0.17);
	vec2 p2 = vec2(p.x * 0.80 - p.y * 0.60, p.x * 0.60 + p.y * 0.80) * 2.95 + vec2(-t * 0.21, t * 0.25);
	vec2 p3 = p * 6.30 + vec2(t * 0.36, t * 0.29);
	return 0.52 * cbw_vn(p1) + 0.32 * cbw_vn(p2) + 0.16 * cbw_vn(p3);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float dist = length(v_wp - CAMERA_POSITION_WORLD);
	float fade = 1.0 - smoothstep(45.0, 260.0, dist);
	float t = TIME;
	float eps = 0.07;
	float h0 = cbw_wave(v_wp.xz, t);
	float hx = cbw_wave(v_wp.xz + vec2(eps, 0.0), t) - h0;
	float hz = cbw_wave(v_wp.xz + vec2(0.0, eps), t) - h0;
	vec3 wn = normalize(vec3(-hx / eps * ripple_amp * fade, 1.0, -hz / eps * ripple_amp * fade));

	float raw_d = texture(depth_tex, SCREEN_UV).r;
	vec4 ndc = vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
	vec4 view_bg = INV_PROJECTION_MATRIX * ndc;
	view_bg.xyz /= max(abs(view_bg.w), 1e-6);
	vec3 bg_wp = (INV_VIEW_MATRIX * vec4(view_bg.xyz, 1.0)).xyz;
	float vert_d = max(0.0, v_wp.y - bg_wp.y);
	float ray_d = max(0.0, (-view_bg.z) - (-VERTEX.z));

	float d_absorb = 1.0 - exp(-max(vert_d * 2.4, ray_d * 0.55));
	float shore_alpha = smoothstep(0.0, 0.22, vert_d);
	// Strictly zero emissive & night-dimmed (`1.0 - 0.90 * night_k`) so uelos pools never glow at night!
	float dim = 1.0 - 0.90 * clamp(night_k, 0.0, 1.0);
	vec3 wcol = mix(shallow_col, deep_col, clamp(d_absorb, 0.0, 1.0)) * dim;

	vec3 v_dir = normalize(CAMERA_POSITION_WORLD - v_wp);
	float fres = pow(1.0 - clamp(dot(wn, v_dir), 0.0, 1.0), 4.0);

	ALBEDO = wcol;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ROUGHNESS = mix(rough_base, 0.22, 1.0 - fade);
	METALLIC = 0.0;
	SPECULAR = mix(0.22, 0.42, fres) * dim;
	ALPHA = clamp(mix(0.68, 0.96, max(d_absorb, fres * 0.72)) * shore_alpha, 0.0, 0.97);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = _water_shader
	var shallow := Vector3(0.058, 0.122, 0.126) # pure distilled Clivodeuos condensate (`mouths`, `mariobredos`, `husks`)
	var deep := Vector3(0.015, 0.042, 0.052)
	var amp := 0.080
	match station_id:
		"bells":
			shallow = Vector3(0.055, 0.092, 0.058) # humic hyperjungle sump drip-pool
			deep = Vector3(0.014, 0.028, 0.018)
			amp = 0.075
		"tin-flume":
			shallow = Vector3(0.068, 0.112, 0.104) # rushing Gowld Bruk placer mountain stream
			deep = Vector3(0.018, 0.040, 0.042)
			amp = 0.115
	sm.set_shader_parameter("shallow_col", shallow)
	sm.set_shader_parameter("deep_col", deep)
	sm.set_shader_parameter("ripple_amp", amp)
	sm.set_shader_parameter("rough_base", 0.095)
	sm.set_shader_parameter("night_k", 0.0)
	return sm


func _build_clivobredos_ground_material(
	mode: int,
	prev_mat: ShaderMaterial,
	sampler: RefCounted,
	is_far: bool
) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = CLIVOBREDOS_GROUND_SHADER
	sm.set_shader_parameter("station_mode", mode)
	sm.set_shader_parameter("use_vc", true)

	for sk: String in ["rock", "ledge", "moss", "peat", "wet", "scree"]:
		var ts: Dictionary = _tex_sets[sk]
		sm.set_shader_parameter(sk + "_alb", ts["alb"])
		sm.set_shader_parameter(sk + "_nrm", ts["nrm"])
		sm.set_shader_parameter(sk + "_rgh", ts["rgh"])

	if prev_mat != null:
		for pname: String in [
			"has_nc_tex", "normal_cav_tex", "nc_box", "nc_dims",
			"has_far_col_tex", "far_col_tex", "far_col_box",
		]:
			var pv: Variant = prev_mat.get_shader_parameter(pname)
			if pv != null:
				sm.set_shader_parameter(pname, pv)
	elif not is_far and sampler != null and sampler.has_method("build_core_nc_texture"):
		var nc_tex: ImageTexture = sampler.call("build_core_nc_texture")
		if nc_tex != null:
			sm.set_shader_parameter("has_nc_tex", true)
			sm.set_shader_parameter("normal_cav_tex", nc_tex)
			sm.set_shader_parameter("nc_box", Vector4(
				float(sampler.get("c_x0")),
				float(sampler.get("c_z0")),
				1.0 / maxf(float(sampler.get("c_step")), 0.5),
				0.0
			))
			sm.set_shader_parameter("nc_dims", Vector2(float(sampler.get("c_nx")), float(sampler.get("c_nz"))))
	return sm


func scatter_ground_micro_relief(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	cam_2d: Vector2,
	avoid_2d: Array = []
) -> int:
	if parent == null or sampler == null:
		return 0
	var rng := KRand.Stream.new(0x43424744 + station_id.hash())
	var grp := Node3D.new()
	grp.name = "ClivobredosDedicatedGroundRelief"
	parent.add_child(grp)

	var bufs := {
		"megabreccia_clast": [],
		"shed_husk_shard": [],
		"sloughed_skin_sheet": [],
		"moss_hummock": [],
		"cassiterite_cobble": [],
	}

	var total := 0
	for _i: int in range(290):
		var near_bias := rng.next() < 0.65
		var ang := rng.next() * TAU
		var rad := (4.5 + sqrt(rng.next()) * 112.0) if near_bias else (12.0 + sqrt(rng.next()) * 235.0)
		var c_orig := cam_2d if near_bias else Vector2.ZERO
		var wx := clampf(c_orig.x + cos(ang) * rad, -285.0, 285.0)
		var wz := clampf(c_orig.y + sin(ang) * rad, -285.0, 285.0)
		if Vector2(wx, wz).distance_to(cam_2d) < 3.4:
			continue

		var blocked := false
		for av: Variant in avoid_2d:
			if av is Vector3 and Vector2(wx, wz).distance_to(Vector2((av as Vector3).x, (av as Vector3).y)) < (av as Vector3).z:
				blocked = true
				break
		if blocked:
			continue

		var th := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		if wh > th - 0.15:
			continue
		var slope_deg := float(sampler.call("slope_deg", wx, wz, 2.0)) if sampler.has_method("slope_deg") else 0.0
		if slope_deg > 34.0:
			continue

		var kind := ""
		var sc := 0.72 + rng.next() * 0.78
		var sink := 0.07
		match station_id:
			"mouths", "mariobredos":
				var r_pick := rng.next()
				if r_pick < 0.42:
					kind = "megabreccia_clast"
					sink = 0.08
				elif r_pick < 0.74:
					kind = "moss_hummock"
					sink = 0.06
				else:
					kind = "sloughed_skin_sheet"
					sc = 0.65 + rng.next() * 0.65
					sink = 0.04
			"bells":
				kind = "moss_hummock" if rng.next() < 0.62 else "shed_husk_shard"
				sink = 0.06
			"stair":
				var r_st := rng.next()
				if r_st < 0.45:
					kind = "moss_hummock"
				elif r_st < 0.76:
					kind = "shed_husk_shard"
				else:
					kind = "megabreccia_clast"
				sink = 0.07
			"husks":
				var r_hk := rng.next()
				if r_hk < 0.50:
					kind = "shed_husk_shard"
					sc = 0.85 + rng.next() * 1.05
				elif r_hk < 0.84:
					kind = "megabreccia_clast"
					sc = 0.85 + rng.next() * 1.10
				else:
					kind = "sloughed_skin_sheet"
				sink = 0.07
			"tin-flume":
				var st_x := -22.0 + 16.0 * sin(wz * 0.015)
				if absf(wx - st_x) < 22.0:
					kind = "cassiterite_cobble"
					sc = 0.75 + rng.next() * 0.90
					sink = 0.06
				else:
					kind = "moss_hummock" if rng.next() < 0.58 else "megabreccia_clast"
					sink = 0.07

		if kind == "":
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", wx, wz, 1.5) if sampler.has_method("terrain_normal") else Vector3.UP
		var up := nrm.normalized() if nrm.length_squared() > 0.01 else Vector3.UP
		var yaw := rng.next() * TAU
		var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
		var right := up.cross(fwd)
		right = right.normalized() if right.length_squared() > 1e-4 else Vector3.RIGHT
		fwd = right.cross(up).normalized()
		var bas := Basis(right * sc, up * (sc * (0.85 + rng.next() * 0.3)), fwd * sc)
		(bufs[kind] as Array).append(Transform3D(bas, Vector3(wx, th - sink, wz)))
		total += 1

	for k: String in bufs.keys():
		var arr_xf: Array = bufs[k]
		if arr_xf.is_empty() or not _detail_meshes.has(k):
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _detail_meshes[k] as Mesh
		mm.instance_count = arr_xf.size()
		for idx: int in range(arr_xf.size()):
			mm.set_instance_transform(idx, arr_xf[idx] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("MM_CbGround_" + k).validate_node_name()
		mmi.multimesh = mm
		grp.add_child(mmi)
	return total


static func _tri(st: SurfaceTool, a: Array, b: Array, c: Array) -> void:
	for v: Array in [a, b, c]:
		st.set_normal(v[1] as Vector3)
		st.set_uv(v[2] as Vector2)
		st.set_color(v[3] as Color)
		st.add_vertex(v[0] as Vector3)


static func _build_bevelled_clast_mesh(
	half_ext: Vector3,
	bevel_frac: float,
	disp_amp: float,
	mat: Material,
	seed_i: int
) -> ArrayMesh:
	var nu := 24
	var nv := 14
	var exp_p := clampf(2.2 + (1.0 - bevel_frac) * 3.2, 2.4, 5.2)
	var p_inv := 2.0 / exp_p
	var rings: Array = []
	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv)
		var phi := lerpf(-PI * 0.48, PI * 0.5, v)
		var cp := cos(phi)
		var sp := sin(phi)
		var sy := signf(sp) * pow(maxf(absf(sp), 1e-4), p_inv)
		var r_lat := pow(maxf(absf(cp), 1e-4), p_inv)
		var row: Array[Vector3] = []
		for iu: int in range(nu + 1):
			var u_mod := iu % nu
			var th := float(u_mod) / float(nu) * TAU
			var ct := cos(th)
			var st_a := sin(th)
			var sx := signf(ct) * pow(maxf(absf(ct), 1e-4), p_inv) * r_lat
			var sz := signf(st_a) * pow(maxf(absf(st_a), 1e-4), p_inv) * r_lat
			var n1 := KRand.unit(KRand._hash3(seed_i, iv * 31 + u_mod, 7, 13)) - 0.5
			var n2 := sin(th * 3.0 + float(seed_i) * 0.7) * 0.35 + cos(phi * 4.0 - th * 2.0) * 0.25
			var warp := 1.0 + disp_amp * (n1 * 0.65 + n2 * 0.35)
			var pt := Vector3(sx * half_ext.x * warp, (sy * 0.5 + 0.5) * (half_ext.y * 2.0), sz * half_ext.z * warp)
			row.append(pt)
		rings.append(row)
	return _commit_grid_mesh(rings, nu, nv, mat, true)


static func _build_hummock_cushion_mesh(rad: float, h_m: float, mat: Material, seed_i: int) -> ArrayMesh:
	var nu := 28
	var nv := 12
	var rings: Array = []
	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv)
		var phi := v * PI * 0.5
		var r_k := cos(phi)
		var y_k := sin(phi)
		var row: Array[Vector3] = []
		for iu: int in range(nu + 1):
			var u_mod := iu % nu
			var th := float(u_mod) / float(nu) * TAU
			var lobe := 1.0 + 0.12 * sin(th * 5.0 + float(seed_i)) + 0.07 * cos(th * 3.0 - v * 2.5)
			var tuft := 0.015 * sin(th * 11.0 + v * 6.0 + float(seed_i)) * sin(v * PI)
			var px := cos(th) * rad * r_k * lobe
			var pz := sin(th) * rad * 0.88 * r_k * lobe
			var py := h_m * pow(maxf(y_k, 0.0), 0.78) + tuft - (1.0 - v) * 0.045
			row.append(Vector3(px, py, pz))
		rings.append(row)
	return _commit_grid_mesh(rings, nu, nv, mat, true)


static func _build_curled_husk_shard_mesh(len_m: float, wid_m: float, mat: Material, _seed_i: int) -> ArrayMesh:
	# Right-handed helically ribbed split chitin/skin shell fragment resting concave-up or convex-down on ground
	var nu := 14
	var nv := 10
	var rings: Array = []
	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv)
		var z := (v - 0.5) * len_m
		var row: Array[Vector3] = []
		for iu: int in range(nu + 1):
			var u := float(iu) / float(nu)
			var arc := (u - 0.5) * PI * 0.78
			var rib := 0.018 * pow(0.5 + 0.5 * cos((u * 3.0 + v * 0.85) * TAU), 2.0)
			var r := wid_m * 0.58 + rib
			var px := sin(arc) * r
			var py := (1.0 - cos(arc)) * r * 0.55 + rib - 0.02
			row.append(Vector3(px, py, z))
		rings.append(row)
	return _commit_grid_mesh(rings, nu, nv, mat, false)


static func _commit_grid_mesh(rings: Array, nu: int, nv: int, mat: Material, wrap_u: bool) -> ArrayMesh:
	var nrm_grid: Array = []
	for iv: int in range(nv + 1):
		var nrow: Array[Vector3] = []
		var iv_m := maxi(0, iv - 1)
		var iv_p := mini(nv, iv + 1)
		for iu: int in range(nu + 1):
			var u_m: int = ((iu % nu - 1 + nu) % nu) if wrap_u else maxi(0, iu - 1)
			var u_p: int = ((iu % nu + 1) % nu) if wrap_u else mini(nu, iu + 1)
			var u_c: int = (iu % nu) if wrap_u else iu
			var du := (rings[iv][u_p] as Vector3) - (rings[iv][u_m] as Vector3)
			var dv := (rings[iv_p][u_c] as Vector3) - (rings[iv_m][u_c] as Vector3)
			var n := dv.cross(du)
			n = n.normalized() if n.length_squared() > 1e-8 else Vector3.UP
			nrow.append(n)
		nrm_grid.append(nrow)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iv2: int in range(nv):
		for iu2: int in range(nu):
			var p00: Vector3 = rings[iv2][iu2]
			var p10: Vector3 = rings[iv2][iu2 + 1]
			var p01: Vector3 = rings[iv2 + 1][iu2]
			var p11: Vector3 = rings[iv2 + 1][iu2 + 1]
			var a00 := [p00, nrm_grid[iv2][iu2], Vector2(p00.x, p00.z) * 0.5, Color.WHITE]
			var a10 := [p10, nrm_grid[iv2][iu2 + 1], Vector2(p10.x, p10.z) * 0.5, Color.WHITE]
			var a01 := [p01, nrm_grid[iv2 + 1][iu2], Vector2(p01.x, p01.z) * 0.5, Color.WHITE]
			var a11 := [p11, nrm_grid[iv2 + 1][iu2 + 1], Vector2(p11.x, p11.z) * 0.5, Color.WHITE]
			_tri(st, a00, a10, a01)
			_tri(st, a10, a11, a01)
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am
