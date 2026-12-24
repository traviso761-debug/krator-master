shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// COIN BY THE HEAP: round pieces lying over each other, each tipped its own way, some of another metal; close to, one sees each of them, from far off a glitter.
// UV in metres.
uniform float size = 0.036;                               // how wide a coin is
uniform vec3 tint : source_color = vec3(1.0, 0.78, 0.36);
uniform vec3 other : source_color = vec3(0.86, 0.86, 0.84);
uniform float some = 0.16;                                // how many are of the other metal
uniform float tip = 0.42;                                 // how far they lie out of true

vec3 h3(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yxz + 33.33);
	return fract((q.xxy + q.yzz) * q.zyx);
}

void fragment() {
	vec2 p = UV / size;
	float far = clamp(length(fwidth(p)) * 0.55, 0.0, 1.0);
	float top = -1.0;
	vec2 at = vec2(0.0);
	vec3 who = vec3(0.5);
	for (int l = 0; l < 2; l++) {
		vec2 q = p + vec2(0.47, 0.31) * float(l);
		vec2 c = floor(q);
		for (int y = -1; y <= 1; y++) {
			for (int x = -1; x <= 1; x++) {
				vec2 g = c + vec2(float(x), float(y));
				vec3 h = h3(g + 71.0 * float(l) + 3.0);
				vec2 d = q - (g + 0.5 + (h.xy - 0.5) * 0.8);
				float z = h.z + 0.25 * float(l);
				if (dot(d, d) < 0.3364 && z > top) {
					top = z;
					at = d;
					who = vec3(h.xy, fract(h.z * 17.0));
				}
			}
		}
	}
	float r = length(at) / 0.58;
	float hole = top < 0.0 ? 1.0 : 0.0;
	// the next ones over it throw a little shade
	float shade = 1.0;
	if (far < 0.6) {
		for (int l = 0; l < 2; l++) {
			vec2 q = p + vec2(0.47, 0.31) * float(l);
			vec2 c = floor(q);
			for (int y = -1; y <= 1; y++) {
				for (int x = -1; x <= 1; x++) {
					vec2 g = c + vec2(float(x), float(y));
					vec3 h = h3(g + 71.0 * float(l) + 3.0);
					float d = length(q - (g + 0.5 + (h.xy - 0.5) * 0.8));
					if (h.z + 0.25 * float(l) > top + 0.001) shade *= smoothstep(0.50, 0.80, d);
				}
			}
		}
	}
	vec2 lean = (who.xy - 0.5) * 2.0 * tip;
	float rim = smoothstep(0.78, 0.86, r) * (1.0 - smoothstep(0.92, 1.0, r));
	float edge = smoothstep(0.93, 1.0, r);
	vec2 way = at / max(length(at), 1e-4);
	float w = who.z * 6.283;
	vec2 e = mat2(vec2(cos(w), sin(w)), vec2(-sin(w), cos(w))) * at / 0.58;
	float mark = smoothstep(0.05, 0.0, abs(length(e) - 0.42)) + smoothstep(0.06, 0.0, min(abs(e.x), abs(e.y))) * step(length(e), 0.42);      // (a wheel struck in it)
	vec3 n = vec3(lean + way * (edge * 0.9 - rim * 0.25 + 0.20 * (smoothstep(0.70, 0.78, r) - smoothstep(0.78, 0.84, r))), 1.0);
	n = normalize(mix(n, vec3(lean * 0.55, 1.0), far));
	NORMAL = normalize(TANGENT * n.x + BINORMAL * n.y + NORMAL * n.z);
	vec3 col = mix(tint, other, step(1.0 - some, who.z));
	col *= 0.86 + 0.24 * fract(who.x * 31.0);
	float dark = mix(mix(0.42, 1.0, shade) * (1.0 - 0.75 * hole) * (1.0 - 0.20 * mark), 0.74, far * 0.8);
	ALBEDO = col * dark;
	AO = mix(0.5, 1.0, dark);
	METALLIC = 0.94;
	ROUGHNESS = mix(0.26 + 0.10 * who.y + 0.10 * mark, 0.42, far);
	SPECULAR = 0.5;
}
