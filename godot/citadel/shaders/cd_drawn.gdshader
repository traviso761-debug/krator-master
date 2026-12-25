shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// THE HALL THE VIZIER HAD DRAWN INSTEAD OF BUILT. Ink on lime, over walls, floor and ceiling at once, laid out from one place (`eye`, an iron stud in the floor):
// from there it stands upright and runs on for ever, from anywhere else it is a drawing. Every point of the plaster is looked at from `eye`; what would be seen
// through it is a hall of columns with arches between them both ways, and that is what is drawn there, with lines that swell where it is dark, as engravers do.
// VERTEX is in the room's (the zone's) axes; the hall runs along +x from the eye.
uniform vec3 eye = vec3(-16.9, 1.65, -29.0);
uniform vec3 ink : source_color = vec3(0.075, 0.068, 0.082);
uniform vec3 paper : source_color = vec3(0.835, 0.805, 0.735);
uniform float cell = 6.0;              // from column to column
uniform float spring = 6.2;            // where the arches begin
uniform float high = 10.6;             // the ceiling
uniform vec3 red : source_color = vec3(0.46, 0.17, 0.115);      // the chalk its lines were snapped with
uniform vec3 day = vec3(0.0);           // the light behind it, where it is on oiled linen and not on plaster
varying vec3 p;

float h1(vec2 q0) { vec3 q = fract(vec3(q0.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 q) { vec2 i = floor(q); vec2 f = fract(q); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void vertex() { p = VERTEX; }

// a line: d how far from it, h half its width, a one pixel (all as angles from the eye)
float ln(float d, float h, float a) { float w = max(h, a * 0.6); return (1.0 - smoothstep(w - a * 0.6, w + a * 0.6, abs(d))) * min(1.0, h / (a * 0.6)); }
// lines side by side, as thick as the tone asks: c the coordinate in metres, t how far away it is
float burin(float c, float t, float tone, float a, float gap) {
	float l = log2(max(t, 0.5)), n = floor(l), g = gap * exp2(n), k = c / g;
	float even = abs(fract(k * 0.5) - 0.5) * 2.0;           // (every second line goes, as they crowd)
	float odd = abs(fract(k * 0.5 + 0.5) - 0.5) * 2.0;
	float w = a * t / g * 1.2;
	float f = l - n;
	float x = 1.0 - smoothstep(-w, w, (1.0 - even) - tone * 0.5 * (1.0 + f));
	float y = 1.0 - smoothstep(-w, w, (1.0 - odd) - tone * 0.5 * (1.0 - f * 0.999));
	return clamp(max(x, y * step(0.02, 1.0 - f)) * step(0.02, tone), 0.0, 1.0);
}
// before there was ink there were strings: rubbed with red chalk, drawn tight over the wet lime and let go. The one at the height of the eye goes all the way round; the
// others start from the feet and the heads of the columns and meet where the hall ends. q: across and up at one metre from the eye, a: a pixel
float snapped(vec2 q, float a, vec3 w) {
	float d = abs(q.y);
	float k = 0.0;
	const vec2 F[6] = vec2[](vec2(3.0, -1.65), vec2(3.0, 4.55), vec2(3.0, 8.95), vec2(9.0, -1.65), vec2(9.0, 4.55), vec2(0.0, 8.95));
	float n = 1e3;
	for (int i = 0; i < 6; i++) {
		if (q.x > 8.5) { break; }
		vec2 e = normalize(F[i]);
		vec2 g = vec2(abs(q.x), q.y);
		n = min(n, dot(g, e) > 0.0 ? abs(g.x * e.y - g.y * e.x) : 1e3);
	}
	float dust = smoothstep(-0.35, 0.75, vn(vec2(w.x + w.z, w.y) * 26.0) + 0.7 * vn(vec2(w.x - w.z, w.y) * 3.1) - 0.85);
	k = max(ln(d, 0.0011, a) * 0.95, ln(n, 0.0008, a) * 0.60);
	return k * mix(0.35, 1.0, dust);
}
float arch(float u) { float w = cell * 0.5 - 0.36; float c = 1.15, r = w + c; float q = abs(u) + c; return q < r ? spring + sqrt(r * r - q * q) : spring; }

void fragment() {
	vec3 v = p - eye;
	float D = length(v);
	vec3 d = v / D;
	float a = max(length(fwidth(v / D)) * 0.62, 0.0002);      // (one pixel, as an angle from the nail: floor and ceiling are drawn as sharply as the walls)
	d = normalize(d + 0.0016 * (vec3(vn(p.zy * 5.0), vn(p.xz * 5.0 + 9.0), vn(p.xy * 5.0 + 17.0)) - 0.5));      // (a hand drew it)
	d += vec3(1e-5, 1e-5, 1e-5);
	vec3 o = vec3(0.0, 1.65, 0.0);
	float H = cell * 0.5;
	vec2 c = vec2(0.0);
	float i0 = 0.0, tone = 0.0, thick = 0.0013;
	float t = 1e4;
	int hit = 0;
	vec3 N = vec3(0.0, 1.0, 0.0);
	vec2 uv = vec2(0.0);
	float col = 0.0;                                         // the column's own number
	vec2 axis = vec2(0.0);
	float edge = 0.0;                                        // ink on what one sees through
	for (int i = 0; i < 26; i++) {
		vec2 q = c + sign(d.xz) * H;
		float tx = (q.x - o.x) / d.x, tz = (q.y - o.z) / d.z;
		float t1 = min(tx, tz);
		// the columns at this room's four corners: a foot, a shaft, a head
		float best = 1e4;
		for (int k = 0; k < 4; k++) {
			vec2 m = c + vec2((k & 1) == 0 ? -H : H, k < 2 ? -H : H);
			vec2 e = o.xz - m;
			float A = dot(d.xz, d.xz), B = dot(e, d.xz), ee = dot(e, e);
			float off = B * B - A * (ee - 0.62 * 0.62);
			if (off < 0.0) { continue; }
			for (int s = 0; s < 3; s++) {
				float R = s == 0 ? 0.36 : (s == 1 ? 0.54 : 0.60);
				float disc = B * B - A * (ee - R * R);
				if (disc < 0.0) { continue; }
				float th = (-B - sqrt(disc)) / A;
				float y = o.y + d.y * th;
				bool ok = s == 0 ? (y > 0.0 && y < spring) : (s == 1 ? (y > 0.0 && y < 0.62) : (y > spring - 0.95 && y < spring));
				if (th > 0.05 && ok && th < best) {
					best = th;
					axis = m;
					float bb = sqrt(max(ee - B * B / A, 0.0));      // how near its middle
					uv = vec2(bb, y);
					N = normalize(vec3(o.x + d.x * th - m.x, 0.0, o.z + d.z * th - m.y));
					col = float(s);
				}
			}
		}
		if (best < t1 + 0.7 && best < 1e3) { t = best; hit = 1; break; }
		if (d.y < 0.0 && -o.y / d.y < t1) { t = -o.y / d.y; hit = 2; break; }
		if (d.y > 0.0 && (high - o.y) / d.y < t1) { t = (high - o.y) / d.y; hit = 3; break; }
		// the arch it goes out by; it is half a metre thick
		bool ax = tx < tz;
		float s0 = 0.24 / abs(ax ? d.x : d.z);
		vec3 P1 = o + d * (t1 - s0), P2 = o + d * (t1 + s0);
		float u1 = (ax ? P1.z - c.y : P1.x - c.x), u2 = (ax ? P2.z - c.y : P2.x - c.x);
		float y1 = arch(u1), y2 = arch(u2);
		float fade = mix(1.0, 0.45, smoothstep(8.0, 70.0, t1));
		if (P1.y > y1) {
			t = t1 - s0; hit = 4; uv = vec2(u1, P1.y); N = ax ? vec3(-sign(d.x), 0.0, 0.0) : vec3(0.0, 0.0, -sign(d.z));
			edge = max(edge, ln((P1.y - y1) / t, 0.0021 * fade, a));
			break;
		}
		edge = max(edge, ln((P1.y - y1) / t1, 0.0021 * fade, a) * step(spring - 0.2, P1.y));
		if (P2.y > y2) { t = t1 + s0; hit = 5; uv = vec2(u2, P2.y); break; }
		edge = max(edge, ln((P2.y - y2) / t1, 0.0012 * fade, a) * step(spring - 0.2, P2.y));
		c += ax ? vec2(sign(d.x) * cell, 0.0) : vec2(0.0, sign(d.z) * cell);
	}
	vec3 P = o + d * t;
	float far = smoothstep(6.0, 95.0, t);
	float fine = 0.00105 * mix(1.0, 0.5, far), bold = 0.0022 * mix(1.0, 0.45, far);
	vec3 L = normalize(vec3(-0.42, 0.55, -0.72));
	if (hit == 1) {
		float R = col < 0.5 ? 0.36 : (col < 1.5 ? 0.54 : 0.60);
		float lit = dot(N, L);
		tone = clamp(0.50 - 0.75 * lit, 0.0, 0.92) * mix(1.0, 0.35, far);
		float tc = length(vec3(axis.x, 0.0, axis.y) - vec3(o.x, 0.0, o.z));
		float ang = atan(N.z, N.x);
		i0 = burin(uv.y + 0.10 * cos(ang - atan(d.z, d.x)), tc, tone, a, 0.0068);
		if (tone > 0.45) { i0 = max(i0, burin(ang * R * 0.8 + uv.y * 0.6, tc, (tone - 0.45) * 0.8, a, 0.0080)); }
		i0 = max(i0, ln((R - uv.x) / t, bold, a));                        // its outline
		float l0 = 1e3;                                                   // its rings
		if (col < 0.5) { l0 = min(l0, abs(uv.y - 0.86)); l0 = min(l0, abs(uv.y - spring + 1.25)); l0 = min(l0, abs(uv.y - spring + 1.32)); }
		else if (col < 1.5) { l0 = min(min(abs(uv.y - 0.60), abs(uv.y - 0.44)), abs(uv.y - 0.12)); }
		else { l0 = min(min(abs(uv.y - spring + 0.93), abs(uv.y - spring + 0.62)), min(abs(uv.y - spring + 0.31), abs(uv.y - spring + 0.02))); }
		i0 = max(i0, ln(l0 / t, fine, a));
		if (col > 1.5) {      // the head: three tiers of little arches
			float tier = floor((spring - uv.y) / 0.31), z = fract((spring - uv.y) / 0.31);
			float k = abs(fract(ang / TAU * 14.0 + 0.5 * mod(tier, 2.0)) - 0.5) * 2.0;
			i0 = max(i0, ln((z - 0.20 - 0.72 * k * k) * 0.31 / t, fine, a));
		}
	} else if (hit == 2) {
		vec2 q = P.xz / 1.5 + 0.0;
		vec2 f = abs(fract(q) - 0.5);
		float sq = mod(floor(q.x) + floor(q.y), 2.0);
		vec2 m = P.xz - (round((P.xz - H) / cell) * cell + H);
		float foot = length(m);
		tone = (sq > 0.5 ? 0.46 : 0.0) + 0.55 * exp(-max(foot - 0.54, 0.0) * 2.4);
		vec2 sh = m - vec2(0.42, 0.72) * clamp(dot(m, normalize(vec2(0.42, 0.72))), 0.0, 5.0) / 0.8336 * 0.8336 / length(vec2(0.42, 0.72));
		sh = m - normalize(vec2(0.42, 0.72)) * clamp(dot(m, normalize(vec2(0.42, 0.72))), 0.0, 5.4);
		tone = max(tone, 0.62 * (1.0 - smoothstep(0.34, 0.44, length(sh))));      // (the columns' shadows)
		tone *= mix(1.0, 0.45, far);
		i0 = burin(P.z, t, tone, a / max(-d.y, 0.08), 0.0085);
		float g = 0.70710678;
		vec2 dd = (0.5 - f) * 1.5 / t;
		i0 = max(i0, max(ln(dd.x, fine * 0.8 * abs(d.y) + 0.0002, a * abs(d.y) + 1e-5), ln(dd.y, fine * 0.8, a)));
		i0 = max(i0, ln((foot - 0.54) / t, bold * 0.8, a));
	} else if (hit == 3) {
		vec2 q = P.xz / 1.0;
		vec2 f = abs(fract(q) - 0.5);
		tone = 0.34 + 0.40 * step(0.33, max(f.x, f.y)) * 0.0 + 0.30 * (1.0 - step(max(f.x, f.y), 0.34));
		i0 = burin(P.x, t, tone * mix(1.0, 0.5, far), a / max(d.y, 0.08), 0.0085);
		vec2 dd = (0.5 - f) / t;
		i0 = max(i0, max(ln(dd.x, fine, a), ln(dd.y, fine, a)));
		vec2 e = abs(f - 0.34) / t;
		if (max(f.x, f.y) < 0.36) { i0 = max(i0, ln(min(e.x, e.y), fine * 0.8, a)); }
	} else if (hit == 4) {
		float w = H - 0.36, c1 = 1.15, r = length(vec2(abs(uv.x) + c1, max(uv.y - spring, 0.0)));
		float lit = dot(N, L);
		tone = clamp(0.22 - 0.42 * lit, 0.04, 0.8) * mix(1.0, 0.4, far);
		float ring = r - (w + c1);
		float an = atan(max(uv.y - spring, 0.0), abs(uv.x) + c1);
		float st = floor(an / 0.118);
		if (ring < 0.62) {
			i0 = max(ln((fract(an / 0.118) > 0.5 ? 1.0 - fract(an / 0.118) : fract(an / 0.118)) * 0.118 * r / t, fine, a), ln((ring - 0.62) / t, bold * 0.7, a));
			tone = mod(st, 2.0) > 0.5 ? 0.62 * mix(1.0, 0.5, far) : 0.02;
			i0 = max(i0, burin(r, t, tone, a, 0.0070));
		} else {
			i0 = max(burin((uv.x + uv.y) * 0.707, t, tone, a, 0.0080), ln((ring - 0.62) / t, bold * 0.7, a));
			float star = length(vec2(abs(uv.x) - H + 0.62, uv.y - spring - 2.9));
			i0 = max(i0, max(ln((star - 0.40) / t, fine, a), ln((star - 0.33) / t, fine, a)));
			float pa = atan(uv.y - spring - 2.9, abs(uv.x) - H + 0.62);
			i0 = max(i0, ln((star - 0.12 - 0.18 * abs(cos(pa * 4.0))) / t, fine, a));
		}
		i0 = max(i0, ln((uv.y - high + 0.34) / t, fine, a));
	} else if (hit == 5) {
		tone = 0.70 * mix(1.0, 0.45, far);
		i0 = burin(P.x + P.z, t, tone, a, 0.0078);
	} else {      // where it ends there is a hill, and the sun going down behind it
		vec2 q = d.zy / max(d.x, 0.02);
		float sun = length(q - vec2(0.0, 0.035));
		i0 = max(ln(sun - 0.030, bold, a), 0.0);
	}
	i0 = max(i0, edge);
	// the hand presses more here, less there; and the plaster has been lived with
	i0 *= 0.90 + 0.10 * vn(p.xz * 40.0 + p.y * 37.0);
	float m0 = vn(vec2(p.x + p.z, p.y) * 1.3) * 0.5 + vn(vec2(p.x - p.z, p.y) * 5.1) * 0.3 + vn(vec2(p.x + p.z, p.y) * 31.0) * 0.2;
	vec3 ground = paper * (0.93 + 0.10 * m0);
	vec3 c1 = mix(ground, ink, clamp(i0, 0.0, 1.0));
	// the strings' marks; behind the eye only the one at its height
	vec2 q1 = v.x > 0.5 ? v.zy / v.x : vec2(9.0, v.y / max(length(v.xz), 0.5));
	c1 = mix(c1, red * (0.80 + 0.35 * m0), snapped(q1, a * (v.x > 0.5 ? D / v.x : 1.0), p) * 0.62 * (1.0 - 0.6 * i0));
	// plaster that has come down, at the foot of the walls and in the corners first; smoke under the ceiling; and where people walk from door to door the floor is bare
	float up = p.y - (eye.y - 1.65);
	vec2 fq = up <= 0.02 ? p.xz : vec2(p.x + p.z, p.y);
	float fl = vn(fq * 0.9 + 3.0) * 0.55 + vn(fq * 3.7) * 0.30 + vn(fq * 13.0) * 0.15;
	float lost = 0.0;
	if (up > 0.02 && up < 4.97) {
		float brink = fl + 0.20 * exp(-up * 2.2) + 0.05 * smoothstep(4.0, 5.0, up);
		lost = smoothstep(0.795, 0.805, brink);
		c1 = mix(c1 * (1.0 - 0.45 * smoothstep(0.765, 0.795, brink)), vec3(0.150, 0.118, 0.082) * (0.7 + 0.6 * m0), lost);
		c1 *= mix(vec3(1.0), vec3(0.50, 0.44, 0.37), smoothstep(3.7, 5.2, up + 0.5 * fl) * 0.75);
		c1 *= mix(vec3(1.0), vec3(0.62, 0.58, 0.50), exp(-up * 9.0));
	} else if (up <= 0.02) {
		vec2 w = p.xz;
		vec2 a0 = vec2(eye.x - 1.6, eye.z), a1 = vec2(eye.x + 11.4, eye.z), a2 = vec2(eye.x + 4.9, eye.z + 6.4);
		float h1_ = clamp(dot(w - a0, a1 - a0) / dot(a1 - a0, a1 - a0), 0.0, 1.0);
		float d1 = length(w - a0 - (a1 - a0) * h1_);
		vec2 b0 = vec2(eye.x + 1.2, eye.z);
		float h2_ = clamp(dot(w - b0, a2 - b0) / dot(a2 - b0, a2 - b0), 0.0, 1.0);
		float d2 = length(w - b0 - (a2 - b0) * h2_);
		float way = exp(-pow(min(d1, d2 * 1.12) / 0.62, 2.0));
		way = max(way, 0.95 * exp(-dot(w - eye.xz, w - eye.xz) / 0.20));      // (and where everybody stops)
		float worn = clamp(way * (0.70 + 0.75 * fl), 0.0, 1.0);
		c1 = mix(c1, ground * vec3(0.70, 0.665, 0.59) * (0.9 + 0.2 * m0), smoothstep(0.18, 0.72, worn) * 0.88);
		c1 *= 1.0 - 0.18 * smoothstep(0.25, 0.75, fl);
	}
	ALBEDO = c1;
	EMISSION = c1 * day * (0.80 + 0.35 * m0);
	ROUGHNESS = mix(0.92, 0.62, i0);
	SPECULAR = 0.25;
}
