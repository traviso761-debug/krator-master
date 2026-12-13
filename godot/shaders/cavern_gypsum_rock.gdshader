shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

// Subterranean Hypogene Cavern Stratigraphy Shader (`godot/shaders/cavern_gypsum_rock.gdshader`)
// Ports `biomes/hearths/stations/crystals/84-host-rock.js` (3-layer triplanar lake limestone +
// rust-red iron-oxide vault staining + floor/waterline white crystalline gypsum evaporite crust)
// and supports `marble_skarn_mode` for `neouterwall/cave` (banded white marble + green epidote skarn + gypsum floor crust).

uniform sampler2D base_rock_alb : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D base_rock_nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D stain_rock_alb : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D gypsum_crust_alb : source_color, filter_linear_mipmap, repeat_enable;

uniform float tri_scale : hint_range(0.02, 0.5) = 0.11;
uniform float upper_storey_y = -40.0;
uniform float lower_storey_y = -70.0;
uniform float water_table_y = -69.0;
uniform bool marble_skarn_mode = false;
uniform float floor_base_y = 5749.0;

varying vec3 v_wpos;
varying vec3 v_wnrm;
varying vec4 v_col;

float c2_fade(float t) {
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
}

float hash31(vec3 p) {
	vec3 q = mod(p, 4096.0);
	return fract(sin(dot(q, vec3(127.1, 311.7, 74.7))) * 43758.5453123);
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = vec3(c2_fade(f.x), c2_fade(f.y), c2_fade(f.z));
	float n000 = hash31(i);
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));
	return mix(
		mix(mix(n000, n100, u.x), mix(n010, n110, u.x), u.y),
		mix(mix(n001, n101, u.x), mix(n011, n111, u.x), u.y),
		u.z
	);
}

float fbm3(vec3 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 3; i++) {
		v += a * noise3(p);
		p = p * 2.07 + vec3(17.3, 31.1, 11.7);
		a *= 0.5;
	}
	return v;
}

vec3 tri_sample(sampler2D tex, vec3 wp, vec3 wn, float sc) {
	vec3 bw = pow(abs(wn), vec3(4.0));
	bw /= max(bw.x + bw.y + bw.z, 1e-4);
	vec3 cx = texture(tex, wp.zy * sc).rgb;
	vec3 cy = texture(tex, wp.xz * sc).rgb;
	vec3 cz = texture(tex, wp.xy * sc).rgb;
	return cx * bw.x + cy * bw.y + cz * bw.z;
}

void vertex() {
	v_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wnrm = normalize((MODEL_NORMAL_MATRIX * NORMAL));
	v_col = COLOR;
}

void fragment() {
	vec3 wn = normalize(v_wnrm);
	if (!FRONT_FACING) {
		wn = -wn;
	}
	float n_macro = fbm3(v_wpos * 0.048);
	float n_detail = fbm3(v_wpos * 0.22);

	vec3 c_base = tri_sample(base_rock_alb, v_wpos, wn, tri_scale);
	vec3 c_stain = tri_sample(stain_rock_alb, v_wpos, wn, tri_scale * 1.15);
	vec3 c_gyp = tri_sample(gypsum_crust_alb, v_wpos, wn, tri_scale * 1.45);
	vec3 n_map = tri_sample(base_rock_nrm, v_wpos, wn, tri_scale * 1.35);

	float w_stain = 0.0;
	float w_gyp = 0.0;
	float wet_band = 0.0;

	if (!marble_skarn_mode) {
		float mid_y = 0.5 * (upper_storey_y + lower_storey_y);
		bool is_upper = v_wpos.y > mid_y;
		float hf = v_wpos.y - (is_upper ? upper_storey_y : lower_storey_y);
		w_stain = clamp((smoothstep(0.6, 5.5, hf) * (0.38 + 0.85 * n_macro) + smoothstep(-0.12, -0.75, wn.y) * 0.52) * (is_upper ? 0.92 : 0.38), 0.0, 0.92);
		float floor_crust = smoothstep(0.38, 0.84, wn.y) * (1.0 - smoothstep(1.5, 8.5, hf)) * 0.82;
		float toe_crust = (1.0 - smoothstep(0.4, 2.8, abs(hf))) * 0.65;
		float water_crust = is_upper ? 0.0 : (1.0 - smoothstep(water_table_y + 1.0, water_table_y + 7.2, v_wpos.y)) * 0.88;
		w_gyp = clamp(max(max(floor_crust, toe_crust), water_crust) * (0.72 + 0.45 * n_detail), 0.0, 0.94);
		wet_band = is_upper ? 0.0 : (1.0 - smoothstep(water_table_y - 0.3, water_table_y + 1.4, v_wpos.y));
		c_base *= vec3(0.76, 0.68, 0.60);
		c_stain *= vec3(0.72, 0.36, 0.22);
		c_gyp *= vec3(0.92, 0.90, 0.85);
	} else {
		float hf_m = v_wpos.y - floor_base_y;
		float band = 0.5 + 0.5 * sin(v_wpos.y * 0.42 + n_macro * 4.2 + v_wpos.x * 0.03);
		w_stain = clamp(band * 0.64 * smoothstep(1.2, 9.0, hf_m), 0.0, 0.78);
		w_gyp = clamp((smoothstep(0.42, 0.88, wn.y) * (1.0 - smoothstep(0.5, 6.0, hf_m)) * 0.85 + (1.0 - smoothstep(0.2, 3.2, abs(hf_m))) * 0.48) * (0.75 + 0.4 * n_detail), 0.0, 0.92);
		c_base *= vec3(0.62, 0.64, 0.60);
		c_stain *= vec3(0.36, 0.50, 0.38); // Epidote-diopside green skarn metamorphic bands!
		c_gyp *= vec3(0.90, 0.91, 0.88);
	}

	vec3 col = mix(c_base, c_stain, w_stain);
	col = mix(col, c_gyp, w_gyp);
	// Micro-cavity darkening in rock crevices
	col *= mix(0.72, 1.08, n_detail);

	ALBEDO = col;
	NORMAL_MAP = n_map;
	NORMAL_MAP_DEPTH = 0.85;
	ROUGHNESS = mix(clamp(0.88 - 0.10 * w_gyp + 0.06 * (1.0 - n_detail), 0.74, 0.95), 0.36, wet_band * 0.75);
	METALLIC = 0.0;
	SPECULAR = 0.14;
}
