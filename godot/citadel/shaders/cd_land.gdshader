shader_type spatial;
render_mode cull_back;
// THE LAND ROUND THE CITADEL (standalone scene only; the open world has its own ground). A high dry valley: tussock steppe, cushion plants where water stays,
// grass in the bottoms, shingle by the lake; and on the steep the Vale's three stones in the order they lie: slate, over it red sandstone, white limestone on top,
// streaked by what has run down it. (Until 2026-12-26 the beds were drawn by a formula, and from the lake the whole hill was grained like a plank.)
// COLOR.r: trodden ground, COLOR.g: ground built on.
uniform sampler2D grass_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D shingle_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D puna_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D puna_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D lime_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D lime_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D red_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D red_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D slate_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D slate_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D yard_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D step_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D step_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float lake = -170.0;
uniform float far_land = 0.0;
varying vec3 wp;
varying vec3 wn;

float h3(ivec3 p) {
	uvec3 q = uvec3(p) * uvec3(1597334673u, 3812015801u, 2798796415u);
	uint n = (q.x ^ q.y ^ q.z) * 1597334673u;
	return float(n >> 8u) / 16777215.0;
}
float vn(vec3 p) {
	vec3 f = floor(p);
	vec3 t = p - f;
	t = t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
	ivec3 i = ivec3(f);
	return mix(mix(mix(h3(i), h3(i + ivec3(1, 0, 0)), t.x), mix(h3(i + ivec3(0, 1, 0)), h3(i + ivec3(1, 1, 0)), t.x), t.y),
		mix(mix(h3(i + ivec3(0, 0, 1)), h3(i + ivec3(1, 0, 1)), t.x), mix(h3(i + ivec3(0, 1, 1)), h3(i + ivec3(1, 1, 1)), t.x), t.y), t.z);
}

// the same with its slope: (the slope, the value)
vec4 vd(vec3 p) {
	vec3 f = floor(p);
	vec3 t = p - f;
	vec3 u = t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
	vec3 du = 30.0 * t * t * (t * (t - 2.0) + 1.0);
	ivec3 i = ivec3(f);
	float a = h3(i), b = h3(i + ivec3(1, 0, 0)), c = h3(i + ivec3(0, 1, 0)), d = h3(i + ivec3(1, 1, 0));
	float e = h3(i + ivec3(0, 0, 1)), g = h3(i + ivec3(1, 0, 1)), h = h3(i + ivec3(0, 1, 1)), k = h3(i + ivec3(1, 1, 1));
	float k1 = b - a, k2 = c - a, k3 = e - a, k4 = a - b - c + d, k5 = a - c - e + h, k6 = a - b - e + g, k7 = -a + b + c - d + e - g - h + k;
	return vec4(du * vec3(k1 + k4 * u.y + k6 * u.z + k7 * u.y * u.z, k2 + k5 * u.z + k4 * u.x + k7 * u.z * u.x, k3 + k6 * u.x + k5 * u.y + k7 * u.x * u.y),
		a + k1 * u.x + k2 * u.y + k3 * u.z + k4 * u.x * u.y + k5 * u.y * u.z + k6 * u.z * u.x + k7 * u.x * u.y * u.z);
}

// a picture of a cliff, upright on whichever side the ground turns to one, `m` metres high
vec3 upright(sampler2D t, vec3 p, float m, vec3 b) {
	vec3 q = p / m;
	return texture(t, vec2(q.z, -q.y)).rgb * b.x + texture(t, vec2(q.x, -q.y)).rgb * b.z + texture(t, q.xz).rgb * b.y;
}
vec3 bumps(sampler2D t, vec3 p, float m, vec3 b) {
	vec3 q = p / m;
	vec2 x = texture(t, vec2(q.z, -q.y)).xy * 2.0 - 1.0;
	vec2 z = texture(t, vec2(q.x, -q.y)).xy * 2.0 - 1.0;
	return vec3(0.0, x.y, x.x) * b.x + vec3(z.x, z.y, 0.0) * b.z;
}
float lum(vec3 c) { return dot(c, vec3(0.3, 0.55, 0.15)); }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(wn);
	float d = length(CAMERA_POSITION_WORLD - wp);
	float near = 1.0 - smoothstep(40.0, 180.0, d);
	float m1 = vn(wp * 0.011);
	float m2 = vn(wp * 0.07 + 7.0);
	float m3 = vn(wp * 0.45 + 3.0);
	vec2 u = vec2(wp.x * 0.83 - wp.z * 0.56, wp.x * 0.56 + wp.z * 0.83);
	// how wet it is: the hollows, the flats, the lake's shore
	float damp = 0.60 * m1 + 0.40 * m2 - 1.1 * (1.0 - n.y) + 0.22 * smoothstep(lake + 70.0, lake + 8.0, wp.y);
	vec3 g = mix(texture(puna_a, wp.xz / 4.6).rgb, texture(puna_a, u / 17.0).rgb, 0.45) * vec3(0.92, 0.95, 1.02) * mix(0.72, 1.06, m1);
	g = mix(g, mix(texture(turf_a, u / 3.4).rgb, texture(turf_a, wp.xz / 13.0).rgb, 0.4) * vec3(1.10, 1.02, 0.86), smoothstep(0.36, 0.50, damp + (m3 - 0.5) * 0.10));
	vec3 me = mix(texture(grass_a, wp.xz / 1.65).rgb, texture(grass_a, wp.zx / 11.0).rgb, 0.45) * mix(vec3(0.66, 0.46, 0.72), vec3(1.05, 0.56, 0.95), m2);
	g = mix(g, me, smoothstep(0.52, 0.66, damp + (m3 - 0.5) * 0.08));
	vec3 nm = mix(texture(puna_n, wp.xz / 4.6).xyz, texture(grass_n, wp.xz / 1.65).xyz, smoothstep(0.52, 0.66, damp)) * 2.0 - 1.0;
	vec3 nn = normalize(n + vec3(nm.x, 0.0, -nm.y) * 0.6 * near);
	float ro = 0.95;
	// scrub, and from a mile off the woods: they are dark, and they tell one how large the hill is
	float bu = smoothstep(0.60, 0.70, vn(wp * vec3(0.30, 0.18, 0.30) + 11.0)) * smoothstep(0.40, 0.62, m1 * 0.5 + m2 * 0.5) * smoothstep(34.0, 110.0, d) * (1.0 - smoothstep(700.0, 1700.0, d));
	float wo = smoothstep(0.55, 0.66, vn(wp * vec3(0.042, 0.02, 0.042) + 20.0)) * smoothstep(0.38, 0.60, m1) * smoothstep(320.0, 900.0, d) * (1.0 - smoothstep(330.0, 460.0, wp.y));
	vec3 leaf = mix(vec3(0.030, 0.042, 0.022), vec3(0.062, 0.070, 0.030), m3);
	// high up: stones and grass, then snow
	float high = far_land * smoothstep(120.0, 520.0, wp.y + (m1 - 0.5) * 260.0);
	g = mix(g, texture(puna_a, wp.xz / 23.0).rgb * vec3(0.74, 0.86, 1.10), high * 0.8);
	// by the lake
	float sh = smoothstep(lake + 9.0, lake + 2.0, wp.y + (m2 - 0.5) * 6.0);
	g = mix(g, texture(shingle_a, wp.xz / 1.5).rgb * 0.75, sh);
	g = mix(g, leaf, max(bu * 0.86, wo * 0.80) * (1.0 - sh) * (1.0 - min(COLOR.g * 1.4, 1.0)));
	// where people live and walk: grit trodden hard, and wherever nobody treads the steppe comes back into it
	if (COLOR.g > 0.002) {
		vec3 tr = mix(texture(yard_a, wp.xz / 3.1).rgb, texture(yard_a, u / 8.7).rgb, 0.45) * vec3(1.50, 1.50, 1.95);
		vec3 st = mix(texture(step_a, u / 2.6).rgb, texture(step_a, wp.xz / 7.3).rgb, 0.35);
		float wild = smoothstep(0.44, 0.66, m2 * 0.55 + m3 * 0.45);
		float bi = clamp(COLOR.g * 1.15 + (m3 - 0.5) * 0.30, 0.0, 1.0);
		g = mix(g, mix(tr, st, wild) * mix(0.84, 1.10, m1), bi);
		vec3 sn = texture(step_n, u / 2.6).xyz * 2.0 - 1.0;
		vec2 off = vec2(0.83 * sn.x - 0.56 * sn.y, -0.56 * sn.x - 0.83 * sn.y);
		nn = normalize(mix(nn, normalize(n + vec3(off.x, 0.0, off.y) * mix(0.30, 0.80, wild) * near), bi));
	}
	g = mix(g, vec3(0.36, 0.27, 0.19) * (0.75 + 0.5 * m3), COLOR.r);
	// from a mile off no picture serves any more (a hundred of them side by side are a grain in the hill): crags, and the light on them
	float off = smoothstep(120.0, 470.0, d);
	vec3 crag = vec3(0.0);
	float gully = 1.0;
	if (off > 0.0) {      // (creases: the noise folded at its middle; each finer than the last, and gone before it is finer than the picture)
		vec3 q = wp + vec3(37.0, 0.0, 11.0) * (m1 - 0.5);
		vec4 a = vd(q * vec3(0.0095, 0.0050, 0.0095) + 5.0);
		vec4 b = vd(vec3(q.x * 0.0258 + q.z * 0.0082, q.y * 0.0120, q.z * 0.0258 - q.x * 0.0082) + 31.0);
		vec4 e = vd(vec3(q.x * 0.0520 - q.z * 0.0440, q.y * 0.0310, q.z * 0.0520 + q.x * 0.0440) + 77.0);
		float fe = 1.0 - smoothstep(1500.0, 4200.0, d);
		vec3 h = abs(vec3(a.w, b.w, e.w) * 2.0 - 1.0);
		crag = a.xyz * sign(a.w - 0.5) + b.xyz * sign(b.w - 0.5) * 0.60 + e.xyz * sign(e.w - 0.5) * 0.34 * fe;
		gully = smoothstep(0.0, 0.42, h.x) * 0.40 + smoothstep(0.0, 0.40, h.y) * 0.36 + mix(0.6, smoothstep(0.0, 0.45, h.z), fe) * 0.24;
		nn = normalize(mix(nn, normalize(n - vec3(crag.x, crag.y * 0.35, crag.z) * mix(0.10, 0.80, smoothstep(0.96, 0.72, n.y))), off));
		g *= mix(1.0, mix(0.72, 1.08, gully), off);
	}
	// the stone
	float rw = smoothstep(0.80, 0.63, n.y + (m2 - 0.5) * 0.30 + (m3 - 0.5) * 0.12 + 0.24 * min(COLOR.g * 1.6, 1.0) - 0.05 * far_land);      // (a bank between two rows of houses is earth)
	if (rw > 0.001) {
		vec3 b = abs(n);
		b = b * b * b * b;
		b /= b.x + b.y + b.z;
		float s = wp.y + (m1 - 0.5) * 16.0 + wp.x * 0.018 + (m2 - 0.5) * 4.0 + (m3 - 0.5) * 1.2;
		float wl = smoothstep(-31.0, -26.5, s);
		float ws = 1.0 - smoothstep(-106.0, -99.0, s);
		float wr = max(0.0, 1.0 - wl - ws);
		vec3 c = vec3(0.0);
		vec3 o = vec3(0.0);
		if (wl > 0.0) {
			vec3 a = upright(lime_a, wp, 17.0, b);
			c += wl * mix(vec3(lum(a)), a, 0.72) * vec3(0.90, 0.90, 0.92);
			o += wl * bumps(lime_n, wp, 17.0, b);
		}
		if (wr > 0.0) {
			// (two sizes of it at once, and both out of the level: one picture above the other gave the hill as many white seams as bacon has)
			vec3 p1 = wp + vec3(0.0, (m1 - 0.5) * 9.0 + (vn(wp * 0.027 + 50.0) - 0.5) * 8.0, 0.0);
			vec3 a = mix(upright(red_a, p1, 11.0, b), upright(red_a, p1 + vec3(13.0, 5.0, 29.0), 31.0, b), 0.55);
			c += wr * mix(vec3(lum(a)), a, 0.62) * vec3(0.90, 0.98, 1.02);
			o += wr * bumps(red_n, p1, 11.0, b) * 0.7;
		}
		if (ws > 0.0) {
			vec3 a = upright(slate_a, wp + vec3(0.0, (m1 - 0.5) * 9.0, 0.0), 9.0, b);
			c += ws * mix(vec3(lum(a)), a, 0.5) * vec3(0.62, 0.62, 0.64);
			o += ws * bumps(slate_n, wp + vec3(0.0, (m1 - 0.5) * 9.0, 0.0), 9.0, b);
		}
		c *= mix(1.0, 0.45 + 2.0 * lum(upright(lime_a, wp + 40.0, 3.7, b)), 0.55 * near);      // close to, the same again and smaller
		if (off > 0.0) {      // (the three stones' own colours, and the gullies dark)
			vec3 far = wl * vec3(0.250, 0.226, 0.192) + wr * vec3(0.215, 0.118, 0.084) + ws * vec3(0.092, 0.088, 0.084);
			c = mix(c, far * mix(0.42, 1.24, gully) * mix(0.84, 1.14, m2), off);
		}
		c = mix(c, vec3(lum(c)) * vec3(1.02, 0.94, 0.84), max(far_land * 0.7, 0.6 * smoothstep(40.0, 190.0, wp.y)));
		float ledge = smoothstep(0.52, 0.72, n.y + (m3 - 0.5) * 0.30);
		c = mix(c, leaf * 1.6, ledge * smoothstep(0.50, 0.66, m2) * 0.75);
		g = mix(g, c, rw);
		nn = normalize(mix(nn, normalize(n + o * 1.1 * (1.0 - smoothstep(140.0, 700.0, d))), rw));
		ro = mix(ro, 0.84, rw);
	}
	float snow = far_land * smoothstep(620.0, 980.0, wp.y + (m1 - 0.5) * 420.0) * smoothstep(0.50, 0.72, n.y);
	g = mix(g, vec3(0.78, 0.82, 0.88), snow);
	float wet = smoothstep(lake + 1.6, lake + 0.2, wp.y);
	ALBEDO = g * mix(1.0, 0.45, wet);
	ROUGHNESS = mix(ro, 0.35, wet);
	SPECULAR = 0.22;
	NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
}
