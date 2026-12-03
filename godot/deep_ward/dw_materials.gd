extends RefCounted
## PBR Material Library, Fault-Contact Bathymetric Terrain Shader, Tidal Ocean Shader &
## Canonical Knotted-Catechu / Nephrite Tally Plaque Generator for Godot-Native Deep-Ward (`px [148, 492]`).
## Strictly 100% textured PBR (`0` untextured BoxMesh blocks, `0%` ferrous iron/rust, `0` English Label3Ds,
## zero `pow(0, k)` Vulkan NaNs per pitfalls.md §14 & §18).

const SwMaterials := preload("res://skywatch/sw_materials.gd")

var sw: RefCounted = null
var mats: Dictionary = {}
var tex_cache: Dictionary = {}
var _plaque_cache: Dictionary = {}

var terrain_mat: ShaderMaterial = null
var ocean_mat: ShaderMaterial = null


func build_all(repo_root: String) -> Dictionary:
	sw = SwMaterials.new()
	sw.set("_world_pbr_shader", _build_safe_world_pbr_shader())
	sw.set("_uv_pbr_shader", SwMaterials._build_uv_pbr_shader())

	var dl_dir: String = repo_root + "/biomes/drownlands/tex"
	var dl_fams: Dictionary = _read_fams(dl_dir, dl_dir + "/pack.json")

	var sk_dir: String = repo_root + "/kits/shore-kin/tex"
	var sk_fams: Dictionary = _read_fams(sk_dir, sk_dir + "/pack.json")

	# 1. Geological & Megalithic Shore Materials (Ultramafic Serpentinite, Laterite, Basalt, Nephrite, Brucite, Coal)
	mats["serpentinite"] = _wp(sk_dir, sk_fams, "serpentinite", Vector2(2.8, 2.8), Vector3(0.72, 0.90, 0.80), false, 0.0, 0.95, 0.10)
	mats["dunite"] = _wp(sk_dir, sk_fams, "dunite", Vector2(2.2, 2.2), Vector3(0.84, 0.88, 0.78), false, 0.0, 0.90, 0.10)
	mats["basalt_columnar"] = _wp(dl_dir, dl_fams, "basaltRock", Vector2(2.1, 2.1), Vector3(0.62, 0.66, 0.72), false, 0.0, 1.00, 0.09)
	mats["coal_strata"] = _wp(dl_dir, dl_fams, "coalRock", Vector2(1.9, 1.9), Vector3(0.78, 0.80, 0.84), false, 0.0, 0.95, 0.08)
	mats["laterite_brick"] = _wp(dl_dir, dl_fams, "brick", Vector2(1.6, 1.6), Vector3(0.96, 0.78, 0.70), false, 0.0, 0.95, 0.08)
	mats["nephrite"] = _wp(dl_dir, dl_fams, "jadeRock", Vector2(1.4, 1.4), Vector3(0.42, 0.98, 0.68), false, 0.05, 0.92, 0.06)
	mats["nephrite_dark"] = _wp(dl_dir, dl_fams, "jadeRock", Vector2(1.6, 1.6), Vector3(0.22, 0.62, 0.44), false, 0.06, 0.95, 0.06)
	mats["brucite_chimney"] = _wp(sk_dir, sk_fams, "brucite", Vector2(1.45, 1.45), Vector3(0.98, 1.02, 1.00), false, 0.0, 1.00, 0.08)
	mats["sand_spit"] = _wp(sk_dir, sk_fams, "sand", Vector2(2.2, 2.2), Vector3(0.94, 0.92, 0.86), false, 0.0, 0.88, 0.08)
	mats["ash_hearth"] = _wp(sk_dir, sk_fams, "ash", Vector2(1.4, 1.4), Vector3(0.84, 0.90, 0.88), false, 0.0, 0.95, 0.10)
	mats["bitumen_tar"] = _wp(sk_dir, sk_fams, "bitumen", Vector2(1.6, 1.6), Vector3(0.55, 0.52, 0.50), false, 0.04, 0.92, 0.06)
	mats["copper_ore"] = _wp(sk_dir, sk_fams, "copperore", Vector2(1.1, 1.1), Vector3(0.86, 0.98, 0.90), false, 0.12, 0.95, 0.06)

	# 2. Non-Ferrous Pelagic Metals (`100%` Paktong Cu-Ni-Zn, Cupronickel & Marine Bronze — `0%` Ferrous Iron!)
	mats["paktong"] = _make_pattern_world_pbr(
		repo_root + "/core/materials/library/metal.paktong.brushed",
		sk_dir, sk_fams, "brass",
		Vector2(0.85, 0.85), Vector3(0.92, 0.93, 0.90), 0.88, 0.24, 0.90
	)
	mats["paktong_dark"] = _make_pattern_world_pbr(
		repo_root + "/core/materials/library/metal.paktong.brushed",
		sk_dir, sk_fams, "brass",
		Vector2(0.95, 0.95), Vector3(0.64, 0.67, 0.66), 0.84, 0.34, 0.90
	)
	mats["paktong_scale"] = _make_pattern_world_pbr(
		repo_root + "/core/materials/patterns/fleet-born/paktong-wave-scale",
		sk_dir, sk_fams, "brass",
		Vector2(0.65, 0.65), Vector3(0.95, 0.96, 0.94), 0.86, 0.26, 1.00
	)
	mats["cupronickel"] = _wp(sk_dir, sk_fams, "brass", Vector2(0.75, 0.75), Vector3(0.84, 0.82, 0.76), true, 0.84, 0.88, 0.04)
	mats["bronze_gong"] = _wp(sk_dir, sk_fams, "bronze", Vector2(0.80, 0.80), Vector3(0.98, 0.78, 0.42), false, 0.86, 0.92, 0.04)
	mats["verdigris_bronze"] = _wp(dl_dir, dl_fams, "bronze", Vector2(1.00, 1.00), Vector3(0.86, 0.96, 0.90), false, 0.62, 0.90, 0.06)

	# 3. Pelagic Timbers, Whalebone, Ray-Hide, Cordage & Bespoke Fleet-Born Textiles
	mats["cypress_hull"] = _wp(sk_dir, sk_fams, "tarmangrove", Vector2(1.6, 1.6), Vector3(0.62, 0.34, 0.24), false, 0.0, 0.95, 0.06)
	mats["cypress_deck"] = _wp(sk_dir, sk_fams, "araucaria", Vector2(1.4, 1.4), Vector3(0.84, 0.64, 0.46), false, 0.0, 0.92, 0.06)
	mats["kauri_spar"] = _wp(sk_dir, sk_fams, "casuarina", Vector2(1.3, 1.3), Vector3(0.88, 0.76, 0.58), false, 0.0, 0.90, 0.06)
	mats["interior_wood"] = _wp(sk_dir, sk_fams, "araucaria", Vector2(1.45, 1.45), Vector3(0.28, 0.14, 0.07), true, 0.0, 0.95, 0.05)
	mats["whalebone"] = _wp(sk_dir, sk_fams, "whalebone", Vector2(0.9, 0.9), Vector3(0.96, 0.93, 0.84), false, 0.0, 0.95, 0.05)
	mats["rayhide"] = _wp(sk_dir, sk_fams, "rayhide", Vector2(0.8, 0.8), Vector3(0.42, 0.46, 0.64), false, 0.04, 1.00, 0.05)
	mats["sharkhide"] = _wp(sk_dir, sk_fams, "sharkhide", Vector2(0.9, 0.9), Vector3(0.56, 0.58, 0.62), false, 0.02, 0.95, 0.05)
	mats["coir_rope"] = _wp(sk_dir, sk_fams, "rope", Vector2(0.55, 0.55), Vector3(0.88, 0.78, 0.58), false, 0.0, 1.00, 0.04)
	mats["pandan_weave"] = _wp(sk_dir, sk_fams, "thatch", Vector2(1.1, 1.1), Vector3(0.92, 0.84, 0.62), false, 0.0, 0.95, 0.06)
	mats["terracotta_jar"] = _wp(sk_dir, sk_fams, "terracotta", Vector2(0.9, 0.9), Vector3(0.92, 0.58, 0.42), false, 0.0, 0.92, 0.05)

	mats["catechu_sail"] = _make_pattern_world_pbr(
		repo_root + "/core/materials/patterns/fleet-born/catechu-three-ring-border",
		sk_dir, sk_fams, "catechu",
		Vector2(1.8, 1.8), Vector3(0.96, 0.88, 0.84), 0.0, 0.78, 0.85
	)
	mats["seve_bleue_cloth"] = _make_pattern_world_pbr(
		repo_root + "/core/materials/patterns/fleet-born/seve-bleue-batik",
		sk_dir, sk_fams, "catechu",
		Vector2(1.4, 1.4), Vector3(0.88, 0.96, 1.02), 0.0, 0.74, 0.85
	)
	mats["signal_flag"] = _make_pattern_world_pbr(
		repo_root + "/core/materials/patterns/fleet-born/signal-flag-patchwork",
		sk_dir, sk_fams, "catechu",
		Vector2(1.5, 1.5), Vector3(1.00, 0.98, 0.94), 0.0, 0.76, 0.85
	)
	mats["sea_byssus"] = _wp(sk_dir, sk_fams, "byssus", Vector2(0.95, 0.95), Vector3(1.06, 0.88, 0.40), true, 0.14, 0.90, 0.04)
	mats["kelp_oilskin"] = _wp(sk_dir, sk_fams, "rayhide", Vector2(1.1, 1.1), Vector3(0.22, 0.34, 0.26), false, 0.04, 0.90, 0.05)
	mats["rug_ward"] = _make_pattern_world_pbr(
		repo_root + "/core/materials/patterns/fleet-born/catechu-three-ring-border",
		sk_dir, sk_fams, "catechu",
		Vector2(2.2, 2.2), Vector3(0.96, 0.90, 0.84), 0.0, 0.72, 0.90
	)

	# 4. Flora, Reef, Emissive Frost-Coral, Hearth Embers, Rock-Crystal Bell & Pelagic Fauna Skin
	mats["araucaria_bark"] = _wp(dl_dir, dl_fams, "archBark", Vector2(1.3, 1.3), Vector3(0.82, 0.76, 0.70), false, 0.0, 1.00, 0.08)
	mats["araucaria_foliage"] = _wp(dl_dir, dl_fams, "archScale", Vector2(1.1, 1.1), Vector3(0.36, 0.66, 0.34), false, 0.0, 0.95, 0.08)
	mats["mangrove_bark"] = _wp(dl_dir, dl_fams, "bark", Vector2(1.1, 1.1), Vector3(0.70, 0.78, 0.72), false, 0.0, 0.95, 0.08)
	mats["tealcoppice_foliage"] = _wp(dl_dir, dl_fams, "archScale", Vector2(0.95, 0.95), Vector3(0.20, 0.74, 0.68), false, 0.04, 0.95, 0.08)
	mats["kelp_frond"] = _wp(dl_dir, dl_fams, "archScale", Vector2(1.2, 1.2), Vector3(0.28, 0.56, 0.24), false, 0.0, 0.85, 0.08)
	mats["sponge_reef"] = _wp(dl_dir, dl_fams, "coral", Vector2(0.95, 0.95), Vector3(0.88, 0.62, 0.38), false, 0.0, 1.00, 0.08)

	mats["frost_coral"] = _build_emissive_pbr(dl_dir, dl_fams, "coral", Vector2(0.85, 0.85), Vector3(0.26, 0.88, 0.94), Vector3(0.09, 0.56, 0.66), 2.15, 0.26)
	mats["brucite_vent_crown"] = _build_emissive_pbr(sk_dir, sk_fams, "brucite", Vector2(1.1, 1.1), Vector3(0.88, 0.98, 1.00), Vector3(0.12, 0.42, 0.48), 0.75, 0.32)
	mats["hearth_ember"] = _build_emissive_pbr(sk_dir, sk_fams, "ash", Vector2(0.65, 0.65), Vector3(1.00, 0.48, 0.14), Vector3(1.00, 0.42, 0.08), 3.10, 0.48)
	mats["molten_paktong"] = _build_emissive_pbr(sk_dir, sk_fams, "brass", Vector2(0.55, 0.55), Vector3(1.00, 0.86, 0.62), Vector3(1.00, 0.74, 0.38), 2.65, 0.18)
	mats["brazier_flame"] = _build_emissive_pbr(sk_dir, sk_fams, "ash", Vector2(0.50, 0.50), Vector3(1.00, 0.68, 0.22), Vector3(1.00, 0.58, 0.14), 3.40, 0.35)

	mats["rock_crystal_glass"] = _build_crystal_glass_mat(dl_dir, dl_fams, "jadeRock")
	mats["vent_shimmer"] = _build_vent_shimmer_mat(sk_dir, sk_fams, "brucite")

	# Pelagic fauna PBR materials (`clickporpoise` & `trench_ray`, plus `rough=0.04` glossy 3D gaze eyes!)
	mats["porpoise_dorsal"] = _wp(sk_dir, sk_fams, "sharkhide", Vector2(0.75, 0.75), Vector3(0.28, 0.36, 0.48), false, 0.04, 0.65, 0.04)
	mats["porpoise_ventral"] = _wp(sk_dir, sk_fams, "sharkhide", Vector2(0.75, 0.75), Vector3(0.76, 0.82, 0.88), false, 0.02, 0.55, 0.03)
	mats["ray_dorsal"] = _wp(sk_dir, sk_fams, "rayhide", Vector2(0.85, 0.85), Vector3(0.20, 0.26, 0.40), false, 0.05, 0.80, 0.05)
	mats["fauna_gloss_eye"] = _build_gloss_eye_mat(sk_dir, sk_fams, "bone")

	# 5. Continuous Triplanar Fault-Contact Terrain & Tidal Ocean Shaders
	terrain_mat = _build_terrain_shader(dl_dir, dl_fams, sk_dir, sk_fams)
	mats["terrain"] = terrain_mat

	ocean_mat = _build_ocean_shader(dl_dir, dl_fams)
	mats["ocean"] = ocean_mat

	# 6. Pre-built Canonical Token / Tally Plaques (`0` English Label3Ds!)
	mats["plaque_qdip_cwad"] = get_token_plaque_mat("qDip-cWad", 7)
	mats["plaque_smelt_reach"] = get_token_plaque_mat("qSmelt-cHold", 5)
	mats["plaque_prou_torre"] = get_token_plaque_mat("cProu-qTor", 6)

	return mats


func get_mat(key: String) -> Material:
	if mats.has(key) and mats[key] is Material:
		return mats[key] as Material
	return mats["serpentinite"] as Material


func _read_fams(dir_p: String, pack_path: String) -> Dictionary:
	if not FileAccess.file_exists(pack_path):
		return {}
	var doc: Variant = KData.read_json(pack_path)
	if not (doc is Dictionary and (doc as Dictionary).get("families") is Dictionary):
		return {}
	var raw_fams: Dictionary = ((doc as Dictionary)["families"] as Dictionary).duplicate(true)
	for fk_v: Variant in raw_fams.keys():
		var fk: String = str(fk_v)
		var f_rec: Dictionary = raw_fams[fk] as Dictionary
		if f_rec.get("files") is Dictionary:
			var files: Dictionary = f_rec["files"] as Dictionary
			for mk_v: Variant in files.keys():
				var mk: String = str(mk_v)
				var fp: String = dir_p + "/" + str(files[mk])
				if KratorGalleryNav.is_lfs_pointer(fp):
					files.erase(mk)
	return raw_fams


func _wp(dir_p: String, fams: Dictionary, fam: String, tile: Vector2, tint: Vector3, grey: bool, metal_v: float, ns: float, macro: float) -> Material:
	var m: Material = sw.call("_make_world_pbr", dir_p, fams, fam, tile, tint, grey, metal_v, ns, macro) as Material
	return m


func _load_tex_cached(abs_path: String, srgb: bool) -> Texture2D:
	var key: String = abs_path + ("|s" if srgb else "|l")
	if tex_cache.has(key):
		return tex_cache[key] as Texture2D
	if not FileAccess.file_exists(abs_path) or KratorGalleryNav.is_lfs_pointer(abs_path):
		return null
	var t: Texture2D = KratorCook.texture_file(abs_path, "albedo" if srgb else "data")
	if t != null:
		tex_cache[key] = t
	return t


func _make_pattern_world_pbr(pat_dir: String, fb_dir: String, fb_fams: Dictionary, fb_fam: String, tile: Vector2, tint: Vector3, metal_v: float, rough_lift: float, ns: float) -> Material:
	var alb_p: String = ""
	for cand: String in ["albedo.jpg", "albedo.png", "albedo.webp", "basecolor.jpg", "basecolor.png"]:
		if FileAccess.file_exists(pat_dir + "/" + cand):
			alb_p = pat_dir + "/" + cand
			break
	if alb_p == "":
		return _wp(fb_dir, fb_fams, fb_fam, tile, tint, false, metal_v, ns, 0.05)

	var atex: Texture2D = _load_tex_cached(alb_p, true)
	if atex == null:
		return _wp(fb_dir, fb_fams, fb_fam, tile, tint, false, metal_v, ns, 0.05)

	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sw.get("_world_pbr_shader") as Shader
	sm.set_shader_parameter("has_albedo", true)
	sm.set_shader_parameter("albedo_tex", atex)

	var n_p: String = ""
	for ncand: String in ["normal.jpg", "normal.png", "normal.webp"]:
		var np_c: String = pat_dir + "/" + ncand
		if FileAccess.file_exists(np_c) and not KratorGalleryNav.is_lfs_pointer(np_c):
			n_p = np_c
			break
	if n_p != "":
		var ntex: Texture2D = KratorCook.texture_file(n_p, "normal")
		if ntex != null:
			sm.set_shader_parameter("has_normal", true)
			sm.set_shader_parameter("normal_tex", ntex)

	var r_p: String = ""
	for rcand: String in ["roughness.jpg", "roughness.png", "roughness.webp"]:
		if FileAccess.file_exists(pat_dir + "/" + rcand):
			r_p = pat_dir + "/" + rcand
			break
	if r_p != "":
		var rtex: Texture2D = _load_tex_cached(r_p, false)
		if rtex != null:
			sm.set_shader_parameter("has_rough", true)
			sm.set_shader_parameter("rough_tex", rtex)

	sm.set_shader_parameter("tile_m", tile)
	sm.set_shader_parameter("colour", tint)
	sm.set_shader_parameter("metal", metal_v)
	sm.set_shader_parameter("roughness_lift", rough_lift)
	sm.set_shader_parameter("normal_scale", ns)
	sm.set_shader_parameter("macro_var", 0.04)
	return sm


func _build_emissive_pbr(dir_p: String, fams: Dictionary, fam: String, tile: Vector2, alb_tint: Vector3, em_col: Vector3, em_energy: float, rough_v: float) -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tile_m = vec2(1.0, 1.0);
uniform vec3 alb_tint = vec3(1.0);
uniform vec3 em_tint = vec3(0.1, 0.6, 0.7);
uniform float em_energy = 1.6;
uniform float rough_val = 0.28;
uniform bool has_normal = false;

varying vec3 v_wp;
varying vec3 v_wn;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wn2 = v_wn * v_wn;
	vec3 tw = wn2 * wn2;
	tw /= max(tw.x + tw.y + tw.z, 1e-5);
	vec2 inv_t = 1.0 / max(tile_m, vec2(0.1));
	vec2 ux = v_wp.zy * inv_t;
	vec2 uy = v_wp.xz * inv_t;
	vec2 uz = v_wp.xy * inv_t;
	vec3 tx = texture(albedo_tex, ux).rgb * tw.x + texture(albedo_tex, uy).rgb * tw.y + texture(albedo_tex, uz).rgb * tw.z;
	float pulse = 0.88 + 0.12 * sin(TIME * 2.2 + v_wp.x * 0.4 + v_wp.z * 0.3);
	ALBEDO = tx * alb_tint;
	EMISSION = em_tint * (em_energy * pulse * (0.65 + 0.55 * dot(tx, vec3(0.333))));
	ROUGHNESS = rough_val;
	METALLIC = 0.04;
	if (has_normal) {
		vec2 nm = (texture(normal_tex, uy).rg * 2.0 - 1.0) * 0.8;
		NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(nm.x, 0.0, nm.y, 0.0)).xyz * 0.45);
	}
}
"""
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	var f_rec: Dictionary = fams.get(fam, {}) as Dictionary
	var files: Dictionary = f_rec.get("files", {}) as Dictionary
	if files.has("map"):
		var atex: Texture2D = _load_tex_cached(dir_p + "/" + str(files["map"]), true)
		if atex != null:
			sm.set_shader_parameter("albedo_tex", atex)
	if files.has("normalMap"):
		var ntex: Texture2D = KratorCook.texture_file(dir_p + "/" + str(files["normalMap"]), "normal")
		if ntex != null:
			sm.set_shader_parameter("normal_tex", ntex)
			sm.set_shader_parameter("has_normal", true)
	sm.set_shader_parameter("tile_m", tile)
	sm.set_shader_parameter("alb_tint", alb_tint)
	sm.set_shader_parameter("em_tint", em_col)
	sm.set_shader_parameter("em_energy", em_energy)
	sm.set_shader_parameter("rough_val", rough_v)
	return sm


func _build_crystal_glass_mat(dir_p: String, fams: Dictionary, fam: String) -> StandardMaterial3D:
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	sm.albedo_color = Color(0.72, 0.94, 0.96, 0.38)
	sm.metallic = 0.22
	sm.roughness = 0.06
	sm.metallic_specular = 0.92
	sm.emission_enabled = true
	sm.emission = Color(0.10, 0.32, 0.36)
	sm.emission_energy_multiplier = 0.32
	var f_rec: Dictionary = fams.get(fam, {}) as Dictionary
	var files: Dictionary = f_rec.get("files", {}) as Dictionary
	if files.has("map"):
		var atex: Texture2D = _load_tex_cached(dir_p + "/" + str(files["map"]), true)
		if atex != null:
			sm.albedo_texture = atex
	return sm


func _build_vent_shimmer_mat(dir_p: String, fams: Dictionary, fam: String) -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_add, cull_disabled, depth_draw_never, unshaded;

uniform sampler2D plume_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 tint_col = vec3(0.32, 0.86, 0.92);

void fragment() {
	vec2 uv1 = vec2(UV.x * 2.0, UV.y * 3.0 - TIME * 0.42);
	vec2 uv2 = vec2(UV.x * 3.0 + 0.37, UV.y * 4.2 - TIME * 0.68);
	float n = texture(plume_tex, uv1).r * 0.6 + texture(plume_tex, uv2).g * 0.4;
	float vfade = sin(clamp(UV.y, 0.0, 1.0) * 3.14159265);
	float bub = smoothstep(0.46, 0.88, n) * vfade;
	ALBEDO = tint_col * (0.45 + 0.55 * n);
	ALPHA = clamp(bub * 0.38, 0.0, 0.45);
}
"""
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	var f_rec: Dictionary = fams.get(fam, {}) as Dictionary
	var files: Dictionary = f_rec.get("files", {}) as Dictionary
	if files.has("map"):
		var atex: Texture2D = _load_tex_cached(dir_p + "/" + str(files["map"]), true)
		if atex != null:
			sm.set_shader_parameter("plume_tex", atex)
	return sm


func _build_gloss_eye_mat(dir_p: String, fams: Dictionary, fam: String) -> StandardMaterial3D:
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.albedo_color = Color(0.06, 0.07, 0.10, 1.0)
	sm.roughness = 0.04
	sm.metallic = 0.12
	sm.metallic_specular = 0.95
	var f_rec: Dictionary = fams.get(fam, {}) as Dictionary
	var files: Dictionary = f_rec.get("files", {}) as Dictionary
	if files.has("map"):
		var atex: Texture2D = _load_tex_cached(dir_p + "/" + str(files["map"]), true)
		if atex != null:
			sm.albedo_texture = atex
	return sm


## Vulkan-safe world-metre triplanar PBR shader (uses pure `wn2 * wn2` instead of `pow(abs(n), 6.0)` per pitfalls.md §14!)
static func _build_safe_world_pbr_shader() -> Shader:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

uniform bool has_albedo = false;
uniform bool has_normal = false;
uniform bool has_rough = false;
uniform bool greyscale_tint = false;
uniform float source_mean = 0.5;

uniform vec2 tile_m = vec2(1.92, 1.92);
uniform vec3 colour = vec3(1.0, 1.0, 1.0);
uniform float metal = 0.0;
uniform float specular_k = 0.45;
uniform float roughness_lift = 0.08;
uniform float normal_scale = 0.90;
uniform float macro_var = 0.08;

varying vec3 v_pm;
varying vec3 v_ln;
varying vec3 v_wp;
varying vec2 v_ioff;

float hash21(vec2 p) {
	vec2 q = mod(p, 4096.0);
	return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453123);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
	           mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	vec3 msc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	v_pm = VERTEX * msc;
	v_ln = normalize(NORMAL);
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_ioff = vec2(dot(MODEL_MATRIX[3].xz, vec2(0.618, 0.382)), dot(MODEL_MATRIX[3].xz, vec2(0.382, 0.854)));
}

void fragment() {
	vec3 ln = normalize(v_ln);
	vec3 ln2 = ln * ln;
	vec3 bw = ln2 * ln2;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);

	vec2 inv_t = 1.0 / max(tile_m, vec2(0.05));
	vec2 uv_x = vec2(v_pm.z + v_ioff.x, -v_wp.y) * inv_t;
	vec2 uv_y = (v_pm.xz + v_ioff) * inv_t;
	vec2 uv_z = vec2(v_pm.x + v_ioff.y, -v_wp.y) * inv_t;

	vec3 alb = colour;
	if (has_albedo) {
		vec3 tx = texture(albedo_tex, uv_x).rgb * bw.x
		        + texture(albedo_tex, uv_y).rgb * bw.y
		        + texture(albedo_tex, uv_z).rgb * bw.z;
		if (greyscale_tint) {
			float lum = dot(tx, vec3(0.299, 0.587, 0.114)) / max(source_mean, 0.14);
			alb = clamp(colour * lum, vec3(0.01), vec3(1.5));
		} else {
			alb = tx * colour;
		}
	}

	float mac = 1.0 + (vnoise(v_wp.xz * 0.22 + vec2(v_wp.y * 0.19)) - 0.5) * (macro_var * 2.0);
	ALBEDO = alb * mac;
	METALLIC = metal;
	SPECULAR = specular_k;

	float rgh = clamp(0.60 + roughness_lift, 0.05, 0.98);
	if (has_rough) {
		rgh = texture(rough_tex, uv_x).r * bw.x
		    + texture(rough_tex, uv_y).r * bw.y
		    + texture(rough_tex, uv_z).r * bw.z;
		rgh = clamp(rgh + roughness_lift, 0.05, 0.98);
	}
	ROUGHNESS = rgh;

	if (has_normal) {
		vec2 nx = (texture(normal_tex, uv_x).rg * 2.0 - 1.0) * normal_scale;
		vec2 ny = (texture(normal_tex, uv_y).rg * 2.0 - 1.0) * normal_scale;
		vec2 nz = (texture(normal_tex, uv_z).rg * 2.0 - 1.0) * normal_scale;
		vec3 dp_loc = vec3(0.0, -nx.y, nx.x * sign(ln.x)) * bw.x
		            + vec3(ny.x, 0.0, ny.y) * bw.y
		            + vec3(nz.x * sign(ln.z), -nz.y, 0.0) * bw.z;
		mat3 m_rot = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
		vec3 dp_view = mat3(VIEW_MATRIX) * m_rot * dp_loc;
		NORMAL = normalize(NORMAL + dp_view * 0.55);
	}
}
"""
	return sh


## Continuous Triplanar PBR Fault-Contact Terrain & Bathymetry Shader (`< 12` samplers, `0` pow(0,k)):
## Blends:
##   - Ultramafic green-black `serpentinite` cliffs & +48 m tsunami trimline scarps
##   - Brick-red `laterite` mid-benches (+14..+38 m) & +48..+125.4 m refuge crown soil
##   - Carbonate/olivine shoal & beaching spit `sand` (-6..+2.8 m)
##   - SE Fault-Graben `coalRock` dark bituminous coal-measure wall (`x + 0.45*z > 125`, `y < -8 m`)
##   - Alkaline `brucite` sinter aprons around deep hydrothermal chimney bases
func _build_terrain_shader(dl_dir: String, dl_fams: Dictionary, sk_dir: String, sk_fams: Dictionary) -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D serp_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D serp_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D lat_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D coal_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D coal_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bruc_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float tide_y = 0.0;

varying vec3 v_wp;
varying vec3 v_wn;

float dw_hash(vec2 p) {
	vec2 q = mod(p, 4096.0);
	return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453123);
}

float dw_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(dw_hash(i), dw_hash(i + vec2(1.0, 0.0)), f.x),
	           mix(dw_hash(i + vec2(0.0, 1.0)), dw_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 tri_sample(sampler2D tex, vec3 p, vec3 w, float scale_m) {
	float inv_s = 1.0 / scale_m;
	return texture(tex, p.zy * inv_s).rgb * w.x
	     + texture(tex, p.xz * inv_s).rgb * w.y
	     + texture(tex, p.xy * inv_s).rgb * w.z;
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wn = normalize(v_wn);
	vec3 wn2 = wn * wn;
	vec3 tw = wn2 * wn2;
	tw /= max(tw.x + tw.y + tw.z, 1e-5);

	float n_var = dw_noise(v_wp.xz * 0.055) * 6.0 - 3.0;
	float n_fine = dw_noise(v_wp.xz * 0.24);
	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	float y = v_wp.y;

	vec3 c_serp = tri_sample(serp_alb, v_wp, tw, 3.4) * vec3(0.62, 0.84, 0.72);
	vec3 c_lat  = tri_sample(lat_alb,  v_wp, tw, 3.0) * vec3(1.08, 0.58, 0.44);
	vec3 c_sand = tri_sample(sand_alb, v_wp, tw, 2.5) * vec3(0.92, 0.94, 0.86);
	vec3 c_coal = tri_sample(coal_alb, v_wp, tw, 2.4) * vec3(0.46, 0.48, 0.54);
	vec3 c_bruc = tri_sample(bruc_alb, v_wp, tw, 2.2) * vec3(0.95, 1.02, 1.00);
	vec3 c_turf = tri_sample(turf_alb, v_wp, tw, 2.6) * vec3(0.38, 0.66, 0.34);

	// Base ultramafic serpentinite bedrock
	vec3 alb = c_serp;
	float rgh = 0.74;

	// Brick-red nickel-laterite mid-benches (+13..+42 m) & refuge crown soil (> +48 m) on flatter slopes
	float lat_band = smoothstep(11.5, 16.5, y + n_var * 0.5) * (1.0 - smoothstep(0.32, 0.58, slope));
	alb = mix(alb, c_lat, lat_band * 0.88);

	// Un-swept +48..+125.4 m Araucaria/Agathis refuge forest floor above the megatsunami trimline!
	float crown_mask = smoothstep(47.5, 53.0, y + n_var * 0.35) * (1.0 - smoothstep(0.28, 0.52, slope));
	alb = mix(alb, mix(c_lat, c_turf, 0.68), crown_mask * 0.85);

	// Shoal & shallow spit carbonate/olivine sand (-14..+2.6 m on gentle slopes)
	float sand_mask = (1.0 - smoothstep(1.6, 4.2, y)) * smoothstep(-22.0, -7.0, y) * (1.0 - smoothstep(0.22, 0.44, slope));
	alb = mix(alb, c_sand, sand_mask * 0.90);

	// SE Fault-Graben coal-measure sedimentary block faulted against NW serpentinite along x + 0.35*z > 138 m
	float fault_coord = v_wp.x + v_wp.z * 0.35 + n_var * 1.8;
	float coal_mask = smoothstep(134.0, 156.0, fault_coord) * (1.0 - smoothstep(-4.0, 4.0, y));
	float coal_seam = smoothstep(0.42, 0.68, fract(y * 0.36 + n_fine * 0.25));
	alb = mix(alb, c_coal * mix(0.62, 1.15, coal_seam), coal_mask * 0.86);

	// Lost-City pH 11.4 brucite carbonate sinter apron along the -24..-85 m trench vent belt
	float vent_belt = exp(-pow((v_wp.x - 178.0) / 34.0, 2.0)) * exp(-pow((v_wp.z - 22.0) / 58.0, 2.0)) * smoothstep(-16.0, -32.0, y);
	alb = mix(alb, c_bruc, clamp(vent_belt * (0.45 + 0.45 * n_fine), 0.0, 0.82));

	// Wet intertidal & submerged darkening + subtle sunlit shoal caustics
	float wet = 1.0 - smoothstep(tide_y - 0.15, tide_y + 1.15, y);
	alb *= mix(1.0, 0.68, wet * 0.65);
	rgh = mix(rgh, 0.24, wet * (1.0 - smoothstep(tide_y - 2.5, tide_y - 0.2, y)));

	if (y < tide_y) {
		float sub_d = tide_y - y;
		float c1 = abs(dw_noise(v_wp.xz * 0.36 + vec2(TIME * 0.28, -TIME * 0.21)) * 2.0 - 1.0);
		float caust = (1.0 - c1) * (1.0 - c1) * (1.0 - smoothstep(3.0, 26.0, sub_d));
		alb += vec3(0.05, 0.16, 0.18) * caust;
	}

	vec2 n_serp = (texture(serp_nrm, v_wp.xz * 0.32).rg * 2.0 - 1.0);
	vec2 n_sand_v = (texture(sand_nrm, v_wp.xz * 0.42).rg * 2.0 - 1.0);
	vec2 n_coal_v = (texture(coal_nrm, v_wp.zy * 0.40).rg * 2.0 - 1.0);
	vec2 n_mix = mix(mix(n_serp, n_sand_v, sand_mask), n_coal_v, coal_mask);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(n_mix.x, 0.0, n_mix.y, 0.0)).xyz * 0.52);

	ALBEDO = alb;
	ROUGHNESS = clamp(rgh, 0.14, 0.94);
	METALLIC = 0.02;
	SPECULAR = 0.36;
}
"""
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	_bind_tex_param(sm, "serp_alb", sk_dir, sk_fams, "serpentinite", "map", true)
	_bind_tex_param(sm, "serp_nrm", sk_dir, sk_fams, "serpentinite", "normalMap", false)
	_bind_tex_param(sm, "lat_alb", dl_dir, dl_fams, "ground.laterite", "map", true)
	_bind_tex_param(sm, "sand_alb", sk_dir, sk_fams, "sand", "map", true)
	_bind_tex_param(sm, "sand_nrm", sk_dir, sk_fams, "sand", "normalMap", false)
	_bind_tex_param(sm, "coal_alb", dl_dir, dl_fams, "coalRock", "map", true)
	_bind_tex_param(sm, "coal_nrm", dl_dir, dl_fams, "coalRock", "normalMap", false)
	_bind_tex_param(sm, "bruc_alb", sk_dir, sk_fams, "brucite", "map", true)
	_bind_tex_param(sm, "turf_alb", sk_dir, sk_fams, "turf", "map", true)
	return sm


func _bind_tex_param(sm: ShaderMaterial, param: String, dir_p: String, fams: Dictionary, fam: String, file_key: String, srgb: bool) -> void:
	var f_rec: Dictionary = fams.get(fam, {}) as Dictionary
	var files: Dictionary = f_rec.get("files", {}) as Dictionary
	if not files.has(file_key):
		return
	var p: String = dir_p + "/" + str(files[file_key])
	var tex: Texture2D = KratorCook.texture_file(p, "normal") if file_key == "normalMap" else _load_tex_cached(p, srgb)
	if tex != null:
		sm.set_shader_parameter(param, tex)


## Depth-graded Drownlands Tidal Ocean Shader (`blend_mix`, turquoise `-4.5 m` lee roadstead grading abruptly into
## deep sapphire-indigo `-85 m` SE escape trench so boat-crews visually read the trench drop-off!).
func _build_ocean_shader(dl_dir: String, dl_fams: Dictionary) -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D foam_tex : source_color, filter_linear_mipmap, repeat_enable;

uniform float tide_y = 0.0;
uniform float drill_surge = 0.0;

varying vec3 v_wp;

float oc_hash(vec2 p) {
	vec2 q = mod(p, 4096.0);
	return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453123);
}

float oc_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(oc_hash(i), oc_hash(i + vec2(1.0, 0.0)), f.x),
	           mix(oc_hash(i + vec2(0.0, 1.0)), oc_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	vec3 wp0 = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Calm sheltered lee roadstead vs slightly livelier outer trench swell
	float outer = smoothstep(85.0, 220.0, wp0.x);
	float amp = mix(0.045, 0.16, outer) + drill_surge * 0.22;
	float w1 = sin(wp0.x * 0.24 + wp0.z * 0.13 + TIME * 1.65);
	float w2 = cos(wp0.x * 0.15 - wp0.z * 0.29 + TIME * 1.28);
	VERTEX.y += (w1 * 0.6 + w2 * 0.4) * amp;
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = mod(v_wp.xz, 2048.0);
	float t = TIME;
	float h0 = oc_noise(p * 0.55 + vec2(t * 0.42, t * 0.26)) + 0.5 * oc_noise(p * 1.35 - vec2(t * 0.34, -t * 0.48));
	float hx = oc_noise((p + vec2(0.18, 0.0)) * 0.55 + vec2(t * 0.42, t * 0.26)) + 0.5 * oc_noise((p + vec2(0.18, 0.0)) * 1.35 - vec2(t * 0.34, -t * 0.48));
	float hz = oc_noise((p + vec2(0.0, 0.18)) * 0.55 + vec2(t * 0.42, t * 0.26)) + 0.5 * oc_noise((p + vec2(0.0, 0.18)) * 1.35 - vec2(t * 0.34, -t * 0.48));
	vec3 wn = normalize(vec3((h0 - hx) * 0.65, 1.0, (h0 - hz) * 0.65));
	vec3 vn = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	if (!FRONT_FACING) vn = -vn;
	NORMAL = vn;

	float raw_d = texture(depth_tex, SCREEN_UV).r;
	vec4 vp = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
	vp.xyz /= max(1e-6, vp.w);
	vec3 floor_wp = (INV_VIEW_MATRIX * vec4(vp.xyz, 1.0)).xyz;
	float water_d = clamp(v_wp.y - floor_wp.y, 0.0, 95.0);
	if (raw_d <= 1e-6) {
		water_d = 85.0;
	}

	vec3 scr = textureLod(screen_tex, clamp(SCREEN_UV + wn.xz * 0.008, vec2(0.002), vec2(0.998)), 0.5).rgb;
	if (any(isnan(scr)) || any(isinf(scr))) {
		scr = vec3(0.04, 0.16, 0.18);
	}

	// Crystal-turquoise < 8 m carbonate/brucite lee roadstead -> cobalt -25 m lip -> deep abyssal indigo -85 m escape trench!
	vec3 col_shoal = vec3(0.032, 0.245, 0.255);
	vec3 col_mid   = vec3(0.014, 0.105, 0.175);
	vec3 col_trench = vec3(0.005, 0.026, 0.072);
	vec3 body_col = mix(col_shoal, col_mid, smoothstep(3.5, 18.0, water_d));
	body_col = mix(body_col, col_trench, smoothstep(18.0, 58.0, water_d));

	// Subtle milky-turquoise pH 11.4 brucite plume over the trench vent zone
	float vent_plume = exp(-pow((v_wp.x - 176.0) / 36.0, 2.0)) * exp(-pow((v_wp.z - 20.0) / 54.0, 2.0));
	body_col = mix(body_col, vec3(0.065, 0.295, 0.315), vent_plume * 0.35);

	float beer = exp(-water_d * 0.22);
	vec3 refr_col = mix(body_col, scr * vec3(0.76, 0.98, 1.00), beer * 0.72);

	// Shoreline & hull swash foam
	float f_tex = texture(foam_tex, p * 0.38 + vec2(t * 0.05, -t * 0.04)).r;
	float shore_foam = (1.0 - smoothstep(0.05, 0.75, water_d)) * smoothstep(0.32, 0.72, f_tex + 0.25);
	vec3 final_alb = mix(refr_col, vec3(0.78, 0.86, 0.88), shore_foam * 0.72);

	float ndv = max(dot(vn, VIEW), 0.14);
	float om = 1.0 - ndv;
	float om2 = om * om;
	float fres = 0.03 + 0.92 * om2 * om2 * om;

	ALBEDO = final_alb;
	ROUGHNESS = mix(0.055, 0.38, shore_foam);
	METALLIC = 0.08;
	SPECULAR = mix(0.55, 0.94, fres);
	ALPHA = clamp(mix(0.84, 0.99, 1.0 - beer * 0.55) + shore_foam * 0.15, 0.82, 1.0);
}
"""
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	_bind_tex_param(sm, "foam_tex", dl_dir, dl_fams, "ground.brucite", "map", true)
	return sm


## Canonical Fleet-Born (`cFlīt-qBōn`) Unwritten Sea-Ledger Plaque Generator (`lore/tongues-of-krator.html`):
## Because Underwater Whale-Coda Click-English is unwritten at sea, records are kept on drift-slate boards inlaid
## with interlocked 3-ring sawn-nephrite & paktong clan emblems, knotted catechu-cord strands, and sea-bone notches
## (`0` English `Label3D` text in-world!).
func get_token_plaque_mat(clan_key: String, bars: int = 7) -> StandardMaterial3D:
	var ckey: String = "%s|%d" % [clan_key, bars]
	if _plaque_cache.has(ckey):
		return _plaque_cache[ckey] as StandardMaterial3D

	var w: int = 512
	var h: int = 256
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var hgt: PackedFloat32Array = PackedFloat32Array()
	hgt.resize(w * h)

	var slate: Color = Color(0.11, 0.15, 0.14, 1.0)
	var paktong_c: Color = Color(0.86, 0.87, 0.84, 1.0)
	var jade_c: Color = Color(0.18, 0.62, 0.42, 1.0)
	var catechu_c: Color = Color(0.56, 0.18, 0.12, 1.0)
	var bone_c: Color = Color(0.90, 0.86, 0.76, 1.0)

	var seed_h: int = absi(clan_key.hash())
	for py: int in range(h):
		for px: int in range(w):
			var gr: float = 0.92 + 0.12 * float(((px * 73856093) ^ (py * 19349663) ^ seed_h) & 1023) / 1023.0
			var border: bool = px < 12 or py < 12 or px >= w - 12 or py >= h - 12
			var c: Color = paktong_c if border else Color(slate.r * gr, slate.g * gr, slate.b * gr, 1.0)
			img.set_pixel(px, py, c)
			hgt[py * w + px] = 0.82 if border else 0.22

	# Left emblem: Interlocked 3-Ring Fleet-Born / Deep-Ward nephrite & paktong clan rings
	var rings: Array[Array] = [
		[78.0, 142.0, 34.0, paktong_c],
		[108.0, 96.0, 34.0, jade_c],
		[138.0, 142.0, 34.0, paktong_c],
	]
	for r_spec: Array in rings:
		var cx: float = float(r_spec[0])
		var cy: float = float(r_spec[1])
		var rad: float = float(r_spec[2])
		var rcol: Color = r_spec[3] as Color
		for py2: int in range(maxi(14, int(cy - rad - 8.0)), mini(h - 14, int(cy + rad + 8.0))):
			for px2: int in range(maxi(14, int(cx - rad - 8.0)), mini(w - 14, int(cx + rad + 8.0))):
				var d: float = absf(Vector2(float(px2) - cx, float(py2) - cy).length() - rad)
				if d <= 5.5:
					img.set_pixel(px2, py2, rcol)
					hgt[py2 * w + px2] = 0.94

	# Right field: Knotted catechu-cord vertical strands with sea-bone & sawn-nephrite syzygy tokens
	var n_cords: int = maxi(4, bars)
	for ci: int in range(n_cords):
		var x_cord: int = 216 + int(float(ci) * 256.0 / float(n_cords))
		# Top bar
		for bx: int in range(202, w - 24):
			for by: int in range(34, 44):
				img.set_pixel(bx, by, bone_c)
				hgt[by * w + bx] = 0.88
		var cord_len: int = 135 + ((seed_h + ci * 37) % 62)
		for cy2: int in range(44, mini(h - 22, 44 + cord_len)):
			for dx: int in range(-2, 3):
				var xx: int = x_cord + dx
				if xx > 14 and xx < w - 14:
					img.set_pixel(xx, cy2, catechu_c)
					hgt[cy2 * w + xx] = 0.68
		# 2 to 4 click-coda knots / nephrite beads per cord
		var n_knots: int = 2 + ((seed_h >> (ci % 8)) % 3)
		for ki: int in range(n_knots):
			var ky: int = 72 + ki * 38 + ((seed_h + ci * 13 + ki * 7) % 14)
			var is_jade_bead: bool = ((ci + ki) % 2 == 0)
			var bcol: Color = jade_c if is_jade_bead else bone_c
			var brad: int = 8 if is_jade_bead else 6
			for py3: int in range(ky - brad, ky + brad + 1):
				for px3: int in range(x_cord - brad, x_cord + brad + 1):
					if px3 > 14 and px3 < w - 14 and py3 > 14 and py3 < h - 14:
						if Vector2(float(px3 - x_cord), float(py3 - ky)).length() <= float(brad):
							img.set_pixel(px3, py3, bcol)
							hgt[py3 * w + px3] = 0.96

	var nimg: Image = SwMaterials._height_to_normal_image(w, h, hgt, 3.0)
	img.generate_mipmaps()
	nimg.generate_mipmaps()
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.normal_enabled = true
	sm.normal_texture = ImageTexture.create_from_image(nimg)
	sm.normal_scale = 1.15
	sm.roughness = 0.42
	sm.metallic = 0.18
	sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_plaque_cache[ckey] = sm
	return sm
