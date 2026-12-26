// Physical Scalloped Glacier-Ice, Snow-Cornice & Subglacial Meltwater-Vault Shader (`godot/shaders/ov_glacier_ice.gdshader`).
// Separates sweeping calved exterior serac fracture planes & compressed firn-to-sapphire strata (`UV2.y < 0.35`)
// from deep Beer-Lambert midnight-sapphire & electric-cyan spoon-cupped ablation scallops (`UV2.y > 0.10`) inside
// the walkable subglacial meltwater tunnel and tumbled calved blue-ice blocks, with gated 8-tap analytic Voronoi.
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/kcolour.gdshaderinc"

uniform sampler2D ice_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ice_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ice_rough_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_ice_tex = false;
uniform bool has_snow_tex = false;

uniform vec3 snow_tint = vec3(0.80, 0.84, 0.90);
uniform float scallop_strength = 1.0;
uniform float transmission_gain = 1.0;

varying vec3 v_wp;
varying vec3 v_wn;
varying vec4 v_col;
varying vec2 v_uv2;

vec3 gi_hash3(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.xxy + p.yxx) * p.zyx);
}

// Fast 8-tap (2x2x2) 3D Voronoi returning vec2(d1, d2) AND exact analytic concave spoon-cup gradient `out_rmin`
vec2 gi_voronoi3_fast(vec3 x, out vec3 out_rmin) {
	vec3 base = floor(x - 0.5);
	float d1 = 8.0;
	float d2 = 8.0;
	vec3 best_r = vec3(0.0);
	for (int k = 0; k <= 1; k++) {
		for (int j = 0; j <= 1; j++) {
			for (int i = 0; i <= 1; i++) {
				vec3 cell = base + vec3(float(i), float(j), float(k));
				vec3 seed = cell + 0.16 + 0.68 * gi_hash3(cell);
				vec3 r = seed - x;
				float d = dot(r, r);
				if (d < d1) {
					d2 = d1;
					d1 = d;
					best_r = r;
				} else if (d < d2) {
					d2 = d;
				}
			}
		}
	}
	out_rmin = best_r;
	return vec2(sqrt(d1), sqrt(d2));
}

// value noise (0..1), quintic
float gi_noise(vec3 x) {
	vec3 i = floor(x), f = x - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = mix(mix(gi_hash3(i).x, gi_hash3(i + vec3(1.0, 0.0, 0.0)).x, f.x), mix(gi_hash3(i + vec3(0.0, 1.0, 0.0)).x, gi_hash3(i + vec3(1.0, 1.0, 0.0)).x, f.x), f.y);
	float b = mix(mix(gi_hash3(i + vec3(0.0, 0.0, 1.0)).x, gi_hash3(i + vec3(1.0, 0.0, 1.0)).x, f.x), mix(gi_hash3(i + vec3(0.0, 1.0, 1.0)).x, gi_hash3(i + vec3(1.0)).x, f.x), f.y);
	return mix(a, b, f.z);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_col = COLOR;
	v_uv2 = UV2;
}

void fragment() {
	vec3 wn = normalize(v_wn);
	if (!FRONT_FACING) {
		wn = -wn;
	}
	float dist = length(v_wp - CAMERA_POSITION_WORLD);
	float detail_fade = 1.0 - smoothstep(65.0, 250.0, dist);

	float interior = clamp(v_uv2.y, 0.0, 1.0);
	float sky_tr = clamp(v_uv2.x, 0.0, 1.0);
	float depth_k = clamp(v_col.g, 0.0, 1.0);
	float debris_w = clamp(v_col.b, 0.0, 1.0);

	// 1. Organic snow/firn mantle mask: upper glacier plateau, overhanging cornice, rime ledges & lateral snowbanks
	// (it lies in drifts longer than high, each its own. By two sines it lay on the snout's face in a lattice of lozenges, all of a size)
	vec3 rq = vec3(v_wp.x * 0.15, v_wp.y * 0.46, v_wp.z * 0.15);
	float rime_n = 0.5 + 1.2 * (gi_noise(rq + 7.3) - 0.5);
	if (dist < 260.0) {
		rime_n += 0.62 * (gi_noise(rq * 3.1 + 19.7) - 0.5) + 0.30 * (gi_noise(rq * 9.7 + 3.1) - 0.5) * detail_fade;
	}
	rime_n = clamp(rime_n, 0.0, 1.0);
	float shelf_snow = (1.0 - interior) * smoothstep(0.54, 0.84, wn.y) * smoothstep(0.32, 0.70, rime_n) * 0.80;
	float snow_m = clamp(max(v_col.r + (rime_n - 0.50) * 0.30 * (1.0 - abs(v_col.r * 2.0 - 1.0)), shelf_snow), 0.0, 1.0);
	snow_m = smoothstep(0.26, 0.74, snow_m);

	// 2. Dominant-axis planar PBR micro-detail (`ice.clear` & `ice.glacier`) — sampled unconditionally before any branch
	vec3 aw = abs(wn);
	vec2 uv_ice = (aw.x > aw.y && aw.x > aw.z ? v_wp.zy : (aw.y > aw.z ? v_wp.xz : v_wp.xy)) * 0.135;
	vec2 uv_snow = v_wp.xz * 0.17;

	vec3 ice_tex_c = vec3(0.80, 0.90, 0.97);
	float ice_rgh_t = 0.18;
	vec2 inrm_raw = vec2(0.0);
	if (has_ice_tex) {
		ice_tex_c = k_tex(texture(ice_albedo_tex, uv_ice).rgb);
		ice_rgh_t = texture(ice_rough_tex, uv_ice).r;
		inrm_raw = texture(ice_normal_tex, uv_ice * 1.6).rg * 2.0 - 1.0;
	}
	vec3 snow_tex_c = snow_tint;
	vec2 snrm_raw = vec2(0.0);
	if (has_snow_tex) {
		vec3 stx = k_tex(texture(snow_albedo_tex, uv_snow).rgb);
		snow_tex_c = mix(snow_tint, stx * 1.04, 0.42);
		snrm_raw = texture(snow_normal_tex, uv_snow * 1.4).rg * 2.0 - 1.0;
	}

	// 3. Glacial Firn-to-Sapphire Stratification (matched in world-space to `biome_testbed_ground.gdshader`!)
	float firn_band = 0.5 + 0.34 * sin(v_wp.y * 0.36 + v_wp.x * 0.04 + sin(v_wp.z * 0.035) * 1.4)
		+ 0.16 * sin(v_wp.y * 1.15 - v_wp.z * 0.09);
	float strata_y = v_wp.y * 0.24 + v_wp.x * 0.038 + sin(v_wp.z * 0.03) * 0.9;
	float flow_vein = 0.5 + 0.5 * sin(v_wp.y * 1.85 + v_wp.x * 0.28 + sin(v_wp.z * 0.24 + v_wp.y * 0.42) * 1.8);

	// 4. Exterior sweeping calved serac facets vs Interior glossy spoon-cupped 3D Voronoi ablation scallops (gated off snow!)
	float cup = 0.58;
	float ridge = 0.0;
	if (snow_m < 0.88 && detail_fade > 0.01) {
		if (interior > 0.08) {
			// Inside cave vault & calved ice blocks: broad flow-elongated spoon-cupped ablation dishes modulated by glacial strata
			vec3 q_sc = vec3(v_wp.x * 0.36, v_wp.y * 0.66, v_wp.z * 0.52);
			vec3 warp = vec3(
				sin(v_wp.y * 0.55 + v_wp.z * 0.36),
				cos(v_wp.x * 0.44 - v_wp.z * 0.50),
				sin(v_wp.x * 0.52 + v_wp.y * 0.42)
			) * 0.26;
			vec3 r1_v;
			vec2 v1 = gi_voronoi3_fast(q_sc + warp, r1_v);
			cup = clamp(v1.x * v1.x * 1.18, 0.0, 1.0);
			// Thin sharp glassy cusp only right along scallop crests (NO thick chalky white borders!)
			ridge = 1.0 - smoothstep(0.0, 0.11, v1.y - v1.x);
			vec3 sc_grad = -r1_v * vec3(0.36, 0.66, 0.52) * 1.95;
			if (dist < 44.0 && interior > 0.45) {
				vec3 r2_v;
				vec2 v2 = gi_voronoi3_fast(q_sc * 2.35 - warp * 1.15 + vec3(4.7, 1.9, 8.3), r2_v);
				cup = mix(cup, clamp(v2.x * v2.x * 1.15, 0.0, 1.0), 0.26);
				ridge = clamp(ridge * 0.76 + (1.0 - smoothstep(0.0, 0.13, v2.y - v2.x)) * 0.32, 0.0, 1.0);
				sc_grad += -r2_v * vec3(0.36, 0.66, 0.52) * 0.88;
			}
			float strata_mod = 0.58 + 0.42 * smoothstep(0.20, 0.80, firn_band);
			float sc_amp = scallop_strength * strata_mod * (1.0 - snow_m) * smoothstep(0.06, 0.45, interior) * detail_fade;
			sc_grad -= wn * dot(sc_grad, wn);
			wn = normalize(wn - sc_grad * (0.96 * sc_amp));
		} else if (dist < 145.0) {
			// Exterior calved glacier cliff: broad vertical/diagonal serac fracture planes matching heightmap glacier cliff
			vec3 q_cl = vec3(v_wp.x * 0.20, v_wp.y * 0.12, v_wp.z * 0.22) + vec3(sin(v_wp.y * 0.20), cos(v_wp.z * 0.16), 0.0) * 0.28;
			vec3 r_cl;
			vec2 vc = gi_voronoi3_fast(q_cl, r_cl);
			cup = clamp(0.40 + vc.x * 0.60, 0.0, 1.0);
			ridge = (1.0 - smoothstep(0.0, 0.12, vc.y - vc.x)) * 0.30;
			vec3 cl_grad = -r_cl * vec3(0.20, 0.12, 0.22) * 1.05;
			cl_grad -= wn * dot(cl_grad, wn);
			wn = normalize(wn - cl_grad * (0.42 * (1.0 - snow_m) * detail_fade));
		}
	}

	vec2 inrm = inrm_raw * (0.34 * (1.0 - snow_m) * detail_fade);
	wn = normalize(wn + vec3(inrm.x, inrm.y, -inrm.x * 0.5));
	vec2 snrm = snrm_raw * (0.26 * snow_m * detail_fade);
	wn = normalize(wn + vec3(snrm.x, 0.0, snrm.y));

	// 5. Deep Physical Beer-Lambert Absorption (pure glacier cyan-to-cobalt inside, frosted cerulean outside)
	float crack = smoothstep(0.93, 0.992, abs(sin(v_wp.x * 0.78 + cos(v_wp.y * 1.08 + v_wp.z * 0.72) * 1.8)));
	float steep_ext = 1.0 - clamp(wn.y, 0.0, 1.0);

	// Exterior matches `biome_testbed_ground.gdshader` (`gl_upper` / `gl_basal` + frosty rock-grain desaturation) seamlessly across the cliff weld!
	vec3 gl_upper = vec3(0.36, 0.66, 0.86);
	vec3 gl_basal = vec3(0.045, 0.22, 0.46);
	vec3 ice_ext = mix(gl_upper, gl_basal, clamp(smoothstep(0.22, 0.84, steep_ext) * (0.58 + 0.42 * (1.0 - firn_band)), 0.0, 1.0));
	ice_ext = mix(ice_ext, vec3(dot(ice_ext, vec3(0.3333))) * vec3(0.95, 1.01, 1.07), 0.36);

	// Interior vault & freshly calved blue-ice blocks: zero chalky lavender/red — pure translucent electric cyan to midnight cobalt!
	float int_tau = clamp(1.38 + depth_k * 1.75 + (0.52 - cup) * 0.42 - ridge * 0.26 * (0.45 + 0.55 * sky_tr) + (0.5 - flow_vein) * 0.28, 0.42, 3.60);
	vec3 beer = exp(-int_tau * vec3(4.35, 0.98, 0.18));
	vec3 int_cyan = vec3(0.024, 0.58, 0.96);
	vec3 int_sapphire = vec3(0.002, 0.022, 0.128);
	vec3 ice_int = mix(int_sapphire, int_cyan, beer);
	// Translucent sky-lit crystal edge highlight only where daylight penetrates thin arch/oculus cusps
	ice_int = mix(ice_int, vec3(0.14, 0.76, 0.99), ridge * sky_tr * 0.28);

	vec3 ice_col = mix(ice_ext, ice_int, smoothstep(0.04, 0.52, interior));

	float tex_luma = clamp(dot(ice_tex_c, vec3(0.3333)) / 0.55, 0.76, 1.22);
	ice_col *= mix(1.0, tex_luma, mix(0.46, 0.24, interior));
	ice_col = mix(ice_col, vec3(0.16, 0.66, 0.94), crack * smoothstep(0.15, 0.65, interior) * (1.0 - depth_k * 0.45) * 0.22);

	float silt_streak = smoothstep(0.72, 0.93, sin(strata_y * 3.8 + ice_rgh_t * 2.4) * 0.5 + 0.5) * debris_w * (1.0 - snow_m);
	ice_col = mix(ice_col, vec3(0.048, 0.050, 0.054), silt_streak * 0.76);

	vec3 final_alb = mix(ice_col, snow_tex_c, snow_m);

	// 6. Subsurface Sky & Portal / Crevasse-Oculus Daylight Transmittance
	vec3 view_dir = normalize(CAMERA_POSITION_WORLD - v_wp);
	float fres = pow(1.0 - clamp(dot(wn, view_dir), 0.0, 1.0), 2.8);
	float cusp_glow = exp(-int_tau * 0.82) * (0.34 + 0.66 * ridge);
	vec3 sss_col = mix(vec3(0.004, 0.08, 0.34), vec3(0.03, 0.54, 0.92), clamp(cusp_glow * 1.45 + fres * 0.38, 0.0, 1.0));
	vec3 transmitted = sss_col * sky_tr * (0.14 + 0.86 * interior) * (0.26 + 0.76 * cusp_glow + 0.36 * fres) * (1.0 - snow_m * 0.96) * (1.0 - silt_streak) * transmission_gain;

	float base_ice_rgh = mix(0.34, 0.038, smoothstep(0.05, 0.55, interior));
	float ice_rough = clamp(base_ice_rgh + mix(0.11, 0.045, interior) * ice_rgh_t + 0.035 * (1.0 - ridge) + 0.36 * silt_streak, 0.035, 0.54);
	float final_rough = mix(ice_rough, 0.85, snow_m);
	float final_spec = mix(mix(0.50, 0.82, interior), 0.22, snow_m);

	ALBEDO = k_albedo(clamp(final_alb, vec3(0.0), vec3(1.5)));
	EMISSION = clamp(transmitted, vec3(0.0), vec3(0.72));
	ROUGHNESS = final_rough;
	SPECULAR = final_spec;
	METALLIC = 0.0;
	AO = mix(clamp(0.70 + 0.30 * cup, 0.62, 1.0), 1.0, snow_m);
	AO_LIGHT_AFFECT = 0.58;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
}
