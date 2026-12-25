shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE HOLLOW BEHIND THE THRONE in the Hall of the Decree: a peacock's train in raised gold on blue-black lacquer, spread from behind whoever sits there.
// Fifty-six feathers to the round, each ring half a feather on from the last and grown as the rings grow, so that the eye runs along them outward
// both ways at once. The gold is laid in hairlines over gesso: every barb is round, and catches a lamp from its own side.
// UV: 0..1 over the whole hollow wall, laid flat; all lengths are worked out in metres from `size`.
uniform vec2 size = vec2(12.66, 7.5);
uniform vec2 centre = vec2(0.0, 1.55);
uniform float around = 56.0;
uniform float inner = 0.42;
uniform vec3 deep = vec3(0.0020, 0.0052, 0.0072);
uniform vec3 teal = vec3(0.0040, 0.0330, 0.0400);
uniform vec3 gold = vec3(0.70, 0.47, 0.20);
uniform float barbs = 13.0;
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
	float hw = 0.62 * sqrt(max(0.0, 1.0 - pow(max(b, 0.0) / 0.55, 2.0)));
	float cell = TURN * r / around;            // a feather's width, metres
	float shade = 1.0;
	if (abs(a) > hw) {
		shade = 0.35 + 0.65 * smoothstep(0.0, 0.16, abs(a) - hw);
		i += 1.0;
		b -= 1.0;
		off = 0.5 * mod(i, 2.0);
		j = floor(v - off + 0.5);
		a = v - off - j;
	}
	vec2 id = vec2(i, mod(j, around));
	float one = h2(id + 7.0);
	// the barbs: from the shaft outward and up
	float aa = abs(a);
	float w = (b - 0.95 * pow(aa + 0.004, 0.8)) * barbs + one * 3.0;
	vec2 g = vec2(-sign(a) * barbs * 0.76 * pow(aa + 0.02, -0.2) / cell, barbs / (cell * 0.86));      // across and outward, per metre
	float gl = length(g);
	float f = fract(w) - 0.5;
	float worn = smoothstep(0.24, 0.62, n2(p * 1.1 + 3.0) * 0.6 + n2(p * 5.0) * 0.4);      // (leaf that has been dusted for seventeen reigns)
	float share = mix(0.035, 0.20, smoothstep(2.3, 3.7, r)) * mix(1.0, 0.55, smoothstep(4.2, 6.6, r)) * mix(0.45, 1.0, worn);      // (hardly any behind the throne, where rods of gold stand before it; most where those end)
	float foot = gl * px;
	float cov = clamp((share * 0.5 - abs(f)) / foot + 0.5, 0.0, min(1.0, share / foot));
	cov = mix(cov, share, smoothstep(0.5, 1.1, foot));
	float shaft = clamp((0.0016 + 0.004 * cell - aa * cell) / px + 0.5, 0.0, min(1.0, (0.0032 + 0.008 * cell) / px)) * step(b, 0.10) * (0.25 + 0.75 * smoothstep(2.0, 3.4, r));
	cov = max(cov, shaft * mix(0.5, 1.0, worn));
	float near = 1.0 - smoothstep(0.25, 0.8, foot);
	vec2 dirs = vec2(0.0);
	if (gl > 0.0) {
		dirs = normalize(g) * clamp(f / share, -0.5, 0.5) * 1.5 * near * step(shaft, 0.5);
	}
	// the eye near its tip
	vec2 e = vec2(a * (1.0 + 0.5 * (b - 0.13)), (b - 0.13) * 0.86) * cell;
	float R = 0.165 * cell;
	float rho = length(e) / R;
	float ex = px / R;
	float in_ = clamp((1.0 - rho) / ex + 0.5, 0.0, 1.0);
	vec3 ground = mix(deep, teal, smoothstep(0.5, 5.6, r)) * (0.72 + 0.56 * n2(p * 0.7 + 11.0)) * (0.8 + 0.4 * one);
	ground *= shade * (0.62 + 0.38 * smoothstep(-0.9, 0.3, b));
	float rim = clamp((0.075 - abs(rho - 0.93)) / ex + 0.5, 0.0, min(1.0, 0.15 / ex));
	float heart = length(vec2(e.x * 1.05, e.y - 0.10 * R)) / R + 0.16 * smoothstep(0.0, -0.4, e.y / R) * (1.0 - smoothstep(0.0, 0.16, abs(e.x) / R));
	vec3 eye = mix(vec3(0.030, 0.024, 0.007), vec3(0.005, 0.060, 0.074), 1.0 - smoothstep(0.60 - ex, 0.60 + ex, rho));
	eye = mix(eye, vec3(0.0016, 0.0022, 0.0070), 1.0 - smoothstep(0.36 - ex, 0.36 + ex, heart));
	cov = mix(cov, rim * mix(0.5, 1.0, worn) * (0.30 + 0.70 * smoothstep(2.0, 3.4, r)), in_);
	vec3 c = mix(ground, eye, in_);
	c = mix(c, gold * (0.82 + 0.3 * one) * mix(0.55, 1.0, shade), cov);
	ALBEDO = c;
	METALLIC = cov;
	ROUGHNESS = mix(0.24 + 0.16 * n2(p * 3.0), 0.30 + 0.10 * one, cov);
	SPECULAR = 0.5;
	// (across and outward, turned to the wall's right and up)
	vec2 o = p / r;
	vec2 ac = vec2(-o.y, o.x);
	vec2 t = (ac * dirs.x + o * dirs.y) * cov * (1.0 - in_);
	NORMAL_MAP = vec3(0.5 + 0.5 * t, 1.0);
	NORMAL_MAP_DEPTH = 1.0;
}
