shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// TWIGS LAID END ON: the band under every eave of this country. Brushwood as long as the wall is thick, tied in bundles as thick as an arm, laid with the cut ends
// out, shorn flush and dyed. Close by one sees the ends, each a finger's breadth across; from the court the bundles; from the road a stuff that gives back no
// light at all. UV is metres, along the band and up it.
uniform vec3 dye = vec3(0.150, 0.034, 0.028);      // linear
uniform float pitch = 0.0125;       // from one end to the next
uniform float bundle = 0.150;
uniform float seam = 0.50;         // how much of the light is left between two bundles
uniform float vary = 0.34;         // and how much one differs from the next

vec2 h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy); }

// the nearest of a jittered lot: its name, the way to its middle, and how much farther the next one is
void lot(vec2 p, float loose, out vec2 id, out vec2 at, out float e) {
	vec2 i = floor(p);
	vec2 f = p - i;
	float a = 9.0;
	float b = 9.0;
	id = i;
	at = vec2(0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = vec2(float(x), float(y));
			vec2 r = c + 0.5 + loose * (h2(i + c) - 0.5) - f;
			float d = dot(r, r);
			if (d < a) { b = a; a = d; at = r; id = i + c; }
			else if (d < b) { b = d; }
		}
	}
	e = sqrt(b) - sqrt(a);
}

void fragment() {
	float w = max(fwidth(UV.x), fwidth(UV.y)) + 1e-6;
	float near = 1.0 - smoothstep(0.28, 0.62, w / pitch);
	float mid = 1.0 - smoothstep(0.30, 0.90, w / bundle);
	vec2 bi;
	vec2 ba;
	float be;
	lot(UV / bundle, 0.60, bi, ba, be);
	vec2 br = h2(bi + 17.0);
	float tone = mix(1.0, mix(1.0 - vary, 1.0 + vary, br.x) * mix(seam, 1.0, smoothstep(0.02, 0.22, be)) * 1.12, mid);
	vec3 c = dye * 0.84;
	vec2 n = -ba * 0.55 * mid;
	if (near > 0.002) {
		vec2 ti;
		vec2 ta;
		float te;
		lot(UV / pitch + br * 7.0, 0.42, ti, ta, te);
		vec2 tr = h2(ti + 3.0);
		vec3 cut = dye * mix(0.70, 1.60, tr.x) + vec3(0.034, 0.016, 0.010) * tr.y * (1.0 - smoothstep(0.05, 0.28, length(ta)));      // (its heart took less of the dye)
		cut *= mix(0.10, 1.0, smoothstep(0.02, 0.22, te));
		c = mix(c, cut, near);
		n += ((h2(ti + 9.0) - 0.5) * 0.60 - ta * 0.55) * near;      // (no two are cut quite square)
	}
	ALBEDO = c * tone;
	ROUGHNESS = 0.92;
	SPECULAR = 0.12;
	METALLIC = 0.0;
	NORMAL = normalize(NORMAL + TANGENT * n.x + BINORMAL * n.y);
}
