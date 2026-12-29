shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_disabled;
// WHAT IS ON THE STAIR WALL OF THE WATCH (ls_z_hours.gd): strokes in charcoal, seven and one across, a hand's breadth beside a hand's breadth from the foot of the stair to where it
// stops. The oldest have been leant on so long that they are hardly there. UV in metres: along the stair, and up from the strip's foot (its rows climb with the steps, its strokes stand).
uniform float wide = 0.0336;      // one eight, and the gap after it
uniform float high = 0.026;
uniform float end_u = 19.9;
uniform float rows = 62.0;
uniform float left_out = 24.0;    // so many eights are still free in the last column
uniform float strong = 0.80;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 c = vec2(floor(UV.x / wide), floor(UV.y / high));
	vec2 f = vec2(UV.x - c.x * wide, UV.y - c.y * high);
	float last = floor(end_u / wide);
	float t = clamp(c.x / last, 0.0, 1.0);
	// who held the coal: some ten columns to each of them, that is some fourteen years
	float who = floor((c.x + 3.0 * h1(vec2(c.y * 0.05, 3.0))) / 10.0);
	float lean = mix(-0.16, 0.20, h1(vec2(who, 7.0)));
	float press = mix(0.62, 1.0, h1(vec2(who, 19.0)));
	float px = max(length(vec2(dFdx(UV.x), dFdy(UV.x))), 1e-5);
	float py = max(length(vec2(dFdx(UV.y), dFdy(UV.y))), 1e-5);
	float ink = 0.0;
	float pitch = 0.0034;
	float y0 = 0.0030 + 0.0016 * h1(c + 0.5);
	float x = f.x - 0.003 - lean * (f.y - 0.5 * high);
	float i = floor(x / pitch);
	bool open = c.x < last || (c.x == last && c.y >= left_out);
	float n = (c.x == last && c.y == left_out) ? 5.0 : 7.0;
	if (open && i >= 0.0 && i < n) {
		float r = h1(vec2(c.x * 8.0 + i, c.y));
		float mid = (i + 0.5) * pitch + 0.0008 * (r - 0.5);
		float w = mix(0.00055, 0.00090, fract(r * 7.0)) * mix(0.8, 1.15, press);
		float top = 0.0205 + 0.0026 * (fract(r * 13.0) - 0.5);
		float a = 1.0 - smoothstep(w - 0.5 * px, w + 0.5 * px, abs(x - mid));
		a *= smoothstep(y0 - 0.5 * py, y0 + 0.5 * py, f.y) * (1.0 - smoothstep(top - 0.5 * py, top + 0.5 * py, f.y));
		ink = a * mix(0.72, 1.0, fract(r * 29.0));
	}
	if (open && n > 6.0) {      // the eighth goes across the others
		float r = h1(vec2(c.x, c.y + 71.0));
		vec2 p = vec2(f.x - 0.0148, f.y - 0.0118 - 0.002 * (r - 0.5));
		float an = mix(0.30, 0.52, r);
		float d = abs(-sin(an) * p.x + cos(an) * p.y);
		float l = abs(cos(an) * p.x + sin(an) * p.y);
		float a = (1.0 - smoothstep(0.0008 - 0.5 * px, 0.0008 + 0.5 * px, d)) * (1.0 - smoothstep(0.0142, 0.0152, l));
		ink = max(ink, a * 0.95);
	}
	float all = open ? 0.27 : 0.0;
	ink = mix(ink, all, smoothstep(0.0011, 0.0030, max(px, py)));
	// a coal is not the same all the way: a column is darker where it was new
	float worn = 0.70 + 0.60 * vn(vec2(UV.x * 5.0, UV.y * 7.0));
	float lost = (1.0 - t) * smoothstep(0.35, 0.95, UV.y) * (1.0 - smoothstep(1.15, 1.6, UV.y));      // (where shoulders go along it)
	float s = strong * mix(0.16, 1.0, pow(t, 0.75)) * press * mix(1.0, worn, 0.8) * (1.0 - 0.75 * lost);
	// and what came off on hands was put back on the wall
	float smear = 0.085 * vn(vec2(UV.x * 2.3, UV.y * 3.1)) * vn(UV * vec2(11.0, 6.0)) * (open ? 1.0 : 0.25);
	ALBEDO = h1(vec2(who, 41.0)) > 0.80 ? vec3(0.110, 0.040, 0.022) : vec3(0.036, 0.032, 0.028);
	ALPHA = clamp(ink * s + smear * mix(0.4, 1.0, t), 0.0, 0.95);
	ROUGHNESS = 0.95;
}
