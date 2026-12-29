shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE WINDOWS OF THE SHAFT (ls_z_stacks.gd). Slabs of alabaster a finger thick, and behind them daylight that has come down forty metres; and in the middle of every one of them, whichever
// one stands before, the sand: a shadow without an edge, that never stops. UV in metres from the window's middle, up is negative.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 glow = vec3(1.0, 0.88, 0.70);
uniform float energy = 1.0;
uniform float tile = 1.9;
uniform float slab = 0.76;               // the slabs' height
uniform float hw = 0.61;                 // half the window's breadth
uniform float top = 5.5;
uniform float sand = 0.50;
varying flat float own;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void vertex() { own = floor(atan(VERTEX.x, -VERTEX.z) / 6.2831853 * 16.0 + 24.5); }      // (which of the sixteen it is)

void fragment() {
	vec2 m = vec2(UV.x, -UV.y);
	float row = floor(m.y / slab + 0.5 * step(0.5, h1(vec2(own, 2.0))));
	float seam = abs(fract(m.y / slab + 0.5 * step(0.5, h1(vec2(own, 2.0))) + 0.5) - 0.5) * slab;
	vec2 at = vec2(h1(vec2(row, own)), h1(vec2(own, row + 9.0))) * 5.0;
	vec2 g = m / tile + at;
	vec3 a = textureGrad(alb, g, dFdx(m) / tile, dFdy(m) / tile).rgb;
	vec3 b = textureGrad(alb, g * 0.37 + 0.31, dFdx(m) / tile * 0.37, dFdy(m) / tile * 0.37).rgb;
	float thin = dot(a, vec3(0.3, 0.55, 0.15)) * 0.62 + dot(b, vec3(0.3, 0.55, 0.15)) * 0.38;
	float t = pow(clamp(thin / 0.74, 0.0, 1.25), 2.4);
	vec3 tone = mix(vec3(1.0, 0.46, 0.17), vec3(1.0, 0.95, 0.86), clamp(t * 1.0 - 0.04, 0.0, 1.0));      // (where it is thick it goes to honey)
	// the sand: what is left of a line seen through stone
	float q = m.x + 0.012 * sin(m.y * 0.9 + TIME * 0.6) + 0.006 * sin(m.y * 3.1 - TIME * 1.7);
	float line = exp(-q * q / (2.0 * 0.075 * 0.075)) * 0.7 + exp(-q * q / (2.0 * 0.028 * 0.028)) * 0.5;
	float run = 0.60 + 0.40 * vn(vec2(q * 26.0, m.y * 1.7 + TIME * 6.0)) + 0.25 * (vn(vec2(q * 60.0, m.y * 5.0 + TIME * 14.0)) - 0.5);
	float shade = 1.0 - sand * line * run;
	float mid = 1.0 - 0.42 * smoothstep(0.10, hw, abs(m.x));
	float high = mix(0.62, 1.0, smoothstep(0.0, top, m.y));                         // it comes from above
	float lead = 1.0 - smoothstep(0.004, 0.004 + max(fwidth(m.y), 0.003), seam);
	vec3 e = glow * tone * energy * t * shade * mid * high * (0.90 + 0.20 * h1(vec2(row, own + 40.0)));
	EMISSION = e * (1.0 - 0.9 * lead);
	ALBEDO = a * vec3(0.52, 0.46, 0.38) * (1.0 - 0.8 * lead);
	ROUGHNESS = 0.36;
	SPECULAR = 0.35;
}
