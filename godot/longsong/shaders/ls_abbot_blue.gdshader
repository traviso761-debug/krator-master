shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// ONE BREATH (ls_z_abbot.gd): a room of blue glass, set piece by piece, in courses that run along it as planks run along a boat. No two pieces lie quite level, so that the one lamp
// stands in each of them somewhere else. UV: metres (x along the hull, y up from the middle of its floor). `gold`: eight that are gold, and `gap`: where there is none.
uniform vec3 lamp = vec3(5.6, 1.62, 3.0);      // where the lamp hangs, in the world
uniform float breath = 0.0;                    // 0 .. 1: how far it has been drawn in
uniform float size = 0.021;
uniform vec4 gold[8];                          // in the world: x, y, z, how large
uniform vec4 gap;
uniform vec3 way = vec3(0.0, 1.0, 1.0);        // the floor is dull where one walks in: from x to x, half a width; z the middle
uniform float mid_z = 3.0;
uniform float deep = 1.0;
varying vec3 wp;
varying vec3 wn;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

// what is left of a wall of small pieces when each is less than a point on the screen: squares of 2, 4, 8 .. pieces, each with four numbers
vec4 grain(vec2 u, float l) {
	vec2 c = floor(u / exp2(l) + 0.37 * l) + 23.0 * l;
	return vec4(h1(c + 0.7), h1(c + 31.0), h1(c + 37.0), h1(c + 55.0));
}

vec3 blue_of(float h, float field) {
	// five glasses: night, ink, the Order's blue, a paler one, and one in forty nearly green
	float q = clamp(h * 0.62 + field * 0.52 - 0.05, 0.0, 1.0);
	vec3 a = mix(vec3(0.0035, 0.008, 0.050), vec3(0.006, 0.026, 0.200), smoothstep(0.0, 0.42, q));
	a = mix(a, vec3(0.010, 0.066, 0.460), smoothstep(0.38, 0.72, q));
	a = mix(a, vec3(0.034, 0.170, 0.700), smoothstep(0.74, 0.98, q));
	return a;
}

void fragment() {
	vec2 uv = UV / size;
	float w = max(max(fwidth(uv.x), fwidth(uv.y)), 1e-5);
	float row = floor(uv.y);
	float off = h1(vec2(row, 5.0));
	float lenr = mix(0.86, 1.22, h1(vec2(row, 9.0)));
	float x = uv.x / lenr + off * 7.0;
	float col = floor(x);
	vec2 id = vec2(col, row);
	vec2 f = vec2(fract(x), fract(uv.y));
	float h = h1(id + 0.7);
	// how near its edge: each cut by hand
	vec2 cut = vec2(h1(id + 3.1), h1(id + 8.3)) * 0.10;
	float ex = min(f.x - cut.x * 0.6, 1.0 - f.x - cut.y * 0.6) * lenr;
	float ey = min(f.y - cut.y * 0.4, 1.0 - f.y - cut.x * 0.4);
	float ed = min(ex, ey);
	float far = smoothstep(0.35, 1.3, w);
	float joint = (1.0 - smoothstep(0.045, 0.085 + w * 0.8, ed)) * (1.0 - far);
	// farther off one sees no single piece any more, but the wall does not get smooth: what is as large as two points on the screen keeps a tone and a lean of its own
	float lv = max(log2(w / 0.42), 0.0);
	float l0 = floor(lv);
	float lk = smoothstep(0.15, 0.85, lv - l0);
	vec4 g0 = l0 < 0.5 ? vec4(h, h1(id + 31.0), h1(id + 37.0), h1(id + 55.0)) : grain(uv, l0);
	vec4 g1 = grain(uv, l0 + 1.0);
	vec4 g = mix(g0, g1, lk);
	float bright = mix(step(0.91, g0.w), step(0.91, g1.w), lk);
	vec3 n = normalize(wn);
	vec3 p = wp;
	float field = vn(p.xz * 0.55 + p.y * 0.8) * 0.6 + vn(p.zx * 1.9 + p.y * 1.3 + 4.0) * 0.4;
	// it was laid in strakes, eleven courses to each, and each strake was somebody's week
	float sk = uv.y / 11.0 + 0.44 * (vn(vec2(uv.x * 0.011, uv.y * 0.017)) - 0.5);
	float st = mix(h1(vec2(floor(sk), 2.0)), h1(vec2(floor(sk) + 1.0, 2.0)), smoothstep(0.86, 1.0, fract(sk)));
	field = mix(field, st, 0.22);
	vec3 a = blue_of(mix(0.5, g.x, mix(1.0, 0.86, far)), field) * mix(1.0, 1.10, far);
	// one in eleven is still as it came from the fire and throws the lamp back; the others have had eight hundred years of cloths
	float rough = mix(mix(0.36, 0.52, h1(id + 21.0)), mix(0.09, 0.17, far), bright);
	float shine = mix(0.20, 0.78, bright);
	float metal = 0.0;
	// each a hair out of level
	vec3 up = abs(n.y) < 0.95 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
	vec3 tx = normalize(cross(up, n));
	vec3 ty = cross(n, tx);
	vec2 tilt = (g.yz - 0.5) * mix(0.34, 0.26, far);
	tilt += (f - 0.5) * 0.16 * (1.0 - far);      // (and rounded, as poured glass is)
	vec3 N = normalize(n + tx * tilt.x + ty * tilt.y);
	float r_far = mix(rough, max(rough, 0.17), far);
	// where the Abbot has walked in every morning, and back, it has no shine left
	float dull = 0.0;
	if (n.y > 0.7) {
		float side = abs(p.z - mid_z) + 0.10 * (vn(p.xz * 2.3) - 0.5);
		dull = smoothstep(way.z, way.z * 0.35, side) * smoothstep(way.y + 0.25, way.y - 0.25, p.x + 0.2 * (vn(p.xz * 3.1) - 0.5));
		a = mix(a, a * 0.75 + vec3(0.020, 0.030, 0.055), dull * 0.8);
		r_far = mix(r_far, 0.62, dull);
		shine = mix(shine, 0.12, dull);
		N = normalize(mix(N, n, dull * 0.7));
	}
	vec3 em = vec3(0.0);
	vec3 L = lamp - p;
	float d2 = dot(L, L);
	float lit = (1.0 + 2.6 * breath) / (1.0 + 0.22 * d2);
	// glass lets light in at its face and gives a little of it back out of its depth, deeper blue than it was
	em = a * a * vec3(0.8, 1.2, 1.7) * lit * 0.55 * deep * (0.45 + 0.55 * max(dot(n, normalize(L)), 0.0)) * (1.0 - joint) * mix(1.0, 0.82, far);
	// the gold ones, and the one that is not there
	for (int i = 0; i < 8; i++) {
		vec3 q = p - gold[i].xyz;
		vec2 b = abs(vec2(dot(q, tx), dot(q, ty)));
		float s = gold[i].w * 0.5;
		if (max(b.x, b.y) < s * 1.24 && abs(dot(q, n)) < 0.3) {
			float inn = 1.0 - smoothstep(s * 0.92, s * 0.98, max(b.x, b.y) + 0.0012 * (vn(p.xy * 300.0 + p.z * 210.0) - 0.5));
			vec2 lean = vec2(h1(vec2(float(i), 1.0)), h1(vec2(float(i), 2.0))) - 0.5;
			a = mix(vec3(0.006), vec3(1.00, 0.70, 0.26), inn);
			metal = inn;
			r_far = mix(0.9, 0.24, inn);
			joint *= 1.0 - inn;
			N = normalize(n + (tx * lean.x + ty * lean.y) * 0.10 + (tx * (vn(p.xz * 210.0) - 0.5) + ty * (vn(p.xy * 190.0) - 0.5)) * 0.10);
			em = vec3(0.30, 0.165, 0.040) * lit * inn;
		}
	}
	vec3 q = p - gap.xyz;
	vec2 b = abs(vec2(dot(q, tx), dot(q, ty)));
	if (max(b.x, b.y) < gap.w * 0.62 && abs(dot(q, n)) < 0.3) {
		float inn = 1.0 - smoothstep(gap.w * 0.44, gap.w * 0.50, max(b.x, b.y) + 0.0016 * (vn(p.xy * 260.0 + p.z * 190.0) - 0.5));
		a = mix(a, vec3(0.33, 0.29, 0.235) * mix(0.45, 1.0, smoothstep(-gap.w * 0.5, gap.w * 0.15, dot(q, -ty))), inn);      // (the lime it would be set in)
		r_far = mix(r_far, 0.95, inn);
		N = normalize(mix(N, n, inn));
		em *= 1.0 - inn;
		joint *= 1.0 - inn;
	}
	a = mix(a, vec3(0.0035, 0.004, 0.009), joint);
	ALBEDO = a;
	EMISSION = em;
	METALLIC = metal;
	ROUGHNESS = mix(r_far, 0.9, joint);
	SPECULAR = mix(mix(shine, 0.5, metal), 0.03, joint);
	NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz);
}
