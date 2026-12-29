shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHO LIVES WHERE (ls_z_stacks.gd, the vault of the Peoples). A map on lime plaster, over a ring sixteen metres out: coasts, seas ruled the way an engraver rules them, hills as
// rows of little strokes, towns as rings, and the borders in seven inks, each hand's a little off the last one's, none of them rubbed out. The newest is red.
// Drawn from where a point lies in the zone (metres, from the shaft's middle), so it goes round without a seam.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 land = vec3(0.60, 0.47, 0.30);
uniform vec3 sea = vec3(0.46, 0.44, 0.34);
uniform vec3 ink = vec3(0.075, 0.045, 0.030);
uniform float smoke = 0.35;                      // eight hundred years of lamps
varying vec3 lp;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec2 h2(vec2 p) { return vec2(h1(p), h1(p + 57.3)); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float s = 0.0; float a = 0.5; for (int i = 0; i < 5; i++) { s += a * vn(p); p = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p * 2.03 + 3.1; a *= 0.5; } return s; }

float line(float d, float w, float px) { return clamp((w - abs(d)) / px + 0.5, 0.0, 1.0); }

void vertex() { lp = VERTEX; }

void fragment() {
	vec2 p = lp.xz;
	float r = length(p);
	float px = max(length(vec2(dFdx(p.x), dFdy(p.x))), length(vec2(dFdx(p.y), dFdy(p.y)))) + 1e-5;
	vec2 tp = vec2(atan(p.y, p.x) * 10.0, r) / 2.4;
	vec3 pl = textureGrad(alb, tp, dFdx(p) / 2.4, dFdy(p) / 2.4).rgb;
	float lum = dot(pl, vec3(0.2126, 0.7152, 0.0722));
	vec2 warp = vec2(fbm(p * 0.35 + 4.0), fbm(p * 0.35 + 19.0)) - 0.5;
	float e = fbm(p * 0.17 + warp * 0.9 + 7.3) - 0.485 + 0.10 * sin(atan(p.y, p.x) * 3.0 + 0.6);
	float g = max(length(vec2(dFdx(e), dFdy(e))), 1e-6);
	float dist = e / g * px;                              // metres from the shore, near it
	float is = smoothstep(-px, px, dist);
	vec3 c = mix(sea, land, is);
	// the sea's ruling: lines that follow the shore, closer the nearer
	float ds = max(-dist, 0.0);
	float rule = 0.0;
	for (int i = 1; i < 6; i++) { float at = 0.05 * float(i) + 0.012 * float(i * i); rule += line(ds - at, 0.0045, px) * (1.0 - 0.15 * float(i)); }
	c = mix(c, ink, rule * (1.0 - is) * 0.55);
	c = mix(c, vec3(0.30, 0.33, 0.27), (1.0 - is) * 0.35 * smoothstep(0.6, 0.0, ds));
	c = mix(c, ink, line(dist, 0.011, px) * 0.85);
	// hills: short strokes, in rows, where it is high
	vec2 hq = p / 0.34;
	vec2 hi = floor(hq);
	vec2 hf = (fract(hq) - 0.5) - (h2(hi) - 0.5) * 0.45;
	float high = smoothstep(0.09, 0.16, e);
	vec2 o = normalize(p);
	vec2 hl = vec2(dot(hf, vec2(-o.y, o.x)), dot(hf, o)) * 0.34;
	float peak = line(hl.y + abs(hl.x) * 1.1 - 0.05, 0.0055, px) * step(abs(hl.x), 0.075) * step(-0.06, hl.y);
	peak += line(hl.x - 0.03 + hl.y * 0.3, 0.003, px) * step(abs(hl.y + 0.005), 0.03) * 0.7;
	c = mix(c, ink, clamp(peak, 0.0, 1.0) * high * 0.7);
	// the peoples: cells about eighty places, washed each in its own thin colour; and seven surveys of where they end
	vec2 cp = p * 0.31;
	vec2 ci = floor(cp);
	for (int hand = 0; hand < 7; hand++) {
		float f = float(hand);
		float d1 = 9.0; float d2 = 9.0; vec2 who = vec2(0.0);
		vec2 q = cp + (vec2(fbm(p * 0.8 + 31.0 + f * 0.07), fbm(p * 0.8 + 47.0 + f * 0.07)) - 0.5) * 0.55;
		for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
			vec2 k = ci + vec2(float(x), float(y));
			vec2 s = k + 0.5 + (h2(k) - 0.5) * 0.8 + (h2(k + 11.0 * (f + 1.0)) - 0.5) * 0.20;
			float d = distance(q, s);
			if (d < d1) { d2 = d1; d1 = d; who = k; } else if (d < d2) { d2 = d; }
		}
		if (hand == 6) {
			vec3 tint = 0.5 + 0.5 * cos(6.2831 * (h1(who + 3.0) + vec3(0.0, 0.30, 0.62)));
			c = mix(c, c * mix(vec3(1.0), tint * vec3(1.25, 1.1, 0.8), 0.42), is);
		}
		float b = (d2 - d1) / 0.31;
		float al = dot(p, vec2(0.83, 0.55)) * 7.0 + f;
		float dash = hand == 6 ? 1.0 : smoothstep(0.30, 0.36, fract(al * (0.5 + 0.17 * f)));
		vec3 own = hand == 6 ? vec3(0.42, 0.035, 0.022) : mix(vec3(0.34, 0.23, 0.13), vec3(0.10, 0.07, 0.055), f / 6.0);
		float here = hand == 6 ? 1.0 : step(0.35, h1(who + f * 3.0));
		c = mix(c, own, line(b, hand == 6 ? 0.016 : 0.009, px * 1.4) * dash * here * is * (0.35 + 0.09 * f));
	}
	// towns, and what they are called; a name begins at its ring and goes the way the ring of the vault goes
	vec2 tq = p / 1.15;
	vec2 ti = floor(tq);
	vec2 tc = (ti + 0.5 + (h2(ti + 5.0) - 0.5) * 0.6) * 1.15;
	if (fbm(tc * 0.17 + (vec2(fbm(tc * 0.35 + 4.0), fbm(tc * 0.35 + 19.0)) - 0.5) * 0.9 + 7.3) - 0.485 + 0.10 * sin(atan(tc.y, tc.x) * 3.0 + 0.6) > 0.02 && h1(ti + 1.0) > 0.30) {
		vec2 d = p - tc;
		float ld = length(d);
		c = mix(c, ink, line(ld - 0.040, 0.008, px));
		c = mix(c, vec3(0.42, 0.035, 0.022), clamp((0.016 - ld) / px + 0.5, 0.0, 1.0));
		vec2 to = normalize(tc);
		vec2 nl = vec2(dot(d, vec2(-to.y, to.x)) - 0.075, dot(d, to));
		// (the hand of the house: a line along the top, and everything hangs from it)
		float gw = 0.046;
		float gi = floor(nl.x / gw);
		float n = 3.0 + floor(5.0 * h1(ti + 8.0));
		if (gi >= 0.0 && gi < n) {
			float x = fract(nl.x / gw) * gw - gw * 0.5;
			float a1 = h1(vec2(gi, 1.0) + ti * 3.3);
			float a2 = h1(vec2(gi, 2.0) + ti * 3.3);
			float y = 0.026 - nl.y;                                     // down from the line
			float st = line(y, 0.0042, px);
			float drop = 0.030 + 0.030 * a1;
			st = max(st, line(x + 0.008 - 0.10 * y * (a2 - 0.5), 0.0036, px) * step(0.0, y) * step(y, drop));
			vec2 cq = vec2(x - 0.007, y - 0.020 - 0.010 * a2);
			float cr = 0.010 + 0.003 * a1;
			float cd = length(cq) - cr;
			st = max(st, line(cd, 0.0032, px) * step(a1 > 0.5 ? -cq.x : cq.y, 0.003));
			st = max(st, a2 > 0.66 ? line(length(vec2(x, y + 0.013)) - 0.002, 0.0032, px) : 0.0);
			c = mix(c, ink, clamp(st, 0.0, 1.0) * 0.9);
		}
	}
	// roads: from the wheel, eight ways
	float an = atan(p.y, p.x) / 6.2831853 * 8.0;
	float sp = (fract(an + 0.5) - 0.5) / 8.0 * 6.2831853 * r;
	c = mix(c, vec3(0.40, 0.25, 0.10), line(sp, 0.004, px) * 0.45);
	// the plaster under it, the lamps' smoke over it, and where it has been mended
	c *= clamp(lum / 0.45, 0.6, 1.4);
	float old = fbm(p * 0.9 + 60.0);
	c = mix(c, vec3(0.50, 0.42, 0.30) * clamp(lum / 0.45, 0.6, 1.4), smoothstep(0.66, 0.70, old) * 0.9);
	c *= mix(1.0, 0.45 + 0.55 * smoothstep(0.25, 0.75, fbm(p * 0.5 + 80.0)), smoke);
	float hub = smoothstep(9.0, 5.3, r) + smoothstep(13.2, 16.0, r);
	c *= 1.0 - 0.25 * hub;
	vec3 tn = textureGrad(nrm, tp, dFdx(p) / 2.4, dFdy(p) / 2.4).xyz * 2.0 - 1.0;
	NORMAL = normalize(NORMAL + TANGENT * tn.x * 0.35 + BINORMAL * tn.y * 0.35);
	ALBEDO = c;
	ROUGHNESS = 0.88;
	SPECULAR = 0.22;
}
