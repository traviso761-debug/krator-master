// Krator Ancient Megalith shader: dark cyclopean stone fused with oxidized bronze / verdigris circuit inlays
// and rare faint glowing trace lines. Used across Krator; concentrated in the Hill Talei upland.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D rock_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D inlay_tex : filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec2 rock_tile_m = vec2(2.6, 2.6);
uniform vec2 inlay_tile_m = vec2(4.4, 4.4);
uniform vec3 stone_tint = vec3(0.20, 0.21, 0.23);
uniform vec3 metal_bronze = vec3(0.24, 0.19, 0.11);
uniform vec3 metal_verdigris = vec3(0.05, 0.23, 0.19);
uniform float inlay_strength = 0.55;
uniform float metallic_base = 0.08;
uniform vec3 glow_col = vec3(0.18, 0.90, 0.84);
uniform float glow_strength = 0.0;
uniform float activity_duty = 0.24;
uniform float cycle_rate = 0.09;
uniform float flicker_amt = 0.36;
uniform float lunar_mode = 0.0;
uniform float lunar_phase = 0.65;

varying vec3 v_wp;
varying vec3 v_wn;
varying vec3 v_ln;
varying vec3 v_pm;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
	           mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float megalith_activity(vec3 wp, float t) {
	vec2 cell = floor(wp.xz / 14.0);
	float r0 = hash21(cell + vec2(3.1, 7.3));
	float r1 = hash21(cell + vec2(19.7, 41.3));
	float r2 = hash21(cell + vec2(53.9, 11.1));
	if (lunar_mode > 0.5) {
		float moon_level = smoothstep(0.04, 0.96, clamp(lunar_phase, 0.0, 1.0));
		float shimmer = 0.90 + 0.10 * sin(t * 0.65 + r0 * 6.2831853 - wp.y * 0.25);
		float n_l = vnoise(vec2(t * 1.4 + r1 * 19.0, r2 * 13.0));
		return moon_level * shimmer * mix(1.0, 0.72 + 0.28 * n_l, clamp(flicker_amt, 0.0, 1.0));
	}
	float spd1 = cycle_rate * (0.55 + 0.90 * r0);
	float spd2 = cycle_rate * (0.31 + 0.77 * r1);
	float w1 = 0.5 + 0.5 * sin(t * spd1 + r0 * 6.2831853);
	float w2 = 0.5 + 0.5 * sin(t * spd2 + r1 * 6.2831853 + 1.7);
	float env = 0.62 * w1 + 0.38 * w2;
	float lo = clamp(activity_duty, 0.0, 0.92);
	float hi = clamp(lo + 0.36, lo + 0.05, 0.99);
	float macro = smoothstep(lo, hi, env);
	float n_slow = vnoise(vec2(t * 1.15 + r1 * 23.0, r0 * 37.0));
	float n_fast = vnoise(vec2(t * 8.40 + r2 * 41.0, r1 * 29.0));
	float drop = smoothstep(0.18 * flicker_amt, 0.34 * flicker_amt + 0.02, n_fast + macro * 0.45);
	float sputter = mix(1.0, (0.35 + 0.65 * n_slow) * (0.40 + 0.60 * n_fast) * drop, clamp(flicker_amt, 0.0, 1.0));
	float trace_wave = 0.86 + 0.14 * sin(t * 1.8 - wp.y * 0.45 + r0 * 6.2831853);
	return macro * sputter * trace_wave;
}

void vertex() {
	vec3 msc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	v_pm = VERTEX * msc;
	v_ln = normalize(NORMAL);
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 ln = normalize(v_ln);
	vec3 an = abs(ln);
	vec3 bw = an * an;
	bw = bw * bw;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);

	vec2 inv_r = 1.0 / max(rock_tile_m, vec2(0.1));
	vec2 uv_x = vec2(v_wp.z, -v_wp.y) * inv_r;
	vec2 uv_y = v_wp.xz * inv_r;
	vec2 uv_z = vec2(v_wp.x, -v_wp.y) * inv_r;

	vec3 rcol = (texture(rock_albedo, uv_x).rgb * bw.x
	           + texture(rock_albedo, uv_y).rgb * bw.y
	           + texture(rock_albedo, uv_z).rgb * bw.z) * stone_tint;

	vec2 inv_i = 1.0 / max(inlay_tile_m, vec2(0.1));
	vec2 in_x = vec2(v_wp.z, -v_wp.y) * inv_i;
	vec2 in_y = v_wp.xz * inv_i;
	vec2 in_z = vec2(v_wp.x, -v_wp.y) * inv_i;
	vec2 inlay = texture(inlay_tex, in_x).rg * bw.x
	           + texture(inlay_tex, in_y).rg * bw.y
	           + texture(inlay_tex, in_z).rg * bw.z;

	float metal_m = smoothstep(0.25, 0.72, inlay.r) * inlay_strength;
	float trace_m = smoothstep(0.30, 0.80, inlay.g);
	float patina = vnoise(v_wp.xz * 0.35 + vec2(v_wp.y * 0.28));
	vec3 mcol = mix(metal_bronze, metal_verdigris, smoothstep(0.28, 0.72, patina));

	// Lichen/moss weathering on top shelves of ancient stone
	float up = smoothstep(0.55, 0.88, normalize(v_wn).y);
	float moss = up * smoothstep(0.45, 0.78, vnoise(v_wp.xz * 0.9)) * 0.55;
	vec3 col = mix(rcol, vec3(0.08, 0.13, 0.05), moss);

	ALBEDO = mix(col, mcol, metal_m * (1.0 - moss * 0.5));
	METALLIC = mix(metallic_base, 0.78, metal_m);
	ROUGHNESS = mix(0.84, 0.34, metal_m);
	SPECULAR = mix(0.42, 0.65, metal_m);

	if (glow_strength > 0.001) {
		float act = megalith_activity(v_wp, TIME);
		EMISSION = glow_col * trace_m * glow_strength * act;
	}

	vec2 nx = (texture(rock_normal, uv_x).rg * 2.0 - 1.0);
	vec2 ny = (texture(rock_normal, uv_y).rg * 2.0 - 1.0);
	vec2 nz = (texture(rock_normal, uv_z).rg * 2.0 - 1.0);
	vec3 dp_loc = vec3(0.0, -nx.y, nx.x * sign(ln.x)) * bw.x
	            + vec3(ny.x, 0.0, ny.y) * bw.y
	            + vec3(nz.x * sign(ln.z), -nz.y, 0.0) * bw.z;
	mat3 m_rot = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
	NORMAL = normalize(NORMAL + (mat3(VIEW_MATRIX) * m_rot * dp_loc) * 0.65);
}
