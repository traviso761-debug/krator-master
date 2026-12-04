shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// 7-Polygon Xanadu Sphere World-PBR Ground Shader (with KCOAST shoreline & Atitlán/Oidong/High Rift calibration)
// Calibrated to true Scale Model 5.1 elevations (-2,025 m Gihon, -277 m Erehwon, +1,856 m Theodiga, +3,834 m Oidong, +5,000 m High Rift)

uniform sampler2D xs_norm_tex : filter_linear, repeat_disable;
uniform sampler2D xs_climate_tex : filter_linear, repeat_disable;
uniform sampler2D cb_coast_tex : filter_linear, repeat_disable;
uniform bool has_xs_maps = false;
uniform bool has_coast_tex = false;
uniform vec2 xs_world_span = vec2(1796000.0, 896000.0);

uniform sampler2DArray layer_albedo_arr : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray layer_nr_arr : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_layers = false;
// each layer's metres per tile (layers.json tile_m; 2026-12-04: they were all drawn at 200 m, pebbles metres across):
// layer_tile_a = layers 0-2 (valley floor, lake shore, alpine), layer_tile_b = 3-5 (terrace, caldera rock, court paving)
uniform vec3 layer_tile_a = vec3(1.65, 1.5, 2.2);
uniform vec3 layer_tile_b = vec3(4.0, 3.0, 2.0);

// THE FOREST FIELD (krator/xanadu_sphere_populator.gd, 2026-12-04): the density the populator places its tree clumps by,
// over forest_box (x0, z0, width, depth, metres); the ground under and around the clumps takes the canopy colour, so a
// forested slope reads as forest from kilometres off, where the trees themselves are a pixel
uniform sampler2D forest_tex : filter_linear, repeat_disable;
uniform bool has_forest = false;
uniform vec4 forest_box = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec3 forest_col = vec3(0.07, 0.20, 0.09);

// Live-tunable dreamlike & topographic uniforms
uniform float dream_saturation : hint_range(0.5, 2.0) = 1.28;
uniform float alpenglow_strength : hint_range(0.0, 1.5) = 0.52;
uniform float terrace_strength : hint_range(0.0, 1.5) = 0.72;
uniform float outside_dim : hint_range(0.0, 0.85) = 0.28;
uniform float vertical_exag : hint_range(0.5, 3.0) = 1.35;
uniform vec3 subregion_tint = vec3(1.0, 1.0, 1.0);

// World XZ centers of key aesthetic subregions (in scene local meters)
uniform vec2 erehwon_xz = vec2(204000.0, 460000.0);
uniform vec2 theodiga_xz = vec2(302000.0, 548000.0);
uniform vec2 gihon_xz = vec2(408000.0, 652000.0);
uniform vec2 opal_xz = vec2(568000.0, 762000.0);
uniform vec2 godshearth_xz = vec2(196000.0, 280000.0);
uniform vec2 highrift_xz = vec2(1202000.0, 686000.0);

varying vec3 v_wpos;
varying vec3 v_wnrm;
varying vec2 v_uv;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

vec3 adjust_saturation(vec3 col, float sat) {
	float luma = dot(col, vec3(0.2126, 0.7152, 0.0722));
	return mix(vec3(luma), col, sat);
}

void vertex() {
	v_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_uv = UV;
}

void fragment() {
	vec2 map_uv = clamp(v_wpos.xz / max(xs_world_span, vec2(1.0)), vec2(0.001), vec2(0.999));

	// Convert world Y back to raw Scale Model elevation in meters
	float h = v_wpos.y / max(vertical_exag, 0.25);

	vec3 wn = normalize(v_wnrm);
	float curv = 0.5;
	float rain_n = 0.22;
	float temp_n = 0.45;
	int poly_id = 1;
	float inside_m = 1.0;

	if (has_xs_maps) {
		vec4 ns = texture(xs_norm_tex, map_uv);
		vec3 rn = normalize(ns.rgb * 2.0 - 1.0);
		wn = normalize(mix(wn, rn, 0.58));
		curv = ns.a;
		vec4 cl = texture(xs_climate_tex, map_uv);
		rain_n = cl.r;
		temp_n = cl.g;
		poly_id = int(round(cl.b * 8.0));
		inside_m = cl.a;
	}

	// KCOAST signed distance to shoreline (meters: >0 land, <0 water)
	float coast_c = 10000.0;
	if (has_coast_tex) {
		coast_c = texture(cb_coast_tex, map_uv).r;
	}

	float slope = clamp(1.0 - wn.y, 0.0, 1.0);
	float n_macro = vnoise(v_wpos.xz * 0.00022);
	float n_med = vnoise(v_wpos.xz * 0.0016);
	float n_fine = vnoise(v_wpos.xz * 0.011);

	// Subregion radial weights (in meters)
	float w_erehwon = exp(-dot(v_wpos.xz - erehwon_xz, v_wpos.xz - erehwon_xz) / (115000.0 * 115000.0));
	float w_theodiga = exp(-dot(v_wpos.xz - theodiga_xz, v_wpos.xz - theodiga_xz) / (74000.0 * 74000.0));
	float w_gihon = exp(-dot(v_wpos.xz - gihon_xz, v_wpos.xz - gihon_xz) / (115000.0 * 115000.0));
	float w_opal = exp(-dot(v_wpos.xz - opal_xz, v_wpos.xz - opal_xz) / (105000.0 * 105000.0));
	float w_hearth = exp(-dot(v_wpos.xz - godshearth_xz, v_wpos.xz - godshearth_xz) / (95000.0 * 95000.0));
	float w_highrift = exp(-dot(v_wpos.xz - highrift_xz, v_wpos.xz - highrift_xz) / (180000.0 * 180000.0));

	// Calibrated rainfall factor: 784 mm (0.196) = lush emerald; 16 mm (0.004) = arid ochre
	float wet_f = smoothstep(0.025, 0.22, rain_n);

	vec3 lush_emerald = mix(vec3(0.08, 0.28, 0.12), vec3(0.18, 0.40, 0.16), n_macro);
	vec3 deep_jade = mix(vec3(0.06, 0.22, 0.14), vec3(0.12, 0.32, 0.18), n_med);
	vec3 arid_ochre = mix(vec3(0.62, 0.44, 0.26), vec3(0.76, 0.60, 0.40), n_med);
	vec3 volcanic_basalt = mix(vec3(0.18, 0.19, 0.23), vec3(0.28, 0.26, 0.30), n_med);
	vec3 snow_col = vec3(0.94, 0.96, 1.0);

	vec3 base_col = mix(arid_ochre, lush_emerald, wet_f);

	// Polygon-specific benchmark palettes
	if (poly_id == 6) {
		// The Catch: warm golden desert reg, dunes & emerald oasis rings
		base_col = mix(vec3(0.68, 0.50, 0.30), vec3(0.82, 0.72, 0.54), smoothstep(0.35, 0.78, n_macro));
		base_col = mix(base_col, vec3(0.16, 0.40, 0.18), smoothstep(0.08, 0.32, rain_n) * 0.75);
	} else if (poly_id == 5) {
		// God's Hearth: basalt caldera + vivid prismatic turquoise/amber/vermilion mineral sinter
		vec3 sinter = mix(vec3(0.12, 0.68, 0.66), vec3(0.90, 0.52, 0.14), smoothstep(0.32, 0.70, n_med));
		sinter = mix(sinter, vec3(0.82, 0.22, 0.18), smoothstep(0.66, 0.90, n_fine) * 0.55);
		float crust = smoothstep(0.24, 0.62, n_macro) * (1.0 - smoothstep(4200.0, 6200.0, h));
		base_col = mix(volcanic_basalt * 1.15, sinter, crust * 0.85);
	} else if (poly_id == 4) {
		// Twins Pass: ochre terraced limestone & high alpine scrub
		base_col = mix(vec3(0.56, 0.42, 0.28), vec3(0.18, 0.34, 0.18), wet_f * 0.75);
	} else if (poly_id == 3) {
		// Oidong Valley: benchmark Himalayan emerald cedar-pine slopes & cold slate
		base_col = mix(deep_jade, vec3(0.10, 0.26, 0.16), smoothstep(1600.0, 3800.0, h));
	} else if (poly_id == 7) {
		// High Rift: alpine basalt rim, endemic golden-emerald tundra & glacial slate
		vec3 hr_tundra = mix(vec3(0.14, 0.30, 0.20), vec3(0.46, 0.42, 0.20), smoothstep(0.42, 0.78, n_med));
		base_col = mix(hr_tundra, vec3(0.24, 0.27, 0.34), smoothstep(4200.0, 5600.0, h));
	} else if (poly_id == 2) {
		// Opal Valley: iridescent pearl-lilac moonglass sinter + emerald valley floors
		vec3 opal_sheen = mix(vec3(0.62, 0.76, 0.86), vec3(0.80, 0.64, 0.82), n_med);
		base_col = mix(lush_emerald, opal_sheen, smoothstep(0.36, 0.74, n_macro) * 0.54);
	} else {
		// Xanadu core (poly_id == 1): rich Atitlán emerald-jade slopes
		base_col = mix(lush_emerald, deep_jade, smoothstep(0.25, 0.75, n_macro));
	}

	// 1. Vale & Lake of Erehwon: Atitlán dark-emerald volcanic slopes + pink cherry-blossom shoreline band
	float shore_band = smoothstep(2600.0, 200.0, coast_c) * smoothstep(-40.0, 120.0, coast_c);
	float sakura_f = w_erehwon * shore_band * smoothstep(0.32, 0.72, n_med);
	base_col = mix(base_col, vec3(0.92, 0.54, 0.68), sakura_f * 0.62);
	base_col = mix(base_col, deep_jade * vec3(0.86, 1.06, 1.04), w_erehwon * smoothstep(200.0, 1400.0, h) * 0.55);

	// 2. Mountain Stairstep Terraces (Theodiga, Erehwon lakeside slopes, Opal & Oidong):
	//    True normal-stepped 3D contour treads + sunlit emerald crops + stone/travertine retaining risers!
	float terrace_zone = clamp(w_theodiga * 1.15 + w_erehwon * 0.90 + w_opal * 0.65 + (poly_id == 3 ? 0.65 : 0.0), 0.0, 1.0);
	float terrace_slope = smoothstep(0.03, 0.22, slope) * (1.0 - smoothstep(0.62, 0.88, slope));
	float terrace_mask = terrace_zone * terrace_slope * smoothstep(80.0, 320.0, coast_c) * clamp(terrace_strength, 0.0, 1.4);
	float t_phase = fract(h / 42.0 + n_macro * 0.18);
	float is_riser = smoothstep(0.72, 0.88, t_phase);
	float tread_grad = smoothstep(0.05, 0.70, t_phase);
	vec3 terrace_tread = mix(vec3(0.06, 0.36, 0.12), vec3(0.28, 0.66, 0.20), tread_grad);
	vec3 terrace_riser = mix(vec3(0.16, 0.20, 0.14), vec3(0.46, 0.42, 0.32), 0.55);
	vec3 terrace_col = mix(terrace_tread, terrace_riser, is_riser);
	base_col = mix(base_col, terrace_col, clamp(terrace_mask * 0.88, 0.0, 0.92));
	// Perturb surface normal so sunlight catches every horizontal terrace tread and shades every riser
	if (terrace_mask > 0.01) {
		vec3 flat_up = normalize(mix(wn, vec3(0.0, 1.0, 0.0), 0.72));
		vec3 steep_wall = normalize(vec3(wn.x * 1.65, max(wn.y * 0.35, 0.12), wn.z * 1.65));
		vec3 stepped_n = normalize(mix(flat_up, steep_wall, is_riser));
		wn = normalize(mix(wn, stepped_n, clamp(terrace_mask * 0.75, 0.0, 0.85)));
		NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	}
	float cascade_traver = w_theodiga * smoothstep(0.46, 0.80, n_fine) * smoothstep(0.08, 0.48, slope) * clamp(terrace_strength, 0.2, 1.4);
	base_col = mix(base_col, vec3(0.14, 0.80, 0.76), clamp(cascade_traver * 0.55, 0.0, 0.75));

	// 3. Lake Gihon Basin: scarlet/amber bald-cypress wetlands along shoreline & emerald isletas
	float cypress_f = w_gihon * shore_band * smoothstep(0.30, 0.72, n_med);
	base_col = mix(base_col, vec3(0.76, 0.24, 0.14), cypress_f * 0.68);

	// 4. Steep volcanic cliff rock + KCOAST wet shoreline beach/shingle margin
	float cliff_f = smoothstep(0.26, 0.62, slope);
	base_col = mix(base_col, volcanic_basalt, cliff_f * 0.80);

	// KCOAST shoreline wet rim & sandy-pebble beach transition
	float wet_rim = smoothstep(320.0, 0.0, coast_c);
	base_col = mix(base_col, base_col * 0.58 + vec3(0.06, 0.08, 0.06), wet_rim * 0.65);

	// Snow & rose-gold alpenglow: Atitlán volcanic cones (>1,650 m near Erehwon) & Himalayan/High Rift (>4,600 m)
	float snow_line = mix(4600.0, 1650.0, smoothstep(0.15, 0.65, w_erehwon));
	float snow_f = smoothstep(snow_line, snow_line + 1150.0, h) * (1.0 - smoothstep(0.48, 0.80, slope));
	vec3 alpenglow = mix(snow_col, vec3(1.0, 0.72, 0.68), clamp(alpenglow_strength, 0.0, 1.0) * smoothstep(0.10, 0.85, wn.x * 0.5 + 0.5));
	base_col = mix(base_col, alpenglow, snow_f);

	// The forest field: canopy colour under and around the tree clumps
	float forest_f = 0.0;
	if (has_forest) {
		vec2 fuv = (v_wpos.xz - forest_box.xy) / max(forest_box.zw, vec2(1.0));
		if (fuv.x > 0.0 && fuv.x < 1.0 && fuv.y > 0.0 && fuv.y < 1.0) {
			// a crisp wood edge (the field is soft), mottled at crown scale (n_crown, ~12 m) and stand scale (n_fine)
			float fr = texture(forest_tex, fuv).r;
			forest_f = smoothstep(0.12, 0.42, fr) * (1.0 - snow_f) * (1.0 - cliff_f * 0.6);
			// procedural noise has no mipmaps: each octave fades out as its cells shrink below a pixel or two (no moire)
			vec2 cpos = v_wpos.xz * 0.085;
			float crown_amp = 1.0 - smoothstep(0.25, 0.6, length(fwidth(cpos)));
			float fine_amp = 1.0 - smoothstep(0.25, 0.6, length(fwidth(v_wpos.xz * 0.011)));
			float n_crown = mix(0.5, vnoise(cpos), crown_amp);
			float n_stand = mix(0.5, n_fine, fine_amp);
			vec3 canopy = forest_col * (0.62 + 0.52 * n_crown) * (0.82 + 0.36 * n_stand);
			base_col = mix(base_col, canopy, clamp(forest_f, 0.0, 1.0) * 0.94);
		}
	}

	// World-PBR micro-detail from KGroundLayers Texture2DArray, at each layer's real size: valley floor on open and
	// forest ground, the lake shore's pebbles only within 300 m of water, caldera rock on cliffs, alpine high and under snow
	// (court paving never on wild ground). A second sample at 7.3x the tile breaks the repeat; mipmaps take both to the
	// layer's mean far off
	float rough_val = 0.82;
	if (has_layers) {
		int lay = 0;
		float tile_m = layer_tile_a.x;
		if (cliff_f > 0.42) {
			lay = 4; tile_m = layer_tile_b.y;
		} else if (snow_f > 0.25 || h > snow_line - 900.0) {
			lay = 2; tile_m = layer_tile_a.z;
		} else if (coast_c < 300.0 && forest_f < 0.3) {
			lay = 1; tile_m = layer_tile_a.y;
		}
		vec2 tuv = v_wpos.xz / max(tile_m, 0.25);
		vec3 tex_a = texture(layer_albedo_arr, vec3(tuv, float(lay))).rgb;
		vec3 tex_b = texture(layer_albedo_arr, vec3(tuv * (1.0 / 7.3) + vec2(0.37, 0.61), float(lay))).rgb;
		vec4 tex_nr = texture(layer_nr_arr, vec3(tuv, float(lay)));
		vec3 tex_m = mix(tex_a, tex_b, 0.4);
		base_col = mix(base_col, base_col * (tex_m * 1.55 + 0.22), 0.36);
		// the repacked nr maps: rg normal, b roughness, a luminance detail (terrain.gdshader reads them the same way; this
		// read .a as roughness until 2026-12-04, which made the ground glossy)
		rough_val = mix(0.86, clamp(tex_nr.b, 0.55, 0.98), 0.85);
	}
	rough_val = mix(rough_val, 0.92, forest_f * 0.6);

	// Curvature relief punch + dreamlike saturation + subregion tint
	base_col *= (0.78 + 0.44 * curv);
	base_col = adjust_saturation(base_col, dream_saturation) * subregion_tint;

	// Softly dim terrain outside the 7 Xanadu Sphere polygons
	float out_f = 1.0 - smoothstep(0.15, 0.85, inside_m);
	base_col = mix(base_col, adjust_saturation(base_col, 0.42) * 0.68, out_f * outside_dim);

	ALBEDO = clamp(base_col, vec3(0.015), vec3(0.98));
	// matte ground (2026-12-04): only the swash strip, the last 40 m to the water, is wet and a little glossy, and snow
	// a little smoother; dielectric F0 near 4% (SPECULAR 0.5) at most, lower on vegetation and forest
	float swash = smoothstep(40.0, 0.0, coast_c);
	ROUGHNESS = clamp(rough_val - snow_f * 0.15 - swash * 0.25, 0.5, 0.98);
	METALLIC = 0.0;
	SPECULAR = clamp(mix(0.34, 0.5, max(snow_f, swash * 0.6) + w_opal * 0.15) - forest_f * 0.12, 0.2, 0.5);
}
