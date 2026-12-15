shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

// 1K-PBR Splotchy Red-to-Brown Weathered Steel Hulk Shader (`godot/shaders/rusted_hulk_pbr.gdshader`)
// C2-quintic world-space multi-scale mottling (dark chocolate magnetite scale, warm burnt-umber rust,
// ferric red-rust scabs, and vertical rain-washed ochre streaks) over triplanar 1K `rock.laterite` PBR maps.

uniform sampler2D rust_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rust_nrm : hint_roughness_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rust_rgh : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_nrm = true;
uniform bool has_rgh = true;
uniform float tri_scale = 0.46;
uniform float patina_shift = 0.0;
uniform float splotch_contrast : hint_range(0.0, 1.5) = 1.0;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;

float hash31(vec3 p) {
	vec3 q = fract(mod(p, 4096.0) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yxz + 33.33);
	return fract((q.x + q.y) * q.z);
}

// C2-continuous Perlin quintic value noise (0 waffle-grid derivative seams!)
float noise3_c2(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float n000 = hash31(i + vec3(0.0, 0.0, 0.0));
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));
	float nx00 = mix(n000, n100, u.x);
	float nx10 = mix(n010, n110, u.x);
	float nx01 = mix(n001, n101, u.x);
	float nx11 = mix(n011, n111, u.x);
	return mix(mix(nx00, nx10, u.y), mix(nx01, nx11, u.y), u.z);
}

float fbm3(vec3 p) {
	float s = 0.0;
	float a = 0.54;
	mat3 rot = mat3(
		vec3(0.80, -0.48, 0.36),
		vec3(0.48, 0.86, 0.16),
		vec3(-0.36, 0.14, 0.92)
	);
	for (int i = 0; i < 3; i++) {
		s += a * noise3_c2(p);
		p = rot * (p * 2.07 + vec3(11.3, 7.1, 19.7));
		a *= 0.50;
	}
	return s / 0.945;
}

vec4 triplanar_tex(sampler2D tex, vec3 wp, vec3 wn, float sc) {
	vec3 bw = pow(abs(wn), vec3(4.0));
	bw /= max(bw.x + bw.y + bw.z, 1e-5);
	vec4 tx = texture(tex, wp.zy * sc);
	vec4 ty = texture(tex, wp.xz * sc);
	vec4 tz = texture(tex, wp.xy * sc);
	return tx * bw.x + ty * bw.y + tz * bw.z;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	vec3 wn = normalize(v_world_nrm * (FRONT_FACING ? 1.0 : -1.0));
	vec3 wp = v_world_pos;
	vec3 p_seed = wp + vec3(patina_shift, patina_shift * 0.37, -patina_shift * 0.71);

	// 1K micro-grain from `rock.laterite`, normalized around its mean so our red-to-brown palette drives hue & value cleanly
	vec3 tex_c = triplanar_tex(rust_alb, wp, wn, tri_scale).rgb;
	float tex_luma = max(dot(tex_c, vec3(0.3333)), 0.04);
	vec3 grain_ratio = clamp(tex_c / max(tex_luma, 0.18), vec3(0.62), vec3(1.42));
	float micro_pit = clamp(tex_luma * 2.35, 0.52, 1.38);

	// Domain-warped 3-scale splotchy oxidation field:
	//   - `macro_b` (~4.5 m): broad plates of dark chocolate/umber brown vs active ferric red-rust
	//   - `scab_b`  (~1.1 m): crisp-edged irregular flaking splotches & rust scabs
	//   - `streak_b` (~0.35 m x 2.2 m): vertical gravity rain-wash rust runs down hull sides & ribs
	vec3 warp = vec3(
		noise3_c2(p_seed * 0.42 + vec3(3.1, 8.4, 1.7)),
		noise3_c2(p_seed * 0.42 + vec3(14.2, 2.9, 9.5)),
		noise3_c2(p_seed * 0.42 + vec3(6.8, 17.1, 4.3))
	) - 0.5;

	float macro_b = fbm3(p_seed * 0.21 + warp * 0.65);
	float scab_raw = fbm3(p_seed * 0.88 + warp * 1.45);
	float scab_b = smoothstep(0.34, 0.66, scab_raw);
	float fine_scab = smoothstep(0.40, 0.70, fbm3(p_seed * 2.35 - warp * 1.1));
	float streak_b = fbm3(vec3(p_seed.x * 1.95, p_seed.y * 0.36, p_seed.z * 1.95) + warp * 0.55);

	// Linear-space weathered rust endmembers (dark chocolate mill-scale -> chestnut umber -> brick red-rust -> ochre-orange bloom)
	vec3 c_dark_brown = vec3(0.115, 0.052, 0.030);
	vec3 c_chestnut_brown = vec3(0.235, 0.105, 0.052);
	vec3 c_ferric_red = vec3(0.455, 0.128, 0.050);
	vec3 c_ochre_bloom = vec3(0.560, 0.215, 0.074);

	float brown_to_red = clamp(macro_b * 0.55 + scab_b * 0.58 - 0.10, 0.0, 1.0);
	brown_to_red = smoothstep(0.18, 0.82, brown_to_red);
	vec3 base_brown = mix(c_dark_brown, c_chestnut_brown, smoothstep(0.24, 0.74, streak_b * 0.65 + fine_scab * 0.45));
	vec3 base_red = mix(c_ferric_red, c_ochre_bloom, smoothstep(0.50, 0.84, streak_b * 0.60 + fine_scab * 0.52));

	// Irregular dark-brown mill-scale islands & red-rust blotch breakthroughs
	vec3 splotchy = mix(base_brown, base_red, brown_to_red);
	float dark_scab_mask = smoothstep(0.64, 0.84, (1.0 - scab_raw) * 0.65 + (1.0 - fine_scab) * 0.45);
	splotchy = mix(splotchy, c_dark_brown * 0.88, dark_scab_mask * 0.65);

	vec3 uniform_mid = vec3(0.31, 0.12, 0.055);
	vec3 rust_col = mix(uniform_mid, splotchy, clamp(splotch_contrast, 0.0, 1.35));
	ALBEDO = rust_col * mix(vec3(1.0), grain_ratio, 0.45) * micro_pit;

	float rgh_tex = has_rgh ? triplanar_tex(rust_rgh, wp, wn, tri_scale).r : 0.82;
	// Dark magnetite-brown scale is slightly smoother/denser; powdery red-ochre rust scabs are rougher & more matte
	ROUGHNESS = clamp(mix(0.73, 0.93, brown_to_red) + (rgh_tex - 0.5) * 0.16, 0.64, 0.97);
	METALLIC = mix(0.26, 0.09, brown_to_red);
	SPECULAR = 0.22;

	if (has_nrm) {
		vec3 n_sample = triplanar_tex(rust_nrm, wp, wn, tri_scale).rgb * 2.0 - 1.0;
		// Subtle tangent-free world->view normal perturbation from 1K laterite normal map
		vec3 n_pert = normalize(wn + vec3(n_sample.x, n_sample.y, n_sample.x * 0.5) * 0.28);
		NORMAL = normalize((VIEW_MATRIX * vec4(n_pert, 0.0)).xyz);
	}
}
