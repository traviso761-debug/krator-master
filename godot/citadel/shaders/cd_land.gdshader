shader_type spatial;
render_mode cull_back;
// THE LAND ROUND THE CITADEL (standalone scene only; the open world has its own ground). Meadow, shingle by the lake, and on the cliffs the Vale's three stones in
// the order they lie: slate, over it red sandstone in beds, white limestone on top. COLOR.r: trodden ground, COLOR.g: ground built on.
uniform sampler2D grass_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D shingle_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tundra_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_n : filter_linear_mipmap_anisotropic, repeat_enable;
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

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(wn);
	float d = length(CAMERA_POSITION_WORLD - wp);
	float m1 = vn(wp * 0.011);
	float m2 = vn(wp * 0.07 + 7.0);
	float m3 = vn(wp * 0.45 + 3.0);
	// the meadow: two sizes of the same grass, dry and green by turns, flowers where it is left alone
	vec3 g = mix(texture(grass_a, wp.xz / 1.65).rgb, texture(grass_a, wp.zx / 11.0).rgb, 0.45);
	g *= mix(vec3(0.70, 0.56, 0.85), vec3(1.55, 0.80, 1.35), smoothstep(0.25, 0.8, m1 * 0.65 + m2 * 0.35));
	float fl = smoothstep(0.62, 0.80, m2) * smoothstep(0.55, 0.9, m3) * (1.0 - smoothstep(60.0, 260.0, d));
	g = mix(g, mix(vec3(0.52, 0.10, 0.20), vec3(0.55, 0.36, 0.06), step(0.5, m1)), fl * 0.45);
	vec3 nm = texture(grass_n, wp.xz / 1.65).xyz * 2.0 - 1.0;
	vec3 nn = normalize(n + vec3(nm.x, 0.0, -nm.y) * 0.5 * (1.0 - smoothstep(40.0, 180.0, d)));
	float ro = 0.94;
	// high up: tundra, snow
	float high = far_land * smoothstep(120.0, 520.0, wp.y + (m1 - 0.5) * 260.0);
	g = mix(g, texture(tundra_a, wp.xz / 9.0).rgb * vec3(0.85, 0.95, 0.75), high);
	// by the lake
	float sh = smoothstep(lake + 9.0, lake + 2.0, wp.y + (m2 - 0.5) * 6.0);
	g = mix(g, texture(shingle_a, wp.xz / 1.5).rgb * 0.75, sh);
	// where people live and walk: grit trodden hard, and wherever nobody treads the steppe comes back into it
	if (COLOR.g > 0.002) {
		vec2 u = vec2(wp.x * 0.83 - wp.z * 0.56, wp.x * 0.56 + wp.z * 0.83);
		vec3 tr = mix(texture(yard_a, wp.xz / 3.1).rgb, texture(yard_a, u / 8.7).rgb, 0.45) * vec3(1.50, 1.50, 1.95);
		vec3 st = mix(texture(step_a, u / 2.6).rgb, texture(step_a, wp.xz / 7.3).rgb, 0.35);
		float wild = smoothstep(0.44, 0.66, m2 * 0.55 + m3 * 0.45);
		float bu = clamp(COLOR.g * 1.15 + (m3 - 0.5) * 0.30, 0.0, 1.0);
		g = mix(g, mix(tr, st, wild) * mix(0.84, 1.10, m1), bu);
		vec3 sn = texture(step_n, u / 2.6).xyz * 2.0 - 1.0;
		vec2 off = vec2(0.83 * sn.x - 0.56 * sn.y, -0.56 * sn.x - 0.83 * sn.y);
		nn = normalize(mix(nn, normalize(n + vec3(off.x, 0.0, off.y) * mix(0.30, 0.80, wild) * (1.0 - smoothstep(40.0, 180.0, d))), bu));
	}
	g = mix(g, vec3(0.36, 0.27, 0.19) * (0.75 + 0.5 * m3), COLOR.r);
	// stone
	float rw = smoothstep(0.83, 0.66, n.y + (m2 - 0.5) * 0.20);
	if (rw > 0.001) {
		vec3 b = abs(n);
		b = b * b * b;
		b /= b.x + b.y + b.z;
		vec3 q = wp / 5.2;
		vec3 ra = texture(rock_a, q.zy).rgb * b.x + texture(rock_a, q.xz).rgb * b.y + texture(rock_a, q.xy).rgb * b.z;
		float lum = dot(ra, vec3(0.3, 0.5, 0.2)) / 0.22;
		float s = wp.y + (m1 - 0.5) * 16.0 + wp.x * 0.018 + (m2 - 0.5) * 2.4;
		float beds = vn(vec3(3.1, s * 0.85, 9.7));
		float thin = vn(vec3(11.0, s * 3.1, 2.0));
		vec3 lime = mix(vec3(0.50, 0.44, 0.35), vec3(0.66, 0.60, 0.50), beds);
		vec3 red = mix(vec3(0.185, 0.092, 0.066), vec3(0.330, 0.200, 0.142), beds);
		red = mix(red, vec3(0.44, 0.34, 0.255), 0.55 * smoothstep(0.78, 0.92, thin));
		vec3 slate = mix(vec3(0.085, 0.10, 0.125), vec3(0.20, 0.215, 0.235), beds * 0.6 + thin * 0.4);
		vec3 c = mix(slate, red, smoothstep(-104.0, -98.0, s));
		c = mix(c, lime, smoothstep(-30.0, -26.0, s));
		c = mix(c, mix(vec3(0.24, 0.22, 0.21), vec3(0.34, 0.27, 0.22), m1), max(far_land * 0.8, 0.75 * smoothstep(40.0, 190.0, wp.y)));
		c *= mix(0.62, 1.18, clamp(lum * 0.55, 0.0, 1.0)) * mix(0.70, 1.0, smoothstep(0.12, 0.30, thin));
		// moss and streaks of damp
		c = mix(c, vec3(0.10, 0.13, 0.035), smoothstep(0.60, 0.80, m2) * smoothstep(0.35, 0.7, n.y) * 0.8);
		vec3 r1 = texture(rock_n, q.zy).xyz * 2.0 - 1.0;
		vec3 r2 = texture(rock_n, q.xy).xyz * 2.0 - 1.0;
		vec3 rn = normalize(n + (vec3(0.0, r1.y, r1.x) * b.x + vec3(r2.x, r2.y, 0.0) * b.z) * 0.85 * (1.0 - smoothstep(90.0, 420.0, d)));
		g = mix(g, c, rw);
		nn = normalize(mix(nn, rn, rw));
		ro = mix(ro, 0.80, rw);
	}
	float snow = far_land * smoothstep(620.0, 980.0, wp.y + (m1 - 0.5) * 420.0) * smoothstep(0.50, 0.72, n.y);
	g = mix(g, vec3(0.78, 0.82, 0.88), snow);
	float wet = smoothstep(lake + 1.6, lake + 0.2, wp.y);
	ALBEDO = g * mix(1.0, 0.45, wet);
	ROUGHNESS = mix(ro, 0.35, wet);
	SPECULAR = 0.25;
	NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
}
