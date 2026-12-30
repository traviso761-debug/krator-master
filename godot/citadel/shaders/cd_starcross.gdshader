shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// STARS AND CROSSES: glazed tiles of two shapes that close without a rest, as the potters of the plain have cut them since there were walls to put them on. The crosses are of one deep
// glaze (`tint`), pooled darker toward their edges, no two quite alike; the stars are white, each with a line round it and a flower that somebody painted by hand, in three kinds.
// Worked out from UV in metres, so that an edge is as sharp under the nose as across a hall; far away it runs together into its own average.
uniform vec3 tint = vec3(0.05, 0.25, 0.20);
uniform vec3 white = vec3(0.68, 0.64, 0.54);
uniform vec3 pen = vec3(0.020, 0.035, 0.12);
uniform vec3 gold = vec3(0.60, 0.37, 0.11);
uniform float step_ = 0.21;                    // from star to star
uniform float joint = 0.0022;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = UV + 60.0;
	float px = max(length(dFdx(UV)), length(dFdy(UV))) + 1e-6;
	float far = smoothstep(0.10, 0.30, px / step_);
	vec2 id = floor(p / step_);
	vec2 q = p - (id + 0.5) * step_;
	float h = step_ * 0.35355;
	vec2 a = abs(q);
	float d = min(max(a.x, a.y), (a.x + a.y) * 0.70711) - h;      // under nought: the star
	float star = clamp(0.5 - d / px, 0.0, 1.0);
	vec2 id2 = floor(p / step_ + 0.5) + 300.0;                    // (a cross lies between four stars)
	vec2 q2 = p - (id2 - 300.0) * step_;
	float who = h1(id + 7.0);
	float whom = h1(id2 + 3.0);
	// the crosses
	float deep = smoothstep(0.0, 0.022, d);
	float pool = n2(p * 21.0 + whom * 40.0);
	vec3 c1 = tint * mix(0.62, 1.12, deep) * (0.80 + 0.42 * whom) * mix(0.86, 1.14, pool);
	c1 = mix(c1, c1 * vec3(0.8, 1.05, 1.15), 0.5 * h1(id2 + 23.0));
	float r2 = length(q2);
	float dotg = clamp((0.0085 - r2) / px + 0.5, 0.0, 1.0);
	// the stars
	float r = length(q);
	float an = atan(q.y, q.x);
	vec3 c0 = white * (0.90 + 0.20 * who) * mix(0.93, 1.05, n2(p * 17.0 + who * 60.0));
	float R = step_ * 0.255;
	float eight = cos(an * 8.0);
	float petal = who < 0.42 ? R * (0.70 + 0.30 * eight) : (who < 0.74 ? R * (0.62 + 0.38 * abs(cos(an * 4.0))) : R * (0.80 + 0.20 * cos(an * 16.0)));
	float fl = clamp((petal - r) / px + 0.5, 0.0, 1.0) * clamp((r - R * 0.30) / px + 0.5, 0.0, 1.0);
	float heart = clamp((R * 0.20 - r) / px + 0.5, 0.0, 1.0);
	float ring = clamp((0.0016 - abs(d + 0.0085)) / px + 0.5, 0.0, min(1.0, 0.0032 / px));
	vec3 dye = who < 0.42 ? tint * 1.15 : (who < 0.74 ? pen * 1.6 : mix(tint, pen, 0.5) * 1.2);
	c0 = mix(c0, dye * mix(0.75, 1.25, n2(p * 90.0)), fl * 0.94);
	c0 = mix(c0, pen, ring * 0.9);
	float g = max(heart * star, dotg * (1.0 - star));
	vec3 c = mix(c1, c0, star);
	c = mix(c, gold, g);
	// the joints
	float j = clamp((joint * 0.5 - abs(d)) / px + 0.5, 0.0, min(1.0, joint / px));
	c = mix(c, vec3(0.30, 0.265, 0.21), j * 0.85);
	vec3 mean = mix(tint * 0.95, white * 0.80 + dye * 0.16, 0.585);
	c = mix(c, mean * (0.90 + 0.20 * n2(p * 2.0)), far);
	// a glaze lies like a skin of water, highest in the middle; and no tile lies quite flat
	vec2 tl = (star > 0.5 ? vec2(h1(id + 71.0), h1(id + 83.0)) : vec2(h1(id2 + 71.0), h1(id2 + 83.0))) - 0.5;
	vec2 way = a.x + a.y > max(a.x, a.y) * 1.41421 ? sign(q) * 0.70711 : (a.x > a.y ? vec2(sign(q.x), 0.0) : vec2(0.0, sign(q.y)));
	float edge = smoothstep(0.007, 0.0, abs(d)) * (star > 0.5 ? 1.0 : -1.0);
	vec2 n = tl * 0.045 + way * edge * 0.22 * clamp(0.004 / px, 0.0, 1.0);
	NORMAL_MAP = vec3(n * (1.0 - far), 1.0) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.0;
	ALBEDO = c;
	METALLIC = g * 0.8 * (1.0 - far);
	ROUGHNESS = mix(mix(0.16, 0.24, who) + 0.05 * n2(p * 40.0), 0.75, j);
	SPECULAR = 0.55 * (1.0 - 0.7 * j);
}
