shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE GLOBE IN THE STUDY (ls_z_abbot.gd): paper in twelve gores over a shell, drawn with a pen and washed. It hangs with the south on top, as this house sees it, and there, where eight
// hundred years of fingers have said "here", there is a hole. The people drawn on it have hats and sticks and beasts; none of them has a face.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean_c = vec3(0.6);
uniform vec2 hole = vec2(-1.082, 0.35);      // how far south, and round (radians)
uniform float hole_r = 0.118;
varying vec3 vd;

float h3(vec3 p) { p = fract(p * 0.1031); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float n3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float land(vec3 d) { return n3(d * 1.7 + 5.0) * 0.50 + n3(d * 3.9 + 11.0) * 0.27 + n3(d * 9.0) * 0.14 + n3(d * 23.0) * 0.06 + n3(d * 61.0) * 0.03; }

void vertex() { vd = VERTEX; }

vec3 at(float la, float lo) { return vec3(cos(la) * cos(lo), sin(la), cos(la) * sin(lo)); }

void fragment() {
	vec3 d = normalize(vd);
	float la = asin(clamp(d.y, -1.0, 1.0));
	float lo = atan(d.z, d.x);
	float w = length(fwidth(d)) + 1e-5;
	vec3 hd = at(hole.x, hole.y);
	float hr = acos(clamp(dot(d, hd), -1.0, 1.0));
	hr += 0.020 * (n3(d * 26.0) - 0.5) + 0.010 * (n3(d * 71.0) - 0.5);
	if (hr < hole_r) { discard; }
	vec2 m = vec2(lo * cos(la), la);
	vec3 pap = texture(alb, vec2(lo * 0.55, la * 0.55)).rgb / mean_c;
	vec3 c = mix(vec3(1.0), pap, 0.6) * vec3(0.60, 0.485, 0.315);
	float rough = 0.52;
	if (!FRONT_FACING) {      // (it was papered inside with what lay about: accounts)
		float row = fract(la * 46.0);
		float word = step(0.38, n3(vec3(floor(la * 46.0) * 3.7, lo * 60.0, 1.0)));
		c *= 0.32;
		c = mix(c, c * 0.35, smoothstep(0.30, 0.38, row) * smoothstep(0.66, 0.58, row) * word * smoothstep(0.03, 0.006, w));
		ALBEDO = c;
		ROUGHNESS = 0.9;
		SPECULAR = 0.2;
		NORMAL = -NORMAL;
	} else {
		float f = land(d);
		float g = length(vec2(dFdx(f), dFdy(f))) + 1e-5;
		float sea = 0.505;
		bool dry = f > sea;
		vec3 ink = vec3(0.060, 0.034, 0.018);
		vec3 wash = dry ? mix(vec3(1.02, 0.92, 0.72), vec3(0.90, 0.66, 0.40), smoothstep(0.02, 0.20, f - sea)) : vec3(0.66, 0.72, 0.62);
		c *= wash;
		float lw = max(0.9, 0.0016 / w);
		c = mix(c, ink, 0.85 * (1.0 - smoothstep(lw * 0.6, lw * 1.5, abs(f - sea) / g)));
		if (!dry) {      // the pen went round every coast three times
			for (int i = 1; i < 4; i++) { c = mix(c, ink, (0.42 - 0.10 * float(i)) * (1.0 - smoothstep(0.3, 1.1, abs(f - sea + 0.0085 * float(i)) / g))); }
		} else {      // hills: little strokes, all from the same side
			float hk = smoothstep(0.10, 0.17, f - sea);
			vec2 cell = floor(vec2(m.x * 34.0 + 0.5 * mod(floor(m.y * 30.0), 2.0), m.y * 30.0));
			vec2 q = fract(vec2(m.x * 34.0 + 0.5 * mod(floor(m.y * 30.0), 2.0), m.y * 30.0)) - vec2(0.5, 0.3);
			float peak = abs(q.y - 0.0 + 1.1 * abs(q.x) - 0.32);
			float hill = (1.0 - smoothstep(0.03, 0.09, peak)) * step(abs(q.x), 0.32) * step(0.45, h3(vec3(cell, 2.0)));
			c = mix(c, ink, hill * hk * 0.55 * smoothstep(0.012, 0.004, w));
		}
		// the net: every fifteen degrees, and the line of the middle
		float gore = lo / 0.261799;
		float la15 = la / 0.261799;
		float ln = min(abs(fract(gore + 0.5) - 0.5) * 0.261799 * cos(la), abs(fract(la15 + 0.5) - 0.5) * 0.261799);
		c = mix(c, ink, 0.30 * (1.0 - smoothstep(0.0006, 0.0014 + w * 0.7, ln)));
		c = mix(c, vec3(0.30, 0.055, 0.030), 0.75 * (1.0 - smoothstep(0.0020, 0.0032 + w * 0.7, abs(la))));
		float seam = abs(fract(lo / 0.523599 + 0.5) - 0.5) * 0.523599 * cos(la);
		c *= 1.0 - 0.28 * (1.0 - smoothstep(0.0, 0.010, seam));
		c *= 0.93 + 0.14 * h3(vec3(floor(lo / 0.523599), 3.0, 1.0));
		// who lives there
		for (int i = 0; i < 11; i++) {
			float fi = float(i);
			vec3 pd = at(-0.95 + 1.9 * h3(vec3(fi, 1.0, 4.0)), 6.2831853 * fract(fi * 0.381966 + 0.13));
			if (dot(pd, d) < 0.985) { continue; }
			vec3 ex = normalize(cross(vec3(0.0, 1.0, 0.0), pd));
			vec3 ey = cross(pd, ex);
			vec2 q = vec2(dot(d, ex), -dot(d, ey)) / 0.085;      // (they stand on the other side of the world from whoever hung it the right way up)
			q.x += 0.25 * (h3(vec3(fi, 7.0, 1.0)) - 0.5);
			float hem = 0.30 - 0.20 * clamp((q.y + 0.62) / 1.0, 0.0, 1.0);
			float robe = step(abs(q.x + 0.03 * sin(q.y * 9.0 + fi)), hem) * step(-0.62, q.y) * step(q.y, 0.36);
			float edge = abs(abs(q.x + 0.03 * sin(q.y * 9.0 + fi)) - hem);
			float head = length((q - vec2(0.0, 0.50)) * vec2(1.15, 1.0));
			float stick = step(abs(q.x - 0.42 + 0.04 * q.y), 0.018) * step(-0.66, q.y) * step(q.y, 0.62) * step(0.35, h3(vec3(fi, 5.0, 5.0)));
			float hat = step(abs(q.y - 0.62), 0.045) * step(abs(q.x), 0.30) * step(0.55, h3(vec3(fi, 2.0, 9.0)));
			vec3 dye = i % 3 == 0 ? vec3(0.42, 0.090, 0.050) : (i % 3 == 1 ? vec3(0.50, 0.25, 0.055) : vec3(0.20, 0.14, 0.10));
			c = mix(c, dye, robe * 0.82);
			c = mix(c, ink, robe * (1.0 - smoothstep(0.015, 0.045, edge)) * 0.8);
			c = mix(c, vec3(0.62, 0.50, 0.33), 1.0 - step(0.155, head));
			c = mix(c, ink, (1.0 - smoothstep(0.012, 0.034, abs(head - 0.150))) * 0.9);
			c = mix(c, ink, max(stick, hat) * 0.85);
		}
		// the hole, and how one came to it: varnish, paper, paper, linen, wood
		float r = hr - hole_r;
		float ring = r + 0.012 * (n3(d * 40.0) - 0.5);
		c = mix(c, c * vec3(0.66, 0.58, 0.50), smoothstep(0.42, 0.06, r));
		c = ring < 0.075 ? vec3(0.50, 0.40, 0.255) : c;
		c = ring < 0.054 ? vec3(0.40, 0.30, 0.175) : c;
		c = ring < 0.036 ? vec3(0.46, 0.39, 0.29) * (0.8 + 0.2 * step(0.5, fract((m.x + m.y) * 190.0))) : c;
		c = ring < 0.016 ? vec3(0.17, 0.095, 0.050) : c;
		rough = mix(0.42, 0.28, smoothstep(0.30, 0.06, r));
		c *= 0.84 + 0.30 * n3(d * 5.0 + 30.0);
		ALBEDO = c;
		ROUGHNESS = rough;
		SPECULAR = 0.4;
	}
}
