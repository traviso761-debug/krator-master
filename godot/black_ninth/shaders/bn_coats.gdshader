shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// BLACK LACQUER OVER EIGHT COATS OF COLOUR, over boards, on the floor of the ninth storey; and where somebody goes every day it is worn through them, one after
// the other, down to the wood (tools/make_coats.py says where: tex/coats9.wear). The whole creed of the house, and nobody has painted it.
// By the zone's own axes: x east, z south, metres; the boards run south.
uniform sampler2D lac : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D lac_r : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wood : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wood_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wear : filter_linear, repeat_disable;
uniform vec4 box = vec4(-7.2, -2.3, 14.4, 9.5);      // where the map lies: from (x, z), how far
uniform vec3 coat[8];                                // from under the black downward: white, violet, blue, turquoise, green, gold, saffron, crimson
uniform vec3 wood_t = vec3(1.0);
uniform vec3 black = vec3(0.020, 0.0185, 0.0195);
uniform float board = 0.30;
uniform float len = 4.6;
uniform float from_w = 0.15;                         // how deep the black goes
uniform float one = 0.080;                           // and each of the eight
uniform float gloss = 0.115;

varying vec3 p;

float h1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }

void vertex() { p = VERTEX; }

vec3 stuff(float i, vec3 under) { return i < 0.5 ? black : (i < 8.5 ? coat[int(i) - 1] : under); }

void fragment() {
	float b = p.x / board;
	float bi = floor(b);
	float ez = p.z / len + h1(bi + 7.0);
	float bz = floor(ez);
	float id = h1(bi * 3.0 + bz * 17.0 + 2.0);
	// joints: a hair, and the lacquer has sunk a little into it
	float jx = min(fract(b), 1.0 - fract(b)) * board;
	float jz = min(fract(ez), 1.0 - fract(ez)) * len;
	float jw = min(jx, jz);
	float aj = max(fwidth(p.x) + fwidth(p.z), 1e-4);
	float joint = (1.0 - smoothstep(0.0014, 0.0014 + aj, jw)) * min(1.0, 0.004 / aj + 0.25);
	float bevel = 1.0 - smoothstep(0.0, 0.010, jx);
	vec2 at = (p.xz - box.xy) / box.zw;
	float w0 = texture(wear, at).r;
	vec2 uw = vec2(p.x + id * 3.7, p.z + id * 5.1) / 1.5;
	vec3 un = texture(wood, uw.yx).rgb * wood_t;
	float g = dot(un, vec3(0.35, 0.5, 0.15));
	float on = clamp(w0 * 5.0, 0.0, 1.0);
	// one board lies a little higher than the next and is worn sooner; the hard rings of the wood stand up and are worn first; an edge goes before a middle
	float w = w0 + on * ((id - 0.5) * 0.13 + (texture(lac_r, p.xz / 0.9).r - 0.5) * 0.10 + (g - 0.25) * 0.10 + 0.05 * bevel);
	float t = clamp(1.0 + (w - from_w) / one, 0.0, 9.0);      // 0..1: still black; 1..9: the eight; 9: the wood
	float fw = clamp(fwidth(w) / one, 0.0, 1.0);
	float i = floor(t);
	float f = t - i;
	vec3 a = stuff(i, un);
	vec3 c = stuff(min(i + 1.0, 9.0), un);
	float k = i > 8.5 ? 0.0 : clamp((f - (1.0 - fw)) / max(fw, 1e-3), 0.0, 1.0);
	vec3 col = mix(a, c, k);
	float bare = clamp((t - 8.6) * 2.0, 0.0, 1.0);
	float open = clamp((t - 1.0) / max(fw, 0.05), 0.0, 1.0);
	col *= mix(vec3(1.0), 0.80 + 0.45 * texture(lac_r, p.xz / 0.55 + 0.3).rrr, open * (1.0 - bare));      // (old paint, and dirt trodden into it)
	col *= 1.0 - 0.75 * joint * (0.4 + 0.6 * open);
	float r = texture(lac_r, p.xz / 1.7).r;
	ALBEDO = col;
	ROUGHNESS = mix(mix(gloss + 0.16 * r + 0.05 * id, 0.34 + 0.14 * r, open), 0.60, bare);
	SPECULAR = mix(0.5, 0.35, bare);
	vec3 n = texture(wood_n, uw.yx).xyz * 2.0 - 1.0;
	float side = (fract(b) < 0.5 ? -1.0 : 1.0) * bevel;
	// (the slope of the hollow, and of each coat's own edge: what a low lamp sees)
	vec2 dw = vec2(texture(wear, at + vec2(0.03 / box.z, 0.0)).r - texture(wear, at - vec2(0.03 / box.z, 0.0)).r, texture(wear, at + vec2(0.0, 0.03 / box.w)).r - texture(wear, at - vec2(0.0, 0.03 / box.w)).r) / 0.06;
	float lip = open * (1.0 - bare) * smoothstep(0.80, 1.0, f) * (1.0 - smoothstep(0.5, 1.0, fw));
	vec3 m = normalize(vec3(side * 0.10 + dw.x * (0.012 + 0.05 * lip) + n.x * 0.12 * bare + (id - 0.5) * 0.010, 1.0, dw.y * (0.012 + 0.05 * lip) - n.y * 0.12 * bare + (h1(id * 91.0) - 0.5) * 0.006));
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(m, 0.0)).xyz);
}
