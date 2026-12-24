shader_type spatial;
render_mode unshaded, cull_back;
// A MIRROR IN DAYLIGHT, seven hexagons to the dish, twenty-four dishes. The one probe on the roof sees the zenith in all of them and paints
// them one flat blue; so each works out for itself what it shows: the sky deepening upward and whitening toward the sun, the sun's own disc,
// high cloud, the giant, the garden and the sea of cloud when it looks down. The dish is hollow (it has a focus), and no two hexagons in it
// were trimmed by the same hand, so that neighbours never show the same piece of sky.
uniform vec3 sun = vec3(0.0, 0.4802, -0.8771);
uniform vec3 giant = vec3(0.8594, 0.4106, -0.3045);
uniform float giant_r = 0.262;       // half its width in the sky, radians
uniform vec3 deck = vec3(60.0, 345.0, -103.92);   // the roof's middle
uniform float hollow = 0.0122;       // one over the radius of its curve
uniform float trim = 0.055;          // how far a hexagon may be off, end to end
uniform vec4 lying = vec4(0.0);      // w 1: a single face taken down and laid on its back, its middle at xyz in the model: it looks at the sky
uniform vec3 thumb = vec3(0.0);      // where somebody has touched that one
varying vec3 wp;
varying vec3 wn;
varying vec3 mp;
varying flat float own;

float h1(uvec3 q) {
	q = 1103515245u * ((q >> 1u) ^ (q.yzx));
	uint n = 1103515245u * ((q.x) ^ (q.z >> 3u));
	n = (n ^ (n >> 15u)) * 2246822519u;
	return float(n ^ (n >> 13u)) * (1.0 / 4294967295.0);
}
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	uvec2 q = uvec2(ivec2(i) + 40000);
	return mix(mix(h1(uvec3(q, 7u)), h1(uvec3(q + uvec2(1u, 0u), 7u)), f.x), mix(h1(uvec3(q + uvec2(0u, 1u), 7u)), h1(uvec3(q + uvec2(1u, 1u), 7u)), f.x), f.y);
}
float fbm(vec2 p) { return vn(p) * 0.55 + vn(p * 2.1 + 9.0) * 0.28 + vn(p * 4.3 + 31.0) * 0.17; }

void vertex() {
	// which of the seven: the outer six lean in, and lean says where they are
	vec2 lean = NORMAL.xy;
	uint j = length(lean) < 0.01 ? 0u : uint(floor((atan(lean.y, lean.x) + 3.14159265) / 1.04719755 + 0.5)) % 6u + 1u;
	uvec3 q = uvec3(uint(INSTANCE_ID) + 3u, j, 11u);
	vec2 off = (vec2(h1(q), h1(q + uvec3(5u, 1u, 2u))) - 0.5) * trim;
	vec3 n = normalize(vec3(-VERTEX.xy * hollow + off, 1.0));
	if (lying.w > 0.5) {
		n = normalize(vec3(-(VERTEX.x - lying.x) * hollow, 1.0, -(VERTEX.z - lying.z) * hollow));
	}
	wn = normalize(mat3(MODEL_MATRIX) * n);
	mp = VERTEX;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	own = h1(q + uvec3(1u, 9u, 4u));
}

vec3 sky(vec3 r) {
	float h = max(r.y, 0.0);
	vec3 c = mix(vec3(0.50, 0.60, 0.70), mix(vec3(0.115, 0.225, 0.43), vec3(0.030, 0.085, 0.25), smoothstep(0.30, 0.95, h)), smoothstep(-0.02, 0.32, h));
	float m = max(dot(r, sun), 0.0);
	c += vec3(1.0, 0.94, 0.82) * (pow(m, 1400.0) * 5.0 + pow(m, 120.0) * 0.65 + pow(m, 12.0) * 0.16);
	vec2 q = r.xz / (h + 0.12);
	float wisp = smoothstep(0.50, 0.86, fbm(vec2(q.x * 0.9 + q.y * 0.5, q.y * 3.4) + 3.0));
	c = mix(c, vec3(0.66, 0.70, 0.74), wisp * 0.42 * smoothstep(0.05, 0.35, h));
	float g = dot(r, giant);
	float rad = sin(giant_r);
	vec3 p = (r - giant * g) / rad;
	float d = length(p);
	if (g > 0.0 && d < 1.0) {
		vec3 n = p - giant * sqrt(1.0 - d * d);
		float lit = smoothstep(-0.05, 0.75, dot(n, sun));
		vec3 band = mix(vec3(0.27, 0.46, 0.66), vec3(0.62, 0.72, 0.78), vn(vec2(n.y * 9.0, n.x * 1.2)));
		c = mix(c, c * 0.55 + band * lit * 0.75, smoothstep(1.0, 0.97, d));
	}
	return c + vec3(1.0, 0.95, 0.86) * 45.0 * smoothstep(0.999976, 0.999988, m);
}

vec3 below(vec3 r) {
	vec3 far = vec3(0.60, 0.66, 0.72) * (0.72 + 0.42 * fbm(r.xz / (0.08 - r.y) * 1.3));      // cloud, to the edge of the world
	float t = (deck.y - wp.y) / min(r.y, -0.001);
	vec2 at = (wp + r * t).xz - deck.xz;
	float d = length(at);
	vec3 pave = vec3(0.56, 0.53, 0.48);
	vec3 leaf = mix(vec3(0.05, 0.085, 0.03), vec3(0.12, 0.16, 0.05), vn(at * 1.7));
	float green = smoothstep(29.0, 29.6, d) * smoothstep(38.6, 38.0, d) + smoothstep(43.0, 43.6, d) * smoothstep(57.6, 57.0, d) * 0.7;
	return mix(mix(pave, leaf, green), far, smoothstep(72.0, 78.0, d));
}

void fragment() {
	vec3 v = normalize(wp - CAMERA_POSITION_WORLD);
	vec3 n = normalize(wn);
	vec3 r = reflect(v, n);
	vec3 c = mix(below(r), sky(r), smoothstep(-0.02, 0.02, r.y));
	if (lying.w > 0.5) {
		vec2 t = mat2(vec2(0.88, 0.47), vec2(-0.47, 0.88)) * (mp - thumb).xz;
		float d = length(t / vec2(0.0095, 0.0130));
		float ridge = 0.5 + 0.5 * sin(length(t + vec2(0.001, 0.003)) * 3400.0);
		c = mix(c, vec3(0.34, 0.36, 0.37), (1.0 - smoothstep(0.75, 1.0, d)) * mix(0.34, 0.55, ridge));
	}
	ALBEDO = c * vec3(0.90, 0.92, 0.94) * mix(0.86, 1.04, own);      // (and no two were silvered in one bath)
}
