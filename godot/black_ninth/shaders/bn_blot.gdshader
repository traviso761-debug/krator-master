shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT HAS BEEN SPILT, OR HAS MELTED (bn_tread.gd, blot and hem): ink, soot, the damp round a patch of snow, the snow's own ragged rim. length(UV): 0 where it is whole,
// 1 where it is gone at the latest; how it gets there is decided by the place it lies in, so that no two are alike.
uniform vec3 col = vec3(0.0075, 0.0075, 0.0085);
uniform float k = 0.66;
uniform float rough = 0.10;
uniform float spec = 0.5;
uniform float edge = 0.55;      // over how much of it it fades
uniform float wob = 0.55;       // how ragged it is
uniform float grain = 1.0;
varying vec3 wp;

float h1(vec2 p) { p = mod(p, 1024.0); return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}
const mat2 T = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));      // (each octave turned, or its cells lie square to the room)
float fb(vec2 p) {
	float s = 0.5 * vn(p);
	p = T * p * 2.1 + 7.1; s += 0.28 * vn(p);
	p = T * p * 2.1 + 3.3; s += 0.14 * vn(p);
	p = T * p * 2.1 + 1.7;
	return s + 0.08 * vn(p);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float n = fb(wp.xz * 2.7 * grain + 3.0);
	float a = 1.0 - smoothstep(1.0 - edge, 1.0, length(UV) + wob * (n - 0.36));
	a *= smoothstep(1.0, 0.90, length(UV));      // (never cut off by its own outline)
	ALBEDO = col * (0.85 + 0.3 * n);
	ALPHA = clamp(a * k, 0.0, 1.0);
	ROUGHNESS = rough;
	SPECULAR = spec;
}
