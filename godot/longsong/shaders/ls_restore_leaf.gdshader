shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
// EIGHTY SHEETS ON A LINE, EACH THE COLOUR OF ITS TEN YEARS (ls_z_restore.gd): from this year's, which is white, to the first, which has gone the colour of ash. UV.x: the sheet's number
// and how far across it; UV.y: metres down from the line. They hang by their upper edge, and move a little.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float many = 80.0;
uniform float drop = 0.52;
uniform float wide = 0.31;
uniform float sway = 0.012;
varying flat float id;
varying vec2 at;

float h1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }

vec3 shade(float t) {
	vec3 a = vec3(0.830, 0.810, 0.745);
	vec3 b = vec3(0.760, 0.665, 0.475);
	vec3 c = vec3(0.560, 0.400, 0.205);
	vec3 d = vec3(0.330, 0.185, 0.080);
	vec3 e = vec3(0.165, 0.085, 0.042);
	vec3 r = t < 0.25 ? mix(a, b, t * 4.0) : t < 0.5 ? mix(b, c, t * 4.0 - 1.0) : t < 0.75 ? mix(c, d, t * 4.0 - 2.0) : mix(d, e, min(t * 4.0 - 3.0, 1.0));
	return mix(r, vec3(0.115, 0.108, 0.100), smoothstep(0.955, 1.0, t));
}

void vertex() {
	id = floor(UV.x + 1e-4);
	at = vec2(UV.x - id, UV.y);
	float f = at.y / drop;
	float p = id * 1.7;
	VERTEX += NORMAL * sway * f * f * (sin(TIME * 0.9 + p * 0.31) + 0.6 * sin(TIME * 1.7 + p));
	VERTEX += NORMAL * 0.010 * sin(at.x * 3.1416 + p) * f;
}

void fragment() {
	vec2 m = vec2((at.x - 0.5) * wide, at.y);
	// the edge a mould leaves
	float e = min(min(at.x, 1.0 - at.x) * wide, drop - at.y);
	float torn = 0.004 + 0.007 * vn(m * 55.0 + id * 3.0) + 0.003 * vn(m * 170.0 + id);
	if (e < torn) { discard; }
	float t = id / (many - 1.0);
	vec3 col = shade(clamp(t + 0.006 * (h1(id) - 0.5), 0.0, 1.0));
	vec3 tx = texture(alb, m * 1.6 + vec2(id * 0.37, id * 0.61)).rgb;
	float l = dot(tx, vec3(0.3333));
	float laid = 0.5 + 0.5 * sin(m.y * 1400.0) * (1.0 - smoothstep(0.0015, 0.005, fwidth(m.y)));
	float cloud = vn(m * 14.0 + id * 9.0);
	col *= mix(0.86, 1.10, smoothstep(0.25, 0.85, l)) * (0.95 + 0.07 * cloud) * (0.985 + 0.03 * laid);
	col *= 1.0 - 0.14 * (1.0 - smoothstep(0.0, 0.05, e)) * smoothstep(0.1, 0.6, t);
	ALBEDO = col;
	ROUGHNESS = 0.92;
	BACKLIGHT = col * (0.62 - 0.30 * t);
}
