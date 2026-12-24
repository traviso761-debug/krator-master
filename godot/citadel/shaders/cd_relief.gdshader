shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// THE VALLEY OF THE ALPH, CARVED IN ONE LENGTH OF CEDAR. The part's own axes: x across the log, y up, z along it. Whoever carves a log cuts through its
// years: they lie bare on every slope like the lines of a map. The low ground is inlaid (fields), the high ground whitened (snow).
// UV.x: how far from the river (metres); UV.y: how high over it.
uniform vec3 early : source_color = vec3(0.74, 0.43, 0.24);
uniform vec3 late : source_color = vec3(0.36, 0.13, 0.065);
uniform float pith = -1.35;            // where the log's heart is
uniform float ring = 0.0135;           // a year
uniform vec4 snow = vec4(0.0, 0.0, 0.62, 0.30);      // white over z: at snow.z above the river where z is 0, falling by snow.w over the length
uniform float whole = 28.0;
varying vec3 p;

float h1(vec2 q0) { vec3 q = fract(vec3(q0.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 q) { vec2 i = floor(q); vec2 f = fract(q); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void vertex() { p = VERTEX; }
void fragment() {
	// the years
	float r = length(vec2(p.x * 0.92 + 0.05 * sin(p.z * 0.7), p.y - pith)) + 0.030 * vn(vec2(p.z * 0.55, p.x * 1.1)) + 0.007 * vn(vec2(p.z * 3.1, p.x * 5.0));
	float k = r / ring;
	float w = fwidth(k);
	float year = floor(k);
	float t = fract(k);
	float dark = smoothstep(0.25, 0.92, t) * (1.0 - smoothstep(0.94, 1.0, t));
	dark *= 0.55 + 0.45 * h1(vec2(year, 3.0));
	dark = mix(dark, 0.42, smoothstep(0.45, 1.1, w));
	vec3 c = mix(early, late, dark);
	c *= 0.88 + 0.20 * vn(vec2(p.x * 160.0, p.z * 5.0));
	float rough = 0.44;
	// fields: slips of shell and stone let into the low ground, each as large as a thumb
	float d = abs(UV.x), hi = UV.y;
	vec2 q = vec2(UV.x * 1.0 + 0.012 * sin(p.z * 5.0), p.z);
	float lane = floor(q.y / 0.17);
	vec2 cell = vec2(q.x / (0.075 + 0.045 * h1(vec2(lane, 9.0))) + h1(vec2(lane, 1.0)), q.y / 0.17);
	vec2 id = floor(cell), f = fract(cell);
	float a = h1(id + 5.0), b = h1(id * 1.7 + 11.0);
	float low = 1.0 - smoothstep(0.028, 0.036, hi);
	float field = low * smoothstep(0.120, 0.126, d) * step(0.30, b) * smoothstep(0.0, 0.06, f.x) * smoothstep(1.0, 0.94, f.x) * smoothstep(0.0, 0.035, f.y) * smoothstep(1.0, 0.965, f.y);
	field *= smoothstep(4.0, 6.5, p.z) * (1.0 - smoothstep(24.4, 24.9, p.z));
	vec3 fc = a < 0.24 ? vec3(0.055, 0.26, 0.13) : a < 0.46 ? vec3(0.16, 0.36, 0.12) : a < 0.62 ? vec3(0.62, 0.40, 0.07) : a < 0.74 ? vec3(0.42, 0.09, 0.05) : a < 0.88 ? vec3(0.09, 0.34, 0.32) : vec3(0.72, 0.66, 0.52);
	float comb = 0.86 + 0.22 * step(0.5, fract((a > 0.5 ? f.x : f.y) * 7.0)) * (1.0 - smoothstep(0.1, 0.4, fwidth(f.x) * 7.0));
	c = mix(c, fc * comb, field * 0.94);
	rough = mix(rough, 0.24, field);
	// the road: a gold wire
	float wire = low * (1.0 - smoothstep(0.0045, 0.0065, abs(UV.x - 0.108 - 0.012 * sin(p.z * 3.3)))) * smoothstep(3.0, 3.4, p.z) * (1.0 - smoothstep(24.6, 25.0, p.z));
	c = mix(c, vec3(1.0, 0.68, 0.22), wire);
	rough = mix(rough, 0.25, wire);
	// snow
	float line = snow.z + snow.w * p.z / whole * 4.0;
	float s = smoothstep(-0.018, 0.018, hi - line + 0.10 * (vn(vec2(p.x * 6.0, p.z * 5.0)) - 0.5) + 0.05 * (vn(vec2(p.x * 21.0, p.z * 17.0)) - 0.5));
	c = mix(c, vec3(0.88, 0.89, 0.90), s);
	rough = mix(rough, 0.6, s);
	METALLIC = wire;
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = 0.45;
	CLEARCOAT = 0.25 * (1.0 - s);
	CLEARCOAT_ROUGHNESS = 0.18;
}
