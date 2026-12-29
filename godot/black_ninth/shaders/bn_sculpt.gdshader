shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT THE SCULPTOR MADE (tools/make_sculpts.py), dressed: a stuff laid on by the figure's own three axes, so that it goes where the figure goes and grows
// as it grows; rubbed through on its edges, dark in its hollows. The carving gives both beside its corners: UV.x how much of the sky is seen, UV.y a hollow
// (0) or an edge (1). `tile` is in the measure the figure was carved in, a person's.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 0.5;
uniform vec3 tint = vec3(1.0);
uniform float sat = 1.0;
uniform float nscale = 0.6;
uniform float metal = 0.0;
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float spec = 0.5;
uniform vec3 edge = vec3(0.5);
uniform float edge_k = 0.0;              // how much of it is rubbed through
uniform float edge_metal = 0.0;
uniform float edge_rough = 0.45;
uniform vec3 hollow = vec3(0.0);
uniform float hollow_k = 0.6;
uniform float rime = 0.0;                // out of doors: what lies on what looks up
uniform vec3 rime_c = vec3(0.52, 0.56, 0.62);      // (and in a white room, nobody having been round with a cloth: dust)
uniform float wet = 0.0;
uniform float fine_k = 1.0;              // how much a fine grain breaks the borders of wear and dust up (stone: all of it; cloth close by: hardly)
uniform float sheen = 0.0;               // cloth: a pale edge against the light
varying vec3 op;
varying vec3 on;
varying vec3 wp;
varying vec3 wn;
varying flat mat3 tv;

float h1(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h1(i), h1(i + vec3(1, 0, 0)), f.x), mix(h1(i + vec3(0, 1, 0)), h1(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h1(i + vec3(0, 0, 1)), h1(i + vec3(1, 0, 1)), f.x), mix(h1(i + vec3(0, 1, 1)), h1(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex() {
	op = VERTEX;
	on = NORMAL;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	mat3 m = mat3(MODELVIEW_MATRIX);
	tv = mat3(normalize(m[0]), normalize(m[1]), normalize(m[2]));      // (a figure is never squashed)
}
void fragment() {
	vec3 n0 = normalize(on);
	vec3 b = pow(abs(n0), vec3(4.0));
	b /= b.x + b.y + b.z;
	vec3 q = op / tile;
	vec2 ux = vec2(q.z, -q.y), uy = q.xz, uz = vec2(q.x, -q.y);
	vec3 a = texture(alb, ux).rgb * b.x + texture(alb, uy).rgb * b.y + texture(alb, uz).rgb * b.z;
	float r = texture(rgh, ux).r * b.x + texture(rgh, uy).r * b.y + texture(rgh, uz).r * b.z;
	vec3 nx = texture(nrm, ux).rgb * 2.0 - 1.0;
	vec3 ny = texture(nrm, uy).rgb * 2.0 - 1.0;
	vec3 nz = texture(nrm, uz).rgb * 2.0 - 1.0;
	vec3 n = normalize(n0 + nscale * (vec3(0.0, nx.y, nx.x) * b.x + vec3(ny.x, 0.0, ny.y) * b.y + vec3(nz.x, nz.y, 0.0) * b.z));
	float big = vn(op * 5.0);
	float fine = vn(op * 41.0 + 3.0);
	a = mix(vec3(dot(a, vec3(0.299, 0.587, 0.114))), a, sat) * tint * mix(0.75, 1.25, big);
	float ro = r * rough_mul + rough_add;
	float me = metal;
	float e = smoothstep(0.62, 0.92, UV.y + (fine - 0.5) * 0.35 * fine_k + (big - 0.5) * 0.3) * edge_k;
	a = mix(a, edge * mix(0.95, mix(0.7, 1.2, fine), fine_k), e);
	ro = mix(ro, edge_rough, e);
	me = mix(me, edge_metal, e);
	float h = clamp((1.0 - smoothstep(0.10, 0.48, UV.y)) * 0.7 + (1.0 - UV.x) * 0.75, 0.0, 1.0) * hollow_k;
	a = mix(a, hollow, h);
	ro = mix(ro, 0.9, h * 0.8);
	me *= 1.0 - h * 0.8;
	if (wet > 0.0) {
		float s = smoothstep(0.54, 0.78, vn(vec3(wp.x * 0.9, wp.y * 0.10, wp.z * 0.9) + 3.0)) * (1.0 - smoothstep(0.3, 0.8, wn.y)) * wet;
		a *= mix(1.0, 0.45, s);
		ro = mix(ro, 0.18, s);
	}
	if (rime > 0.0) {
		float up = smoothstep(0.45, 0.80, wn.y + (fine - 0.5) * 0.35 * fine_k) * smoothstep(0.25, 0.7, UV.x) * rime;
		a = mix(a, rime_c, up);
		ro = mix(ro, 0.8, up);
		me *= 1.0 - up;
	}
	ALBEDO = a;
	ROUGHNESS = clamp(ro, 0.04, 1.0);
	METALLIC = me;
	SPECULAR = spec;
	NORMAL = normalize(tv * n);
	AO = mix(1.0, UV.x, 0.85);
	AO_LIGHT_AFFECT = 0.45;
	if (sheen > 0.0) {
		float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
		ALBEDO += tint * f * sheen * UV.x;
	}
}
