shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// STAMPED LEATHER ON A WALL: calfskin, dyed, wetted and pressed on a carved board, so that a lotus in its ogee stands up a hair's breadth; what stands up was laid with leaf and
// varnished. The skins are sewn to one another in rows and nailed along every other seam. Where people lean and put their hands the leaf is gone, and the leather has gone dark
// and smooth. UV in metres: along the wall, and down from the floor (up is minus).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pat : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // the board
uniform float mean_l = 0.4;
uniform vec3 hide = vec3(0.285, 0.120, 0.028);
uniform vec3 gold = vec3(0.70, 0.45, 0.165);
uniform vec2 skin = vec2(0.66, 0.66);       // two ogees by two and a half
uniform float board = 1.32;                  // the board's picture, four ogees wide
uniform float gilt = 0.85;
uniform float raised = 0.95;
uniform vec2 hand = vec2(1.18, 0.26);        // where hands and shoulders have been (height over the floor, and how far to both sides); x under -9: nowhere
uniform float spec = 0.42;

vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy); }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i) * 2.0 - 1.0, f), dot(h2(i + vec2(1, 0)) * 2.0 - 1.0, f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)) * 2.0 - 1.0, f - vec2(0, 1)), dot(h2(i + vec2(1, 1)) * 2.0 - 1.0, f - vec2(1, 1)), u.x), u.y);
}
float stamp(vec2 p) { return smoothstep(0.17, 0.33, dot(texture(pat, p / board).rgb, vec3(0.2126, 0.7152, 0.0722))); }

void fragment() {
	vec2 g = UV / skin;
	vec2 id = floor(g);
	vec2 a = h2(id + 11.0), b = h2(id + 71.0);
	vec2 e = min(fract(g), 1.0 - fract(g)) * skin;
	float px = max(length(dFdx(UV)), length(dFdy(UV))) + 1e-6;
	// each skin was pressed by itself, never quite straight and never quite in line
	vec2 p = UV + (a - 0.5) * 0.010;
	p += (b.x - 0.5) * 0.022 * vec2(-(UV.y - (id.y + 0.5) * skin.y), UV.x - (id.x + 0.5) * skin.x);
	float s = stamp(p);
	const float D = 0.0024;
	vec2 up = vec2(stamp(p + vec2(D, 0.0)) - stamp(p - vec2(D, 0.0)), stamp(p + vec2(0.0, D)) - stamp(p - vec2(0.0, D)));
	float near = 1.0 - smoothstep(0.0025, 0.009, px);
	vec3 t = texture(alb, UV * 1.6 + a * 5.0).rgb;
	float l = dot(t, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	float h = -UV.y;
	float rub = exp(-pow((h - hand.x) / hand.y, 2.0)) * smoothstep(-0.25, 0.45, gn(UV * vec2(0.9, 1.7) + 9.0) + 0.25 * gn(UV * 7.0));
	float worn = clamp(0.75 * rub + smoothstep(0.24, 0.52, gn(UV * 5.0 + a * 9.0) + 0.45 * gn(UV * 19.0)) * 0.7, 0.0, 1.0);
	float leaf = s * gilt * (1.0 - worn);
	vec3 c = hide * l * (0.82 + 0.36 * a.y) * mix(vec3(1.0), vec3(1.10, 0.96, 0.82), b.y);
	c *= mix(1.0, 0.72, rub);                               // (hands darken it)
	c *= mix(0.80, 1.06, s);
	c = mix(c, gold * (0.80 + 0.30 * b.x), leaf);
	// seam and nails
	float seam = 1.0 - smoothstep(0.0012, 0.0012 + max(px, 0.0016), min(e.x, e.y));
	float dip = 1.0 - smoothstep(0.0, 0.016, min(e.x, e.y));
	c *= 1.0 - 0.72 * seam * min(1.0, 0.004 / px);
	vec2 q = vec2(mod(UV.x, 0.0471) - 0.02355, (fract(g.y + 0.5) - 0.5) * skin.y);
	float dn = length(q);
	float nail = (1.0 - smoothstep(0.0056 - px * 0.5, 0.0056 + px * 0.5, dn)) * step(0.5, fract(id.y * 0.5 + (fract(g.y) < 0.5 ? 0.0 : 0.5) + 0.25));
	c = mix(c, vec3(0.62, 0.40, 0.14), nail);
	ALBEDO = c;
	METALLIC = max(leaf * 0.85, nail * 0.95);
	ROUGHNESS = clamp(mix(mix(0.56, 0.36, leaf), 0.34, rub * 0.7) + 0.06 * gn(UV * 31.0), 0.12, 1.0);
	ROUGHNESS = mix(ROUGHNESS, 0.28, nail);
	SPECULAR = spec;
	vec3 m = texture(nrm, UV * 1.6 + a * 5.0).rgb * 2.0 - 1.0;
	vec2 n = m.xy * 0.45 - up * raised * near * (1.0 - 0.55 * worn);
	n += (a - 0.5) * 0.030 + 0.05 * vec2(gn(UV * 3.1), gn(UV * 3.1 + 50.0));      // (it never lies flat)
	n += dip * vec2(sign(0.5 - fract(g.x)) * step(e.x, e.y), sign(0.5 - fract(g.y)) * step(e.y, e.x)) * -0.35;
	n = mix(n, q / 0.0056 * 0.9, nail);
	NORMAL_MAP = vec3(n, 1.0) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.0;
}
