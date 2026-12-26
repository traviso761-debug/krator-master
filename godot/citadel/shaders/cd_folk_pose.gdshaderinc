// HOW SOMEBODY STANDS: the corners of a figure moved to where its skeleton and the net its skirts hang by are now (cd_folk.gdshader draws them, cd_hl_fill and
// cd_hl_line its outline). `moves`: a row a moment, 22 joints of two texels, then the net of 16 x 10 knots. now: the row one is at, the row one comes from, how
// much of that is left, who
uniform sampler2D moves : filter_nearest, repeat_disable;
uniform vec3 bind[22];

vec3 turn(vec4 q, vec3 v) {
	return v + 2.0 * cross(q.xyz, cross(q.xyz, v) + q.w * v);
}

void joint(int j, float row, out vec4 q, out vec3 o) {
	int r = int(row);
	float f = row - float(r);
	q = normalize(mix(texelFetch(moves, ivec2(j * 2, r), 0), texelFetch(moves, ivec2(j * 2, r + 1), 0), f));
	o = mix(texelFetch(moves, ivec2(j * 2 + 1, r), 0).xyz, texelFetch(moves, ivec2(j * 2 + 1, r + 1), 0).xyz, f);
}

vec4 even(float f) {
	float g = 1.0 - f;
	return vec4(g * g * g, 3.0 * f * f * f - 6.0 * f * f + 4.0, -3.0 * f * f * f + 3.0 * f * f + 3.0 * f + 1.0, f * f * f) / 6.0;
}

vec4 slope(float f) {
	float g = 1.0 - f;
	return vec4(-g * g, 3.0 * f * f - 4.0 * f, -3.0 * f * f + 2.0 * f + 1.0, f * f) * 0.5;
}

vec3 knot(int x, float row) {
	int r = int(row);
	return mix(texelFetch(moves, ivec2(x, r), 0).xyz, texelFetch(moves, ivec2(x, r + 1), 0).xyz, row - float(r));
}

void posed(inout vec3 at, inout vec3 nm, vec4 now, vec4 c0, vec4 c1, vec4 c2, vec4 c3) {
	ivec4 b = ivec4(c0 * 255.0 + 0.5);
	vec3 p = vec3(0.0);
	vec3 n = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		if (c1[i] < 0.002) {
			continue;
		}
		vec4 q;
		vec3 o;
		joint(b[i], now.x, q, o);
		if (now.z > 0.0) {
			vec4 q1;
			vec3 o1;
			joint(b[i], now.y, q1, o1);
			q = normalize(mix(q, dot(q, q1) < 0.0 ? -q1 : q1, now.z));
			o = mix(o, o1, now.z);
		}
		p += (turn(q, at - bind[b[i]]) + o) * c1[i];
		n += turn(q, nm) * c1[i];
	}
	float k = c2.z;
	if (k > 0.0) {
		float iu = floor(c2.x);
		float iv = clamp(floor(c2.y), 0.0, 6.0);
		vec4 bu = even(c2.x - iu);
		vec4 du = slope(c2.x - iu);
		vec4 bv = even(c2.y - iv);
		vec4 dv = slope(c2.y - iv);
		vec3 c = vec3(0.0);
		vec3 u = vec3(0.0);
		vec3 v = vec3(0.0);
		for (int j = 0; j < 4; j++) {
			for (int i = 0; i < 4; i++) {
				int x = 44 + (int(iv) + j) * 16 + ((int(iu) + i + 15) & 15);
				vec3 g = knot(x, now.x);
				if (now.z > 0.0) {
					g = mix(g, knot(x, now.y), now.z);
				}
				c += g * (bv[j] * bu[i]);
				u += g * (bv[j] * du[i]);
				v += g * (dv[j] * bu[i]);
			}
		}
		vec3 f = normalize(cross(v, u));
		vec3 a = normalize(u);
		vec3 d = cross(f, a);
		vec3 m = vec3(c2.w, c3.w, 1.0 - abs(c2.w) - abs(c3.w));
		if (m.z < 0.0) {
			m.xy = (1.0 - abs(m.yx)) * vec2(m.x >= 0.0 ? 1.0 : -1.0, m.y >= 0.0 ? 1.0 : -1.0);
		}
		m = normalize(m);
		p = mix(p, c + a * c3.x + d * c3.y + f * c3.z, k);
		n = mix(n, a * m.x + d * m.y + f * m.z, k);
	}
	at = p + vec3(0.0, 1.0, 0.0);
	nm = normalize(n + vec3(0.0, 1e-5, 0.0));      // (a normal of no length would be a hole in the picture, and the glow makes a sun of a hole)
}
