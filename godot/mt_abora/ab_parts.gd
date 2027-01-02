extends RefCounted
## BESPOKE SCULPTED ARCHITECTURAL, LITURGICAL, ACOUSTIC & VOLCANIC-ALPINE PROPS
## FOR THE SUMMIT OF MT. ABORA PILGRIMAGE SHRINE.
##
## STRICT INVARIANTS:
##   1. kit.cyl() is ALWAYS vertical Y-axis (horizontal bars/axles use kit.bx or oriented MeshInstance3D).
##   2. ZERO English prose in 3D geometry (num_plaque accepts pure digits/ratios/degree marks only).
##   3. Every freestanding hero piece registers a real collider (solid/sol_cyl) -> 0 LookAudit insides!
##   4. Every translucent prism housing uses 4 separate thin vertical panes -> ZERO Forward+ self-sorting!
##   5. ZERO hypoxia/oxygen props and ZERO glaciers (1.174 atm dense air, +7.4 C mean / -7.0 C rime wind!).

const KMeshyProps := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")

static var _vol_beam_shader: Shader = null
static var _smoke_shader: Shader = null
static var _lake_shader: Shader = null


## Sky-Coupled Reflective Volcanic Crater Lake ("Mirror of the Dome in Air") ShaderMaterial!
## Zero cyan night-glow: mirror-black obsidian at midnight (u_day_k=0), twilight indigo reflecting
## giant ringed planet & warm vigil lanterns at dusk, deep rippled sapphire mirror reflecting caldera rim by day!
static var _volc_shader: Shader = null

static func mirror_lake_mat() -> ShaderMaterial:
	if _lake_shader == null:
		_lake_shader = Shader.new()
		_lake_shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform float u_day_k = 1.0;
uniform float u_dusk_k = 0.0;
uniform float u_pass_k = 0.0;
uniform float u_shadow_k = 0.0;
uniform float u_ring_k = 0.0;
uniform vec3 u_glow_col = vec3(0.24, 0.94, 0.98);
varying vec3 v_wp;
void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	// Domain-warped 6-direction organic alpine breeze ripples modulated by smooth glassy wind-fetch patches (ZERO parallel stripes!)
	float dwx = sin(v_wp.z * 0.045 + cos(v_wp.x * 0.038) * 1.9) * 4.2 + cos(v_wp.x * 0.092 - v_wp.z * 0.071) * 1.8;
	float dwz = cos(v_wp.x * 0.041 + sin(v_wp.z * 0.052) * 1.8) * 4.2 + sin(v_wp.z * 0.088 + v_wp.x * 0.066) * 1.8;
	vec2 wp = v_wp.xz + vec2(dwx, dwz);
	float fetch_k = 0.36 + 0.64 * smoothstep(-0.35, 0.55, sin(v_wp.x * 0.028 + v_wp.z * 0.021) * cos(v_wp.z * 0.034 - v_wp.x * 0.019));
	float p1 = wp.x * 0.27 + wp.y * 0.19;
	float p2 = wp.x * -0.18 + wp.y * 0.33;
	float p3 = wp.x * 0.51 - wp.y * 0.44;
	float p4 = wp.x * -0.63 - wp.y * 0.29;
	float p5 = wp.x * 1.07 + wp.y * 0.83;
	float p6 = wp.x * -0.94 + wp.y * 1.19;
	float rip = (sin(p1) * 0.24 + cos(p2) * 0.22 + sin(p3) * 0.18 + cos(p4) * 0.16 + sin(p5) * 0.11 + cos(p6) * 0.09) * fetch_k;
	float dx = (cos(p1) * 0.08 + sin(p2) * 0.06 + cos(p3) * 0.10 + sin(p4) * 0.09 + cos(p5) * 0.09 + sin(p6) * 0.08) * fetch_k;
	float dz = (cos(p1) * 0.06 - sin(p2) * 0.09 - cos(p3) * 0.09 + sin(p4) * 0.05 + cos(p5) * 0.07 - sin(p6) * 0.09) * fetch_k;
	// Perturb world-aligned view normal softly so sunlit water gleams organically without parallel scanlines!
	vec3 w_n = normalize(vec3(-dx * 0.11, 1.0, -dz * 0.11));
	vec3 v_n = normalize((VIEW_MATRIX * vec4(w_n, 0.0)).xyz);
	NORMAL = v_n;
	float ndv = clamp(dot(normalize(VIEW), v_n), 0.0, 1.0);
	float fres = pow(1.0 - ndv, 2.6);

	// Rich alpine caldera bathymetry (deep cobalt-sapphire basin grading to dark mineral olive-teal along reed shore!)
	float c_dist = length(v_wp.xz - vec2(0.0, -268.0));
	float shore_k = smoothstep(130.0, 228.0, c_dist);
	float near_shore = smoothstep(182.0, 232.0, c_dist);

	vec3 col_night = vec3(0.006, 0.010, 0.018);
	vec3 col_dusk  = vec3(0.020, 0.044, 0.088);
	vec3 col_day_deep  = vec3(0.014, 0.056, 0.132);
	vec3 col_day_shore = vec3(0.028, 0.088, 0.104);
	vec3 col_day = mix(col_day_deep, col_day_shore, shore_k * 0.72);
	vec3 base_col = mix(col_night, col_day, u_day_k);
	base_col = mix(base_col, col_dusk, u_dusk_k * (1.0 - u_day_k * 0.5));

	// Sky & Mirrored Caldera Rim Reflection ("Mirror of the Dome in Air" — dark basalt hills reflected near outer shore!)
	float rim_ang = atan(v_wp.x, -(v_wp.z + 268.0));
	float rim_profile = 0.52 + 0.24 * sin(rim_ang * 3.0 + 1.4) + 0.16 * cos(rim_ang * 7.0 - 2.1) + 0.10 * sin(rim_ang * 13.0);
	float rim_refl_band = smoothstep(150.0 - rim_profile * 24.0, 222.0, c_dist + rip * 7.5);
	vec3 hill_refl_day = vec3(0.048, 0.044, 0.042) * (0.85 + 0.25 * rip);
	vec3 sky_night = vec3(0.014, 0.022, 0.040);
	vec3 sky_dusk  = vec3(0.11, 0.16, 0.28);
	vec3 sky_day   = mix(vec3(0.10, 0.25, 0.44), vec3(0.24, 0.44, 0.64), clamp(fres * 1.15, 0.0, 1.0));
	sky_day = mix(sky_day, hill_refl_day, rim_refl_band * 0.76);
	vec3 sky_refl = mix(sky_night, sky_day, u_day_k);
	sky_refl = mix(sky_refl, sky_dusk, u_dusk_k * (1.0 - u_day_k * 0.5));
	sky_refl = mix(sky_refl, hill_refl_day * 0.35, rim_refl_band * 0.65 * u_dusk_k);

	// Soft daytime & twilight reflection of the giant ringed gas giant overhead + sparkling wind-wave glints!
	float planet_x = exp(-pow((v_wp.x - 16.0) / 42.0, 2.0)) * smoothstep(-76.0, -145.0, v_wp.z) * (1.0 - near_shore);
	float ring_band = exp(-pow((v_wp.z + 185.0 - v_wp.x * 0.35) / 14.0, 2.0)) * (1.0 - near_shore);
	vec3 planet_refl_dusk = (vec3(0.18, 0.32, 0.52) * planet_x + vec3(0.26, 0.36, 0.48) * ring_band * 0.45) * u_dusk_k * (0.68 + 0.32 * rip);
	vec3 planet_refl_day  = (vec3(0.14, 0.24, 0.36) * planet_x + vec3(0.24, 0.32, 0.40) * ring_band * 0.55) * u_day_k * (0.65 + 0.35 * rip);
	float sun_glint = pow(clamp(0.5 + 0.5 * rip, 0.0, 1.0), 8.0) * smoothstep(-72.0, -190.0, v_wp.z) * u_day_k * (1.0 - rim_refl_band * 0.8);

	// Warm golden lantern shimmer near Vigil Pier (z=-78..-104)
	float pier_d = length(vec2(v_wp.x * 0.65, v_wp.z + 85.0));
	float pier_warm = exp(-pier_d * 0.095) * (0.55 + 0.45 * abs(rip));
	vec3 lantern_refl = vec3(0.95, 0.62, 0.22) * pier_warm * (0.48 * u_dusk_k + 0.16 * (1.0 - u_day_k));

	// Natural optical Station-Pass shimmer band across the mirror water (ZERO cyan night glow when dormant!)
	float st_d = length(v_wp.xz - vec2(0.0, -90.0));
	float st_core = exp(-pow(st_d / 14.0, 2.0)) * (0.68 + 0.32 * sin(st_d * 1.15 + rip * 2.0));
	float st_ring = exp(-pow((st_d - 9.5) / 2.2, 2.0)) * (0.45 + 0.55 * abs(rip));
	float st_amp = u_pass_k * (0.16 + 0.22 * u_shadow_k + 0.22 * u_ring_k);
	vec3 st_shimmer = u_glow_col * (st_core * 0.55 + st_ring * 0.45) * st_amp;

	vec3 final_albedo = mix(base_col, sky_refl, clamp(0.18 + fres * 0.64, 0.0, 0.80));
	final_albedo = mix(final_albedo, vec3(0.032, 0.046, 0.036), near_shore * 0.55 * u_day_k);
	ALBEDO = final_albedo * (0.88 + 0.18 * rip);
	ROUGHNESS = mix(0.12, 0.28, abs(rip) * 0.5 + rim_refl_band * 0.25);
	METALLIC = 0.08;
	SPECULAR = 0.72;
	EMISSION = planet_refl_dusk * 0.64 + planet_refl_day * 0.32 + vec3(0.32, 0.46, 0.60) * sun_glint * 0.38 + lantern_refl * 0.50 + st_shimmer;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = _lake_shader
	return sm


## Procedural World-Space Volcanic Andesite/Tuff Strata & Basalt Scree Shader (ZERO UV stripes, ZERO Play-Doh blobs, ZERO snow!)
static func volcanic_slope_mat(base_col := Color(0.15, 0.14, 0.15), strata_col := Color(0.28, 0.17, 0.13),
		scrub_col := Color(0.18, 0.25, 0.14), haze_col := Color(0.26, 0.31, 0.39), haze_start := 260.0, haze_end := 860.0) -> ShaderMaterial:
	if _volc_shader == null:
		_volc_shader = Shader.new()
		_volc_shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 u_base_col = vec3(0.15, 0.14, 0.15);
uniform vec3 u_strata_col = vec3(0.28, 0.17, 0.13);
uniform vec3 u_scrub_col = vec3(0.18, 0.25, 0.14);
uniform vec3 u_haze_col = vec3(0.26, 0.31, 0.39);
uniform float u_haze_start = 260.0;
uniform float u_haze_end = 860.0;
varying vec3 v_wp;
varying vec3 v_wn;
void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec3 wn = normalize(v_wn);
	// Multi-scale world-space rock fracture, volcanic strata & scree grain (100% UV-free, ZERO brick-grid stripes!)
	float warp = sin(v_wp.x * 0.035 + v_wp.z * 0.028) * 5.2 + cos(v_wp.x * 0.082 - v_wp.z * 0.064) * 2.1;
	float strata_w = sin((v_wp.y + warp) * 0.32) * 0.5 + 0.5;
	float strata_fine = sin((v_wp.y + warp * 0.45) * 1.15) * 0.5 + 0.5;
	float ridge_crag = abs(sin(v_wp.x * 0.065 + v_wp.z * 0.055) * cos(v_wp.z * 0.072 - v_wp.x * 0.048));
	float scree_m = sin(v_wp.x * 0.42 + v_wp.y * 0.31) * cos(v_wp.z * 0.39 - v_wp.y * 0.27);
	float scree_f = sin(v_wp.x * 1.65 - v_wp.z * 1.48) * cos(v_wp.y * 1.80 + v_wp.x * 1.12);
	float grain = scree_m * 0.55 + scree_f * 0.45;

	// Alternate charcoal volcanic basalt & muted iron-rich volcanic tuff ledges with dark talus gullies
	vec3 rock = mix(u_base_col * (0.76 + 0.34 * ridge_crag), u_strata_col, smoothstep(0.58, 0.92, strata_w) * 0.42);
	rock *= (0.86 + 0.20 * strata_fine + 0.16 * grain);

	// Sparse wind-bent dark olive-alpine scrub clinging strictly to gentler lower slopes (ZERO snow, ZERO pastel stripes!)
	float flat_k = smoothstep(0.64, 0.92, abs(wn.y));
	float elev_k = smoothstep(54.0, -6.0, v_wp.y) * smoothstep(-105.0, -22.0, v_wp.y);
	float patch_k = smoothstep(0.22, 0.66, sin(v_wp.x * 0.048 + v_wp.z * 0.062) * cos(v_wp.z * 0.036 - v_wp.x * 0.052) + 0.26);
	vec3 col = mix(rock, u_scrub_col * (0.78 + 0.24 * scree_m), flat_k * elev_k * patch_k * 0.52);

	// Soft dark volcanic-slate atmospheric depth haze for distant ranges (never pale/snowy!)
	float dist = length(v_wp.xz);
	float haze = smoothstep(u_haze_start, u_haze_end, dist) * 0.30;
	ALBEDO = mix(col, u_haze_col, haze);
	ROUGHNESS = clamp(0.95 - 0.04 * grain, 0.90, 0.99);
	METALLIC = 0.0;
	SPECULAR = 0.02;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = _volc_shader
	sm.set_shader_parameter("u_base_col", Vector3(base_col.r, base_col.g, base_col.b))
	sm.set_shader_parameter("u_strata_col", Vector3(strata_col.r, strata_col.g, strata_col.b))
	sm.set_shader_parameter("u_scrub_col", Vector3(scrub_col.r, scrub_col.g, scrub_col.b))
	sm.set_shader_parameter("u_haze_col", Vector3(haze_col.r, haze_col.g, haze_col.b))
	sm.set_shader_parameter("u_haze_start", haze_start)
	sm.set_shader_parameter("u_haze_end", haze_end)
	return sm


## Soft Additive Fresnel Volumetric Station-Pass Prism Beam (Cyan on Sunlit / Amber on Shadow!)
## Uses normalized local VERTEX.y (0..1) so BOTH roof oculus top AND floor dais base feather smoothly to 0.0!
static func volumetric_beam_mat(col: Color, strength := 1.0, beam_h := 7.2) -> ShaderMaterial:
	if _vol_beam_shader == null:
		_vol_beam_shader = Shader.new()
		_vol_beam_shader.code = """
shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;
uniform vec3 u_color = vec3(0.24, 0.94, 0.98);
uniform float u_strength = 1.0;
uniform float u_beam_h = 7.2;
varying float v_norm_y;
void vertex() {
	v_norm_y = clamp((VERTEX.y / max(u_beam_h, 0.1)) + 0.5, 0.0, 1.0);
}
void fragment() {
	float ndv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fres = pow(ndv, 3.20);
	float v_fade = smoothstep(0.0, 0.26, v_norm_y) * smoothstep(1.0, 0.72, v_norm_y);
	float cam_d = length(VERTEX);
	float near_fade = smoothstep(2.2, 5.5, cam_d);
	float shimmer = 0.86 + 0.14 * sin(UV.x * 18.84955 + v_norm_y * 9.0);
	float a = clamp(fres * v_fade * near_fade * shimmer * 0.20 * u_strength, 0.0, 0.28);
	ALBEDO = u_color;
	ALPHA = a;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = _vol_beam_shader
	sm.set_shader_parameter("u_color", Vector3(col.r, col.g, col.b))
	sm.set_shader_parameter("u_strength", strength)
	sm.set_shader_parameter("u_beam_h", beam_h)
	return sm


## Delicate Translucent Wispy Steam Shader (Butter-Tea Kettle & Geothermal Warm-Vent Breath)
static func wispy_steam_mat(col: Color, strength := 0.85) -> ShaderMaterial:
	if _smoke_shader == null:
		_smoke_shader = Shader.new()
		_smoke_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;
uniform vec3 u_color = vec3(0.95, 0.92, 0.86);
uniform float u_strength = 0.85;
void fragment() {
	float ndv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float edge = pow(ndv, 2.4);
	float v_fade = smoothstep(0.0, 0.30, UV.y) * smoothstep(1.0, 0.28, UV.y);
	float w1 = 0.5 + 0.5 * sin(UV.x * 12.56637 + UV.y * 9.5);
	float w2 = 0.5 + 0.5 * cos(UV.x * 18.84955 - UV.y * 13.5);
	float wisp = pow(w1 * 0.6 + w2 * 0.4, 1.7);
	float a = clamp(edge * v_fade * wisp * 0.16 * u_strength, 0.0, 0.18);
	ALBEDO = u_color;
	ALPHA = a;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = _smoke_shader
	sm.set_shader_parameter("u_color", Vector3(col.r, col.g, col.b))
	sm.set_shader_parameter("u_strength", strength)
	return sm


## Wide-Bellied Sculpted Stoneware / Glazed Amphora (Replaces ALL smooth cyan "O2-cylinder" jars!)
static func sculpted_amphora(k: RefCounted, pos: Vector3, mat_key := "ab.terra", scale_k := 1.0, add_col := true) -> void:
	var prof: Array[Vector2] = [
		Vector2(0.14 * scale_k, 0.00 * scale_k),
		Vector2(0.19 * scale_k, 0.08 * scale_k),
		Vector2(0.30 * scale_k, 0.28 * scale_k),
		Vector2(0.28 * scale_k, 0.46 * scale_k),
		Vector2(0.13 * scale_k, 0.60 * scale_k),
		Vector2(0.17 * scale_k, 0.68 * scale_k),
		Vector2(0.13 * scale_k, 0.72 * scale_k),
	]
	k.call("lathe_at", mat_key, Vector2(pos.x, pos.z), prof, 14, pos.y)
	# Corked dark-wood stopper & subtle bronze shoulder band
	k.call("cyl", "ab.walnut", pos + Vector3(0.0, 0.73 * scale_k, 0.0), 0.11 * scale_k, 0.06 * scale_k, 10, false)
	k.call("cyl", "ab.brass",  pos + Vector3(0.0, 0.50 * scale_k, 0.0), 0.25 * scale_k, 0.04 * scale_k, 12, false)
	if add_col:
		k.k.call("sol_cyl", pos + Vector3(0.0, 0.36 * scale_k, 0.0), 0.30 * scale_k, 0.74 * scale_k)


## Iron-Hooped Coopered Oak Milk-Curd / Honey Cask (warm vernacular vessel, zero sci-fi tanks!)
static func wood_cask(k: RefCounted, pos: Vector3, scale_k := 1.0, add_col := true) -> void:
	var prof: Array[Vector2] = [
		Vector2(0.24 * scale_k, 0.00 * scale_k),
		Vector2(0.31 * scale_k, 0.24 * scale_k),
		Vector2(0.32 * scale_k, 0.48 * scale_k),
		Vector2(0.25 * scale_k, 0.76 * scale_k),
	]
	k.call("lathe_at", "ab.oak", Vector2(pos.x, pos.z), prof, 14, pos.y)
	k.call("cyl", "ab.iron",   pos + Vector3(0.0, 0.18 * scale_k, 0.0), 0.30 * scale_k, 0.04 * scale_k, 14, false)
	k.call("cyl", "ab.iron",   pos + Vector3(0.0, 0.58 * scale_k, 0.0), 0.30 * scale_k, 0.04 * scale_k, 14, false)
	k.call("cyl", "ab.walnut", pos + Vector3(0.0, 0.77 * scale_k, 0.0), 0.23 * scale_k, 0.04 * scale_k, 12, false)
	if add_col:
		k.k.call("sol_cyl", pos + Vector3(0.0, 0.38 * scale_k, 0.0), 0.32 * scale_k, 0.78 * scale_k)


## Sculpted Fluted Basalt & Hammered-Bronze Temple Brazier w/ Glowing Ember Mound & Tapered Flames!
## (Replaces ALL flat white "butter-pat" brazier cylinders!)
static func bronze_brazier(k: RefCounted, z: Node3D, pos: Vector3, scale_k := 1.0, lmask := 1, use_meshy := false) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var m_wax: Material = mats_ref.call("mat", "ab.wax") as Material
	var m_flm: Material = mats_ref.call("mat", "ab.glow.fire") as Material
	if use_meshy and KMeshyProps.place(z, "meshy_xanadu_incense_brazier", pos, 0.0, 1.05 * scale_k, true, false, lmask) != null:
		k.k.call("sol_cyl", pos + Vector3(0.0, 0.52 * scale_k, 0.0), 0.44 * scale_k, 1.05 * scale_k)
		tapered_flame(z, pos + Vector3(0.0, 0.96 * scale_k, 0.0), 1.35 * scale_k, m_wax, m_flm, lmask, false)
		return
	# Stepped octagonal basalt plinth + hammered bronze flared bowl!
	k.call("cyl", "ab.basalt.d", pos + Vector3(0.0, 0.10 * scale_k, 0.0), 0.44 * scale_k, 0.20 * scale_k, 10, true)
	k.call("cyl", "ab.andesite", pos + Vector3(0.0, 0.38 * scale_k, 0.0), 0.32 * scale_k, 0.38 * scale_k, 10, true)
	k.call("cyl", "ab.tuff",     pos + Vector3(0.0, 0.60 * scale_k, 0.0), 0.38 * scale_k, 0.09 * scale_k, 10, false)
	var bowl_p: Array[Vector2] = [
		Vector2(0.24 * scale_k, 0.00 * scale_k),
		Vector2(0.42 * scale_k, 0.14 * scale_k),
		Vector2(0.46 * scale_k, 0.26 * scale_k),
		Vector2(0.40 * scale_k, 0.28 * scale_k),
	]
	k.call("lathe_at", "ab.bronze.d", Vector2(pos.x, pos.z), bowl_p, 14, pos.y + 0.64 * scale_k)
	k.call("cyl", "ab.brass",  pos + Vector3(0.0, 0.916 * scale_k, 0.0), 0.47 * scale_k, 0.030 * scale_k, 14, false)
	# Dark hearth ash bed + glowing red-orange coal mound + clustered warm flickering tongues!
	k.call("cyl", "ab.ash",    pos + Vector3(0.0, 0.870 * scale_k, 0.0), 0.36 * scale_k, 0.044 * scale_k, 12, false)
	k.call("cyl", "ab.ember",  pos + Vector3(0.0, 0.922 * scale_k, 0.0), 0.28 * scale_k, 0.034 * scale_k, 10, false)
	for fi in 3:
		var fa := float(fi) * TAU / 3.0 + 0.4
		var fp := pos + Vector3(cos(fa) * 0.10 * scale_k, 0.92 * scale_k, sin(fa) * 0.10 * scale_k)
		tapered_flame(z, fp, 1.35 * scale_k, m_wax, m_flm, lmask, false)
	tapered_flame(z, pos + Vector3(0.0, 0.94 * scale_k, 0.0), 1.85 * scale_k, m_wax, m_flm, lmask, false)


## Architectural Mullioned Alpine Window (Dark Walnut Mullions, Transom, Stone Sill & Leaded Moonglass!)
static func window_mullions(k: RefCounted, center: Vector3, width: float, height: float, along_z: bool, add_glass := true) -> void:
	# Projecting dressed tuff stone sill + inner wood frame + 2 vertical mullions + horizontal transom bar!
	var sill_sz := Vector3(0.76, 0.12, width + 0.26) if along_z else Vector3(width + 0.26, 0.12, 0.76)
	k.call("bx", "ab.tuff", center + Vector3(0.0, -height * 0.5 - 0.04, 0.0), sill_sz, false)
	var trans_sz := Vector3(0.14, 0.09, width - 0.10) if along_z else Vector3(width - 0.10, 0.09, 0.14)
	k.call("bx", "ab.walnut", center + Vector3(0.0, height * 0.10, 0.0), trans_sz, false)
	for m_u: float in [-width * 0.22, width * 0.22]:
		var mp := center + (Vector3(0.0, -0.02, m_u) if along_z else Vector3(m_u, -0.02, 0.0))
		var msz := Vector3(0.12, height - 0.12, 0.08) if along_z else Vector3(0.08, height - 0.12, 0.12)
		k.call("bx", "ab.walnut", mp, msz, false)
	if add_glass:
		var gsz := Vector3(0.03, height - 0.18, width - 0.16) if along_z else Vector3(width - 0.16, height - 0.18, 0.03)
		k.call("bx", "ab.win.glass", center + Vector3(0.0, -0.04, 0.0), gsz, false)


## Solid Matte-Black Volcanic Mountain-Flank Poché Wedge (Section-Cut Only -> Grounds Shots 19 & 20 cleanly off-frame!)
static func poche_slope(parent: Node3D, mats_ref: RefCounted, p_top_in: Vector3, p_top_out: Vector3, y_bot: float, depth_vec: Vector3, lmask: int) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a0 := p_top_in
	var a1 := Vector3(p_top_out.x, maxf(y_bot + 0.25, p_top_out.y), p_top_out.z)
	var a2 := Vector3(p_top_out.x, y_bot, p_top_out.z)
	var a3 := Vector3(p_top_in.x,  y_bot, p_top_in.z)
	var b0 := a0 + depth_vec
	var b1 := a1 + depth_vec
	var b2 := a2 + depth_vec
	var b3 := a3 + depth_vec
	var quads: Array[Array] = [
		[a0, a1, a2, a3],
		[b1, b0, b3, b2],
		[a0, b0, b1, a1],
		[a1, b1, b2, a2],
		[a3, a2, b2, b3],
		[b0, a0, a3, b3],
	]
	for q: Array in quads:
		st.set_uv(Vector2(0, 0)); st.add_vertex(q[0] as Vector3)
		st.set_uv(Vector2(1, 0)); st.add_vertex(q[1] as Vector3)
		st.set_uv(Vector2(1, 1)); st.add_vertex(q[2] as Vector3)
		st.set_uv(Vector2(0, 0)); st.add_vertex(q[0] as Vector3)
		st.set_uv(Vector2(1, 1)); st.add_vertex(q[2] as Vector3)
		st.set_uv(Vector2(0, 1)); st.add_vertex(q[3] as Vector3)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mats_ref.call("mat", "ab.poche") as Material
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	mi.add_to_group("ab_cut_only")
	parent.add_child(mi)


## Section-Cut-Only Wall / Roof Poché Core (group "ab_cut_only": invisible in all perspective shots,
## solid matte black strictly in Shot 19 N-S & Shot 20 E-W orthographic cuts -> ZERO interior black bars!)
static func cut_poche(parent: Node3D, mats_ref: RefCounted, center: Vector3, size: Vector3, lmask: int) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = size
	mi.mesh = bm; mi.material_override = mats_ref.call("mat", "ab.poche") as Material
	mi.position = center; mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	mi.add_to_group("ab_cut_only")
	parent.add_child(mi)


## Pure-Numeric Azimuth / Harmonic Ratio Plaque (STRICTLY ZERO LETTERS!)
static func num_plaque(parent: Node3D, pos: Vector3, rot_deg: Vector3, digits: String, lmask: int, px_sz := 0.0085) -> void:
	var clean := ""
	for i in digits.length():
		var ch := digits.substr(i, 1)
		if ch in ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", ":", ".", "-", "°", " "]:
			clean += ch
	if clean.strip_edges() == "":
		return
	var lbl := Label3D.new()
	lbl.text = clean
	lbl.font_size = 32
	lbl.pixel_size = px_sz
	lbl.modulate = Color(0.96, 0.84, 0.46)
	lbl.outline_modulate = Color(0.10, 0.09, 0.08)
	lbl.outline_size = 6
	lbl.position = pos
	lbl.rotation_degrees = rot_deg
	lbl.layers = lmask
	lbl.double_sided = false
	parent.add_child(lbl)


## Tapered Beeswax Candle + Teardrop Warm Amber Flame
static func tapered_flame(parent: Node3D, pos: Vector3, scale_k: float, m_wax: Material, m_flm: Material, lmask: int, add_stub := true) -> void:
	if add_stub:
		var wax := MeshInstance3D.new()
		var wcm := CylinderMesh.new()
		wcm.top_radius = 0.024 * scale_k; wcm.bottom_radius = 0.028 * scale_k
		wcm.height = 0.090 * scale_k; wcm.radial_segments = 8
		wax.mesh = wcm; wax.material_override = m_wax
		wax.position = pos + Vector3(0.0, 0.045 * scale_k, 0.0); wax.layers = lmask
		wax.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(wax)
	var fy := (0.112 if add_stub else 0.036) * scale_k
	var flm := MeshInstance3D.new()
	var fcm := CylinderMesh.new()
	fcm.top_radius = 0.002 * scale_k; fcm.bottom_radius = 0.020 * scale_k
	fcm.height = 0.074 * scale_k; fcm.radial_segments = 8
	flm.mesh = fcm; flm.material_override = m_flm
	flm.position = pos + Vector3(0.0, fy, 0.0); flm.layers = lmask
	flm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(flm)


## 3-Tier Carved Himalayan Cedar Bracket Corbel Beam visibly bearing on BOTH walls!
static func corbelled_beam(k: RefCounted, center: Vector3, span: float, along_x: bool, beam_m := "ab.cedar", corbel_m := "ab.walnut") -> void:
	var half := span * 0.5
	if along_x:
		k.call("bx", beam_m,   center, Vector3(span, 0.28, 0.28), false)
		k.call("bx", corbel_m, center + Vector3(0.0, 0.16, 0.0), Vector3(span - 0.06, 0.07, 0.34), false)
		for sx: float in [-1.0, 1.0]:
			var wx := sx * (half - 0.08)
			k.call("bx", corbel_m, center + Vector3(wx - sx * 0.36, -0.22, 0.0), Vector3(0.96, 0.18, 0.32), false)
			k.call("bx", corbel_m, center + Vector3(wx - sx * 0.22, -0.40, 0.0), Vector3(0.62, 0.20, 0.28), false)
			k.call("bx", beam_m,   center + Vector3(wx - sx * 0.10, -0.62, 0.0), Vector3(0.32, 0.30, 0.26), false)
	else:
		k.call("bx", beam_m,   center, Vector3(0.28, 0.28, span), false)
		k.call("bx", corbel_m, center + Vector3(0.0, 0.16, 0.0), Vector3(0.34, 0.07, span - 0.06), false)
		for sz: float in [-1.0, 1.0]:
			var wz := sz * (half - 0.08)
			k.call("bx", corbel_m, center + Vector3(0.0, -0.22, wz - sz * 0.36), Vector3(0.32, 0.18, 0.96), false)
			k.call("bx", corbel_m, center + Vector3(0.0, -0.40, wz - sz * 0.22), Vector3(0.28, 0.20, 0.62), false)
			k.call("bx", beam_m,   center + Vector3(0.0, -0.62, wz - sz * 0.10), Vector3(0.26, 0.30, 0.32), false)


## Hanging Hammered-Brass & Azure-Dream Temple Lantern bolted by a heavy metal chain/rod to the ceiling!
## Built with cast_shadow = OFF so shadow-casting room lamps never project upward lantern-cap streaks onto ceilings!
static func hanging_lamp(z: Node3D, pos: Vector3, ceil_y: float, glow_k := "ab.glow.candle", accent_k := "ab.azure") -> void:
	var mats_ref: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))
	var m_bzd := mats_ref.call("mat", "ab.bronze.d") as Material
	var m_br  := mats_ref.call("mat", "ab.brass") as Material
	var m_acc := mats_ref.call("mat", accent_k) as Material
	var m_glw := mats_ref.call("mat", glow_k) as Material
	var m_glt := mats_ref.call("mat", "ab.gilt") as Material
	var rod_h := maxf(0.18, ceil_y - (pos.y + 0.34))
	var add_c := func(m: Material, p: Vector3, r: float, h: float, segs: int) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = r; cm.bottom_radius = r; cm.height = h; cm.radial_segments = segs
		mi.mesh = cm; mi.material_override = m; mi.position = p; mi.layers = lmask
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(mi)
	add_c.call(m_bzd, Vector3(pos.x, ceil_y - 0.04, pos.z), 0.14, 0.06, 10)
	add_c.call(m_bzd, Vector3(pos.x, pos.y + 0.34 + rod_h * 0.5, pos.z), 0.034, rod_h, 8)
	add_c.call(m_br,  pos + Vector3(0.0,  0.30, 0.0), 0.28, 0.08, 12)
	add_c.call(m_acc, pos + Vector3(0.0,  0.22, 0.0), 0.24, 0.08, 12)
	add_c.call(m_glw, pos + Vector3(0.0,  0.04, 0.0), 0.17, 0.30, 12)
	for si in 4:
		var a := float(si) * PI * 0.5
		var bi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(0.035, 0.34, 0.035)
		bi.mesh = bm; bi.material_override = m_bzd
		bi.position = pos + Vector3(cos(a) * 0.19, 0.04, sin(a) * 0.19); bi.layers = lmask
		bi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(bi)
	add_c.call(m_br,  pos + Vector3(0.0, -0.14, 0.0), 0.22, 0.07, 12)
	add_c.call(m_glt, pos + Vector3(0.0, -0.24, 0.0), 0.05, 0.14, 8)


## Wall-Mounted Hammered-Brass Sconce with Tapered Beeswax Flame (for Refuge, Tunnel & Cloister!)
static func wall_sconce(k: RefCounted, z: Node3D, pos: Vector3, outward_n: Vector3, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var m_wax: Material = mats_ref.call("mat", "ab.wax") as Material
	var m_flm: Material = mats_ref.call("mat", "ab.glow.candle") as Material
	var back := pos + outward_n * 0.04
	var cup := pos + outward_n * 0.24
	k.call("bx", "ab.bronze.d", back, Vector3(0.18 if absf(outward_n.z) > 0.5 else 0.06, 0.34, 0.06 if absf(outward_n.z) > 0.5 else 0.18), false)
	var arm_sz := Vector3(0.05, 0.05, 0.26) if absf(outward_n.z) > 0.5 else Vector3(0.26, 0.05, 0.05)
	k.call("bx", "ab.brass", pos + outward_n * 0.14 - Vector3(0.0, 0.04, 0.0), arm_sz, false)
	k.call("cyl", "ab.brass", cup - Vector3(0.0, 0.02, 0.0), 0.09, 0.08, 10, false)
	tapered_flame(z, cup + Vector3(0.0, 0.02, 0.0), 1.05, m_wax, m_flm, lmask, true)


## Sculpted Broken Eight-Spoked Wheel Relief Medallion (7 brass spokes + 1 deliberate open gap at top!)
## OBJECT MET THREE TIMES #1 (Meridian Gate Crown) & motif on Sundial!
static func broken_wheel_relief(z: Node3D, pos: Vector3, radius: float, face_z: bool, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var m_brass: Material = mats_ref.call("mat", "ab.gilt") as Material
	var m_bas: Material = mats_ref.call("mat", "ab.basalt.d") as Material
	var m_az: Material = mats_ref.call("mat", "ab.azure") as Material
	var root := Node3D.new()
	root.position = pos
	if not face_z:
		root.rotation.y = PI * 0.5
	z.add_child(root)
	# Backing basalt medallion disc
	var bg := MeshInstance3D.new()
	var bgm := CylinderMesh.new(); bgm.top_radius = radius * 1.12; bgm.bottom_radius = radius * 1.16; bgm.height = 0.10; bgm.radial_segments = 24
	bg.mesh = bgm; bg.material_override = m_bas; bg.rotation.x = PI * 0.5; bg.layers = lmask
	root.add_child(bg)
	# Outer broken ring: 7 segments around 8-fold circle, leaving TOP (slot 0, angle 0) deliberately BROKEN OPEN!
	for seg in range(1, 8):
		var a0 := (float(seg) - 0.42) * TAU / 8.0
		var a1 := (float(seg) + 0.42) * TAU / 8.0
		var am := (a0 + a1) * 0.5
		var arc := MeshInstance3D.new()
		var abm := BoxMesh.new(); abm.size = Vector3(radius * 0.62, radius * 0.13, 0.08)
		arc.mesh = abm; arc.material_override = m_brass
		arc.position = Vector3(sin(am) * radius * 0.92, cos(am) * radius * 0.92, 0.06)
		arc.rotation.z = -am; arc.layers = lmask
		root.add_child(arc)
		# Spoke radiating from hub to rim (slots 1..7 present; slot 0 at top BARE / MISSING!)
		var sp := MeshInstance3D.new()
		var spm := BoxMesh.new(); spm.size = Vector3(radius * 0.09, radius * 0.78, 0.07)
		sp.mesh = spm; sp.material_override = m_brass
		sp.position = Vector3(sin(am) * radius * 0.48, cos(am) * radius * 0.48, 0.05)
		sp.rotation.z = -am; sp.layers = lmask
		root.add_child(sp)
	# Central Azure-Dream enamel hub + brass rim
	var hub := MeshInstance3D.new()
	var hbm := CylinderMesh.new(); hbm.top_radius = radius * 0.24; hbm.bottom_radius = radius * 0.26; hbm.height = 0.12; hbm.radial_segments = 16
	hub.mesh = hbm; hub.material_override = m_az; hub.rotation.x = PI * 0.5; hub.position.z = 0.04; hub.layers = lmask
	root.add_child(hub)


## Legged Himalayan Cedar Bench with Real Under-Seat Knee Space (ZERO box-legs blocking seated NPCs!)
static func legged_bench(k: RefCounted, pos: Vector3, length: float, along_z: bool, wood_m := "ab.cedar") -> void:
	var h := 0.45
	var w := 0.44
	var sz_top := Vector3(w, 0.07, length) if along_z else Vector3(length, 0.07, w)
	k.call("bx", wood_m, pos + Vector3(0.0, h - 0.035, 0.0), sz_top, true)
	var span := length * 0.40
	for s: float in [-1.0, 1.0]:
		var lp := pos + (Vector3(0.0, (h - 0.07) * 0.5, s * span) if along_z else Vector3(s * span, (h - 0.07) * 0.5, 0.0))
		var lsz := Vector3(w - 0.06, h - 0.07, 0.10) if along_z else Vector3(0.10, h - 0.07, w - 0.06)
		k.call("bx", "ab.walnut", lp, lsz, false)
	# Lower stretcher rail
	var st_sz := Vector3(0.08, 0.06, length * 0.80) if along_z else Vector3(length * 0.80, 0.06, 0.08)
	k.call("bx", "ab.walnut", pos + Vector3(0.0, 0.14, 0.0), st_sz, false)


## Legged Table with Real Under-Table Knee Space (Refuge, Cloister, Ephemeris Desk)
static func legged_table(k: RefCounted, pos: Vector3, w: float, d: float, h := 0.78, top_m := "ab.cedar", leg_m := "ab.walnut") -> void:
	k.call("bx", top_m, pos + Vector3(0.0, h - 0.04, 0.0), Vector3(w, 0.08, d), true)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.call("bx", leg_m, pos + Vector3(sx * (w * 0.5 - 0.12), (h - 0.08) * 0.5, sz * (d * 0.5 - 0.12)), Vector3(0.10, h - 0.08, 0.10), false)
	k.call("bx", leg_m, pos + Vector3(0.0, h - 0.14, 0.0), Vector3(w - 0.24, 0.08, d - 0.24), false)


## Climbers' Walking-Stave Rack & Barometer Stone (Zone I Gadget #1 — 1.174 atm / +7.4 C!)
static func stave_rack_and_barometer(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	# Heavy cedar A-frame rack anchored on dressed basalt plinth
	k.call("bx", "ab.basalt.d", pos + Vector3(0.0, 0.10, 0.0), Vector3(2.8, 0.20, 0.96), true)
	for sx: float in [-1.20, 1.20]:
		k.call("bx", "ab.walnut", pos + Vector3(sx, 0.84, 0.0), Vector3(0.14, 1.32, 0.68), true)
	k.call("bx", "ab.cedar", pos + Vector3(0.0, 1.36, 0.0), Vector3(2.58, 0.10, 0.22), false)
	k.call("bx", "ab.cedar", pos + Vector3(0.0, 0.56, 0.0), Vector3(2.58, 0.08, 0.36), false)
	# 11 leaning weathered cedar walking staves & hanging wool pilgrim gourds
	var m_ced: Material = mats_ref.call("mat", "ab.cedar.l") as Material
	var m_wal: Material = mats_ref.call("mat", "ab.walnut") as Material
	var m_br: Material = mats_ref.call("mat", "ab.brass") as Material
	for si in 11:
		var sx := -1.00 + float(si) * 0.20
		var st := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = 0.022; cm.bottom_radius = 0.026; cm.height = 1.62 + float(si % 3) * 0.12; cm.radial_segments = 8
		st.mesh = cm; st.material_override = m_ced if si % 2 == 0 else m_wal
		st.position = pos + Vector3(sx, 0.98, -0.06 + float(si % 2) * 0.12)
		st.rotation = Vector3(0.12 if si % 2 == 0 else -0.10, 0.0, (float(si % 3) - 1.0) * 0.04)
		st.layers = lmask
		z.add_child(st)
		if si % 3 == 0:
			var fer := MeshInstance3D.new()
			var fm := CylinderMesh.new(); fm.top_radius = 0.028; fm.bottom_radius = 0.028; fm.height = 0.08; fm.radial_segments = 8
			fer.mesh = fm; fer.material_override = m_br
			fer.position = st.position + Vector3(0.0, 0.72, 0.08 if si % 2 == 0 else -0.08)
			fer.layers = lmask
			z.add_child(fer)
	# Adjacent carved basalt Barometer Stone with wide framed brass gauge plate centering "1.174"!
	var bp := pos + Vector3(2.25, 0.0, 0.0)
	k.call("bx",  "ab.basalt.d", bp + Vector3(0.0, 0.14, 0.0), Vector3(1.12, 0.28, 0.80), true)
	k.call("bx",  "ab.andesite", bp + Vector3(0.0, 0.90, 0.0), Vector3(0.84, 1.28, 0.48), true)
	k.call("bx",  "ab.tuff",     bp + Vector3(0.0, 1.58, 0.0), Vector3(0.94, 0.14, 0.56), false)
	k.call("bx",  "ab.bronze.d", bp + Vector3(0.0, 1.00, 0.25), Vector3(0.62, 0.92, 0.05), false)
	k.call("bx",  "ab.brass",    bp + Vector3(0.0, 1.00, 0.28), Vector3(0.54, 0.84, 0.04), false)
	k.call("cyl", "ab.glow.cyan",bp + Vector3(0.0, 0.92, 0.31), 0.028, 0.56, 8, false)
	# Sculpted brass atmospheric graduation scale & high-pressure 1.174 atm gilded index notch (ZERO modern UI font!)
	for bi_t in 7:
		var ty := 0.68 + float(bi_t) * 0.085
		var is_mark := (bi_t == 5)
		k.call("bx", "ab.gilt" if is_mark else "ab.bronze.d", bp + Vector3(-0.12, ty, 0.305), Vector3(0.14 if is_mark else 0.08, 0.018, 0.018), false)
		k.call("bx", "ab.gilt" if is_mark else "ab.bronze.d", bp + Vector3( 0.12, ty, 0.305), Vector3(0.14 if is_mark else 0.08, 0.018, 0.018), false)
	k.call("cyl", "ab.gilt", bp + Vector3(0.0, 1.32, 0.305), 0.068, 0.024, 12, false)


## SE Pack-Mule & Supply Hoist Davit + Animated Winch Hamper (Zone I Gadget #2!)
## Mounted flush on the South cliffside loading bay (z = 38.6) with a 3.40 m cantilevered boom
## projecting unmistakably SOUTH (+Z) past the z = 40.0 cliff edge over the sheer volcanic drop!
static func supply_hoist_davit(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	# Anchored stepped basalt counterweight plinth + stout A-frame timber stanchions oriented along +Z (South)!
	k.call("bx", "ab.basalt.d", pos + Vector3(0.0, 0.22, -0.45), Vector3(2.30, 0.44, 2.50), true)
	k.call("bx", "ab.tuff",     pos + Vector3(0.0, 0.47, -0.45), Vector3(2.38, 0.08, 2.58), false)
	# Heavy dressed basalt counterweight masonry anchor straddling the North (-Z) rear of the mast!
	k.call("bx", "ab.andesite", pos + Vector3(0.0, 0.90, -1.12), Vector3(1.68, 0.80, 0.86), true)
	k.call("bx", "ab.iron",     pos + Vector3(0.0, 0.92, -0.64), Vector3(1.42, 0.14, 0.16), false)
	# Main vertical heavy walnut mast at z = pos.z (38.6) + twin side A-frame winch cheeks!
	k.call("bx", "ab.walnut",   pos + Vector3( 0.00, 2.12,  0.00), Vector3(0.38, 3.36, 0.38), true)
	k.call("bx", "ab.cedar",    pos + Vector3(-0.74, 1.24, -0.35), Vector3(0.24, 1.62, 0.26), true)
	k.call("bx", "ab.cedar",    pos + Vector3( 0.74, 1.24, -0.35), Vector3(0.24, 1.62, 0.26), true)
	k.call("bx", "ab.walnut",   pos + Vector3( 0.00, 2.00, -0.35), Vector3(1.74, 0.22, 0.28), false)
	# Forged iron masthead collar straps & rear tie-rod down to counterweight block
	k.call("bx", "ab.iron",     pos + Vector3( 0.00, 3.58,  0.00), Vector3(0.46, 0.36, 0.46), false)
	# Extended 3.45 m cantilevered jib boom projecting cleanly SOUTH (+Z) past cliff edge (z = 38.6 -> 42.1)!
	k.call("bx", "ab.walnut",   pos + Vector3( 0.00, 3.62,  1.45), Vector3(0.30, 0.30, 3.76), false)
	# Diagonal mortised timber knee-brace from mast (0, 2.06, +0.16) up into boom (0, 3.50, +1.76) in X = 0 plane!
	var brace := MeshInstance3D.new()
	var bbm := BoxMesh.new(); bbm.size = Vector3(0.22, 0.22, 2.18)
	brace.mesh = bbm; brace.material_override = mats_ref.call("mat", "ab.cedar") as Material
	brace.position = pos + Vector3(0.0, 2.78, 0.94); brace.rotation = Vector3(-0.74, 0.0, 0.0); brace.layers = lmask
	z.add_child(brace)
	# Rear diagonal iron tension stay anchored cleanly from counterweight block (0, 1.22, -1.10) straight INTO masthead collar (0, 3.56, -0.10)!
	var st_a := pos + Vector3(0.0, 1.22, -1.10)
	var st_b := pos + Vector3(0.0, 3.56, -0.10)
	var st_dv := st_b - st_a
	var stay := MeshInstance3D.new()
	var sbm_st := BoxMesh.new(); sbm_st.size = Vector3(0.14, st_dv.length(), 0.14)
	stay.mesh = sbm_st; stay.material_override = mats_ref.call("mat", "ab.iron") as Material
	var st_up := st_dv.normalized()
	var st_side := Vector3.RIGHT
	var st_fwd := st_side.cross(st_up).normalized()
	stay.transform = Transform3D(Basis(st_side, st_up, st_fwd), (st_a + st_b) * 0.5)
	stay.layers = lmask
	z.add_child(stay)
	# Forged iron sheave bracket + brass pulley wheel at overhanging boom tip (pos.x, 3.42, pos.z + 3.10 -> z = 41.7 over drop!)
	var tip := pos + Vector3(0.0, 3.42, 3.10)
	k.call("bx", "ab.iron", tip, Vector3(0.34, 0.38, 0.22), false)
	var sh := MeshInstance3D.new()
	var scm := CylinderMesh.new(); scm.top_radius = 0.22; scm.bottom_radius = 0.22; scm.height = 0.08; scm.radial_segments = 16
	sh.mesh = scm; sh.material_override = mats_ref.call("mat", "ab.brass") as Material
	sh.position = tip + Vector3(0.0, -0.06, 0.0); sh.rotation.z = PI * 0.5; sh.layers = lmask
	z.add_child(sh)
	# Inclined haul-rope running cleanly from winch drum up along boom to tip sheave!
	var h_rope := MeshInstance3D.new()
	var hcm := CylinderMesh.new(); hcm.top_radius = 0.026; hcm.bottom_radius = 0.026; hcm.height = 4.25; hcm.radial_segments = 8
	h_rope.mesh = hcm; h_rope.material_override = mats_ref.call("mat", "ab.reed") as Material
	h_rope.position = pos + Vector3(0.0, 2.42, 1.38); h_rope.rotation.x = 0.98; h_rope.layers = lmask
	z.add_child(h_rope)
	# Capstan winch drum + iron ratchet gear & brake pawl mounted cleanly between A-frame cheeks (x = -0.74..+0.74)!
	var drum := Node3D.new(); drum.position = pos + Vector3(0.0, 1.24, -0.35); z.add_child(drum)
	var dm := MeshInstance3D.new()
	var dcm := CylinderMesh.new(); dcm.top_radius = 0.22; dcm.bottom_radius = 0.22; dcm.height = 1.30; dcm.radial_segments = 14
	dm.mesh = dcm; dm.material_override = mats_ref.call("mat", "ab.oak") as Material
	dm.rotation.z = PI * 0.5; dm.layers = lmask
	drum.add_child(dm)
	var ratch := MeshInstance3D.new()
	var rtm := CylinderMesh.new(); rtm.top_radius = 0.30; rtm.bottom_radius = 0.30; rtm.height = 0.08; rtm.radial_segments = 12
	ratch.mesh = rtm; ratch.material_override = mats_ref.call("mat", "ab.iron") as Material
	ratch.position = Vector3(-0.56, 0.0, 0.0); ratch.rotation.z = PI * 0.5; ratch.layers = lmask
	drum.add_child(ratch)
	for bi in 4:
		var bar := MeshInstance3D.new()
		var bcm := CylinderMesh.new(); bcm.top_radius = 0.026; bcm.bottom_radius = 0.026; bcm.height = 0.72; bcm.radial_segments = 8
		bar.mesh = bcm; bar.material_override = mats_ref.call("mat", "ab.iron") as Material
		bar.position = Vector3(0.82, 0.0, 0.0); bar.rotation.x = float(bi) * PI * 0.5; bar.layers = lmask
		drum.add_child(bar)
	# Suspended Lashed Timber & Wicker Mule-Hamper hanging unmistakably OUT PAST THE CLIFF EDGE (z = 41.7 m)!
	var basket := Node3D.new(); basket.position = Vector3(tip.x, pos.y + 0.90, tip.z); z.add_child(basket)
	var rope := MeshInstance3D.new()
	var rcm := CylinderMesh.new(); rcm.top_radius = 0.028; rcm.bottom_radius = 0.028; rcm.height = 2.52; rcm.radial_segments = 8
	rope.mesh = rcm; rope.material_override = mats_ref.call("mat", "ab.reed") as Material
	rope.position = Vector3(0.0, 1.28, 0.0); rope.layers = lmask
	basket.add_child(rope)
	var b_box := MeshInstance3D.new()
	var b_bm := BoxMesh.new(); b_bm.size = Vector3(1.12, 0.72, 0.92)
	b_box.mesh = b_bm; b_box.material_override = mats_ref.call("mat", "ab.reed") as Material; b_box.layers = lmask
	basket.add_child(b_box)
	for sy: float in [-0.30, 0.30]:
		var sl := MeshInstance3D.new()
		var sbm := BoxMesh.new(); sbm.size = Vector3(1.18, 0.08, 0.98)
		sl.mesh = sbm; sl.material_override = mats_ref.call("mat", "ab.walnut") as Material
		sl.position = Vector3(0.0, sy, 0.0); sl.layers = lmask
		basket.add_child(sl)
	var bale := MeshInstance3D.new()
	var blm := BoxMesh.new(); blm.size = Vector3(0.90, 0.24, 0.72)
	bale.mesh = blm; bale.material_override = mats_ref.call("mat", "ab.wool.o") as Material
	bale.position = Vector3(0.0, 0.40, 0.0); bale.layers = lmask
	basket.add_child(bale)
	# Stacked deck cargo crates, oak milk casks & sculpted terracotta amphorae waiting beside the hoist!
	k.call("bx", "ab.oak", pos + Vector3(-2.35, 0.36, -1.95), Vector3(1.08, 0.72, 0.86), true)
	wood_cask(k, pos + Vector3(-1.85, 0.0, -3.15), 0.96, true)
	sculpted_amphora(k, pos + Vector3(-2.55, 0.0, -2.95), "ab.terra", 0.92, true)
	return {"drum": drum, "basket": basket, "base_y": pos.y + 0.90}


## Eight Pan-Prismarchy Color-Banded Spoke-Chorten (Tibetan-Xanadu stepped basalt stupa w/ enamel prism band!)
static func spoke_chorten(k: RefCounted, z: Node3D, spec: Dictionary, lmask: int) -> Node3D:
	var pos: Vector3 = spec["pos"]
	var spoke_mat := str(spec["mat"])
	var mats_ref: RefCounted = z.get("mats")
	# 3-tier battered volcanic basalt & ochre-tuff stepped plinth (solid collider!)
	k.call("bx", "ab.basalt.d", pos + Vector3(0.0, 0.18, 0.0), Vector3(2.36, 0.36, 2.36), true)
	k.call("bx", "ab.andesite", pos + Vector3(0.0, 0.56, 0.0), Vector3(1.88, 0.42, 1.88), true)
	k.call("bx", "ab.tuff",     pos + Vector3(0.0, 0.88, 0.0), Vector3(1.56, 0.24, 1.56), true)
	# Vivid Prismarchy Enamel Spoke Medallion Band wrapping all 4 faces!
	k.call("bx", spoke_mat,     pos + Vector3(0.0, 1.18, 0.0), Vector3(1.42, 0.38, 1.42), false)
	k.call("bx", "ab.brass",    pos + Vector3(0.0, 1.40, 0.0), Vector3(1.48, 0.07, 1.48), false)
	# Sculpted lathed plaster-and-stone stupa bell-dome + gilded spire rings!
	var bumpa_p: Array[Vector2] = [
		Vector2(0.64, 0.00), Vector2(0.72, 0.24), Vector2(0.76, 0.56),
		Vector2(0.66, 0.88), Vector2(0.42, 1.10), Vector2(0.26, 1.20),
	]
	k.call("lathe_at", "ab.plaster", Vector2(pos.x, pos.z), bumpa_p, 16, pos.y + 1.42)
	# Enamel lotus collar around dome waist
	k.call("cyl", spoke_mat, pos + Vector3(0.0, 1.92, 0.0), 0.77, 0.16, 16, false)
	# Harmika crown + 7-ring tapered gilt spire + gilded brass prayer-cable finial ring at y = 3.74 m!
	k.call("bx", "ab.tuff", pos + Vector3(0.0, 2.74, 0.0), Vector3(0.56, 0.26, 0.56), false)
	var spire_p: Array[Vector2] = [
		Vector2(0.24, 0.00), Vector2(0.22, 0.18), Vector2(0.18, 0.36),
		Vector2(0.14, 0.54), Vector2(0.10, 0.72), Vector2(0.04, 0.96),
	]
	k.call("lathe_at", "ab.gilt", Vector2(pos.x, pos.z), spire_p, 12, pos.y + 2.86)
	k.call("cyl", "ab.brass", pos + Vector3(0.0, 3.76, 0.0), 0.10, 0.09, 10, false)
	k.k.call("sol_cyl", pos + Vector3(0.0, 1.80, 0.0), 0.86, 3.60)
	# Butter-lamp offering ledge facing court center + spinning copper side prayer-wheel!
	var to_c := Vector3(-pos.x, 0.0, 3.0 - pos.z).normalized()
	var lamp_p := pos + to_c * 0.96 + Vector3(0.0, 0.82, 0.0)
	k.call("cyl", "ab.brass", lamp_p, 0.12, 0.10, 10, false)
	tapered_flame(z, lamp_p + Vector3(0.0, 0.05, 0.0), 0.95, mats_ref.call("mat", "ab.wax") as Material, mats_ref.call("mat", "ab.glow.candle") as Material, lmask, false)
	# Individual spinning copper prayer wheel mounted on the chorten flank
	var w_piv := Node3D.new()
	w_piv.position = pos + Vector3(-to_c.z, 0.0, to_c.x) * 0.98 + Vector3(0.0, 1.16, 0.0)
	z.add_child(w_piv)
	var wm := MeshInstance3D.new()
	var wcm := CylinderMesh.new(); wcm.top_radius = 0.14; wcm.bottom_radius = 0.14; wcm.height = 0.40; wcm.radial_segments = 14
	wm.mesh = wcm; wm.material_override = mats_ref.call("mat", "ab.copper") as Material; wm.layers = lmask
	w_piv.add_child(wm)
	var cap := MeshInstance3D.new()
	var ccm := CylinderMesh.new(); ccm.top_radius = 0.16; ccm.bottom_radius = 0.16; ccm.height = 0.05; ccm.radial_segments = 14
	cap.mesh = ccm; cap.material_override = mats_ref.call("mat", "ab.gilt") as Material; cap.position.y = 0.22; cap.layers = lmask
	w_piv.add_child(cap)
	return w_piv


## Spinning Hammered-Brass Prayer-Wheel Bank (8 drums per bank -> 16 in Rock-Cut Tunnel!)
static func prayer_wheel_bank(k: RefCounted, z: Node3D, center: Vector3, along_x: bool, count: int, lmask: int) -> Array[Node3D]:
	var mats_ref: RefCounted = z.get("mats")
	var m_br := mats_ref.call("mat", "ab.brass") as Material
	var m_cp := mats_ref.call("mat", "ab.copper") as Material
	var m_gl := mats_ref.call("mat", "ab.gilt") as Material
	var m_ir := mats_ref.call("mat", "ab.iron") as Material
	var out: Array[Node3D] = []
	var spacing := 0.62
	var total_l := float(count) * spacing + 0.44
	var sz_base := Vector3(total_l, 0.72, 0.52) if along_x else Vector3(0.52, 0.72, total_l)
	var sz_rail := Vector3(total_l, 0.12, 0.44) if along_x else Vector3(0.44, 0.12, total_l)
	k.call("bx", "ab.basalt.d", center + Vector3(0.0, 0.36, 0.0), sz_base, true)
	k.call("bx", "ab.cedar",    center + Vector3(0.0, 0.76, 0.0), sz_rail, false)
	k.call("bx", "ab.cedar",    center + Vector3(0.0, 1.66, 0.0), sz_rail, false)
	for end_s: float in [-1.0, 1.0]:
		var ep := center + (Vector3(end_s * (total_l * 0.5 - 0.12), 1.21, 0.0) if along_x else Vector3(0.0, 1.21, end_s * (total_l * 0.5 - 0.12)))
		k.call("bx", "ab.walnut", ep, Vector3(0.18, 0.92, 0.38) if along_x else Vector3(0.38, 0.92, 0.18), true)
	for i in count:
		var u := (float(i) - float(count - 1) * 0.5) * spacing
		var wp := center + (Vector3(u, 1.21, 0.0) if along_x else Vector3(0.0, 1.21, u))
		var piv := Node3D.new(); piv.position = wp; z.add_child(piv)
		var ax := MeshInstance3D.new()
		var acm := CylinderMesh.new(); acm.top_radius = 0.024; acm.bottom_radius = 0.024; acm.height = 0.88; acm.radial_segments = 8
		ax.mesh = acm; ax.material_override = m_ir; ax.layers = lmask
		piv.add_child(ax)
		var dr := MeshInstance3D.new()
		var dcm := CylinderMesh.new(); dcm.top_radius = 0.17; dcm.bottom_radius = 0.17; dcm.height = 0.62; dcm.radial_segments = 14
		dr.mesh = dcm; dr.material_override = m_br if i % 2 == 0 else m_cp; dr.layers = lmask
		piv.add_child(dr)
		for ry: float in [-0.26, 0.0, 0.26]:
			var rg := MeshInstance3D.new()
			var rcm := CylinderMesh.new(); rcm.top_radius = 0.185; rcm.bottom_radius = 0.185; rcm.height = 0.045; rcm.radial_segments = 14
			rg.mesh = rcm; rg.material_override = m_gl; rg.position.y = ry; rg.layers = lmask
			piv.add_child(rg)
		out.append(piv)
	return out


## Rock-Cut Great Gīt Prayer Wheel Centerpiece (Zone IV Gadget #8!)
static func great_prayer_wheel(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	k.call("cyl", "ab.basalt.d", pos + Vector3(0.0, 0.16, 0.0), 1.38, 0.32, 16, true)
	k.call("cyl", "ab.tuff",     pos + Vector3(0.0, 0.38, 0.0), 1.18, 0.14, 16, true)
	k.k.call("sol_cyl", pos + Vector3(0.0, 1.30, 0.0), 0.96, 2.40)
	var piv := Node3D.new(); piv.position = pos + Vector3(0.0, 1.44, 0.0); z.add_child(piv)
	if KMeshyProps.place(z, "meshy_xanadu_prayer_wheel", pos + Vector3(0.0, 0.45, 0.0), 0.0, 2.35, true, false, lmask) != null:
		var fin := MeshInstance3D.new()
		var fcm := CylinderMesh.new(); fcm.top_radius = 0.06; fcm.bottom_radius = 0.14; fcm.height = 0.28; fcm.radial_segments = 12
		fin.mesh = fcm; fin.material_override = mats_ref.call("mat", "ab.gilt") as Material
		fin.position = Vector3(0.0, 1.42, 0.0); fin.layers = lmask
		piv.add_child(fin)
		return piv
	# Heavy carved cedar yoke frame bolted to ceiling vault
	for sx: float in [-1.18, 1.18]:
		k.call("bx", "ab.walnut", pos + Vector3(sx, 1.50, 0.0), Vector3(0.24, 2.50, 0.28), true)
	k.call("bx", "ab.cedar", pos + Vector3(0.0, 2.74, 0.0), Vector3(2.64, 0.24, 0.34), false)
	var ax := MeshInstance3D.new()
	var acm := CylinderMesh.new(); acm.top_radius = 0.07; acm.bottom_radius = 0.07; acm.height = 2.40; acm.radial_segments = 12
	ax.mesh = acm; ax.material_override = mats_ref.call("mat", "ab.iron") as Material; ax.layers = lmask
	piv.add_child(ax)
	var drum := MeshInstance3D.new()
	var dcm := CylinderMesh.new(); dcm.top_radius = 0.78; dcm.bottom_radius = 0.78; dcm.height = 1.66; dcm.radial_segments = 22
	drum.mesh = dcm; drum.material_override = mats_ref.call("mat", "ab.copper") as Material; drum.layers = lmask
	piv.add_child(drum)
	for ry: float in [-0.76, -0.34, 0.34, 0.76]:
		var band := MeshInstance3D.new()
		var bcm := CylinderMesh.new(); bcm.top_radius = 0.82; bcm.bottom_radius = 0.82; bcm.height = 0.10; bcm.radial_segments = 22
		band.mesh = bcm; band.material_override = mats_ref.call("mat", "ab.gilt") as Material; band.position.y = ry; band.layers = lmask
		piv.add_child(band)
	var mid_b := MeshInstance3D.new()
	var mbm := CylinderMesh.new(); mbm.top_radius = 0.81; mbm.bottom_radius = 0.81; mbm.height = 0.26; mbm.radial_segments = 22
	mid_b.mesh = mbm; mid_b.material_override = mats_ref.call("mat", "ab.azure") as Material; mid_b.layers = lmask
	piv.add_child(mid_b)
	return piv


## GRAND 7-BRIDGE SUMMIT DULCIMER WITH BARE 8TH STRING-PEG (Zone V Hero — Object Met Three Times #2!)
static func grand_summit_dulcimer(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	# Sculpted low octagonal cedar & cobalt acoustic dais + turned walnut trestle legs
	k.call("bx", "ab.basalt.d", pos + Vector3(0.0, 0.10, 0.0), Vector3(3.40, 0.20, 2.30), true)
	k.call("bx", "ab.azure",    pos + Vector3(0.0, 0.23, 0.0), Vector3(3.16, 0.06, 2.08), false)
	var m_str := StandardMaterial3D.new()
	m_str.albedo_color = Color(0.95, 0.80, 0.36); m_str.metallic = 0.88; m_str.roughness = 0.24
	m_str.emission_enabled = true; m_str.emission = Color(0.24, 0.94, 0.98); m_str.emission_energy_multiplier = 0.15
	var string_meshes: Array[MeshInstance3D] = []
	if KMeshyProps.place(z, "meshy_xanadu_grand_dulcimer", pos + Vector3(0.0, 0.26, 0.0), 0.0, 1.06, true, true, lmask) != null:
		# Subtle resonant string shimmer accent bar above soundboard for live Station-chime glow!
		var st_m := MeshInstance3D.new()
		var sbm_m := BoxMesh.new(); sbm_m.size = Vector3(1.12, 0.012, 0.016)
		st_m.mesh = sbm_m; st_m.material_override = m_str
		st_m.position = pos + Vector3(0.0, 1.24, 0.0); st_m.layers = lmask
		z.add_child(st_m)
		string_meshes.append(st_m)
		return {"string_mat": m_str, "strings": string_meshes}
	for sx: float in [-1.05, 1.05]:
		for sz: float in [-0.54, 0.54]:
			k.call("cyl", "ab.walnut", pos + Vector3(sx, 0.58, sz), 0.09, 0.72, 10, false)
	k.call("bx", "ab.walnut", pos + Vector3(0.0, 0.44, 0.0), Vector3(2.16, 0.10, 1.12), true)
	# Trapezoidal resonant Himalayan cedar soundbox (wider south base, narrower north bridge edge!)
	k.call("bx", "ab.cedar",   pos + Vector3(0.0, 1.02, 0.08), Vector3(2.56, 0.22, 1.32), true)
	k.call("bx", "ab.cedar.l", pos + Vector3(0.0, 1.15, 0.08), Vector3(2.42, 0.05, 1.18), false)
	k.call("bx", "ab.gilt",    pos + Vector3(0.0, 1.17, 0.68), Vector3(2.52, 0.07, 0.08), false)
	k.call("bx", "ab.gilt",    pos + Vector3(0.0, 1.17, -0.52), Vector3(2.52, 0.07, 0.08), false)
	# Twin carved inlaid sound-roses on the cedar soundboard
	for rx: float in [-0.62, 0.62]:
		k.call("cyl", "ab.basalt.d", pos + Vector3(rx, 1.182, 0.08), 0.18, 0.02, 16, false)
		k.call("cyl", "ab.gilt",     pos + Vector3(rx, 1.188, 0.08), 0.20, 0.015, 16, false)
	# SEVEN tuned hammered-brass bridges + taut gleaming strings (bridges 0..6 strung; 8th peg #7 BARE!)
	var m_br := mats_ref.call("mat", "ab.brass") as Material
	var m_wl := mats_ref.call("mat", "ab.walnut") as Material
	for bi in 8:
		var bz := -0.40 + float(bi) * 0.135
		var span_x := 2.18 - absf(float(bi) - 3.5) * 0.08
		# Tuning peg on right hitch-rail (ALL 8 pegs exist!)
		k.call("cyl", "ab.gilt", pos + Vector3(span_x * 0.5 + 0.06, 1.24, bz), 0.020, 0.12, 8, false)
		k.call("cyl", "ab.gilt", pos + Vector3(-span_x * 0.5 - 0.06, 1.24, bz), 0.020, 0.12, 8, false)
		if bi < 7:
			# Carved chess-piece brass-capped wooden bridge + shimmering brass string course!
			k.call("cyl", "ab.walnut", pos + Vector3(-0.34 + float(bi) * 0.11, 1.23, bz), 0.026, 0.12, 8, false)
			k.call("cyl", "ab.brass",  pos + Vector3(-0.34 + float(bi) * 0.11, 1.29, bz), 0.028, 0.02, 8, false)
			var st := MeshInstance3D.new()
			var sbm := BoxMesh.new(); sbm.size = Vector3(span_x, 0.012, 0.014)
			st.mesh = sbm; st.material_override = m_str
			st.position = pos + Vector3(0.0, 1.28, bz); st.layers = lmask
			z.add_child(st)
			string_meshes.append(st)
		else:
			# 8th BRIDGE SLOT DELIBERATELY BARE (unstrung peg + glowing harmonic socket for the Unmended Song!)
			var peg8 := MeshInstance3D.new()
			var p8m := CylinderMesh.new(); p8m.top_radius = 0.036; p8m.bottom_radius = 0.042; p8m.height = 0.05; p8m.radial_segments = 10
			peg8.mesh = p8m; peg8.material_override = m_br
			peg8.position = pos + Vector3(0.0, 1.20, bz); peg8.layers = lmask
			z.add_child(peg8)
	# Twin carved hammered-dulcimer mallets resting cleanly on the front rail!
	for mx: float in [-0.36, 0.36]:
		var ml := MeshInstance3D.new()
		var mcm := BoxMesh.new(); mcm.size = Vector3(0.36, 0.020, 0.020)
		ml.mesh = mcm; ml.material_override = m_wl
		ml.position = pos + Vector3(mx, 1.22, 0.68); ml.rotation.y = 0.25 if mx < 0.0 else -0.25; ml.layers = lmask
		z.add_child(ml)
	# Sculpted gilded-brass harmonic proportion inlays on front apron (7 proportional bars + 8th open ring — ZERO modern UI font!)
	var h_ratios := [0.22, 0.20, 0.17, 0.15, 0.13, 0.11, 0.09]
	for hi in 7:
		var hx := -0.78 + float(hi) * 0.22
		k.call("bx", "ab.gilt", pos + Vector3(hx, 1.02, 0.775), Vector3(0.045, float(h_ratios[hi]), 0.024), false)
	k.call("cyl", "ab.brass", pos + Vector3(0.76, 1.02, 0.775), 0.042, 0.026, 10, false)
	return {"string_mat": m_str, "strings": string_meshes}


## LIVE STATION-WATCH BRASS ARMILLARY WITH GLAZIER MOONGLASS VANES (Zone VI Hero — Gadget #12!)
static func station_watch_armillary(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_br := mats_ref.call("mat", "ab.brass") as Material
	var m_gl := mats_ref.call("mat", "ab.gilt") as Material
	var m_bz := mats_ref.call("mat", "ab.bronze.d") as Material
	# Heavy stepped volcanic basalt & tuff meridian pedestal (solid collider!)
	k.call("cyl", "ab.basalt.d", pos + Vector3(0.0, 0.24, 0.0), 1.65, 0.48, 18, true)
	k.call("cyl", "ab.tuff",     pos + Vector3(0.0, 0.62, 0.0), 1.24, 0.30, 16, true)
	k.call("cyl", "ab.andesite", pos + Vector3(0.0, 1.16, 0.0), 0.74, 0.80, 16, true)
	k.call("cyl", "ab.brass",    pos + Vector3(0.0, 1.60, 0.0), 0.88, 0.10, 18, false)
	k.k.call("sol_cyl", pos + Vector3(0.0, 1.50, 0.0), 1.45, 3.00)
	var center_p := pos + Vector3(0.0, 2.86, 0.0)
	var az_piv := Node3D.new(); az_piv.position = center_p; z.add_child(az_piv)
	var el_piv := Node3D.new(); az_piv.add_child(el_piv)
	var m_vane := StandardMaterial3D.new()
	m_vane.albedo_color = Color(0.24, 0.94, 0.98, 0.82)
	m_vane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_vane.roughness = 0.14; m_vane.metallic = 0.15
	m_vane.emission_enabled = true; m_vane.emission = Color(0.24, 0.94, 0.98); m_vane.emission_energy_multiplier = 0.35
	if KMeshyProps.place(az_piv, "meshy_xanadu_brass_armillary", Vector3(0.0, -1.21, 0.0), 0.0, 2.35, true, false, lmask) != null:
		# Glowing moonglass sighting core & alidade pointer inside the Meshy armillary sphere!
		var orb_m := MeshInstance3D.new()
		var osm_m := SphereMesh.new(); osm_m.radius = 0.18; osm_m.height = 0.36; osm_m.radial_segments = 14; osm_m.rings = 8
		orb_m.mesh = osm_m; orb_m.material_override = m_vane; orb_m.position = Vector3(0.0, 0.28, 0.0); orb_m.layers = lmask
		el_piv.add_child(orb_m)
		var ptr_m := MeshInstance3D.new()
		var pcm_m := CylinderMesh.new(); pcm_m.top_radius = 0.020; pcm_m.bottom_radius = 0.036; pcm_m.height = 2.10; pcm_m.radial_segments = 10
		ptr_m.mesh = pcm_m; ptr_m.material_override = m_gl; ptr_m.position = Vector3(0.0, 0.28, 0.0); ptr_m.rotation.x = PI * 0.5; ptr_m.layers = lmask
		el_piv.add_child(ptr_m)
		return {"az": az_piv, "el": el_piv, "vane_mat": m_vane}
	# Fixed horizontal brass horizon ring (r = 1.62 m) braced by 4 curved bronze struts
	var h_ring := MeshInstance3D.new()
	var htm := TorusMesh.new(); htm.inner_radius = 1.52; htm.outer_radius = 1.68; htm.rings = 32
	h_ring.mesh = htm; h_ring.material_override = m_br; h_ring.position = center_p; h_ring.scale = Vector3(1.0, 0.42, 1.0); h_ring.layers = lmask
	z.add_child(h_ring)
	for si in 4:
		var sa := float(si) * PI * 0.5 + PI * 0.25
		var strut := MeshInstance3D.new()
		var sbm := BoxMesh.new(); sbm.size = Vector3(0.10, 1.56, 0.10)
		strut.mesh = sbm; strut.material_override = m_bz
		strut.position = pos + Vector3(cos(sa) * 1.14, 2.22, sin(sa) * 1.14)
		strut.rotation = Vector3(0.0, -sa, -0.44); strut.layers = lmask
		z.add_child(strut)
	var m_ring := MeshInstance3D.new()
	var mtm := TorusMesh.new(); mtm.inner_radius = 1.34; mtm.outer_radius = 1.46; mtm.rings = 32
	m_ring.mesh = mtm; m_ring.material_override = m_gl; m_ring.rotation.x = PI * 0.5; m_ring.layers = lmask
	az_piv.add_child(m_ring)
	var e_ring := MeshInstance3D.new()
	var etm := TorusMesh.new(); etm.inner_radius = 1.06; etm.outer_radius = 1.16; etm.rings = 28
	e_ring.mesh = etm; e_ring.material_override = m_br; e_ring.rotation.z = PI * 0.5; e_ring.layers = lmask
	el_piv.add_child(e_ring)
	# Sighting alidade needle pointing dead along the Station line of sight
	var ptr := MeshInstance3D.new()
	var pcm := CylinderMesh.new(); pcm.top_radius = 0.025; pcm.bottom_radius = 0.045; pcm.height = 2.60; pcm.radial_segments = 10
	ptr.mesh = pcm; ptr.material_override = m_gl; ptr.rotation.x = PI * 0.5; ptr.layers = lmask
	el_piv.add_child(ptr)
	# Dynamic Glowing Glazier Moonglass Core & 4 Sighting Vane Blades (shifts Cyan vs Amber live!)
	var orb := MeshInstance3D.new()
	var osm := SphereMesh.new(); osm.radius = 0.24; osm.height = 0.48; osm.radial_segments = 14; osm.rings = 8
	orb.mesh = osm; orb.material_override = m_vane; orb.layers = lmask
	el_piv.add_child(orb)
	for vi in 4:
		var va := float(vi) * PI * 0.5
		var pane := MeshInstance3D.new()
		var pbm := BoxMesh.new(); pbm.size = Vector3(0.46, 0.32, 0.024)
		pane.mesh = pbm; pane.material_override = m_vane
		pane.position = Vector3(cos(va) * 0.72, sin(va) * 0.72, 0.0)
		pane.rotation.z = va; pane.layers = lmask
		el_piv.add_child(pane)
		var frame := MeshInstance3D.new()
		var fbm := BoxMesh.new(); fbm.size = Vector3(0.50, 0.04, 0.04)
		frame.mesh = fbm; frame.material_override = m_gl
		frame.position = Vector3(cos(va) * 0.72, sin(va) * 0.72, 0.0)
		frame.rotation.z = va; frame.layers = lmask
		el_piv.add_child(frame)
	# Sculpted gilded-brass 16-point meridian azimuth ticks & cardinal lotus-studs inlaid around the drum (ZERO modern UI font!)
	for gi_a in 16:
		var ga_a := float(gi_a) * TAU / 16.0
		var is_card_a := (gi_a % 4 == 0)
		var tk := MeshInstance3D.new()
		var tbm := BoxMesh.new()
		tbm.size = Vector3(0.065 if is_card_a else 0.028, 0.26 if is_card_a else 0.14, 0.045)
		tk.mesh = tbm; tk.material_override = m_gl if is_card_a else m_br
		tk.position = pos + Vector3(sin(ga_a) * 0.75, 1.24, cos(ga_a) * 0.75)
		tk.rotation.y = ga_a; tk.layers = lmask
		z.add_child(tk)
	return {"az": az_piv, "el": el_piv, "vane_mat": m_vane}


## Corner Glazier Moonglass Prism Relay Pylon (4 thin separate vertical panes w/ delicate brass lattice muntins!)
static func glazier_prism_pylon(k: RefCounted, z: Node3D, pos: Vector3, vane_mat: Material, lmask: int) -> void:
	k.call("bx", "ab.basalt.d", pos + Vector3(0.0, 0.56, 0.0), Vector3(0.76, 1.12, 0.76), true)
	k.call("bx", "ab.tuff",     pos + Vector3(0.0, 0.16, 0.0), Vector3(0.84, 0.14, 0.84), false)
	k.call("bx", "ab.brass",    pos + Vector3(0.0, 1.16, 0.0), Vector3(0.84, 0.08, 0.84), false)
	# 4 corner brass stiles + mid-muntin lattice bars framing 4 separate thin moonglass panes!
	for sx: float in [-0.28, 0.28]:
		for sz: float in [-0.28, 0.28]:
			k.call("bx", "ab.gilt", pos + Vector3(sx, 1.66, sz), Vector3(0.06, 0.96, 0.06), false)
	for my: float in [1.46, 1.86]:
		k.call("bx", "ab.bronze.d", pos + Vector3(0.0, my,  0.295), Vector3(0.56, 0.032, 0.032), false)
		k.call("bx", "ab.bronze.d", pos + Vector3(0.0, my, -0.295), Vector3(0.56, 0.032, 0.032), false)
		k.call("bx", "ab.bronze.d", pos + Vector3( 0.295, my, 0.0), Vector3(0.032, 0.032, 0.56), false)
		k.call("bx", "ab.bronze.d", pos + Vector3(-0.295, my, 0.0), Vector3(0.032, 0.032, 0.56), false)
	k.call("bx", "ab.bronze.d", pos + Vector3( 0.0, 1.66,  0.295), Vector3(0.032, 0.90, 0.032), false)
	k.call("bx", "ab.bronze.d", pos + Vector3( 0.0, 1.66, -0.295), Vector3(0.032, 0.90, 0.032), false)
	k.call("bx", "ab.bronze.d", pos + Vector3( 0.295, 1.66, 0.0), Vector3(0.032, 0.90, 0.032), false)
	k.call("bx", "ab.bronze.d", pos + Vector3(-0.295, 1.66, 0.0), Vector3(0.032, 0.90, 0.032), false)
	for side: Array in [
		[Vector3( 0.0, 1.66,  0.27), Vector3(0.50, 0.86, 0.02)],
		[Vector3( 0.0, 1.66, -0.27), Vector3(0.50, 0.86, 0.02)],
		[Vector3( 0.27, 1.66,  0.0), Vector3(0.02, 0.86, 0.50)],
		[Vector3(-0.27, 1.66,  0.0), Vector3(0.02, 0.86, 0.50)],
	]:
		var pane := MeshInstance3D.new()
		var pbm := BoxMesh.new(); pbm.size = side[1] as Vector3
		pane.mesh = pbm; pane.material_override = vane_mat
		pane.position = pos + (side[0] as Vector3); pane.layers = lmask
		z.add_child(pane)
	k.call("bx",  "ab.brass", pos + Vector3(0.0, 2.18, 0.0), Vector3(0.82, 0.08, 0.82), false)
	k.call("bx",  "ab.tuff",  pos + Vector3(0.0, 2.26, 0.0), Vector3(0.62, 0.08, 0.62), false)
	k.call("cyl", "ab.gilt",  pos + Vector3(0.0, 2.38, 0.0), 0.22, 0.16, 12, false)
	k.call("cyl", "ab.gilt",  pos + Vector3(0.0, 2.52, 0.0), 0.12, 0.14, 10, false)
	k.call("cyl", "ab.brass", pos + Vector3(0.0, 2.72, 0.0), 0.032, 0.30, 8, false)


## Horizontal Fluttering 8-Spoke Prayer-Ribbon Line w/ True Multi-Segment Drooping Catenary Cord!
static func prayer_ribbon_line(z: Node3D, p0: Vector3, p1: Vector3, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var dv := p1 - p0
	var L := dv.length()
	if L < 0.5:
		return
	var dir := dv / L
	var m_cord := mats_ref.call("mat", "ab.reed") as Material
	var ribbon_mats := [
		"ab.spoke.blue", "ab.spoke.saffron", "ab.spoke.gold", "ab.spoke.crimson",
		"ab.spoke.violet", "ab.spoke.turquoise", "ab.spoke.white", "ab.spoke.green",
	]
	var n := maxi(6, int(L / 0.62))
	var yaw := atan2(dir.x, dir.z)
	var max_sag := minf(0.52, L * 0.050)
	# Multi-segment catenary cord curving gracefully between anchor finials (ZERO rigid horizontal stick!)
	var pts: Array[Vector3] = []
	for si in range(n + 1):
		var t := float(si) / float(n)
		pts.append(p0.lerp(p1, t) - Vector3(0.0, sin(t * PI) * max_sag, 0.0))
	for i in n:
		var qa: Vector3 = pts[i]
		var qb: Vector3 = pts[i + 1]
		var seg_v := qb - qa
		var seg_l := seg_v.length()
		var seg_m := (qa + qb) * 0.5
		var cseg := MeshInstance3D.new()
		var cbm := BoxMesh.new(); cbm.size = Vector3(0.022, 0.022, seg_l + 0.02)
		cseg.mesh = cbm; cseg.material_override = m_cord
		cseg.position = seg_m
		cseg.rotation = Vector3(-atan2(seg_v.y, Vector2(seg_v.x, seg_v.z).length()), atan2(seg_v.x, seg_v.z), 0.0)
		cseg.layers = lmask
		z.add_child(cseg)
		var rib := MeshInstance3D.new()
		var rbm := BoxMesh.new(); rbm.size = Vector3(0.018, 0.28, 0.22)
		rib.mesh = rbm; rib.material_override = mats_ref.call("mat", ribbon_mats[i % 8]) as Material
		rib.position = seg_m + Vector3(0.05, -0.15, 0.03)
		rib.rotation = Vector3(0.24, yaw + 0.30, -0.28)
		rib.layers = lmask
		z.add_child(rib)


## Floating Glowing Blue-Lotus Vigil Lantern on the Calm Crater Lake Mirror (Zone VIII Gadget #19!)
## Sculpted wide dark-jade lily pad + double cupped cobalt-turquoise blossom + warm golden candle!
static func floating_blue_lotus(z: Node3D, pos: Vector3, lmask: int, scale_k := 1.0) -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	var m_gb := mats_ref.call("mat", "ab.glow.blue") as Material
	var m_tq := mats_ref.call("mat", "ab.spoke.turquoise") as Material
	var m_gl := mats_ref.call("mat", "ab.glow.lotus") as Material
	var m_wx := mats_ref.call("mat", "ab.wax") as Material
	var m_pad := mats_ref.call("mat", "ab.scrub.d") as Material
	var root := Node3D.new(); root.position = pos; root.scale = Vector3.ONE * scale_k; z.add_child(root)
	# Wide organic waxed jade lily-pad float
	var pad := MeshInstance3D.new()
	var pcm := CylinderMesh.new(); pcm.top_radius = 0.42; pcm.bottom_radius = 0.38; pcm.height = 0.045; pcm.radial_segments = 16
	pad.mesh = pcm; pad.material_override = m_pad; pad.layers = lmask
	root.add_child(pad)
	# Soft warm golden inner lantern glow saucer resting on the blossom heart
	var heart := MeshInstance3D.new()
	var hcm := CylinderMesh.new(); hcm.top_radius = 0.16; hcm.bottom_radius = 0.12; hcm.height = 0.05; hcm.radial_segments = 12
	heart.mesh = hcm; heart.material_override = m_gl; heart.position = Vector3(0.0, 0.045, 0.0); heart.layers = lmask
	heart.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(heart)
	# 10 overlapping wide gently-cupped outer lotus petals forming a full luminous floral bowl (ZERO spider sticks!)
	for pi in 10:
		var a := float(pi) * TAU / 10.0
		var pet := MeshInstance3D.new()
		var pbm := BoxMesh.new(); pbm.size = Vector3(0.18, 0.18, 0.032)
		pet.mesh = pbm; pet.material_override = m_gb if pi % 2 == 0 else m_tq
		pet.position = Vector3(sin(a) * 0.22, 0.095, cos(a) * 0.22)
		pet.rotation = Vector3(-0.78, a, 0.0); pet.layers = lmask
		pet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(pet)
	for pi in 6:
		var a := float(pi) * TAU / 6.0 + 0.30
		var pet := MeshInstance3D.new()
		var pbm := BoxMesh.new(); pbm.size = Vector3(0.14, 0.15, 0.028)
		pet.mesh = pbm; pet.material_override = m_gb
		pet.position = Vector3(sin(a) * 0.13, 0.11, cos(a) * 0.13)
		pet.rotation = Vector3(-0.46, a, 0.0); pet.layers = lmask
		pet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(pet)
	tapered_flame(root, Vector3(0.0, 0.06, 0.0), 1.75, m_wx, m_gl, lmask, true)
	return root


## Lush Shoreline Reed & Cattail Bed w/ Dark Wet Volcanic Shoreline Boulders!
static func reed_cluster(z: Node3D, pos: Vector3, count: int, seed_i: int, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var m_g := mats_ref.call("mat", "ab.reed.g") as Material
	var m_d := mats_ref.call("mat", "ab.reed.dry") as Material
	var m_s := mats_ref.call("mat", "ab.scrub") as Material
	var m_bk := mats_ref.call("mat", "ab.bark") as Material
	var m_bas := mats_ref.call("mat", "ab.basalt.wet") as Material
	# Semi-submerged jagged faceted volcanic basalt shoreline boulders (ZERO flat pancake disks!)
	for bi in 4:
		var bh := float(((seed_i + bi * 59) * 1103515245 + 9991) & 0x7fff) / 32768.0
		var bh2 := float(((seed_i + bi * 97) * 1103515245 + 31337) & 0x7fff) / 32768.0
		var bld := MeshInstance3D.new()
		var bsm := SphereMesh.new()
		bsm.radius = 0.42 + bh * 0.46; bsm.height = 0.54 + bh2 * 0.36; bsm.radial_segments = 6; bsm.rings = 4
		bld.mesh = bsm; bld.material_override = m_bas
		bld.position = pos + Vector3((bh - 0.5) * 3.4, -0.22 + (bh2 - 0.5) * 0.14, (bh2 - 0.5) * 2.6)
		bld.rotation = Vector3((bh - 0.5) * 0.42, bh * TAU, (bh2 - 0.5) * 0.42)
		bld.scale = Vector3(1.22, 0.78, 0.94); bld.layers = lmask
		z.add_child(bld)
	for i in count:
		var h1 := float(((seed_i + i * 37) * 1103515245 + 12345) & 0x7fff) / 32768.0
		var h2 := float(((seed_i + i * 73) * 1103515245 + 54321) & 0x7fff) / 32768.0
		var h3 := float(((seed_i + i * 113) * 1103515245 + 7777) & 0x7fff) / 32768.0
		var ang := h1 * TAU
		var rad := 0.14 + sqrt(h2) * 2.15
		var rh := 0.85 + h3 * 1.65
		var tilt := 0.22 + h2 * 0.46
		var blade := MeshInstance3D.new()
		var bcm := CylinderMesh.new(); bcm.top_radius = 0.012; bcm.bottom_radius = 0.052; bcm.height = rh; bcm.radial_segments = 5
		blade.mesh = bcm
		blade.material_override = m_g if (i % 3 == 0) else (m_s if i % 3 == 1 else m_d)
		blade.position = pos + Vector3(cos(ang) * rad, rh * 0.44 - 0.22, sin(ang) * rad)
		blade.rotation = Vector3(cos(ang) * tilt, ang, sin(ang) * tilt)
		blade.layers = lmask
		z.add_child(blade)
		if i % 5 == 0 and rh > 1.25:
			var cat := MeshInstance3D.new()
			var ccm := CapsuleMesh.new(); ccm.radius = 0.034; ccm.height = 0.24; ccm.radial_segments = 6; ccm.rings = 3
			cat.mesh = ccm; cat.material_override = m_bk
			var tip_off := Vector3(sin(ang) * rh * 0.22 * tilt, rh * 0.36, cos(ang) * rh * 0.22 * tilt)
			cat.position = blade.position + tip_off
			cat.rotation = blade.rotation; cat.layers = lmask
			z.add_child(cat)


## Wind-Bent High-Altitude Volcanic Scrub & Gnarled Alpine Juniper in Dry-Stone Volcanic Planter Pocket (ZERO flagstones pierced!)
static func wind_bent_scrub(parent: Node3D, mats_ref: RefCounted, pos: Vector3, scale_k: float, seed_i: int, lmask: int) -> void:
	var m_bk := mats_ref.call("mat", "ab.bark") as Material
	var m_s1 := mats_ref.call("mat", "ab.scrub") as Material
	var m_s2 := mats_ref.call("mat", "ab.scrub.d") as Material
	var m_bas := mats_ref.call("mat", "ab.basalt.d") as Material
	var m_tuf := mats_ref.call("mat", "ab.tuff.d") as Material
	var m_scr := mats_ref.call("mat", "ab.scoria") as Material
	var root := Node3D.new(); root.position = pos; root.scale = Vector3.ONE * scale_k; parent.add_child(root)
	# Grounded low dry-stone basalt/tuff planter curb + dark volcanic scoria earth mound cradling the gnarled roots!
	var curb := MeshInstance3D.new()
	var c_cm := CylinderMesh.new(); c_cm.top_radius = 0.72; c_cm.bottom_radius = 0.80; c_cm.height = 0.24; c_cm.radial_segments = 8
	curb.mesh = c_cm; curb.material_override = m_bas
	curb.position = Vector3(0.18, 0.12, 0.0); curb.layers = lmask
	root.add_child(curb)
	var rim := MeshInstance3D.new()
	var r_cm := CylinderMesh.new(); r_cm.top_radius = 0.75; r_cm.bottom_radius = 0.75; r_cm.height = 0.06; r_cm.radial_segments = 8
	rim.mesh = r_cm; rim.material_override = m_tuf
	rim.position = Vector3(0.18, 0.26, 0.0); rim.layers = lmask
	root.add_child(rim)
	var soil := MeshInstance3D.new()
	var s_cm := SphereMesh.new(); s_cm.radius = 0.62; s_cm.height = 0.32; s_cm.radial_segments = 8; s_cm.rings = 4
	soil.mesh = s_cm; soil.material_override = m_scr
	soil.position = Vector3(0.18, 0.22, 0.0); soil.layers = lmask
	root.add_child(soil)
	# Gnarled wind-swept trunk leaning steadily north-east with the summit wind!
	for ti in 3:
		var ang := float(ti) * 0.75 + float(seed_i % 5) * 0.25
		var tr := MeshInstance3D.new()
		var tcm := CylinderMesh.new(); tcm.top_radius = 0.05; tcm.bottom_radius = 0.11; tcm.height = 1.15; tcm.radial_segments = 7
		tr.mesh = tcm; tr.material_override = m_bk
		tr.position = Vector3(0.28 + float(ti) * 0.14, 0.56, sin(ang) * 0.16)
		tr.rotation = Vector3(sin(ang) * 0.25, 0.0, -0.52 - float(ti) * 0.12); tr.layers = lmask
		root.add_child(tr)
		# Clustered matte irregular foliage cushions tucked tight against wind-swept boughs
		for fi in 3:
			var fc := MeshInstance3D.new()
			var fsm := SphereMesh.new(); fsm.radius = 0.42 - float(fi) * 0.06; fsm.height = 0.48; fsm.radial_segments = 8; fsm.rings = 5
			fc.mesh = fsm; fc.material_override = m_s1 if (ti + fi) % 2 == 0 else m_s2
			fc.position = Vector3(0.58 + float(ti) * 0.22 + float(fi) * 0.18, 0.86 + float(fi) * 0.14, sin(ang + float(fi)) * 0.34)
			fc.scale = Vector3(1.25, 0.72, 1.05); fc.layers = lmask
			root.add_child(fc)


## Broad Weathered Matte Volcanic Caldera Ridge Ring (Flat-Shouldered Basalt/Scoria Massifs — ZERO Matterhorn Cones!)
static func caldera_ridge_ring(parent: Node3D, center: Vector3, inner_r: float, crest_r: float, outer_r: float,
		base_y: float, mean_h: float, mat: Material, lmask: int, a_start_deg := -155.0, a_end_deg := 155.0, segs := 96, seed_f := 1.0) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[Array] = []
	for si in range(segs + 1):
		var u := float(si) / float(segs)
		var ang := deg_to_rad(lerpf(a_start_deg, a_end_deg, u))
		var sa := sin(ang); var ca := cos(ang)
		var end_fade := 1.0
		if absf(a_end_deg - a_start_deg) < 350.0:
			end_fade = smoothstep(0.0, 0.14, u) * smoothstep(1.0, 0.86, u)
		# Ridged multi-fractal weathered volcanic basalt/andesite crests (craggy geological spurs & flat-shouldered benches, ZERO Play-Doh tubes & ZERO snow!)
		var r1_h := 1.0 - absf(sin(ang * 3.0 + seed_f * 1.7))
		var r2_h := 1.0 - absf(sin(ang * 7.0 - seed_f * 2.9))
		var r3_h := 1.0 - absf(cos(ang * 13.0 + seed_f * 0.8))
		var r4_h := sin(ang * 5.0 + seed_f * 3.1) * 0.14
		var saddle := 0.56 + r1_h * 0.34 + r2_h * 0.24 + r3_h * 0.14 + r4_h
		var crag_h := maxf(6.0, mean_h * saddle * (0.28 + 0.72 * end_fade))
		var r_jit := (1.0 - absf(sin(ang * 6.0 + seed_f))) * 22.0 - 11.0 + cos(ang * 13.0) * 9.5
		var r0 := inner_r + r_jit * 0.42
		var r1 := lerpf(inner_r, crest_r, 0.44) + r_jit * 0.78
		var r2a := lerpf(inner_r, crest_r, 0.88) + r_jit * 0.96
		var r2b := lerpf(crest_r, outer_r, 0.24) + r_jit * 0.94
		var r3 := outer_r + r_jit * 0.60
		var bench_h := crag_h * (0.46 + 0.16 * (1.0 - absf(sin(ang * 9.0 + seed_f))))
		var shoulder_h := crag_h * (0.84 + 0.08 * cos(ang * 11.0 + seed_f))
		var p0  := center + Vector3(sa * r0,  base_y - 12.0,       ca * r0)
		var p1  := center + Vector3(sa * r1,  base_y + bench_h,    ca * r1)
		var p2a := center + Vector3(sa * r2a, base_y + crag_h,     ca * r2a)
		var p2b := center + Vector3(sa * r2b, base_y + shoulder_h, ca * r2b)
		var p3  := center + Vector3(sa * r3,  base_y - 18.0,       ca * r3)
		rings.append([p0, p1, p2a, p2b, p3, u])
	for si in segs:
		var a: Array = rings[si]
		var b: Array = rings[si + 1]
		for ri in 4:
			var a0: Vector3 = a[ri]; var a1: Vector3 = a[ri + 1]
			var b0: Vector3 = b[ri]; var b1: Vector3 = b[ri + 1]
			var u0 := float(a[5]) * 18.0; var u1 := float(b[5]) * 18.0
			var v0 := float(ri) * 1.3; var v1 := float(ri + 1) * 1.3
			st.set_uv(Vector2(u0, v0)); st.add_vertex(a0)
			st.set_uv(Vector2(u1, v0)); st.add_vertex(b0)
			st.set_uv(Vector2(u1, v1)); st.add_vertex(b1)
			st.set_uv(Vector2(u0, v0)); st.add_vertex(a0)
			st.set_uv(Vector2(u1, v1)); st.add_vertex(b1)
			st.set_uv(Vector2(u0, v1)); st.add_vertex(a1)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


## Broad Weathered Multi-Spurred Volcanic Andesite/Scoria Massif (Broad terraced ridges — ZERO pointy cones!)
static func volcanic_crag(parent: Node3D, pos: Vector3, sx: float, sy: float, sz: float, mat: Material, rot_y: float, lmask: int) -> void:
	var root := Node3D.new(); root.position = pos; root.rotation.y = rot_y; parent.add_child(root)
	var spurs := [
		[Vector3(0.0, sy * 0.42, 0.0), Vector3(sx * 1.15, sy * 0.88, sz * 1.15), Vector3(0.03, 0.15, -0.04)],
		[Vector3(sx * 0.42, sy * 0.30, sz * 0.18), Vector3(sx * 0.84, sy * 0.68, sz * 0.86), Vector3(0.08, 0.85, -0.14)],
		[Vector3(-sx * 0.40, sy * 0.26, -sz * 0.16), Vector3(sx * 0.78, sy * 0.58, sz * 0.80), Vector3(-0.06, -0.65, 0.10)],
	]
	for sp: Array in spurs:
		var m := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		var dim: Vector3 = sp[1]
		cm.top_radius = maxf(1.8, dim.x * 0.16); cm.bottom_radius = dim.x * 0.66
		cm.height = dim.y; cm.radial_segments = 7
		m.mesh = cm; m.material_override = mat
		m.position = sp[0] as Vector3; m.rotation = sp[2] as Vector3
		m.scale = Vector3(1.0, 1.0, dim.z / maxf(dim.x, 0.1))
		m.layers = lmask; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(m)


## Continuous Descending Volcanic Mountain-Flank Apron from Mt. Abora South Rim down into the -114 m Alpine Valley!
## Grounds Shot 03 seamlessly into a vast, vertiginous volcanic mountain plunge!
static func south_valley_slope(parent: Node3D, mat: Material, lmask: int) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 28
	var nz := 14
	var grid: Array[Array] = []
	for iz in range(nz + 1):
		var v := float(iz) / float(nz)
		var z_w := lerpf(44.0, 390.0, v)
		var row: Array[Vector3] = []
		for ix in range(nx + 1):
			var u := float(ix) / float(nx)
			var half_w := lerpf(95.0, 520.0, v)
			var x_w := lerpf(-half_w, half_w, u)
			# Sweeping mountain flank plunging down from -12 m near the shrine to -114 m beneath the misty basin!
			var base_y := lerpf(-12.0, -114.0, pow(v, 0.88))
			# Flanking volcanic spurs on West/East edges framing the Erehwon meridian valley view!
			var edge_k := pow(absf(u * 2.0 - 1.0), 1.8)
			var spur_h := edge_k * lerpf(8.0, 42.0, sin(v * PI))
			var undul := sin(x_w * 0.035 + z_w * 0.025) * 4.5 + cos(x_w * 0.07 - z_w * 0.04) * 2.4
			var y_w := base_y + spur_h + undul * smoothstep(0.0, 0.25, v)
			# Keep central switchback corridor cleanly below -11 m at z < 70!
			if z_w < 72.0 and absf(x_w) < 34.0:
				y_w = minf(y_w, -11.8)
			row.append(Vector3(x_w, y_w, z_w))
		grid.append(row)
	for iz in nz:
		for ix in nx:
			var a0: Vector3 = grid[iz][ix]
			var b0: Vector3 = grid[iz][ix + 1]
			var b1: Vector3 = grid[iz + 1][ix + 1]
			var a1: Vector3 = grid[iz + 1][ix]
			var u0 := float(ix) * 0.65; var u1 := float(ix + 1) * 0.65
			var v0 := float(iz) * 0.85; var v1 := float(iz + 1) * 0.85
			st.set_uv(Vector2(u0, v0)); st.add_vertex(a0)
			st.set_uv(Vector2(u1, v0)); st.add_vertex(b0)
			st.set_uv(Vector2(u1, v1)); st.add_vertex(b1)
			st.set_uv(Vector2(u0, v0)); st.add_vertex(a0)
			st.set_uv(Vector2(u1, v1)); st.add_vertex(b1)
			st.set_uv(Vector2(u0, v1)); st.add_vertex(a1)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


## Citadel-Grade Cedar Scroll-Case & Parchment Cubby Shelf (Cloister Parlor & Ephemeris Craft!)
static func scroll_bookcase(k: RefCounted, pos: Vector3, along_z: bool, width := 2.8, height := 2.35) -> void:
	var depth := 0.52
	var back_sz := Vector3(0.10, height, width) if along_z else Vector3(width, height, 0.10)
	k.call("bx", "ab.walnut", pos + Vector3(0.0, height * 0.5, 0.0), back_sz, true)
	for s_i in 4:
		var sy := 0.28 + float(s_i) * ((height - 0.42) / 3.0)
		var sh_sz := Vector3(depth - 0.04, 0.07, width - 0.08) if along_z else Vector3(width - 0.08, 0.07, depth - 0.04)
		k.call("bx", "ab.cedar", pos + Vector3(0.0, sy, 0.0), sh_sz, false)
		if s_i < 3:
			for pi in 5:
				var u := -width * 0.38 + float(pi) * (width * 0.19)
				var off := Vector3(0.06, sy + 0.18, u) if along_z else Vector3(u, sy + 0.18, 0.06)
				var mat_s := "ab.parch" if (s_i + pi) % 3 != 0 else ("ab.azure.c" if pi % 2 == 0 else "ab.saffron.c")
				var item_sz := Vector3(0.28, 0.24, 0.26) if along_z else Vector3(0.26, 0.24, 0.28)
				k.call("bx", mat_s, pos + off, item_sz, false)
	for end_s: float in [-1.0, 1.0]:
		var eo := Vector3(0.0, height * 0.5, end_s * (width * 0.48)) if along_z else Vector3(end_s * (width * 0.48), height * 0.5, 0.0)
		var esz := Vector3(depth, height, 0.10) if along_z else Vector3(0.10, height, depth)
		k.call("bx", "ab.walnut", pos + eo, esz, false)


## Wall-Mounted Trapezoidal Himalayan Cedar Dulcimer Frame (Workshop & Rotunda Acoustic Clutter!)
static func wall_dulcimer_display(k: RefCounted, z: Node3D, pos: Vector3, rot_y: float, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var root := Node3D.new(); root.position = pos; root.rotation.y = rot_y; z.add_child(root)
	var body := MeshInstance3D.new()
	var bbm := BoxMesh.new(); bbm.size = Vector3(1.18, 0.68, 0.12)
	body.mesh = bbm; body.material_override = mats_ref.call("mat", "ab.cedar.l") as Material; body.layers = lmask
	root.add_child(body)
	var rim := MeshInstance3D.new()
	var rbm := BoxMesh.new(); rbm.size = Vector3(1.24, 0.08, 0.15)
	rim.mesh = rbm; rim.material_override = mats_ref.call("mat", "ab.walnut") as Material; rim.position.y = 0.34; rim.layers = lmask
	root.add_child(rim)
	for sy: float in [-0.20, -0.07, 0.07, 0.20]:
		var st := MeshInstance3D.new()
		var sbm := BoxMesh.new(); sbm.size = Vector3(1.06, 0.015, 0.02)
		st.mesh = sbm; st.material_override = mats_ref.call("mat", "ab.gilt") as Material; st.position = Vector3(0.0, sy, 0.075); st.layers = lmask
		root.add_child(st)
	for rx: float in [-0.28, 0.28]:
		var rs := MeshInstance3D.new()
		var rcm := CylinderMesh.new(); rcm.top_radius = 0.08; rcm.bottom_radius = 0.08; rcm.height = 0.03; rcm.radial_segments = 12
		rs.mesh = rcm; rs.material_override = mats_ref.call("mat", "ab.azure") as Material
		rs.position = Vector3(rx, 0.0, 0.068); rs.rotation.x = PI * 0.5; rs.layers = lmask
		root.add_child(rs)
