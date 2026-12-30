shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// CLAY, DRAWN WITH FOUR FINGERS (cd_envoys_clay.gd, the ceiling): round each hole in it, ring outside ring, until the rings of one run into those of the next; and between the bands,
// where the fingers left a finger's breadth, a line of white earth, every third of red. VERTEX is in the zone's axes; at: the holes (x, z, how wide), n of them.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform vec3 tint = vec3(0.38, 0.30, 0.20);
uniform float tile = 2.6;
uniform vec3 at[12];
uniform int n = 0;
uniform float band = 0.27;                                  // so wide is a hand
uniform float deep = 0.55;
uniform vec3 white = vec3(0.72, 0.69, 0.61);
uniform vec3 red = vec3(0.250, 0.060, 0.030);
varying vec3 p;
varying vec3 nn;

float h1(vec2 q) { vec3 v = fract(vec3(q.xyx) * 0.1031); v += dot(v, v.yzx + 33.33); return fract((v.x + v.y) * v.z); }
float n2(vec2 q) {
	q += 300.0;
	vec2 i = floor(q);
	vec2 f = q - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	p = VERTEX;
	nn = NORMAL;
}

void fragment() {
	// how far it is to the holes, all of them together: near one it is as far as to that, and between two the lines round both of them close
	float s = 0.0;
	vec2 g = vec2(0.0);
	for (int i = 0; i < n; i++) {
		vec2 v = p.xz - at[i].xy;
		float l = length(v);
		float e = exp(-2.4 * (l - at[i].z));
		s += e;
		g += e * v / max(l, 1e-3);
	}
	g /= max(s, 1e-9);
	float d = -log(max(s, 1e-9)) / 2.4 + 0.30;
	d += (n2(p.xz * 2.3) - 0.5) * 0.10 + (n2(p.xz * 9.0) - 0.5) * 0.012;
	float t = d / band;
	float k = floor(t);
	float f = t - k;
	float px = fwidth(t);
	float fine = 1.0 - smoothstep(0.08, 0.20, px);
	float own = h1(vec2(k, 7.0));
	float press = deep * (0.65 + 0.6 * n2(p.xz * 1.7 + 40.0)) * fine;
	float a = f / 0.84 * 25.1327;                           // (four furrows to a hand)
	float in_ = step(f, 0.84);
	float slope = sin(a) * in_ * press;
	float low = (0.5 - 0.5 * cos(a)) * in_ * fine;          // 0 on a ridge, 1 in a furrow

	vec3 w = pow(abs(normalize(nn)), vec3(4.0));
	w /= w.x + w.y + w.z;
	vec3 c = texture(alb, p.xz / tile).rgb * w.y + texture(alb, p.zy / tile).rgb * w.x + texture(alb, p.xy / tile).rgb * w.z;
	vec2 m = (texture(nrm, p.xz / tile).xy * 2.0 - 1.0) * w.y;
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	vec3 body = tint * mix(1.0, l, 0.75) * (0.86 + 0.28 * n2(p.xz * 0.8 + 11.0));
	body *= 1.0 - 0.22 * low;
	float edge = max(px, 0.02);
	float line = smoothstep(0.865 - edge, 0.865 + edge, f) * (1.0 - smoothstep(0.985 - edge, 0.985 + edge, f));
	float worn = smoothstep(0.18, 0.55, n2(p.xz * 5.0 + 90.0) * 0.6 + l * 0.35);
	vec3 paint = mod(k, 3.0) < 0.5 ? red : white;
	body = mix(body, paint * (0.8 + 0.25 * l), line * mix(0.45, 0.92, worn));

	ALBEDO = body;
	vec3 N = normalize(nn);
	vec3 u = vec3(g.x, 0.0, g.y);
	u -= N * dot(N, u);
	N = normalize(N - u * slope - (vec3(m.x, 0.0, m.y) - N * dot(N, vec3(m.x, 0.0, m.y))) * 0.35);
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(N, 0.0)).xyz);
	ROUGHNESS = 0.88;
	SPECULAR = 0.18;
	AO = 1.0 - 0.35 * low;
}
