shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// THE COUNTRY ROUND THE HOUSE, on the four walls of the Room of Maps (cd_z_wheel.gd; tools/make_round.py): what one would see from the highest roof if the house were not there, true
// to the compass from the middle of the room, and all of it in lines of equal height. Each layer of heights has its own earth. A line that lies in the light is drawn in leaf, one in the
// shade in ink, and thicker; every hundredth metre is leaf all the way. Over the land the giant with its ring, and the way of the sun, a spot to each hour.
// `tab`: red and green the height over the lake (or the sky), blue the light, alpha the way to the next crest. It is read between its points, but never across a crest.
#include "res://citadel/shaders/cd_evening.gdshaderinc"
uniform sampler2D tab : filter_nearest, repeat_disable;
uniform sampler2D far_ : filter_linear, repeat_disable;
uniform vec3 mid = vec3(15.25, 1.6, -15.25);

const float HALF = 6.75;
const float FOOT = 0.15;
const float HEAD = 5.75;
const float CELL = 0.0120;      // (a point of the table, about, in metres)

const float TOP[14] = float[14](14.0, 45.0, 90.0, 140.0, 200.0, 280.0, 370.0, 470.0, 590.0, 730.0, 890.0, 1080.0, 1300.0, 9999.0);
// (from the water up: sand, olive, green earth, malachite in two grindings, ochre, burnt earth, madder, plum, violet, azurite, verditer, bone, white)
const vec3 TINT[14] = vec3[14](vec3(0.500, 0.420, 0.240), vec3(0.085, 0.125, 0.045), vec3(0.080, 0.190, 0.115), vec3(0.095, 0.270, 0.180), vec3(0.215, 0.340, 0.195),
	vec3(0.430, 0.265, 0.092), vec3(0.275, 0.088, 0.044), vec3(0.165, 0.034, 0.034), vec3(0.100, 0.030, 0.064), vec3(0.085, 0.085, 0.235), vec3(0.055, 0.170, 0.330),
	vec3(0.190, 0.410, 0.400), vec3(0.550, 0.600, 0.480), vec3(0.800, 0.760, 0.660));
const vec3 MIST = vec3(0.700, 0.600, 0.420);
// where the lime has come off: along the walls and up, how far round; the last number shifts the noise. Under the stairwell, where it once rained in, by the door, along the foot
const vec4 LOST[8] = vec4[8](vec4(12.75, 5.15, 0.95, 0.0), vec4(13.95, 5.05, 0.80, 3.0), vec4(49.25, 1.05, 0.42, 7.0), vec4(31.6, 3.55, 0.55, 11.0), vec4(24.9, 0.55, 0.42, 5.0),
	vec4(1.05, 3.90, 0.45, 9.0), vec4(43.1, 4.95, 0.50, 2.0), vec4(18.4, 4.70, 0.42, 6.0));
const float DEEP[5] = float[5](0.0, 6.0, 22.0, 60.0, 110.0);
const vec3 SEA[5] = vec3[5](vec3(0.231, 0.434, 0.371), vec3(0.068, 0.287, 0.296), vec3(0.016, 0.122, 0.216), vec3(0.009, 0.048, 0.150), vec3(0.005, 0.016, 0.072));
const vec3 INK = vec3(0.013, 0.009, 0.032);
// the giant: where it stands, its axis, the plane of its ring; and the plane of the sun's way (godot/krator/sky_model.gd at this place)
const vec3 GIANT = vec3(0.6219, 0.3778, -0.6859);
const vec3 AXIS = vec3(-0.0139, -0.8700, -0.4928);
const vec3 RING = vec3(-0.0277, -0.8783, -0.4774);
const vec3 POLE = vec3(0.0, 0.8614, 0.5080);
const vec3 NOON = vec3(0.0, 0.5080, -0.8614);
const float BELT[11] = float[11](-1.02, -0.74, -0.55, -0.36, -0.22, -0.05, 0.09, 0.30, 0.47, 0.69, 0.98);
const vec3 BLUE[12] = vec3[12](vec3(0.089, 0.231, 0.413), vec3(0.270, 0.445, 0.578), vec3(0.025, 0.093, 0.270), vec3(0.617, 0.716, 0.730), vec3(0.089, 0.231, 0.413), vec3(0.270, 0.445, 0.578),
	vec3(0.617, 0.716, 0.730), vec3(0.025, 0.093, 0.270), vec3(0.089, 0.231, 0.413), vec3(0.617, 0.716, 0.730), vec3(0.270, 0.445, 0.578), vec3(0.025, 0.093, 0.270));

vec4 high(vec4 r, vec4 g) { return (r * 65280.0 + g * 255.0) * 0.05 - 500.0; }

// a line every `every` metres of height: how much of it lies on this point. `steep`: metres of height to a metre of wall
float line(float h, float every, float steep, float wide, float px) {
	float off = abs(fract(h / every + 0.5) - 0.5) * every / steep;
	float gap = every / steep;
	float w = max(wide, px * 0.6);
	return clamp((wide * 0.5 + px * 0.5 - off) / px, 0.0, 1.0) * min(1.0, wide / px) * smoothstep(3.2 * w, 6.0 * w, gap);
}

float far_m(float v) { return 100.0 * exp(v * 5.3706); }

// WHAT GROWS ON THE HILLS: they are strewn, as the hills in old books are, with tufts in flower, each as large as its distance makes it. Four sizes of cells, each twice as fine as the
// one before; a tuft belongs to that whose size it has. a: how much of one lies here; rgb its colour
vec4 strewn(vec2 q, float px, float here) {
	vec4 r = vec4(0.0);
	float size = 0.200;
	for (int l = 0; l < 4; l++) {
		vec2 c = size * vec2(1.85, 1.60);
		vec2 g = floor(q / c);
		for (int k = 0; k < 6; k++) {
			vec2 n = g + vec2(float(k % 3) - 1.0, float(k / 3) - 1.0);
			float a = h1(n + float(l) * 17.0);
			float b = h1(n + float(l) * 17.0 + 51.0);
			vec2 foot = (n + vec2(0.24 + 0.52 * a, 0.15 + 0.58 * b)) * c;
			if (foot.x < 0.05 || foot.x > 8.0 * HALF - 0.05 || floor(foot.x / (2.0 * HALF)) != floor(q.x / (2.0 * HALF)) || h1(n + 91.0) > 0.80)
				continue;
			vec2 t = vec2(foot.x / (8.0 * HALF), (HEAD - foot.y) / (HEAD - FOOT));
			float d = far_m(textureLod(far_, t, 0.0).r);
			float w = 42.0 / d * (0.80 + 0.45 * h1(n + 7.0));
			if (w < size * 0.7071 || w >= size * 1.4142 && l > 0 || here < d * 0.985)
				continue;
			w = min(w, size * 1.4142);
			vec2 u = (q - foot) / w;
			if (abs(u.x) > 0.66 || u.y < -0.05 || u.y > 1.02)
				continue;
			vec4 tb = texelFetch(tab, ivec2(t * vec2(4096.0, 512.0)), 0);
			float h = (tb.r * 65280.0 + tb.g * 255.0) * 0.05 - 500.0;
			if (h < 3.0 || h > 720.0)
				continue;
			float p = px / w;
			float kind = h1(n + 23.0);
			float on = 0.0;
			vec3 col = mix(vec3(0.030, 0.085, 0.045), vec3(0.060, 0.120, 0.040), a);
			float bloom = 0.0;
			if (kind < 0.90) {      // blades that lean apart, and on three of them, or five, a flower
				bool grass = kind < 0.22;
				for (int m = 0; m < 5; m++) {
					float s = (float(m) - 2.0) * 0.5 + 0.22 * (h1(n + vec2(float(m) * 3.0, 5.0)) - 0.5);
					float tall = (grass ? 0.62 : 0.90) * (1.0 - 0.34 * abs(s)) - 0.10 * h1(n + vec2(float(m), 31.0));
					float v = clamp(u.y / tall, 0.0, 1.0);
					float x = s * 0.50 * v * sqrt(v);
					float thick = 0.040 * (1.0 - v) * (0.4 + 2.4 * v) + 0.010;
					on = max(on, clamp((thick - abs(u.x - x)) / p + 0.5, 0.0, 1.0) * clamp((tall - u.y) / p + 0.5, 0.0, 1.0) * clamp((u.y + 0.02) / p + 0.5, 0.0, 1.0));
					if (!grass && (m % 2 == 0 || b > 0.6)) {
						vec2 f = u - vec2(s * 0.50, tall);
						float e = (0.098 - 0.012 * abs(s)) * (0.72 + 0.28 * cos(5.0 * atan(f.y, f.x) + float(m) * 2.0));
						bloom = max(bloom, clamp((e - length(f)) / p + 0.5, 0.0, 1.0));
					}
				}
				float pick = h1(n + 67.0);
				vec3 petal = pick < 0.34 ? vec3(0.400, 0.045, 0.040) : pick < 0.62 ? vec3(0.740, 0.670, 0.530) : pick < 0.82 ? vec3(0.045, 0.110, 0.350) : vec3(0.620, 0.330, 0.060);
				col = mix(col, petal, bloom);
				on = max(on, bloom);
			} else {      // a tree like a flame, standing by itself
				float v = clamp((u.y - 0.10) / 0.90, 0.0, 1.0);
				float wide = 0.150 * sqrt(v) * (1.0 - v) * 2.6 * (1.0 + 0.10 * sin(u.y * 40.0 + a * 9.0));
				on = clamp((wide - abs(u.x)) / p + 0.5, 0.0, 1.0) * step(0.10, u.y);
				on = max(on, clamp((0.020 - abs(u.x)) / p + 0.5, 0.0, 1.0) * step(u.y, 0.14) * step(-0.02, u.y));
				col = mix(vec3(0.020, 0.055, 0.045), vec3(0.050, 0.110, 0.070), smoothstep(-0.10, 0.08, -u.x));
			}
			on *= smoothstep(0.9, 3.2, w * 0.30 / px);
			if (on > r.a)
				r = vec4(mix(col, MIST, (1.0 - exp(-d / 13000.0)) * 0.62), on);
		}
		size *= 0.5;
	}
	return r;
}

void vertex() {
	at = VERTEX;
	TANGENT = normalize(cross(vec3(0.0, 1.0, 0.0), NORMAL));
	BINORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	// where on the four walls (whatever stands before one of them, the little wall with the arch, shows what is behind it)
	vec2 d = at.xz - mid.xz;
	float k = HALF / max(max(abs(d.x), abs(d.y)), 0.01);
	vec2 e = d * k;
	float y = mid.y + (at.y - mid.y) * k;
	bool ns = abs(d.y) >= abs(d.x);
	float j = ns ? (d.y < 0.0 ? 0.0 : 2.0) : (d.x > 0.0 ? 1.0 : 3.0);
	float s = ns ? (d.y < 0.0 ? e.x : -e.x) : (d.x > 0.0 ? e.y : -e.y);
	vec2 q = vec2(j * 2.0 * HALF + s + HALF, y);
	vec3 to = at - mid;
	float away = length(to);
	vec3 dir = to / away;
	float px = max(max(length(dFdx(at)), length(dFdy(at))) * 0.75, 1e-5);

	// the table, read by hand: a hand is never quite sure
	vec2 w = (vec2(n2(q * 6.0), n2(q * 6.0 + 40.0)) - 0.5) * 0.010 + (vec2(n2(q * 27.0 + 7.0), n2(q * 27.0 + 70.0)) - 0.5) * 0.0032;
	vec2 t = vec2((q.x + w.x) / (2.0 * HALF) * 1024.0, (HEAD - y - w.y) / (HEAD - FOOT) * 512.0) - 0.5;
	ivec2 i = ivec2(floor(t));
	vec2 f = t - vec2(i);
	int lo = int(j) * 1024;
	int x0 = clamp(i.x, lo, lo + 1023);
	int x1 = clamp(i.x + 1, lo, lo + 1023);
	int y0 = clamp(i.y, 0, 511);
	int y1 = clamp(i.y + 1, 0, 511);
	vec4 a = texelFetch(tab, ivec2(x0, y0), 0);
	vec4 b = texelFetch(tab, ivec2(x1, y0), 0);
	vec4 c = texelFetch(tab, ivec2(x0, y1), 0);
	vec4 g = texelFetch(tab, ivec2(x1, y1), 0);
	vec4 part = vec4((1.0 - f.x) * (1.0 - f.y), f.x * (1.0 - f.y), (1.0 - f.x) * f.y, f.x * f.y);
	vec4 hv = high(vec4(a.r, b.r, c.r, g.r), vec4(a.g, b.g, c.g, g.g));
	vec4 sv = (vec4(a.a, b.a, c.a, g.a) * 255.0 - 128.0) / 16.0;
	vec4 lv = vec4(a.b, b.b, c.b, g.b);
	float crest = dot(sv, part);
	float least = min(min(sv.x, sv.y), min(sv.z, sv.w));
	float most = max(max(sv.x, sv.y), max(sv.z, sv.w));
	bool sharp = most - least < 2.3;      // (a crest goes by here; where the numbers jump farther they only change from one crest to another)
	vec4 ok = vec4(1.0);
	if (sharp && least < 0.0 && most >= 0.0)
		ok = crest >= 0.0 ? step(vec4(0.0), sv) : vec4(1.0) - step(vec4(0.0), sv);
	vec4 sk = step(vec4(2700.0), hv);
	bool sky = dot(sk * ok, part) > 0.5 * dot(ok, part);
	ok *= sky ? sk : vec4(1.0) - sk;
	float sum = max(dot(ok, part), 1e-4);
	float h = dot(hv * ok, part) / sum;
	float shine = dot(lv * ok, part) / sum;
	vec2 wx = vec2((1.0 - f.y) * ok.x * ok.y, f.y * ok.z * ok.w);
	vec2 wy = vec2((1.0 - f.x) * ok.x * ok.z, f.x * ok.y * ok.w);
	vec2 grad = vec2(dot(vec2(hv.y - hv.x, hv.w - hv.z), wx) / max(wx.x + wx.y, 1e-3) * 1024.0 / (2.0 * HALF),
		dot(vec2(hv.z - hv.x, hv.w - hv.y), wy) / max(wy.x + wy.y, 1e-3) * 512.0 / (HEAD - FOOT));
	float steep = max(length(grad), 4.0);
	float dist = texture(far_, (t + 0.5) / vec2(4096.0, 512.0)).r;      // (by the logarithm: 100 m .. 21 km)

	// the lime, and the hand that laid the colour on
	vec3 lib = texture(alb, q / 2.3).rgb;
	float lap = clamp(dot(lib, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.45, 1.45);
	float cloud = 0.62 * n2(q * vec2(0.55, 0.8)) + 0.38 * n2(q * vec2(1.9, 2.6) + 20.0);
	float brush = 0.6 * n2(q * vec2(2.2, 26.0)) + 0.4 * n2(q * vec2(8.0, 80.0) + 9.0);

	vec3 col;
	float leaf = 0.0;
	float ink = 0.0;
	if (sky) {
		float up = dir.y;
		col = mix(vec3(0.700, 0.600, 0.400), vec3(0.470, 0.315, 0.115), smoothstep(-0.02, 0.33, up + 0.12 * (cloud - 0.5)));      // (saffron over one's head; where it meets the hills hardly more than lime)
		col *= mix(0.86, 1.12, cloud) * mix(0.95, 1.05, brush);
		// the giant
		float bb = dot(dir, GIANT);
		float hq = bb * bb - (1.0 - 0.06699);
		float edge = (acos(clamp(bb, -1.0, 1.0)) - 0.2618) * away;      // (metres on the wall to its rim)
		float before = 1e9;
		if (edge < 0.0 && hq > 0.0) {
			before = bb - sqrt(hq);
			vec3 n = (dir * before - GIANT) / 0.25882;
			vec3 u = normalize(cross(AXIS, GIANT));
			float lon = atan(dot(n, u), dot(n, cross(AXIS, u)));
			float lat = asin(clamp(dot(n, AXIS), -1.0, 1.0));
			float wave = (n2(vec2(lon * 3.6, lat * 3.0)) - 0.5) * 0.080 + (n2(vec2(lon * 11.0, lat * 8.0 + 30.0)) - 0.5) * 0.026 + (n2(vec2(lon * 34.0, lat * 20.0 + 60.0)) - 0.5) * 0.007;
			float l = lat + wave * cos(lat);
			float sl = max(length(vec2(dFdx(l), dFdy(l))), 1e-6) / px;      // (how fast it changes, to a metre of wall)
			vec3 blue = BLUE[0];
			float rim = 9.0;
			for (int n1 = 0; n1 < 11; n1++) {
				blue = mix(blue, BLUE[n1 + 1], clamp((l - BELT[n1]) / (sl * px) + 0.5, 0.0, 1.0));
				rim = min(rim, abs(l - BELT[n1]) / sl);
			}
			// within a belt thinner lines that go with it
			float thin = abs(fract((l + 0.010 * n2(vec2(lon * 9.0, lat * 30.0))) * 26.0 + 0.5) - 0.5) / 26.0 / sl;
			float ball = clamp(dot(n, normalize(vec3(-0.55, 0.62, 0.35) - dir * 0.5)) * 0.62 + 0.52, 0.0, 1.0);
			col = blue * mix(0.80, 1.14, brush) * mix(0.86, 1.10, cloud) * mix(0.42, 1.10, ball);
			ink = max(ink, clamp((0.0022 + px * 0.5 - rim) / px, 0.0, 1.0) * min(1.0, 0.0045 / px) * 0.85);
			ink = max(ink, clamp((0.0011 + px * 0.5 - thin) / px, 0.0, 1.0) * min(1.0, 0.0022 / px) * 0.62 * (1.30 - ball));
		}
		ink = max(ink, clamp((0.0040 + px * 0.5 - abs(edge)) / px, 0.0, 1.0) * min(1.0, 0.008 / px));
		// its ring, nearly from the side: tin leaf in five hoops
		float dn = dot(dir, RING);
		float tr = dot(GIANT, RING) / (abs(dn) < 1e-5 ? 1e-5 : dn);
		vec3 r3 = (dir * tr - GIANT) / 0.25882;
		float rr = length(r3);
		if (tr > 0.0 && rr > 1.28 && rr < 2.14 && tr < before) {
			float hoop = smoothstep(1.28, 1.30, rr) * (1.0 - smoothstep(2.12, 2.14, rr)) * (1.0 - smoothstep(0.02, 0.0, abs(rr - 1.74)));
			col = mix(col, vec3(0.62, 0.60, 0.55) * mix(0.8, 1.15, brush), hoop);
			leaf = -hoop;      // (under nought: tin)
			ink *= 1.0 - hoop;
		}
		// the way of the sun, a hair of gold between two of red, with a spot to each hour; behind the giant only its outline
		float lie = abs(dot(dir, POLE) - 0.0047) * away;
		float hour = 12.0 - atan(dir.x, dot(dir, NOON)) * 3.8197186;
		float near = (hour - floor(hour + 0.5)) * 0.2617994 * away;
		float spot = length(vec2(near, lie)) - 0.0088 * away;
		bool there = hour > 5.6 && hour < 18.4;
		bool hidden = edge < 0.0;
		float dash = hidden ? step(0.5, fract(hour * 14.0)) : 1.0;
		float hair = clamp((0.0048 + px * 0.5 - lie) / px, 0.0, 1.0) * min(1.0, 0.0096 / px) * dash * step(0.0, spot);
		float red = clamp((0.0100 + px * 0.5 - min(lie, max(spot, 0.0))) / px, 0.0, 1.0) * min(1.0, 0.0200 / px) * dash * (hidden ? 0.0 : 1.0);
		float disc = hidden ? clamp((0.0018 + px * 0.5 - abs(spot)) / px, 0.0, 1.0) * min(1.0, 0.0036 / px) : clamp(-spot / px + 0.5, 0.0, 1.0);
		if (there) {
			float m = max(hair, disc);
			col = mix(col, vec3(0.330, 0.042, 0.020) * mix(0.8, 1.15, brush), red * (1.0 - m) * 0.9);
			leaf = mix(leaf, 1.0, m);
			ink *= 1.0 - m;
			if (!hidden)
				ink = max(ink, clamp((0.0013 + px * 0.5 - abs(spot + 0.0026 * away)) / px, 0.0, 1.0) * min(1.0, 0.0026 / px) * 0.7);
		}
	} else if (h < 0.0) {
		float deep = -h;
		col = SEA[0];
		for (int n1 = 0; n1 < 4; n1++)
			col = mix(col, SEA[n1 + 1], smoothstep(DEEP[n1], DEEP[n1 + 1], deep));
		col *= mix(0.78, 1.20, brush) * mix(0.84, 1.14, cloud);
		// the shore's own lines, close together, as water comes ashore; then one to every ten metres of depth
		float pale = 0.0;
		for (int n1 = 1; n1 < 4; n1++) {
			float dd = abs(deep - 0.9 * float(n1 * n1)) / steep;
			pale = max(pale, clamp((0.0013 + px * 0.5 - dd) / px, 0.0, 1.0) * min(1.0, 0.0026 / px) * (0.95 - 0.22 * float(n1)));
		}
		pale = max(pale, line(h, 10.0, steep, 0.0026, px) * 0.70);
		col = mix(col, vec3(0.62, 0.66, 0.54), pale);
		col = mix(col, vec3(0.560, 0.500, 0.300), (1.0 - exp(-exp(dist * 5.3706) * 0.1 / 13.0)) * 0.42);
	} else {
		col = TINT[0];
		float under = 0.0;
		float over = TOP[0];
		float cut = 9.0;
		for (int n1 = 0; n1 < 13; n1++) {
			col = mix(col, TINT[n1 + 1], clamp((h - TOP[n1]) / (steep * px) + 0.5, 0.0, 1.0));
			if (h >= TOP[n1]) {
				under = TOP[n1];
				over = TOP[n1 + 1];
			}
			cut = min(cut, abs(h - TOP[n1]) / steep);
		}
		float in_ = clamp((h - under) / (min(over, under + 420.0) - under), 0.0, 1.0);
		float form = smoothstep(0.12, 0.98, shine);
		// (every layer is laid on wet and drawn out downwards: at its upper edge the full colour, at its foot hardly any)
		col = mix(col, mix(col, MIST, 0.80), pow(1.0 - in_, 1.4) * 0.62 * smoothstep(40.0, 90.0, h));
		col *= mix(0.80, 1.12, in_) * mix(0.40, 1.38, form) * mix(0.84, 1.14, cloud) * mix(0.90, 1.10, brush);
		float mist = 1.0 - exp(-far_m(dist) / 13000.0);
		col = mix(col, MIST, mist * 0.62);
		// behind every ridge the valley lies in haze
		if (sharp)
			col = mix(col, MIST, step(crest, 0.0) * exp(min(crest, 0.0) / 3.2) * mix(0.18, 0.75, mist));
		// the lines: in the shade broad and dark, in the light thin and of leaf
		float fat = mix(1.7, 0.65, form);
		float all = max(line(h, 2.0, steep, 0.0021 * fat, px) * 0.55, line(h, 10.0, steep, 0.0040 * fat, px) * 0.85);
		all = max(all, line(h, 50.0, steep, 0.0060 * fat, px) * 0.95);
		all = max(all, clamp((0.0016 * fat + px * 0.5 - cut) / px, 0.0, 1.0) * min(1.0, 0.0032 * fat / px));
		float lit = smoothstep(0.62, 0.86, shine + 0.10 * (cloud - 0.5));
		float hundred = line(h, 100.0, steep, 0.0070, px);
		ink = all * (1.0 - 0.45 * mist) * (1.0 - lit) * (1.0 - hundred);
		leaf = max(hundred, all * lit * 0.8) * (1.0 - 0.35 * mist);
	}
	// the crests
	if (sharp) {
		float wide = mix(0.0082, 0.0028, dist) / CELL;
		float pt = px / CELL;
		float m = clamp((wide + pt * 0.5 - abs(crest)) / pt, 0.0, 1.0) * min(1.0, 2.0 * wide / pt);
		ink = max(ink, m * 0.94);
		leaf *= 1.0 - m;
	}

	vec4 grown = strewn(q, px, sky ? 1e6 : far_m(dist));
	col = mix(col, grown.rgb, grown.a);
	ink *= 1.0 - grown.a;
	leaf *= 1.0 - grown.a;
	col *= mix(1.0, lap, 0.55);
	col = mix(col, INK, clamp(ink, 0.0, 1.0));
	// where the lime has come off; and a place as large as a hand where people have shown one another something
	float near_ = 0.0;
	float shift = 0.0;
	for (int n1 = 0; n1 < 8; n1++) {
		float m = 1.0 - length((q - LOST[n1].xy) / LOST[n1].z);
		if (m > near_) {
			near_ = m;
			shift = LOST[n1].w;
		}
	}
	float fr = 0.52 * n2(q * 3.1 + shift) + 0.30 * n2(q * 9.0 + shift) + 0.18 * n2(q * 31.0);
	float th = mix(1.10, 0.36, sqrt(near_));
	float fw = 0.006 + px * 0.5;
	vec3 off = vec3(smoothstep(th - fw, th + fw, fr), 0.0, 0.0);
	off.x = max(off.x, smoothstep(0.90, 0.93, n2(q * 23.0 + 3.0)) * smoothstep(0.60, 0.80, n2(q * 1.3 + 17.0)) * smoothstep(0.040, 0.008, px) * 0.6);      // (and everywhere the pitting of three hundred years)
	off.y = smoothstep(th - 0.030, th - 0.006, fr) * (1.0 - off.x);
	float crack = abs(n2(q * 0.92 + 1.6 * vec2(n2(q * 2.4), n2(q * 2.4 + 40.0)) + 0.22 * n2(q * 15.0)) - 0.5) / 1.9;
	off.z = clamp(0.0011 / max(px, 0.0011), 0.0, 1.0) * (1.0 - smoothstep(0.0004, 0.0011 + px * 0.6, crack * 0.9)) * smoothstep(0.52, 0.66, n2(q * 0.33 + 11.0));
	vec2 hand = q - vec2(3.0 * 2.0 * HALF + HALF + 5.15, 1.47);
	float worn = smoothstep(0.17, 0.02, length(hand * vec2(1.0, 0.82)) + 0.10 * (n2(q * 11.0) - 0.5) + 0.05 * (n2(q * 37.0) - 0.5));
	vec3 bare = vec3(0.56, 0.47, 0.34) * mix(0.8, 1.1, lap * 0.7);
	col = mix(col, mix(bare, vec3(0.42, 0.33, 0.21), 0.5), worn * 0.90);
	float gone = clamp(off.x + worn, 0.0, 1.0);
	col = mix(col, mix(bare, col, 0.34), off.x);      // (somebody has filled the holes, and gone over them once with what was left in the bowl)
	col = mix(col, vec3(0.70, 0.62, 0.48), off.y * 0.45);
	col = mix(col, INK * 2.0, off.z * 0.55);
	float gd = clamp(leaf, 0.0, 1.0) * (1.0 - gone) * (0.72 + 0.28 * step(0.24, n2(q * 90.0)));
	float tin = clamp(-leaf, 0.0, 1.0) * (1.0 - gone);
	ALBEDO = mix(col, gold * 1.45 * mix(0.85, 1.15, brush), gd);
	METALLIC = max(gd * 0.42, tin * 0.45);
	ROUGHNESS = mix(mix(0.84, 0.40, gd), 0.46, tin);
	SPECULAR = 0.25;
	NORMAL_MAP = texture(nrm, q / 2.3).rgb;
	NORMAL_MAP_DEPTH = 0.45;
}
