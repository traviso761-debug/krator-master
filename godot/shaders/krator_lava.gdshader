// Canonical Krator Dual-Voronoi Crust-and-Melt & KLava Bingham Lava Shader
// (`godot/shaders/krator_lava.gdshader`).
//
// Elevates `core/atmos/fx/89-atmos-fx-lava.js` (`ATMOS.lavaGLSL`) and `core/terrain/host/46-core-lava-draw.js`
// (`KLAVA.surface`) to native Godot 4.7.2 Forward+ PBR + HDR Planckian blackbody emission:
//   - Exact `lowbias32` integer hash (`lava_hash_u`) — identical bit sequence across JS/WebGL2 & Godot SPIR-V.
//   - 2-octave domain-warped ~52.6 m Voronoi crust `plates` + ~9.1 m riding tilted specular `facets`,
//     glowing plate cracks, facet seams, translucent hot thin crust facets, and periodic plate overturns.
//   - Optional 1K PBR basalt crust albedo, normal, and roughness maps (`ground.lava.crust` / `ground.lava.aa`).
//   - Physically grounded Planckian blackbody incandescence ramp (650 C dull dark cherry -> 880 C deep molten
//     orange-red -> 1050 C bright amber-orange -> 1180 C yellow-white core; strictly zero neon magenta/pink).
//   - Three surface modes in one shader:
//       mode == 0 : Convective Lava Lake / Sump (3-wave vertex `lava_heave` + up to 4 `vent_domes`,
//                   overturning plates, convective churn, `COLOR.g` shore edge-cooling collar)
//       mode == 1 : Channeled Pyroduct / Lavafall Stream (`UV.x` across 0..1, `UV.y` along stream in metres,
//                   parabolic center-faster shear velocity `1.0 - 0.55 * pow(abs(UV.x - 0.5) * 2.0, 2.0)`,
//                   torn incandescent shear zones near `abs(UV.x - 0.5) ~ 0.34`, cooled clinker levees `> 0.42`)
//       mode == 2 : `KLava` Bingham Cellular-Automaton Lobe (`COLOR.r` = `sim.heat(k)` 0..1,
//                   `COLOR.g` = `show` with `discard` when `< 0.35`, `COLOR.b` = normalized flow thickness,
//                   `COLOR.a` = top vs front-skirt cooling; narrows cracks & thickens ropy/a'a crust as heat cools)
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/kcolour.gdshaderinc"

uniform int mode = 0;
uniform vec2 anchor_xz = vec2(0.0, 0.0);
uniform vec2 flow_vel = vec2(0.0, 0.0);
uniform float channel_width : hint_range(0.5, 160.0) = 10.0;
uniform float flow_speed : hint_range(0.0, 12.0) = 1.1;

uniform float scale_factor : hint_range(0.02, 4.0) = 1.0;
uniform float crack_scale : hint_range(0.1, 5.0) = 1.0;
uniform float heat_scale : hint_range(0.05, 4.0) = 1.0;
uniform float temp_bias : hint_range(-0.55, 0.40) = 0.0;
uniform float erupt_k : hint_range(0.0, 1.0) = 0.15;
uniform float night_k : hint_range(0.0, 1.0) = 0.0;

uniform float swell_amp : hint_range(0.0, 3.0) = 1.0;
uniform vec4 vent_domes[4];

uniform float emission_energy : hint_range(0.0, 10.0) = 1.0;
uniform float day_gain : hint_range(0.5, 8.0) = 2.65;
uniform float night_gain : hint_range(1.0, 12.0) = 4.75;
uniform float shimmer_amp : hint_range(0.0, 0.5) = 0.14;
uniform float time_scale : hint_range(0.0, 4.0) = 1.0;
uniform float time_offset = 0.0;

uniform sampler2D crust_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D crust_normal_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D crust_rough_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_crust_albedo = false;
uniform bool has_crust_normal = false;
uniform bool has_crust_rough = false;
uniform float crust_uv_scale : hint_range(0.01, 1.0) = 0.11;
uniform float normal_strength : hint_range(0.0, 2.5) = 0.85;

varying vec3 v_wp;
varying vec3 v_wn;
varying vec4 v_col;
varying vec2 v_uv0;
varying float v_dome_boost;

vec3 kl_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-6 ? v * inversesqrt(l2) : fb;
}

// Exact canonical `lowbias32` 2D integer hash (`core/atmos/fx/89-atmos-fx-lava.js`)
uint lava_hash_u(uvec2 c) {
	uint h = (c.x * 1597334677u) ^ (c.y * 3812015801u);
	h ^= h >> 16u;
	h *= 2146121005u;
	h ^= h >> 15u;
	h *= 2221713035u;
	h ^= h >> 16u;
	return h;
}

vec2 lava_h2(vec2 p) {
	uint h = lava_hash_u(uvec2(ivec2(floor(p)) + ivec2(1048576)));
	return vec2(float(h & 65535u), float(h >> 16u)) / 65535.0;
}

float lava_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 q = p - i;
	q = q * q * (3.0 - 2.0 * q);
	return mix(
		mix(lava_h2(i).x, lava_h2(i + vec2(1.0, 0.0)).x, q.x),
		mix(lava_h2(i + vec2(0.0, 1.0)).x, lava_h2(i + vec2(1.0, 1.0)).x, q.x),
		q.y
	);
}

// 2-octave domain warp so crust plates and facets tear organically rather than along ruled lines
vec2 lava_warp(vec2 p) {
	return vec2(
		lava_vn(p * 0.09) + 0.5 * lava_vn(p * 0.31 + 7.0),
		lava_vn(p * 0.09 + 3.1) + 0.5 * lava_vn(p * 0.31 + 11.0)
	) - 0.75;
}

// Moving 3x3 Voronoi returning vec3(F1, F2, F2 - F1) and cell id (`0.3` jitter keeps F2 exact in 3x3)
vec3 lava_vor(vec2 p, float tm, out vec2 cell_id) {
	vec2 c = floor(p);
	vec2 q = p - c;
	float f1 = 8.0;
	float f2 = 8.0;
	cell_id = vec2(0.0);
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 o = lava_h2(c + g);
			o = 0.5 + 0.3 * sin(tm + 6.2831853 * o);
			vec2 r = g + o - q;
			float d = dot(r, r);
			if (d < f1) {
				f2 = f1;
				f1 = d;
				cell_id = c + g;
			} else if (d < f2) {
				f2 = d;
			}
		}
	}
	float s1 = sqrt(f1);
	float s2 = sqrt(f2);
	return vec3(s1, s2, s2 - s1);
}

// 3-wave convective lake swell (`ATMOS.PRESETS.lava.swell = [1.3, 0.7, 0.35]`) + up to 4 eruptive vent domes
float lava_heave(vec2 p, float tm, out float dome_k_out) {
	float h = 0.0;
	if (swell_amp > 0.001) {
		h += swell_amp * (
			1.30 * sin(p.x * 0.011 + tm * 0.21) * sin(p.y * 0.013 - tm * 0.17) +
			0.70 * sin((p.x + p.y) * 0.027 + tm * 0.45) +
			0.35 * sin(p.x * 0.061 - p.y * 0.047 + tm * 0.80)
		);
	}
	float db = 0.0;
	for (int i = 0; i < 4; i++) {
		float v_str = vent_domes[i].z;
		if (v_str > 0.001) {
			float v_rad = max(vent_domes[i].w, 3.5);
			vec2 d = p - vent_domes[i].xy;
			float g = exp(-dot(d, d) / (v_rad * v_rad));
			float amp = v_str * (0.28 + 0.72 * erupt_k);
			h += amp * (2.8 + 1.15 * sin(tm * 3.0 + float(i) * 1.57)) * g;
			db = max(db, g * v_str);
		}
	}
	dome_k_out = clamp(db, 0.0, 1.0);
	return h;
}

// Physically grounded Planckian blackbody incandescence ramp (580 C -> 650 C -> 880 C -> 1050 C -> 1180 C).
// Strictly monotonic R >= G >= B everywhere — zero magenta/pink hues under AgX or ACES tonemapping.
vec3 planck_blackbody_lava(float t_in) {
	float t = clamp(t_in, 0.0, 1.0);
	vec3 c_580  = vec3(0.045, 0.002, 0.0002); // ~580 C threshold incandescence
	vec3 c_650  = vec3(0.320, 0.025, 0.0030); //  650 C dull dark cherry
	vec3 c_880  = vec3(1.000, 0.220, 0.0200); //  880 C deep molten orange-red
	vec3 c_1050 = vec3(1.000, 0.580, 0.1000); // 1050 C bright amber-orange
	vec3 c_1180 = vec3(1.000, 0.900, 0.5200); // 1180 C yellow-white core
	if (t < 0.22) {
		return mix(c_580, c_650, smoothstep(0.0, 0.22, t));
	} else if (t < 0.52) {
		return mix(c_650, c_880, (t - 0.22) / 0.30);
	} else if (t < 0.78) {
		return mix(c_880, c_1050, (t - 0.52) / 0.26);
	}
	return mix(c_1050, c_1180, (t - 0.78) / 0.22);
}

void vertex() {
	float tm = TIME * time_scale + time_offset;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 wn = kl_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
	float dome_b = 0.0;

	if (mode == 0) {
		// Shore edge-cooling factor in `COLOR.g` (1.0 in open lake, 0.0 pinned tightly at shore margin)
		float shore_w = clamp(COLOR.g, 0.0, 1.0);
		float e = 1.8;
		float d_unused = 0.0;
		float h0 = lava_heave(wp.xz, tm, dome_b);
		if (shore_w > 0.001 && (swell_amp > 0.001 || dome_b > 0.001)) {
			float hxm = lava_heave(wp.xz - vec2(e, 0.0), tm, d_unused);
			float hxp = lava_heave(wp.xz + vec2(e, 0.0), tm, d_unused);
			float hzm = lava_heave(wp.xz - vec2(0.0, e), tm, d_unused);
			float hzp = lava_heave(wp.xz + vec2(0.0, e), tm, d_unused);
			float dh = h0 * shore_w;
			wp.y += dh;
			VERTEX += inverse(mat3(MODEL_MATRIX)) * vec3(0.0, dh, 0.0);
			vec3 swell_n = kl_safe_n(vec3((hxm - hxp) * shore_w, 2.0 * e, (hzm - hzp) * shore_w), vec3(0.0, 1.0, 0.0));
			wn = kl_safe_n(mix(wn, swell_n, 0.78 * shore_w), wn);
			NORMAL = kl_safe_n(inverse(transpose(mat3(MODEL_MATRIX))) * wn, NORMAL);
		}
	}

	v_wp = wp;
	v_wn = wn;
	v_col = COLOR;
	v_uv0 = UV;
	v_dome_boost = dome_b;
}

void fragment() {
	// Mode 2 (`KLava` Bingham lobe): per-vertex `COLOR.g` carries `show` (`discard` below 0.35)
	if (mode == 2 && v_col.g < 0.35) {
		discard;
	}

	float tm = TIME * time_scale + time_offset;
	vec3 wn = kl_safe_n(FRONT_FACING ? v_wn : -v_wn, vec3(0.0, 1.0, 0.0));

	// Per-mode local pattern coordinates, shear tear, levee cooling, and local thermal state
	float sc = max(scale_factor, 0.02);
	float pl_cell = 52.6 * sc;
	float fa_cell = 9.1 * sc;
	float pl_warp = 8.0 * sc;
	float fa_warp = 2.2 * sc;

	float local_heat = clamp(heat_scale, 0.05, 4.0);
	float local_erupt = clamp(erupt_k, 0.0, 1.0);
	float local_crack_k = crack_scale;
	float shore_cool = 0.0;
	float shear_tear = 0.0;
	float levee_cool = 0.0;
	float ropy_fold = 0.0;
	vec2 lp = v_wp.xz - anchor_xz;
	vec2 advect = vec2(0.0);

	if (mode == 0) {
		// Convective Lava Lake / Sump: `COLOR.g` cools & thickens crust collar near the pit wall / shore
		float edge_open = clamp(v_col.g, 0.0, 1.0);
		shore_cool = 1.0 - smoothstep(0.04, 0.34, edge_open);
		local_erupt = clamp(local_erupt + v_dome_boost * 0.58, 0.0, 1.0);
		local_crack_k *= mix(1.0, 0.32, shore_cool);
		local_heat *= mix(1.0, 0.28, shore_cool) * (1.0 + 0.30 * v_dome_boost);
		advect = flow_vel * tm / pl_cell;

	} else if (mode == 1) {
		// Channeled Pyroduct / Lavafall Stream:
		// `UV.x` across 0..1, `UV.y` along stream in metres, festooned parabolic center-faster bow-wave advection
		// (bounded parabolic bow lag prevents unbounded longitudinal pinstripe stretching at large `TIME`!)
		float u_off = abs(v_uv0.x - 0.5);
		float across_norm = u_off * 2.0;
		float w_m = max(channel_width, 0.5);
		float bow_lag = clamp(w_m * 0.24, 1.2, 4.2) * (1.0 - across_norm * across_norm);
		lp = vec2(v_uv0.x * w_m, v_uv0.y - tm * flow_speed - bow_lag);

		// Torn incandescent marginal shear zones near `abs(UV.x - 0.5) ~ 0.34`
		float shear_band = exp(-pow((u_off - 0.34) / 0.048, 2.0));
		float shear_n = lava_vn(vec2(u_off * 24.0, v_uv0.y * 0.38 - tm * flow_speed * 0.62));
		shear_tear = shear_band * smoothstep(0.28, 0.78, shear_n);

		// Thick cooled clinker levees at `abs(UV.x - 0.5) > 0.42`
		levee_cool = smoothstep(0.405, 0.455, u_off);

		// Steep lavafall cascade acceleration (e.g. `throne/lava-delta` 280 m Pali cliff face)
		float fall_steep = 1.0 - smoothstep(0.32, 0.78, abs(wn.y));
		local_erupt = clamp(local_erupt + 0.45 * fall_steep + 0.28 * shear_band, 0.0, 1.0);
		local_crack_k *= mix(1.0 + 0.55 * fall_steep, 0.20, levee_cool);
		local_heat *= mix(1.0 + 0.25 * fall_steep, 0.16, levee_cool);

	} else {
		// Mode 2: `KLava` Bingham Cellular-Automaton Lobe
		// `COLOR.r` = `sim.heat(k)` (0..1 from `Tsol` to `Tvent`), `COLOR.b` = thickness norm, `COLOR.a` = skirt cooling
		float sim_h = clamp(v_col.r, 0.0, 1.0) * clamp(0.25 + 0.75 * v_col.a, 0.0, 1.0);
		float thick_k = clamp(v_col.b, 0.0, 1.0);
		local_erupt = clamp(sim_h * 1.28 - 0.34 + erupt_k * 0.25, 0.0, 1.0);
		local_crack_k *= mix(0.22, 1.25, smoothstep(0.05, 0.85, sim_h));
		local_heat *= (0.10 + 1.25 * sim_h * sim_h) * (0.85 + 0.25 * thick_k);
		levee_cool = (1.0 - smoothstep(0.06, 0.38, sim_h)) * 0.82;
		advect = flow_vel * tm / pl_cell;

		// Ropy pahoehoe skin folds on warm coherent Bingham crust (`0.25 < sim_h < 0.82`)
		vec2 f_dir = length(flow_vel) > 1e-3 ? normalize(flow_vel) : vec2(0.7071, 0.7071);
		vec2 f_lat = vec2(-f_dir.y, f_dir.x);
		float rope_coord = dot(lp, f_dir) * 2.4 - tm * length(flow_vel) * 1.6 + sin(dot(lp, f_lat) * 0.85) * 1.4 + lava_vn(lp * 0.45) * 2.2;
		ropy_fold = (0.5 + 0.5 * sin(rope_coord * 3.14159)) * smoothstep(0.14, 0.42, sim_h) * (1.0 - smoothstep(0.76, 0.96, sim_h));
	}

	// Dual-Voronoi Crust Plates (~52.6 m * scale) & Tilted Riding Facets (~9.1 m * scale)
	float sp = 1.0 + 3.0 * local_erupt;
	vec2 drift = vec2(0.004, 0.003) * tm * sp + advect;

	vec2 wq = lp + lava_warp(lp) * pl_warp;
	vec2 pid = vec2(0.0);
	vec3 pv = lava_vor(wq / pl_cell + drift, tm * 0.15 * sp, pid);

	float pw = ((0.035 + 0.035 * lava_vn(lp * 0.02 / sc)) + 0.070 * local_erupt) * local_crack_k;
	float crack = 1.0 - smoothstep(0.0, max(pw, 0.003), pv.z);

	// Periodic plate overturn (`over`): crust founders and exposes fresh incandescent melt
	float hs = lava_h2(pid + floor(tm * 0.05 * sp)).x;
	float over_thresh = 0.975 - 0.25 * local_erupt;
	float over = step(over_thresh, hs) * (0.5 + 0.5 * sin(tm * 2.0 + hs * 30.0)) * smoothstep(0.0, 0.25, pv.z);
	over *= (1.0 - max(shore_cool, levee_cool));

	// Second finer Voronoi: small facets riding each plate, each tilted slightly differently
	vec2 wf = wq + lava_warp(wq * 2.3) * fa_warp;
	vec2 fid = vec2(0.0);
	vec3 fv = lava_vor(wf / fa_cell + drift * 5.8, tm * 0.05 * sp, fid);
	vec2 fh = lava_h2(fid + pid * 1.31 + vec2(17.0));

	float sw = (0.012 + 0.035 * lava_vn(wf * 0.07 / sc + fh * 9.0) + 0.040 * local_erupt) * local_crack_k;
	float seam = 1.0 - smoothstep(0.0, max(sw, 0.002), fv.z);
	seam *= (0.35 + 0.65 * smoothstep(0.0, 0.35, pv.z)) * smoothstep(0.0, 0.40, lava_vn(wf * 0.05 / sc + 3.0) + 0.3 * fh.y);

	// Thin newly chilled crust facets through which dull cherry/orange heat glows
	float thin = (smoothstep(0.82, 1.0, fh.x) + 0.55 * smoothstep(0.28, 0.0, pv.z)) * (1.0 - 0.85 * max(shore_cool, levee_cool));

	// Eruptive / vent convective churn patches (smooth domain-warped value noise — zero axis-aligned grid seams!)
	float churn_n = lava_vn(wq * 0.014 / sc + vec2(tm * 0.035, -tm * 0.027)) * 0.65
		+ lava_vn(wq * 0.031 / sc + vec2(-tm * 0.022, tm * 0.029)) * 0.35;
	float churn = (local_erupt * 0.28 + v_dome_boost * 0.34) * smoothstep(0.36, 0.76, churn_n);
	churn *= (1.0 - max(shore_cool, levee_cool));

	// Sample optional 1K PBR basalt crust maps (or procedural basalt micro-grain fallback)
	vec2 tuv = lp * crust_uv_scale;
	vec3 tex_lin = vec3(0.45 + 0.30 * lava_vn(lp * 1.35) + 0.15 * lava_vn(lp * 4.2));
	if (has_crust_albedo) {
		tex_lin = k_tex(max(texture(crust_albedo_tex, tuv).rgb, vec3(0.0)));
	}
	float tex_rough = 0.78;
	if (has_crust_rough) {
		tex_rough = texture(crust_rough_tex, tuv).r;
	}

	// Build tangent basis & perturb world normal by per-facet tilt + ropy pahoehoe folds + 1K PBR normal map
	vec3 t_lat = kl_safe_n(cross(wn, vec3(0.0, 0.0, 1.0)), vec3(1.0, 0.0, 0.0));
	if (abs(wn.z) > 0.92) {
		t_lat = kl_safe_n(cross(wn, vec3(1.0, 0.0, 0.0)), vec3(0.0, 1.0, 0.0));
	}
	vec3 t_bit = kl_safe_n(cross(t_lat, wn), vec3(0.0, 0.0, 1.0));

	float facet_interior = 0.40 + 0.60 * smoothstep(0.0, 0.20, fv.z);
	vec2 facet_tilt = (fh - vec2(0.5)) * (0.72 * facet_interior);
	vec2 nrm_xy = facet_tilt;
	if (has_crust_normal) {
		vec2 nm = (texture(crust_normal_tex, tuv).rg * 2.0 - 1.0) * normal_strength;
		nrm_xy += nm;
	} else {
		float g_eps = 0.18;
		float gx = lava_vn((lp + vec2(g_eps, 0.0)) * 1.6) - lava_vn((lp - vec2(g_eps, 0.0)) * 1.6);
		float gz = lava_vn((lp + vec2(0.0, g_eps)) * 1.6) - lava_vn((lp - vec2(0.0, g_eps)) * 1.6);
		nrm_xy += vec2(gx, gz) * (0.55 * normal_strength);
	}
	if (ropy_fold > 0.01) {
		nrm_xy += vec2(ropy_fold - 0.25) * 0.38;
	}

	// Flatten normal toward smooth liquid sheet inside open molten cracks/churn
	float core_open = clamp(max(max(crack, over), max(churn, shear_tear)), 0.0, 1.0);
	nrm_xy *= (1.0 - 0.78 * core_open);
	wn = kl_safe_n(wn + t_lat * nrm_xy.x + t_bit * nrm_xy.y, wn);

	// Dark charcoal-basalt crust albedo (`0.04..0.16` linear) — physically separate from blackbody EMISSION
	float grain = clamp(pow(clamp(tex_lin.r * 1.45, 0.0, 1.0), 1.25) * 0.82 + 0.18 * fh.y, 0.0, 1.0);
	vec3 dark_basalt = vec3(0.038, 0.035, 0.034);
	vec3 warm_clinker = vec3(0.148, 0.132, 0.122);
	vec3 crust_alb = mix(dark_basalt, warm_clinker, grain);
	if (ropy_fold > 0.01) {
		// Glassy pahoehoe skin sheen on coherent ropy folds
		crust_alb = mix(crust_alb, vec3(0.055, 0.053, 0.058), ropy_fold * 0.55);
	}
	// Damp diffuse albedo inside open molten cracks so noon sunlight never washes out pure incandescence
	vec3 final_albedo = mix(crust_alb, vec3(0.024, 0.014, 0.010), core_open * 0.85);

	// Roughness: 0.62..0.88 on cooled vesicular/clinker crust, 0.22 on glassy pahoehoe skin, 0.16 on liquid melt
	float glassy_skin = clamp(ropy_fold * 0.85 + smoothstep(0.84, 0.99, fh.y) * 0.35 * (1.0 - levee_cool), 0.0, 1.0);
	float crust_rgh = clamp(mix(0.64, 0.88, clamp(tex_rough * 0.75 + 0.35 * max(shore_cool, levee_cool), 0.0, 1.0)), 0.62, 0.88);
	crust_rgh = mix(crust_rgh, 0.22, glassy_skin);
	float final_rough = mix(crust_rgh, 0.16, core_open);
	float final_spec = mix(mix(0.32, 0.58, glassy_skin), 0.48, core_open);

	// Combine incandescent melt sources & artifact-free convective thermal shimmer
	float shimmer = 1.0;
	if (shimmer_amp > 0.001) {
		float sh1 = lava_vn(lp * 0.85 + vec2(tm * 1.45, -tm * 1.15));
		float sh2 = lava_vn(lp * 2.30 + vec2(-tm * 2.20, tm * 1.85));
		shimmer = 1.0 + shimmer_amp * ((sh1 * 0.6 + sh2 * 0.4) * 2.0 - 1.0);
	}

	float hot_crack = max(crack, shear_tear * 0.95);
	float hot_mask = clamp(
		max(
			max(hot_crack, over * 0.96),
			max(seam * 0.78, max(churn * 0.94, thin * 0.34 * clamp(local_heat, 0.0, 1.4)))
		),
		0.0, 1.0
	);
	hot_mask *= (1.0 - 0.88 * levee_cool) * (1.0 - 0.76 * shore_cool);

	// Normalized blackbody temperature `0..1` (580 C -> 1180 C):
	// Thin facets & narrow outer seams sit at 620-780 C dull cherry; wide crack centers, shear tears,
	// vent domes & overturn cores reach 1050-1180 C amber-yellow!
	float core_depth = clamp(
		max(hot_crack * hot_crack, max(over * 0.88, churn * 0.92)) * 0.88 +
		seam * 0.46 +
		thin * 0.18 +
		v_dome_boost * 0.24,
		0.0, 1.0
	);
	float t_blackbody = clamp((0.18 + 0.78 * core_depth) * clamp(0.45 + 0.55 * local_heat, 0.22, 1.35) * shimmer + temp_bias, 0.0, 1.0);
	vec3 blackbody_rgb = planck_blackbody_lava(t_blackbody);

	// Day/Night HDR Exposure Balance: crisp ~2.2..3.2 by day, rich ~4.0..5.5 at night
	float exposure_gain = emission_energy * mix(day_gain, night_gain, clamp(night_k, 0.0, 1.0));
	float heat_boost = clamp(0.40 + 0.60 * local_heat, 0.15, 1.85);
	vec3 final_emission = blackbody_rgb * (hot_mask * exposure_gain * heat_boost);

	ALBEDO = k_albedo(clamp(final_albedo, vec3(0.01), vec3(0.35)));
	NORMAL = kl_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(final_rough, 0.12, 0.92);
	SPECULAR = clamp(final_spec, 0.15, 0.70);
	EMISSION = max(final_emission, vec3(0.0));
}
