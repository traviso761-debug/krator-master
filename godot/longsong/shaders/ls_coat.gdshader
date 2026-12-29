shader_type spatial;
render_mode diffuse_burley;
// LIME THROWN AT A WALL: every autumn, by the bucket, from the parapet down, for eight hundred years. It has run, and set while it ran; under it are rubble and the last coat but
// one. UV is in metres (u along the wall, v down from the world's nought), as ls_mason.gd lays it. `coat` its colour, `old` what shows where rain has worked at it.

uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean = vec3(0.55);
uniform vec3 coat = vec3(0.80, 0.765, 0.70);
uniform vec3 old = vec3(0.50, 0.46, 0.40);
uniform vec3 run = vec3(0.86, 0.83, 0.77);
uniform float tile = 3.1;
uniform float relief = 0.8;
uniform float wear = 0.5;
varying vec3 wp;
varying vec3 wn;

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
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	float d = length(VERTEX);
	float near = 1.0 - smoothstep(18.0, 80.0, d);
	vec2 uv = UV;
	vec3 t = texture(alb, uv / tile).rgb / mean;
	float lum = dot(t, vec3(0.333));
	vec3 n = texture(nrm, uv / tile).xyz * 2.0 - 1.0;
	// how it ran: threads a hand wide and some metres long, wandering a little
	float w = vnd(vec2(uv.x * 0.7, uv.y * 0.22)).x;
	vec3 a = vnd(vec2(uv.x * 5.5 + 1.6 * w, uv.y * 0.30));
	vec3 b = vnd(vec2(uv.x * 13.0 + 2.4 * w, uv.y * 0.75 + 9.0));
	float drip = a.x * 0.62 + b.x * 0.38;
	float patchy = vnd(uv * vec2(0.13, 0.09) + 3.0).x * 0.6 + vnd(uv * vec2(0.41, 0.23) + 7.0).x * 0.4;
	float rain = smoothstep(0.60, 0.86, drip * 0.62 + patchy * 0.46) * wear;
	vec3 c = coat * mix(1.0, lum, 0.45) * mix(0.90, 1.08, patchy);
	c = mix(c, run * mix(1.0, lum, 0.25), smoothstep(0.55, 0.78, a.x) * 0.55);
	c = mix(c, old * mix(0.8, 1.2, lum * 0.5), rain * 0.62);
	// near the foot of the house everything is a little earthy
	NORMAL_MAP = normalize(vec3(n.xy * relief * mix(0.5, 1.0, near) + vec2(-a.y * 0.020 * 5.5 * 0.62 - b.y * 0.006 * 13.0 * 0.38, 0.0) * near * 0.9, 1.0)) * 0.5 + 0.5;
	ALBEDO = clamp(c, vec3(0.0), vec3(0.92));
	ROUGHNESS = 0.93;
	SPECULAR = 0.16;
}
