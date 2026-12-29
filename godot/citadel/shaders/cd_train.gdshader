shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE HOLLOW BEHIND THE THRONE in the Hall of the Decree: a peacock's train on blue-black lacquer, spread from behind whoever sits there. Shafts and barbs are gold leaf over gesso, every
// barb round, so that it catches a lamp from its own side; the eyes are laid in sea shell, cut in slivers, each sliver at its own angle: their colour belongs to where one stands.
// `around` feathers to the round, each ring half a feather on from the last and grown as the rings grow, so that the sight runs along them outward both ways at once. Close behind the
// throne the lacquer is nearly bare: there rods of gold stand before it.
// UV: 0..1 over the whole hollow wall, laid flat; all lengths are worked out in metres from `size`.
uniform vec2 size = vec2(12.66, 7.5);
uniform vec2 centre = vec2(0.0, 1.55);
uniform float around = 36.0;
uniform float inner = 0.42;
uniform vec3 deep = vec3(0.0016, 0.0040, 0.0062);
uniform vec3 green = vec3(0.0060, 0.0880, 0.0640);
uniform vec3 gold = vec3(0.78, 0.50, 0.19);
uniform float barbs = 15.0;
const float TURN = 6.2831853;

float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) { vec2 i = floor(p); vec2 f = p - i; f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }

void fragment() {
	vec2 p = vec2((UV.x - 0.5) * size.x, (1.0 - UV.y) * size.y) - centre;
	float px = max(length(dFdx(p)), length(dFdy(p))) * 0.8 + 1e-5;
	float r = max(length(p), 1e-3);
	float q = TURN / around * 0.86;            // (a ring is nearly as deep as its feathers are wide)
	float u = log(r / inner) / q;
	float v = atan(p.y, p.x) / TURN * around;
	float i = ceil(u - 0.55);                  // the uppermost feather that can lie here: the inner ones lie on the outer
	float b = u - i;
	float off = 0.5 * mod(i, 2.0);
	float j = floor(v - off + 0.5);
	float a = v - off - j;
	float hw = 0.60 * sqrt(max(0.0, 1.0 - pow(max(b, 0.0) / 0.55, 2.0)));
	float cell = TURN * r / around;            // a feather's width, metres
	float shade = 1.0;
	if (abs(a) > hw) {
		shade = 0.30 + 0.70 * smoothstep(0.0, 0.20, abs(a) - hw);
		i += 1.0;
		b -= 1.0;
		off = 0.5 * mod(i, 2.0);
		j = floor(v - off + 0.5);
		a = v - off - j;
	}
	vec2 id = vec2(i, mod(j, around));
	float one = h2(id + 7.0);
	float out_ = smoothstep(1.7, 3.3, r);      // (nothing much where the rods stand before it, all of it where those end)
	// the barbs: from the shaft outward and up
	float aa = abs(a);
	float w = (b - 0.95 * pow(aa + 0.004, 0.8)) * barbs + one * 3.0;
	vec2 g = vec2(-sign(a) * barbs * 0.76 * pow(aa + 0.02, -0.2) / cell, barbs / (cell * 0.86));      // across and outward, per metre
	float gl = length(g);
	float f = fract(w) - 0.5;
	float worn = smoothstep(0.20, 0.55, n2(p * 1.1 + 3.0) * 0.6 + n2(p * 5.0) * 0.4);      // (leaf that has been dusted for seventeen reigns)
	float edge = smoothstep(0.62, 0.20, aa) * smoothstep(-1.0, 0.1, b);
	float share = mix(0.05, 0.21, out_) * mix(0.55, 1.0, worn) * mix(0.55, 1.15, edge);
	float foot = gl * px;
	float cov = clamp((share * 0.5 - abs(f)) / foot + 0.5, 0.0, min(1.0, share / foot));
	cov = mix(cov, share, smoothstep(0.5, 1.1, foot));
	float shaft = clamp((0.0020 + 0.010 * cell - aa * cell) / px + 0.5, 0.0, min(1.0, (0.0040 + 0.020 * cell) / px)) * step(b, -0.10) * (0.25 + 0.75 * out_);
	cov = max(cov, shaft * mix(0.6, 1.0, worn));
	float near = 1.0 - smoothstep(0.25, 0.8, foot);
	vec2 dirs = normalize(g) * clamp(f / share, -0.5, 0.5) * 1.5 * near * step(shaft, 0.5);
	// between the barbs: green by the eye and bronze below it, and the lacquer
	vec3 ground = mix(deep, mix(vec3(0.0120, 0.0300, 0.0140), green, smoothstep(-0.70, 0.0, b)), out_ * (0.25 + 0.75 * edge)) * (0.72 + 0.56 * n2(p * 0.7 + 11.0)) * (0.8 + 0.4 * one);
	ground *= shade;
	// the eye near its tip: a line of gold, a ring of green shell, one of copper leaf, a round of turquoise, a heart of night blue
	vec2 e = vec2(a, (b - 0.10) * 0.86) * cell;
	e.x *= 1.0 + 0.35 * e.y / cell;
	float R = 0.315 * cell;
	float rho = length(e * vec2(1.06, 0.94)) / R;
	float ex = px / R;
	float in_ = clamp((1.0 - rho) / ex + 0.5, 0.0, 1.0) * mix(0.35, 1.0, out_);
	float an = atan(e.x, e.y + 0.12 * R);
	float cuts = floor(an / TURN * 22.0 + 0.5 * floor(rho * 5.0));
	vec2 sl = vec2(h2(vec2(cuts, i * 7.0 + j)), h2(vec2(cuts + 40.0, i * 3.0 + j + floor(rho * 5.0)))) - 0.5;      // (each sliver of shell by itself)
	float fine = clamp(0.09 * R / px, 0.0, 1.0);
	float face = clamp(dot(normalize(NORMAL + (TANGENT * sl.x + BINORMAL * sl.y) * 0.34 * fine), VIEW), 0.0, 1.0);
	float ph = face * 1.7 + 0.42 * n2(p * 0.55 + 19.0) + 0.18 * one + sl.x * 0.22 * fine + 0.25 * rho;
	vec3 play = 0.5 + 0.5 * cos(TURN * (ph + vec3(0.00, 0.33, 0.62)));
	float hx = length(vec2(e.x * 1.02, e.y + 0.03 * R)) / R + 0.17 * smoothstep(0.05, -0.45, e.y / R) * (1.0 - smoothstep(0.0, 0.15, aa * cell / R));
	vec3 shell_g = vec3(0.075, 0.270, 0.105) * (0.55 + 0.90 * play.yxz);
	vec3 shell_t = vec3(0.020, 0.420, 0.680) * (0.60 + 0.80 * play);
	vec3 night = vec3(0.0120, 0.0140, 0.1700) * (0.45 + 1.1 * play.zxy);
	float k_t = 1.0 - smoothstep(0.62 - ex, 0.62 + ex, rho);
	float k_c = (1.0 - smoothstep(0.70 - ex, 0.70 + ex, rho)) * (1.0 - k_t);
	float k_n = 1.0 - smoothstep(0.37 - ex, 0.37 + ex, hx);
	float rim = clamp((0.060 - abs(rho - 0.945)) / ex + 0.5, 0.0, min(1.0, 0.12 / ex));
	vec3 eye = mix(mix(shell_g, shell_t, k_t), night, k_n) * (0.86 + 0.5 * (sl.y + 0.15) * fine);
	float leaf = max(rim, k_c) * mix(0.75, 1.0, worn);
	float seam = clamp((abs(fract(an / TURN * 22.0 + 0.5 * floor(rho * 5.0)) - 0.5) - 0.47) / 0.03, 0.0, 1.0) * fine * (1.0 - k_n) * smoothstep(0.30, 0.40, rho);
	eye *= 1.0 - 0.55 * seam;
	cov = mix(cov, leaf, in_);
	vec3 c = mix(ground, eye * mix(0.75, 1.0, shade), in_);
	c = mix(c, gold * (0.82 + 0.3 * one) * mix(0.50, 1.0, shade), cov);
	float shine = in_ * (1.0 - cov);
	ALBEDO = c;
	METALLIC = 0.62 * cov;
	ROUGHNESS = mix(mix(0.30 + 0.16 * n2(p * 3.0), 0.22, shine), 0.34 + 0.10 * one, cov);
	SPECULAR = 0.42;
	// (across and outward, turned to the wall's right and up)
	vec2 o = p / r;
	vec2 ac = vec2(-o.y, o.x);
	vec2 t = (ac * dirs.x + o * dirs.y) * cov * (1.0 - in_) + (sl * 0.36 * fine + e / R * 0.22) * shine;
	NORMAL_MAP = vec3(0.5 + 0.5 * t, 1.0);
	NORMAL_MAP_DEPTH = 1.0;
}
