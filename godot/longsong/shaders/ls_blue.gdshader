shader_type spatial;
render_mode unshaded, blend_mul, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// THE ORDER'S BLUE: glass, and nothing else. What is behind it is seen through it, and so is what would hurt
uniform vec3 blue = vec3(0.045, 0.16, 0.98);
uniform float thin = 0.14;
varying vec2 uv;
float h1(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex() { uv = UV; }
void fragment() {
	float t = 0.55 * vn(uv * vec2(1.1, 7.0)) + 0.45 * vn(uv * vec2(5.0, 23.0));      // (drawn by hand: thicker here and there)
	ALBEDO = pow(blue, vec3(mix(1.0 - thin * 2.0, 1.0 + thin * 2.0, t)));
}
