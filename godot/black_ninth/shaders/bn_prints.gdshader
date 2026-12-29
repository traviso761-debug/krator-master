shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;
// WHERE HANDS HAVE BEEN (bn_z_course.gd, the wall beside the bell): a palm in ash. UV in metres from the middle of the palm, the thumb toward -x; with 4 added to x it
// has slipped, and goes down the wall in four streaks. How much ash there was, and where it held, is decided by the place, so that no two are alike.
uniform vec3 col = vec3(0.42, 0.40, 0.375);
uniform float k = 0.86;
varying vec3 wp;

float h1(vec2 p) { p = mod(p, 1024.0); return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}
float fb(vec2 p) { return 0.55 * vn(p) + 0.30 * vn(p * 2.1 + 7.1) + 0.15 * vn(p * 4.3 + 3.3); }
float cap(vec2 p, vec2 a, vec2 b) {
	vec2 d = b - a;
	return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0));
}
const vec4 FINGER[5] = {vec4(-0.030, 0.035, -0.040, 0.118), vec4(-0.007, 0.045, -0.008, 0.137), vec4(0.016, 0.042, 0.022, 0.126), vec4(0.036, 0.030, 0.050, 0.098), vec4(-0.030, -0.020, -0.082, 0.036)};
const float WIDE[5] = {0.0108, 0.0113, 0.0106, 0.0092, 0.0128};

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	bool slip = UV.x > 2.0;
	vec2 p = vec2(slip ? UV.x - 4.0 : UV.x, UV.y);
	vec2 at = vec2(wp.x + wp.z, wp.y);
	float n = fb(at * 95.0);
	float w = fb(at * 13.0 + 5.0);
	float a = 0.0;
	for (int i = 0; i < 5; i++) {
		vec2 s = FINGER[i].xy;
		vec2 t = FINGER[i].zw;
		float u = dot(p - s, t - s) / dot(t - s, t - s);
		float pad = mix(0.60 + 0.40 * cos(18.85 * (u - 0.14)), 1.0, smoothstep(0.80, 0.96, u));      // three pads, and the last of them presses hardest
		a = max(a, pad * (1.0 - smoothstep(WIDE[i] - 0.0030, WIDE[i] + 0.0022, cap(p, s, t) + 0.005 * (n - 0.5))));
		if (slip && i < 4) {
			float down = t.y - p.y;
			float x = abs(p.x - t.x - 0.012 * sin(down * 9.0 + float(i)));
			a = max(a, step(0.0, down) * exp(-max(down, 0.0) / 0.24) * (1.0 - smoothstep(0.004, WIDE[i], x)) * (0.35 + 0.9 * fb(vec2(at.x * 260.0, at.y * 9.0))));
		}
	}
	float palm = 1.0 - smoothstep(0.038, 0.044, cap(p, vec2(-0.012, -0.020), vec2(0.012, 0.030)) + 0.008 * (n - 0.5));
	palm *= mix(0.22, 1.0, smoothstep(0.010, 0.033, length((p - vec2(0.006, 0.000)) * vec2(1.0, 0.75))));      // (the hollow of the hand does not touch)
	a = max(a, palm);
	a *= smoothstep(0.24, 0.56, 0.60 * w + 0.52 * n);
	ALBEDO = col * (0.8 + 0.4 * n);
	ALPHA = clamp(a * k, 0.0, 1.0);
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
}
