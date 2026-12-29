shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE LONG BOARD (ls_z_school.gd): forty-five metres of slate, and one argument along it in many hands. UV is metres: along it from the lobby's end, and up from the floor.
// `now` is how far it has got. What is just behind that place is new and white; from there back it goes grey, down to the lobby's end, and on again at the far one, and the
// oldest of it is what will be wiped next. The signs are the house's own, set by arithmetic: none of it says anything here
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D signs : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float now = 24.6;
uniform float whole = 45.0;
uniform float head = 2.60;
uniform float mean_l = 0.5;
uniform float more = 0.0;                // a line that was not there before

float h1(float a, float b) {
	uvec2 q = uvec2(ivec2(int(a), int(b)) + 4096) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	return float(n) / 4294967295.0;
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i.x, i.y), h1(i.x + 1.0, i.y), f.x), mix(h1(i.x, i.y + 1.0), h1(i.x + 1.0, i.y + 1.0), f.x), f.y);
}

float sign_at(int id, vec2 q, vec2 g0, vec2 g1) {
	if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) {
		return 0.0;
	}
	id = id == 3 ? 14 : id;
	vec2 at = (vec2(float(id % 8), float(id / 8)) * 64.0 + 6.0 + q * 52.0) / 512.0;
	return textureGrad(signs, at, g0 * 52.0 / 512.0, g1 * 52.0 / 512.0).r;
}

float edge_of(float i) {
	return i * 2.8 + (h1(i, 3.0) - 0.5) * 1.5;
}

void fragment() {
	float u = UV.x;
	float v = UV.y;
	vec2 gx = dFdx(UV);
	vec2 gy = dFdy(UV);
	float px = max(length(vec2(gx.x, gy.x)), length(vec2(gx.y, gy.y)));
	// whose piece of it this is
	float i = floor(u / 2.8);
	if (u < edge_of(i)) {
		i -= 1.0;
	} else if (u >= edge_of(i + 1.0)) {
		i += 1.0;
	}
	float a0 = edge_of(i) + 0.10;
	float w = edge_of(i + 1.0) - 0.06 - a0;
	float r1 = h1(i, 11.0);
	float r2 = h1(i, 12.0);
	float r3 = h1(i, 13.0);
	float pitch = mix(0.058, 0.118, r1 * r1 * r1);
	float slant = (h1(i, 21.0) - 0.35) * 0.55;
	float high = pitch * mix(0.60, 0.74, r2);
	float adv = high * mix(1.0, 1.22, r3);
	float x = u - a0;
	float y = head - 0.07 - v + x * (r2 - 0.5) * 0.035;
	bool fig = h1(i, 14.0) > 0.60;                       // some of them would rather draw it
	float ww = fig ? w * 0.52 : w;
	float ln = floor(y / pitch);
	float rows = floor((1.66 / pitch) * mix(0.62, 1.0, h1(i, 15.0)));
	float n = floor(x / adv);
	float many = floor(ww / adv);
	float runs = many * (ln == rows - 1.0 ? mix(0.15, 0.7, r3) : mix(0.88, 1.0, h1(ln, i + 40.0)));
	float ink = 0.0;
	float mean = 0.0;
	if (x > 0.0 && ln >= 0.0 && ln < rows && n < runs) {
		vec2 off = (vec2(h1(n + 7.0, ln + i * 50.0), h1(n + 91.0, ln + i * 50.0)) - 0.5) * 0.18;
		vec2 q = vec2((x / adv - n) * adv / high, (y / pitch - ln) * pitch / high - (pitch / high - 1.0) * 0.5) + off;
		q.x += (q.y - 0.5) * slant;                              // (everybody writes these a little otherwise)
		float turn = (h1(n + 13.0, ln + i * 29.0) - 0.5) * 0.30;
		q = vec2(0.5) + mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * (q - 0.5) * mix(0.90, 1.22, h1(n + 41.0, ln + i * 23.0));
		q += 0.030 * vec2(sin(q.y * 7.0 + n * 3.0 + i), cos(q.x * 6.0 + n * 2.0));
		int id = int(h1(n, ln + i * 37.0) * 63.99);
		bool gap = h1(n + 3.0, ln + i * 61.0) < 0.19;
		ink = gap ? 0.0 : sign_at(id, q, gx / high, gy / high);
		ink = smoothstep(mix(0.10, 0.38, h1(i, 22.0)), 0.62, ink);
		mean = 0.20;
		ink = mix(mean, ink, clamp(high / px / 3.0 - 0.15, 0.0, 1.0));
		if (h1(ln, i + 77.0) > 0.93) {                       // (struck out, by the next)
			float d = abs(y - (ln + 0.55) * pitch - 0.008 * sin(x * 9.0));
			ink = max(ink, 1.0 - smoothstep(0.004, 0.004 + px, d));
		}
	}
	if (fig && x > w * 0.55 && x < w) {
		vec2 c = vec2(x - w * 0.78, y - 0.62 - 0.25 * r3);
		float th = 0.0042;
		float d;
		if (r1 < 0.34) {                                     // rings, and a line through them
			float r = length(c);
			d = min(min(abs(r - 0.30), abs(r - 0.19)), abs(r - 0.075));
			d = min(d, abs(c.y - c.x * 0.4) + step(0.40, abs(c.x)));
		} else if (r1 < 0.67) {                              // a curve, what stands on it, and where that meets
			float f = 0.42 - c.x * c.x * 5.2;
			d = abs(-c.y - f + 0.12) / sqrt(1.0 + 108.0 * c.x * c.x) + step(0.34, abs(c.x));
			d = min(d, abs(c.x) + step(0.42, abs(c.y)));
			d = min(d, abs(c.y - 0.30) + step(0.40, abs(c.x)));
			d = min(d, abs(length(c - vec2(0.0, -0.21)) - 0.018));
		} else {                                             // two glasses, the one over the other
			float s = abs(c.y);
			d = abs(abs(c.x) - (0.012 + 0.21 * smoothstep(0.0, 0.34, s))) + step(0.36, s);
			d = min(d, abs(s - 0.36) + step(0.24, abs(c.x)));
		}
		ink = max(ink, (1.0 - smoothstep(th, th + max(px, 0.002), d)) * 0.9 * clamp(th * 2.0 / px, 0.25, 1.0));
	}
	// how long ago
	float age = fract((now - u) / whole);
	ink *= mix(1.0, 0.34, smoothstep(0.0, 0.9, age));
	float ahead = u - now;                                 // and what has been wiped, to make room
	float swipe = 1.45 + 0.22 * vn(vec2(v * 5.0, 3.0)) + 0.10 * vn(vec2(v * 23.0, 9.0));
	float wiped = step(0.0, ahead) * (1.0 - smoothstep(swipe - 0.10, swipe + 0.10, ahead));
	ink *= 1.0 - wiped * 0.985;
	// the line one was going to write
	if (more > 0.0 && ahead > 0.06 && ahead < 0.06 + 1.15 * more) {
		float hy = 0.115;
		float yy = head - 0.16 - v;
		float n2 = floor((ahead - 0.06) / 0.118);
		if (yy > 0.0 && yy < hy * 2.0 + 0.05) {
			float l2 = floor(yy / 0.150);
			ink = max(ink, sign_at(int(h1(n2, l2 + 900.0) * 63.99), vec2(((ahead - 0.06) / 0.118 - n2) * 1.03, (yy - l2 * 0.150) / hy), gx / hy, gy / hy));
		}
	}
	vec2 g = vec2(u, v);
	float grain = vn(g * 210.0) * 0.55 + vn(g * 95.0) * 0.45;
	grain = mix(grain, 0.5, clamp(px * 90.0, 0.0, 1.0));
	ink *= smoothstep(0.10, 0.52, grain);
	// what never comes off
	vec2 s = vec2(u * 0.9 + v * 0.5, v * 2.2 - u * 0.35);
	float haze = 0.5 * vn(s * 1.6) + 0.3 * vn(s * vec2(3.0, 9.0)) + 0.2 * vn(s * vec2(7.0, 31.0));
	haze = smoothstep(0.30, 0.95, haze) * 0.13 * (1.0 - 0.75 * wiped);
	float t = dot(texture(alb, vec2(u, v) / 1.9).rgb, vec3(0.333)) / max(mean_l, 0.02);
	vec3 slate = vec3(0.036, 0.040, 0.042) * mix(0.7, 1.3, clamp(t * 0.5, 0.0, 1.0));
	vec3 chalk = mix(vec3(0.80, 0.78, 0.72), vec3(0.78, 0.60, 0.34), step(0.88, h1(i, 16.0)));
	ALBEDO = mix(slate, chalk, clamp(ink * 0.92 + haze, 0.0, 1.0));
	ROUGHNESS = mix(0.52, 0.95, clamp(ink + haze * 4.0, 0.0, 1.0)) - 0.16 * wiped;
	SPECULAR = 0.35;
}
