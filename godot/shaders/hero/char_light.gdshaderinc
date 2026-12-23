// How the hero's cloth, skin, hair and leather take light. Shade and air come from ground_light.gdshaderinc, so he stands in
// the same light as the land. A material used where that light is not set up is compiled with CL_LAND 0 (hero_char.gd): the
// engine's own ambient and fog then.
#ifndef CL_LAND
#define CL_LAND 1
#endif
#include "res://shaders/hero/ground_light.gdshaderinc"

uniform float cl_bounce = 0.22;          // how much of the ground round him is in the sun: of open land half and more, under a low sun with long shadows less

float cl_sq(float x) { return x * x; }   // never pow(x, 2.0): below zero that is undefined, and a card may answer with nothing at all
// metres one pixel covers at view-space place v. The projection's y is upside down under Vulkan: without the abs this is less
// than nothing, and every fade by distance goes wrong with it
float cl_pixel(vec3 v, mat4 proj, float high) { return length(v) * 2.0 / (abs(proj[1][1]) * high); }

float cl_d(float nh, float r) { float a = r * r; float b = nh * nh * (a * a - 1.0) + 1.0; return a * a / (PI * b * b); }
float cl_g(float nl, float nv, float r) { return 0.5 / max(mix(2.0 * nl * nv, nl + nv, r * r), 1e-4); }
float cl_f(float vh) { float x = 1.0 - vh; float y = x * x; return y * y * x; }
// fibres standing off a cloth (Estevez and Kulla 2017), with Neubelt's visibility
float cl_sheen(float nh, float nl, float nv, float r) {
	float s = sqrt(max(1.0 - nh * nh, 0.0)); float i = 1.0 / r;
	return (2.0 + i) * pow(s, i) / (2.0 * PI) / (4.0 * max(nl + nv - nl * nv, 0.02));
}
// shade on a point of him: n in world space, open = the share of the sky his own body and clothes leave it
vec3 cl_shade(vec3 n, float open, vec3 alb) {
	vec3 a = hl_multi(clamp(open, 0.0, 1.0), alb);
	return hl_shade(n, 1.0, cl_bounce * (1.0 - n.y)) * a;      // a wall sees the ground over half of what is before it, his chin nearly nothing else
}
// the lids: how far a point of the skin (or of a lash, which goes with them whole) moves when they shut or follow the gaze.
// They turn about the middle of the eye; the brow above them stays where it is. p at rest; lid: shut left, shut right, gaze
vec3 cl_lids(vec3 p, vec3 c, float r, float shut, float gaze, bool lash) {
	vec3 o = p - c; float d = length(o) / r;
	if (o.z <= 0.0 || abs(o.x) > 1.3 * r || d > 2.6) return vec3(0.0);
	float el = atan(o.y, o.z), near = lash ? 1.0 : smoothstep(1.46, 1.14, d) * smoothstep(1.25, 0.75, abs(o.x) / r);
	float up = smoothstep(-0.02, 0.18, el) * (lash ? 1.0 : smoothstep(0.95, 0.50, el)), dn = smoothstep(0.02, -0.18, el) * (lash ? 1.0 : smoothstep(-1.2, -0.45, el));
	float a = near * (up * (shut * 0.62 - gaze * 0.55) - dn * (shut * 0.13 + gaze * 0.25));
	float s = sin(a), k = cos(a); return vec3(o.x, o.y * k - o.z * s, o.y * s + o.z * k) - o;
}
// a slope in the surface (metres of height a metre, along the screen's x and y pixel steps) as a bent normal: Mikkelsen 2010
vec3 cl_bend(vec3 n, vec3 px, vec3 py, vec2 dh) {
	vec3 r1 = cross(py, n), r2 = cross(n, px); float d = dot(px, r1);
	vec3 b = abs(d) * n - sign(d) * (dh.x * r1 + dh.y * r2); return dot(b, b) > 1e-24 ? normalize(b) : n;
}
// metres to the outline of a rounded shape, from how fast the surface turns away
float cl_outline(float nv, float metres_a_pixel) { return nv / max(length(vec2(dFdx(nv), dFdy(nv))), 1e-4) * metres_a_pixel; }

float cl_noise3(vec3 p) {
	vec3 f = floor(p); p -= f; p = p * p * (3.0 - 2.0 * p); ivec3 i = ivec3(f); float a[2];
	for (int z = 0; z < 2; z++) {
		ivec2 k = i.xy + ivec2(37, 17) * (i.z + z);
		a[z] = mix(mix(hl_hash(k), hl_hash(k + ivec2(1, 0)), p.x), mix(hl_hash(k + ivec2(0, 1)), hl_hash(k + ivec2(1, 1)), p.x), p.y);
	}
	return mix(a[0], a[1], p.z);
}
