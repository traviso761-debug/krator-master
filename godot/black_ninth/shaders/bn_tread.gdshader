shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx, shadows_disabled;
// WHERE FEET GO: a strip laid a few millimetres over a floor (bn_tread.gd) that takes the gloss off it, thickest in the middle, gone at its edges and at both ends;
// or, kind 1, the dust that lies in a corner because nobody ever turns round in it. UV.x: -1..1 across (kind 1: 0 in the corner, 1 where it ends); UV.y: metres from
// the nearer end.
uniform vec3 col = vec3(0.034, 0.029, 0.024);
uniform float k = 0.62;
uniform float rough = 0.78;
uniform float grain = 1.0;
uniform int kind = 0;
varying vec3 wp;

float h1(vec2 p) { p = mod(p, 1024.0); return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}
float fb(vec2 p) { return 0.5 * vn(p) + 0.28 * vn(p * 2.1 + 7.1) + 0.14 * vn(p * 4.3 + 3.3) + 0.08 * vn(p * 9.1 + 1.7); }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (abs(NORMAL.y) < 0.5) {      // (on a wall, where hands go and not feet: along it, and up)
		wp = vec3(wp.x + wp.z, wp.y, wp.y);
	}
}

void fragment() {
	float n = fb(wp.xz * 2.7 * grain + 3.0);
	float a;
	if (kind == 0) {
		a = 1.0 - smoothstep(0.30, 1.0, abs(UV.x) + 0.55 * (n - 0.5));
		a *= smoothstep(0.0, 0.8, UV.y + 0.5 * (n - 0.5));
		a *= 0.30 + 0.90 * smoothstep(0.32, 0.66, fb(wp.xz * 1.1 + 11.0));      // (in patches: a strip as even as a carpet is a carpet)
	} else {
		a = 1.0 - smoothstep(0.05, 1.0, UV.x + 0.45 * (n - 0.5));
		a *= 0.55 + 0.8 * fb(wp.xz * 6.0);
	}
	a *= 0.80 + 0.35 * vn(wp.xz * 37.0);
	ALBEDO = col * (0.85 + 0.3 * n);
	ALPHA = clamp(a * k, 0.0, 1.0);
	ROUGHNESS = rough;
	SPECULAR = 0.15;
}
