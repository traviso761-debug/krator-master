shader_type spatial;
render_mode cull_back;
// SALT, by night. mode 0: the flat as it dries: plates a step wide with a ridge pushed up along every seam, trodden down along the ways. mode 1: the same flat painted on the walls
// of a room, right for one pair of eyes at `eye`: plate for plate it goes on where the floor stops, out to one line; over the line there is nothing. mode 2: sawn out of the flat in
// blocks: a brown line for every summer. mode 3: raked up into heaps.
// 0 and 1 are drawn from the vertex's own place, so they must stand straight in the zone's kit, not in a part. UV (2, 3) in metres
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform int mode = 0;
uniform float seed = 0.0;
uniform float tile = 0.95;
uniform float plate = 1.12;
uniform vec3 white = vec3(0.66, 0.655, 0.62);
uniform vec3 grey = vec3(0.335, 0.325, 0.295);
uniform vec3 mud = vec3(0.165, 0.135, 0.105);
uniform vec3 eye = vec3(14.6, 1.65, 20.6);
uniform vec4 way[10];                  // the trodden ways, piece by piece: from (x, z) to (x, z)
uniform int ways = 0;
uniform vec4 heap = vec4(14.9, 12.2, -1.2, -2.6);      // the first of the heaps that are only painted, and how far on the next one is
uniform vec2 cone = vec2(0.90, 0.80);
uniform vec4 star = vec4(14.6, 5.80, 19.6, 14.0);      // the lamp, and its reach: whoever painted this did it by its light, and mixed the white so that wall and floor meet
varying vec3 at;
vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
vec2 seat(vec2 id) { return h2(id + 3.0) * 0.43 + 0.5; }
// how far to the nearest seam (in plates), which way it lies, and a number for the plate
vec4 seams(vec2 x) {
	vec2 n = floor(x), f = fract(x);
	vec2 mg = vec2(0.0), mr = vec2(0.0);
	float md = 8.0;
	for (int j = -1; j <= 1; j++) { for (int i = -1; i <= 1; i++) {
		vec2 g = vec2(float(i), float(j));
		vec2 r = g + seat(n + g) - f;
		float d = dot(r, r);
		if (d < md) { md = d; mr = r; mg = g; }
	} }
	float m = 8.0;
	vec2 dir = vec2(1.0, 0.0);
	for (int j = -2; j <= 2; j++) { for (int i = -2; i <= 2; i++) {
		vec2 g = mg + vec2(float(i), float(j));
		vec2 r = g + seat(n + g) - f;
		vec2 e = r - mr;
		if (dot(e, e) > 1e-5) {
			e = normalize(e);
			float d = dot(0.5 * (mr + r), e);
			if (d < m) { m = d; dir = e; }
		}
	} }
	return vec4(m, dir, h2(n + mg + 41.0).x);
}
float trodden(vec2 g) {
	float d = 9.0;
	for (int i = 0; i < ways; i++) {
		vec2 a = way[i].xy, b = way[i].zw - way[i].xy;
		vec2 q = g - a;
		d = min(d, length(q - b * clamp(dot(q, b) / max(1e-4, dot(b, b)), 0.0, 1.0)));
	}
	d += 0.16 * gn(g * 1.7) + 0.05 * gn(g * 7.0);
	return 1.0 - smoothstep(0.24, 0.62, d);
}
// the flat at g (metres), as seen by a pixel px metres wide: its colour, and how it slopes
void flat_at(vec2 g, float px, out vec3 col, out vec2 slope) {
	float close = 1.0 - smoothstep(0.03, 0.22, px);
	float t = dot(textureGrad(alb, g / tile, vec2(px / tile, 0.0), vec2(0.0, px / tile)).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	vec2 w = vec2(gn(g * 1.3), gn(g * 1.3 + 17.0)) * 0.15 + vec2(gn(g * 5.3), gn(g * 5.3 + 9.0)) * 0.032;
	vec4 s = seams((g + w) / plate);
	float d = s.x * plate;
	float tr = trodden(g);
	float wide = 0.040 + 0.022 * gn(g * 2.3 + 5.0) + px * 0.5;
	float up = exp(-pow(d / wide, 2.0)) * (1.0 - 0.88 * tr);
	float high = 0.021 * (0.75 + 0.7 * gn(g * 1.1 + 31.0));
	slope = 2.0 * d / (wide * wide) * high * up * s.yz * close;
	float crack = (1.0 - smoothstep(0.0025, 0.0055 + px, d + 0.004 * gn(g * 11.0))) * smoothstep(0.012, 0.0, px) * (1.0 - 0.6 * tr);
	float body = 0.56 + 0.10 * s.w + 0.16 * gn(g * 0.9 + 60.0);
	col = mix(grey, white, clamp(body + 0.62 * up, 0.0, 1.0)) * mix(1.0, t, 0.75);
	col = mix(col, mix(grey, mud, 0.45) * mix(1.0, t, 0.5), 0.62 * tr);
	col *= 1.0 - 0.72 * crack;
}
void vertex() { at = VERTEX; }
void fragment() {
	ROUGHNESS = 0.92;
	SPECULAR = 0.12;
	if (mode == 0) {
		vec2 g = at.xz;
		float px = max(length(dFdx(g)), length(dFdy(g)));
		vec3 c; vec2 s;
		flat_at(g, px, c, s);
		vec3 n = texture(nrm, g / tile).xyz * 2.0 - 1.0;
		s += vec2(-n.x, n.y) * 0.42 * (1.0 - smoothstep(0.004, 0.03, px));
		NORMAL = normalize((VIEW_MATRIX * vec4(mat3(MODEL_MATRIX) * normalize(vec3(-s.x, 1.0, -s.y)), 0.0)).xyz);
		ALBEDO = c;
	} else if (mode == 1) {
		vec3 d = at - eye;
		float far = max(0.01, length(d.xz));
		float over = d.y / far;                      // (the tangent of how high over the line)
		vec3 nz = transpose(mat3(MODEL_MATRIX)) * (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
		vec3 a = star.xyz - at;
		float on_wall = max(0.05, dot(nz, normalize(a))) * pow(length(a), -1.4) * pow(max(0.0, 1.0 - pow(length(a) / star.w, 4.0)), 2.0);
		vec3 c = vec3(0.0034, 0.0042, 0.0072) * (1.0 + 0.5 * gn(at.xy * 0.7 + at.zz * 0.7));
		c += vec3(0.020, 0.027, 0.040) * exp(-max(over, 0.0) / 0.030) + vec3(0.0060, 0.0085, 0.0135) * exp(-max(over, 0.0) / 0.16);
		c *= clamp(0.075 / max(1e-4, on_wall), 0.4, 2.4);      // (the sky as well: it goes on round the corner)
		vec2 pix = vec2(length(dFdx(at)), length(dFdy(at)));
		float ps = max(pix.x, pix.y);                // metres of wall to a pixel
		float edge = max(ps / far, 1e-5);
		float below = clamp(0.5 - over / edge, 0.0, 1.0);
		if (below > 0.0) {
			float dn = max(-over, edge * 0.5);
			float r = eye.y / dn;                    // metres out over the flat
			vec2 g = eye.xz + d.xz / far * r;
			float px = max(ps / far * r, ps * r * r / (far * eye.y) * 0.45);
			vec3 f; vec2 s;
			flat_at(g, px, f, s);
			// it was painted by the light of the lamp that hangs over the middle
			vec2 to = normalize(eye.xz - g);
			f *= clamp(1.0 + 1.5 * dot(-s, to), 0.25, 1.9);
			float gone = 1.0 - exp(-max(0.0, r - 7.0) / 44.0);
			f = mix(f, vec3(0.205, 0.215, 0.235), gone);
			// the heaps, one behind the other
			vec3 dir = vec3(d.xz / far, over).xzy;
			float hit = 0.0;
			vec3 hc = vec3(0.0);
			for (int i = 0; i < 26; i++) {
				vec2 c0 = heap.xy + heap.zw * float(i);
				vec2 o = eye.xz - c0;
				float away = length(o);
				float side = abs(dir.x * o.y - dir.z * o.x);      // how far beside its axis one looks
				float along = -(dir.x * o.x + dir.z * o.y);
				if (side > cone.x * 1.1 || along < 0.0) { continue; }
				float high = (eye.y + over * along);      // ... and how high over the flat, there
				float edge0 = cone.y * (1.0 - side / cone.x);
				float pw = max(edge * along, 1e-4);
				float in_ = clamp(0.5 + (edge0 - high) / (pw * 1.5), 0.0, 1.0);
				float foot = -sqrt(max(0.0, cone.x * cone.x - side * side)) * eye.y / away;      // (its near rim lies lower in the picture than its middle)
				in_ *= clamp(0.5 + (high - foot) / (pw * 1.5), 0.0, 1.0);
				if (in_ > 0.0 && hit < 1.0) {
					float a = asin(clamp(side / max(0.05, cone.x * clamp(1.0 - high / cone.y, 0.08, 1.0)), 0.0, 1.0));
					float rake_ = 0.90 + 0.10 * sin(a * 46.0) * (1.0 - smoothstep(0.004, 0.02, pw));
					vec3 q = white * 1.12 * (0.36 + 0.64 * cos(a)) * rake_ * (0.93 + 0.12 * gn(vec2(a * 9.0, high * 14.0) + float(i)));
					q = mix(q, vec3(0.205, 0.215, 0.235), 1.0 - exp(-max(0.0, away - 7.0) / 44.0));
					hc += q * in_ * (1.0 - hit);
					hit += in_ * (1.0 - hit);
				}
			}
			f = f * (1.0 - hit) + hc;
			vec3 b = star.xyz - vec3(at.x, 0.0, at.z);
			float on_floor = normalize(b).y * pow(length(b), -1.4) * pow(max(0.0, 1.0 - pow(length(b) / star.w, 4.0)), 2.0);
			c = mix(c, f * clamp(on_floor / max(1e-5, on_wall), 0.55, 1.6), below);
		}
		c *= 1.0 + 0.10 * gn(vec2((at.x + at.z) * 1.1, at.y * 23.0));      // (a wide brush, drawn level)
		vec3 n = texture(nrm, UV / 1.7).xyz * 2.0 - 1.0;
		NORMAL_MAP = normalize(vec3(n.xy * 0.10, 1.0)) * 0.5 + 0.5;
		ALBEDO = c;
		SPECULAR = 0.03;
		ROUGHNESS = 1.0;
	} else {
		vec2 q = vec2(UV.x, -UV.y);
		float px = max(length(dFdx(q)), length(dFdy(q)));
		float close = 1.0 - smoothstep(0.003, 0.014, px);
		float t = dot(texture(alb, q / tile + seed * 0.37).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
		vec3 n = texture(nrm, q / tile + seed * 0.37).xyz * 2.0 - 1.0;
		vec3 c = mix(grey, white, 0.80 + 0.14 * gn(q * 2.1 + seed * 5.0)) * mix(1.0, t, 0.5);
		if (mode == 2) {
			// a line for every summer, and no two summers alike
			float y = (q.y + 0.016 * gn(vec2(q.x * 2.1, q.y * 2.0) + seed * 9.0)) * 15.0 + seed * 13.7;
			float i = floor(y), f = y - i;
			vec2 r = h2(vec2(i, seed + 2.0)) * 0.5 + 0.5;
			float thick = mix(0.10, 0.42, r.x * r.x) + px * 7.0;
			float line = (1.0 - smoothstep(thick * 0.15, thick, abs(f - mix(0.35, 0.65, r.y)))) * mix(0.10, 1.0, r.y * r.y) * (0.65 + 0.7 * gn(q * vec2(2.3, 6.0) + seed));
			c = mix(c, mix(grey, mud, 0.55) * mix(1.0, 1.4, r.x) * mix(1.0, t, 0.4), clamp(line, 0.0, 1.0) * 0.40);
			c *= 1.0 - 0.16 * smoothstep(0.05, 0.45, gn(q * vec2(3.3, 4.6) + seed * 21.0));      // (where it is clear one looks into it)
			NORMAL_MAP = normalize(vec3(n.xy * 0.75, 1.0)) * 0.5 + 0.5;
		} else {
			float a = q.x / cone.x;
			float g = a * 62.0 + 1.2 * gn(vec2(a * 9.0, q.y * 2.0));
			float w = close * smoothstep(0.06, 0.30, 1.21 - q.y);
			c *= 1.0 - 0.10 * w * (0.5 + 0.5 * cos(g));
			NORMAL_MAP = normalize(vec3(n.x * 0.55 + 0.42 * sin(g) * w, n.y * 0.55, 1.0)) * 0.5 + 0.5;
		}
		NORMAL_MAP_DEPTH = 1.0;
		ALBEDO = c;
		SPECULAR = 0.22;
		ROUGHNESS = 0.84;
	}
}
