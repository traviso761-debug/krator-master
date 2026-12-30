shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// LINEN DIPPED IN INDIGO, each time not quite so deep as before: white at the hem, then evening, then night. UV: x metres across, in lengths of ten (each was dipped by itself, so
// no line on it meets the line on the next), y metres above the hem. At every dip's edge the vat has left a finer, darker line, never level.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform float tile = 0.9;
uniform float full = 2.75;               // how high the last dip stands
uniform float dips = 11.0;
uniform float strong = 1.06;
uniform vec3 linen = vec3(0.68, 0.66, 0.59);
uniform float thin = 0.10;               // the light that comes through it
const vec3 DIP = vec3(0.0150, 0.0520, 0.2850);      // what one full dip leaves of the light

float h1(vec2 p) { vec3 q = fract(vec3(mod(p, 4096.0).xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	float id = floor(UV.x / 10.0);
	vec2 p = vec2(UV.x - id * 10.0, UV.y);
	float wy = fwidth(UV.y) + 1e-5;
	float s = full / dips;
	// the lengths are folded over a pole when they go in: the line runs in long shallow waves, and wicks up a little between them
	float h = p.y + 0.050 * (vn(vec2(p.x * 1.1 + id * 7.0, 1.0)) - 0.5) + 0.020 * (vn(vec2(p.x * 9.0, id * 3.0 + p.y * 1.5)) - 0.5) + 0.05 * (h1(vec2(id, 5.0)) - 0.5);
	float q = h / s;
	float n = floor(q);
	float f = q - n;
	float soft = 0.10 + wy / s;
	float k = clamp(n + smoothstep(0.5 - soft, 0.5 + soft, f) - 0.6 + 0.28 * (h1(vec2(id, n)) - 0.5), 0.0, dips) / dips;
	float edge = exp(-pow((f - 0.5) / (0.055 + wy / s), 2.0)) * step(0.0, n) * step(n, dips - 1.0) * min(1.0, 0.012 / wy);
	k = pow(k, 1.25) * strong * (0.92 + 0.16 * h1(vec2(id, 11.0))) + 0.035 * edge;
	k *= 0.90 + 0.20 * vn(p * vec2(2.3, 0.9) + id);
	vec2 u = UV / tile;
	float t = dot(texture(alb, u).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	vec3 c = linen * pow(DIP, vec3(max(k, 0.0))) * mix(1.0, t, 0.7);
	ALBEDO = c;
	ROUGHNESS = 0.86;
	SPECULAR = 0.12;
	NORMAL_MAP = texture(nrm, u).rgb;
	NORMAL_MAP_DEPTH = 0.5;
	BACKLIGHT = c * thin;
}
