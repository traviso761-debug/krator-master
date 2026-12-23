shader_type spatial;
render_mode cull_back;
// A WRITTEN SHEET. The State's own signs (core/script/eternian-signs.json) in lines on paper, set by arithmetic and not from a picture:
// no two sheets in the building say the same, and none of them says it in English.
//   kind 0  a hand: words, lines, a short last line to a paragraph
//   kind 1  the book of those withdrawn: a name, and the day of it, line under line; the newest darker; then lines ruled and left
//   kind 2  a form: a heading, questions in print, answers by hand on a rule, a seal at the foot
// On a panel (sn_kit.gd `panel`): UV 0..1 over the sheet and a whole number to tell one from the next. On a bent leaf (`metres`): UV in metres.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D signs : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D digits : filter_linear_mipmap_anisotropic, repeat_disable;
uniform int kind = 0;
uniform bool metres = false;
uniform vec2 size = vec2(0.21, 0.296);
uniform vec4 edge = vec4(0.020, 0.024, 0.015, 0.022);      // the margins: left, head, right, foot
uniform float pitch = 0.0112;                              // from line to line
uniform float high = 0.0076;                               // a sign
uniform float written = 1.0;                               // how much of the sheet is
uniform float fresh = 0.0;                                 // so many lines, the last, are of this winter
uniform float ruled = 0.0;
uniform vec3 tint = vec3(0.86, 0.80, 0.65);
uniform float tile = 0.9;
uniform float spec = 0.18;
varying flat float who;

float h3(float a, float b, float c) {
	uvec3 q = uvec3(ivec3(int(a), int(b), int(c))) * uvec3(1597334673u, 3812015801u, 2798796415u);
	uint n = (q.x ^ q.y ^ q.z) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	return float(n) / 4294967295.0;
}

// one sign: which, and where in its square (0..1, from the top left); g0, g1: how far a pixel goes, in signs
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

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	who = floor(mod(o.x * 37.0 + o.z * 91.0 + o.y * 13.0, 4096.0));
}

void fragment() {
	float pid = metres ? 0.0 : floor(UV.x);
	vec2 k = metres ? vec2(1.0, -1.0) : size;            // (a bent sheet's v runs down below nought)
	vec2 p = vec2(UV.x - pid, UV.y) * k;                   // in metres from the head's left corner
	vec2 gx = dFdx(UV) * k;
	vec2 gy = dFdy(UV) * k;
	float a_px = max(length(vec2(gx.x, gy.x)), length(vec2(gx.y, gy.y)));      // metres to a pixel, the longer way
	float seed = pid * 7.0 + who;
	float w = size.x - edge.x - edge.z;
	float x = p.x - edge.x;
	float y = p.y - edge.y;
	float adv = high * 1.07;
	float ln = floor(y / pitch);
	float n = floor(x / adv);
	float lines = floor((size.y - edge.y - edge.w) / pitch);
	float many = floor(w / adv);
	float last = floor(lines * written + 0.5);
	bool in_it = x > 0.0 && x < w && ln >= 0.0 && ln < lines;
	float ink = 0.0;                                       // by hand
	float set = 0.0;                                       // in print
	float seal = 0.0;
	float mean = 0.0;                                      // what it comes to from too far to read
	// (a hand is not a machine: each sign a little off its place)
	vec2 off = (vec2(h3(n, ln, seed + 31.0), h3(n, ln, seed + 32.0)) - 0.5) * 0.16;
	vec2 q = vec2(x / adv - n, (y / pitch - ln) * pitch / high - (pitch / high - 1.0) * 0.45) * vec2(1.07, 1.0) + off;
	int id = int(h3(n, ln, seed) * 63.99);
	vec2 g0 = gx / high;
	vec2 g1 = gy / high;
	bool hers = in_it && ln < last;
	if (kind == 0 && hers) {
		float runs = many * (h3(ln, 5.0, seed) < 0.18 || ln == last - 1.0 ? mix(0.2, 0.8, h3(ln, 6.0, seed)) : 1.0);
		if (n < runs) {
			ink = h3(n, ln, seed + 3.0) < 0.21 ? 0.0 : sign_at(id, q, g0, g1);
			mean = 0.26;
		}
	} else if (kind == 1 && hers) {
		float a = 2.0 + floor(h3(ln, 1.0, seed) * 2.99);          // the name, and the house
		float b = a + 1.0 + 1.0 + floor(h3(ln, 2.0, seed) * 1.99);
		if (n < a || (n > a && n < b)) {
			ink = sign_at(id, q, g0, g1);
			mean = 0.28;
		} else if (n >= many - 3.0 && n < many) {
			float day = ln >= last - fresh ? 233.0 + floor((ln - last + fresh) * 4.0) : 1.0 + floor(h3(ln, 9.0, seed) * 363.0);
			float pw = n == many - 3.0 ? 100.0 : (n == many - 2.0 ? 10.0 : 1.0);
			ink = digit_at(int(mod(floor(day / pw), 10.0)), q, g0, g1);
			mean = 0.24;
		}
	} else if (kind == 2 && in_it) {
		if (ln < 2.0) {                                          // the heading, twice the size, in the middle
			float big = high * 1.9;
			float m = 3.0 + floor(h3(1.0, 1.0, pid) * 2.99);
			float x2 = x - (w - m * big * 1.12) * 0.5;
			float n2 = floor(x2 / (big * 1.12));
			if (n2 >= 0.0 && n2 < m) {
				set = sign_at(int(h3(n2, 77.0, pid) * 63.99), vec2((x2 / (big * 1.12) - n2) * 1.12, y / big), gx / big, gy / big);
				mean = 0.3;
			}
		} else if (ln < lines - 3.0) {
			float ask = 2.0 + floor(h3(ln, 3.0, pid) * 1.99);       // the question: the same on every sheet of the kind
			if (n < ask) {
				set = sign_at(int(h3(n, ln, pid) * 63.99), q - off + vec2(0.0, 0.0), g0, g1);
				mean = 0.25;
			} else if (n >= 5.0 && n < 5.0 + floor(h3(ln, 4.0, seed) * (many - 5.0)) && h3(ln, 8.0, seed) < written) {
				ink = h3(n, ln, seed + 3.0) < 0.15 ? 0.0 : sign_at(id, q, g0, g1);
				mean = 0.26;
			}
		} else {                                                 // the seal it was let in under
			float big = high * 2.7;
			vec2 s = vec2(x - w + big * 1.15, y - (lines - 3.0) * pitch - 0.002);
			float r = length(s - big * 0.5) / (big * 0.5);
			seal = max(sign_at(16, (s / big - 0.5) * 1.45 + 0.5, gx / big * 1.45, gy / big * 1.45), smoothstep(0.86, 0.90, r) * (1.0 - smoothstep(0.98, 1.02, r)));
		}
	}
	float near = clamp(high / a_px / 3.0 - 0.15, 0.0, 1.0);      // (a sign three pixels high is a sign; one pixel high it is a grey)
	ink = mix(mean * (set > 0.0 ? 0.0 : 0.7), ink, near);
	// ruled: by hand on a sheet that is, under the answers on a form
	float d = abs(y - (ln + 0.95) * pitch);
	float line = in_it ? clamp((0.00028 + 0.5 * a_px - d) / a_px, 0.0, 1.0) * min(1.0, 0.00056 / a_px) : 0.0;
	line *= kind == 2 ? (ln >= 2.0 && ln < lines - 3.0 && n >= 5.0 ? 0.7 : 0.0) : ruled;
	vec2 on = p + vec2(h3(seed, 1.0, 1.0), h3(seed, 2.0, 1.0)) * tile;
	vec3 sheet = texture(alb, on / tile).rgb * tint;
	bool new_ = kind != 1 || ln >= last - fresh;
	vec3 c = mix(sheet, new_ ? vec3(0.010, 0.010, 0.012) : vec3(0.075, 0.052, 0.034), clamp(ink, 0.0, 1.0) * (new_ ? 0.92 : 0.78));
	c = mix(c, vec3(0.016), clamp(set, 0.0, 1.0) * 0.85);
	c = mix(c, vec3(0.055, 0.045, 0.035), line * 0.7);
	c = mix(c, vec3(0.016, 0.115, 0.066), clamp(seal, 0.0, 1.0) * 0.85);
	ALBEDO = c;
	ROUGHNESS = 0.86;
	SPECULAR = spec;
}
