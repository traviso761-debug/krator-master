shader_type spatial;
render_mode cull_back;
// THE ANDENES: dry walls of fitted stone, grey with rust and tan among it, lichens on them, moss at the head and the foot, dark where the earth behind them weeps; and that earth:
// red where it has been dug, black where it has been fed, herbs, and what the shrubs have let fall.
// Steps and paving are of sawn stone, one piece each (COLOR.r 0.5; b: metres from the flight's open side, halved; a: metres behind the step's edge, over 1.6): paler, hollow and
// smooth where people tread, and their edges are limed, which is gone again in the middle.
// UV: metres along the wall and down it; on the earth: metres along and back. COLOR.r: 0 a wall, 0.25 a single slab, 1 earth; g: this stretch's lot; b: how wet; a: how far up
// the wall (1 its head), on the earth how far back.
uniform sampler2D stone_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soil_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D herb_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D step_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D step_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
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
float lum(vec3 c) { return dot(c, vec3(0.3, 0.55, 0.15)); }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(wn);
	float d = length(CAMERA_POSITION_WORLD - wp);
	float near = 1.0 - smoothstep(30.0, 130.0, d);
	float px = max(fwidth(wp.x) + fwidth(wp.z), fwidth(wp.y));
	float m1 = vn(wp * 0.055 + 3.0);
	float m2 = vn(wp * 0.33 + 11.0);
	float m3 = vn(wp * 1.7 + 23.0);
	float m4 = mix(0.5, vn(wp * 7.3 + 31.0), 1.0 - smoothstep(0.03, 0.12, px));
	float lot = COLOR.g;
	vec3 c;
	vec3 nn = n;
	float ro = 0.93;
	float wet = COLOR.b;
	if (COLOR.r > 0.4 && COLOR.r < 0.6) {
		wet = 0.0;
		float across = COLOR.b * 2.0;
		float back = COLOR.a * 1.6;
		float flat_ = smoothstep(0.5, 0.8, n.y);
		vec2 q = UV / 1.35 + vec2(lot * 3.1, lot * 1.7);
		if (lot > 0.5) { q = vec2(q.y, -q.x); }
		vec3 a = texture(step_a, q).rgb;
		vec3 tn = texture(step_n, q).xyz * 2.0 - 1.0;
		float gl = lum(a) / 0.36;
		float foot = exp(-pow((across - 0.70) / 0.34, 2.0));
		float worn = clamp(foot + (m4 - 0.5) * 0.35 + (m3 - 0.5) * 0.30, 0.0, 1.0) * flat_;
		vec3 tone = mix(vec3(0.245, 0.222, 0.188), vec3(0.205, 0.196, 0.184), h3(ivec3(int(lot * 255.0 + 0.5), 3, 7)));
		tone *= mix(0.90, 1.08, h3(ivec3(int(lot * 255.0 + 0.5), 11, 5)));
		c = tone * mix(0.62, 1.30, clamp(gl - 0.35, 0.0, 1.0)) * mix(0.88, 1.10, m2);
		// lichens and dirt where nobody treads, along the wall and at the foot of a riser; and a shine where everybody does
		float left_ = (1.0 - worn) * smoothstep(0.42, 0.62, m3 * 0.55 + m4 * 0.45);
		c = mix(c, c * vec3(0.70, 0.74, 0.56), left_ * 0.55);
		c *= mix(1.0, 0.80, (1.0 - flat_) * smoothstep(1.2, 1.5, back));
		c *= mix(1.0, 0.70, smoothstep(1.02, 1.36, across + (m4 - 0.5) * 0.2) * flat_ * step(back, 0.5));
		c = mix(c, c * 1.10, worn * 0.5);
		// the limed edge: a hand's breadth on the tread, and all of the edge itself
		float fw = max(fwidth(back), 0.004);
		float lime = 1.0 - smoothstep(0.052 - fw, 0.052 + fw, back + (m4 - 0.5) * 0.022);
		float gone = smoothstep(0.42, 0.74, foot + (m4 - 0.5) * 0.45 + (m3 - 0.5) * 0.30);
		lime *= 1.0 - 0.95 * gone;
		c = mix(c, vec3(0.640, 0.612, 0.545) * mix(0.80, 1.06, m3) * mix(0.90, 1.05, clamp(gl - 0.5, 0.0, 1.0)), lime * 0.92);
		vec3 t = normalize(cross(n, vec3(0.0, 1.0, 0.0)) + vec3(1e-4, 0.0, 0.0));
		vec3 b = cross(t, n);
		tn *= mix(1.0, 0.35, worn);
		nn = normalize(n.y > 0.7 ? n + vec3(tn.x, 0.0, tn.y) * 0.55 * near : n + (t * tn.x + b * tn.y) * 0.6 * near);
		ro = mix(0.90, 0.62, worn);
	} else if (COLOR.r < 0.6) {
		// two layings of the same stones: large ones below, small ones to level it off under the head; and in some stretches the smaller hand has built the upper half
		vec2 q = UV;
		float mf = COLOR.a + (vn(vec3(q.x * 0.9, 3.0, 17.0)) - 0.5) * 0.09 - (lot > 0.66 ? 0.50 : 0.86);
		float mend = smoothstep(-0.006, 0.006, mf);
		float seam = (1.0 - smoothstep(0.003, 0.012, abs(mf))) * near * 0.6;      // (a joint between the two)
		vec2 qa = q / 2.7;
		vec2 qb = vec2(-q.x, q.y) / 1.60 + vec2(0.29, 0.4);
		vec3 a = mix(texture(stone_a, qa).rgb, texture(stone_a, qb).rgb, mend);
		vec3 tn = mix(texture(stone_n, qa).xyz, texture(stone_n, qb).xyz * vec3(-1.0, 1.0, 1.0) + vec3(1.0, 0.0, 0.0), mend) * 2.0 - 1.0;
		if (COLOR.r > 0.1) {      // (a slab: no joints in it)
			a = texture(stone_a, q / 5.2 + lot).rgb * 1.12;
			a = mix(vec3(lum(a)), a, 0.5) * 1.05;
			tn *= vec3(0.35, 0.35, 1.0);
		}
		float gl = lum(a) / 0.155 * mix(1.0, 0.22, seam);
		// its colour: what the hill is made of at that height, slate low down, rust-red sandstone in the middle, pale lime above, and each wall built of more than one
		float up = smoothstep(-116.0, -84.0, wp.y + (m1 - 0.5) * 24.0) * 0.5 + smoothstep(-52.0, -22.0, wp.y + (m1 - 0.5) * 20.0) * 0.5;
		vec3 low = vec3(0.128, 0.122, 0.132);
		vec3 mid = vec3(0.196, 0.142, 0.106);
		vec3 hi = vec3(0.262, 0.226, 0.172);
		vec3 tone = up < 0.5 ? mix(low, mid, up * 2.0) : mix(mid, hi, up * 2.0 - 1.0);
		// (stone by stone: grey, tan, rust; as large as a stone is)
		float st = vn(vec3(floor(q.x / 0.62 + 0.4 * sin(q.y * 2.3)), floor(q.y / 0.46), 29.0) + 0.5);
		tone = mix(tone, tone * vec3(1.18, 0.88, 0.70), smoothstep(0.56, 0.80, st) * 0.8);
		tone = mix(tone, vec3(lum(tone)) * vec3(0.94, 0.98, 1.02), smoothstep(0.42, 0.18, st) * 0.8);
		c = tone * mix(0.30, 1.0, smoothstep(0.10, 0.95, gl)) * mix(0.84, 1.20, clamp(gl - 0.5, 0.0, 1.0)) * mix(0.82, 1.14, m2);
		// lichens, pale and here and there orange
		// (they sit in rounds from a coin to a plate, on the faces and not in the joints; from afar only a greyer cast is left of them)
		float m5 = mix(0.5, vn(wp * 23.0 + 47.0), 1.0 - smoothstep(0.010, 0.045, px));
		float li = smoothstep(0.545, 0.640, m4 * 0.52 + m5 * 0.26 + m3 * 0.22) * smoothstep(0.42, 0.70, m2 + (m3 - 0.5) * 0.5) * smoothstep(0.45, 0.9, gl);
		li = mix(li, 0.16 * smoothstep(0.42, 0.70, m2), smoothstep(0.03, 0.12, px));
		c = mix(c, c * 0.45 + mix(vec3(0.150, 0.155, 0.115), vec3(0.220, 0.112, 0.022), smoothstep(0.66, 0.74, m1 + (m4 - 0.5) * 0.2)), li * 0.75);
		// it weeps: down from the head, in streaks
		float run = vn(vec3(wp.x * 1.35, wp.y * 0.16, wp.z * 1.35) + 70.0) * 0.6 + vn(vec3(wp.x * 4.1, wp.y * 0.30, wp.z * 4.1) + 90.0) * 0.4;
		c *= mix(1.0, 0.56, smoothstep(0.52, 0.72, run) * smoothstep(0.05, 0.75, COLOR.a + (m3 - 0.5) * 0.3) * step(COLOR.r, 0.1));
		// moss: at the foot, under the head, and in the joints
		float mo = max(smoothstep(0.30, 0.0, COLOR.a + (m3 - 0.5) * 0.34), smoothstep(0.80, 1.05, COLOR.a + (m2 - 0.5) * 0.5) * 0.7);
		mo = max(mo, (1.0 - smoothstep(0.18, 0.55, gl)) * smoothstep(0.40, 0.62, m2) * 0.8);
		mo *= smoothstep(0.30, 0.58, m1 * 0.5 + m3 * 0.5) * (1.0 - step(0.1, COLOR.r) * 0.7);
		c = mix(c, mix(vec3(0.036, 0.056, 0.018), vec3(0.090, 0.110, 0.030), m4) * mix(0.6, 1.2, gl), mo * 0.85);
		c *= mix(0.55, 1.0, smoothstep(0.0, 0.16, COLOR.a));      // (it stands in its own earth)
		vec3 t = normalize(cross(n, vec3(0.0, 1.0, 0.0)) + vec3(1e-4, 0.0, 0.0));
		vec3 b = cross(t, n);
		nn = normalize(n + (t * tn.x + b * tn.y) * 1.25 * mix(0.35, 1.0, near));
		if (n.y > 0.7) { nn = normalize(n + vec3(tn.x, 0.0, tn.y) * 0.8 * near); }
		ro = mix(0.90, 0.80, gl * 0.5);
	} else {
		float e = lum(texture(soil_a, wp.xz / 2.1).rgb) / 0.16;
		vec3 red = vec3(0.168, 0.094, 0.054);
		vec3 black = vec3(0.072, 0.047, 0.031);
		c = mix(red, black, smoothstep(0.36, 0.64, m2 * 0.6 + lot * 0.4)) * mix(0.55, 1.35, clamp(e * 0.5, 0.0, 1.0));
		float rows = 0.5 + 0.5 * sin(UV.x * 13.0 + (m3 - 0.5) * 3.0);      // (hoed)
		c *= mix(1.0, mix(0.66, 1.10, rows), 0.7 * near * step(0.45, lot));
		vec3 h = mix(texture(herb_a, wp.xz / 1.9).rgb, texture(herb_a, wp.zx / 6.3).rgb, 0.35) * vec3(0.95, 1.10, 0.62);
		float tooth = ((lum(h) - 0.085) * 1.6 + (vn(wp * 11.0 + 5.0) - 0.5) * 0.20 + (vn(wp * 37.0 + 2.0) - 0.5) * 0.14) * near;      // (what grows ends in blades, not in a haze)
		float grown = smoothstep(mix(0.40, 0.465, near), mix(0.58, 0.515, near), m3 * 0.35 + m2 * 0.35 + (1.0 - lot) * 0.42 + tooth);
		c = mix(c, h, grown);
		c = mix(c, h * 0.8, smoothstep(0.75, 0.98, COLOR.a + (m3 - 0.5) * 0.3));      // (along the wall behind, where no hoe goes)
		nn = normalize(n + vec3(m3 - 0.5, 0.0, m4 - 0.5) * 0.7 * near);
		c *= mix(0.62, 1.0, smoothstep(1.0, 0.72, COLOR.a));
	}
	ALBEDO = c * mix(1.0, 0.42, wet);
	ROUGHNESS = mix(ro, 0.28, wet);
	SPECULAR = 0.25;
	NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
}
