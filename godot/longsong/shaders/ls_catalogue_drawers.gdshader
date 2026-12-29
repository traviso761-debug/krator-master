shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE FRONTS OF FORTY THOUSAND DRAWERS (ls_z_catalogue.gd). UV in metres: a drawer is `cell` wide and high, and the banks are set out in whole ones, so a drawer's own
// number is floor(UV / cell): every bank begins 35 rows farther along v than the last, so no two in the house have the same. From its number each has its shade of wood, its
// card and what is written on it. Everything is drawn by how much of a pixel it covers (a box, worked out, not sampled): at thirty metres a drawer is three pixels wide,
// and nothing may crawl.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 cell = vec2(0.15, 0.12);
uniform float tile = 1.5;
uniform float mean = 0.0325;                          // (how bright that wood is on the whole: its grain is drawn against this)
uniform vec3 dark = vec3(0.190, 0.080, 0.042);      // mahogany ...
uniform vec3 pale = vec3(0.500, 0.272, 0.130);      // ... and what they had in the years when there was none
uniform vec3 brass = vec3(0.62, 0.42, 0.18);
uniform vec3 card = vec3(0.60, 0.50, 0.355);
uniform vec3 ink = vec3(0.045, 0.028, 0.020);
uniform float age = 0.0;                              // the oldest: the wood has gone black at the edges and the cards brown
uniform vec2 shift = vec2(0.0);                       // (a drawer that opens is a thing of its own: whose front it wears)

const vec2 FRONT = vec2(0.0690, 0.0540);              // half a front
const vec2 PLATE = vec2(0.0370, 0.0170);              // the brass a card is held in
const vec2 SLIP = vec2(0.0325, 0.0128);
const vec2 UP = vec2(0.0, 0.0170);                    // where that sits
const vec2 KNOB = vec2(0.0, -0.0250);

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float bar(float x, float h, float w) { return (clamp(x + w * 0.5, -h, h) - clamp(x - w * 0.5, -h, h)) / w; }
float box(vec2 p, vec2 h, vec2 w, float far) { return mix(bar(p.x, h.x, w.x) * bar(p.y, h.y, w.y), 4.0 * h.x * h.y / (cell.x * cell.y), far); }

void fragment() {
	vec2 m = vec2(UV.x, -UV.y) + shift;
	vec2 c = m / cell;
	vec2 id = floor(c);
	vec2 p = (c - id - 0.5) * cell;
	vec2 w = max(vec2(length(vec2(dFdx(UV.x), dFdy(UV.x))), length(vec2(dFdx(UV.y), dFdy(UV.y)))), vec2(1.5e-4));
	float px = max(w.x, w.y);
	vec2 f2 = smoothstep(vec2(0.45), vec2(1.15), w / cell);
	float far = max(f2.x, f2.y);
	// whose drawer it is
	float a = h1(id + 0.5);
	float b = h1(id * 1.7 + 11.3);
	vec2 cab = floor(id / vec2(8.0, 7.0));                 // (a cabinet at a time: each by whoever was carpenter)
	float ca = h1(cab + 3.7);
	float cb = h1(cab * 1.3 + 41.0);
	float some = 1.0 - far;
	float shade = clamp(0.30 + 0.55 * (ca - 0.5) + 0.42 * (a - 0.5) * some, 0.0, 1.0);
	shade = mix(shade, 1.0, step(0.982, b) * some);        // (this one was new in somebody's lifetime)
	vec3 wood = mix(dark, pale, shade) * (0.80 + 0.40 * cb) * (1.0 + 0.34 * (b - 0.5) * some);
	vec2 g = m + vec2(a * 7.0, b * 5.0);
	vec2 gdx = dFdx(m);
	vec2 gdy = dFdy(m);
	// (the grain of a front lies level)
	vec3 t = textureGrad(alb, g.yx / tile, gdx.yx / tile, gdy.yx / tile).rgb;
	float l = dot(t, vec3(0.2126, 0.7152, 0.0722));
	wood *= mix(clamp(l / mean, 0.35, 2.4), 1.0, 0.30);
	vec3 tn = (textureGrad(nrm, g.yx / tile, gdx.yx / tile, gdy.yx / tile).xyz * 2.0 - 1.0).yxz;
	float ro = textureGrad(rgh, g.yx / tile, gdx.yx / tile, gdy.yx / tile).r;
	// what covers what
	float front = box(p, FRONT, w, far);
	float gap = box(p, FRONT + 0.0017, w, far) - front;
	float plate = box(p - UP, PLATE, w, far);
	float slip = box(p - UP, SLIP, w, far);
	float has = step(0.045, a);                            // (some have lost theirs)
	plate *= mix(has, 0.955, far);
	slip *= mix(has, 0.955, far);
	vec2 k = p - KNOB;
	float kr = 0.0088;
	float kd = length(k);
	float knob = mix(clamp((kr - kd) / max(px, 1e-4) + 0.5, 0.0, 1.0) * min(1.0, 2.0 * kr / px), 3.14159 * kr * kr / (cell.x * cell.y), far);
	float under = mix(smoothstep(kr * 2.3, kr * 0.6, length((k - vec2(0.0, -0.0052)) * vec2(1.0, 0.8))), 0.06, max(far, smoothstep(0.006, 0.03, px)));
	// the carcass between them, and the light that does not get in beside a drawer
	vec3 col = mix(wood * 0.34, wood, front);
	col *= 1.0 - 0.86 * gap;
	float low = clamp((p.y + FRONT.y) / (2.0 * FRONT.y), 0.0, 1.0);
	col *= mix(0.86, 1.04, mix(low, 0.6, far));
	// hands: round the knob the wax has gone, and the years have come
	float hand = mix(exp(-dot(k, k) / (0.020 * 0.020)), 0.09, far) * front;
	col = mix(col, col * 0.62, hand * 0.55 * (0.4 + b));
	col *= 1.0 - 0.60 * under * (1.0 - knob);
	col *= mix(1.0, 0.42 + 0.58 * front * mix(1.0, smoothstep(0.0, 0.012, FRONT.y - abs(p.y)), some), age * 0.7);
	// the card: a name, or a number, or both; and here and there the red mark of who has asked for it this year
	float cn = h1(id * 2.3 + 5.0);
	vec3 paper = card * mix(1.0, mix(0.50, 1.10, cn), some) * mix(vec3(1.0), vec3(0.62, 0.45, 0.30), clamp(age + 0.55 * step(0.90, cn) * some, 0.0, 1.0));
	vec2 s = p - UP;
	float ln = 0.0;
	float gw = 0.0041;
	for (int r = 0; r < 2; r++) {
		vec2 q = s - vec2(0.0, r == 0 ? 0.0044 : -0.0050);
		float i = floor((q.x + SLIP.x) / gw);
		float n = r == 0 ? 7.0 + floor(7.0 * h1(id + 1.7)) : 3.0 + floor(5.0 * h1(id + 7.1));
		float at = h1(vec2(i, float(r)) + id * 3.1);
		float x = q.x + SLIP.x - (i + 0.5) * gw;
		float on = step(1.0, i) * step(i, n);
		float st = max(bar(x + 0.0006, 0.00042, w.x) * bar(q.y - 0.0004 * (at - 0.5) * 6.0, 0.0024 + 0.0012 * at, w.y), bar(x, 0.0017, w.x) * bar(q.y - 0.0022 + 0.0030 * step(0.6, at), 0.00036, w.y));
		ln = max(ln, st * on);
	}
	ln = mix(ln, 0.17 * step(abs(s.x), SLIP.x * 0.8), smoothstep(0.0011, 0.0034, px));
	paper = mix(paper, ink, clamp(ln, 0.0, 1.0) * mix(0.85, 0.6, age));
	float red = step(0.965, h1(id * 0.9 + 2.0)) * clamp((0.0040 - length(s - vec2(0.0245, -0.0045))) / max(px, 1e-4) + 0.5, 0.0, 1.0);
	paper = mix(paper, vec3(0.36, 0.035, 0.02), red * 0.85 * some);
	vec3 br = brass * mix(1.0, mix(0.42, 1.10, h1(id * 4.1)), some) * mix(1.0, 0.45, age);
	col = mix(col, br * 0.85, plate);
	col = mix(col, paper, slip);
	float shin = plate * (1.0 - slip);
	col = mix(col, br, knob);
	shin = max(shin, knob);
	// where it is not flat: an edge taken off each front, a round knob, the lip of the brass
	float near = 1.0 - smoothstep(0.0012, 0.0055, px);
	vec2 e = abs(p) - (FRONT - 0.0034);
	vec2 tilt = sign(p) * smoothstep(vec2(0.0), vec2(0.0030), e) * vec2(step(e.y, e.x), step(e.x, e.y)) * front * 0.62;
	vec2 pe = abs(p - UP) - (PLATE - 0.0020);
	tilt += sign(p - UP) * step(vec2(0.0), pe) * plate * (1.0 - slip) * 0.7;
	tilt *= 1.0 - knob;
	tilt += knob * k / kr * 1.05;
	tilt = mix(vec2(0.0), tilt, near) + tn.xy * 0.18 * front * (1.0 - plate) * (1.0 - knob);
	// (one drawer never quite goes in like the next)
	tilt += (vec2(h1(id + 21.0), h1(id + 33.0)) - 0.5) * 0.045 * some * front;
	NORMAL = normalize(NORMAL + TANGENT * tilt.x + BINORMAL * tilt.y);
	ALBEDO = col;
	METALLIC = 0.72 * shin;
	ROUGHNESS = mix(mix(clamp(ro * 0.7 + 0.18, 0.34, 0.8), 0.92, slip), 0.36, shin);
	SPECULAR = mix(0.42, 0.2, slip);
	AO = mix(1.0, 0.55, gap);
	AO_LIGHT_AFFECT = 0.3;
}
