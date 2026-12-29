shader_type spatial;
render_mode unshaded, blend_mul, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// WHAT THE SAND TAKES OUT OF ITS OWN LIGHT (ls_z_deep.gd): on the end wall of every bay lies a round light, and down the middle of that, all day, goes the shade of what falls.
// UV in metres from the light's middle, up is negative; `hw`: the light's own radius.
uniform float hw = 1.5;
uniform float dark = 0.50;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void fragment() {
	vec2 m = vec2(UV.x, -UV.y);
	float q = m.x + 0.030 * sin(m.y * 0.9 + TIME * 0.5) + 0.012 * sin(m.y * 2.7 - TIME * 1.3);
	float line = 0.75 * exp(-q * q / (2.0 * 0.115 * 0.115)) + 0.45 * exp(-q * q / (2.0 * 0.040 * 0.040));
	float run = 0.45 + 0.35 * vn(vec2(q * 13.0, m.y * 1.1 + TIME * 4.2)) + 0.35 * vn(vec2(q * 34.0 + 7.0, m.y * 3.1 + TIME * 9.0));
	float in_ = 1.0 - smoothstep(hw * 0.86, hw * 1.02, length(m));
	ALBEDO = vec3(1.0 - clamp(dark * line * run, 0.0, 0.85) * in_);
}
