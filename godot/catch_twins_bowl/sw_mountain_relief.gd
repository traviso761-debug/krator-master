extends RefCounted
## SE OUTER WALL, STALKER RANGE / GATE & SHARED CORDILLERAN NATURAL-EROSION MOUNTAIN ENGINE
## (`godot/catch_twins_bowl/sw_mountain_relief.gd`).
##
## Replaces polar-tube cone geometry with true 2D continuous heightfield ridged-multifractal &
## dendritic-gully eroded mountain ranges, bowed glacial cirque amphitheatres (with recessed
## U-shaped hanging-valley waterfall gorges), triangular fault-mirror faceted escarpments, and
## broad-base intersecting-arête pyramidal massifs:
##   - Near (0-95 m)   : Grounded angular frost-riven felsenmeer & lateral-moraine boulder fields,
##                       weathered granite tors, talus blocks (zero floating rocks) & aufeis shore ice.
##   - Mid (95-520 m)  : Continuous `88x52` 2D heightfield cordilleran ranges & bowed cirque headwalls
##                       with incised upper V/U-gullies transitioning into convex basal scree/talus
##                       debris fans, vertical dihedral crag jointing, and snow packed strictly into
##                       concave couloirs, hanging benches & leeward cornices (zero frosting caps!).
##   - Far (520-1650 m): Broad-shouldered 2D heightfield pyramidal snow-couloir cordilleran massifs
##                       framing the distant horizon.

const CtbLiving := preload("res://catch_twins_bowl/ctb_caravans_and_fauna.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")
const KBuildCache := preload("res://krator/kbuild_cache.gd")

const CORDILLERAN_ROCK_SHADER_CODE := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D rock_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_rough : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scree_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_rock_normal = false;
uniform bool has_rock_rough = false;
uniform bool has_snow_tex = false;
uniform bool has_scree_tex = false;

uniform vec3 rock_tint : source_color = vec3(0.58, 0.56, 0.54);
uniform vec3 strata_dark : source_color = vec3(0.28, 0.28, 0.30);
uniform vec3 scree_tint : source_color = vec3(0.66, 0.64, 0.60);
uniform vec3 foothill_tint : source_color = vec3(0.24, 0.27, 0.19);
uniform float foothill_strength = 0.42;
uniform float base_rough = 0.84;
uniform float base_metal = 0.03;
uniform float tri_scale = 0.046;
uniform float snow_amount = 1.0;
uniform float fault_mirror_mode = 0.0;

varying vec3 v_wpos;
varying vec3 v_wnrm;

float mhash(vec2 p) {
	return fract(sin(dot(mod(p, 4096.0), vec2(127.1, 311.7))) * 43758.5453123);
}

float mvnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mhash(i), mhash(i + vec2(1.0, 0.0)), f.x),
		mix(mhash(i + vec2(0.0, 1.0)), mhash(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

vec4 tri_sample(sampler2D tex, vec3 p, vec3 w, float sc) {
	vec3 q = p * sc;
	return texture(tex, q.zy) * w.x + texture(tex, q.xz) * w.y + texture(tex, q.xy) * w.z;
}

void vertex() {
	v_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 wn0 = MODEL_NORMAL_MATRIX * NORMAL;
	v_wnrm = length(wn0) > 1e-5 ? normalize(wn0) : vec3(0.0, 1.0, 0.0);
}

void fragment() {
	vec3 wn = normalize(v_wnrm);
	// SPIR-V-safe triplanar weights (never pow(0, k))
	vec3 wn2 = wn * wn;
	vec3 tw = wn2 * wn2;
	tw /= max(tw.x + tw.y + tw.z, 1e-4);

	// 3-scale world-triplanar rock sampling (22 m macro blocks + 5.2 m fracture slabs + 1.4 m close clasts)
	vec3 r_mac = tri_sample(rock_albedo, v_wpos, tw, tri_scale).rgb;
	vec3 r_mid = tri_sample(rock_albedo, v_wpos + vec3(13.7, 5.3, 9.1), tw, tri_scale * 3.8).rgb;
	vec3 r_fin = tri_sample(rock_albedo, v_wpos + vec3(3.1, 17.9, 6.4), tw, tri_scale * 13.5).rgb;
	vec3 r_col = mix(r_mac, r_mac * (0.64 + 0.72 * r_mid), 0.58);
	r_col = mix(r_col, r_col * (0.76 + 0.50 * r_fin), 0.35) * rock_tint;

	// Vertical exfoliation & multi-octave dihedral crag jointing flutes (Mount Thor / Dolomites / Yosemite crag structure at all distances!)
	vec2 jp_mac = v_wpos.xz * 0.019 + vec2(v_wpos.y * 0.0035, -v_wpos.y * 0.0028);
	vec2 jp = v_wpos.xz * 0.058 + vec2(v_wpos.y * 0.009, -v_wpos.y * 0.007);
	float j0 = 1.0 - abs(mvnoise(jp_mac + vec2(r_mac.g * 0.5)) * 2.0 - 1.0);
	float j1 = 1.0 - abs(mvnoise(jp * 1.7 + vec2(r_mac.r * 0.8)) * 2.0 - 1.0);
	float j2 = 1.0 - abs(mvnoise(jp * 4.4 - vec2(v_wpos.y * 0.038)) * 2.0 - 1.0);
	float steep_wall = clamp(1.0 - wn.y, 0.0, 1.0);
	float crag_rib = (0.42 * (j0 * j0) + 0.36 * j1 + 0.22 * j2) * steep_wall;
	float crevice_ao = mix(1.0, 0.62 + 0.52 * crag_rib, steep_wall * (1.0 - COLOR.b * 0.72));

	// Discontinuous warped alpine foliation & dark recessed couloir shadow (`COLOR.g` = incised gully/couloir)
	float lens_fol = smoothstep(0.42, 0.78, mvnoise(v_wpos.xz * 0.016 + vec2(3.1, 7.4)));
	float dip = v_wpos.y * 0.044 + v_wpos.x * 0.014 - v_wpos.z * 0.011 + (j0 - 0.5) * 2.4 + (r_mac.g - 0.5) * 1.3;
	float band = (0.5 + 0.5 * sin(dip * 3.14159)) * lens_fol;
	r_col = mix(r_col, r_col * strata_dark * 1.72, smoothstep(0.64, 0.92, band) * 0.30 * (1.0 - COLOR.b));
	r_col *= crevice_ao * mix(1.06, 0.72, COLOR.g * (1.0 - COLOR.b * 0.55));

	float rgh = base_rough;
	if (has_rock_rough) {
		rgh = clamp(base_rough * (0.74 + 0.48 * tri_sample(rock_rough, v_wpos, tw, tri_scale * 2.6).r), 0.14, 0.98);
	}
	float met = base_metal;

	// Basal talus / scree / moraine debris cones (`COLOR.b`) with fall-line sorting streaks & foothill turf apron (`COLOR.a`)
	float scree_streak = 0.78 + 0.38 * (1.0 - abs(mvnoise(v_wpos.xz * 0.14 + vec2(v_wpos.y * 0.02)) * 2.0 - 1.0));
	float scree_k = clamp(COLOR.b * (0.76 + 0.44 * r_mid.g) - steep_wall * 0.28, 0.0, 1.0);
	if (scree_k > 0.01) {
		vec3 sc_tx = has_scree_tex
			? tri_sample(scree_albedo, v_wpos, tw, tri_scale * 5.2).rgb
			: mix(r_mid, r_fin, 0.6);
		vec3 sc_col = sc_tx * scree_tint * scree_streak * (0.88 + 0.24 * r_fin.r);
		r_col = mix(r_col, sc_col, scree_k * 0.88);
		rgh = mix(rgh, 0.92, scree_k);
	}
	float foot_k = clamp(COLOR.a * foothill_strength * smoothstep(0.22, 0.74, wn.y + 0.15), 0.0, 0.82);
	if (foot_k > 0.01) {
		vec3 ft_col = foothill_tint * (0.74 + 0.52 * r_mid.g);
		r_col = mix(r_col, ft_col, foot_k);
		rgh = mix(rgh, 0.93, foot_k);
	}

	// Optional lower-scarp slickenside fault-mirror facets (`fault_mirror_mode > 0.5` on `mirrorscarp` / `highrift/mirror`)
	if (fault_mirror_mode > 0.5) {
		float facet_zone = (1.0 - smoothstep(0.28, 0.58, COLOR.r)) * (1.0 - COLOR.b) * (1.0 - smoothstep(0.28, 0.62, COLOR.g)) * smoothstep(0.46, 0.82, steep_wall);
		if (facet_zone > 0.01) {
			float slick = 0.82 + 0.24 * sin(v_wpos.x * 0.85 + v_wpos.y * 0.12 + r_fin.g * 2.0);
			vec3 mir_c = vec3(0.14, 0.16, 0.20) * slick;
			r_col = mix(r_col, mir_c, facet_zone * 0.86);
			rgh = mix(rgh, 0.22, facet_zone * 0.86);
			met = mix(met, 0.14, facet_zone * 0.86);
		}
	}

	// Physically-zoned crisp alpine snow & névé: razor-crisp ragged rock-to-snow boundaries (`0` fuzzy airbrushed white blobs!)
	// Packs strictly into narrow incised V-couloirs (`COLOR.g`), high cirque benches (`wn.y`), and leeward summit cornices,
	// while steep wind-scoured crag ribs (`crag_rib`) stay bare dark rock right up to the summit!
	float rag_n = (r_mid.r - 0.5) * 0.28 + (r_fin.b - 0.5) * 0.18 - crag_rib * 0.26;
	float couloir_field = COLOR.g * 0.95 + COLOR.r * 0.22 + rag_n * 0.65;
	float couloir_snow = smoothstep(0.48, 0.58, couloir_field)
		* smoothstep(0.14, 0.34, COLOR.r + rag_n * 0.4)
		* smoothstep(0.02, 0.28, wn.y);
	float bench_field = wn.y * 0.78 + COLOR.r * 0.38 + rag_n * 0.62;
	float bench_snow = smoothstep(0.66, 0.75, bench_field)
		* smoothstep(0.36, 0.56, COLOR.r + rag_n * 0.4);
	float cornice_field = COLOR.r * 0.82 + wn.y * 0.34 + rag_n * 0.55;
	float cornice_snow = smoothstep(0.84, 0.92, cornice_field)
		* smoothstep(0.24, 0.48, wn.y);
	float sw = clamp(max(couloir_snow, max(bench_snow * 0.92, cornice_snow * 0.78)) * snow_amount * (1.0 - foot_k) * (1.0 - scree_k * 0.75), 0.0, 1.0);

	// Dark wet meltwater seep streaks on bedrock immediately below snow-filled couloirs
	float melt_seep = smoothstep(0.34, 0.72, COLOR.g) * (1.0 - sw) * smoothstep(0.04, 0.28, COLOR.r + 0.16) * (1.0 - COLOR.b * 0.6);
	r_col *= mix(1.0, 0.74, melt_seep * 0.68);
	rgh = mix(rgh, 0.40, melt_seep * 0.55);

	if (sw > 0.01) {
		vec3 s_col = vec3(0.90, 0.94, 0.98);
		if (has_snow_tex) {
			s_col *= (0.86 + 0.24 * tri_sample(snow_albedo, v_wpos, tw, 0.085).rgb);
		}
		// Cool blue-grey firn shadow inside deep couloirs
		s_col = mix(s_col, s_col * vec3(0.80, 0.88, 0.97), COLOR.g * 0.46);
		r_col = mix(r_col, s_col, sw);
		rgh = mix(rgh, 0.46, sw);
	}

	// 3-octave analytical world-space crag facet & dihedral normal perturbation (52 m, 17 m & 5.8 m scales)
	// Ensures distant 300..1500 m peaks have sharp sunlit rock faces & shadowed dihedral ribs instead of smooth pillows!
	float mac_dx = ((1.0 - abs(mvnoise(jp_mac + vec2(0.04, 0.0)) * 2.0 - 1.0)) - (1.0 - abs(mvnoise(jp_mac - vec2(0.04, 0.0)) * 2.0 - 1.0))) * 2.4;
	float mac_dz = ((1.0 - abs(mvnoise(jp_mac + vec2(0.0, 0.04)) * 2.0 - 1.0)) - (1.0 - abs(mvnoise(jp_mac - vec2(0.0, 0.04)) * 2.0 - 1.0))) * 2.4;
	float mid_dx = (mvnoise((jp + vec2(0.03, 0.0)) * 2.6) - mvnoise((jp - vec2(0.03, 0.0)) * 2.6)) * 1.65;
	float mid_dz = (mvnoise((jp + vec2(0.0, 0.03)) * 2.6) - mvnoise((jp - vec2(0.0, 0.03)) * 2.6)) * 1.65;
	float crag_amp = (0.35 + 0.65 * steep_wall) * (1.0 - sw * 0.72) * (1.0 - scree_k * 0.55);
	vec3 facet_delta = vec3(mac_dx * 0.62 + mid_dx * 0.38, 0.0, mac_dz * 0.62 + mid_dz * 0.38);
	facet_delta -= wn * dot(facet_delta, wn);
	vec3 wn_pert = normalize(wn - facet_delta * (0.58 * crag_amp));
	if (has_rock_normal) {
		vec3 nt_m = tri_sample(rock_normal, v_wpos, tw, tri_scale * 1.8).rgb * 2.0 - 1.0;
		vec3 nt_f = tri_sample(rock_normal, v_wpos, tw, tri_scale * 6.5).rgb * 2.0 - 1.0;
		vec3 nt = mix(nt_m, nt_f, 0.45);
		wn_pert = normalize(wn_pert + vec3(nt.x * (tw.y + tw.z), nt.y * (tw.x + tw.z), nt.x * tw.x + nt.y * tw.y) * mix(0.72, 0.18, sw));
	}
	if (!FRONT_FACING) {
		wn_pert = -wn_pert;
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(wn_pert, 0.0)).xyz);

	ALBEDO = r_col;
	ROUGHNESS = rgh;
	METALLIC = met * (1.0 - sw);
	SPECULAR = mix(0.40, 0.54, sw);
}
"""

var near_only := false                 # the open world: the near felsenmeer only (build_station_relief)
const HUNG := ["GateBellTarn", "GateBellCirqueFall", "JadeKarstResurgenceSpring", "CopperVeinSkarnFall"]      # what is draped on the page's mountains
var _mats: Dictionary = {}
var _mtn_mats: Dictionary = {}
var _mtn_shader: Shader = null
var _boulder_meshes: Array = []


static func create_cordilleran_shader() -> Shader:
	var sh := Shader.new()
	sh.code = CORDILLERAN_ROCK_SHADER_CODE
	return sh


static func _find_tex(folder: String, tex_fn: Callable, cands: Array, role: String) -> Texture2D:
	for c_v: Variant in cands:
		var p := folder + String(c_v)
		if FileAccess.file_exists(p):
			var t: Texture2D = tex_fn.call(p, role)
			if t != null:
				return t
	return null


static func make_eroded_cordilleran_mat(
	shader: Shader,
	folder: String,
	snow_folder: String,
	scree_folder: String,
	tex_fn: Callable,
	tint: Color,
	strata_dk: Color,
	scree_col: Color,
	foothill_col: Color,
	foothill_str: float,
	rough: float,
	snow_amt: float,
	tri_sc: float = 0.046,
	fault_mirror: bool = false
) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = shader
	var alb := _find_tex(folder, tex_fn, ["/albedo.png", "/albedo.jpg", "/albedo.webp", "/color.jpg", "/color.png"], "albedo")
	var nrm := _find_tex(folder, tex_fn, ["/normal.png", "/normal.jpg", "/normal.webp"], "normal")
	var rgh := _find_tex(folder, tex_fn, ["/roughness.png", "/roughness.jpg", "/roughness.webp"], "data")
	var snw := _find_tex(snow_folder, tex_fn, ["/albedo.png", "/albedo.jpg", "/albedo.webp", "/color.jpg"], "albedo")
	var scr := _find_tex(scree_folder, tex_fn, ["/albedo.png", "/albedo.jpg", "/albedo.webp", "/color.jpg"], "albedo")
	if alb != null:
		sm.set_shader_parameter("rock_albedo", alb)
	if nrm != null:
		sm.set_shader_parameter("rock_normal", nrm)
		sm.set_shader_parameter("has_rock_normal", true)
	if rgh != null:
		sm.set_shader_parameter("rock_rough", rgh)
		sm.set_shader_parameter("has_rock_rough", true)
	if snw != null:
		sm.set_shader_parameter("snow_albedo", snw)
		sm.set_shader_parameter("has_snow_tex", true)
	if scr != null:
		sm.set_shader_parameter("scree_albedo", scr)
		sm.set_shader_parameter("has_scree_tex", true)
	sm.set_shader_parameter("rock_tint", Vector3(tint.r, tint.g, tint.b))
	sm.set_shader_parameter("strata_dark", Vector3(strata_dk.r, strata_dk.g, strata_dk.b))
	sm.set_shader_parameter("scree_tint", Vector3(scree_col.r, scree_col.g, scree_col.b))
	sm.set_shader_parameter("foothill_tint", Vector3(foothill_col.r, foothill_col.g, foothill_col.b))
	sm.set_shader_parameter("foothill_strength", foothill_str)
	sm.set_shader_parameter("base_rough", rough)
	sm.set_shader_parameter("tri_scale", tri_sc)
	sm.set_shader_parameter("snow_amount", snow_amt)
	sm.set_shader_parameter("fault_mirror_mode", 1.0 if fault_mirror else 0.0)
	return sm


func _make_cordilleran_mat(
	folder: String,
	snow_folder: String,
	tex_fn: Callable,
	tint: Color,
	strata_dk: Color,
	rough: float,
	snow_amt: float,
	tri_sc: float = 0.046,
	scree_col: Color = Color(0.66, 0.64, 0.60),
	foothill_col: Color = Color(0.30, 0.31, 0.22),
	foothill_str: float = 0.38,
	fault_mirror: bool = false
) -> ShaderMaterial:
	var scree_dir := folder.get_base_dir() + "/rock.megabreccia"
	return make_eroded_cordilleran_mat(
		_mtn_shader, folder, snow_folder, scree_dir, tex_fn,
		tint, strata_dk, scree_col, foothill_col, foothill_str, rough, snow_amt, tri_sc, fault_mirror
	)


func ensure_assets(lib_dir: String, tex_fn: Callable) -> void:
	if not _mats.is_empty():
		return
	_mtn_shader = create_cordilleran_shader()

	var snow_dir := lib_dir + ("ground.snow011" if DirAccess.dir_exists_absolute(lib_dir + "ground.snow011") else "ice.glacier")
	var gran_dir := lib_dir + ("rock.granite.tor" if DirAccess.dir_exists_absolute(lib_dir + "rock.granite.tor") else "rock.megabreccia")

	# Near-LOD 1K PBR materials for grounded moraine boulders, terraces & hydrothermal sinter
	_mats["megabreccia"] = CtbLiving._make_pbr(lib_dir + "rock.megabreccia", tex_fn, Color(0.64, 0.62, 0.59), 0.84, 0.03, Vector3(0.14, 0.14, 0.14), true)
	_mats["granite_gneiss"] = CtbLiving._make_pbr(gran_dir, tex_fn, Color(0.68, 0.67, 0.65), 0.82, 0.03, Vector3(0.14, 0.14, 0.14), true)
	_mats["tibasalt"] = CtbLiving._make_pbr(lib_dir + "rock.basalt.titanium", tex_fn, Color(0.46, 0.48, 0.52), 0.78, 0.05, Vector3(0.14, 0.14, 0.14), true)
	_mats["columnar"] = CtbLiving._make_pbr(lib_dir + "rock.columnar", tex_fn, Color(0.42, 0.45, 0.49), 0.76, 0.05, Vector3(0.14, 0.14, 0.14), true)
	_mats["karst"] = CtbLiving._make_pbr(lib_dir + "rock.limestone.karst", tex_fn, Color(0.84, 0.83, 0.78), 0.76, 0.02, Vector3(0.12, 0.12, 0.12), true)
	_mats["malachite"] = CtbLiving._make_pbr(lib_dir + "rock.malachite", tex_fn, Color(0.34, 0.64, 0.52), 0.56, 0.08, Vector3(0.18, 0.18, 0.18), true)
	_mats["turquoise"] = CtbLiving._make_pbr(lib_dir + "rock.turquoise.vein", tex_fn, Color(0.36, 0.62, 0.70), 0.54, 0.08, Vector3(0.18, 0.18, 0.18), true)
	_mats["sinter_amber"] = CtbLiving._make_pbr(lib_dir + "ground.sinter.opaline", tex_fn, Color(0.92, 0.78, 0.54), 0.42, 0.04, Vector3(0.22, 0.22, 0.22), true)
	_mats["sinter_white"] = CtbLiving._make_pbr(lib_dir + "ground.sinter.opaline", tex_fn, Color(0.94, 0.93, 0.89), 0.40, 0.04, Vector3(0.22, 0.22, 0.22), true)

	var mirror_dir := lib_dir + ("rock.pseudotachylite.mirror" if DirAccess.dir_exists_absolute(lib_dir + "rock.pseudotachylite.mirror") else "rock.hematite.mirror")
	var fmirror := CtbLiving._make_pbr(mirror_dir, tex_fn, Color(0.16, 0.18, 0.22), 0.18, 0.14, Vector3(0.08, 0.08, 0.08), true)
	fmirror.clearcoat_enabled = true
	fmirror.clearcoat_roughness = 0.10
	fmirror.cull_mode = BaseMaterial3D.CULL_BACK
	_mats["fault_mirror"] = fmirror

	# Eroded Cordilleran mountain materials (couloir/ledge snow + clastic scree fans + foothill alpine-turf transition!)
	var steppe_foot := Color(0.34, 0.33, 0.23)
	_mtn_mats["megabreccia"] = _make_cordilleran_mat(gran_dir, snow_dir, tex_fn, Color(0.58, 0.56, 0.53), Color(0.26, 0.26, 0.28), 0.84, 1.0, 0.045, Color(0.68, 0.65, 0.60), steppe_foot, 0.40)
	_mtn_mats["granite_gneiss"] = _make_cordilleran_mat(gran_dir, snow_dir, tex_fn, Color(0.62, 0.62, 0.61), Color(0.28, 0.30, 0.33), 0.82, 1.05, 0.044, Color(0.70, 0.69, 0.66), steppe_foot, 0.42)
	_mtn_mats["tibasalt"] = _make_cordilleran_mat(lib_dir + "rock.basalt.titanium", snow_dir, tex_fn, Color(0.46, 0.49, 0.53), Color(0.20, 0.22, 0.26), 0.80, 1.0, 0.048, Color(0.60, 0.61, 0.60), steppe_foot, 0.40)
	_mtn_mats["columnar"] = _make_cordilleran_mat(lib_dir + "rock.columnar", snow_dir, tex_fn, Color(0.43, 0.46, 0.50), Color(0.19, 0.21, 0.24), 0.78, 0.90, 0.050, Color(0.58, 0.58, 0.56), steppe_foot, 0.36)
	_mtn_mats["karst"] = _make_cordilleran_mat(lib_dir + "rock.limestone.karst", snow_dir, tex_fn, Color(0.80, 0.79, 0.74), Color(0.42, 0.43, 0.41), 0.78, 0.74, 0.046, Color(0.76, 0.74, 0.69), Color(0.26, 0.32, 0.21), 0.44)
	_mtn_mats["copper_skarn"] = _make_cordilleran_mat(gran_dir, snow_dir, tex_fn, Color(0.48, 0.58, 0.54), Color(0.20, 0.34, 0.30), 0.74, 0.88, 0.048, Color(0.58, 0.63, 0.59), steppe_foot, 0.38)
	_mtn_mats["fault_mirror"] = _make_cordilleran_mat(gran_dir, snow_dir, tex_fn, Color(0.44, 0.46, 0.50), Color(0.18, 0.20, 0.24), 0.76, 0.92, 0.046, Color(0.58, 0.57, 0.55), steppe_foot, 0.38, true)

	var aufeis := CtbLiving._make_pbr(lib_dir + "ice.aufeis", tex_fn, Color(0.74, 0.90, 0.98), 0.16, 0.04, Vector3(0.22, 0.22, 0.22), true)
	aufeis.clearcoat_enabled = true
	aufeis.clearcoat_roughness = 0.08
	_mats["aufeis_ice"] = aufeis

	var tarn_water := StandardMaterial3D.new()
	tarn_water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tarn_water.albedo_color = Color(0.08, 0.34, 0.44, 0.90)
	tarn_water.roughness = 0.05
	tarn_water.metallic = 0.10
	tarn_water.clearcoat_enabled = true
	tarn_water.clearcoat_roughness = 0.04
	_mats["tarn_water"] = tarn_water

	_boulder_meshes.clear()
	for bi: int in range(3):
		_boulder_meshes.append(_build_angular_boulder_mesh(701 + bi * 37))


# ==============================================================================
# 1. CONTINUOUS 2D HEIGHTFIELD RANGE / CIRQUE BUILDER & BROAD PYRAMIDAL MASSIFS
# ==============================================================================

static func _hash2(x: float, y: float) -> float:
	var s: float = sin(x * 127.1 + y * 311.7) * 43758.5453
	return s - floorf(s)


static func _vnoise2(x: float, y: float) -> float:
	var ix: float = floorf(x)
	var iy: float = floorf(y)
	var fx: float = x - ix
	var fy: float = y - iy
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	# (_hash2 at the four corners, written out: the meshes ask some hundred thousand times)
	var x0 := ix * 127.1
	var x1 := (ix + 1.0) * 127.1
	var y0 := iy * 311.7
	var y1 := (iy + 1.0) * 311.7
	var a := sin(x0 + y0) * 43758.5453
	a -= floorf(a)
	var b := sin(x1 + y0) * 43758.5453
	b -= floorf(b)
	var c := sin(x0 + y1) * 43758.5453
	c -= floorf(c)
	var d := sin(x1 + y1) * 43758.5453
	d -= floorf(d)
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fy)


static func _ridged_fbm(x: float, y: float, octaves: int = 4) -> float:
	var sum := 0.0
	var amp := 0.54
	var freq := 1.0
	var norm := 0.0
	for _o: int in octaves:
		var n := 1.0 - absf(_vnoise2(x * freq, y * freq) * 2.0 - 1.0)
		sum += (n * n) * amp
		norm += amp
		freq *= 2.07
		amp *= 0.48
	return sum / maxf(norm, 1e-4)


## a mountain's mesh from the build cache (krator/kbuild_cache.gd), or made and kept there: it follows from its numbers alone,
## and Oidong's and the High Rift's stations spent half their load on them (2026-12-24)
static func _kept(kind: String, args: Array, make: Callable) -> ArrayMesh:
	if not KBuildCache.enabled():
		return make.callv(args)
	var id := "mtn_%s_%s" % [kind, var_to_bytes(args).hex_encode().md5_text().left(16)]
	var k := KBuildCache.key([id], ["res://catch_twins_bowl/sw_mountain_relief.gd"])
	var got := KBuildCache.load_entry(id, k) as ArrayMesh
	if got != null:
		return got
	var mesh: ArrayMesh = make.callv(args)
	KBuildCache.save_entry(id, k, mesh)
	return mesh


## Builds a continuous, naturally-eroded 2D heightfield cordilleran mountain range or bowed glacial cirque amphitheatre!
## Local space:
##   X in [-span_x*0.5 .. +span_x*0.5] along range strike;
##   Z = 0 is the front valley/tarn scree toe, extending back to `-depth_z` (so at `yaw = 0`, the range faces `+Z` toward the valley,
##   and wings bow toward `+Z` by `bow_forward_m` to embrace a cirque tarn!).
## Vertex COLOR channels:
##   R = elevation snowline potential, G = incised drainage couloir/gully mask, B = basal scree/talus fan, A = foothill turf blend.
static func build_eroded_range_mesh(
	span_x: float,
	depth_z: float,
	height_y: float,
	seed_i: int,
	n_peaks: float = 3.2,
	bow_forward_m: float = 0.0,
	notch_u: float = -1.0,
	notch_width_u: float = 0.11,
	notch_cut_frac: float = 0.46,
	has_snow: bool = true
) -> ArrayMesh:
	return _kept("range", [span_x, depth_z, height_y, seed_i, n_peaks, bow_forward_m, notch_u, notch_width_u, notch_cut_frac, has_snow], _range_mesh_now)


static func _range_mesh_now(
	span_x: float,
	depth_z: float,
	height_y: float,
	seed_i: int,
	n_peaks: float = 3.2,
	bow_forward_m: float = 0.0,
	notch_u: float = -1.0,
	notch_width_u: float = 0.11,
	notch_cut_frac: float = 0.46,
	has_snow: bool = true
) -> ArrayMesh:
	var nx := 124
	var nz := 66
	var V := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()
	var sf := float(seed_i) * 0.713
	var allow_snow := has_snow and (height_y >= 85.0)

	for iz: int in range(nz + 1):
		var v := float(iz) / float(nz) # 0 = front valley toe (z=0), ~0.60 = main watershed arête, 1 = backslope
		for ix: int in range(nx + 1):
			var u := float(ix) / float(nx)
			# Smooth lateral ridge shoulder descent at range ends (never abrupt vertical side walls!)
			var end_env := smoothstep(0.0, 0.14, u) * smoothstep(1.0, 0.86, u)
			var end_skirt := smoothstep(0.0, 0.035, u) * smoothstep(1.0, 0.965, u)

			# Non-periodic domain-warped watershed arête spine in plan view
			var spine_w := (_vnoise2(u * 3.4 + sf, 1.9) - 0.5) * 0.16 + (_vnoise2(u * 7.8 - sf, 4.3) - 0.5) * 0.07
			var v_ridge := clampf(0.60 + spine_w, 0.44, 0.76)

			# Non-periodic multi-octave Ridged-Multifractal skyline (asymmetric pyramidal horns, gendarmes & shallow cols — ZERO periodic sin() humps!)
			var u_dom := u * maxf(n_peaks * 0.78, 1.8) + sf * 1.37 + (_vnoise2(u * 2.1 + sf, 2.7) - 0.5) * 0.34
			var r_hi := _ridged_fbm(u_dom, sf * 0.41 + 3.1, 4)
			var r_mass := _vnoise2(u * 1.7 + sf * 0.63, 6.4)
			var r_gendarme := _ridged_fbm(u_dom * 2.6 + 4.7, sf * 0.89, 2)
			var crest_h := (0.58 + 0.34 * pow(r_hi, 0.85) + 0.16 * r_mass + 0.09 * r_gendarme) * (0.24 + 0.76 * end_env)

			# Optional U-shaped glacial hanging-valley waterfall gorge alcove (`notch_u in 0..1`):
			# Keeps the towering snow-couloir cirque headwall TALL (only a shallow 12-16% high saddle dip) while carving a
			# dark recessed mid-cliff gorge throat flanked by twin rock buttress cheeks so waterfalls never poke into empty sky!
			var notch_k := 0.0
			var buttress_k := 0.0
			if notch_u >= 0.0:
				var dn := absf(u - notch_u) / maxf(notch_width_u, 0.03)
				notch_k = exp(-pow(dn, 2.2))
				buttress_k = exp(-pow((dn - 1.38) / 0.62, 2.0))
				var col_dip := minf(notch_cut_frac, 0.16)
				crest_h = crest_h * (1.0 - col_dip * notch_k) + buttress_k * 0.12

			var s_front := clampf(v / maxf(v_ridge, 0.2), 0.0, 1.0)
			var is_front := v <= v_ridge
			var slope_u := s_front if is_front else clampf((1.0 - v) / maxf(1.0 - v_ridge, 0.18), 0.0, 1.0)

			# Non-periodic 2D branching dendritic spurs & bifurcating V-couloirs (tributaries split toward summit, merge down-slope!)
			var branch_scale := maxf(n_peaks * 1.65, 3.6) * lerpf(0.68, 1.28, slope_u)
			var warp_x := (_vnoise2(u * 4.6 + sf, slope_u * 2.8 + 1.3) - 0.5) * 0.52
			var warp_y := (_vnoise2(u * 8.2 - sf, slope_u * 4.4 + 5.1) - 0.5) * 0.30
			var d_spur := _ridged_fbm(u * branch_scale + warp_x + sf * 0.9, slope_u * 2.3 + warp_y + sf * 0.4, 4)
			var d_fine := _ridged_fbm(u * branch_scale * 2.35 - warp_y + sf * 1.4, slope_u * 4.8 + sf * 0.7, 3)

			var spur_ridge := clampf(0.64 * d_spur + 0.36 * d_fine, 0.0, 1.0)
			var raw_gully := clampf(1.0 - (0.68 * d_spur + 0.32 * d_fine), 0.0, 1.0)
			var gully_k := pow(raw_gully, 1.85) # Narrow, sharp dendritic V-couloirs between broadfaceted rock spurs!

			# Mid-cliff recessed waterfall gorge pocket + flanking rock buttresses (`s_front in 0.18..0.76`)
			var gorge_pocket := 0.0
			var cheek_boost := 0.0
			if notch_u >= 0.0 and is_front:
				var pocket_v := sin(clampf((s_front - 0.14) / 0.66, 0.0, 1.0) * PI)
				gorge_pocket = notch_k * pocket_v * 0.24
				cheek_boost = buttress_k * pocket_v * 0.15
				if notch_k > 0.08:
					gully_k = clampf(maxf(gully_k, notch_k * 0.78 * (1.0 - smoothstep(0.55, 0.85, s_front))), 0.0, 1.0)

			# Concave-upward alpine elevation profile: parabolic basal talus apron -> steep jointed cliff face -> jagged arête!
			var base_prof := pow(slope_u, 1.54)
			var cliff_steps := 0.032 * (_ridged_fbm(slope_u * 5.2 + sf, u * 4.0, 2) - 0.5) * smoothstep(0.28, 0.88, slope_u)
			# Upper bedrock zone (`slope_u > 0.22`): gullies incise deeply, rock spurs & waterfall cheeks jut out!
			var upper_incision := ((spur_ridge - 0.46) * 0.30 - gully_k * 0.12) * sin(clampf((slope_u - 0.16) / 0.84, 0.0, 1.0) * PI)
			# Lower deposition zone (`slope_u < 0.44`): convex scree/talus debris cones pour OUT of every gully mouth!
			var debris_fan := pow(raw_gully, 1.35) * 0.12 * sin(clampf(slope_u / 0.44, 0.0, 1.0) * PI) * (1.0 if is_front else 0.4)

			var h_norm := maxf(0.0, crest_h * (base_prof + cliff_steps + upper_incision - gorge_pocket + cheek_boost) + debris_fan * end_env)

			# Irregular organic toe advance so the mountain foot never forms a straight line along z=0
			var toe_wobble := (0.48 * d_spur + 0.32 * raw_gully + 0.20 * _vnoise2(u * 8.5 + sf, 2.3)) * 28.0 * (1.0 - slope_u)
			var bow_z := bow_forward_m * pow(absf(u - 0.5) * 2.0, 1.85)
			var recess_z := -notch_k * depth_z * 0.18 * sin(clampf(s_front, 0.0, 1.0) * PI)

			var px := (u - 0.5) * span_x
			var pz := -v * depth_z + bow_z + recess_z + (toe_wobble if is_front else -toe_wobble * 0.4)

			# Deep underground perimeter skirt (`-0.55 * height_y`) guarantees zero floating edges on uneven terrain!
			var front_bury := smoothstep(0.0, 0.085, v) * smoothstep(1.0, 0.915, v) * end_skirt
			var py := lerpf(-0.55 * height_y, h_norm * height_y, front_bury)

			var snow_r := clampf((h_norm - 0.28) / 0.58, 0.0, 1.0) if allow_snow else 0.0
			var couloir_g := clampf(gully_k * smoothstep(0.16, 0.44, slope_u), 0.0, 1.0)
			var scree_b := clampf((1.0 - smoothstep(0.15, 0.52, slope_u)) * (0.48 + 0.62 * raw_gully) * smoothstep(0.03, 0.13, v), 0.0, 1.0)
			var foot_a := clampf(1.0 - smoothstep(0.05, 0.23, h_norm), 0.0, 1.0)

			V.append(Vector3(px, py, pz))
			UV0.append(Vector2(u * 8.0, v * 5.0))
			C.append(Color(snow_r, couloir_g, scree_b, foot_a))

	var stride := nx + 1
	for iz2: int in range(nz):
		for ix2: int in range(nx):
			var a := iz2 * stride + ix2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			# At iz increases, pz moves from 0 -> -depth_z (-Z), while px moves -X -> +X:
			# (V[b]-V[a]) = +X, (V[c]-V[a]) = -Z -> (+X).cross(-Z) = +Y!
			# Godot CW upward-facing winding (so (V[i2]-V[i0]).cross(V[i1]-V[i0]) = +Y): [a, c, b] and [b, c, d]
			IDX.append_array([a, c, b, b, c, d])

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = OhSereneFauna.compute_smooth_normals(V, IDX)
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = IDX
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


## Builds a broad-shouldered 2D heightfield curved-arête mountain massif or weathered granite tor (`60x60` grid).
## Replaces radial star-cones with an asymmetric curved ridge spine, secondary shoulder peak, scooped concave cirques,
## 2D ridged-multifractal rock ribs, and narrow dendritic snow couloirs (`0` snowcaps on tors with `ry < 85 m`!).
static func _build_mountain_massif(
	rx: float,
	ry: float,
	rz: float,
	seed_i: int,
	is_horn: bool = false,
	is_mirror: bool = false,
	has_snow: bool = true
) -> ArrayMesh:
	return _kept("massif", [rx, ry, rz, seed_i, is_horn, is_mirror, has_snow], _massif_mesh_now)


static func _massif_mesh_now(
	rx: float,
	ry: float,
	rz: float,
	seed_i: int,
	is_horn: bool = false,
	is_mirror: bool = false,
	has_snow: bool = true
) -> ArrayMesh:
	var n := 60
	var V := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()
	var sf := float(seed_i) * 0.831
	var allow_snow := has_snow and (ry >= 85.0) and not is_mirror

	# Realistic broad alpine base-to-height proportions for tall mountains; compact jointed proportions for <85 m tors!
	var is_tor := ry < 85.0
	var eff_rx := (rx * 1.18) if is_tor else maxf(rx * 1.56, ry * 1.24)
	var eff_rz := (rz * 1.18) if is_tor else maxf(rz * 1.52, ry * 1.06)

	# Curved asymmetric main arête spine (`-spine_half .. +spine_half`) rotated by `axis_ang`
	var axis_ang := sf * 0.91
	var ca := cos(axis_ang)
	var sa := sin(axis_ang)
	var spine_half := 0.22 if is_tor else 0.34
	var peak_u := 0.10 * sin(sf * 1.3)

	for iz: int in range(n + 1):
		var vz := (float(iz) / float(n)) * 2.0 - 1.0
		for ix: int in range(n + 1):
			var vx := (float(ix) / float(n)) * 2.0 - 1.0
			# Transform into curved ridge-spine coordinates `(ru, rv)`
			var ru := vx * ca + vz * sa
			var rv_raw := -vx * sa + vz * ca
			var rv := rv_raw - 0.12 * sin(ru * 3.2 + sf)

			# Distance to the finite curved watershed arête segment `[-spine_half, +spine_half]`
			var clamped_u := clampf(ru, -spine_half, spine_half)
			var du := ru - clamped_u
			var d_spine := sqrt(du * du * 0.82 + rv * rv * 1.18)

			# Elevation profile along the main arête spine (main horn + secondary shoulder gendarme!)
			var along_t := (clamped_u - peak_u) / maxf(spine_half, 0.1)
			var spine_crest := 1.0 - 0.24 * clampf(absf(along_t), 0.0, 1.4) + 0.10 * _ridged_fbm(clamped_u * 4.5 + sf, 1.7, 2)

			# Non-periodic 2D ridged-multifractal rock spurs & narrow dendritic V-couloirs (`0` 4-triangle radial symmetry!)
			var wx_n := vx * 2.6 + sf * 0.7 + (_vnoise2(vx * 3.1 + sf, vz * 3.1) - 0.5) * 0.42
			var wz_n := vz * 2.6 - sf * 0.5 + (_vnoise2(vx * 3.4, vz * 3.4 - sf) - 0.5) * 0.42
			var spur_f1 := _ridged_fbm(wx_n, wz_n, 4)
			var spur_f2 := _ridged_fbm(wx_n * 2.25 + 3.7, wz_n * 2.25 - 2.1, 3)
			var spur_ridge := clampf(0.64 * spur_f1 + 0.36 * spur_f2, 0.0, 1.0)
			var raw_gully := clampf(1.0 - (0.68 * spur_f1 + 0.32 * spur_f2), 0.0, 1.0)
			var gully_k := pow(raw_gully, 2.2)

			var reach := 0.68 + 0.34 * spur_f1 + 0.10 * _vnoise2(vx * 2.2 + sf, vz * 2.2)
			var d_norm := d_spine / maxf(reach, 0.28)
			var slope_u := clampf(1.0 - d_norm, 0.0, 1.0)

			# Concave-upward alpine flank (or blocky jointed dome/tor when `is_tor`)
			var exp_p := 0.88 if is_tor else (1.56 if is_horn else 1.42)
			var h_core := spine_crest * pow(slope_u, exp_p) * (0.86 + 0.22 * spur_ridge * smoothstep(0.12, 0.88, slope_u))
			var incise := -gully_k * (0.14 if is_tor else 0.22) * sin(clampf((slope_u - 0.14) / 0.86, 0.0, 1.0) * PI)
			var fan := pow(raw_gully, 1.4) * (0.04 if is_tor else 0.11) * sin(clampf(slope_u / 0.42, 0.0, 1.0) * PI)
			var h_norm := maxf(0.0, h_core + incise + fan)

			if is_mirror and vz > -0.15:
				var mirror_plane := clampf(0.92 - (vz + 0.15) * 1.18, 0.0, 1.2)
				h_norm = minf(h_norm, mirror_plane)

			var edge_r := maxf(absf(vx), absf(vz))
			var bury := 1.0 - smoothstep(0.74, 1.0, maxf(edge_r, d_norm * 0.88))
			var py := lerpf(-0.72 * ry, h_norm * ry, bury)
			var px := vx * eff_rx
			var pz := vz * eff_rz

			var snow_r := clampf((h_norm - 0.30) / 0.56, 0.0, 1.0) if allow_snow else 0.0
			var couloir_g := clampf(gully_k * smoothstep(0.16, 0.46, slope_u), 0.0, 1.0)
			var scree_b := clampf((1.0 - smoothstep(0.14, 0.50, slope_u)) * (0.48 + 0.60 * raw_gully) * bury, 0.0, 1.0) if not is_tor else 0.0
			var foot_a := clampf((1.0 - smoothstep(0.04, 0.20, h_norm)) * bury, 0.0, 1.0) if not is_tor else 0.0

			V.append(Vector3(px, py, pz))
			UV0.append(Vector2((vx + 1.0) * 3.0, (vz + 1.0) * 3.0))
			C.append(Color(snow_r, couloir_g, scree_b, foot_a))

	var stride := n + 1
	for iz2: int in range(n):
		for ix2: int in range(n):
			var a := iz2 * stride + ix2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			# Here px moves -X -> +X and pz moves -Z -> +Z: (+X).cross(+Z) = -Y, so upward Godot CW winding is [a, b, c] and [b, d, c]!
			IDX.append_array([a, b, c, b, d, c])

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = OhSereneFauna.compute_smooth_normals(V, IDX)
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = IDX
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


static func _build_angular_boulder_mesh(seed_i: int) -> ArrayMesh:
	var B: Dictionary = RfGeo._new_buf()
	var rings := 7
	var segs := 12
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var phi := v * PI
		var sy := cos(phi) * 0.68 - 0.15
		var sr := sin(phi)
		if ri == rings:
			sy = -0.85; sr = 0.52
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var ang := u * TAU
			var fac := 0.76 + 0.26 * (1.0 - absf(sin(ang * 2.0 + float(seed_i) + v * 1.8))) + 0.14 * cos(ang * 4.0 - float(seed_i) * 0.6)
			var pos := Vector3(cos(ang) * sr * fac, -sy, sin(ang) * sr * fac * 0.88)
			V.append(pos)
			N.append(Vector3.UP)
			UV0.append(Vector2(u * 1.5, v * 1.2))
			C.append(Color.WHITE)
	var stride := segs + 1
	for r2: int in range(rings):
		for s2: int in range(segs):
			var a := base + r2 * stride + s2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			RfGeo._tri(B, a, b, c, Vector3.UP)
			RfGeo._tri(B, b, d, c, Vector3.UP)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = OhSereneFauna.compute_smooth_normals(V, B["idx"])
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = B["idx"]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


static func min_range_footprint_y(
	sampler: RefCounted,
	toe_wx: float,
	toe_wz: float,
	span_x: float,
	depth_z: float,
	yaw: float
) -> float:
	var cy := cos(yaw)
	var sy := sin(yaw)
	var min_y := float(sampler.call("terrain_h", toe_wx, toe_wz))
	for ix: int in [-2, -1, 0, 1, 2]:
		var lx := float(ix) * 0.21 * span_x
		for iz: int in [0, 1, 2]:
			var lz := -float(iz) * 0.42 * depth_z
			var wx := toe_wx + lx * cy + lz * sy
			var wz := toe_wz - lx * sy + lz * cy
			var h := float(sampler.call("terrain_h", wx, wz))
			if is_finite(h):
				min_y = minf(min_y, h)
	return min_y


func _place_eroded_range(
	parent: Node3D,
	sampler: RefCounted,
	toe_wx: float,
	toe_wz: float,
	span_x: float,
	depth_z: float,
	height_y: float,
	mat_key: String,
	seed_i: int,
	yaw: float = 0.0,
	n_peaks: float = 3.2,
	bow_forward_m: float = 0.0,
	notch_u: float = -1.0,
	notch_width_u: float = 0.11,
	notch_cut_frac: float = 0.46,
	has_snow: bool = true
) -> Node3D:
	var gy := min_range_footprint_y(sampler, toe_wx, toe_wz, span_x, depth_z, yaw)
	var grp := Node3D.new()
	grp.name = "CordilleranRange_%d" % seed_i
	grp.position = Vector3(toe_wx, gy - 1.5, toe_wz)
	grp.rotation.y = yaw
	parent.add_child(grp)

	var mi := MeshInstance3D.new()
	mi.mesh = build_eroded_range_mesh(span_x, depth_z, height_y, seed_i, n_peaks, bow_forward_m, notch_u, notch_width_u, notch_cut_frac, has_snow)
	mi.material_override = _mtn_mats.get(mat_key, _mats.get(mat_key))
	grp.add_child(mi)
	return grp


func _place_massif(
	parent: Node3D,
	sampler: RefCounted,
	wx: float,
	wz: float,
	rx: float,
	ry: float,
	rz: float,
	mat_key: String,
	seed_i: int,
	yaw: float = 0.0,
	is_horn: bool = false,
	is_mirror: bool = false,
	rime_cap: bool = false
) -> Node3D:
	var full_r := maxf(rx, rz) * 1.25
	var gy := minf(
		CtbLiving._min_corner_y(sampler, wx, wz, full_r * 0.45),
		CtbLiving._min_corner_y(sampler, wx, wz, minf(full_r, 95.0))
	)
	var grp := Node3D.new()
	grp.name = "MountainMassif_%d" % seed_i
	grp.position = Vector3(wx, gy - 1.2, wz)
	grp.rotation.y = yaw
	parent.add_child(grp)

	var mi := MeshInstance3D.new()
	mi.mesh = _build_mountain_massif(rx, ry, rz, seed_i, is_horn, is_mirror, rime_cap)
	mi.material_override = _mtn_mats.get(mat_key, _mats.get(mat_key))
	grp.add_child(mi)
	return grp


func _add_waterfall(
	parent: Node3D,
	nm: String,
	lip: Vector3,
	foot: Vector3,
	lip_w: float,
	foot_w: float,
	pool_r: float
) -> void:
	OhSereneFauna.build_station_waterfall(parent, nm, lip, foot, lip_w, foot_w, pool_r)


## Samples the exact generated 3D rock vertices of a `CordilleranRange` mesh down its recessed `notch_u`
## hanging-valley gorge (`v <= 0.34`, keeping >60% of the snow-couloir headwall towering above!) and drapes
## a rock-hugging whitewater cataract + plunge foam ring directly onto the rock gully (`0` thin-air waterfalls!).
static func attach_gorge_waterfall_to_range(
	parent: Node3D,
	range_grp: Node3D,
	u_gorge: float,
	foot_y_world: float,
	lip_w: float,
	foot_w: float,
	pool_r: float,
	nm: String = "CirqueGorgeCataract",
	tint_lin: Vector3 = Vector3(0.64, 0.82, 0.88)
) -> Node3D:
	if parent == null or range_grp == null:
		return null
	var mi: MeshInstance3D = null
	if range_grp is MeshInstance3D:
		mi = range_grp as MeshInstance3D
	elif range_grp.get_child_count() > 0:
		mi = range_grp.get_child(0) as MeshInstance3D
	if mi == null or not (mi.mesh is ArrayMesh) or mi.mesh.get_surface_count() == 0:
		return null
	var arr_m := (mi.mesh as ArrayMesh).surface_get_arrays(0)
	if not (arr_m[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return null
	var VR: PackedVector3Array = arr_m[Mesh.ARRAY_VERTEX]
	var nx := 124
	var nz := 66
	var stride := nx + 1
	if VR.size() != stride * (nz + 1):
		return null

	var xf := range_grp.transform
	var span_est := maxf((xf * VR[6 * stride + nx]).distance_to(xf * VR[6 * stride]), 120.0)
	var sample_rock := func(u_f: float, v_f: float) -> Vector3:
		var gx := clampf(u_f * float(nx), 1.0, float(nx - 1) - 1e-4)
		var gz := clampf(v_f * float(nz), 1.0, float(nz - 1) - 1e-4)
		var ix0 := int(floorf(gx))
		var iz0 := int(floorf(gz))
		var fx := gx - float(ix0)
		var fz := gz - float(iz0)
		var p00 := VR[iz0 * stride + ix0]
		var p10 := VR[iz0 * stride + ix0 + 1]
		var p01 := VR[(iz0 + 1) * stride + ix0]
		var p11 := VR[(iz0 + 1) * stride + ix0 + 1]
		var ploc := p00.lerp(p10, fx).lerp(p01.lerp(p11, fx), fz)
		return xf * ploc

	# Pick lip deep inside the mid-cliff recessed gorge (`v in 0.24..0.33`, leaving >115 m of snow-couloir headwall above!)
	var v_lip := 0.30
	for step_k: int in range(18, 25):
		var cand_v := float(step_k) / float(nz)
		var cp: Vector3 = sample_rock.call(u_gorge, cand_v)
		if cp.y >= foot_y_world + 34.0:
			v_lip = cand_v
			break
	var v_toe := 0.085
	for step_t: int in range(16, 4, -1):
		var tv := float(step_t) / float(nz)
		var tp: Vector3 = sample_rock.call(u_gorge, tv)
		if tp.y <= foot_y_world + 2.2:
			v_toe = tv
			break

	var p_top_c: Vector3 = sample_rock.call(u_gorge, v_lip)
	var p_bot_c: Vector3 = sample_rock.call(u_gorge, v_toe)
	var out_flat := Vector2(p_bot_c.x - p_top_c.x, p_bot_c.z - p_top_c.z)
	var out_dir2 := out_flat.normalized() if out_flat.length_squared() > 1e-3 else Vector2(sin(range_grp.rotation.y), cos(range_grp.rotation.y))
	var out_dir := Vector3(out_dir2.x, 0.0, out_dir2.y)

	const NU := 20
	const NF_ROCK := 34
	const NF_PLUNGE := 8
	const NF := NF_ROCK + NF_PLUNGE
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var I := PackedInt32Array()

	var foot_center := Vector3(p_bot_c.x + out_dir.x * 4.5, foot_y_world, p_bot_c.z + out_dir.z * 4.5)
	for j: int in range(NF + 1):
		var f := float(j) / float(NF)
		var w := lerpf(lip_w, foot_w, pow(f, 0.75))
		if j <= NF_ROCK:
			var tr := float(j) / float(NF_ROCK)
			var vj := lerpf(v_lip, v_toe, tr)
			var throat_tuck := lerpf(-0.45, 1.0, smoothstep(0.0, 0.12, tr))
			for i: int in range(NU + 1):
				var u := float(i) / float(NU)
				var u_rock := clampf(u_gorge + (u - 0.5) * (w / span_est), 0.03, 0.97)
				var pr: Vector3 = sample_rock.call(u_rock, vj)
				var pr_dn: Vector3 = sample_rock.call(u_rock, maxf(0.05, vj - 0.015))
				var tang := (pr_dn - pr).normalized()
				var edge_arch := sin(u * PI)
				var lift := lerpf(-0.22, 1.05, edge_arch) * throat_tuck
				var nrm := (out_dir * 0.72 + Vector3.UP * 0.69).normalized()
				if tang.length_squared() > 0.1:
					var side_ax := out_dir.cross(Vector3.UP).normalized()
					nrm = side_ax.cross(tang).normalized()
					if nrm.y < 0.0:
						nrm = -nrm
				var wp := pr + out_dir * (lift * 0.85) + Vector3(0.0, maxf(lift * 0.65, -0.25), 0.0)
				wp.y = maxf(wp.y, foot_y_world - 0.15)
				V.append(wp)
				N.append(nrm)
				UV0.append(Vector2(u, f))
		else:
			var tp2 := float(j - NF_ROCK) / float(NF_PLUNGE)
			for i2: int in range(NU + 1):
				var u2 := float(i2) / float(NU)
				var u_rock2 := clampf(u_gorge + (u2 - 0.5) * (w / span_est), 0.03, 0.97)
				var pr_toe: Vector3 = sample_rock.call(u_rock2, v_toe)
				var side_ax2 := Vector3(-out_dir.z, 0.0, out_dir.x)
				var end_pt := foot_center + side_ax2 * ((u2 - 0.5) * foot_w) + out_dir * (sin(u2 * PI) * 1.4)
				var p_pl := pr_toe.lerp(end_pt, tp2)
				p_pl.y = lerpf(maxf(pr_toe.y, foot_y_world + 0.4), foot_y_world - 0.12, pow(tp2, 0.85))
				V.append(p_pl)
				N.append((out_dir * 0.75 + Vector3.UP * 0.66).normalized())
				UV0.append(Vector2(u2, f))

	for j2: int in range(NF):
		for i3: int in range(NU):
			var a := j2 * (NU + 1) + i3
			var b := a + 1
			var cc := a + NU + 1
			var dd := cc + 1
			I.append_array([a, b, cc, b, dd, cc])

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_INDEX] = I
	var cmesh := ArrayMesh.new()
	cmesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

	var grp := Node3D.new()
	grp.name = nm
	parent.add_child(grp)

	var cmat := ShaderMaterial.new()
	cmat.shader = OhSereneFauna.FALL_SHADER
	cmat.set_shader_parameter("colour", tint_lin)
	cmat.set_shader_parameter("opacity", 0.92)
	cmat.set_shader_parameter("lip_w", lip_w)
	cmat.set_shader_parameter("side_margin", 0.0)
	cmat.set_shader_parameter("side_edge", lip_w * 0.16)
	cmat.set_shader_parameter("lip_k", 0.92)
	cmat.set_shader_parameter("foot_k", 0.90)
	cmat.set_shader_parameter("wk_fall", Vector4(0.42, 0.42 * 14.0, maxf(1.8, lip_w * 0.20), 0.0))

	var curtain := MeshInstance3D.new()
	curtain.name = "WaterfallCurtain"
	curtain.mesh = cmesh
	curtain.material_override = cmat
	curtain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grp.add_child(curtain)

	var pr_r := clampf(minf(pool_r * 0.58, foot_w * 1.15), 4.0, 30.0)
	var disc := MeshInstance3D.new()
	disc.name = "WaterfallPlungeFoam"
	var pm := PlaneMesh.new()
	pm.size = Vector2(2.0 * pr_r, 2.0 * pr_r)
	pm.subdivide_width = 6
	pm.subdivide_depth = 6
	disc.mesh = pm
	var pmat := ShaderMaterial.new()
	pmat.shader = OhSereneFauna.PLUNGE_SHADER
	pmat.set_shader_parameter("wk_plunge", Vector4(foot_center.x, foot_center.z, pr_r * 0.42, 0.0))
	pmat.set_shader_parameter("plunge_fade", Vector3(foot_center.x, foot_center.z, pr_r))
	disc.material_override = pmat
	disc.position = Vector3(foot_center.x, foot_y_world + 0.08, foot_center.z)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grp.add_child(disc)
	return grp


# ==============================================================================
# 2. NEAR-LOD FELSENMEER BOULDER FIELDS & FAR-LOD CORDILLERAN SKYLINE HORNS
# ==============================================================================

func _scatter_near_felsenmeer(
	parent: Node3D,
	sampler: RefCounted,
	focus: Vector2,
	cam_2d: Vector2,
	tgt_2d: Vector2,
	mat_key: String,
	count: int,
	rad_max: float,
	seed_i: int,
	shelf_y: float = NAN
) -> int:
	var bx: Vector4 = sampler.get("core_box")
	var rng := KRand.Stream.new(seed_i)
	var buckets: Array = [[], [], []]
	var placed := 0
	var tries := 0
	var seg := tgt_2d - cam_2d
	var sl2 := maxf(seg.length_squared(), 1.0)

	while placed < count and tries < count * 8:
		tries += 1
		var r := 11.0 + pow(rng.next(), 0.72) * rad_max
		var a := rng.next() * TAU
		var px := clampf(focus.x + cos(a) * r, bx.x + 8.0, bx.z - 8.0)
		var pz := clampf(focus.y + sin(a) * r, bx.y + 8.0, bx.w - 8.0)
		var u := clampf((Vector2(px, pz) - cam_2d).dot(seg) / sl2, 0.0, 1.0)
		if Vector2(px, pz).distance_to(cam_2d + seg * u) < 8.5 and u < 0.75:
			continue
		if Vector2(px, pz).distance_to(focus) < 12.0:
			continue
		var th := float(sampler.call("terrain_h", px, pz))
		var wh := float(sampler.call("water_h", px, pz))
		if not is_nan(shelf_y) and Vector2(px, pz).distance_to(focus) < rad_max:
			th = maxf(th, shelf_y)
		if not is_finite(th) or wh > th - 0.05:
			continue
		# talus rests below its angle of repose: no block on a face steeper than 42 deg (the open world's drawn faces reach 55,
		# where the seat's 2.6 m corner cap would leave a block's downhill side standing off the ground)
		if sampler.has_method("slope_deg") and float(sampler.call("slope_deg", px, pz)) > 42.0:
			continue
		var sx := 0.75 + pow(rng.next(), 1.7) * 2.8
		var sy := sx * (0.55 + rng.next() * 0.55)
		var sz := sx * (0.75 + rng.next() * 0.45)
		var gy := CtbLiving._min_corner_y(sampler, px, pz, maxf(sx, sz) * 0.65) - 0.22 * sy
		if not is_nan(shelf_y) and Vector2(px, pz).distance_to(focus) < rad_max:
			gy = maxf(gy, shelf_y - 0.22 * sy)
		var basis := Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3(sx, sy, sz))
		(buckets[placed % 3] as Array).append(Transform3D(basis, Vector3(px, gy + sy * 0.34, pz)))
		placed += 1

	var grp := Node3D.new()
	grp.name = "NearFelsenmeerAndTalus"
	parent.add_child(grp)
	var b_mat: Material = _mats.get(mat_key, _mats.get("megabreccia"))
	for bi: int in range(3):
		var xfs: Array = buckets[bi]
		if xfs.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _boulder_meshes[bi] as Mesh
		mm.instance_count = xfs.size()
		for i: int in range(xfs.size()):
			mm.set_instance_transform(i, xfs[i] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "FelsenmeerMM_%d" % bi
		mmi.multimesh = mm
		# the instances as data too: a headless run's dummy renderer keeps no MultiMesh transforms (the open world's seat test)
		mmi.set_meta("xforms", xfs)
		mmi.material_override = b_mat
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		grp.add_child(mmi)
	return placed


func _build_far_cordilleran_ring(
	parent: Node3D,
	sampler: RefCounted,
	center: Vector2,
	primary_mat: String,
	ring_r: float,
	peak_h: float,
	count: int,
	seed_i: int,
	skip_angle_rad: float = NAN
) -> int:
	var grp := Node3D.new()
	grp.name = "FarCordilleranPeakRing"
	parent.add_child(grp)
	var rng := KRand.Stream.new(seed_i)
	var built := 0
	for i: int in range(count):
		var ang := float(i) / float(count) * TAU + (rng.next() - 0.5) * 0.22
		if not is_nan(skip_angle_rad) and absf(angle_difference(ang, skip_angle_rad)) < 0.52:
			continue
		var dist := ring_r * (0.88 + rng.next() * 0.28)
		var px := center.x + cos(ang) * dist
		var pz := center.y + sin(ang) * dist
		var rx := 220.0 + rng.next() * 120.0
		var rz := 175.0 + rng.next() * 95.0
		var ry := peak_h * (0.76 + rng.next() * 0.38)
		_place_massif(grp, sampler, px, pz, rx, ry, rz, primary_mat, seed_i + i * 13, ang + PI * 0.5, true, false, true)
		built += 1
	return built


# ==============================================================================
# 3. APPLY FULL NEAR / MID / FAR NATURALLY-ERODED MOUNTAIN PASS PER STATION
# ==============================================================================

func build_station_relief(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	hero_eye: Vector3,
	hero_tgt: Vector3,
	stats: Dictionary
) -> void:
	var root := Node3D.new()
	root.name = "CordilleranMountainRelief"
	parent.add_child(root)

	var cam_2d := Vector2(hero_eye.x, hero_eye.z)
	var tgt_2d := Vector2(hero_tgt.x, hero_tgt.z)
	var near_rocks := 0
	var mid_massifs := 0
	var far_peaks := 0

	if biome_id == "seouterwall":
		match station_id:
			"babalhawa":
				# Twin Godsgate Pass Massifs: Cohesive West Hornblende-Tibasalt Horst vs East Glaciated Granite-Gneiss Horst (zero clashing orange blobs!)
				_place_eroded_range(root, sampler, -205.0, -78.0, 320.0, 240.0, 148.0, "tibasalt", 301, 0.52, 2.4, 24.0, -1.0, 0.1, 0.4, true)
				_place_eroded_range(root, sampler, 212.0, -72.0, 340.0, 250.0, 156.0, "granite_gneiss", 303, -0.48, 2.6, 26.0, -1.0, 0.1, 0.4, true)
				_place_massif(root, sampler, 225.0, 105.0, 105.0, 96.0, 88.0, "megabreccia", 304, -0.85, false, false, true)
				mid_massifs += 4
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2.ZERO, cam_2d, tgt_2d, "granite_gneiss", 68, 135.0, 309)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2.ZERO, "granite_gneiss", 860.0, 255.0, 10, 310, 2.35)

			"gatetarn":
				# Oasis 1 (Gate-Bell Tarn): Cohesive Glaciated Granite-Gneiss & Dark Tibasalt Cirque Amphitheatre (Yading reference!),
				# Towering 198 m Headwall ABOVE a Rock-Gorge-Draped Hanging-Valley Cataract & Grounded Tarn Basin (ZERO clashing orange palagonite!)
				var gt_rng := _place_eroded_range(root, sampler, -348.0, -452.0, 680.0, 290.0, 198.0, "granite_gneiss", 321, 0.0, 3.6, 78.0, 0.50, 0.09, 0.14, true)
				_place_massif(root, sampler, -635.0, -415.0, 125.0, 134.0, 98.0, "tibasalt", 324, 0.42, true, false, true)
				_place_massif(root, sampler, -65.0, -418.0, 128.0, 138.0, 102.0, "tibasalt", 325, -0.44, true, false, true)

				# Grounded tarn surface (`min_corner_y` across basin + deep 8 m buried skirt so zero shoreline edge ever floats!)
				var tarn_y := CtbLiving._min_corner_y(sampler, -348.0, -412.0, 42.0) + 0.32
				var tarn := MeshInstance3D.new()
				tarn.name = "GateBellTarn"
				var pm := CylinderMesh.new()
				pm.top_radius = 58.0; pm.bottom_radius = 64.0; pm.height = 8.0; pm.radial_segments = 36
				tarn.mesh = pm
				tarn.material_override = _mats["tarn_water"]
				tarn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				tarn.position = Vector3(-348.0, tarn_y - 4.0, -412.0)
				root.add_child(tarn)

				attach_gorge_waterfall_to_range(root, gt_rng, 0.50, tarn_y, 9.5, 17.0, 22.0, "GateBellCirqueFall")
				mid_massifs += 5
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(-342.0, -284.0), cam_2d, tgt_2d, "granite_gneiss", 72, 138.0, 338)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2(-360.0, -320.0), "granite_gneiss", 920.0, 265.0, 9, 339, 2.4)

			"ambertarn":
				# Oasis 2: Stepped Amber & Opaline Rimstone Terraces descending into Amber-Sinter Tarn + Continuous Eroded Cirque Headwall
				for ti: int in range(6):
					var u := float(ti) / 5.0
					var sx := lerpf(276.0, 148.0, u)
					var sz := lerpf(-334.0, -304.0, u)
					var tr_r := 13.0 + float(ti) * 1.6
					# seated on the mean of its rim, not its lowest corner, and battered (2026-12-21, the SE expansion's shots: on
					# the open world's steeper ground a terrace seated on its low corner stood as a 4 m sheer-sided disc)
					var sy := maxf(0.05, CtbLiving._min_corner_y(sampler, sx, sz, tr_r * 0.75))
					if sampler.has_method("slope_deg"):
						var ms := 0.0
						for k in 8:
							var ang := TAU * float(k) / 8.0
							ms += float(sampler.call("terrain_h", sx + cos(ang) * tr_r, sz + sin(ang) * tr_r))
						sy = maxf(0.05, ms / 8.0 - 0.6)
					var step_disc := MeshInstance3D.new()
					var cm := CylinderMesh.new()
					cm.top_radius = tr_r
					cm.bottom_radius = cm.top_radius + (6.5 if sampler.has_method("slope_deg") else 3.2)
					cm.height = 4.2
					cm.radial_segments = 24
					step_disc.mesh = cm
					step_disc.material_override = _mats["sinter_amber" if (ti % 2 == 0) else "sinter_white"]
					step_disc.position = Vector3(sx, sy - 1.65 + (1.0 - u) * 0.85, sz)
					root.add_child(step_disc)
					# a rimstone dam holds a pool (2026-12-22, the quality pass: each tier read as a plain pale disc): the tier's
					# top is a shallow pool of the tarn's water inside a raised sinter lip, the lip in the tier's own sinter
					var top_y := step_disc.position.y + cm.height * 0.5
					var lip := MeshInstance3D.new()
					var lm := TorusMesh.new()
					lm.inner_radius = tr_r - 0.75
					lm.outer_radius = tr_r + 0.05
					lm.rings = 48
					lm.ring_segments = 8
					lip.mesh = lm
					lip.material_override = step_disc.material_override
					lip.scale = Vector3(1.0, 0.7, 1.0)
					lip.position = Vector3(sx, top_y + 0.05, sz)
					root.add_child(lip)
					var pool := MeshInstance3D.new()
					var pm := CylinderMesh.new()
					pm.top_radius = tr_r - 0.45
					pm.bottom_radius = pm.top_radius
					pm.height = 0.1
					pm.radial_segments = 32
					pool.mesh = pm
					pool.material_override = _mats["tarn_water"]
					pool.position = Vector3(sx, top_y + 0.12, sz)
					root.add_child(pool)
				_place_eroded_range(root, sampler, 225.0, -455.0, 760.0, 280.0, 172.0, "megabreccia", 341, -0.14, 3.6, 56.0, -1.0, 0.1, 0.14, true)
				mid_massifs += 4
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(228.0, -256.0), cam_2d, tgt_2d, "megabreccia", 54, 125.0, 348)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2(120.0, -280.0), "megabreccia", 880.0, 250.0, 9, 349, 3.1)

			"mirrorscarp":
				# Oasis 3: Continuous 1,180 m Eroded Cordillera spanning full skyline with Lower Triangular Slickenside Fault-Mirror Facets & High Snow Couloirs!
				_place_eroded_range(root, sampler, 138.0, 625.0, 1180.0, 310.0, 186.0, "fault_mirror", 361, PI, 4.4, 48.0, -1.0, 0.1, 0.14, true)
				_place_eroded_range(root, sampler, 138.0, 920.0, 1680.0, 380.0, 265.0, "granite_gneiss", 365, PI + 0.04, 5.2, 64.0, -1.0, 0.1, 0.14, true)
				mid_massifs += 5
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(132.0, 424.0), cam_2d, tgt_2d, "megabreccia", 72, 145.0, 368)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2(120.0, 480.0), "granite_gneiss", 980.0, 265.0, 9, 369, -2.6)

			"jadecrest":
				# Oasis 4: +4,380 m Jade-Karst Polje — Dry Karst Shore Terrace + Bowed Fluted Limestone Cirque Amphitheatre & Gorge-Draped Resurgence Fall!
				var shelf := MeshInstance3D.new()
				var scm := CylinderMesh.new()
				scm.top_radius = 68.0; scm.bottom_radius = 84.0; scm.height = 6.4; scm.radial_segments = 28
				shelf.mesh = scm
				shelf.material_override = _mats["karst"]
				shelf.position = Vector3(180.0, -1.95, -555.0)
				root.add_child(shelf)

				var jc_rng := _place_eroded_range(root, sampler, 185.0, -640.0, 740.0, 265.0, 176.0, "karst", 381, 0.04, 3.8, 86.0, 0.51, 0.09, 0.14, true)
				var jc_wl := maxf(0.15, float(sampler.call("water_h", 185.0, -625.0)))
				attach_gorge_waterfall_to_range(root, jc_rng, 0.51, jc_wl, 9.0, 16.0, 23.0, "JadeKarstResurgenceSpring")
				mid_massifs += 5
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(180.0, -555.0), cam_2d, tgt_2d, "karst", 46, 62.0, 388, 1.25)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2(40.0, -480.0), "karst", 880.0, 250.0, 9, 389, 2.2)

			"coppertarn":
				# Oasis 5: Continuous Glaciated Copper-Skarn & Granite-Breccia Cirque Headwall (188 m tall!) + Rock-Gorge-Draped Verdigris Cataract (`0` thin-air ribbons!)
				var ct_rng := _place_eroded_range(root, sampler, 144.0, -472.0, 740.0, 285.0, 188.0, "copper_skarn", 401, -0.10, 3.8, 72.0, 0.50, 0.09, 0.14, true)
				_place_massif(root, sampler, -185.0, -460.0, 118.0, 134.0, 96.0, "megabreccia", 408, 0.35, true, false, true)
				_place_massif(root, sampler, 465.0, -465.0, 120.0, 138.0, 96.0, "megabreccia", 409, -0.45, true, false, true)
				var ct_wl := maxf(0.15, maxf(float(sampler.call("water_h", 140.0, -455.0)), float(sampler.call("terrain_h", 140.0, -455.0))))
				attach_gorge_waterfall_to_range(root, ct_rng, 0.50, ct_wl, 9.5, 17.5, 24.0, "CopperVeinSkarnFall")
				mid_massifs += 5
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(204.0, -396.0), cam_2d, tgt_2d, "megabreccia", 60, 118.0, 418)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2(-60.0, -320.0), "megabreccia", 880.0, 265.0, 9, 419, 2.9)

			"crest":
				# High SE Outer Wall Cordilleran Divide (+4,450 m): Sweeping Connected Serrated Arête Range, Dendritic Snow Couloirs & Scree Fans!
				_place_eroded_range(root, sampler, -230.0, -985.0, 920.0, 310.0, 196.0, "granite_gneiss", 431, 0.08, 4.4, 52.0, -1.0, 0.1, 0.14, true)
				mid_massifs += 5
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(-240.0, -896.0), cam_2d, tgt_2d, "granite_gneiss", 74, 140.0, 438)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2(-240.0, -896.0), "granite_gneiss", 920.0, 275.0, 10, 439)

	elif biome_id == "stalker-gate":
		match station_id:
			"defiles":
				# 85 m Strike-Slip Canyon: Set Upper-Rim Cordilleras well behind the outer canyon plateaus (`z = -415 / +420`)
				# AND anchor their bases below the deepest defile floor (`def_floor_y - 25 m`) so ZERO unanchored skirt can ever appear in the sky!
				var def_floor_y := float(sampler.call("terrain_h", 0.0, 0.0))
				for dx_s: float in [-140.0, -60.0, 0.0, 60.0, 140.0]:
					for dz_s: float in [-80.0, -20.0, 0.0, 20.0, 80.0]:
						def_floor_y = minf(def_floor_y, float(sampler.call("terrain_h", dx_s, dz_s)))
				var r_n := _place_eroded_range(root, sampler, 10.0, -415.0, 1120.0, 340.0, 255.0, "columnar", 501, 0.04, 4.4, 16.0, -1.0, 0.1, 0.14, true)
				var r_s := _place_eroded_range(root, sampler, 18.0, 420.0, 1120.0, 340.0, 250.0, "granite_gneiss", 511, PI + 0.04, 4.2, 16.0, -1.0, 0.1, 0.14, true)
				r_n.position.y = minf(r_n.position.y, def_floor_y - 12.0)
				r_s.position.y = minf(r_s.position.y, def_floor_y - 12.0)
				mid_massifs += 6
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(6.0, -22.0), cam_2d, tgt_2d, "megabreccia", 54, 120.0, 518)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2.ZERO, "granite_gneiss", 980.0, 295.0, 10, 519, 0.0)

			"gatehouse":
				# Four-Way Tectonic X-Junction: Four Broad Eroded Corner Horst Massifs Framing the Converging Pass Corridors!
				for q_pt: Vector2 in [Vector2(-215.0, -208.0), Vector2(218.0, -204.0), Vector2(-222.0, 212.0), Vector2(214.0, 214.0)]:
					_place_massif(root, sampler, q_pt.x, q_pt.y, 118.0, 152.0, 98.0, "granite_gneiss", 530 + int(absf(q_pt.x)), atan2(q_pt.y, q_pt.x), true, false, true)
				mid_massifs += 4
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(36.0, 28.0), cam_2d, tgt_2d, "megabreccia", 56, 130.0, 548)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2.ZERO, "granite_gneiss", 880.0, 280.0, 10, 549)

			"north-col":
				# +2,460 m North Col & Gate Tarn: Continuous Eastern Horst Escarpment + Terrain-Grounded Aufeis Tarn Collar + Outer Skyline Cordilleran Horns!
				_place_eroded_range(root, sampler, 108.0, -10.0, 420.0, 210.0, 112.0, "granite_gneiss", 561, -PI * 0.5, 3.2, 32.0, -1.0, 0.1, 0.4, true)
				for ai: int in range(7):
					var aa := -1.2 + float(ai) * 0.42
					var ax := 36.0 + cos(aa) * 54.0
					var az := -18.0 + sin(aa) * 44.0
					var ay := CtbLiving._min_corner_y(sampler, ax, az, 4.8)
					var slab := MeshInstance3D.new()
					var acm := CylinderMesh.new()
					acm.top_radius = 4.5; acm.bottom_radius = 5.8; acm.height = 1.8; acm.radial_segments = 10
					slab.mesh = acm
					slab.material_override = _mats["aufeis_ice"]
					slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					slab.position = Vector3(ax, ay - 0.72, az)
					slab.rotation.y = aa
					slab.scale = Vector3(1.4, 1.0, 0.8)
					root.add_child(slab)
				mid_massifs += 4
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(-56.0, 42.0), cam_2d, tgt_2d, "granite_gneiss", 64, 128.0, 575)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2.ZERO, "granite_gneiss", 1120.0, 360.0, 10, 576)

			"vapora":
				# +1,910 m Lake Vapora Pull-Apart Geothermal Caldera: Bowed Eroded Volcanic Caldera Rim, Grounded Steaming Sinter Shore & High Skyline!
				_place_eroded_range(root, sampler, 152.0, 12.0, 520.0, 220.0, 118.0, "tibasalt", 581, -PI * 0.48, 3.4, 78.0, -1.0, 0.1, 0.4, false)
				for si2: int in range(5):
					var sa2 := -0.9 + float(si2) * 0.38
					var sx2 := cos(sa2) * 116.0
					var sz2 := sin(sa2) * 110.0
					var sy2 := maxf(-INF if near_only else 1909.8, CtbLiving._min_corner_y(sampler, sx2, sz2, 8.5))      # (1909.8: its own page's lake)
					var sdisc := MeshInstance3D.new()
					var scm2 := CylinderMesh.new()
					scm2.top_radius = 10.5; scm2.bottom_radius = 13.8; scm2.height = 3.6; scm2.radial_segments = 20
					sdisc.mesh = scm2
					sdisc.material_override = _mats["sinter_white" if (si2 % 2 == 0) else "sinter_amber"]
					sdisc.position = Vector3(sx2, sy2 - 1.35, sz2)
					root.add_child(sdisc)
				mid_massifs += 5
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(-118.0, 74.0), cam_2d, tgt_2d, "tibasalt", 52, 115.0, 588)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2.ZERO, "granite_gneiss", 1140.0, 350.0, 10, 589)

	# THE OPEN WORLD (xanadu/xa_bowl_se_sites.gd): the drawn ground is the mountains there, so the page's mid massifs and far
	# ring (its skyline, stood up round a page with no land past its edge) are taken out and only the near felsenmeer is kept. With them
	# goes what is draped on them (HUNG): their falls, in the air there or under the ground, and the Gate-Bell pond at the foot of one, a disc
	# standing out of the drawn slope beside the real tarn
	if near_only:
		for ch: Node in root.get_children():
			var nm := str(ch.name)
			if nm.begins_with("CordilleranRange_") or nm.begins_with("MountainMassif_") or nm == "FarCordilleranPeakRing" or nm in HUNG:
				root.remove_child(ch)
				ch.free()
		mid_massifs = 0
		far_peaks = 0
	stats["mountain_near_boulders"] = near_rocks
	stats["mountain_mid_massifs"] = mid_massifs
	stats["mountain_far_peaks"] = far_peaks
