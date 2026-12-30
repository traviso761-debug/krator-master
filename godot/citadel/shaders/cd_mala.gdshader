shader_type spatial;
// MALACHITE, sawn thin and laid on as veneer: no block of it is bigger than a loaf, so a wall is a hundred slices, each from another place of another block, its bands led on
// across the joint as far as the mason's patience went. The bands are the contour lines of a stone that grew in water, dark, light, dark, no two alike.
// UV in metres.
uniform vec2 slab = vec2(0.38, 0.57);
uniform float seam = 0.0011;
uniform float grow = 0.37;        // how far apart the hills of it stand (metres)
uniform float lines = 15.0;       // how many bands to a hill
uniform vec3 deep = vec3(0.0050, 0.030, 0.019);
uniform vec3 mid = vec3(0.016, 0.125, 0.066);
uniform vec3 pale = vec3(0.190, 0.440, 0.275);
uniform float vary = 0.16;
uniform float rough = 0.17;
uniform float spec = 0.55;

vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy); }
float h1(float n) { n = fract(mod(n, 4096.0) * 0.1031); n *= n + 33.33; n *= n + n; return fract(n); }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i) * 2.0 - 1.0, f), dot(h2(i + vec2(1, 0)) * 2.0 - 1.0, f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)) * 2.0 - 1.0, f - vec2(0, 1)), dot(h2(i + vec2(1, 1)) * 2.0 - 1.0, f - vec2(1, 1)), u.x), u.y);
}
float vn(float x) { float i = floor(x), f = fract(x); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(h1(i), h1(i + 1.0), f); }

void fragment() {
	// which slice, and what it was cut from
	vec2 g = UV / slab;
	g.x += 0.5 * mod(floor(g.y), 2.0) + 0.13 * (h1(floor(g.y) + 7.0) - 0.5);
	vec2 id = floor(g);
	vec2 a = h2(id + 3.0), b = h2(id + 57.0);
	vec2 e = min(fract(g), 1.0 - fract(g)) * slab;
	// (the mason led the bands on where he could: a slice is only shifted a little against its neighbour, and leans)
	float t = (a.x - 0.5) * 0.9;
	mat2 r = mat2(vec2(cos(t), sin(t)), vec2(-sin(t), cos(t)));
	vec2 p = r * (UV + (b - 0.5) * 0.16);
	vec2 q = p / grow;
	q += 0.55 * vec2(gn(q * 0.7 + 11.0), gn(q * 0.7 - 5.0)) + 0.10 * vec2(gn(q * 3.1), gn(q * 3.1 + 40.0));
	float h = gn(q) + 0.42 * gn(q * 1.9 + 23.0) + 0.10 * gn(q * 4.3 - 9.0);
	float x = h * lines + 100.0;
	float w = fwidth(x);
	// each band its own breadth and its own green
	float n = vn(x) * 0.62 + vn(x * 2.7 + 31.0) * 0.38;
	float fine = vn(x * 7.0 + 9.0);
	n = mix(n, 0.5, smoothstep(0.6, 2.4, w));
	fine = mix(fine, 0.5, smoothstep(0.10, 0.45, w));
	n = clamp((n - 0.5) * 1.55 + 0.5 + (fine - 0.5) * 0.24, 0.0, 1.0);
	vec3 col = n < 0.5 ? mix(deep, mid, smoothstep(0.0, 1.0, n * 2.0)) : mix(mid, pale, pow(n * 2.0 - 1.0, 1.35));
	col *= 1.0 + vary * (b.y - 0.5) * 2.0;
	float far = clamp(length(vec2(dFdx(UV.x), dFdy(UV.y))) / seam, 1.0, 12.0);
	float j = 1.0 - smoothstep(seam * 0.5, seam * (0.9 + far), min(e.x, e.y));
	col = mix(col, deep * 1.4, j * 0.75 / far);
	ALBEDO = col;
	// polished by hand, slice by slice, never quite one plane
	vec2 lie = (a - 0.5) * 0.013;
	vec2 wave = vec2(gn(UV * 9.0), gn(UV * 9.0 + 70.0)) * 0.006;
	NORMAL = normalize(NORMAL + TANGENT * (lie.x + wave.x) + BINORMAL * (lie.y + wave.y));
	ROUGHNESS = clamp(rough + 0.10 * (n - 0.5) + 0.35 * j + 0.10 * gn(UV * 3.0), 0.05, 1.0);
	SPECULAR = spec;
}
