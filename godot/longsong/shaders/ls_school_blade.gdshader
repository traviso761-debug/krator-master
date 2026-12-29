shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// ONE BLADE OF LIGHT (ls_z_school.gd): no thicker than a hand, and as long as the room. Whoever stands in it does not see it; the farther one stands to its side the fainter it is,
// and from nearly behind it, it is a line. UV: along it, and up (0 its lower edge, 1 its upper)
uniform vec3 tint = vec3(1.0, 0.95, 0.86);
uniform float energy = 0.019;
uniform float up = 1.0;
varying vec3 wp;

float h3(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float n3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float through = 1.0 / max(abs(dot(normalize(NORMAL), VIEW)), 0.12);
	float edge = smoothstep(0.0, 0.22, UV.y) * smoothstep(1.0, 0.78, UV.y);
	vec3 q = wp * vec3(1.0, 1.0, 1.0) + vec3(0.0, -TIME * 0.012, TIME * 0.017);
	float air = 0.45 + 1.10 * n3(q * 0.9) * n3(q * 2.3 + 4.0) * 2.0;
	float mote = smoothstep(0.985, 1.0, n3(wp * 62.0 + vec3(0.0, -TIME * 0.35, TIME * 0.21)));
	ALBEDO = tint * energy * up * edge * (through * air + mote * 5.0) * mix(1.0, 0.65, UV.x);
}
