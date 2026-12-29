shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A ROW OF FEET (ls_z_school.gd, Wet Feet): tiles of fired clay along a wall, a small foot pressed into each and rubbed white. UV.x: how many tiles along, the way they walk; 1000 less that
// where they walk to one's left. UV.y: from the head of the tile to its foot
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform vec3 clay : source_color = vec3(0.63, 0.43, 0.33);
uniform vec3 slip : source_color = vec3(0.93, 0.86, 0.74);
uniform vec2 size = vec2(0.236, 0.170);
uniform float out_at = 33.0;             // one of them walks out
uniform float none_at = 138.0;           // and one is still to come

float h1(float a, float b) {
	uvec2 q = uvec2(ivec2(int(a), int(b)) + 4096) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	return float(n) / 4294967295.0;
}

// (outside an egg that leans by t; outside a rod that grows from ra to rb)
float egg(vec2 p, vec2 c, vec2 r, float t) {
	p -= c;
	p = vec2(cos(t) * p.x + sin(t) * p.y, -sin(t) * p.x + cos(t) * p.y);
	return (length(p / r) - 1.0) * min(r.x, r.y);
}

float rod(vec2 p, vec2 a, vec2 b, float ra, float rb) {
	vec2 d = b - a;
	float t = clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0);
	return length(p - a - d * t) - mix(ra, rb, t);
}

float both(float a, float b, float k) {
	float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
	return mix(b, a, h) - k * h * (1.0 - h);
}

// a left foot, one long, the toes up; how far one is outside it
float foot(vec2 p) {
	float d = both(egg(p, vec2(0.0, -0.352), vec2(0.118, 0.146), 0.0), rod(p, vec2(-0.030, -0.30), vec2(-0.082, 0.08), 0.080, 0.092), 0.12);
	d = both(d, egg(p, vec2(-0.022, 0.160), vec2(0.186, 0.112), 0.30), 0.12);
	d = min(d, egg(p, vec2(0.112, 0.392), vec2(0.062, 0.082), -0.10));
	d = min(d, egg(p, vec2(0.020, 0.418), vec2(0.040, 0.054), -0.02));
	d = min(d, egg(p, vec2(-0.056, 0.392), vec2(0.036, 0.047), 0.10));
	d = min(d, egg(p, vec2(-0.120, 0.346), vec2(0.033, 0.042), 0.25));
	return min(d, egg(p, vec2(-0.176, 0.284), vec2(0.031, 0.038), 0.40));
}

// metres outside the print, on the tile `id`
float print_of(vec2 p, float id, float dir) {
	float big = abs(id - out_at) < 0.5 ? 1.0 : 0.0;
	float d = mix(dir, -dir, big);
	float len = mix(mix(0.148, 0.182, h1(id, 3.0)), 0.222, big);
	float left = mod(id, 2.0) < 0.5 ? 1.0 : -1.0;
	float t = (h1(id, 5.0) - 0.5) * 0.22;
	vec2 q = vec2(-p.y * d, p.x * d);
	q = vec2(cos(t) * q.x - sin(t) * q.y, sin(t) * q.x + cos(t) * q.y);
	q.x += left * 0.024 * (1.0 - big);
	q.x *= left;
	return foot(q / len) * len;
}

float deep(vec2 p, float id, float dir) {
	float d = print_of(p, id, dir);
	return -0.0090 * smoothstep(0.0025, -0.0095, d) + 0.0020 * exp(-pow((d - 0.0048) / 0.0034, 2.0));
}

void fragment() {
	bool lf = UV.x > 500.0;
	float a = lf ? 1000.0 - UV.x : UV.x;
	float id = floor(a);
	vec2 p = vec2((lf ? 1.0 - fract(a) : fract(a)) - 0.5, 0.5 - UV.y) * size;
	float dir = lf ? -1.0 : 1.0;
	float none = abs(id - none_at) < 0.5 ? 1.0 : 0.0;
	float d = mix(print_of(p, id, dir), 1.0, none);
	float aa = 0.75 * max(length(dFdx(UV) * size), length(dFdy(UV) * size));
	float e = min(size.x * 0.5 - abs(p.x), size.y * 0.5 - abs(p.y)) - 0.0022 - 0.0012 * h1(id, 9.0);
	float tile = smoothstep(-aa, aa, e);
	// each came out of the fire in its own colour, and the first ones have had two hundred years of lamps
	vec3 grain = texture(alb, p * 2.4 + vec2(h1(id, 1.0), h1(id, 2.0))).rgb;
	float g = mix(1.0, dot(grain, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.55);
	float old = 1.0 - clamp(mod(id, 100.0) / 38.0, 0.0, 1.0);
	vec3 c = clay * mix(0.52, 1.12, h1(id, 4.0)) * mix(vec3(0.92, 1.0, 1.06), vec3(1.10, 0.94, 0.80), h1(id, 6.0)) * mix(1.0, 0.78, old) * g;
	float in_it = smoothstep(aa + 0.0008, -aa - 0.0008, d + 0.0012);
	vec3 w = slip * mix(vec3(1.0), vec3(0.80, 0.70, 0.54), old * 0.85) * mix(0.90, 1.05, g);
	c = mix(c, w, in_it * mix(0.92, 0.80, old) * smoothstep(0.10, 0.34, g * 0.5 + h1(floor(p.x * 900.0) + id * 7.0, floor(p.y * 900.0)) * 0.10));
	c *= 1.0 - 0.42 * smoothstep(0.0035 + aa, 0.0, abs(d + 0.0005));      // (what has settled along the edge of it)
	c *= mix(0.80, 1.0, smoothstep(0.0, 0.006, e));
	ALBEDO = mix(vec3(0.42, 0.36, 0.28), c, tile);
	ROUGHNESS = mix(0.95, mix(0.62, 0.52, in_it), tile);
	SPECULAR = 0.35;
	// how it lies: pressed in, with a lip round it, and the tile's own edges worn round
	float s = max(0.0009, aa);
	vec2 n = vec2(deep(p + vec2(s, 0.0), id, dir) - deep(p - vec2(s, 0.0), id, dir), deep(p + vec2(0.0, s), id, dir) - deep(p - vec2(0.0, s), id, dir)) / (2.0 * s) * (1.0 - none);
	n *= 1.0 / (1.0 + aa * 350.0);
	vec2 rim = vec2(sign(p.x) * smoothstep(0.007, 0.0, size.x * 0.5 - 0.003 - abs(p.x)), sign(p.y) * smoothstep(0.007, 0.0, size.y * 0.5 - 0.003 - abs(p.y)));
	n -= rim * 0.55 * tile;
	vec3 up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 rt = normalize(cross(up, NORMAL));
	NORMAL = normalize(NORMAL - rt * n.x - up * n.y);
	AO = mix(0.6, 1.0, tile) * mix(1.0, 0.86, in_it);
}
