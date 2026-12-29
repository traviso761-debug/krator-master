shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE FACES OF THE CLOCKS (ls_z_hours.gd). Every one is a day long, noon on top, and is read to the left: seen from this house the sun goes round by the north, from the right hand to
// the left, and so does the shadow of a stick; whoever made the first of them had only that to go by.
// UV.x: which face (its whole part) and how far across; UV.y down it, 0..1 over a square round the disc. Of each face:
//   kind  x how many marks (0: none)  y what it is: 0 white enamel, 1 brass, 2 black, 3 bone, 4 red lacquer, 5 paper   z how unequal its hours are   w a figure at every so many marks (0: none)
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D digits : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 kind[16];

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

float digit_at(int id, vec2 q, vec2 gx, vec2 gy) {
	if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) { return 0.0; }
	vec2 k = vec2(320.0, 128.0);
	vec2 at = (vec2(float(id % 5), float(id / 5)) * 64.0 + 6.0 + q * 52.0) / k;
	return textureGrad(digits, at, gx * 52.0 / k, gy * 52.0 / k).r;
}

// an hour is as long as it was for whoever made the clock
float warp(float t, float z) { return t + z * (sin(t * 0.2617994 + 0.6) * 1.9 + sin(t * 0.5235988 - 1.2) * 0.9); }

void fragment() {
	float id = floor(UV.x + 1e-4);
	vec2 p = (vec2(UV.x - id, UV.y) - 0.5) * vec2(2.0, -2.0);      // (its edge at 1; y up)
	vec2 gx = dFdx(vec2(UV.x, -UV.y)) * 2.0;
	vec2 gy = dFdy(vec2(UV.x, -UV.y)) * 2.0;
	float px = max(length(gx), length(gy));
	vec4 k = kind[int(clamp(id, 0.0, 15.0))];
	float r = length(p);
	float t = atan(-p.x, p.y) / 6.2831853 * 24.0;                  // hours from noon, to the left
	float n = max(k.x, 1.0);
	float each = 24.0 / n;
	float tw = warp(t, k.z);
	float i = floor(tw / each + 0.5);
	float slope = 1.0 + k.z * (cos(t * 0.2617994 + 0.6) * 0.497 + cos(t * 0.5235988 - 1.2) * 0.471);
	float off = abs(tw / each - i) * each / max(slope, 0.25) / 24.0 * 6.2831853 * r;      // how far from the nearest mark
	int q = int(k.y);
	vec3 base = q == 0 ? vec3(0.72, 0.69, 0.61) : q == 1 ? vec3(0.60, 0.42, 0.17) : q == 2 ? vec3(0.018, 0.016, 0.015) : q == 3 ? vec3(0.58, 0.49, 0.34) : q == 4 ? vec3(0.20, 0.022, 0.014) : vec3(0.60, 0.52, 0.38);
	vec3 mark = q == 2 || q == 4 ? vec3(0.76, 0.52, 0.20) : vec3(0.030, 0.022, 0.018);
	float metal = q == 1 ? 0.95 : 0.0;
	float gild = q == 2 || q == 4 ? 1.0 : 0.0;
	vec3 tx = texture(alb, p * 0.31 + id * 0.37).rgb;
	float l = dot(tx, vec3(0.3333));
	vec3 c = base * mix(0.78, 1.10, l);
	float m = 0.0;
	if (k.x > 0.5) {
		float big = mod(i + n, max(1.0, n / 8.0)) < 0.5 ? 1.0 : 0.0;
		float w = mix(0.0065, 0.015, big);
		m = (1.0 - smoothstep(w, w + px, off)) * smoothstep(mix(0.885, 0.845, big) - px, mix(0.885, 0.845, big), r) * (1.0 - smoothstep(0.945, 0.945 + px, r));
		for (float a = 0.0; a < 2.0; a += 1.0) {      // two rings round the marks
			m = max(m, 1.0 - smoothstep(0.0035, 0.0035 + px, abs(r - mix(0.955, 0.835, a))));
		}
		if (k.w > 0.5) {
			float s = floor(tw / (each * k.w) + 0.5) * each * k.w;      // the figure nearest to here, and the place it stands at
			float at = s;
			for (int z = 0; z < 5; z++) { at -= (warp(at, k.z) - s) * 0.8; }
			float an = at / 24.0 * 6.2831853;
			float H = 0.21;
			vec2 v = (p - vec2(-sin(an), cos(an)) * 0.665) / H;
			float hour = mod(s + 12.0 + 48.0, 24.0);
			float te = floor(hour / 10.0);
			float on = mod(hour, 10.0);
			vec2 g0 = gx / H;
			vec2 g1 = gy / H;
			vec2 f = vec2(v.x, -v.y) + 0.5;
			g0.y = -g0.y;
			g1.y = -g1.y;
			if (te > 0.0) {
				m = max(m, digit_at(int(te), f + vec2(0.40, 0.0), g0, g1));
				m = max(m, digit_at(int(on), f - vec2(0.40, 0.0), g0, g1));
			} else {
				m = max(m, digit_at(int(on), f, g0, g1));
			}
		}
	}
	// where the hands turn it is darker, and where fingers have pushed them it is bright
	c *= mix(0.80, 1.0, smoothstep(0.0, 0.16, r));
	c *= mix(0.72, 1.0, smoothstep(1.0, 0.90, r));
	c = mix(c, mark, clamp(m, 0.0, 1.0) * 0.94);
	ALBEDO = c;
	METALLIC = mix(metal, gild, clamp(m, 0.0, 1.0));
	ROUGHNESS = mix(q == 0 ? 0.24 : q == 2 || q == 4 ? 0.22 : q == 1 ? 0.34 : 0.55, 0.34, clamp(m, 0.0, 1.0) * gild);
	SPECULAR = 0.45;
}
