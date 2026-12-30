shader_type spatial;
render_mode cull_back;
// A SHEET WRITTEN ON BY A SCRIBE OF THE HOUSE (2026-12-28). The words are the Song's own, in Xanadui (tools/make_fine.py sg_lines): thirty-two long lines of them, every
// word beginning on one of 128 marks; `words` knows for each mark where its word begins and where it ends. So a line may begin with any word and leaves off behind one,
// and no two sheets in the house say the same. Xanadui has no signs for numbers: what is counted is set in dots, three rows of them.
//   kind 0  a hand: line under line, a short last line to a paragraph, now and then a first word in red
//   kind 1  a book of names: who, and of which house, and behind them a count in dots; the newest darker; then lines ruled and left
//   kind 2  a form: a heading, questions in print, answers by hand on a rule, the wheel at the foot
// On a panel (sn_kit.gd `panel`): UV 0..1 over the sheet and a whole number to tell one from the next. On a bent leaf (`metres`): UV in metres.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D lines_ : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D words : filter_nearest, repeat_disable;
uniform int kind = 0;
uniform bool metres = false;
uniform vec2 size = vec2(0.21, 0.296);
uniform vec4 edge = vec4(0.020, 0.024, 0.015, 0.022);      // the margins: left, head, right, foot
uniform float pitch = 0.0112;                              // from line to line
uniform float high = 0.0076;                               // a letter
uniform float written = 1.0;                               // how much of the sheet is
uniform float fresh = 0.0;                                 // so many lines, the last, are new
uniform float ruled = 0.0;
uniform vec3 tint = vec3(0.86, 0.80, 0.65);
uniform vec3 rubric = vec3(0.30, 0.030, 0.022);
uniform float tile = 0.9;
uniform float spec = 0.18;
uniform float rough = 0.86;
uniform float ink_k = 1.0;                                 // how much of it is left (cd_temple_works.gd: a block that has printed for twelve years)
uniform float alike = 0.0;                                 // not 0: every sheet has the same text, printed as they are from one block
varying flat float who;

float h3(float a, float b, float c) {
	uvec3 q = uvec3(ivec3(int(a), int(b), int(c))) * uvec3(1597334673u, 3812015801u, 2798796415u);
	uint n = (q.x ^ q.y ^ q.z) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	return float(n) / 4294967295.0;
}

// a stretch of writing: x, y in metres from where it begins (its line's upper edge), `room` metres long at the most, letters `big` high; s tells one from another. x: the ink, y: 1 in its first word
vec2 writes(float x, float y, float room, float big, float s, float ln, vec2 gx, vec2 gy) {
	float r = big * 1.95;                                 // (a line of the sheet: with what stands over the letters and hangs under them)
	float v = (y + r * 0.03) / r;
	if (x < 0.0 || x > room || v < 0.0 || v > 1.0) {
		return vec2(0.0);
	}
	int row = int(h3(ln, 41.0, s) * 31.99);
	int c0 = int(h3(ln, 43.0, s) * 127.99);
	c0 = int(texelFetch(words, ivec2(c0, row), 0).r * 255.0 + 0.5);
	float m = r * 0.5;                                    // from mark to mark
	float q = float(c0) + x / m;
	int c = int(floor(q)) % 128;
	float end = texelFetch(words, ivec2(c, row), 0).g * 255.0 + 1.0;
	float mine = floor(q) + end - float(c);
	if ((mine - float(c0)) * m - m * 0.45 > room) {       // (a word that finds no room is left for the next line)
		return vec2(0.0);
	}
	float first = texelFetch(words, ivec2(c0, row), 0).g * 255.0 + 1.0 - float(c0);
	vec2 k = vec2(1.0 / (m * 128.0), 1.0 / (r * 32.0));
	return vec2(textureGrad(lines_, vec2(q / 128.0, (float(row) + v) / 32.0), gx * k, gy * k).r, q - float(c0) < first ? 1.0 : 0.0);
}

// a count: hundreds, tens, ones, each a square of three by three dots, filled as far as it goes
float dots(float x, float y, float n, float big, float px) {
	float g = big * 1.28;
	float j = floor(x / g);
	if (j < 0.0 || j > 2.0 || y < 0.0 || y > big) {
		return 0.0;
	}
	float d = mod(floor(n / (j < 0.5 ? 100.0 : (j < 1.5 ? 10.0 : 1.0))), 10.0);
	vec2 p = vec2(x - j * g, y) / (big / 3.0);
	vec2 i = floor(p);
	if (i.x > 2.0 || i.y > 2.0 || (2.0 - i.y) * 3.0 + i.x >= d) {
		return 0.0;
	}
	float r = length(p - i - 0.5) * big / 3.0;
	return clamp((big * 0.115 - r) / px + 0.5, 0.0, 1.0);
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
	float a_px = max(max(length(vec2(gx.x, gy.x)), length(vec2(gx.y, gy.y))), 1e-6);      // metres to a pixel, the longer way
	float seed = alike > 0.0 ? alike : pid * 7.0 + who;
	float w = size.x - edge.x - edge.z;
	float x = p.x - edge.x;
	float y = p.y - edge.y;
	float ln = floor(y / pitch);
	float lines = floor((size.y - edge.y - edge.w) / pitch);
	float last = floor(lines * written + 0.5);
	bool in_it = x > 0.0 && x < w && ln >= 0.0 && ln < lines;
	float ink = 0.0;                                       // by hand
	float set = 0.0;                                       // in print
	float seal = 0.0;
	float red = 0.0;
	float mean = 0.0;                                      // what it comes to from too far to read
	float top = y - ln * pitch;
	bool hers = in_it && ln < last;
	if (kind == 0 && hers) {
		float room = w * (h3(ln, 5.0, seed) < 0.16 || ln == last - 1.0 ? mix(0.25, 0.8, h3(ln, 6.0, seed)) : 1.0);
		vec2 t = writes(x, top, room, high, seed, ln, gx, gy);
		ink = t.x;
		red = t.y * step(h3(ln, 7.0, seed), 0.13);
		mean = x < room ? 0.24 : 0.0;
	} else if (kind == 1 && hers) {
		float room = w * mix(0.46, 0.66, h3(ln, 1.0, seed));
		float by = high * 1.28 * 3.0;
		vec2 t = writes(x, top, room, high, seed, ln, gx, gy);
		ink = t.x;
		red = t.y * step(h3(ln, 7.0, seed), 0.09);
		mean = x < room ? 0.22 : 0.0;
		if (x > w - by) {
			float n = ln >= last - fresh ? 233.0 + floor((ln - last + fresh) * 4.0) : 1.0 + floor(h3(ln, 9.0, seed) * 363.0);
			ink = dots(x - w + by, top - (pitch - high) * 0.45, n, high, a_px);
			mean = 0.14;
		}
	} else if (kind == 2 && in_it) {
		if (ln < 2.0) {                                          // the heading, twice the size, in the middle
			float big = high * 1.75;
			float room = w * 0.62;
			set = writes(x - (w - room) * 0.5, y + big * 0.12, room, big, pid + 11.0, 0.0, gx, gy).x;
			mean = 0.2;
		} else if (ln < lines - 3.0) {
			float ask = w * 0.30;                                  // the question: the same on every sheet of the kind
			if (x < ask) {
				set = writes(x, top, ask, high * 0.92, pid + 23.0, ln, gx, gy).x;
				mean = 0.22;
			} else if (x > w * 0.36 && h3(ln, 8.0, seed) < written) {
				ink = writes(x - w * 0.36, top, w * 0.62 * mix(0.35, 1.0, h3(ln, 4.0, seed)), high, seed, ln, gx, gy).x;
				mean = 0.2;
			}
		} else {                                                 // the seal it was let in under: the wheel, in red
			float big = high * 2.7;
			vec2 s = vec2(x - w + big * 0.65, y - (lines - 3.0) * pitch - big * 0.52);
			float r = length(s) / (big * 0.5);
			float an = atan(s.y, s.x);
			float spoke = abs(fract(an / 6.28318 * 8.0 + 0.5) - 0.5) * 6.28318 / 8.0 * r;
			float soft = a_px / (big * 0.5) + 0.012;
			seal = max(smoothstep(0.88 - soft, 0.88 + soft, r) * (1.0 - smoothstep(1.0 - soft, 1.0 + soft, r)), smoothstep(0.62 - soft, 0.62 + soft, r) * (1.0 - smoothstep(0.70 - soft, 0.70 + soft, r)));
			seal = max(seal, (1.0 - smoothstep(0.045, 0.045 + soft, spoke)) * step(r, 0.66) * step(0.16, r));
			seal = max(seal, 1.0 - smoothstep(0.16, 0.16 + soft, r));
			seal *= 0.72 + 0.28 * h3(floor(p.x * 2600.0), floor(p.y * 2600.0), seed);
		}
	}
	float near = clamp(high / a_px / 3.0 - 0.15, 0.0, 1.0);      // (a letter three pixels high is a letter; one pixel high it is a grey)
	ink = mix(mean * (set > 0.0 ? 0.0 : 0.7), ink, near);
	red *= near;
	// ruled: by hand on a sheet that is, under the answers on a form
	float d = abs(y - (ln + 0.95) * pitch);
	float line = in_it ? clamp((0.00028 + 0.5 * a_px - d) / a_px, 0.0, 1.0) * min(1.0, 0.00056 / a_px) : 0.0;
	line *= kind == 2 ? (ln >= 2.0 && ln < lines - 3.0 && x > w * 0.36 ? 0.7 : 0.0) : ruled;
	vec2 on = p + vec2(h3(seed, 1.0, 1.0), h3(seed, 2.0, 1.0)) * tile;
	vec3 sheet = texture(alb, on / tile).rgb * tint;
	bool new_ = kind != 1 || ln >= last - fresh;
	ink = clamp(ink * mix(1.55, 1.12, clamp(high / a_px / 14.0, 0.0, 1.0)), 0.0, 1.0) * ink_k;      // (a broad pen: from a step away the strokes are thinner than a point of the picture)
	vec3 c = mix(sheet, mix(new_ ? vec3(0.012, 0.010, 0.010) : vec3(0.046, 0.029, 0.018), rubric, red), ink * (new_ ? 0.94 : 0.88));
	c = mix(c, vec3(0.016), clamp(set, 0.0, 1.0) * 0.85);
	c = mix(c, vec3(0.055, 0.045, 0.035), line * 0.7);
	c = mix(c, rubric, clamp(seal, 0.0, 1.0) * 0.85);
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = spec;
}
