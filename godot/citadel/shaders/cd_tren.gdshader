shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// BROKEN TILE set again in mortar, as they do it in Yuni (cd_thrones.gd): the pieces as they broke, fitted by hand, the colours in drifts and not by lot. UV in metres.
uniform float cell = 0.048;
uniform vec3 c0 : source_color = vec3(0.05, 0.12, 0.42);
uniform vec3 c1 : source_color = vec3(0.80, 0.78, 0.70);
uniform vec3 c2 : source_color = vec3(0.78, 0.50, 0.06);
uniform vec3 c3 : source_color = vec3(0.04, 0.32, 0.30);
uniform vec3 c4 : source_color = vec3(0.42, 0.09, 0.05);
uniform vec3 joint : source_color = vec3(0.52, 0.48, 0.42);
vec3 h3(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yxz + 33.33); return fract((a.xxy + a.yzz) * a.zyx); }
void fragment() {
	vec2 p = UV / cell;
	vec2 g = floor(p), f = p - g;
	vec2 best = vec2(0.0), id = vec2(0.0);
	float d1 = 9.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec2 o = vec2(float(i), float(j));
		vec2 r = o + 0.12 + 0.76 * h3(g + o + 31.0).xy - f;
		float d = dot(r, r);
		if (d < d1) { d1 = d; best = r; id = g + o; }
	}
	float e = 9.0;
	for (int j = -2; j <= 2; j++) for (int i = -2; i <= 2; i++) {
		vec2 o = id - g + vec2(float(i), float(j));
		vec2 r = o + 0.12 + 0.76 * h3(g + o + 31.0).xy - f;
		if (dot(r - best, r - best) > 1e-5) { e = min(e, dot(0.5 * (best + r), normalize(r - best))); }
	}
	vec3 h = h3(id + 77.0);
	vec2 at = (id + 0.5) * cell;
	// drifts: one colour runs up from below and into the next
	float w = at.y * -1.55 + 0.22 * sin(at.x * 5.3) + 0.12 * sin(at.x * 11.0 + at.y * 7.0) + (h.x - 0.5) * 0.34;
	vec3 c = mix(c0, c3, step(0.42, w));
	c = mix(c, c1, step(0.78, w));
	c = mix(c, c2, step(1.12, w));
	c = mix(c, c4, step(1.52, w));
	if (h.y > 0.90) { c = c1; }
	if (h.y < 0.05) { c = c0; }
	c *= 0.72 + 0.5 * h.z;
	// some of them had been painted before they broke
	float line = abs(dot(best + 0.3 * h.xy, normalize(h.xy - 0.5 + 1e-3)) - 0.1);
	if (h.z > 0.72) { c = mix(c1 * 0.9, c, smoothstep(0.02, 0.05, line)); }
	float px = max(length(fwidth(p)), 1e-4);
	float gap = 1.0 - smoothstep(0.045, 0.045 + max(0.03, px), e);
	float far = clamp(px * 1.2 - 0.25, 0.0, 1.0);
	gap = mix(gap, 0.16, far);
	c = mix(c, joint * (0.85 + 0.3 * h3(floor(UV * 900.0)).x), gap);
	ALBEDO = c;
	vec3 n = normalize(NORMAL);
	vec3 t = normalize(TANGENT), b = normalize(BINORMAL);
	vec2 lean = (h.xy - 0.5) * 0.11 * (1.0 - far);
	vec2 rim = -normalize(best + 1e-4) * (1.0 - smoothstep(0.045, 0.16, e)) * 0.5 * (1.0 - far) * (1.0 - gap);
	NORMAL = normalize(n + t * (lean.x - rim.x) + b * (lean.y - rim.y));
	ROUGHNESS = mix(0.12 + 0.10 * h.x, 0.88, gap);
	SPECULAR = mix(0.55, 0.2, gap);
}
