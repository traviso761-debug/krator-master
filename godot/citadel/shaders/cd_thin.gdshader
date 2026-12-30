shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// STONE SAWN SO THIN THAT THE DAY COMES THROUGH IT: a finger of it. A block is opened like a book, and its leaves are set side by side and one over the other, so that
// every line in it meets itself again. UV in metres. `day`: what stands behind it, set by the hour (cd_mats.gd).
uniform vec3 day = vec3(1.0);
uniform float energy = 0.6;
uniform vec2 leaf = vec2(1.15, 1.58);      // how large one leaf is
uniform vec2 from = vec2(0.0);             // where the first joint lies
uniform vec3 pale = vec3(0.86, 0.72, 0.49);
uniform vec3 honey = vec3(0.52, 0.255, 0.080);
uniform vec3 body = vec3(0.60, 0.565, 0.49);
uniform vec3 rust = vec3(0.16, 0.055, 0.018);      // its darkest lines ...
uniform float dim = 0.62;                  // ... and how much less comes through where it is thick
uniform float plain = 0.0;                 // 1: a slit, no stone in it
uniform float behind = 0.0;                // a lattice stands before the window outside: how large one of its stars is (cd_jali.gdshader pat 0). Its shadow falls through the stone, soft

float sq(vec2 p, float h) { vec2 d = abs(p) - h; return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0); }

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { return vn(p) * 0.52 + vn(p * 2.1 + 7.3) * 0.27 + vn(p * 4.3 + 3.1) * 0.14 + vn(p * 8.9 + 1.7) * 0.07; }

void fragment() {
	vec2 u = (UV - from) / leaf;
	vec2 c = floor(u);
	vec2 q = fract(u);
	vec2 odd = mod(c, 2.0);
	q = mix(q, 1.0 - q, odd);                 // (every second leaf is turned over)
	vec2 book = floor(c * 0.5);
	vec2 p = q * leaf + vec2(h1(book + 3.0), h1(book + 9.0)) * 7.0;
	// the stone: laid down in water, line upon line, some years thick and some thin, and tilted since
	float tilt = 0.30 + 0.45 * h1(book + 5.0);
	float s = p.y + p.x * tilt + 0.34 * fbm(p * 0.8) + 0.035 * vn(p * 5.0);
	float px = fwidth(s);
	float t1 = vn(vec2(s * 2.3, 1.7)) * 0.55 + vn(vec2(s * 6.1, 8.3)) * 0.45;
	float t2 = mix(0.5, vn(vec2(s * 17.0, 3.9)), clamp(1.0 - px * 9.0, 0.0, 1.0));
	float t3 = mix(0.5, vn(vec2(s * 52.0, 6.1)), clamp(1.0 - px * 28.0, 0.0, 1.0));
	float thick = smoothstep(0.34, 0.74, t1) * 0.60 + (t2 - 0.5) * 0.42 + (t3 - 0.5) * 0.24 + 0.24 * smoothstep(0.45, 0.80, fbm(p * 1.7 + 11.0));
	thick = clamp(thick + 0.10, 0.0, 1.0);
	float vein = 1.0 - smoothstep(0.0, 0.10, abs(vn(vec2(s * 4.3 + 0.6 * fbm(p * 3.0), 12.0)) - 0.5) / max(0.10, px * 6.0) * 0.10);
	vec3 t = mix(pale, honey, thick);
	t *= 1.0 - dim * thick * thick;
	t = mix(t, rust, 0.55 * vein * smoothstep(0.25, 0.6, thick));
	// the joint, a line of lead
	vec2 e = min(fract(u), 1.0 - fract(u)) * leaf;
	vec2 w = fwidth(UV) * 0.7;
	float j = 1.0 - min(smoothstep(0.007, 0.007 + w.x + 0.002, e.x), smoothstep(0.007, 0.007 + w.y + 0.002, e.y));
	j *= 1.0 - plain;
	t = mix(t, vec3(1.0), plain);
	float sh = 1.0;
	if (behind > 0.0) {
		vec2 g = (fract(UV / behind) - 0.5) * behind;
		vec2 r = vec2(g.x + g.y, g.x - g.y) * 0.70711;
		float b = abs(min(sq(g, behind * 0.354), sq(r, behind * 0.354)));
		b = min(b, abs(length(g) - behind * 0.13));
		sh = mix(0.34, 1.0, smoothstep(0.006, 0.085, b));
	}
	EMISSION = t * day * energy * (1.0 - j) * sh;
	ALBEDO = mix(body * mix(1.0, 0.62, clamp(thick, 0.0, 1.0)), vec3(0.05), j) * (1.0 - 0.9 * plain);
	ROUGHNESS = mix(0.22, 0.6, j);
	SPECULAR = 0.4;
	METALLIC = 0.0;
}
