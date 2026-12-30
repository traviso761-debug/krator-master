shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE BLACK THAT RUNS UPWARD, from the pool into the horn's bell: a rope of it, as thick as an arm, with beads in it that go the wrong way. A tube about y;
// `on`: 1 it rises, 0 there is none of it; `y0`, `y1`: from the pool to the bell.
uniform float t = 0.0;
uniform float on = 1.0;
uniform float y0 = -11.4;
uniform float y1 = -9.0;
uniform vec3 deep = vec3(0.0010, 0.0009, 0.0013);
uniform float up = 1.0;                // 1: upward, -1: it falls back
varying float yy;

float h(float x) { return fract(sin(x * 91.7) * 4375.5); }

void vertex() {
	float y = clamp((VERTEX.y - y0) / (y1 - y0), 0.0, 1.0);
	yy = y;
	float a = atan(VERTEX.z, VERTEX.x);
	float s = t * 1.3 * up;
	float bead = 0.0;
	for (int j = 0; j < 4; j++) {
		float c = fract(s * 0.22 + float(j) * 0.25 + h(float(j)) * 0.1);
		bead += exp(-(y - c) * (y - c) / (0.055 * 0.055)) * (0.55 + 0.45 * h(float(j) + 7.0));
	}
	float neck = 0.055 + 0.62 * exp(-y * 13.0) + 0.30 * exp(-(1.0 - y) * 9.0);
	float r = neck + 0.10 * bead * smoothstep(0.0, 0.2, y) + 0.010 * sin(a * 3.0 + y * 21.0 - s * 7.0);
	float shut = smoothstep(0.0, 1.0, on * 1.35 - abs(y - 0.0) * 0.35);
	r *= shut;
	vec2 sway = vec2(sin(y * 5.0 - s * 1.1), cos(y * 4.0 - s * 0.9)) * 0.05 * y * (1.0 - y) * 4.0;
	VERTEX = vec3(cos(a) * r + sway.x, mix(y0, y1, y), sin(a) * r + sway.y);
	float dr = (-0.62 * 13.0 * exp(-y * 13.0) + 0.30 * 9.0 * exp(-(1.0 - y) * 9.0)) / (y1 - y0);
	NORMAL = normalize(vec3(cos(a), -dr, sin(a)));
}

void fragment() {
	ALBEDO = deep;
	ROUGHNESS = 0.045;
	SPECULAR = 0.75;
}
