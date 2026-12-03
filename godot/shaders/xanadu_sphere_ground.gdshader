shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Combined 6-Polygon Xanadu Sphere World-PBR Ground Shader
// Subregion-aware dreamlike vertical-contrast grading + KGroundLayers Texture2DArray detail
// Live-tunable via [T] Subregion Look & Terrain Tuner in `godot/xanadu_sphere.gd`

uniform sampler2D xs_norm_tex : filter_linear, repeat_disable;
uniform sampler2D xs_climate_tex : filter_linear, repeat_disable;
uniform bool has_xs_maps = false;
uniform vec2 xs_world_span = vec2(1158000.0, 884000.0);

uniform sampler2DArray layer_albedo_arr : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray layer_nr_arr : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_layers = false;

// Live-tunable dreamlike & topographic uniforms
uniform float dream_saturation : hint_range(0.5, 2.0) = 1.22;
uniform float alpenglow_strength : hint_range(0.0, 1.5) = 0.44;
uniform float terrace_strength : hint_range(0.0, 1.5) = 0.58;
uniform float outside_dim : hint_range(0.0, 0.85) = 0.32;
uniform vec3 subregion_tint = vec3(1.0, 1.0, 1.0);

// World XZ centers of key aesthetic subregions (in scene local meters)
uniform vec2 erehwon_xz = vec2(204000.0, 460000.0);
uniform vec2 theodiga_xz = vec2(302000.0, 548000.0);
uniform vec2 gihon_xz = vec2(360000.0, 624000.0);
uniform vec2 opal_xz = vec2(436000.0, 396000.0);
uniform vec2 godshearth_xz = vec2(780000.0, 304000.0);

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

	// Smooth world normal & curvature from baked raster
	vec3 wn = normalize(v_wnrm);
	float curv = 0.5;
	float rain_n = 0.35;
	float temp_n = 0.50;
	int poly_id = 1;
	float inside_m = 1.0;

	if (has_xs_maps) {
		vec4 ns = texture(xs_norm_tex, map_uv);
		vec3 rn = normalize(ns.rgb * 2.0 - 1.0);
		wn = normalize(mix(wn, rn, 0.72));
		curv = ns.a;
		vec4 cl = texture(xs_climate_tex, map_uv);
		rain_n = cl.r;
		temp_n = cl.g;
		poly_id = int(round(cl.b * 8.0));
		inside_m = cl.a;
	}

	float h = v_wpos.y;
	float slope = clamp(1.0 - wn.y, 0.0, 1.0);
	float n_macro = vnoise(v_wpos.xz * 0.00018);
	float n_med = vnoise(v_wpos.xz * 0.0014);
	float n_fine = vnoise(v_wpos.xz * 0.012);

	// Subregion radial weights (in meters)
	float w_erehwon = exp(-dot(v_wpos.xz - erehwon_xz, v_wpos.xz - erehwon_xz) / (135000.0 * 135000.0));
	float w_theodiga = exp(-dot(v_wpos.xz - theodiga_xz, v_wpos.xz - theodiga_xz) / (78000.0 * 78000.0));
	float w_gihon = exp(-dot(v_wpos.xz - gihon_xz, v_wpos.xz - gihon_xz) / (115000.0 * 115000.0));
	float w_opal = exp(-dot(v_wpos.xz - opal_xz, v_wpos.xz - opal_xz) / (110000.0 * 110000.0));
	float w_hearth = exp(-dot(v_wpos.xz - godshearth_xz, v_wpos.xz - godshearth_xz) / (105000.0 * 105000.0));

	// Base elevation-climate palette
	vec3 low_lush = mix(vec3(0.18, 0.36, 0.16), vec3(0.32, 0.44, 0.19), n_macro);
	vec3 arid_ochre = mix(vec3(0.66, 0.48, 0.30), vec3(0.78, 0.65, 0.46), n_med);
	vec3 highland_pine = mix(vec3(0.13, 0.28, 0.17), vec3(0.22, 0.35, 0.22), n_macro);
	vec3 alpine_slate = mix(vec3(0.30, 0.32, 0.38), vec3(0.42, 0.40, 0.46), n_med);
	vec3 snow_col = vec3(0.92, 0.94, 0.98);

	float wet_f = smoothstep(0.14, 0.48, rain_n);
	vec3 base_col = mix(arid_ochre, low_lush, wet_f);

	// Polygon-specific biome signatures
	if (poly_id == 6) {
		// The Catch: warm desert reg, ochre dunes & alkali flats
		base_col = mix(vec3(0.72, 0.56, 0.36), vec3(0.84, 0.78, 0.66), smoothstep(0.35, 0.75, n_macro) * (1.0 - wet_f));
		base_col = mix(base_col, vec3(0.22, 0.42, 0.20), smoothstep(0.45, 0.80, rain_n) * 0.7);
	} else if (poly_id == 5) {
		// God's Hearth: volcanic basalt + prismatic turquoise/amber/vermilion mineral sinter
		vec3 sinter = mix(vec3(0.18, 0.64, 0.62), vec3(0.86, 0.52, 0.18), smoothstep(0.35, 0.72, n_med));
		sinter = mix(sinter, vec3(0.76, 0.24, 0.18), smoothstep(0.68, 0.92, n_fine) * 0.45);
		float hearth_crust = smoothstep(0.28, 0.65, n_macro) * (1.0 - smoothstep(3200.0, 5600.0, h));
		base_col = mix(vec3(0.36, 0.32, 0.30), sinter, hearth_crust * 0.78);
	} else if (poly_id == 4) {
		// Twins Pass: terraced ochre limestone & alpine scrub
		base_col = mix(vec3(0.62, 0.47, 0.32), vec3(0.26, 0.38, 0.22), wet_f * 0.72);
	} else if (poly_id == 3) {
		// Oidong Valley: emerald canyon & Himalayan cedar-pine ridges
		base_col = mix(vec3(0.20, 0.38, 0.21), vec3(0.15, 0.28, 0.20), smoothstep(1400.0, 3800.0, h));
	} else if (poly_id == 2) {
		// Opal Valley: moonglass sinter + lilac-ivory limestone + emerald meadows
		vec3 opal_sheen = mix(vec3(0.68, 0.78, 0.84), vec3(0.82, 0.68, 0.78), n_med);
		base_col = mix(low_lush, opal_sheen, smoothstep(0.38, 0.78, n_macro) * 0.48);
	}

	// Dreamlike Xanadu subregion accents (Erehwon, Theodiga, Gihon, Opal, God's Hearth)
	// 1. Erehwon: Atitlan indigo-emerald slopes + cherry-blossom sakura riparian ribbons
	float sakura_band = w_erehwon * smoothstep(2600.0, 3100.0, h) * (1.0 - smoothstep(3600.0, 4200.0, h)) * smoothstep(0.45, 0.78, n_med);
	base_col = mix(base_col, vec3(0.88, 0.56, 0.68), sakura_band * 0.55);
	base_col = mix(base_col, base_col * vec3(0.92, 0.96, 1.12), w_erehwon * 0.35);

	// 2. Theodiga: emerald mountain stairstep terraces & turquoise travertine cascades
	float terrace_wave = abs(fract(h * 0.012 + n_macro * 0.35) - 0.5) * 2.0;
	float terrace_mask = w_theodiga * smoothstep(0.05, 0.42, slope) * (1.0 - smoothstep(0.55, 0.82, slope));
	vec3 terrace_emerald = mix(vec3(0.12, 0.42, 0.16), vec3(0.28, 0.58, 0.22), terrace_wave);
	base_col = mix(base_col, terrace_emerald, terrace_mask * clamp(terrace_strength, 0.0, 1.0) * 0.75);
	float cascade_traver = w_theodiga * smoothstep(0.52, 0.85, n_fine) * smoothstep(0.12, 0.45, slope);
	base_col = mix(base_col, vec3(0.24, 0.74, 0.70), cascade_traver * 0.38);

	// 3. Lake Gihon Basin: scarlet/amber bald-cypress wetlands & volcanic isletas
	float cypress_band = w_gihon * (1.0 - smoothstep(1400.0, 2600.0, h)) * smoothstep(0.40, 0.75, n_med);
	base_col = mix(base_col, vec3(0.68, 0.26, 0.16), cypress_band * 0.52);

	// 4. Opal & God's Hearth subtle mineral luminescence
	base_col = mix(base_col, vec3(0.76, 0.84, 0.90), w_opal * smoothstep(0.55, 0.85, n_fine) * 0.25);
	base_col = mix(base_col, vec3(0.22, 0.76, 0.72), w_hearth * smoothstep(0.58, 0.88, n_fine) * 0.30);

	// Elevation transitions: forest -> alpine slate -> snow with rose-gold alpenglow
	base_col = mix(base_col, highland_pine, smoothstep(2200.0, 3600.0, h) * wet_f * 0.55);
	base_col = mix(base_col, alpine_slate, smoothstep(3800.0, 5600.0, h) * 0.78);
	float cliff_f = smoothstep(0.32, 0.68, slope);
	vec3 cliff_col = mix(vec3(0.32, 0.28, 0.26), vec3(0.42, 0.38, 0.44), smoothstep(2500.0, 6000.0, h));
	base_col = mix(base_col, cliff_col, cliff_f * 0.82);

	float snow_f = smoothstep(5400.0, 7400.0, h) * (1.0 - smoothstep(0.45, 0.78, slope));
	vec3 alpenglow = mix(snow_col, vec3(1.0, 0.76, 0.72), clamp(alpenglow_strength, 0.0, 1.0) * smoothstep(0.15, 0.85, wn.x * 0.5 + 0.5));
	base_col = mix(base_col, alpenglow, snow_f);

	// World-PBR micro-detail from KGroundLayers Texture2DArray (6 layers)
	float rough_val = 0.86;
	if (has_layers) {
		vec2 tuv = v_wpos.xz * 0.0045;
		int lay = 0;
		if (snow_f > 0.45) {
			lay = 5;
		} else if (cliff_f > 0.45) {
			lay = 2;
		} else if (poly_id == 6 || wet_f < 0.22) {
			lay = 0;
		} else if (wet_f > 0.42) {
			lay = 1;
		} else {
			lay = 3;
		}
		vec3 tex_a = texture(layer_albedo_arr, vec3(tuv, float(lay))).rgb;
		vec4 tex_nr = texture(layer_nr_arr, vec3(tuv, float(lay)));
		base_col = mix(base_col, base_col * (tex_a * 1.45 + 0.25), 0.42);
		rough_val = mix(0.86, clamp(tex_nr.a, 0.35, 0.98), 0.55);
	}

	// Curvature ridge/valley contrast + dreamlike saturation + subregion tint
	base_col *= (0.86 + 0.28 * curv);
	base_col = adjust_saturation(base_col, dream_saturation) * subregion_tint;

	// Softly dim terrain outside the 6 Xanadu Sphere polygons so the sphere reads clearly
	float out_f = 1.0 - smoothstep(0.15, 0.85, inside_m);
	base_col = mix(base_col, adjust_saturation(base_col, 0.45) * 0.72, out_f * outside_dim);

	ALBEDO = clamp(base_col, vec3(0.02), vec3(0.98));
	ROUGHNESS = clamp(rough_val - snow_f * 0.22, 0.28, 0.96);
	METALLIC = 0.0;
	SPECULAR = mix(0.32, 0.58, snow_f + w_opal * 0.22);
}
