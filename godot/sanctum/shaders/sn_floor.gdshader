shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A LAID FLOOR: slabs of one stone, each turned and shifted so no two show the same figure, a thin metal joint, and a second
// stone laid in by pattern: 0 none, 1 squares set cornerwise, 2 rings round the origin (hexagons), 3 a runner along z,
// 4 a border by the room's own edge (hex_r), 5 stepped lozenges down the middle. UV is metres in the zone's axes.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D alb2 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh2 : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 2.4;
uniform vec2 slab = vec2(2.0, 2.0);
uniform vec2 org = vec2(0.0);
uniform float joint = 0.014;
uniform vec3 joint_col = vec3(0.42, 0.28, 0.10);
uniform float joint_metal = 1.0;
uniform vec3 tint = vec3(1.0);
uniform vec3 tint2 = vec3(1.0);
uniform float rough_mul = 0.6;
uniform float rough_add = 0.02;
uniform float vary = 0.22;
uniform int pat = 0;
uniform float p0 = 3.0;
uniform float p1 = 0.6;
uniform float spec = 0.5;
uniform float grain = 0.0;              // boards: a piece may be turned end for end, never across
uniform float wet = 0.0;
uniform float pools = 0.0;              // out of doors under a low cloud: how much of the paving stands under a film of water
uniform float sat = 1.0;
uniform float calm = 0.0;               // a loud figure hushed
uniform vec3 mean_c = vec3(0.5);
// WHERE PEOPLE HAVE ALWAYS WALKED: a line from point to point (xy, in the zone's metres; w: half its width there; z 1: the line ends
// here and the next point begins another; 0.1 .. 0.4: a line walked harder than the rest). The stone along it is paler, its joints are full, and out of doors the wet stays in it
uniform vec4 worn[36];
uniform int worn_n = 0;
uniform float worn_k = 0.7;
uniform vec2 worn_to = vec2(1.45, 0.06);       // how much paler; how much duller
uniform vec3 worn_c = vec3(0.0);               // polished black goes grey where it is walked on: to this (and only then does it show a light that lies on it)
uniform float worn_rag = 1.0;                  // how ragged its edge is. (On a polished floor it has none: with one, the way down a side aisle was a spill)

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}
vec2 wear_at(vec2 m) {
	float k = 0.0;
	float hard = 0.0;
	for (int i = 0; i < worn_n - 1; i++) {
		if (worn[i].z > 0.5) { continue; }
		vec2 a = worn[i].xy;
		vec2 d = worn[i + 1].xy - a;
		float t = clamp(dot(m - a, d) / max(dot(d, d), 1e-4), 0.0, 1.0);
		float w = mix(worn[i].w, worn[i + 1].w, t);
		float q = 1.0 - length(m - a - d * t) / w;
		k = max(k, q);
		hard = max(hard, worn[i].z * 2.5 * smoothstep(0.0, 0.5, q));
	}
	return vec2(k, hard);
}
float hexd(vec2 p) { p = abs(p); return max(p.y, p.x * 0.8660254 + p.y * 0.5); }

void fragment() {
	vec2 m = UV - org;
	vec2 dx = dFdx(UV) / tile;
	vec2 dy = dFdy(UV) / tile;
	float w = max(fwidth(UV.x), fwidth(UV.y)) + 1e-5;
	float sel = 0.0;
	float edge = 1e3;
	vec2 g = m / slab;
	if (grain > 0.5) {      // boards end where they end, each row somewhere else
		if (slab.x < slab.y) { g.y += h1(vec2(floor(g.x), 5.0)); } else { g.x += h1(vec2(5.0, floor(g.y))); }
	}
	if (pat == 1) {
		vec2 q = vec2(m.x + m.y, m.y - m.x) / p0;
		g = q;
		sel = mod(floor(q.x) + floor(q.y), 2.0);
	}
	vec2 id = floor(g);
	vec2 f = fract(g);
	vec2 cell = pat == 1 ? vec2(p0 * 0.70711) : slab;
	vec2 e = min(f, 1.0 - f) * cell;
	edge = min(e.x, e.y);
	if (pat == 2) {
		float d = hexd(m);
		float k = d / p0;
		float b = fract(k) * p0;
		sel = step(b, p1);
		edge = min(edge, min(abs(b), abs(b - p1)));
		id += floor(k) * 7.0 + sel * 3.0;
	} else if (pat == 3) {
		float d = abs(m.x);
		sel = step(p0, d) * step(d, p0 + p1);
		edge = min(edge, min(abs(d - p0), abs(d - p0 - p1)));
		id += sel * 3.0;
	} else if (pat == 5) {
		vec2 q = vec2(abs(m.x), abs(mod(m.y + p0 * 0.5, p0) - p0 * 0.5));
		float d = floor(q.x / p1) + floor(q.y / p1);
		float lim = floor(p0 * 0.5 / p1) - 1.0;
		sel = step(d, lim - 0.5) * step(mod(d, 3.0), 1.5);
		vec2 ee = abs(fract(q / p1 + 0.5) - 0.5) * p1;
		edge = min(edge, mix(1e3, min(ee.x, ee.y), step(d, lim + 0.5) * step(q.x, p1 * lim)));
		id += sel * 3.0;
	}
	float h = h1(id + 3.7);
	float a = grain > 0.5 ? floor(h * 2.0) * 3.1415926 : floor(h * 4.0) * 1.5707963;
	mat2 R = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	vec2 off = vec2(h1(id + 11.0), h1(id + 23.0));
	vec2 uv = R * (UV / tile) + off;
	vec2 gx = R * dx;
	vec2 gy = R * dy;
	vec3 c1 = mix(textureGrad(alb, uv, gx, gy).rgb, mean_c, calm) * tint;
	float r1 = textureGrad(rgh, uv, gx, gy).r;
	vec3 c = c1;
	float r = r1;
	if (pat > 0) {
		c = mix(c1, textureGrad(alb2, uv, gx, gy).rgb * tint2, sel);
		r = mix(r1, textureGrad(rgh2, uv, gx, gy).r, sel);
	}
	c = mix(vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), c, sat);
	c *= 1.0 + (h1(id + 41.0) - 0.5) * 2.0 * vary;
	float ln = (1.0 - smoothstep(joint * 0.5, joint * 0.5 + w, edge)) * clamp(joint / w, 0.0, 1.0);
	float wk = 0.0;
	float hd = 0.0;
	if (worn_n > 1) {
		vec2 wh = wear_at(m + org);
		wk = wh.x;
		hd = wh.y;
		wk = smoothstep(0.0, mix(1.0, 0.75, worn_rag), wk + ((vn(m * 0.9) - 0.5) * 0.34 + (vn(m * 4.3 + 3.0) - 0.5) * 0.12) * worn_rag) * worn_k;
		float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
		c = mix(c, dot(worn_c, vec3(1.0)) > 0.0 ? worn_c * (0.75 + 0.5 * vn(m * 7.0)) * (1.0 + 0.9 * hd) + c : mix(c, vec3(l), 0.35) * worn_to.x + 0.004, wk);
		ln *= 1.0 - 0.6 * wk;
	}
	ALBEDO = mix(c, joint_col, ln);
	METALLIC = joint_metal * ln;
	float wr = r * rough_mul + rough_add + (worn_to.y + 0.22 * hd) * wk;
	float ro = clamp(mix(mix(wr, 0.32, ln), 0.05, wet), 0.03, 1.0);
	if (pools > 0.0) {
		// water lies where the slabs have settled, each a little its own way, and drains at the joints; the rest is damp, and darker for it
		float q = vn(m * 0.17) * 0.52 + vn(m * 0.47 + 9.0) * 0.32 + vn(m * 1.9 + 4.0) * 0.16 + (h1(id + 57.0) - 0.5) * 0.14 - ln * 0.08;
		q += 0.10 * wk;
		float film = smoothstep(0.0, 0.07, q - mix(0.86, 0.26, pools));
		ALBEDO *= mix(0.66, 0.46, film);
		METALLIC *= 1.0 - film;
		ro = mix(max(ro * 0.72, 0.10), 0.035, film);
	}
	ROUGHNESS = ro;
	SPECULAR = spec;
}
