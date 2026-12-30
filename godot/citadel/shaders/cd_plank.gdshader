shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// ONE PLANK, THIRTY METRES LONG (cd_under_rooms.gd, the servants' table). UV in metres: x from the root end to the crown, y across from the middle. The grain is that
// of a board cut near the heart of a tree: lines that run the whole length, close about each knot, and open where the heart comes near the face. It has been scrubbed
// with sand every evening, so it is palest where the bowls do not stand; at every half metre on either side is the hollow of a bowl and of two elbows.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.3;
uniform float tile = 1.7;
uniform vec3 pale = vec3(0.330, 0.258, 0.168);
uniform vec3 dark = vec3(0.128, 0.078, 0.041);
uniform float len = 30.0;
uniform float root = 0.84;              // half its width at the root end ...
uniform float crown = 0.60;             // ... and at the other (the script's `half_at`)
uniform float place = 0.5;              // a place to every half metre
varying vec2 at;

vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
void vertex() { at = UV; }

float half_at(float u) { return mix(root, crown, u / len) + 0.022 * sin(u * 1.31) + 0.013 * sin(u * 3.17 + 2.0); }

void fragment() {
	vec2 p = at;
	float heart = 0.11 * sin(p.x * 0.29 + 0.6) + 0.05 * sin(p.x * 0.83) + 0.03 * gn(vec2(p.x * 0.9, 3.5));
	float v = p.y - heart;
	// its knots: a branch every couple of metres, first on one side and then on the other
	float cell = floor(p.x / 2.3);
	float knot = 1e3;
	float push = 0.0;
	for (int j = -1; j <= 1; j++) {
		float c = cell + float(j);
		vec2 h = h2(vec2(c, 17.0));
		vec2 kp = vec2((c + 0.5 + 0.34 * h.x) * 2.3, (mod(c, 2.0) * 2.0 - 1.0) * (0.13 + 0.17 * abs(h.y)));
		vec2 q = p - kp;
		float r = length(q * vec2(0.72, 1.0));
		knot = min(knot, r);
		push += sign(q.y + 1e-4) * 0.040 * exp(-q.x * q.x / 0.030 - q.y * q.y / 0.012);
	}
	v -= push;
	float dep = 0.075 + 0.05 * gn(vec2(p.x * 0.33, 9.0));
	float r = sqrt(v * v + dep * dep) + 0.012 * gn(vec2(p.x * 0.8, p.y * 7.0));
	float R = r * 46.0 + 0.7 * gn(vec2(p.x * 0.42, p.y * 3.0));
	float fw = fwidth(R);
	float s = fract(R);
	float late = smoothstep(0.35, 0.88, s) * (1.0 - smoothstep(0.90, 1.0, s));
	late = mix(late, 0.34, smoothstep(0.35, 0.95, fw));
	float R2 = R * 3.0;
	float s2 = 0.5 + 0.5 * sin(6.2832 * R2);
	s2 = mix(s2, 0.5, smoothstep(0.3, 0.8, fwidth(R2)));
	float kn = smoothstep(0.034, 0.020, knot);
	float kr = 0.5 + 0.5 * sin(knot * 900.0);
	float hw = half_at(p.x);
	float mid = smoothstep(0.62, 0.20, abs(p.y) / hw);
	vec2 tuv = p / tile;
	float l = dot(texture(alb, tuv).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	vec3 fine = texture(nrm, tuv).rgb;
	vec3 c = mix(pale, dark, clamp(0.62 * late + 0.14 * s2, 0.0, 1.0));
	c = mix(c, mix(dark * 0.55, dark * 0.95, kr), kn);
	c = mix(c, dark * 0.8, 0.45 * smoothstep(0.075, 0.034, knot) * (1.0 - kn));
	c *= mix(1.0, clamp(l, 0.5, 1.5), 0.55);
	c *= mix(0.74, 1.10, mid);
	c *= 0.92 + 0.22 * gn(p * vec2(0.35, 1.1));
	// the places
	float cu = (floor(p.x / place) + 0.5) * place;
	float side = p.y > 0.0 ? 1.0 : -1.0;
	vec2 q = vec2(p.x - cu, p.y - side * (hw - 0.27));
	vec2 jit = h2(vec2(cu * 7.0, side * 3.0)) * 0.018;
	q -= jit;
	float br = length(q);
	float bowl = smoothstep(0.120, 0.030, br);
	vec2 e = vec2(abs(q.x) - 0.155, (p.y - side * (hw - 0.075)));
	float elbow = exp(-dot(e / vec2(0.055, 0.060), e / vec2(0.055, 0.060)));
	c *= 1.0 - 0.22 * bowl - 0.26 * elbow;
	vec2 slope = br > 1e-4 ? q / br * 0.16 * smoothstep(0.125, 0.085, br) * smoothstep(0.015, 0.060, br) : vec2(0.0);
	slope += e * vec2(sign(q.x), 1.0) * 0.8 * elbow;
	float relief = dFdx(late) * 0.0;
	vec2 n = -vec2(slope.x, -slope.y) + (fine.xy * 2.0 - 1.0) * 0.45 + relief;
	NORMAL_MAP = vec3(clamp(0.5 + 0.5 * n, 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	ALBEDO = c;
	ROUGHNESS = clamp(0.74 - 0.10 * late - 0.18 * bowl - 0.26 * elbow - 0.10 * kn + 0.10 * (l - 1.0), 0.30, 0.95);
	SPECULAR = 0.32;
}
