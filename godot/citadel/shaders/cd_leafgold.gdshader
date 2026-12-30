shader_type spatial;
render_mode cull_back;
// GOLD LEAF ON RED BOLE, laid in squares a hand wide, each a finger's breadth over its neighbours, their edges torn and not cut, with fine cracks where the red looks through; gone where things have rubbed along it for three hundred years: first to the red, then to
// what is under the red. UV in metres: u along the wall, v = -(height over the floor). `rub`: heights (metres) of the litter's poles, of shoulders, of skirts, and how much in all
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // the ground it is laid on
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.4;
uniform float tile = 1.7;
uniform float leaf = 0.109;
uniform vec3 gold = vec3(0.78, 0.60, 0.33);
uniform vec3 bole = vec3(0.135, 0.040, 0.025);
uniform vec3 under = vec3(0.27, 0.20, 0.135);
uniform vec4 rub = vec4(1.06, 1.50, 0.46, 1.0);
uniform float worn = 0.10;       // everywhere
uniform float dim = 1.0;
uniform float dull = 0.0;        // how much less it shines than leaf that has been burnished
uniform float even = 0.0;        // how much better than usual the squares lie in one plane
vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
void fragment() {
	vec2 q = vec2(UV.x, -UV.y);
	float px = max(length(dFdx(q)), length(dFdy(q)));
	float fine = 1.0 - smoothstep(0.004, 0.022, px);
	// the squares
	vec2 torn = vec2(gn(q * 33.0 + 3.0), gn(q * 33.0 + 47.0)) * 0.085 * fine + vec2(gn(q * 8.0 + 11.0), gn(q * 8.0 + 21.0)) * 0.13;
	float far = 1.0 - smoothstep(0.010, 0.030, px);      // (as far as one can tell a leaf from the next)
	vec2 g = q / leaf + torn;
	g.x += 0.37 * floor(g.y);
	vec2 id = floor(g);
	vec2 f = g - id;
	vec2 r = h2(id + 7.0);
	float e = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)) * leaf;      // metres to the nearest seam
	float seam = (1.0 - smoothstep(0.0, 0.0012 + px, e)) * far;
	// where it lies over the one beside it and the one beneath: twice the gold, and it ends in a line one can feel
	float pl = px / leaf;
	float over = max(1.0 - smoothstep(0.085 - pl, 0.090 + pl, f.x), 1.0 - smoothstep(0.072 - pl, 0.077 + pl, f.y)) * far;
	float lip = max(1.0 - smoothstep(0.004, 0.012 + pl, abs(f.x - 0.088)), 1.0 - smoothstep(0.004, 0.012 + pl, abs(f.y - 0.075))) * far * (0.35 + 0.65 * smoothstep(-0.2, 0.3, gn(q * 14.0 + 80.0)));
	// it has not stretched: hair cracks, long and each the way its own leaf was drawn, in one leaf out of four and only where the wall has worked
	vec2 way = normalize(r + vec2(0.0013, 0.0007));
	float ck = abs(gn(vec2(dot(q, way) * 7.0, dot(q, vec2(-way.y, way.x)) * 31.0) + r * 9.0));
	float crack = (1.0 - smoothstep(0.004, 0.012 + px * 8.0, ck)) * smoothstep(0.02, 0.20, gn(q * 2.1 + 70.0)) * step(0.42, r.x) * far;
	// what has gone
	float h = q.y;
	float w = worn + rub.w * (0.92 * exp(-pow((h - rub.x) / 0.135, 2.0)) + 0.52 * exp(-pow((h - rub.y) / 0.11, 2.0)) + 0.50 * exp(-pow((h - rub.z) / 0.19, 2.0)));
	w += 0.62 * gn(vec2(q.x * 0.85, h * 4.2)) + 0.34 * gn(vec2(q.x * 2.6 + 9.0, h * 21.0));
	w += fine * (0.24 * gn(vec2(q.x * 7.0, h * 74.0)) + 0.16 * gn(q * 46.0));
	w += 0.10 * seam + 0.05 * r.x - 0.10 * over;
	float soft = 0.035 + px * 3.0;
	float gone = smoothstep(0.52 - soft, 0.52 + soft, w);
	float raw = smoothstep(0.98 - soft, 0.98 + soft * 2.0, w) * 0.85;
	vec3 grd = texture(alb, q / tile).rgb;
	float gl = dot(grd, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	vec3 red = bole * mix(0.72, 1.25, clamp(gl * 0.5, 0.0, 1.0));
	gone = max(gone, crack * 0.70);
	// (burnished: here and there one sees where a leaf ends, and mostly one does not. Drawn all round, it is a wall of little bricks)
	float seen = smoothstep(0.02, 0.34, gn(q * 5.5 + 90.0) + 0.5 * gn(q * 19.0 + 60.0));
	vec3 leafc = gold * (1.0 + 0.030 * r.y * far * seen) * mix(1.0, 1.08, over * seen) * mix(vec3(1.0), vec3(0.50, 0.40, 0.34), max(lip * 0.55, seam * 0.35) * seen);
	leafc *= 0.86 + 0.30 * smoothstep(-0.5, 0.5, gn(q * 1.9 + 31.0));
	float low = smoothstep(-0.05, 0.42, h) * 0.45 + 0.55;      // (dust and shoe-black near the floor)
	ALBEDO = mix(mix(red, under * gl, raw), leafc, 1.0 - gone) * low * dim;
	METALLIC = (1.0 - gone) * 0.92;
	ROUGHNESS = mix(0.86, 0.36 + dull + 0.030 * r.x * (1.0 - even) * far + 0.10 * gn(q * 9.0) + 0.05 * gn(vec2(q.x * 6.0, h * 120.0)) * fine, 1.0 - gone);
	SPECULAR = 0.4;
	// the leaf lies as the ground lies, and every square a little otherwise
	vec3 n = texture(nrm, q / tile).xyz * 2.0 - 1.0;
	float s = 0.0016;
	vec2 cr = vec2(gn((q + vec2(s, 0.0)) * 62.0) - gn((q - vec2(s, 0.0)) * 62.0), gn((q + vec2(0.0, s)) * 62.0) - gn((q - vec2(0.0, s)) * 62.0)) * fine;
	vec2 t = n.xy * 0.30 + (r * 0.007 * (1.0 - even) * far + vec2(gn(q * 2.7 + 5.0), gn(q * 2.7 + 15.0)) * 0.05 * (1.0 - even) - cr * 0.16) * (1.0 - gone);
	NORMAL_MAP = normalize(vec3(t, 1.0)) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.0;
}
