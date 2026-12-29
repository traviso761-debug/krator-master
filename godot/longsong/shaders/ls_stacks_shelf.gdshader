shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT STANDS ON THE SHELVES OF THE STACKS (ls_z_stacks.gd). The boards and uprights are real, the books behind their edges are this: UV in metres, a shelf is `cell` high.
// kind 0: the Peoples'. Loose leaves between boards, wrapped in cloth and tied, laid flat with their ends to the reader: every end has its flap, and on that its title.
// kind 1: the Ancients'. Boxes of grey card, plates stood on edge, canisters, and a few honest books about them. A case takes its seed from where it stands, so one part
// can be all sixteen. Drawn by coverage, as the drawers of the Catalogue are: nothing crawls at thirty metres.
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform int kind = 0;
uniform vec2 cell = vec2(0.50, 0.34);
uniform float board = 0.030;                     // of a cell's height, what the shelf takes
uniform float own = 0.0;
varying flat float seed;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float bar(float x, float h, float w) { return (clamp(x + w * 0.5, -h, h) - clamp(x - w * 0.5, -h, h)) / w; }
float box(vec2 p, vec2 h, vec2 w) { return bar(p.x, h.x, w.x) * bar(p.y, h.y, w.y); }

vec3 wrap(float a) {
	if (a < 0.24) return vec3(0.300, 0.034, 0.026);      // maroon, mostly
	if (a < 0.40) return vec3(0.560, 0.245, 0.030);      // saffron
	if (a < 0.55) return vec3(0.420, 0.330, 0.215);      // undyed
	if (a < 0.67) return vec3(0.125, 0.090, 0.072);      // black, once
	if (a < 0.78) return vec3(0.215, 0.225, 0.150);      // moss
	if (a < 0.88) return vec3(0.260, 0.200, 0.185);
	return vec3(0.540, 0.470, 0.360);
}

void vertex() {
	vec2 a = MODEL_MATRIX[0].xz;
	seed = floor(fract(own + a.x * 3.137 + a.y * 7.713 + MODEL_MATRIX[3].x * 0.131 + MODEL_MATRIX[3].z * 0.173) * 97.0);
}

void fragment() {
	vec2 m = vec2(UV.x, -UV.y);
	vec2 c = m / cell;
	vec2 id = floor(c) + vec2(seed * 7.0, seed * 3.0);
	vec2 q = (c - floor(c)) * cell;                        // from the shelf's foot at the left
	vec2 w = max(vec2(length(vec2(dFdx(UV.x), dFdy(UV.x))), length(vec2(dFdx(UV.y), dFdy(UV.y)))), vec2(2e-4));
	float px = max(w.x, w.y);
	float near = 1.0 - smoothstep(0.004, 0.020, px);
	float room = cell.y - board;                            // clear height
	q.y -= board;
	float a = h1(id + 0.7);
	float b = h1(id * 1.9 + 9.1);
	vec3 col = vec3(0.010, 0.007, 0.005);                 // the back of the shelf
	float rough = 0.92;
	float metal = 0.0;
	float spec = 0.25;
	vec2 tilt = vec2(0.0);
	float open = 1.0;
	if (kind == 0) {
		float cols = b < 0.12 ? 1.0 : 2.0;
		float bw = (cell.x - 0.030) / cols;
		float lay = b < 0.12 ? 0.140 : 0.096;
		float n = b < 0.12 ? 2.0 : 3.0;
		n -= step(0.80, a) + step(0.95, a);
		vec2 i = vec2(clamp(floor((q.x - 0.015) / bw), 0.0, cols - 1.0), clamp(floor(q.y / lay), 0.0, 2.0));
		vec2 k = id * 13.7 + i * vec2(3.1, 7.7);
		float g = h1(k);
		float there = step(i.y + 0.5, n - step(0.72, h1(id + i.x * 5.0 + 3.3)));
		vec2 hs = vec2(bw * 0.5 - 0.007 - 0.030 * h1(k + 1.1), lay * 0.5 - 0.0035 - 0.012 * h1(k + 2.2));
		vec2 at = vec2(0.015 + (i.x + 0.5) * bw + (h1(k + 4.0) - 0.5) * 0.018, i.y * lay + hs.y + 0.001);
		vec2 p = q - at;
		vec2 e = abs(p) - hs;
		float round_ = length(max(e + 0.022, 0.0)) - 0.022;
		float in_ = clamp(-round_ / max(px, 1e-4) + 0.5, 0.0, 1.0) * there;
		vec3 cl = wrap(g) * (0.75 + 0.5 * h1(k + 6.0));
		float age = h1(k + 8.0);
		cl = mix(cl, vec3(dot(cl, vec3(0.3, 0.5, 0.2))) * vec3(1.05, 0.95, 0.80), 0.25 + 0.35 * age);
		cl *= 0.80 + 0.20 * smoothstep(-hs.y, hs.y, p.y);
		// the flap, with what it is; the cord, twice round
		vec2 fp = p - vec2((h1(k + 5.0) - 0.5) * 0.03, -0.004);
		vec2 fh = vec2(0.034, hs.y * 0.62);
		float flap = box(fp, fh, w) * step(0.10, age);
		float edge = flap - box(fp, fh - 0.004, w) * step(0.10, age);
		vec3 fc = mix(vec3(0.60, 0.52, 0.38), vec3(0.62, 0.36, 0.07), step(0.62, h1(k + 9.0))) * (0.7 + 0.4 * age);
		float gw = 0.0062;
		float gi = floor((fp.y + fh.y) / gw);
		float ln = bar(fp.x, 0.018 * (0.5 + 0.5 * h1(vec2(gi, g * 90.0))), w.x) * bar(fract((fp.y + fh.y) / gw) * gw - gw * 0.5, 0.0013, w.y);
		fc = mix(fc, vec3(0.050, 0.030, 0.022), mix(ln, 0.22, smoothstep(0.001, 0.0035, px)) * 0.8);
		cl = mix(cl, fc, flap);
		cl = mix(cl, vec3(0.32, 0.030, 0.022), edge);
		float cord = (bar(p.x - hs.x * 0.62, 0.0022, w.x) + bar(p.x + hs.x * 0.62, 0.0022, w.x)) * (1.0 - flap);
		cl = mix(cl, vec3(0.42, 0.33, 0.20), clamp(cord, 0.0, 1.0) * 0.8);
		col = mix(col, cl, in_);
		open = 1.0 - in_;
		vec2 r = smoothstep(vec2(0.022), vec2(0.0), hs - abs(p)) * sign(p);
		tilt = r * 0.75 * in_ * near;
		tilt += (texture(nrm, m * 2.4 + g * 7.0).xy * 2.0 - 1.0) * 0.35 * in_ * near;
	} else {
		float t = a;
		if (t < 0.30) {                       // boxes, all of one size: somebody had them made
			float lay = 0.098;
			vec2 i = vec2(0.0, clamp(floor(q.y / lay), 0.0, 2.0));
			vec2 k = id * 5.3 + i;
			float there = step(i.y, 2.0 - step(0.8, b) - step(0.93, b));
			vec2 hs = vec2(cell.x * 0.5 - 0.018, 0.046);
			vec2 p = q - vec2(cell.x * 0.5 + (h1(k) - 0.5) * 0.012, i.y * lay + 0.047);
			float in_ = box(p, hs, w) * there;
			vec3 cl = vec3(0.185, 0.190, 0.185) * (0.75 + 0.45 * h1(k + 3.0));
			float lid = bar(p.y - 0.022, 0.0014, w.y);
			cl *= 1.0 - 0.6 * lid;
			vec2 lp = p - vec2(-hs.x * 0.45, -0.012);
			float lab = box(lp, vec2(0.052, 0.022), w);
			float gi = floor((lp.x + 0.052) / 0.0052);
			float ln = bar(fract((lp.x + 0.052) / 0.0052) * 0.0052 - 0.0026, 0.0009, w.x) * bar(lp.y - 0.004 * (h1(vec2(gi, 3.0) + k) - 0.5), 0.004 + 0.006 * h1(vec2(gi, 1.0) + k), w.y) * step(0.25, h1(vec2(gi, 7.0) + k));
			cl = mix(cl, mix(vec3(0.56, 0.50, 0.38), vec3(0.04, 0.03, 0.03), mix(ln, 0.2, smoothstep(0.001, 0.003, px))), lab);
			float knob = clamp((0.010 - length(p - vec2(hs.x * 0.55, -0.010))) / px + 0.5, 0.0, 1.0);
			cl = mix(cl, vec3(0.40, 0.30, 0.16), knob);
			metal = knob * 0.8 * in_;
			rough = mix(0.92, 0.80, in_);
			col = mix(col, cl, in_);
			open = 1.0 - in_;
			tilt = sign(p) * smoothstep(vec2(0.005), vec2(0.0), hs - abs(p)) * 0.5 * in_ * near;
		} else if (t < 0.62) {                // plates, on edge
			float pw = 0.0135;
			float i = floor(q.x / pw);
			vec2 k = id * 3.1 + i;
			float g = h1(floor(k / 6.0) + 0.5);
			float hh = min(room - 0.012, 0.145 + 0.150 * g + 0.012 * h1(k));
			float there = step(0.10, h1(k + 2.0)) * step(q.x, cell.x * (0.55 + 0.6 * b));
			float x = q.x - (i + 0.5) * pw;
			float in_ = bar(x, 0.0046, w.x) * bar(q.y - hh * 0.5, hh * 0.5, w.y) * there;
			float dull = h1(k + 5.0);
			vec3 cl = mix(vec3(0.20, 0.215, 0.225), vec3(0.42, 0.44, 0.45), dull * dull);
			cl = mix(cl, vec3(0.30, 0.16, 0.08), step(0.90, dull));
			col = mix(col, cl, in_);
			metal = 0.85 * in_;
			rough = mix(0.9, 0.30 + 0.3 * dull, in_);
			open = 1.0 - in_;
			tilt.x = x / 0.0046 * 0.6 * in_ * near;
		} else if (t < 0.80) {                // canisters: whatever is in them has not been asked
			float d = 0.128;
			vec2 i = floor(q / d);
			vec2 k = id * 2.3 + i;
			vec2 p = q - (i + 0.5) * d;
			float l = length(p);
			float there = step(i.y, 1.0) * step(i.x, 2.0 + step(0.5, b)) * step(0.14, h1(k));
			float in_ = clamp((0.061 - l) / px + 0.5, 0.0, 1.0) * there;
			vec3 cl = mix(vec3(0.235, 0.250, 0.250), vec3(0.165, 0.190, 0.165), h1(k + 1.0)) * (0.8 + 0.3 * h1(k + 2.0));
			float ring = smoothstep(0.004, 0.0, abs(l - 0.044)) + smoothstep(0.003, 0.0, abs(l - 0.018));
			cl *= 1.0 - 0.55 * ring * near;
			col = mix(col, cl, in_);
			metal = 0.65 * in_;
			rough = mix(0.9, 0.42, in_);
			open = 1.0 - in_;
			tilt = p / max(l, 1e-4) * (smoothstep(0.050, 0.061, l) * 0.9 - smoothstep(0.006, 0.0, abs(l - 0.040)) * 0.5) * in_ * near;
		} else {                                 // and books: what has been thought about all that
			float bw = 0.034;
			float i = floor(q.x / bw);
			vec2 k = id * 4.7 + i;
			float hh = min(room - 0.02, 0.20 + 0.085 * h1(k));
			float hw = 0.0100 + 0.0062 * h1(k + 3.0);
			float x = q.x - (i + 0.5) * bw;
			float in_ = bar(x, hw, w.x) * bar(q.y - hh * 0.5, hh * 0.5, w.y) * step(0.06, h1(k + 1.0));
			vec3 cl = wrap(h1(k + 2.0)) * 0.62;
			float band = bar(q.y - hh * 0.80, 0.004, w.y) + bar(q.y - hh * 0.22, 0.003, w.y);
			cl = mix(cl, vec3(0.44, 0.30, 0.10), clamp(band, 0.0, 1.0) * 0.7);
			col = mix(col, cl, in_);
			rough = mix(0.9, 0.62, in_);
			open = 1.0 - in_;
			tilt.x = x / hw * 0.7 * in_ * near;
		}
	}
	// how far the lamplight gets in: least right under the next shelf, and beside what stands out
	float up = clamp(q.y / room, 0.0, 1.0);
	float shade = mix(1.0, 0.42, smoothstep(0.45, 1.0, up)) * mix(0.75, 1.0, smoothstep(0.0, 0.05, q.y));
	col *= shade;
	col *= step(0.0, q.y) + 0.2 * step(q.y, 0.0);
	NORMAL = normalize(NORMAL + TANGENT * tilt.x + BINORMAL * tilt.y);
	ALBEDO = col;
	METALLIC = metal;
	ROUGHNESS = rough;
	SPECULAR = spec;
	AO = mix(1.0, 0.45, open) * mix(1.0, 0.6, smoothstep(0.5, 1.0, up));
	AO_LIGHT_AFFECT = 0.35;
}
