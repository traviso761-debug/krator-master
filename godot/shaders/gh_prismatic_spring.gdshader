// God's Hearth Hydrothermal Boiling Spring, Grand Prismatic Bacterial Shelf, Scalloped Geyserite Outflow Apron &
// Mammoth Rimstone Cascade Shader (`gh_prismatic_spring.gdshader`).
// Modes:
//   0 — Grand Prismatic Spring: cobalt-sapphire throat -> electric cyan -> emerald -> saffron-gold -> carotene-tangerine rim
//   1 — Steaming opaline-turquoise Mammoth travertine rimstone pool
//   2 — Roiling sulfur/iron acid mud-cauldron
//   3 — Terrain-conforming 3D scalloped wet geyserite & dendritic thermophile bacterial outflow apron skirt (`UV.x = u 0..1`, `UV.y = ang/TAU`)
//   4 — Animated white-turquoise spilling travertine rimstone cascade veil (`UV.x = along dam`, `UV.y = 0 lip .. 1 foot`)
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform int spring_mode = 0;
uniform sampler2D mat_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mat_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sinter_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sinter_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_mat_tex = false;
uniform bool has_sinter_tex = false;
uniform vec3 core_col : source_color = vec3(0.015, 0.12, 0.48);
uniform vec3 mid_col : source_color = vec3(0.03, 0.68, 0.80);
uniform vec3 rim_col : source_color = vec3(0.96, 0.36, 0.05);
uniform float boil_speed = 1.0;

varying vec3 v_wp;
varying vec2 v_uv;

float gh_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float gh_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(gh_hash(i), gh_hash(i + vec2(1.0, 0.0)), u.x),
		mix(gh_hash(i + vec2(0.0, 1.0)), gh_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float gh_fbm(vec2 p) {
	float v = 0.0;
	float a = 0.52;
	mat2 rot = mat2(vec2(0.80, -0.60), vec2(0.60, 0.80));
	for (int k = 0; k < 4; k++) {
		v += a * gh_vn(p);
		p = rot * p * 2.07 + vec2(3.1, 1.7);
		a *= 0.48;
	}
	return v;
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_uv = UV;
	if (spring_mode == 2) {
		// Roiling mud-cauldron bubble domes
		vec2 q = UV * 2.0 - 1.0;
		float r = length(q);
		float t = TIME * boil_speed;
		float b1 = exp(-dot(q - vec2(0.25 * sin(t * 1.1), 0.22 * cos(t * 0.9)), q - vec2(0.25 * sin(t * 1.1), 0.22 * cos(t * 0.9))) * 18.0) * fract(t * 0.65);
		float b2 = exp(-dot(q + vec2(0.28 * cos(t * 1.3), 0.24 * sin(t * 0.8)), q + vec2(0.28 * cos(t * 1.3), 0.24 * sin(t * 0.8))) * 22.0) * fract(t * 0.82 + 0.45);
		VERTEX.y += (b1 + b2) * 0.24 * (1.0 - smoothstep(0.68, 0.96, r));
	}
}

void fragment() {
	float t = TIME * boil_speed;

	if (spring_mode == 3) {
		// Terrain-conforming scalloped geyserite & dendritic carotene bacterial outflow apron (`UV.x = radial 0..1`, `UV.y = angle 0..1`)
		float u = clamp(v_uv.x, 0.0, 1.0);
		float ang = v_uv.y * 6.2831853;
		float lobe = 0.52 + 0.26 * sin(ang * 7.0 + 1.3) + 0.22 * gh_fbm(vec2(cos(ang) * 2.6, sin(ang) * 2.6) + v_wp.xz * 0.025);
		float u_eff = u / max(0.38, lobe);
		if (u_eff > 1.0) {
			discard;
		}
		// Scalloped wet micro-terrace steps + dendritic bacterial runoff channels
		float terr_wave = fract(u * 9.5 + gh_fbm(v_wp.xz * 0.14) * 2.4);
		float terr_lip = smoothstep(0.76, 0.96, terr_wave) * (1.0 - smoothstep(0.96, 1.0, terr_wave));
		float stream = gh_fbm(vec2(ang * 5.5, u * 3.2 - t * 0.025)) + 0.35 * sin(ang * 13.0 + gh_vn(v_wp.xz * 0.08) * 4.0);
		float bact_w = clamp((stream - 0.32) * 1.55, 0.0, 1.0) * (1.0 - smoothstep(0.55, 0.96, u_eff));

		vec3 c_sinter = vec3(0.76, 0.71, 0.61);
		if (has_sinter_tex) {
			c_sinter = texture(sinter_albedo, v_wp.xz * 0.19).rgb * vec3(1.02, 0.98, 0.90);
		}
		vec3 c_tanger = vec3(0.92, 0.36, 0.06);
		vec3 c_saff   = vec3(0.94, 0.68, 0.11);
		vec3 c_cinn   = vec3(0.52, 0.16, 0.05);
		vec3 c_bact = mix(c_saff, c_tanger, smoothstep(0.08, 0.46, u_eff));
		c_bact = mix(c_bact, c_cinn, smoothstep(0.46, 0.86, u_eff));
		if (has_mat_tex) {
			vec3 mtx = texture(mat_albedo, v_wp.xz * 0.18).rgb;
			c_bact *= (0.64 + 0.78 * mtx);
		}
		vec3 col3 = mix(c_sinter, c_bact, bact_w * 0.88);
		col3 = mix(col3, vec3(0.94, 0.90, 0.82), terr_lip * 0.42);

		vec3 n3 = vec3(0.0, 1.0, 0.0);
		if (has_sinter_tex) {
			vec3 sn = texture(sinter_normal, v_wp.xz * 0.22).rgb * 2.0 - 1.0;
			n3 = normalize(vec3(sn.x * 0.55, 1.0, sn.y * 0.55));
		}
		if (has_mat_tex && bact_w > 0.2) {
			vec3 mn = texture(mat_normal, v_wp.xz * 0.20).rgb * 2.0 - 1.0;
			n3 = normalize(mix(n3, vec3(mn.x * 0.45, 1.0, mn.y * 0.45), bact_w * 0.65));
		}
		float wet = (1.0 - smoothstep(0.15, 0.88, u_eff)) * 0.65 + bact_w * 0.35;
		ALBEDO = col3;
		ROUGHNESS = mix(0.62, 0.09, clamp(wet, 0.0, 1.0));
		SPECULAR = mix(0.35, 0.65, clamp(wet, 0.0, 1.0));
		NORMAL = normalize((VIEW_MATRIX * vec4(n3, 0.0)).xyz);
		ALPHA = smoothstep(0.0, 0.08, u) * (1.0 - smoothstep(0.66, 1.0, u_eff));
	} else if (spring_mode == 4) {
		// Animated white-turquoise travertine rimstone cascade veil (`UV.x = along dam`, `UV.y = 0 lip .. 1 foot`)
		float vy = clamp(v_uv.y, 0.0, 1.0);
		float streak1 = gh_fbm(vec2(v_uv.x * 7.5, vy * 2.8 - t * 1.45));
		float streak2 = gh_vn(vec2(v_uv.x * 22.0, vy * 5.5 - t * 2.35));
		float foam = clamp(streak1 * 0.72 + streak2 * 0.42 + (1.0 - smoothstep(0.0, 0.26, vy)) * 0.45 + smoothstep(0.74, 1.0, vy) * 0.38, 0.0, 1.0);
		vec3 c_water = vec3(0.24, 0.72, 0.76);
		vec3 c_foam  = vec3(0.96, 0.98, 0.97);
		ALBEDO = mix(c_water, c_foam, smoothstep(0.30, 0.82, foam));
		ROUGHNESS = 0.08;
		SPECULAR = 0.72;
		ALPHA = clamp(0.42 + 0.52 * smoothstep(0.24, 0.84, foam), 0.0, 0.95) * (1.0 - smoothstep(0.92, 1.0, vy) * 0.5);
	} else {
		vec2 q = v_uv * 2.0 - 1.0;
		float r = length(q);
		if (r > 1.0) {
			discard;
		}
		float ang = atan(q.y, q.x);
		float dend = gh_fbm(vec2(ang * 3.2, r * 5.5 - t * 0.04)) * 0.16 + gh_vn(v_wp.xz * 0.35) * 0.08;
		float rr = clamp(r + (dend - 0.11) * smoothstep(0.18, 0.85, r), 0.0, 1.0);

		vec3 col;
		float rough = 0.05;
		float spec = 0.68;
		float alpha = 1.0;

		if (spring_mode == 0) {
			// Grand Prismatic Spring: cobalt-sapphire throat -> electric cyan -> emerald -> saffron-gold -> carotene-tangerine -> iron-cinnabar apron
			vec3 c_sapph  = core_col;
			vec3 c_cyan   = mid_col;
			vec3 c_emer   = vec3(0.06, 0.72, 0.34);
			vec3 c_saff   = vec3(0.95, 0.74, 0.08);
			vec3 c_tanger = rim_col;
			vec3 c_cinn   = vec3(0.56, 0.20, 0.06);

			col = mix(c_sapph,  c_cyan,   smoothstep(0.14, 0.36, rr));
			col = mix(col,      c_emer,   smoothstep(0.38, 0.54, rr));
			col = mix(col,      c_saff,   smoothstep(0.55, 0.69, rr));
			col = mix(col,      c_tanger, smoothstep(0.70, 0.86, rr));
			col = mix(col,      c_cinn,   smoothstep(0.87, 0.98, rr));

			if (has_mat_tex && rr > 0.42) {
				vec3 mtx = texture(mat_albedo, v_wp.xz * 0.16).rgb;
				float mat_w = smoothstep(0.42, 0.74, rr);
				col = mix(col, col * (0.66 + 0.80 * mtx), mat_w * 0.62);
				rough = mix(0.04, 0.22, mat_w * 0.75);
			}
			// Convective boiling shimmer & rising micro-bubble rings in the deep sapphire throat
			float rip = sin(r * 34.0 - t * 3.6 + dend * 12.0) * 0.5 + 0.5;
			float boil = (1.0 - smoothstep(0.0, 0.48, rr)) * smoothstep(0.62, 0.96, rip);
			col += vec3(0.12, 0.28, 0.36) * boil * 0.45;
			alpha = 1.0 - smoothstep(0.91, 1.0, r);
		} else if (spring_mode == 1) {
			// Steaming opaline-turquoise travertine rimstone pool
			col = mix(core_col, mid_col, smoothstep(0.12, 0.68, rr));
			col = mix(col, rim_col, smoothstep(0.74, 0.98, rr));
			rough = 0.045;
			alpha = 1.0 - smoothstep(0.93, 1.0, r);
		} else {
			// Acid mud-cauldron: warm sulfur-grey & iron-ochre bubbling clay
			float swirl = gh_fbm(v_wp.xz * 0.55 + vec2(t * 0.08, -t * 0.06));
			col = mix(vec3(0.24, 0.22, 0.20), vec3(0.48, 0.42, 0.32), swirl);
			col = mix(col, vec3(0.76, 0.62, 0.15), smoothstep(0.72, 0.96, rr) * 0.60);
			rough = 0.32;
			spec = 0.40;
			alpha = 1.0 - smoothstep(0.90, 1.0, r);
		}

		// Water surface normal ripple
		float w1 = gh_vn(v_wp.xz * 1.35 + vec2(t * 0.55, -t * 0.42)) - 0.5;
		float w2 = gh_vn(v_wp.xz * 3.10 - vec2(t * 0.72, t * 0.51)) - 0.5;
		vec3 wn = normalize(vec3((w1 + w2 * 0.5) * 0.11, 1.0, (w2 - w1 * 0.5) * 0.11));
		if (has_mat_tex && spring_mode == 0 && rr > 0.62) {
			vec3 mn = texture(mat_normal, v_wp.xz * 0.18).rgb * 2.0 - 1.0;
			wn = normalize(mix(wn, vec3(mn.x * 0.45, 1.0, mn.y * 0.45), smoothstep(0.62, 0.90, rr) * 0.65));
		}

		ALBEDO = col;
		ROUGHNESS = rough;
		SPECULAR = spec;
		NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
		ALPHA = alpha;
	}
}
