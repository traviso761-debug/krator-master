shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE LONG PASSAGE GOES DARK, and nobody has found the place where: every tile is of one of twelve glazes, whole, from ivory to black, and which of them it is was settled by lot. The lots
// shift with the way (`wash`: what lies on the floor and stands in the stars; `pay`: what goes between, the crosses, and one brick in six, always of the other half of the colours). So
// there is no line anywhere, and no tile that is half of one thing and half of another, only fewer of these and more of those.
// mode 0: stars and crosses on the foot of the walls (cd_starcross.gdshader, the same cut). mode 1: the floor, glazed brick on edge in herringbone; down the middle, where everybody goes,
// the glaze has been walked off and one sees the clay.
// mode 2: the row along the top, tiles a hand long whose face is a half round.
// Worked out from where a thing lies in the passage (metres, the zone's own axes), sharp under the nose; far away it runs together into the mean of its lots.
uniform vec3 wash[12];
uniform vec3 pay[12];
uniform float from = -61.0;
uniform float upto = 61.0;
uniform float lot = 0.105;                     // how far from its place a tile may have come, as a share of the whole way
uniform int mode = 0;
uniform float step_ = 0.19;                    // from star to star
uniform float foot = 0.26;                     // where the tiles begin
uniform float high = 0.12;
uniform float brick = 0.078;                   // how broad a brick is on edge; it is three times as long
uniform float joint = 0.0024;
uniform float mid = 0.1;                       // the middle of the way (z)
uniform vec3 pen = vec3(0.022, 0.050, 0.190);
uniform vec3 gold = vec3(0.60, 0.37, 0.115);
varying vec3 at;
varying float side;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

int drawn(float x, vec2 id) {                  // (two equal lots: most come near their place, some a good way off)
	float t = (x - from) / (upto - from) + (h1(id + 11.0) + h1(id + 47.0) - 1.0) * lot * 2.0;
	return int(clamp(floor(t * 12.0), 0.0, 11.0));
}

void vertex() {
	at = VERTEX;
	side = abs(NORMAL.x) > 0.7 ? 1.0 : 0.0;    // (a pilaster's flank: there the tiles go round the corner)
}

void fragment() {
	float t = clamp((at.x - from) / (upto - from), 0.0, 1.0);
	float ti = clamp(t * 12.0 - 0.5, 0.0, 10.999);
	int i0 = int(floor(ti));
	vec3 mA = mix(wash[i0], wash[i0 + 1], ti - float(i0));
	vec3 mB = mix(pay[i0], pay[i0 + 1], ti - float(i0));
	vec3 c;
	float j;
	float rough;
	float metal = 0.0;
	vec2 n;
	float far;
	if (mode == 0) {
		vec2 p = vec2(at.x + side * at.z + 300.0, at.y - foot);
		float px = max(length(dFdx(p)), length(dFdy(p))) + 1e-6;
		float pf = sqrt(length(dFdx(p)) * length(dFdy(p))) + 1e-6;      // (along the wall a picture point is long, and hardly wider up it than near by: the tiles are not to run together for that)
		far = smoothstep(0.13, 0.40, pf / step_);
		vec2 id = floor(p / step_);
		vec2 q = p - (id + 0.5) * step_;
		float h = step_ * 0.35355;
		vec2 a = abs(q);
		float d = min(max(a.x, a.y), (a.x + a.y) * 0.70711) - h;      // under nought: the star
		float star = clamp(0.5 - d / px, 0.0, 1.0);
		vec2 id2 = floor(p / step_ + 0.5) + 300.0;
		vec2 q2 = p - (id2 - 300.0) * step_;
		float who = h1(id + 7.0);
		float whom = h1(id2 + 3.0);
		int k0 = drawn((id.x + 0.5) * step_ - 300.0, id);
		if (id == vec2(1235.0, 3.0) && at.z > mid) k0 = 11;      // (a black one at the bright end, an ivory one at the dark: cd_words.gd spine/tiles)
		if (id == vec2(1821.0, 1.0) && at.z < mid) k0 = 0;
		int k1 = drawn((id2.x - 300.0) * step_ - 300.0, id2 + 90.0);
		vec3 A = wash[k0];
		vec3 B = pay[k1];
		float deep = smoothstep(0.0, 0.022, d);
		vec3 c1 = B * mix(0.62, 1.14, deep) * (0.82 + 0.40 * whom) * mix(0.86, 1.14, n2(p * 21.0 + whom * 40.0));
		float r = length(q);
		float an = atan(q.y, q.x);
		vec3 c0 = A * (0.88 + 0.24 * who) * mix(0.90, 1.08, n2(p * 17.0 + who * 60.0)) * mix(0.72, 1.0, smoothstep(0.0, -0.020, d));
		// the painter's flower: cobalt on the light ones, gold on the dark
		float R = step_ * 0.255;
		float petal = who < 0.42 ? R * (0.70 + 0.30 * cos(an * 8.0)) : (who < 0.74 ? R * (0.62 + 0.38 * abs(cos(an * 4.0))) : R * (0.80 + 0.20 * cos(an * 16.0)));
		float fl = clamp((petal - r) / px + 0.5, 0.0, 1.0) * clamp((r - R * 0.30) / px + 0.5, 0.0, 1.0);
		float heart = clamp((R * 0.20 - r) / px + 0.5, 0.0, 1.0);
		float ring = clamp((0.0016 - abs(d + 0.0085)) / px + 0.5, 0.0, min(1.0, 0.0032 / px));
		bool dark = k0 > 4;
		vec3 dye = dark ? gold : pen * (who < 0.42 ? 1.7 : 2.6);
		float line = max(fl * 0.94, ring * 0.9) * mix(1.0, 0.72, n2(p * 60.0));
		c0 = mix(c0, dye * mix(0.75, 1.20, n2(p * 90.0)), line);
		c0 = mix(c0, gold, heart);
		metal = star * (dark ? max(line, heart) : heart) * 0.85;
		float dotg = clamp((0.0085 - length(q2)) / px + 0.5, 0.0, 1.0) * (1.0 - star);
		c = mix(mix(c1, gold, dotg), c0, star);
		metal = max(metal, dotg * 0.85);
		j = clamp((joint * 0.5 - abs(d)) / px + 0.5, 0.0, min(1.0, joint / px));
		c = mix(c, mix(mix(A * 0.90, B, 0.42) * (0.86 + 0.28 * who), mix(mA * 0.96, mB, 0.42) * (0.90 + 0.20 * n2(p * 2.0)), smoothstep(0.5, 1.4, pf / step_)), far);
		vec2 tl = (star > 0.5 ? vec2(h1(id + 71.0), h1(id + 83.0)) : vec2(h1(id2 + 71.0), h1(id2 + 83.0))) - 0.5;
		vec2 way = a.x + a.y > max(a.x, a.y) * 1.41421 ? sign(q) * 0.70711 : (a.x > a.y ? vec2(sign(q.x), 0.0) : vec2(0.0, sign(q.y)));
		float edge = smoothstep(0.007, 0.0, abs(d)) * (star > 0.5 ? 1.0 : -1.0);
		n = tl * 0.045 + way * edge * 0.22 * clamp(0.004 / px, 0.0, 1.0);
		rough = mix(0.16, 0.24, who) + 0.05 * n2(p * 40.0);
	} else if (mode == 2) {
		vec2 p = vec2(at.x + side * at.z + 300.0, (at.y - foot) / high);
		float px = max(length(dFdx(p.x)), length(dFdy(p.x))) + 1e-6;
		far = smoothstep(0.05, 0.14, px);
		float id = floor(p.x / 0.20);
		float u = fract(p.x / 0.20) * 0.20;
		float who = h1(vec2(id, 3.0));
		int k = drawn((id + 0.5) * 0.20 - 300.0, vec2(id, 77.0));
		vec3 A = who < 0.12 ? pay[k] : wash[k];
		float d = min(u, 0.20 - u);
		float r = p.y * 2.0 - 1.0;
		c = A * (0.84 + 0.32 * h1(vec2(id, 9.0))) * mix(0.86, 1.12, n2(p * vec2(19.0, 3.0) + who * 40.0)) * mix(0.60, 1.0, smoothstep(0.0, 0.012, d)) * mix(1.0, 0.62, r * r);
		c = mix(c, mix(mA, mB, 0.7) * 0.9, far);
		j = clamp((joint * 0.5 - d) / px + 0.5, 0.0, min(1.0, joint / px));
		n = vec2(0.0, -r * 0.62);
		rough = 0.17 + 0.05 * who;
	} else {
		vec2 w = at.xz + vec2(300.0, 200.0);
		float px = max(length(dFdx(w)), length(dFdy(w))) + 1e-6;
		float pf = sqrt(length(dFdx(w)) * length(dFdy(w))) + 1e-6;
		far = smoothstep(0.16, 0.55, pf / brick);
		vec2 r = vec2(w.x + w.y, w.y - w.x) * 0.70711 / brick;
		vec2 ij = floor(r);
		float k = mod(ij.x - ij.y, 6.0);
		bool lies = k < 2.5;
		vec2 o = lies ? vec2(ij.x - k, ij.y) : vec2(ij.x, ij.y - (5.0 - k));
		vec2 sz = lies ? vec2(3.0, 1.0) : vec2(1.0, 3.0);
		vec2 l = r - o;
		vec2 e = min(l, sz - l) * brick;       // metres to its nearest edges
		float d = min(e.x, e.y);
		vec2 id = o + (lies ? vec2(0.0) : vec2(500.0, 900.0));
		vec2 m = (o + sz * 0.5) * brick;
		float who = h1(id + 5.0);
		int kk = drawn((m.x - m.y) * 0.70711 - 300.0, id);
		vec3 A = who < mix(0.34, 0.17, smoothstep(0.10, 0.40, t)) ? pay[kk] : wash[kk] * 0.86;
		vec2 u = (lies ? l : l.yx);            // along the brick, and across it
		float pool = n2(w * 23.0 + who * 50.0);
		c = A * (0.80 + 0.40 * h1(id + 29.0)) * mix(0.84, 1.14, pool) * mix(0.62, 1.0, smoothstep(0.0, 0.014, d));
		// what sixteen reigns of slippers have done
		float path = exp(-pow((at.z - mid) / 0.80, 2.0));
		float tread = path * (0.45 + 0.75 * n2(w * vec2(0.55, 1.3) + 40.0));
		float gone = smoothstep(0.42, 0.66, tread * (0.62 + 0.62 * n2(w * 34.0 + who * 9.0)) + 0.16 * (h1(id + 61.0) - 0.5)) * smoothstep(0.004, 0.012, d);
		vec3 clay = mix(vec3(0.350, 0.190, 0.112), vec3(0.105, 0.052, 0.040), smoothstep(0.10, 0.95, t)) * (0.80 + 0.40 * who) * mix(0.82, 1.12, n2(w * 60.0));
		c = mix(c, clay, gone * 0.88);
		j = clamp((joint * 0.5 - d) / px + 0.5, 0.0, min(1.0, joint / px));
		vec3 mean = mix(mA * 0.84, mB, mix(0.34, 0.17, smoothstep(0.10, 0.40, t)));
		mean = mix(mean, mix(vec3(0.350, 0.190, 0.112), vec3(0.105, 0.052, 0.040), smoothstep(0.10, 0.95, t)), smoothstep(0.40, 0.80, tread) * 0.62);
		c = mix(c, mix(mix(A, clay, gone * 0.88), mean * (0.90 + 0.20 * n2(w * 1.7)), smoothstep(0.7, 2.0, pf / brick)), far);
		vec2 tl = vec2(h1(id + 71.0), h1(id + 83.0)) - 0.5;
		vec2 way = e.x < e.y ? vec2(l.x < sz.x * 0.5 ? -1.0 : 1.0, 0.0) : vec2(0.0, l.y < sz.y * 0.5 ? -1.0 : 1.0);
		vec2 nr = tl * 0.040 + way * smoothstep(0.008, 0.0, d) * 0.26 * clamp(0.004 / px, 0.0, 1.0) + (vec2(n2(w * 70.0), n2(w * 70.0 + 9.0)) - 0.5) * 0.16 * gone;
		n = vec2(nr.x - nr.y, nr.x + nr.y) * 0.70711;
		n.y = -n.y;                            // (the floor's face is unrolled with its v toward the north)
		rough = mix(mix(0.20, 0.30, who) + 0.06 * pool, 0.74, gone);
		rough = mix(rough, mix(0.34, 0.66, smoothstep(0.40, 0.80, tread)), far);
	}
	c = mix(c, mix(vec3(0.30, 0.265, 0.21), vec3(0.060, 0.045, 0.040), smoothstep(0.15, 0.85, t)), j * 0.85);
	ALBEDO = c;
	METALLIC = metal * (1.0 - far);
	ROUGHNESS = mix(rough, 0.80, j);
	SPECULAR = 0.55 * (1.0 - 0.7 * j);
	NORMAL_MAP = vec3(n * (mode == 2 ? 1.0 : 1.0 - far), 1.0) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.0;
}
