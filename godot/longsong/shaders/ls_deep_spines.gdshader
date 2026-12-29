shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT STANDS ON THE SHELVES OF THE ORDER'S OWN (ls_z_deep.gd), one kind to a century. The boards are real, the books behind their edges are this. UV in metres: along the shelf, and
// down from the head of the case; a shelf is `cell` high. Drawn by coverage: nothing crawls at thirty metres.
// kind 0  the sixth hundred: the backs were painted when they stood in their places, so that whoever takes one out can be seen to have done it. `pic` over `size` metres; two of
//         them (`one`, `two`: which shelf, which book) have changed places
// kind 1  the fourth: they stand with their backs to the wall and their edges out, as they did when each hung on a chain
// kind 2  the seventh: calf, in sets, gilt, and nobody has ever opened volume nine
// kind 3  the eighth: grey linen, all of one breadth, a number in brass; of a hundred places ninety-seven are taken
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform int kind = 0;
uniform float cell = 0.36;
uniform float room = 0.325;                 // clear height over the board
uniform vec2 size = vec2(8.4, 2.8);
uniform vec2 one = vec2(4.0, 61.0);
uniform vec2 two = vec2(5.0, 118.0);
uniform float full = 1e6;                   // kind 3: how many there are, counted from the head of the case, `per` to a shelf
uniform float per = 25.0;
varying flat float seed;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float bar(float x, float h, float w) { return (clamp(x + w * 0.5, -h, h) - clamp(x - w * 0.5, -h, h)) / w; }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void vertex() { seed = floor(fract(MODEL_MATRIX[3].x * 0.131 + MODEL_MATRIX[3].z * 0.173 + MODEL_MATRIX[0].x * 0.71) * 97.0); }

float cut(float i, float row, float pitch, float play) { return (i + (h1(vec2(i, row + 3.0) + seed) - 0.5) * play) * pitch; }

void fragment() {
	vec2 m = UV;
	float row = floor(m.y / cell);
	float y = (row + 1.0) * cell - m.y;                             // over the board
	vec2 w = max(vec2(fwidth(m.x), fwidth(m.y)), vec2(2e-4));
	float px = max(w.x, w.y);
	float near = 1.0 - smoothstep(0.004, 0.018, px);
	float pitch = kind == 0 ? 0.052 : (kind == 1 ? 0.074 : (kind == 2 ? 0.047 : 0.0608));
	float play = kind == 0 ? 0.62 : (kind == 1 ? 0.55 : (kind == 2 ? 0.10 : 0.0));
	float i = floor(m.x / pitch);
	if (m.x < cut(i, row, pitch, play)) { i -= 1.0; } else if (m.x >= cut(i + 1.0, row, pitch, play)) { i += 1.0; }
	float x0 = cut(i, row, pitch, play);
	float x1 = cut(i + 1.0, row, pitch, play);
	float hw = (x1 - x0) * 0.5 - 0.0012;
	float x = m.x - (x0 + x1) * 0.5;
	vec2 id = vec2(i, row) + seed * vec2(3.0, 7.0);
	float g = h1(id);
	float tall = room * (kind == 0 ? 0.90 + 0.09 * g : (kind == 1 ? 0.70 + 0.28 * g : (kind == 2 ? 0.80 + 0.12 * h1(vec2(floor(i / 9.0), row)) : 0.86)));
	float there = 1.0;
	vec3 col = vec3(0.2);
	float rough = 0.72;
	float metal = 0.0;
	float bulge = 0.75;
	if (kind == 0) {
		vec2 at = m;
		vec2 me = vec2(row, i);
		if (me == one) { at += vec2(cut(two.y, two.x, pitch, play) - x0, (two.x - one.x) * cell); }
		else if (me == two) { at += vec2(cut(one.y, one.x, pitch, play) - x0, (one.x - two.x) * cell); }
		vec2 uv = at / size;
		col = textureGrad(pic, uv, dFdx(m) / size, dFdy(m) / size).rgb;
		float l = dot(col, vec3(0.3, 0.55, 0.15));
		col = mix(vec3(l), col, 0.86) * (0.72 + 0.50 * h1(id + 2.0));             // each has faded by itself
		float rub = smoothstep(0.45, 0.9, vn(vec2(x * 60.0, y * 14.0) + id * 3.0)) * smoothstep(hw * 0.4, hw, abs(x));
		col = mix(col, vec3(0.30, 0.21, 0.13), 0.55 * rub);
		float b = bar(y - 0.030, 0.0022, w.y) + bar(y - tall + 0.026, 0.0022, w.y);
		col = mix(col, vec3(0.50, 0.33, 0.10), clamp(b, 0.0, 1.0) * 0.75);
	} else if (kind == 1) {
		col = mix(vec3(0.52, 0.43, 0.29), vec3(0.34, 0.25, 0.16), g);
		float pages = sin(x * 2600.0 + 9.0 * vn(vec2(y * 9.0, i)));
		col *= 1.0 - 0.10 * pages * (1.0 - smoothstep(0.0006, 0.002, px));
		col *= 0.80 + 0.30 * vn(vec2(x * 40.0, y * 7.0) + id);
		float boards = 1.0 - bar(x, hw - 0.0060, w.x);
		vec3 wood = mix(vec3(0.105, 0.060, 0.034), vec3(0.060, 0.034, 0.024), h1(id + 6.0));
		col = mix(col, wood, boards);
		float clasp = (bar(y - tall * 0.27, 0.0070, w.y) + bar(y - tall * 0.74, 0.0070, w.y)) * step(0.25, h1(id + 4.0));
		col = mix(col, vec3(0.46, 0.32, 0.13), clamp(clasp, 0.0, 1.0));
		metal = clamp(clasp, 0.0, 1.0) * 0.8;
		// what it is, written down the edge in ink, by whoever got tired of guessing
		float gl = floor(y / 0.0125);
		float ink = bar(x, 0.0052 * (0.4 + 0.6 * h1(vec2(gl, i))), w.x) * bar(mod(y, 0.0125) - 0.006, 0.0022, w.y) * step(tall * 0.34, y) * step(y, tall * 0.67) * step(0.3, h1(id + 8.0));
		col = mix(col, vec3(0.050, 0.032, 0.026), ink * 0.75 * (1.0 - smoothstep(0.002, 0.005, px)));
		bulge = 0.10;
	} else if (kind == 2) {
		float set = floor(i / 9.0);
		float s = h1(vec2(set, row) + seed + 1.0);
		vec3 calf = s < 0.40 ? vec3(0.165, 0.066, 0.030) : (s < 0.66 ? vec3(0.200, 0.110, 0.046) : (s < 0.86 ? vec3(0.112, 0.032, 0.026) : vec3(0.070, 0.050, 0.038)));
		col = calf * (0.80 + 0.35 * g) * (0.86 + 0.24 * vn(vec2(x * 70.0, y * 20.0) + id));
		float b = 0.0;
		for (float j = 0.0; j < 6.0; j++) { b += bar(y - tall * (0.07 + 0.172 * j), 0.0014, w.y); }
		b = clamp(b, 0.0, 1.0);
		float lab = bar(x, hw * 0.86, w.x) * bar(y - tall * 0.67, 0.0170, w.y);
		col = mix(col, vec3(0.150, 0.022, 0.018), lab);
		float num = bar(abs(x) - 0.0045, 0.0009, w.x) * bar(y - tall * 0.67, 0.0085 * step(0.2, g), w.y);
		b = max(b, num * (1.0 - smoothstep(0.0015, 0.004, px)));
		col = mix(col, vec3(0.62, 0.42, 0.14), b * 0.85);
		metal = b * 0.7;
		rough = mix(0.46, 0.34, b);
		there = step(0.012, h1(id + 12.0));
	} else {
		there = step(row * per + mod(i, per) + 0.5, full) * (full > 1e5 ? step(0.10, h1(vec2(floor(i / 5.0), row) + seed)) : 1.0);
		col = vec3(0.225, 0.235, 0.235) * (0.88 + 0.20 * g);
		float weave = sin(x * 5200.0) * sin(y * 5200.0);
		col *= 1.0 + 0.08 * weave * (1.0 - smoothstep(0.0003, 0.001, px));
		float ring = 1.0 - smoothstep(0.0, max(px, 0.0012), abs(length(vec2(x, y - tall * 0.72)) - 0.0125) - 0.0012);
		float dots = 0.0;
		float num = mod(i, 8.0);
		for (float j = 0.0; j < 7.0; j++) {
			if (j < num) { float a = j / 8.0 * 6.2831853; dots = max(dots, clamp(0.5 - (length(vec2(x, y - tall * 0.72) - vec2(sin(a), cos(a)) * 0.0125) - 0.0030) / px, 0.0, 1.0)); }
		}
		float b = max(ring, dots) * (1.0 - smoothstep(0.003, 0.008, px)) + bar(y - 0.030, 0.0015, w.y);
		b = clamp(b, 0.0, 1.0);
		col = mix(col, vec3(0.58, 0.42, 0.18), b);
		metal = b * 0.8;
		rough = mix(0.80, 0.36, b);
	}
	float in_ = bar(x, hw, w.x) * bar(y - tall * 0.5, tall * 0.5, w.y) * there;
	vec3 back = vec3(0.012, 0.009, 0.007);
	float up = clamp(y / room, 0.0, 1.0);
	col *= mix(1.0, 0.66, smoothstep(0.55, 1.0, up)) * mix(0.72, 1.0, smoothstep(0.0, 0.035, y));
	col *= 1.0 - 0.35 * smoothstep(hw * 0.55, hw, abs(x));
	col = mix(back, col, in_);
	NORMAL = normalize(NORMAL + TANGENT * (x / max(hw, 1e-4)) * bulge * in_ * near + TANGENT * (texture(nrm, m * 2.4 + id * 0.31).x * 2.0 - 1.0) * 0.25 * in_ * near);
	ALBEDO = col;
	METALLIC = metal * in_;
	ROUGHNESS = mix(0.95, rough, in_);
	SPECULAR = 0.3;
	AO = mix(0.4, mix(1.0, 0.7, smoothstep(0.6, 1.0, up)), in_);
	AO_LIGHT_AFFECT = 0.3;
}
