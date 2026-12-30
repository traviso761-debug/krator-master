shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// ICE THAT WAS RUNNING WHEN IT STOPPED (bn_z_course.gd: the fall, the beam, whatever hangs from an edge). It is dark where one looks into it and white where there is air in it:
// in threads down its length, in clouds inside it (they lie deeper than its face, and move against it as one goes by), along its rims. Rippled across, as an icicle is.
uniform vec3 deep = vec3(0.046, 0.070, 0.078);
uniform vec3 pale = vec3(0.50, 0.535, 0.55);
uniform float air = 0.62;
uniform float rough = 0.10;
uniform float wave = 0.75;
uniform float through = 0.20;      // how much of a light behind it comes through
varying vec3 wp;
varying vec3 wn;

float h1(vec3 p) { p = fract(mod(p, 512.0) * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h1(i), h1(i + vec3(1, 0, 0)), f.x), mix(h1(i + vec3(0, 1, 0)), h1(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h1(i + vec3(0, 0, 1)), h1(i + vec3(1, 0, 1)), f.x), mix(h1(i + vec3(0, 1, 1)), h1(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
vec3 turn(vec3 p) { return vec3(0.80 * p.x - 0.60 * p.z, p.y, 0.60 * p.x + 0.80 * p.z); }      // (or the cells of its clouds lie square to the room)
float face(vec3 p) { return 0.030 * vn(p * vec3(11.0, 1.3, 11.0)) + 0.0035 * sin(p.y * 46.0 + 5.0 * vn(p * vec3(6.0, 2.0, 6.0))); }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz + 300.0;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 n0 = normalize(wn);
	float e = 0.015;
	float a = face(wp);
	vec3 g = (vec3(face(wp + vec3(e, 0, 0)), face(wp + vec3(0, e, 0)), face(wp + vec3(0, 0, e))) - a) / e;
	vec3 n = normalize(n0 - wave * (g - n0 * dot(g, n0)));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float to = clamp(dot(n, v), 0.0, 1.0);
	vec3 r = refract(-v, n, 0.76);
	vec3 q1 = wp + r * 0.035, q2 = wp + r * 0.11;
	vec3 t1 = turn(q1), t2 = turn(turn(q1)) + 5.0;
	float w = 0.75 * smoothstep(0.42, 0.78, 0.68 * vn(turn(q2) * vec3(5.0, 1.7, 5.0) + 3.0) + 0.32 * vn(t2 * vec3(12.0, 4.1, 12.0)));
	w += 0.55 * smoothstep(0.46, 0.80, 0.66 * vn(t1 * vec3(27.0, 1.5, 27.0)) + 0.34 * vn(t2 * vec3(61.0, 3.4, 61.0)));
	float up = smoothstep(0.35, 0.85, n0.y);      // (what looks at the sky has rime on it, fine and even)
	w = mix(w, 0.20 + 0.95 * (0.42 * vn(t1 * 9.0) + 0.33 * vn(t2 * 23.0) + 0.25 * vn(turn(t2) * 57.0)), 0.75 * up);
	w += 0.30 * (1.0 - up) * smoothstep(0.80, 0.93, vn(q1 * 41.0));      // bubbles
	w = clamp(air * w + 0.60 * pow(1.0 - to, 2.6), 0.0, 1.0);
	ALBEDO = mix(deep, pale, w);
	ROUGHNESS = mix(rough, 0.50, w);
	SPECULAR = 0.42;
	BACKLIGHT = vec3(0.80, 0.95, 1.0) * through * (1.0 - 0.5 * w);
}
