shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
// LIGHT THROWN UP OFF WATER onto a vault or a wall: laid a finger's breadth in front of it. UV in metres.
uniform vec3 col = vec3(1.0, 0.86, 0.62);
uniform float energy = 0.35;
uniform float scale = 0.9;
uniform float speed = 0.22;
uniform vec3 at = vec3(0.0);            // the water's middle, in the world; reach: how far from it the light gets
uniform float reach = 9.0;
uniform float by_sun = 0.0;             // 1: it is the sun's own light and goes with it
uniform vec2 fade = vec2(1000.0, 1001.0);      // between these heights it dies away
global uniform vec3 cd_sun;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h1(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
// where the light is folded over itself it is bright: two sheets of folds that slide over one another, broad here and a hair's breadth there
float web(vec2 p, float t) {
	vec2 w = vec2(vn(p * 0.7 + vec2(0.0, t * 0.23)), vn(p * 0.7 + vec2(5.2, 40.0 - t * 0.19))) * 1.9;
	float a = 1.0 - abs(2.0 * vn(p + w + vec2(t * 0.11, 0.0)) - 1.0);
	float b = 1.0 - abs(2.0 * vn(p * 1.31 - w.yx + vec2(30.7, t * 0.13)) - 1.0);
	return 0.55 * pow(a, 9.0) + 0.55 * pow(b, 9.0) + 1.1 * pow(a * b, 5.0) + 0.10 * a * b;
}
void fragment() {
	float d = distance(wp, at);
	float up = 1.0 - smoothstep(fade.x, fade.y, wp.y);
	ALBEDO = col * energy * mix(vec3(1.0), cd_sun, by_sun) * web(UV * scale * 3.0, TIME * speed * 6.0) * smoothstep(reach, reach * 0.25, d) * up * up;
}
