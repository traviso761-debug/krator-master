shader_type spatial;
render_mode cull_back, unshaded;
// THE SEAS OF THE MAP: a sheet of glass, under it a hand of water, and under that the lamps. Shallow it is as green as a bottle, deep it is the Order's blue. `field`: how high the
// boards stand (r: metres over the table's top), over a square of `half` metres either way. Three lakes in the south have salts in them.
uniform sampler2D field : filter_linear, repeat_disable;
uniform vec2 mid = vec2(56.2, 142.3);
uniform float span = 6.0;
uniform float level = 0.13;
uniform float deep = 0.11;
uniform vec4 salts[3];                  // x, z (from the middle), how wide, which
uniform float energy = 1.0;
instance uniform float dim = 1.0;
varying vec3 wp;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 p = wp.xz - mid;
	float d = clamp((level - texture(field, p / (2.0 * span) + 0.5).r) / deep, 0.0, 1.0);
	float t = mod(TIME, 4096.0);
	float w = vn(p * 3.1 + vec2(t * 0.11, -t * 0.07)) + 0.6 * vn(p * 7.3 - vec2(t * 0.13, t * 0.09));
	float line = pow(1.0 - abs(w / 1.6 * 2.0 - 1.0), 7.0);      // (the light that moves over a wall beside water)
	vec3 c = mix(vec3(0.42, 0.95, 0.74), vec3(0.05, 0.50, 0.72), smoothstep(0.0, 0.45, d));
	c = mix(c, vec3(0.010, 0.080, 0.42), smoothstep(0.35, 1.0, d));
	for (int j = 0; j < 3; j++) {
		float k = 1.0 - smoothstep(salts[j].z * 0.75, salts[j].z, length((p - salts[j].xy) * vec2(0.55, 1.0)));
		vec3 s = salts[j].w < 0.5 ? vec3(0.95, 0.66, 0.10) : (salts[j].w < 1.5 ? vec3(0.95, 0.30, 0.34) : vec3(0.20, 0.80, 0.52));
		c = mix(c, s * mix(1.0, 0.55, d), k);
	}
	float down = clamp(normalize(mat3(INV_VIEW_MATRIX) * VIEW).y, 0.0, 1.0);
	ALBEDO = c * energy * dim * (0.80 + 0.55 * line * (1.0 - 0.6 * d)) * mix(0.62, 1.0, pow(down, 0.6));
	FOG = vec4(0.0);
}
