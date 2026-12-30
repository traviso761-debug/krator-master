shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// GLAZED TILES LAID LIKE A FISH'S SCALES, each a hand's breadth, each over the upper halves of the two below it. The glaze goes from the green of deep water at the floor to the
// white of its surface overhead, but no two next to one another came out of the kiln alike; and here and there is one with copper in it, which is grey until one walks past.
// UV in metres, v downward; the height for the colour is the zone's own (VERTEX.y), so the skin goes on over a cornice and up into a dome as if nothing had happened.
uniform vec2 one = vec2(0.150, 0.082);       // a scale's breadth, and how much of its length is seen
uniform vec2 deep_high = vec2(0.0, 8.4);     // the height of the darkest and of the palest
uniform vec3 wash[6];                        // from the one to the other
uniform float vary = 0.30;
uniform float gold = 0.030;                  // how many have copper in them
uniform vec3 lustre = vec3(0.62, 0.34, 0.10);
uniform float rough = 0.13;
uniform float spec = 0.62;
uniform float lean = 0.17;                   // how far its foot stands out
uniform float wet = 0.0;                     // up to this height water runs down it
varying float high;

float h1(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float vn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}

void vertex() {
	high = VERTEX.y;
}

void fragment() {
	// down the wall is +y here; row r hangs from r * one.y and its round foot ends at (r + 2) * one.y
	vec2 p = UV / one;
	float R = 0.5 * 1.02;                        // its radius, in breadths
	float asp = one.x / one.y;                   // rows to a breadth
	float row0 = floor(p.y);
	vec2 id = vec2(0.0);
	vec2 q = vec2(0.0);
	float cover = 1.0;                           // how near the edge of one that lies over it
	bool got = false;
	for (int i = 2; i >= 0; i--) {               // the uppermost first: it lies over the others
		float r = row0 - float(i);
		float off = 0.5 * mod(r, 2.0);
		float c = floor(p.x - off + 0.5);
		vec2 d = vec2(p.x - off - c, (p.y - r - 1.0) / asp);      // (from the middle of its round foot, in breadths)
		float e = d.y > 0.0 ? length(d) - R : abs(d.x) - R;
		if (!got && e < 0.0) {
			got = true;
			id = vec2(c, r);
			q = d;
		} else if (!got) {
			cover = min(cover, e);
		}
	}
	float px = fwidth(p.x) + fwidth(p.y) / asp;
	float near = 1.0 - smoothstep(0.25, 0.9, px);
	float a = h1(id + 3.0), b = h1(id + 71.0), g = h1(id + 137.0);
	// the glaze
	float t = clamp((high - deep_high.x) / (deep_high.y - deep_high.x) + (a - 0.5) * 0.10 * near, 0.0, 0.9999) * 5.0;
	int k = int(floor(t));
	vec3 col = mix(wash[k], wash[min(k + 1, 5)], smoothstep(0.0, 1.0, fract(t)));
	float tone = mix(1.0, (1.0 + vary * (b - 0.5) * 2.0) * (0.90 + 0.20 * vn(UV * 1.3)), max(near, 0.25));
	col *= tone;
	col = mix(col, col * vec3(0.80, 1.06, 1.16), (g - 0.4) * 0.6 * near);
	// it ran while it was hot: thin over the shoulder, thick and dark along the foot
	float edge = q.y > 0.0 ? R - length(q) : R - abs(q.x);
	float pool = smoothstep(0.16, 0.02, edge) * smoothstep(-0.5, 0.3, q.y);
	col *= mix(1.0, 0.66, pool * near);
	col = mix(col, col * 0.4 + vec3(0.36, 0.27, 0.19) * 0.35, (1.0 - smoothstep(0.0, 0.030 + px * 0.5, edge)) * 0.8 * near);      // (the clay along its rim)
	col *= mix(1.0, 0.42, (1.0 - smoothstep(0.0, 0.10, cover)) * near);           // in the shade of the one above
	float cu = step(1.0 - gold, h1(id + 211.0)) * near;
	ALBEDO = mix(col, lustre * (0.75 + 0.5 * b), cu);
	METALLIC = cu * 0.92;
	// each stands out at its foot, is a little hollow or a little round, and hangs as it was nailed
	vec2 n = vec2((a - 0.5) * 0.10 + q.x * 0.30, -lean + (b - 0.5) * 0.09 - max(q.y, 0.0) * 0.36);
	n += normalize(q + 1e-4) * (1.0 - smoothstep(0.0, 0.07, edge)) * 0.45;
	n = mix(vec2(0.0, -0.05), n, near);
	NORMAL = normalize(NORMAL + TANGENT * n.x - BINORMAL * n.y);
	ROUGHNESS = clamp(mix(0.34, rough + 0.10 * g + 0.12 * vn(UV * 21.0), near) - 0.05 * step(high, wet), 0.05, 1.0);
	SPECULAR = spec;
}
