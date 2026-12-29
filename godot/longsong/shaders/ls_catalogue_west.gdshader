shader_type spatial;
render_mode unshaded, fog_disabled, cull_back;
// THE VALLEY'S WEST THROUGH OLD GLASS (ls_z_catalogue.gd, the round window of the Long Reading Hall). It is drawn by the way one looks and not where it hangs, so it stays
// as far off as it is: ridge behind ridge, each paler, terraces falling away under them, and the sun where the house has it. The glass is in quarries: each leans a little
// its own way, so the hills break from pane to pane. UV in metres from the window's middle.
uniform vec3 sun_dir = vec3(-0.9, 0.3, -0.3);
uniform vec3 sun_col : source_color = vec3(1.0, 0.8, 0.5);
uniform float sun_k = 0.0;
uniform float day = 1.0;
uniform float energy = 0.72;
uniform float cell = 0.36;
varying vec3 w;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n1(float x, float s) { float i = floor(x); float f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(h1(vec2(i, s)), h1(vec2(i + 1.0, s)), f); }
float ridge(float a, float s, float f) { return n1(a * f, s) * 0.55 + n1(a * f * 2.7, s + 1.0) * 0.27 + n1(a * f * 6.1, s + 2.0) * 0.12 + n1(a * f * 15.0, s + 3.0) * 0.06; }

void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 g = vec2(UV.x + UV.y, UV.x - UV.y) / cell;
	vec2 id = floor(g);
	vec3 d = normalize(w - CAMERA_POSITION_WORLD);
	vec2 lean = (vec2(h1(id), h1(id + 37.0)) - 0.5);
	float own = h1(id + 5.0);
	float px = max(fwidth(g.x), fwidth(g.y));
	float near = 1.0 - smoothstep(0.2, 0.8, px);
	d = normalize(d + vec3(0.0, lean.y * 0.030, lean.x * 0.040) * near + 0.004 * near * vec3(0.0, sin(UV.x * 21.0 + own * 6.0), sin(UV.y * 17.0 + own * 9.0)));
	float az = atan(d.z, -d.x);
	float al = asin(clamp(d.y, -1.0, 1.0));
	float sd = max(dot(d, normalize(sun_dir)), 0.0);
	float low = 1.0 - smoothstep(0.05, 0.45, sun_dir.y);
	// the sky: pale where it meets the hills, and warm there late in the day
	vec3 zen = mix(vec3(0.20, 0.38, 0.80), vec3(0.24, 0.32, 0.60), low * sun_k);
	vec3 rim = mix(vec3(0.62, 0.76, 0.94), vec3(1.15, 0.74, 0.40), low * sun_k);
	vec3 sky = mix(rim, zen, smoothstep(0.05, 0.60, al));
	float cl = smoothstep(0.52, 0.80, ridge(az * 1.3 + al * 0.6, 40.0, 3.0) * 0.6 + 0.5 * n1(al * 26.0 + az * 2.0, 50.0));
	sky = mix(sky, rim * 1.12, cl * 0.45 * smoothstep(0.0, 0.10, al) * (1.0 - smoothstep(0.25, 0.7, al)));
	vec3 glow = sun_col * sun_k * (1.6 * pow(sd, 12.0) + 5.0 * pow(sd, 160.0) + 26.0 * smoothstep(0.99985, 0.99996, sd));
	vec3 c = sky + glow;
	// four ridges, the farthest first, with snow on two of them; and under the last one the valley, in steps
	float ax = fwidth(al) + 1e-5;
	for (int i = 0; i < 4; i++) {
		float f = float(i);
		float q = az + f * 3.7;
		float fr = 3.2 + 1.3 * f;
		float high = mix(0.17, 0.09, f / 3.0);
		float r0 = ridge(q, f * 7.0, fr);
		float top = mix(0.225, 0.030, f / 3.0) + (r0 - 0.5) * high;
		if (al > top + ax) { continue; }
		// a hillside is what its crest was, carried down askew: spurs, one side of each in the light
		float down = top - al;
		float spur = ridge(q + down * 0.9, f * 7.0 + 0.5, fr * 2.2) - ridge(q + down * 0.9 + 0.012, f * 7.0 + 0.5, fr * 2.2) + 0.6 * (ridge(q - down * 1.6, f * 7.0 + 0.7, fr * 5.0) - ridge(q - down * 1.6 + 0.006, f * 7.0 + 0.7, fr * 5.0));
		float face = smoothstep(-0.030, 0.030, spur);
		vec3 wood = mix(vec3(0.070, 0.092, 0.100), vec3(0.040, 0.066, 0.036), f / 3.0);
		vec3 rock = vec3(0.150, 0.140, 0.135);
		vec3 own_c = mix(wood, rock, smoothstep(0.05, 0.13, al + 0.05 * (r0 - 0.5)) * 0.8);
		vec3 lit = own_c * (0.55 + sun_k * vec3(1.35, 1.10, 0.80) * face);
		if (i < 2) {
			float snow = smoothstep(0.0, 0.03, al - 0.110 + 0.10 * (ridge(q * 2.0 + down, 77.0 + f, 9.0) - 0.5) - 0.02 * face);
			lit = mix(lit, mix(vec3(0.27, 0.36, 0.55), mix(vec3(0.46, 0.55, 0.72), vec3(1.10, 0.98, 0.82), sun_k), face), snow);
		}
		if (i == 3) {      // (terraces: on each a long bright line of water, and some houses)
			float st = al * 70.0 + 1.1 * ridge(az, 91.0, 5.0);
			float w1 = max(ax * 70.0, 0.02);
			float ln = clamp((0.09 - abs(fract(st) - 0.5)) / w1 + 0.5, 0.0, 1.0) * smoothstep(0.42, 0.50, ridge(az * 1.2, floor(st) + 13.0, 2.6));
			lit = mix(lit, rim * 0.62, ln * 0.42);
			vec2 hv = vec2(az * 85.0, al * 85.0);
			lit = mix(lit, vec3(0.52, 0.42, 0.30), step(0.955, h1(floor(hv) + 71.0)) * step(0.55, n1(az * 7.0, 93.0)) * step(length(fract(hv) - 0.5), 0.33) * near);
		}
		float hz = mix(0.46, 0.05, f / 3.0) + 0.22 * smoothstep(0.02, 0.16, down) * (1.0 - f / 3.6);
		vec3 hill = mix(lit, rim * 0.80, clamp(hz, 0.0, 1.0)) + glow * 0.18 * hz;
		c = mix(c, hill, clamp(down / ax + 0.5, 0.0, 1.0));
	}
	c *= mix(0.012, 1.0, day);
	// by night somebody has a light on, over there
	if (day < 0.3 && al < -0.03) {
		vec2 v = vec2(az * 60.0, al * 90.0);
		vec2 vi = floor(v);
		float s = step(0.965, h1(vi + 3.0));
		c += vec3(1.0, 0.55, 0.22) * 0.10 * s * smoothstep(0.22, 0.05, length(fract(v) - 0.5)) * (1.0 - day / 0.3);
	}
	// the glass itself: greenish, dusty at the edges of each pane; and the lead between
	vec2 e = abs(fract(g) - 0.5);
	float r = 0.5 - max(e.x, e.y);
	c *= mix(0.90, vec3(0.80, 0.90, 0.84).g + 0.12 * own, near) * mix(vec3(1.0), vec3(0.93, 1.0, 0.95), 0.7);
	c *= mix(1.0, 0.72 + 0.28 * smoothstep(0.02, 0.16, r), near);
	float lead = clamp((min(r + px * 0.5, 0.013) - max(r - px * 0.5, -0.013)) / px, 0.0, 1.0);
	c *= 1.0 - 0.95 * lead;
	ALBEDO = c * energy;
}
