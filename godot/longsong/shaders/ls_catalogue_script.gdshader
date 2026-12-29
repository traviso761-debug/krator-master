shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE ORDER THINGS ARE KEPT IN (ls_z_catalogue.gd, the south wall): a hundred and fifty tiles of fired clay, thirty across and five down. A letter goes down the wall and keeps its
// shape; what is set over it or under it is its vowel, and that goes across. UV in metres, a tile is `cell`. The strokes stand out: they are worked out as lines and pressed up.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 cell = vec2(0.96, 0.90);
uniform vec3 clay = vec3(0.36, 0.155, 0.085);

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 d = b - a; float t = clamp(dot(p - a, d) / max(dot(d, d), 1e-6), 0.0, 1.0); return length(p - a - d * t); }
float arc(vec2 p, vec2 c, float r) { return abs(length(p - c) - r); }

// a stroke's middle line: how far off, in a letter's own square (-1 to 1)
float letter(vec2 p, float n) {
	float a = h1(vec2(n, 1.0)); float b = h1(vec2(n, 2.0)); float c = h1(vec2(n, 3.0)); float e = h1(vec2(n, 4.0)); float f = h1(vec2(n, 5.0));
	float d = seg(p, vec2(-0.55, 0.46), vec2(0.55, 0.46));                          // they all hang from one line
	if (n > 28.5) { return min(d, arc(p, vec2(0.0, -0.10), 0.34)); }                // (and one is only a breath)
	float x = a < 0.33 ? -0.45 : (a < 0.66 ? 0.45 : 0.0);
	d = min(d, seg(p, vec2(x, 0.46), vec2(x, b < 0.5 ? -0.62 : -0.30)));
	vec2 at = vec2(x == 0.0 ? (c < 0.5 ? -0.42 : 0.42) : -x * (c < 0.5 ? 1.0 : 0.1), c < 0.5 ? -0.05 : -0.46);
	d = min(d, seg(p, vec2(x, b < 0.5 ? 0.12 : -0.30), at));
	if (e < 0.40) { d = min(d, seg(p, at, at + vec2(0.0, e < 0.2 ? 0.51 : -0.40))); }
	else if (e < 0.72) { d = min(d, arc(p, at + vec2(0.0, -0.17), 0.17)); }
	else { d = min(d, seg(p, at, vec2(-at.x * 0.6, -0.62))); }
	if (f < 0.36) { d = min(d, seg(p, vec2(-0.45, 0.10), vec2(0.40, 0.18))); }
	return d;
}
float vowel(vec2 p, float n) {
	if (n < 0.5) return 9.0;
	if (n < 1.5) return min(seg(p, vec2(-0.05, 0.62), vec2(0.18, 0.80)), seg(p, vec2(0.18, 0.80), vec2(0.42, 0.62)));
	if (n < 2.5) return min(seg(p, vec2(-0.30, -0.80), vec2(0.12, -0.80)), seg(p, vec2(0.12, -0.80), vec2(0.28, -0.66)));
	if (n < 3.5) return min(seg(p, vec2(-0.36, 0.78), vec2(0.12, 0.62)), seg(p, vec2(-0.16, 0.90), vec2(0.30, 0.74)));
	return arc(p, vec2(0.0, 0.76), 0.12);
}
float height(vec2 p, vec2 id, float soft) {
	vec2 q = p / 0.36;
	float d = min(letter(q * vec2(1.0, 1.06) + vec2(0.0, 0.02), id.x), vowel(q, id.y)) * 0.36;
	float up = 1.0 - smoothstep(0.022 - soft, 0.022 + soft + 0.012, d);
	vec2 e = cell * 0.5 - abs(p);
	float rim = smoothstep(0.006, 0.014 + soft, min(e.x, e.y)) * (1.0 - smoothstep(0.045 - soft, 0.055 + soft, min(e.x, e.y)));
	return max(up, rim * 0.8);
}

void fragment() {
	vec2 m = vec2(UV.x, -UV.y);
	vec2 c = m / cell;
	vec2 id = floor(c);
	vec2 p = (c - id - 0.5) * cell;
	id = vec2(clamp(id.x, 0.0, 29.0), 4.0 - clamp(id.y, 0.0, 4.0));
	float px = max(length(vec2(dFdx(UV.x), dFdy(UV.x))), length(vec2(dFdx(UV.y), dFdy(UV.y))));
	float s = clamp(px, 0.0005, 0.03);
	float k = max(px, 0.003);
	float h = height(p, id, s);
	vec2 g = vec2(height(p + vec2(k, 0.0), id, s) - height(p - vec2(k, 0.0), id, s), height(p + vec2(0.0, k), id, s) - height(p - vec2(0.0, k), id, s)) / (2.0 * k) * 0.020;
	vec2 e = cell * 0.5 - abs(p);
	float joint = 1.0 - smoothstep(0.003, 0.007 + px, min(e.x, e.y));
	float a = h1(id + 0.3);
	vec2 u = m / 1.1 + a * 5.0;
	vec3 t = textureGrad(alb, u, dFdx(m) / 1.1, dFdy(m) / 1.1).rgb;
	float l = clamp(dot(t, vec3(0.2126, 0.7152, 0.0722)) / 0.16, 0.6, 1.5);
	vec3 col = clay * l * (0.72 + 0.56 * a) * mix(vec3(1.0), vec3(1.18, 0.96, 0.78), h1(id + 9.0));
	col = mix(col * 0.62, col * 1.10, h);                                          // (soot lies in the ground of it, and dust on what stands out)
	col = mix(col, vec3(0.50, 0.42, 0.33), 0.30 * smoothstep(0.0, 6.0, g.y * -10.0));
	col = mix(col, vec3(0.055, 0.036, 0.028), joint * 0.85);
	vec3 tn = textureGrad(nrm, u, dFdx(m) / 1.1, dFdy(m) / 1.1).xyz * 2.0 - 1.0;
	vec2 lean = (vec2(h1(id + 21.0), h1(id + 33.0)) - 0.5) * 0.05;
	NORMAL = normalize(NORMAL - TANGENT * (g.x * 9.0 + lean.x - tn.x * 0.35) - BINORMAL * (g.y * 9.0 + lean.y - tn.y * 0.35));
	ALBEDO = col;
	ROUGHNESS = 0.86;
	SPECULAR = 0.25;
	AO = mix(0.75, 1.0, h);
	AO_LIGHT_AFFECT = 0.3;
}
