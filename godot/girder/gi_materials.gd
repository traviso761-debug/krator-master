class_name GirderMaterials
extends MavsRefugeMaterials
## True 1:1 World-Metre PBR Material Library for Godot-Native Girder (`Gördar` — Scale Model 5.1
## `px = 1039, py = 869`, `-1,386.4 m` ASL, `1.903 atm`).
##
## Inherits all hyperjungle bark/foliage/water/rain-ripple shaders, UV2 procedural chamfer bevels,
## and the canonical `Tł'aai` (`lore/tongues-of-krator.html`) normal-mapped plaque generator from
## `MavsRefugeMaterials`, while binding Girder's cyclopean Ancient steel-and-concrete ruin textures
## and Javanese/Norse/Beast-Rider Tajug Hall & palisade materials from `settlements/girder/tex/`.


func build_all(repo_root: String) -> void:
	super.build_all(repo_root)

	var gi_dir: String = repo_root + "/settlements/girder/tex"
	if not FileAccess.file_exists(gi_dir + "/pack.json"):
		gi_dir = repo_root + "/godot/data/girder/tex"
	var gi_fams: Dictionary = _read_fams(gi_dir)
	var cat_dir: String = repo_root + "/kits/catalog/tex"
	var cat_fams: Dictionary = _read_fams(cat_dir)

	# 1. Cyclopean Ancient Ruin Materials (`30-storey` Weathering Steel Columns, Girders, X-Braces & Board-Formed Concrete)
	mats["rust_steel"]       = _make_world_pbr(gi_dir, gi_fams, "rust",     Vector2(2.60, 2.60), Vector3(0.36, 0.16, 0.085), false, 0.42, 0.88, 0.14, 0.048)
	mats["rust_dark"]        = _make_world_pbr(gi_dir, gi_fams, "rust",     Vector2(2.40, 2.40), Vector3(0.24, 0.105, 0.058), false, 0.48, 0.90, 0.14, 0.045)
	mats["rust_warm"]        = _make_world_pbr(gi_dir, gi_fams, "rust",     Vector2(2.80, 2.80), Vector3(0.46, 0.20, 0.095), false, 0.36, 0.86, 0.14, 0.045)
	mats["rust_rebar"]       = _make_world_pbr(gi_dir, gi_fams, "rust",     Vector2(0.80, 0.80), Vector3(0.30, 0.13, 0.065), false, 0.52, 0.84, 0.08, 0.020)

	mats["concrete_slab"]    = _make_world_pbr(gi_dir, gi_fams, "concrete", Vector2(3.00, 3.00), Vector3(0.46, 0.44, 0.40), false, 0.02, 0.94, 0.14, 0.042)
	mats["concrete_core"]    = _make_world_pbr(gi_dir, gi_fams, "concrete", Vector2(2.80, 2.80), Vector3(0.35, 0.34, 0.31), false, 0.02, 0.96, 0.14, 0.040)
	mats["concrete_plinth"]  = _make_world_pbr(gi_dir, gi_fams, "concrete", Vector2(2.60, 2.60), Vector3(0.40, 0.38, 0.35), false, 0.02, 0.95, 0.14, 0.045)

	# 2. Fortified Palisade, Tajug Assembly Hall & Laterite Country Roads
	mats["tarred_stake"]     = _make_world_pbr(gi_dir, gi_fams, "timber",   Vector2(1.60, 2.80), Vector3(0.11, 0.085, 0.068), false, 0.03, 0.92, 0.10, 0.032)
	mats["totem_carved"]     = _make_world_pbr(gi_dir, gi_fams, "timber",   Vector2(1.40, 2.20), Vector3(0.44, 0.18, 0.095), false, 0.05, 0.86, 0.10, 0.036)
	mats["bone_inlay"]       = _make_world_pbr(cat_dir, cat_fams, "bone",   Vector2(1.40, 1.40), Vector3(0.76, 0.71, 0.60), false, 0.04, 0.78, 0.08, 0.028)
	mats["road_laterite"]    = _make_world_pbr(gi_dir, gi_fams, "rock",     Vector2(3.20, 3.20), Vector3(0.38, 0.22, 0.14), false, 0.01, 0.96, 0.16, 0.030)
	mats["paddy_mud"]        = _make_world_pbr(gi_dir, gi_fams, "rock",     Vector2(2.40, 2.40), Vector3(0.18, 0.16, 0.12), true,  0.04, 0.42, 0.10, 0.020)

	# 3. Non-Clipping Tower Hanging Liana Materials (root-pinned at `UV.y = 0`, gentle outward-biased breeze!)
	var hj_dir: String = repo_root + "/biomes/hyperjungle/tex"
	if not FileAccess.file_exists(hj_dir + "/pack.json"):
		hj_dir = repo_root + "/godot/data/mavs_refuge/hyperjungle_tex"
	var mr_dir: String = repo_root + "/settlements/mavs-refuge/tex"
	if not FileAccess.file_exists(mr_dir + "/pack.json"):
		mr_dir = repo_root + "/godot/data/mavs_refuge/tex"
	var hj_fams: Dictionary = _read_fams(hj_dir)
	var mr_fams: Dictionary = _read_fams(mr_dir)
	mats["tower_liana"]     = _make_tower_liana_mat(hj_dir, hj_fams, "liana", mr_dir, mr_fams, Vector3(0.10, 0.30, 0.08))
	mats["tower_liana_alt"] = _make_tower_liana_mat(hj_dir, hj_fams, "leaf2", mr_dir, mr_fams, Vector3(0.13, 0.34, 0.09))


func _make_tower_liana_mat(
	hj_dir: String,
	hj_fams: Dictionary,
	fam: String,
	mr_dir: String,
	mr_fams: Dictionary,
	tint: Vector3
) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D leaf_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 leaf_tint = vec3(0.10, 0.30, 0.08);

varying float v_dist;
varying float v_seed;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_seed = fract(sin(dot(floor(wp.xz * 0.23 + vec2(wp.y * 0.13)), vec2(12.9898, 78.233))) * 43758.5453);
	// Root (`UV.y = 0`) is 100% pinned to the concrete slab lip; lower tips (`UV.y -> 1`) flutter gently
	// along the wall tangent + strictly outward (`UV2.xy = outward XZ`), NEVER clipping inward into slabs!
	float tip_w = UV.y * UV.y;
	vec2 out_xz = UV2;
	if (dot(out_xz, out_xz) < 0.01) {
		out_xz = normalize(vec2(NORMAL.x, NORMAL.z) + vec2(1e-4, 0.0));
	} else {
		out_xz = normalize(out_xz);
	}
	vec2 tan_xz = vec2(-out_xz.y, out_xz.x);
	float breeze_t = sin(TIME * 1.15 + wp.y * 0.19 + v_seed * 6.283) * 0.055 * tip_w;
	float breeze_out = (0.5 + 0.5 * cos(TIME * 0.85 + wp.x * 0.11 + wp.z * 0.11 + v_seed * 4.1)) * 0.045 * tip_w;
	wp.xz += tan_xz * breeze_t + out_xz * breeze_out;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	v_dist = length(CAMERA_POSITION_WORLD - wp);
}

void fragment() {
	vec4 tx = texture(leaf_tex, UV);
	float eff_a = tx.a * (1.0 + clamp(v_dist / 520.0, 0.0, 1.25));
	if (eff_a < 0.40) {
		discard;
	}
	float lum = clamp(dot(tx.rgb, vec3(0.299, 0.587, 0.114)) / 0.66, 0.28, 1.45);
	vec3 col = leaf_tint * lum * (0.90 + 0.22 * v_seed);
	ALBEDO = col;
	ROUGHNESS = clamp(texture(rgh_tex, UV).r + 0.22, 0.48, 0.95);
	SPECULAR = 0.18;
	BACKLIGHT = col * 0.34;
	NORMAL_MAP = texture(nrm_tex, UV).rgb;
	NORMAL_MAP_DEPTH = 0.42;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var use_dir: String = mr_dir
	var map_f: String = "leafy.albedo.webp"
	if hj_fams.has(fam):
		var files: Dictionary = (hj_fams[fam] as Dictionary).get("files", {}) as Dictionary
		var cand: String = str(files.get("map", ""))
		if cand != "" and FileAccess.file_exists(hj_dir + "/" + cand):
			use_dir = hj_dir
			map_f = cand
	var mr_leaf: Dictionary = (mr_fams.get("leafy", {}) as Dictionary).get("files", {}) as Dictionary
	sm.set_shader_parameter("leaf_tex", KratorKmat._tex(use_dir + "/" + map_f, tex_cache))
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(mr_dir + "/" + str(mr_leaf.get("normalMap", "leafy.normal.webp")), tex_cache))
	sm.set_shader_parameter("rgh_tex", KratorKmat._tex(mr_dir + "/" + str(mr_leaf.get("roughnessMap", "leafy.rough.webp")), tex_cache))
	sm.set_shader_parameter("leaf_tint", tint)
	return sm
