shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// BEWARE: whoever joins the gate company (cd_z_court_rooms.gd) takes a piece of chalk on the first night and writes on the wall what they are to cry from now on, as large as they like and
// where there is room. Nobody has ever been told to, and nobody has ever washed it off: the oldest have sunk into the lime and are hardly there, and where people sit they have been
// rubbed away with sleeves. VERTEX is in the zone's axes; the word stands in data/art/sg_cry.png in twenty-four hands, four to a row (tools/make_fine.py cry()).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D song : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float mean_l = 0.6;
uniform vec3 tint = vec3(0.012, 0.028, 0.062);
uniform vec3 chalk = vec3(0.62, 0.60, 0.54);
uniform vec3 red = vec3(0.42, 0.075, 0.035);
uniform float from = 0.55;
uniform float upto = 4.4;
varying vec3 at;
varying vec3 nn;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) {
	p += 300.0;
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

// one hand in every cell of a net: x how much chalk, y whose
vec2 hands(vec2 q, vec2 cell, float seed, float some, float px) {
	float row = floor(q.y / cell.y);
	vec2 c = vec2(q.x / cell.x + 0.5 * mod(row, 2.0) + 0.37 * h1(vec2(row, seed)), q.y / cell.y);
	vec2 id = floor(c) + seed * 17.0;
	float who = h1(id + 0.5);
	if (who > some) { return vec2(0.0); }
	vec2 m = (c - floor(c) - 0.5) * cell;
	float big = mix(0.52, 0.86, h1(id + 3.1));
	float a = (h1(id + 7.7) - 0.5) * (h1(id + 9.3) < 0.14 ? 1.3 : 0.26);      // (most of them write level)
	m -= (vec2(h1(id + 11.0), h1(id + 13.0)) - 0.5) * cell * (0.94 - big) * 0.8;
	m = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * m;
	vec2 s = m / (cell * big) + 0.5;
	if (s.x < 0.0 || s.x > 1.0 || s.y < 0.0 || s.y > 1.0) { return vec2(0.0); }
	float hand = floor(h1(id + 19.0) * 23.99);
	vec2 uv = (vec2(mod(hand, 4.0), floor(hand / 4.0)) + vec2(s.x, 1.0 - s.y)) / vec2(4.0, 6.0);
	float k = px / (cell.y * big) * 256.0;                         // (points of the sheet to a point of the picture)
	float w = textureLod(song, uv, max(log2(max(k, 1e-3)), 0.0)).r;
	return vec2(smoothstep(0.30, 0.72, w), who);
}

void vertex() {
	at = VERTEX;
	nn = NORMAL;
}

void fragment() {
	float s = abs(nn.x) > 0.5 ? at.z * -sign(nn.x) : at.x * sign(nn.z);
	vec2 q = vec2(s, at.y);
	float px = max(length(fwidth(q)) * 0.7, 1e-5);
	float l = clamp(dot(texture(alb, q / 2.4).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.3, 1.6);
	float cloud = 0.6 * n2(q * 0.8) + 0.4 * n2(q * 2.9 + 11.0);
	vec3 c = tint * mix(1.0, l, 0.6) * mix(0.70, 1.35, cloud);
	c *= mix(1.0, 0.45, smoothstep(3.0, 4.6, at.y + 0.8 * (cloud - 0.5)));      // (there is a fire in the room)
	float crumb = 0.55 * n2(q * 210.0) + 0.45 * n2(q * vec2(90.0, 130.0) + 5.0);
	float grit = mix(smoothstep(0.20, 0.62, crumb * 0.7 + 0.3 * l), 0.72, smoothstep(0.0012, 0.004, px));
	float rub = smoothstep(0.62, 0.95, at.y) * smoothstep(1.62, 1.22, at.y) * smoothstep(0.30, 0.62, n2(q * vec2(1.1, 2.0) + 40.0));
	float inside = smoothstep(from, from + 0.12, at.y) * smoothstep(upto, upto - 0.20, at.y);
	float left_ = 0.0;
	float bright = 0.0;
	float is_red = 0.0;
	vec2 a = hands(q, vec2(1.62, 0.50), 1.0, 0.44, px);            // three nets, one over the other: some have written large
	vec2 b = hands(q, vec2(0.74, 0.225), 2.0, 0.78, px);
	vec2 d = hands(q, vec2(0.43, 0.128), 3.0, 0.82, px);
	vec2 e = hands(q + vec2(3.1, 0.07), vec2(0.58, 0.176), 4.0, 0.66, px);
	float ages = 0.24;
	bright = max(bright, e.x * mix(0.08, 0.30, fract(e.y * 61.0)));
	bright = max(bright, d.x * mix(0.14, 0.62, fract(d.y * 37.0)));
	bright = max(bright, b.x * mix(0.18, 0.86, fract(b.y * 53.0)));
	bright = max(bright, a.x * mix(0.16, 0.70, fract(a.y * 29.0)));
	is_red = step(0.93, fract(b.y * 97.0)) * b.x;
	// what a sleeve or a shoulder leaves of it: streaks, lying the way it went
	vec2 way = vec2(q.x + 0.22 * n2(q * 2.3 + 7.0), q.y + 0.10 * n2(q * vec2(1.3, 0.6)));
	float smear = rub * (0.03 + 0.20 * smoothstep(0.42, 0.86, 0.62 * n2(way * vec2(2.2, 58.0)) + 0.38 * n2(way * vec2(6.0, 150.0) + 9.0)));
	left_ = clamp(bright * grit * (1.0 - 0.82 * rub), 0.0, 1.0) * inside;
	c = mix(c, mix(chalk, red, is_red), left_);
	c = mix(c, chalk * 0.7, smear * inside + ages * 0.0);
	ALBEDO = c;
	ROUGHNESS = mix(0.74, 0.95, left_);
	SPECULAR = 0.25;
	METALLIC = 0.0;
	NORMAL_MAP = texture(nrm, q / 2.4).xyz;
	NORMAL_MAP_DEPTH = 0.7;
}
