shader_type spatial;
render_mode cull_back, diffuse_burley, specular_disabled;
// COLOR (the drifts and scars of kf_scrap.gd): r under 1, rust washed into the sand; g under 1, bare stone. The terrain has none, so it reads white.
// Desert ground for the crash sites: dune ripples near, stony patches, bare rock where it is steep, salt where `salt` is set.
uniform float haze = 75000.0;
uniform vec3 haze_col = vec3(0.60, 0.67, 0.72);
uniform float salt = 0.0;
varying vec3 wp;
varying vec3 wn;
varying flat vec3 eye;
uniform sampler2D sand_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pave_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pave_n : filter_linear_mipmap_anisotropic, repeat_enable;

float h21(vec2 p) {
	vec3 q = fract(mod(p, 8192.0).xyx * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float n2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1, 0)), u.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), u.x), u.y);
}
void vertex() {
	vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	wn = NORMAL;
	wp = w.xyz;
	eye = MAIN_CAM_INV_VIEW_MATRIX[3].xyz;                                     // the player's eye in the shadow passes too
	vec2 d = w.xz - eye.xz;
	w.y -= dot(d, d) / 9600000.0;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * w;
	VERTEX = (inverse(MODEL_MATRIX) * w).xyz;
}
void fragment() {
	vec2 p = wp.xz;
	float dist = distance(wp, eye);
	float big = n2(p / 900.0) * 0.6 + n2(p / 230.0) * 0.4;
	float mid = n2(p / 37.0) * 0.6 + n2(p / 9.0) * 0.4;
	float near = 1.0 - smoothstep(20.0, 160.0, dist);
	float peb = mix(0.5, n2(p * 4.0) * 0.5 + n2(p * 17.0) * 0.5, near);
	vec3 sand = mix(vec3(0.42, 0.265, 0.165), vec3(0.54, 0.375, 0.250), big);
	vec3 stony = vec3(0.265, 0.180, 0.130);
	vec3 c = mix(sand, stony, smoothstep(0.48, 0.70, mid * 0.6 + big * 0.4) * 0.65 * (1.0 - 0.7 * smoothstep(400.0, 3000.0, dist)));
	c = mix(c, vec3(0.300, 0.190, 0.140), smoothstep(0.10, 0.35, 1.0 - normalize(wn).y));
	c = mix(c, vec3(0.56, 0.53, 0.49) * (0.80 + 0.3 * mid), salt * smoothstep(0.30, 0.45, big * 0.5 + mid * 0.5));
	c *= 0.70 + 0.60 * peb;
	// close up: gravelly sand, and desert pavement where the stony patches are
	float close = (1.0 - smoothstep(40.0, 420.0, dist)) * (1.0 - 0.7 * salt);
	vec2 push = vec2(0.0);
	float stone = 1.0 - COLOR.g;
	if (close > 0.0) {
		float pave = smoothstep(0.50, 0.66, mid * 0.6 + big * 0.4 + 0.10 * (n2(p / 2.3) - 0.5)) * (1.0 - stone);
		vec2 turn = vec2(p.x * 0.83 - p.y * 0.56, p.x * 0.56 + p.y * 0.83);
		vec3 s1 = mix(texture(sand_a, p / 3.1).rgb, texture(sand_a, turn / 11.0).rgb, 0.45) / vec3(0.293, 0.160, 0.070);
		vec3 s2 = mix(texture(pave_a, p / 2.4).rgb, texture(pave_a, turn / 7.0).rgb, 0.35) / vec3(0.227, 0.133, 0.078);
		c *= mix(vec3(1.0), clamp(mix(s1, s2, pave), 0.2, 2.4), close);
		push = mix((texture(sand_n, p / 3.1).rg * 2.0 - 1.0) * 0.8, texture(pave_n, p / 2.4).rg * 2.0 - 1.0, pave) * (1.0 - smoothstep(20.0, 120.0, dist));
	}
	c = mix(c, vec3(0.300, 0.205, 0.145) * (0.6 + 0.4 * mid + 0.5 * peb), stone);
	c = mix(c, vec3(0.255, 0.092, 0.040) * (0.75 + 0.5 * peb), (1.0 - COLOR.r) * 0.85);
	float t = exp(-dist / haze);
	ALBEDO = c * t;
	EMISSION = haze_col * (1.0 - t);
	float rip = (1.0 - smoothstep(14.0, 60.0, dist)) * (1.0 - salt) * COLOR.g * 0.20 * cos((p.x * 0.8 + p.y * 0.6 + 1.6 * n2(p * 0.13) + 0.12 * n2(p * 1.1)) * 21.0) * smoothstep(0.35, 0.65, n2(p / 14.0));
	vec3 n = normalize(wn + vec3(push.x, 0.0, push.y) + vec3(rip * 0.8 + (n2(p / 3.0) - 0.5) * 0.3 * near, 0.0, rip * 0.6 + (n2(p.yx / 3.0) - 0.5) * 0.3 * near));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = 1.0;
}
