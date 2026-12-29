shader_type spatial;
render_mode specular_schlick_ggx, diffuse_burley;
// STILL WATER: dark, and what stands behind it stands in it. It is solid (the engine's own mirroring of what is on the picture only works on what is not glass); two slow swells and
// a finer one go over it, and nothing else; but for the rings of whatever has just touched it. UV x goes from bank to bank (-1..1) where the builder has said so: shallow water shows its bed.

uniform vec3 deep = vec3(0.012, 0.022, 0.021);
uniform vec3 bed = vec3(0.060, 0.058, 0.036);
uniform float rough = 0.035;
uniform float wave = 0.016;
uniform float shallow = 0.0;
uniform float flow = 0.0;
uniform float breath = 1.0;             // how much a breath of wind dulls it where it goes over
uniform vec4 drops[8];                  // rings: x, z, when (in the seconds of `now`), how hard
uniform float now = 0.0;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float h21(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

// value and slope of a smooth noise
vec3 vnd(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	vec2 du = 30.0 * f * f * (f * (f - 2.0) + 1.0);
	float a = h21(i);
	float b = h21(i + vec2(1.0, 0.0));
	float c = h21(i + vec2(0.0, 1.0));
	float d = h21(i + vec2(1.0, 1.0));
	return vec3(a + (b - a) * u.x + (c - a) * u.y + (a - b - c + d) * u.x * u.y,
		du * (vec2(b - a, c - a) + (a - b - c + d) * u.yx));
}

void fragment() {
	float d = length(VERTEX);
	vec2 p = wp.xz;
	float t = TIME;
	vec2 g = vec2(0.0);
	g += vnd(p * 0.37 + vec2(0.11, 0.07) * t).yz * 0.55;
	g += vnd(mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p * 1.1 - vec2(0.17, 0.05) * t).yz * 0.32;
	g += vnd(mat2(vec2(0.28, 0.96), vec2(-0.96, 0.28)) * p * 3.7 + vec2(0.3, 0.24) * t).yz * 0.16 * (1.0 - smoothstep(20.0, 90.0, d));
	float cat = smoothstep(0.52, 0.74, vnd(p * 0.031 + 0.012 * t).x);      // (a breath of wind goes over part of it)
	g *= wave * mix(0.35, mix(0.8, 2.2, breath), cat) * mix(1.0, 0.35, smoothstep(60.0, 500.0, d));
	for (int i = 0; i < 8; i++) {
		float age = now - drops[i].z;
		if (drops[i].w <= 0.0 || age < 0.0 || age > 7.0) { continue; }
		vec2 v = p - drops[i].xy;
		float r = length(v) + 1e-4;
		float s = r - 0.62 * age;
		g += v / r * drops[i].w * cos(s * 34.0) * exp(-s * s / (0.05 + 0.03 * age)) * exp(-0.55 * age) / (1.0 + 1.1 * r);
	}
	vec3 n = normalize(vec3(-g.x, 1.0, -g.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float edge = shallow * smoothstep(0.62, 1.0, abs(UV.x));
	ALBEDO = mix(deep, bed, edge);
	ROUGHNESS = rough + 0.06 * cat * breath;
	SPECULAR = 0.5;
	METALLIC = 0.0;
}
