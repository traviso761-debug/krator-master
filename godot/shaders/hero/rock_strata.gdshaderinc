// Banded gneiss, the same in the wall and in every block fallen from it: pale quartz-feldspar bands, dark amphibolite
// between them, some pink; basalt dykes cut across, thin pale veins wander through; water streaks run down below ledges
// and lichen takes the faces the sun leaves early.
uniform sampler2DArray rock_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;   // 0 blocks, 1 gneiss, 2 crag
uniform sampler2DArray rock_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray soil_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray soil_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 rk_pale : source_color = vec3(0.745, 0.71, 0.655);
uniform vec3 rk_mid : source_color = vec3(0.575, 0.55, 0.505);
uniform vec3 rk_dark : source_color = vec3(0.35, 0.34, 0.33);
uniform vec3 rk_pink : source_color = vec3(0.72, 0.60, 0.53);
uniform vec3 rk_basalt : source_color = vec3(0.235, 0.24, 0.25);
uniform vec3 rk_vein : source_color = vec3(0.86, 0.83, 0.77);
uniform vec3 rk_ochre : source_color = vec3(0.63, 0.46, 0.29);
uniform vec3 rk_lichen : source_color = vec3(0.63, 0.66, 0.53);
uniform vec3 rk_gold : source_color = vec3(0.70, 0.56, 0.27);

// w world, f metres across the foliation. rgb: the rock's own colour; a: 1 in a dyke
vec4 rk_bands(vec3 w, float f, float px) {
	float s = w.z * 0.7 + w.x * 0.7;
	float b1 = hl_vnoise(vec2(f * 0.085 + 3.0, s * 0.0035)), b2 = hl_vnoise(vec2(f * 0.31 + 11.0, s * 0.008));
	float b3 = hl_vnoise(vec2(f * 1.25 + 7.0, s * 0.03)), b4 = hl_vnoise(vec2(f * 4.6 + 1.0, s * 0.12));
	float k3 = 1.0 - smoothstep(0.25, 1.2, px), k4 = 1.0 - smoothstep(0.08, 0.35, px);
	float t = 0.42 * b1 + 0.34 * b2 + 0.16 * mix(0.5, b3, k3) + 0.08 * mix(0.5, b4, k4);
	vec3 c = mix(rk_mid, rk_pale, smoothstep(0.46, 0.66, t));
	c = mix(c, rk_dark, smoothstep(0.43, 0.30, t) * 0.85);
	c = mix(c, rk_pink, smoothstep(0.55, 0.72, hl_vnoise(vec2(f * 0.13 + 31.0, s * 0.004))) * 0.6 * smoothstep(0.38, 0.55, t));
	// dykes: steep sheets at uneven spacing
	float q = w.z * 0.94 + w.x * 0.22 + w.y * 0.27 + 9.0 * (hl_vnoise(vec2(w.y * 0.014, w.z * 0.011)) - 0.5) + 2.2 * (hl_vnoise(vec2(w.y * 0.09, 3.0)) - 0.5);
	float cellq = floor(q / 173.0), at = (0.2 + 0.6 * hl_hash(ivec2(int(cellq), 71))) * 173.0, wd = 1.1 + 4.2 * hl_hash(ivec2(int(cellq), 72));
	float dk = (1.0 - smoothstep(wd - 0.2 - px, wd + 0.2 + px, abs(q - cellq * 173.0 - at))) * step(0.35, hl_hash(ivec2(int(cellq), 73)));
	c = mix(c, rk_basalt * (0.85 + 0.3 * b4), dk);
	// veins
	float v = abs(hl_vnoise(vec2(s * 0.021 + f * 0.028, f * 0.034 - s * 0.008) + 40.0) - 0.5);
	float vw = 0.006 + 0.010 * hl_vnoise(vec2(s * 0.05, f * 0.05));
	c = mix(c, rk_vein, (1.0 - smoothstep(vw, vw + 0.004 + px * 0.02, v)) * 0.75 * (1.0 - dk) * smoothstep(0.45, 0.6, hl_vnoise(vec2(s, f) * 0.009 + 13.0)));
	return vec4(c, dk);
}

// what water leaves on a steep face: x dark streaks, y ochre, along the fall line
vec2 rk_streaks(vec3 w, vec3 n) {
	float a = dot(w.xz, normalize(vec2(-n.z, n.x) + vec2(1e-4)));
	float s1 = hl_vnoise(vec2(a * 0.42, w.y * 0.012)), s2 = hl_vnoise(vec2(a * 1.5 + 9.0, w.y * 0.03)), s3 = hl_vnoise(vec2(a * 0.09 + 5.0, w.y * 0.008));
	float steep = smoothstep(0.75, 0.25, abs(n.y));
	float d = smoothstep(0.55, 0.85, 0.50 * s1 + 0.25 * s2 + 0.42 * s3) * steep;
	float o = smoothstep(0.52, 0.78, 0.45 * hl_vnoise(vec2(a * 0.33 + 70.0, w.y * 0.010)) + 0.22 * s2 + 0.40 * (1.0 - s3)) * steep;
	return vec2(d, o * (1.0 - d));
}

// crusts of lichen on a face, u in metres: pale rosettes crowding where `many` (0..1) lets them. x how much of it is there,
// y its rim
vec2 rk_crust(vec2 u, float many, float px) {
	vec2 r = vec2(0.0);
	float wob = 0.34 * (hl_vnoise(u * 74.0) - 0.5) + 0.40 * (hl_vnoise(u * 27.0 + 9.0) - 0.5);
	for (int o = 0; o < 2; o++) {
		float s = o == 0 ? 0.150 : 0.062;
		ivec2 c = ivec2(floor(u / s));
		for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
			ivec2 e = c + ivec2(i, j);
			vec2 a = hl_hash2(e + 77 * o), b = hl_hash2(e + ivec2(613, 1501 + o));
			if (b.x > many) continue;
			float R = s * mix(0.16, 0.52, b.y * b.y);
			float d = length(u - (vec2(e) + 0.15 + 0.7 * a) * s) / R + wob;
			float m = 1.0 - smoothstep(0.90, 1.02 + px / R, d);
			r = max(r, vec2(m, m * smoothstep(0.62, 0.92, d)));
		}
	}
	return r;
}

struct Rk { vec3 c; float h; vec3 n; float ao; float rough; };

// the rock maps from three sides, the picture's upright along the foliation
Rk rk_tri(float id, vec3 w, float f, vec3 n, float tile, vec3 ddxw, vec3 ddyw, float ddxf, float ddyf) {
	vec3 q = n * n; q *= q; q /= (q.x + q.y + q.z);
	Rk o; o.c = vec3(0.0); o.h = 0.0; o.n = vec3(0.0); o.ao = 0.0; o.rough = 0.0;
	if (q.x > 0.02) {
		vec2 u = vec2(w.z, -f) / tile, dx = vec2(ddxw.z, -ddxf) / tile, dy = vec2(ddyw.z, -ddyf) / tile;
		vec4 c = textureGrad(rock_c, vec3(u, id), dx, dy), m = textureGrad(rock_n, vec3(u, id), dx, dy); m.xy = m.xy * 2.0 - 1.0;
		o.c += c.rgb * q.x; o.h += c.a * q.x; o.n += vec3(0.0, m.y, m.x) * q.x; o.ao += m.a * q.x; o.rough += m.z * q.x;
	}
	if (q.z > 0.02) {
		vec2 u = vec2(w.x + 13.7, -f) / tile, dx = vec2(ddxw.x, -ddxf) / tile, dy = vec2(ddyw.x, -ddyf) / tile;
		vec4 c = textureGrad(rock_c, vec3(u, id), dx, dy), m = textureGrad(rock_n, vec3(u, id), dx, dy); m.xy = m.xy * 2.0 - 1.0;
		o.c += c.rgb * q.z; o.h += c.a * q.z; o.n += vec3(m.x, m.y, 0.0) * q.z; o.ao += m.a * q.z; o.rough += m.z * q.z;
	}
	if (q.y > 0.02) {
		vec2 u = w.xz / tile, dx = ddxw.xz / tile, dy = ddyw.xz / tile;
		vec4 c = textureGrad(rock_c, vec3(u, id), dx, dy), m = textureGrad(rock_n, vec3(u, id), dx, dy); m.xy = m.xy * 2.0 - 1.0;
		o.c += c.rgb * q.y; o.h += c.a * q.y; o.n += vec3(m.x, 0.0, -m.y) * q.y; o.ao += m.a * q.y; o.rough += m.z * q.y;
	}
	float s = 1.0 / max(q.x * step(0.02, q.x) + q.y * step(0.02, q.y) + q.z * step(0.02, q.z), 0.01);
	o.c *= s; o.h *= s; o.n *= s; o.ao *= s; o.rough *= s;
	return o;
}
