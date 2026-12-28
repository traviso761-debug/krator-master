shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// LIGHT THROWN FROM A MIRROR, seen in the ice that hangs in the air at this height: a soft-edged shaft (brightest where one looks
// through the most of it), with slow drifts in it and here and there a crystal catching. k: how much is thrown.
uniform float k = 1.0;
uniform vec3 col = vec3(1.0, 0.91, 0.74);
uniform float dens = 0.055;
uniform float scale = 0.22;
uniform vec2 near_m = vec2(1.5, 9.0);      // it fades as one comes to it, between these metres (in a room six metres across the first pair leaves nothing of it)
uniform float rise = 0.0;      // metres over which a shaft comes up out of what throws it (its v counts them; 0: a cut end, as at a window)
varying vec3 wp;

float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float f = abs(dot(normalize(NORMAL), VIEW));
	vec3 q = wp * scale + vec3(0.11, -0.05, 0.07) * TIME;
	float n = vn(q) * 0.6 + vn(q * 2.7 + 4.0) * 0.4;
	float near = abs(PROJECTION_MATRIX[1][1]) > 40.0 ? 2.5 : smoothstep(near_m.x, near_m.y, -VERTEX.z);      // (in a section the cut runs along it, and there it is the line the drawing is about)
	float up = rise > 0.0 ? smoothstep(0.0, rise, -UV.y) : 1.0;
	ALBEDO = col * k * dens * f * f * (0.45 + 1.1 * n) * near * up;
}
