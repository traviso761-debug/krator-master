shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// LAKE MUSSELS, set into wet lime like the scales of a fish with their good side outwards (cd_fore.gd `_porch`): each a dish as long as a hand, thin and dark at its lip, and in it a
// silver that is no colour until one moves. One in nine is violet all through. UV in metres, v = -height.
uniform vec2 cell = vec2(0.112, 0.070);      // from one to the next, and from row to row
uniform float dish = 0.62;                   // how hollow they are
uniform vec3 lime = vec3(0.30, 0.29, 0.26);

vec3 h3(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yxz + 33.33); return fract((a.xxy + a.yzz) * a.zyx); }
vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}

void fragment() {
	vec2 q = vec2(UV.x, -UV.y);                 // metres: along the wall, up it
	float px = max(length(dFdx(q)), length(dFdy(q)));
	float fine = 1.0 - smoothstep(0.004, 0.030, px);
	float r0 = floor(q.y / cell.y);
	vec2 id = vec2(-1.0);
	vec2 p = vec2(0.0);                          // where in the shell: -1..1 across, 0 at its lip below .. 1 at its hinge above
	float d = -1.0;                              // metres in from its rim
	for (int j = 1; j >= -2; j--) {             // (the upper row lies over the lower one: the one highest up that covers the point is seen)
		float r = r0 + float(j) + 1.0;
		float o = 0.5 * mod(r, 2.0);
		for (int s = 0; s < 2; s++) {
			float c = floor(q.x / cell.x + o - 0.5) + float(s);
			vec3 h = h3(vec2(c, r) + 5.0);
			vec2 at = vec2((c + 0.5 - o + (h.x - 0.5) * 0.16) * cell.x, (r + (h.y - 0.5) * 0.22) * cell.y);
			vec2 e = q - at;                        // from the middle of its round end
			float a = (h.z - 0.5) * 0.42;
			e = vec2(e.x * cos(a) - e.y * sin(a), e.x * sin(a) + e.y * cos(a));
			float wide = 0.066 * (0.92 + 0.14 * h.y);
			float low = 0.060 * (0.92 + 0.14 * h.x);
			float long_ = 0.115;
			float k = e.y < 0.0 ? e.y / low : e.y / long_;
			float lop = e.x + 0.012 * k * k;             // (its hinge is not in the middle)
			float rr = length(vec2(lop / wide, k));
			if (d < 0.0 && rr < 1.0) {
				id = vec2(c, r);
				p = vec2(lop / wide, k);
				d = (1.0 - rr) * 0.060;
			}
		}
		if (d >= 0.0) { break; }
	}
	vec3 h = h3(id + 41.0);
	float there = step(0.0, d) * step(0.022, h.z);      // (a few have come off; one sees where they were)
	float print_ = step(0.0, d) * (1.0 - there);
	// the dish, and the lines it grew by, a year to a line, round the hinge
	float grow = length(vec2(p.x * 0.80, p.y - 0.75));
	float years = grow * 21.0 + 1.2 * gn(p * 1.7 + id);
	float ring = 0.5 + 0.5 * cos(6.2831853 * years);
	float ringk = clamp(1.0 - fwidth(years) * 1.4, 0.0, 1.0);
	vec2 tilt = p * vec2(1.0, 0.85) * dish * there * mix(0.55, 1.0, fine) + vec2(gn(q * 60.0), gn(q * 60.0 + 9.0)) * 0.10 * there * fine;
	tilt += normalize(p + vec2(1e-4, -0.75)) * sin(6.2831853 * years) * 0.05 * ringk * there;
	vec3 n = normalize(vec3(tilt * vec2(1.0, 1.0), 1.0));
	vec3 vn = normalize(TANGENT * n.x * 1.0 + BINORMAL * -n.y + NORMAL * n.z);
	float f = clamp(dot(vn, normalize(VIEW)), 0.0, 1.0);
	// what is in it
	float ph = f * 1.9 + grow * 0.75 + h.x * 0.35 + 0.22 * gn(p * 2.3 + id * 3.0) + 0.05 * ring * ringk;
	vec3 sheen = 0.5 + 0.5 * cos(6.2831853 * (ph + vec3(0.00, 0.30, 0.58)));
	float gray = dot(sheen, vec3(0.3, 0.5, 0.2));
	sheen = mix(vec3(gray), sheen, 0.66);
	vec3 silver = vec3(0.70, 0.69, 0.66);
	float vio = step(0.888, h.y);
	silver = mix(silver, vec3(0.42, 0.24, 0.46), vio);
	silver = mix(silver, vec3(0.72, 0.52, 0.40), step(0.80, h.x) * (1.0 - vio) * 0.55);      // (and some are the colour of salmon towards the hinge)
	vec3 c = silver * (0.50 + 0.66 * sheen) * (0.90 + 0.14 * h.z);
	c *= mix(1.0, 0.94 + 0.10 * ring, ringk);
	float lipw = 0.0034 + 0.0016 * h.x;
	float lip = 1.0 - smoothstep(lipw - px * 0.7, lipw + 0.0012 + px, d);
	c = mix(c, vec3(0.040, 0.032, 0.022), lip * 0.92);
	// the shadow the one above throws into it
	c *= mix(1.0, 0.55, smoothstep(0.35, 0.95, p.y) * there);
	float grit = 0.5 + 0.5 * gn(q * 190.0);
	vec3 bed = lime * (0.80 + 0.30 * grit) * (0.85 + 0.25 * gn(q * 7.0));
	bed *= 1.0 - 0.35 * print_ * (1.0 - smoothstep(0.0, 0.02, d));
	ALBEDO = mix(bed, c, there);
	NORMAL = mix(NORMAL, vn, there);
	METALLIC = 0.30 * there * (1.0 - lip);
	ROUGHNESS = mix(0.92, mix(0.24, 0.55, lip), there);
	SPECULAR = mix(0.2, 0.6, there);
}
