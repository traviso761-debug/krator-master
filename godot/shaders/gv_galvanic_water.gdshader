// Galvanic Rift Battery Geochemical Water Shader (`godot/shaders/gv_galvanic_water.gdshader`).
// Strictly ZERO bioluminescence / zero self-glow (`biomes/galvanic/PLAN.md` §2 & §16 `noGlow`).
//   water_mode == 0 : pH 1.9..2.8 Wine-Red Ferric Sulfuric Acid Stream (Rio Tinto claret-oxblood chemistry)
//   water_mode == 1 : pH 2.8..4.0 Orange Schwertmannite / Jarosite Ochre-Drop Terrace Pool
//   water_mode == 2 : 60 degC Atlantis-II Hot Anoxic Metal Brine (`deep`) & Terminal Rift Brine Sea (`strand`)
//   water_mode == 3 : Far-horizon `FarWater` opaque terminal brine continuation
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/kcolour.gdshaderinc"

uniform int water_mode = 0;
uniform bool is_flow_ribbon = false;
uniform bool use_keep = false;
uniform bool use_flow_origin = false;
uniform vec2 flow_origin = vec2(0.0);
uniform float margin = 1.5;
uniform vec2 flow_dir = vec2(0.0, 1.0);
uniform float tidal_pump = 0.375;

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;

varying vec3 v_wp;
varying vec3 v_cam_rel;
varying vec4 v_f;
varying float v_k;

float gv_hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float gv_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(gv_hash(i), gv_hash(i + vec2(1.0, 0.0)), u.x),
		mix(gv_hash(i + vec2(0.0, 1.0)), gv_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float gv_fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	for (int k = 0; k < 4; k++) {
		v += a * gv_noise(p);
		p = rot * p * 2.04 + vec2(5.3, 2.9);
		a *= 0.5;
	}
	return v;
}

vec3 gv_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-6 ? v * inversesqrt(l2) : fb;
}

void vertex() {
	v_f = CUSTOM0;
	v_k = use_keep ? CUSTOM1.x : 1.0;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (is_flow_ribbon && use_flow_origin) {
		wp.xz = VERTEX.xz + flow_origin;
	}
	if (!is_flow_ribbon) {
		float amp = (water_mode >= 2) ? 0.010 : 0.006;
		wp.y += sin(wp.x * 1.3 + wp.z * 1.1 + TIME * 1.5) * amp;
	}
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	vec2 fdir = flow_dir;
	if (is_flow_ribbon && dot(v_f.xy, v_f.xy) > 1e-5) {
		fdir = normalize(v_f.xy);
	} else if (dot(fdir, fdir) > 1e-5) {
		fdir = normalize(fdir);
	} else {
		fdir = vec2(0.0, 1.0);
	}

	float spd = (water_mode >= 2) ? 0.10 : 0.42;
	vec2 uv1 = v_wp.xz * ((water_mode >= 2) ? 0.14 : 0.34) - fdir * (TIME * spd);
	vec2 uv2 = v_wp.xz * ((water_mode >= 2) ? 0.36 : 0.84) - fdir * (TIME * spd * 1.55) + vec2(4.1, 1.7);
	float r1 = gv_fbm(uv1);
	float r2 = gv_fbm(uv2);

	float rx = gv_noise(uv2 + vec2(0.11, 0.0)) - gv_noise(uv2 - vec2(0.11, 0.0));
	float rz = gv_noise(uv2 + vec2(0.0, 0.11)) - gv_noise(uv2 - vec2(0.0, 0.11));
	float bump_k = (water_mode >= 2) ? 0.24 : (0.38 + (is_flow_ribbon ? clamp(v_f.z * 2.5, 0.0, 0.35) : 0.0));
	vec3 wn = gv_safe_n(vec3(-rx * bump_k, 1.0, -rz * bump_k), vec3(0.0, 1.0, 0.0));
	vec3 vn = gv_safe_n((VIEW_MATRIX * vec4(FRONT_FACING ? wn : -wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	vec3 v_dir = gv_safe_n(-v_cam_rel, vec3(0.0, 1.0, 0.0));
	float fres = pow(1.0 - clamp(dot(wn, v_dir), 0.0, 1.0), 4.2);

	// Reconstruct linear bed depth for Beer-Lambert acid absorption & sinuous shoreline feathering
	float frag_z = -VERTEX.z;
	float raw_d0 = texture(depth_tex, SCREEN_UV).r;
	vec4 up0 = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw_d0, 1.0);
	float bed_z0 = -up0.z / max(1e-5, up0.w);
	float col_depth = max(0.0, bed_z0 - frag_z);
	bool valid_depth = (raw_d0 > 1e-6 && col_depth < 120.0);
	if (!valid_depth) {
		col_depth = is_flow_ribbon ? clamp(v_f.w * 0.55, 0.20, 3.5) : 3.2;
	}

	vec2 refr_uv = clamp(SCREEN_UV + vn.xz * 0.018 * clamp(col_depth, 0.05, 1.0), vec2(0.002), vec2(0.998));
	vec3 bed_rgb = (water_mode < 3 && valid_depth) ? textureLod(screen_tex, refr_uv, 0.4).rgb : vec3(0.05, 0.03, 0.02);

	vec3 col;
	float rough = 0.15;
	float metal = 0.04;
	float spec = 0.48;
	float alpha_out = 1.0;

	if (water_mode == 0) {
		// pH 1.9..2.8 Rio Tinto Wine-Red Ferric Sulfuric Acid Stream (deep claret-ruby Beer-Lambert absorption + ochre rim!)
		vec3 oxblood_deep = vec3(0.036, 0.0014, 0.0012);
		vec3 claret_mid   = vec3(0.145, 0.0068, 0.0026);
		vec3 ruby_shall   = vec3(0.245, 0.0220, 0.0045);
		vec3 ochre_rim    = vec3(0.390, 0.0920, 0.0075);

		float bank_n = (gv_fbm(v_wp.xz * 0.36 + vec2(2.3, 6.1)) - 0.5) * 0.65;
		float w_d = clamp(col_depth, 0.03, 4.0);
		vec3 body = mix(ruby_shall, claret_mid, clamp(0.30 + 0.55 * r1 + smoothstep(0.15, 1.2, w_d) * 0.45, 0.0, 1.0));
		body = mix(body, oxblood_deep, smoothstep(0.65, 2.6, w_d) * 0.72);

		// Beer-Lambert transmission of the dark sulfide mud bed through wine-red ferric water
		vec3 trans = exp(-vec3(1.15, 4.20, 5.40) * w_d);
		col = mix(body, bed_rgb * vec3(0.72, 0.12, 0.06), trans * 0.34);

		if (is_flow_ribbon) {
			float bank_coord = v_f.w + bank_n;
			float ochre_band = (1.0 - smoothstep(-margin * 0.45, 0.52, bank_coord)) * smoothstep(-margin * 0.98, -margin * 0.15, bank_coord);
			float rapid_foam = clamp(v_f.z * 3.8, 0.0, 0.65) * smoothstep(0.52, 0.84, r2);
			col = mix(col, ochre_rim, clamp(ochre_band * 0.78 + rapid_foam * 0.55, 0.0, 0.88));
			rough = mix(0.14, 0.52, clamp(ochre_band * 0.7 + rapid_foam, 0.0, 1.0));
			float edge_fade = smoothstep(-margin * 0.88, 0.26, bank_coord) * v_k;
			float bed_clip = valid_depth ? smoothstep(-0.04, 0.08, bed_z0 - frag_z + 0.03) : 1.0;
			alpha_out = clamp(edge_fade * bed_clip * mix(0.90, 0.99, max(fres, smoothstep(0.08, 0.8, w_d))), 0.0, 1.0);
		} else {
			float rim_swirl = smoothstep(0.64, 0.90, r1 * 0.55 + r2 * 0.45);
			col = mix(col, ochre_rim, rim_swirl * 0.28 + (1.0 - smoothstep(0.02, 0.25, w_d)) * 0.52);
			alpha_out = valid_depth ? clamp(smoothstep(0.0, 0.07, col_depth + 0.015) * 0.96, 0.0, 1.0) : 0.96;
		}
	} else if (water_mode == 1) {
		// pH 2.8..4.0 Orange Schwertmannite / Jarosite Ochre-Drop Rimstone Terrace Pan
		vec3 rust_deep  = vec3(0.135, 0.018, 0.0024);
		vec3 ochre_mid  = vec3(0.320, 0.068, 0.0052);
		vec3 jaros_lip  = vec3(0.480, 0.155, 0.0140);
		float w_d1 = clamp(col_depth, 0.03, 2.5);
		col = mix(ochre_mid, rust_deep, smoothstep(0.12, 0.95, w_d1) * 0.65);
		col = mix(col, jaros_lip, smoothstep(0.58, 0.86, r1 * 0.45 + r2 * 0.55) * 0.44 + (1.0 - smoothstep(0.02, 0.22, w_d1)) * 0.42);
		rough = 0.16 + 0.12 * r2;
		alpha_out = valid_depth ? clamp(smoothstep(0.0, 0.06, col_depth + 0.015) * 0.95, 0.0, 1.0) : 0.95;
	} else {
		// 60 degC Atlantis-II Hot Anoxic Metal Brine & Terminal Rift Brine Sea (dark metallic sulfide sheen, zero glow)
		vec3 brine_abyss = vec3(0.010, 0.030, 0.040);
		vec3 brine_shelf = vec3(0.034, 0.084, 0.092);
		float film_ph = fres * 2.4 + r1 * 1.6 + tidal_pump * 0.5;
		vec3 sulfide_film = mix(vec3(0.032, 0.048, 0.062), vec3(0.068, 0.046, 0.024), 0.5 + 0.5 * sin(film_ph * 6.28318));
		float w_d2 = clamp(col_depth, 0.05, 8.0);
		col = mix(brine_shelf, brine_abyss, smoothstep(0.25, 3.8, w_d2));
		col += sulfide_film * (fres * 0.65);
		rough = 0.12 + 0.05 * r2;
		metal = 0.12;
		spec = 0.62;
		if (water_mode == 2 && valid_depth) {
			alpha_out = clamp(smoothstep(0.0, 0.09, col_depth + 0.015) * mix(0.92, 0.99, max(fres, smoothstep(0.15, 2.0, w_d2))), 0.0, 1.0);
		}
	}

	ALBEDO = k_albedo(clamp(col, vec3(0.0), vec3(1.2)));
	ALPHA = alpha_out;
	NORMAL = vn;
	ROUGHNESS = clamp(rough, 0.07, 0.95);
	METALLIC = metal;
	SPECULAR = spec;
}
