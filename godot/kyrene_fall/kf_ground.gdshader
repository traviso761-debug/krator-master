shader_type spatial;
render_mode cull_back, diffuse_burley, specular_disabled;
// Desert ground for the crash sites: dune ripples near, stony patches, bare rock where it is steep, salt where `salt` is set.
uniform float haze = 75000.0;
uniform vec3 haze_col = vec3(0.60, 0.67, 0.72);
uniform float salt = 0.0;
varying vec3 wp;
varying vec3 wn;
varying flat vec3 eye;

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
	float t = exp(-dist / haze);
	ALBEDO = c * t;
	EMISSION = haze_col * (1.0 - t);
	float rip = near * (1.0 - salt) * 0.16 * cos((p.x * 0.8 + p.y * 0.6 + 3.0 * n2(p * 0.35)) * 21.0) * smoothstep(0.35, 0.65, n2(p / 14.0));
	vec3 n = normalize(wn + vec3(rip * 0.8 + (n2(p / 3.0) - 0.5) * 0.3 * near, 0.0, rip * 0.6 + (n2(p.yx / 3.0) - 0.5) * 0.3 * near));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = 1.0;
}
