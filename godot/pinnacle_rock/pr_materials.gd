extends "res://girder/gi_materials.gd"
## True 1:1 World-Metre PBR Material Library for Godot-Native Pinnacle Rock (`Tsé-Íí'áh` —
## Scale Model 5.1 `px = 1007, py = 686`, `-1,287.0 m` ASL, `1.879 atm`).
##
## Inherits all hyperjungle/savannah bark, foliage, flowing water, rain-ripple, UV2 procedural bevels,
## warm occupancy window shaders, and canonical `Tł'aai` normal-mapped plaque materials from
## `GirderMaterials` / `MavsRefugeMaterials`, while adding Pinnacle Rock's iconic cross-bedded Navajo
## red/ochre mesa sandstone, talus boulder, slickrock, subterranean Deep Root cavern stone, and
## tarred cliff-roost timber materials.


func build_all(repo_root: String) -> void:
	super.build_all(repo_root)

	var br_dir: String = repo_root + "/kits/beast-riders/tex"
	var br_fams: Dictionary = _read_fams(br_dir)
	var mr_dir: String = repo_root + "/settlements/mavs-refuge/tex"
	if not FileAccess.file_exists(mr_dir + "/pack.json"):
		mr_dir = repo_root + "/godot/data/mavs_refuge/tex"
	var mr_fams: Dictionary = _read_fams(mr_dir)

	# 1. Cross-Bedded Red & Ochre Navajo Sandstone (`Tsé-Íí'áh` 3-Tier Mesa, 10 Rim Fins, 16 Garden Spires & Talus)
	mats["mesa_sandstone"]      = _make_bedded_mesa_sandstone_mat(br_dir, br_fams, mr_dir, mr_fams)
	mats["mesa_cap_slickrock"]  = _make_world_pbr(br_dir, br_fams, "sandstone", Vector2(4.40, 4.40), Vector3(0.54, 0.27, 0.15), false, 0.0, 0.94, 0.16, 0.055)
	mats["mesa_talus_red"]      = _make_world_pbr(br_dir, br_fams, "sandstone", Vector2(3.40, 3.40), Vector3(0.46, 0.22, 0.125), false, 0.0, 0.96, 0.16, 0.065)
	mats["mesa_cut_ashlar"]     = _make_world_pbr(br_dir, br_fams, "sandstone", Vector2(1.92, 1.92), Vector3(0.50, 0.26, 0.145), false, 0.0, 0.92, 0.12, 0.048)
	mats["cavern_sandstone"]    = _make_world_pbr(br_dir, br_fams, "sandstone", Vector2(2.60, 2.60), Vector3(0.30, 0.16, 0.10), true,  0.03, 0.86, 0.14, 0.055)
	mats["standing_monolith"]   = _make_world_pbr(mr_dir, mr_fams, "rock",      Vector2(2.20, 2.80), Vector3(0.38, 0.24, 0.16), false, 0.02, 0.90, 0.14, 0.060)

	# 2. Savanna-Ecotone Dry Grass, Terraced Crop Loam & Roost Tarred Timber
	mats["terrace_loam"]        = _make_world_pbr(mr_dir, mr_fams, "rock",      Vector2(2.80, 2.80), Vector3(0.24, 0.16, 0.10), false, 0.0, 0.96, 0.14, 0.025)
	mats["crop_fonio_gold"]     = _make_world_pbr(mr_dir, mr_fams, "thatch",    Vector2(2.20, 2.20), Vector3(0.48, 0.38, 0.14), false, 0.0, 0.96, 0.14, 0.0)
	mats["crop_millet_green"]   = _make_world_pbr(mr_dir, mr_fams, "leafy",     Vector2(2.00, 2.00), Vector3(0.18, 0.36, 0.08), false, 0.0, 0.94, 0.14, 0.0)
	mats["roost_tar_timber"]    = _make_world_pbr(mr_dir, mr_fams, "timber",    Vector2(1.80, 2.90), Vector3(0.13, 0.095, 0.072), false, 0.03, 0.90, 0.10, 0.035)


func _make_bedded_mesa_sandstone_mat(
	br_dir: String,
	br_fams: Dictionary,
	mr_dir: String,
	mr_fams: Dictionary
) -> ShaderMaterial:
	# Triplanar world-metre Navajo cross-bedded sandstone with horizontal sedimentary strata bands,
	# dark desert-varnish streaks on steep vertical faces, and zero `pow(abs(n), vec3(k))` NaNs!
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D rock_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_rgh : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n2 = v_wn * v_wn;
	vec3 w = n2 * n2 * n2;
	w /= max(1e-5, w.x + w.y + w.z);

	vec2 uv_x = v_wp.zy * vec2(0.18, 0.22);
	vec2 uv_y = v_wp.xz * vec2(0.16, 0.16);
	vec2 uv_z = v_wp.xy * vec2(0.18, 0.22);

	vec3 alb = texture(rock_alb, uv_x).rgb * w.x
		+ texture(rock_alb, uv_y).rgb * w.y
		+ texture(rock_alb, uv_z).rgb * w.z;
	float rgh = texture(rock_rgh, uv_x).r * w.x
		+ texture(rock_rgh, uv_y).r * w.y
		+ texture(rock_rgh, uv_z).r * w.z;
	vec3 nrm = texture(rock_nrm, uv_x).rgb * w.x
		+ texture(rock_nrm, uv_y).rgb * w.y
		+ texture(rock_nrm, uv_z).rgb * w.z;

	// Horizontal sedimentary bedding strata (`5..9 m` major beds + `1.1 m` cross-laminae)
	float bed_y = v_wp.y + 3.2 * sin(v_wp.x * 0.011 + v_wp.z * 0.009);
	float strata = 0.5 + 0.5 * sin(bed_y * 0.92 + 0.7 * sin(bed_y * 0.23));
	float fine_bed = 0.5 + 0.5 * sin(bed_y * 4.8);
	vec3 warm_red = vec3(0.56, 0.23, 0.125);
	vec3 ochre_buff = vec3(0.64, 0.36, 0.195);
	vec3 varnish_dk = vec3(0.24, 0.11, 0.075);

	vec3 base_col = mix(warm_red, ochre_buff, clamp(strata * 0.72 + fine_bed * 0.28, 0.0, 1.0));
	// Desert-varnish vertical streaks on sheer cliff walls (`1.0 - abs(v_wn.y)`)
	float cliff_k = clamp(1.0 - abs(v_wn.y), 0.0, 1.0);
	float streak = 0.5 + 0.5 * sin(v_wp.x * 0.17 - v_wp.z * 0.19 + sin(v_wp.y * 0.05) * 1.4);
	base_col = mix(base_col, varnish_dk, cliff_k * smoothstep(0.62, 0.95, streak) * 0.42);

	float lum = clamp(dot(alb, vec3(0.299, 0.587, 0.114)) / 0.52, 0.52, 1.48);
	ALBEDO = base_col * lum;
	ROUGHNESS = clamp(rgh * 0.85 + 0.18, 0.68, 0.98);
	METALLIC = 0.0;
	SPECULAR = 0.22;
	NORMAL_MAP = nrm;
	NORMAL_MAP_DEPTH = 0.82;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var use_dir: String = br_dir
	var fam_d: Dictionary = br_fams.get("sandstone", {}) as Dictionary
	if fam_d.is_empty():
		use_dir = mr_dir
		fam_d = mr_fams.get("rock", {}) as Dictionary
	var files: Dictionary = fam_d.get("files", {}) as Dictionary
	sm.set_shader_parameter("rock_alb", KratorKmat._tex(use_dir + "/" + str(files.get("map", "rock.albedo.webp")), tex_cache))
	sm.set_shader_parameter("rock_nrm", KratorKmat._tex(use_dir + "/" + str(files.get("normalMap", "rock.normal.webp")), tex_cache))
	sm.set_shader_parameter("rock_rgh", KratorKmat._tex(use_dir + "/" + str(files.get("roughnessMap", "rock.rough.webp")), tex_cache))
	return sm
