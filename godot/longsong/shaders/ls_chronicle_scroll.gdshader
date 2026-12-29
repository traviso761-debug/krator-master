shader_type spatial;
render_mode cull_back;
// THE YEAR, ON ONE SHEET (the Chronicle Hall). Laid with UV in metres: x across the sheet (0: the side the pen sits on), y along it from the year's first day.
// A day is a column, `day` wide, that begins at the far edge and comes toward whoever writes it, in three files of signs; the days go on from left to right. No two days
// are as long as one another. What is written today is written as far as the hour has come, and the last of it is wet.
//   today   the day of the year, and how much of it is over: 260.7
//   ahead   a day that has one line in it already
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D signs : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D digits : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float wide = 1.05;
uniform float day = 0.06;
uniform float today = 260.7;
uniform float ahead = 279.0;
uniform float ahead_n = 27.0;
uniform vec3 tint = vec3(0.93, 0.88, 0.77);
uniform vec3 old = vec3(0.93, 0.80, 0.60);
uniform float tile = 1.3;
uniform bool bare = false;              // (what comes off the reel: the same paper, and nothing on it)

const float FILE = 0.0172;              // a file of signs is so broad ...
const float STEP = 0.0150;              // ... and a sign so far from the next
const float HEAD = 0.062;               // the margin at the far edge: the day's number stands in it
const float FOOT = 0.045;

float h3(float a, float b, float c) {
	uvec3 q = uvec3(ivec3(int(a), int(b), int(c))) * uvec3(1597334673u, 3812015801u, 2798796415u);
	uint n = (q.x ^ q.y ^ q.z) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	return float(n) / 4294967295.0;
}

float sign_at(int id, vec2 q, vec2 g0, vec2 g1) {
	if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) {
		return 0.0;
	}
	id = id == 3 ? 14 : id;
	vec2 at = (vec2(float(id % 8), float(id / 8)) * 64.0 + 6.0 + q * 52.0) / 512.0;
	return textureGrad(signs, at, g0 * 52.0 / 512.0, g1 * 52.0 / 512.0).r;
}

float digit_at(int id, vec2 q, vec2 g0, vec2 g1) {
	if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) {
		return 0.0;
	}
	vec2 k = vec2(320.0, 128.0);
	vec2 at = (vec2(float(id % 5), float(id / 5)) * 64.0 + 6.0 + q * 52.0) / k;
	return textureGrad(digits, at, g0 * 52.0 / k, g1 * 52.0 / k).r;
}

// how far down its column a day goes, 0..1
float full(float d) {
	float a = h3(d, 3.0, 11.0);
	float b = h3(floor(d / 5.0), 7.0, 5.0);
	float r = mix(0.22, 0.86, a * a * 0.6 + b * 0.4);
	return h3(d, 9.0, 2.0) > 0.94 ? 1.0 : h3(d, 9.0, 2.0) < 0.05 ? 0.09 : r;
}

void fragment() {
	vec2 gx = dFdx(UV);
	vec2 gy = dFdy(UV);
	float a_px = max(length(vec2(gx.x, gy.x)), length(vec2(gx.y, gy.y)));
	float s_px = min(length(vec2(gx.x, gy.x)), length(vec2(gx.y, gy.y)));
	float d = floor(UV.y / day);
	float inn = UV.y - d * day;                            // how far into the day's own breadth
	float down = wide - UV.x - HEAD;                       // how far down its column
	float rows = floor((wide - HEAD - FOOT) / STEP);
	float f = floor((inn - 0.0040) / FILE);
	float r = floor(down / STEP);
	float now = floor(today);
	float ink = 0.0;
	float mean = 0.0;
	float shine = 0.0;
	float red = 0.0;
	if (!bare && d >= 0.0 && UV.y < 365.0 * day) {
		float n = floor(rows * full(d));                   // (three files, the last a little shorter)
		float many = n * 3.0 - floor(h3(d, 4.0, 4.0) * n * 0.8);
		if (d == now) {
			many = floor(many * fract(today)) + 9.0;
			n = max(4.0, ceil(many / 3.0));
		}
		bool one = d == ahead;
		if (one) {
			many = ahead_n;
			n = 64.0;
		}
		float at = f * n + r;
		bool here = f >= 0.0 && f < 3.0 && r >= 0.0 && r < n && (one || d <= now);
		if (here && at < many) {
			vec2 off = (vec2(h3(at, d, 31.0), h3(at, d, 32.0)) - 0.5) * 0.14;
			vec2 q = vec2((inn - 0.0040) / FILE - f, down / STEP - r) * vec2(FILE, STEP) / 0.0136 - vec2(0.12, 0.05) + off;
			vec2 g0 = vec2(gx.y, -gx.x) / 0.0136;
			vec2 g1 = vec2(gy.y, -gy.x) / 0.0136;
			bool gap = h3(at, d, 3.0) < 0.17;
			ink = gap ? 0.0 : sign_at(int(h3(at, d, 1.0) * 63.99), q, g0, g1);
			mean = 0.30;
			shine = d == now && many - at < 12.0 ? smoothstep(12.0, 4.0, many - at) : 0.0;
		}
		// in the margin: the number of the day; and at each seventh, and each quarter's end, a seal
		if (down < 0.0 && (d <= now)) {
			float m = (inn - 0.006) / 0.0155;
			float n2 = floor(m);
			vec2 q = vec2(m - n2, (down + 0.031) / 0.0150) * vec2(1.05, 1.0);
			if (n2 >= 0.0 && n2 < 3.0) {
				float num = d + 1.0;
				float p10 = n2 == 0.0 ? 100.0 : (n2 == 1.0 ? 10.0 : 1.0);
				ink = digit_at(int(mod(floor(num / p10), 10.0)), q, vec2(gx.y, -gx.x) / 0.0155, vec2(gy.y, -gy.x) / 0.0155) * 0.75;
				mean = down > -0.031 && down < -0.016 ? 0.20 : 0.0;
			}
			float w7 = mod(d, 7.0);
			float w91 = mod(d, 91.0);
			if (w7 == 6.0 || w91 == 90.0) {
				float R = w91 == 90.0 ? 0.0235 : 0.0085;
				vec2 c = vec2(inn - day * 0.5, down + (w91 == 90.0 ? 0.036 : 0.046));
				float e = max(abs(c.x), abs(c.y));
				float in_ = clamp((R - e) / a_px + 0.5, 0.0, 1.0);
				float cut = w91 == 90.0 ? sign_at(int(d) % 61, c / (2.0 * R) * 1.25 + 0.5, vec2(gx.y, -gx.x) / (2.0 * R), vec2(gy.y, -gy.x) / (2.0 * R)) : 0.0;
				red = in_ * (1.0 - cut * 0.9);
				if (in_ > 0.5) { ink = 0.0; mean = 0.0; }
			}
		}
	}
	float near = clamp(0.0136 / a_px / 3.0 - 0.15, 0.0, 1.0);
	ink = mix(mean * 1.05, pow(ink, 0.72), near);
	vec3 sheet = texture(alb, UV.yx / tile + vec2(0.31, 0.77)).rgb;
	float grain = dot(sheet, vec3(0.3333));
	float age = bare ? 0.0 : clamp(1.0 - UV.y / (max(today, 1.0) * day), 0.0, 1.0);
	vec3 c = mix(vec3(grain), sheet, 0.35) * mix(tint, old, 0.62 * age) * 1.26;
	// it is not one sheet but many, laid one a finger over the next
	float join = mod(UV.y + 0.37, 1.22);
	c *= 1.0 - 0.10 * smoothstep(0.016 + a_px, 0.016, join) - 0.16 * clamp((0.0009 - abs(join - 0.016)) / a_px + 0.5, 0.0, 1.0) * min(1.0, 0.0018 / a_px);
	c = mix(c, mix(vec3(0.045, 0.034, 0.026), vec3(0.005, 0.005, 0.007), shine), clamp(ink, 0.0, 1.0) * mix(0.93, 0.98, shine));
	c = mix(c, vec3(0.42, 0.045, 0.022), red * 0.88);
	ALBEDO = c;
	ROUGHNESS = mix(0.86, 0.14, clamp(ink, 0.0, 1.0) * shine);
	SPECULAR = mix(0.16, 0.75, clamp(ink, 0.0, 1.0) * shine);
}
