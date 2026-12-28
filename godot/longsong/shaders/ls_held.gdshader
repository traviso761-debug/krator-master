shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// A SMALL SUN, STOPPED (LS-006): its cells, its dark limb, its spots. It moves, at a ten-thousandth of our time
uniform float energy = 5.0;
uniform float size = 1.35;
uniform float arc = 0.0;          // 1: a loop of it, thrown out and still hanging there
varying vec3 lp;

vec3 h3(vec3 p) { p = vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6))); return fract(sin(p) * 43758.5453); }
vec2 cells(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	float a = 8.0;
	float b = 8.0;
	for (int x = -1; x <= 1; x++) { for (int y = -1; y <= 1; y++) { for (int z = -1; z <= 1; z++) {
		vec3 g = vec3(float(x), float(y), float(z));
		vec3 r = g + h3(i + g) - f;
		float d = dot(r, r);
		if (d < a) { b = a; a = d; } else if (d < b) { b = d; }
	} } }
	return sqrt(vec2(a, b));
}
void vertex() { lp = VERTEX; }
void fragment() {
	vec3 n = normalize(lp);
	vec2 c = cells(n * 19.0 + TIME * 0.0001);
	vec2 b = cells(n * 2.1 + 4.0);
	float gr = 0.5 + 0.5 * smoothstep(0.02, 0.30, c.y - c.x);
	float mu = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float spot = smoothstep(0.045, 0.085, b.x) * 0.5 + smoothstep(0.085, 0.13, b.x) * 0.5;
	float k = mix((0.30 + 0.70 * gr) * mix(0.30, 1.0, pow(mu, 0.55)) * mix(0.25, 1.0, spot), 0.55 + 0.45 * mu, arc);
	ALBEDO = mix(vec3(1.0, 0.20, 0.02), vec3(1.0, 0.86, 0.62), smoothstep(0.1, 0.95, k)) * energy * k;
}
