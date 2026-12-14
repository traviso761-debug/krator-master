extends "res://girder/gi_materials.gd"
## True 1:1 World-Metre PBR Material Library for Godot-Native Pinnacle Rock (`Tsé-Íí'áh` —
## Scale Model 5.1 `px = 1007, py = 686`, `-1,287.0 m` ASL, `1.879 atm`).
##
## Uses the canonical `biomes/necanyons/tex` PBR maps (`rock.top` slickrock, `rock.cap` cracked
## sandstone, `rock.stack` Navajo cross-bedded cliff stone, `rock.wall` desert-varnish face,
## `rock.red` red sandstone, and `ground.talus` red soil) with dual-scale irrational-angle
## stochastic anti-tiling on horizontal slickrock caps (zero linear plank/bedding artifacts!)
## and vertex-AO + screen-space curvature edge beveling on all multi-bed mesas, fins, and spires.


func build_all(repo_root: String) -> void:
	super.build_all(repo_root)

	var nc_dir: String = repo_root + "/biomes/necanyons/tex"
	var nc_fams: Dictionary = _read_fams(nc_dir)
	var br_dir: String = repo_root + "/kits/beast-riders/tex"
	var br_fams: Dictionary = _read_fams(br_dir)
	var mr_dir: String = repo_root + "/settlements/mavs-refuge/tex"
	if not FileAccess.file_exists(mr_dir + "/pack.json"):
		mr_dir = repo_root + "/godot/data/mavs_refuge/tex"
	var mr_fams: Dictionary = _read_fams(mr_dir)

	# 1. Cross-Bedded Navajo Sandstone Cliffs/Stacks & Dual-Scale Stochastic Slickrock Mesa Caps
	mats["mesa_sandstone"]      = _make_bedded_mesa_sandstone_mat(nc_dir, nc_fams, br_dir, br_fams)
	mats["mesa_cap_slickrock"]  = _make_mesa_slickrock_top_mat(nc_dir, nc_fams, br_dir, br_fams)
	mats["mesa_talus_red"]      = _make_world_pbr(nc_dir, nc_fams, "rock.red",   Vector2(3.60, 3.60), Vector3(0.48, 0.23, 0.13), false, 0.0, 0.98, 0.18, 0.045)
	mats["mesa_cut_ashlar"]     = _make_world_pbr(nc_dir, nc_fams, "rock.cap",   Vector2(2.10, 2.10), Vector3(0.50, 0.26, 0.15), false, 0.0, 0.92, 0.14, 0.042)
	# the Deep Root's hewn rock: the cap's sandstone cut back, darker underground (the varnished wall set streaks like bark)
	mats["cavern_sandstone"]    = _make_world_pbr(nc_dir, nc_fams, "rock.cap",   Vector2(2.40, 2.40), Vector3(0.37, 0.19, 0.11), false, 0.02, 0.94, 0.16, 0.048)
	mats["standing_monolith"]   = _make_world_pbr(nc_dir, nc_fams, "rock.cap",   Vector2(2.20, 2.80), Vector3(0.42, 0.24, 0.15), false, 0.02, 0.94, 0.14, 0.055)

	# 2. Savanna-Ecotone Dry Grass, Terraced Crop Loam & Roost Tarred Timber
	mats["terrace_loam"]        = _make_world_pbr(nc_dir, nc_fams, "ground.talus", Vector2(3.20, 3.20), Vector3(0.28, 0.17, 0.11), false, 0.0, 0.95, 0.16, 0.0)
	mats["crop_fonio_gold"]     = _make_world_pbr(mr_dir, mr_fams, "thatch",       Vector2(2.20, 2.20), Vector3(0.48, 0.38, 0.14), false, 0.0, 0.96, 0.14, 0.0)
	mats["crop_millet_green"]   = _make_world_pbr(mr_dir, mr_fams, "leafy",        Vector2(2.00, 2.00), Vector3(0.18, 0.36, 0.08), false, 0.0, 0.94, 0.14, 0.0)
	mats["roost_tar_timber"]    = _make_world_pbr(mr_dir, mr_fams, "timber",       Vector2(1.80, 2.90), Vector3(0.13, 0.095, 0.072), false, 0.03, 0.90, 0.10, 0.035)


func _make_mesa_slickrock_top_mat(
	nc_dir: String,
	nc_fams: Dictionary,
	br_dir: String,
	br_fams: Dictionary
) -> ShaderMaterial:
	# Dual-scale, irrational-rotation stochastic `ground.slickrock` (`rock.top`) + `sandstone_cracks`
	# (`rock.cap`) + wind-blown red sandy hollows (`ground.talus`) — eliminates all linear tiling or
	# parallel bedding-stripe artifacts across horizontal mesa tops!
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D top_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D top_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D top_rgh : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D cap_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cap_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cap_rgh : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D sand_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying float v_ao;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float fbm2(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.80, -0.60), vec2(0.60, 0.80));
	for (int i = 0; i < 4; i++) {
		v += a * vnoise(p);
		p = rot * p * 2.03 + vec2(13.7, -9.2);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_ao = clamp(COLOR.r, 0.35, 1.0);
}

void fragment() {
	// Two non-commensurate rotated UV frames so zero linear grain or periodic seams ever form
	mat2 r1 = mat2(vec2(0.929, -0.370), vec2(0.370, 0.929));
	mat2 r2 = mat2(vec2(-0.332, -0.943), vec2(0.943, -0.332));
	vec2 uv_a = (r1 * v_wp.xz) * 0.145;
	vec2 uv_b = (r2 * v_wp.xz) * 0.053 + vec2(7.3, -4.1);
	vec2 uv_cap = (r1 * v_wp.xz) * 0.088 + vec2(-3.4, 11.2);
	vec2 uv_snd = (r2 * v_wp.xz) * 0.115;

	float macro_m = smoothstep(0.32, 0.68, fbm2(v_wp.xz * 0.022));
	float crack_m = smoothstep(0.46, 0.78, fbm2(v_wp.xz * 0.048 + vec2(31.0, -17.0)));
	float sand_m  = smoothstep(0.56, 0.84, fbm2(v_wp.xz * 0.035 - vec2(19.0, 42.0)));

	vec3 alb_top = mix(texture(top_alb, uv_a).rgb, texture(top_alb, uv_b).rgb, macro_m);
	vec3 nrm_top = normalize(mix(texture(top_nrm, uv_a).rgb * 2.0 - 1.0, texture(top_nrm, uv_b).rgb * 2.0 - 1.0, macro_m));
	float rgh_top = mix(texture(top_rgh, uv_a).r, texture(top_rgh, uv_b).r, macro_m);

	vec3 alb_cap = texture(cap_alb, uv_cap).rgb;
	vec3 nrm_cap = texture(cap_nrm, uv_cap).rgb * 2.0 - 1.0;
	float rgh_cap = texture(cap_rgh, uv_cap).r;

	vec3 alb = mix(alb_top, alb_cap, crack_m * 0.55);
	vec3 nrm = normalize(mix(nrm_top, nrm_cap, crack_m * 0.55));
	float rgh = mix(rgh_top, rgh_cap, crack_m * 0.50);

	// Warm Navajo red-ochre slickrock & wind-blown red soil pockets
	float lum = clamp(dot(alb, vec3(0.299, 0.587, 0.114)) / 0.48, 0.62, 1.38);
	vec3 slick_tint = mix(vec3(0.50, 0.25, 0.145), vec3(0.58, 0.31, 0.18), macro_m);
	vec3 sand_col = texture(sand_alb, uv_snd).rgb * vec3(0.92, 0.66, 0.50);
	vec3 col = mix(slick_tint * lum, sand_col * 0.72 + vec3(0.44, 0.21, 0.12) * 0.48, sand_m * 0.45);

	ALBEDO = col * mix(0.55, 1.0, v_ao);
	ROUGHNESS = clamp(rgh * 0.86 + 0.16 + sand_m * 0.08, 0.70, 0.98);
	METALLIC = 0.0;
	SPECULAR = 0.20;
	NORMAL_MAP = nrm * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 0.78;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var top_f: Dictionary = (nc_fams.get("rock.top", br_fams.get("yard", {})) as Dictionary).get("files", {}) as Dictionary
	var cap_f: Dictionary = (nc_fams.get("rock.cap", br_fams.get("stone", {})) as Dictionary).get("files", {}) as Dictionary
	var snd_f: Dictionary = (nc_fams.get("ground.talus", br_fams.get("yard", {})) as Dictionary).get("files", {}) as Dictionary
	var use_nc: String = nc_dir if not nc_fams.is_empty() else br_dir
	sm.set_shader_parameter("top_alb", KratorKmat._tex(use_nc + "/" + str(top_f.get("map", "rock.top.albedo.webp")), tex_cache))
	sm.set_shader_parameter("top_nrm", KratorKmat._tex(use_nc + "/" + str(top_f.get("normalMap", "rock.top.normal.webp")), tex_cache))
	sm.set_shader_parameter("top_rgh", KratorKmat._tex(use_nc + "/" + str(top_f.get("roughnessMap", "rock.top.rough.webp")), tex_cache))
	sm.set_shader_parameter("cap_alb", KratorKmat._tex(use_nc + "/" + str(cap_f.get("map", "rock.cap.albedo.webp")), tex_cache))
	sm.set_shader_parameter("cap_nrm", KratorKmat._tex(use_nc + "/" + str(cap_f.get("normalMap", "rock.cap.normal.webp")), tex_cache))
	sm.set_shader_parameter("cap_rgh", KratorKmat._tex(use_nc + "/" + str(cap_f.get("roughnessMap", "rock.cap.rough.webp")), tex_cache))
	sm.set_shader_parameter("sand_alb", KratorKmat._tex(use_nc + "/" + str(snd_f.get("map", "ground.talus.albedo.webp")), tex_cache))
	return sm


func _make_bedded_mesa_sandstone_mat(
	nc_dir: String,
	nc_fams: Dictionary,
	br_dir: String,
	br_fams: Dictionary
) -> ShaderMaterial:
	# Monument-Valley / Navajo / Wingate sandstone shader for all 3 Mesa Tiers, 10 Rim Fins,
	# 16 Garden Pinnacles, 7 Buttress Spurs & Balanced Rocks:
	#   - Triplanar `rock.stack` (`navajo`) + `rock.wall` (`varnish`) on vertical cliffs
	#   - Smoothly transitions to `rock.top` (`slickrock`) on beveled ledges & rounded hoodoo caps (`v_wn.y > 0.48`)
	#   - Non-periodic FBM eolian stratigraphy (thick massive cliff units + dipped cross-beds + recessed shale partings)
	#   - Manganese/iron-oxide desert-varnish curtains, vertex-color crevice AO (`COLOR.r`), and screen-space bevel rim highlight!
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D stack_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stack_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stack_rgh : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D varn_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D varn_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D cap_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cap_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn;
varying float v_ao;

float hash11(float p) {
	return fract(sin(p * 127.1) * 43758.5453123);
}

float n1(float x) {
	float i = floor(x);
	float f = fract(x);
	return mix(hash11(i), hash11(i + 1.0), f * f * (3.0 - 2.0 * f));
}

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float n2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_ao = clamp(COLOR.r, 0.32, 1.0);
}

void fragment() {
	vec3 nw = normalize(v_wn);
	vec3 n_sq = nw * nw;
	vec3 w = n_sq * n_sq;
	w /= max(1e-5, w.x + w.y + w.z);

	// Dual-detail triplanar UVs: fine Navajo grain (6 m) + broad cliff face macro breakup (24 m)
	vec2 uv_x = v_wp.zy * vec2(0.145, 0.175);
	vec2 uv_y = (mat2(vec2(0.92, -0.39), vec2(0.39, 0.92)) * v_wp.xz) * 0.135;
	vec2 uv_z = v_wp.xy * vec2(0.145, 0.175);

	vec3 alb_wall = texture(stack_alb, uv_x).rgb * w.x + texture(stack_alb, uv_z).rgb * w.z;
	vec3 nrm_wall = texture(stack_nrm, uv_x).rgb * w.x + texture(stack_nrm, uv_z).rgb * w.z;
	float rgh_wall = texture(stack_rgh, uv_x).r * w.x + texture(stack_rgh, uv_z).r * w.z;

	vec3 alb_varn = texture(varn_alb, uv_x * 0.42).rgb * w.x + texture(varn_alb, uv_z * 0.42).rgb * w.z;
	vec3 nrm_varn = texture(varn_nrm, uv_x * 0.42).rgb * w.x + texture(varn_nrm, uv_z * 0.42).rgb * w.z;

	vec3 alb_top = texture(cap_alb, uv_y).rgb * w.y;
	vec3 nrm_top = texture(cap_nrm, uv_y).rgb * w.y;

	float macro_wall = smoothstep(0.30, 0.72, n2(vec2(v_wp.x * 0.028 - v_wp.z * 0.024, v_wp.y * 0.035)));
	vec3 alb_tex = mix(alb_wall, alb_varn, macro_wall * 0.45) + alb_top;
	vec3 nrm_tex = mix(nrm_wall, nrm_varn, macro_wall * 0.45) + nrm_top;

	// Non-periodic eolian sandstone stratigraphy (replaces synthetic uniform sine-wave bands!)
	float warp = 4.6 * (n2(v_wp.xz * 0.0085) - 0.5) + 1.8 * (n2(v_wp.xz * 0.032 + vec2(7.1, -3.8)) - 0.5);
	// Cross-bedding foreset dip varying across ancient dune sets
	float dip = 2.4 * sin(v_wp.x * 0.022 + v_wp.z * 0.017 + 3.0 * n1(v_wp.y * 0.045));
	float y_strat = v_wp.y + warp + dip;
	float unit_coarse = n1(y_strat * 0.055) * 0.62 + n1(y_strat * 0.14 + 17.3) * 0.38;
	float bed_med = n1(y_strat * 0.38 + 41.2);
	float parting = smoothstep(0.84, 0.97, n1(y_strat * 0.62 + 9.4));

	vec3 wingate_red   = vec3(0.53, 0.215, 0.118);
	vec3 navajo_ochre  = vec3(0.64, 0.345, 0.188);
	vec3 sun_bleached  = vec3(0.69, 0.435, 0.255);
	vec3 shale_parting = vec3(0.28, 0.115, 0.075);
	vec3 desert_varn   = vec3(0.18, 0.088, 0.068);

	vec3 rock_col = mix(wingate_red, navajo_ochre, smoothstep(0.26, 0.74, unit_coarse));
	rock_col = mix(rock_col, sun_bleached, smoothstep(0.68, 0.94, bed_med) * 0.48);
	rock_col = mix(rock_col, shale_parting, parting * 0.52);

	// Manganese-iron desert varnish streaks down sheer faces (`cliff_k`) + wind-scoured warm ledges (`ledge_k`)
	float cliff_k = clamp(1.0 - abs(nw.y), 0.0, 1.0);
	float ledge_k = smoothstep(0.45, 0.88, nw.y);
	float streak_u = n2(vec2((v_wp.x * 0.085 - v_wp.z * 0.092), v_wp.y * 0.012)) * 0.65
		+ n2(vec2((v_wp.x * 0.26 + v_wp.z * 0.24), v_wp.y * 0.025)) * 0.35;
	float varnish_mask = cliff_k * smoothstep(0.56, 0.86, streak_u) * smoothstep(245.0, 290.0, v_wp.y + 45.0);
	rock_col = mix(rock_col, desert_varn, varnish_mask * 0.56);
	rock_col = mix(rock_col, mix(wingate_red, sun_bleached, 0.42), ledge_k * 0.45);

	// Screen-space curvature edge bevel highlight + baked vertex-AO crevice darkening (`v_ao`)
	float curv = clamp(length(fwidth(nw)) * 2.4, 0.0, 1.0);
	rock_col = mix(rock_col, sun_bleached * 1.06, curv * 0.24 * v_ao);

	float tex_lum = clamp(dot(alb_tex, vec3(0.299, 0.587, 0.114)) / 0.48, 0.58, 1.42);
	ALBEDO = rock_col * tex_lum * mix(0.42, 1.0, v_ao);
	ROUGHNESS = clamp((rgh_wall + w.y * 0.85) * 0.82 + 0.18 - varnish_mask * 0.14 + (1.0 - v_ao) * 0.12, 0.58, 0.98);
	METALLIC = varnish_mask * 0.05;
	SPECULAR = mix(0.22, 0.38, varnish_mask);
	NORMAL_MAP = clamp(nrm_tex, vec3(0.0), vec3(1.0));
	NORMAL_MAP_DEPTH = 0.92;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var use_nc: String = nc_dir if not nc_fams.is_empty() else br_dir
	var st_f: Dictionary = (nc_fams.get("rock.stack", br_fams.get("navajo", {})) as Dictionary).get("files", {}) as Dictionary
	var vn_f: Dictionary = (nc_fams.get("rock.wall", br_fams.get("sandstone", {})) as Dictionary).get("files", {}) as Dictionary
	var cp_f: Dictionary = (nc_fams.get("rock.top", br_fams.get("yard", {})) as Dictionary).get("files", {}) as Dictionary
	sm.set_shader_parameter("stack_alb", KratorKmat._tex(use_nc + "/" + str(st_f.get("map", "rock.stack.albedo.webp")), tex_cache))
	sm.set_shader_parameter("stack_nrm", KratorKmat._tex(use_nc + "/" + str(st_f.get("normalMap", "rock.stack.normal.webp")), tex_cache))
	sm.set_shader_parameter("stack_rgh", KratorKmat._tex(use_nc + "/" + str(st_f.get("roughnessMap", "rock.stack.rough.webp")), tex_cache))
	sm.set_shader_parameter("varn_alb", KratorKmat._tex(use_nc + "/" + str(vn_f.get("map", "rock.wall.albedo.webp")), tex_cache))
	sm.set_shader_parameter("varn_nrm", KratorKmat._tex(use_nc + "/" + str(vn_f.get("normalMap", "rock.wall.normal.webp")), tex_cache))
	sm.set_shader_parameter("cap_alb", KratorKmat._tex(use_nc + "/" + str(cp_f.get("map", "rock.top.albedo.webp")), tex_cache))
	sm.set_shader_parameter("cap_nrm", KratorKmat._tex(use_nc + "/" + str(cp_f.get("normalMap", "rock.top.normal.webp")), tex_cache))
	return sm
