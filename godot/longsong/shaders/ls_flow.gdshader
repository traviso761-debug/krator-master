shader_type spatial;
render_mode specular_schlick_ggx, diffuse_burley, depth_draw_opaque;
// RUNNING WATER, in a channel a hand wide or down the middle of a stair. UV x is metres across it, UV y metres along the way it goes. Where it lies flat it is dark and one sees the stone
// under it; where it goes over an edge it is white. It is solid: a sheet of glass before a stone wall is a sheet of glass, but a hand's depth of quick water is mostly what is in it.

uniform float speed = 1.5;
uniform float white = 0.10;
uniform float falls = 0.0;
uniform vec3 bed = vec3(0.060, 0.056, 0.047);
varying float steep;

float h21(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

vec3 vnd(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	vec2 du = 30.0 * f * f * (f * (f - 2.0) + 1.0);
	float a = h21(i);
	float b = h21(i + vec2(1.0, 0.0));
	float c = h21(i + vec2(0.0, 1.0));
	float d = h21(i + vec2(1.0, 1.0));
	return vec3(a + (b - a) * u.x + (c - a) * u.y + (a - b - c + d) * u.x * u.y, du * (vec2(b - a, c - a) + (a - b - c + d) * u.yx));
}

void vertex() {
	steep = 1.0 - smoothstep(0.35, 0.92, abs(normalize(MODEL_NORMAL_MATRIX * NORMAL).y));
}

void fragment() {
	float d = length(VERTEX);
	float t = mod(TIME, 1800.0);
	float s = speed * mix(1.0, 1.7, steep);
	vec2 p = vec2(UV.x, UV.y - s * t);
	// threads that go with it, and what stands still while it goes over it (a stone, an edge)
	vec3 a = vnd(p * vec2(17.0, 1.3));
	vec3 b = vnd(p * vec2(39.0, 3.4) + 17.0);
	vec3 c = vnd(vec2(UV.x * 9.0, UV.y * 2.2 - 0.35 * t) + 5.0);
	float k = 1.0 - smoothstep(8.0, 60.0, d);
	vec2 g = (a.yz * vec2(17.0, 1.3) * 0.022 + b.yz * vec2(39.0, 3.4) * 0.007 + c.yz * vec2(9.0, 2.2) * 0.020) * mix(0.25, 1.0, k);
	NORMAL_MAP = normalize(vec3(-g.x, -g.y, 1.0)) * 0.5 + 0.5;
	float foam = smoothstep(0.62, 0.90, a.x * 0.55 + b.x * 0.30 + c.x * 0.25);
	float over = max(falls * steep, 0.0);
	float w = clamp(foam * white * (0.45 + 0.8 * c.x) + over * smoothstep(0.18, 0.62, a.x * 0.6 + b.x * 0.4), 0.0, 1.0);
	ALBEDO = mix(bed * mix(0.55, 1.25, c.x), vec3(0.62, 0.66, 0.66), w);
	ROUGHNESS = mix(0.07, 0.55, w);
	SPECULAR = 0.5;
}
