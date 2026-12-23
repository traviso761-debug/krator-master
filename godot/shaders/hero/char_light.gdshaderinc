// How the hero's cloth, skin, hair and leather take light. Shade and air come from ground_light.gdshaderinc, so he stands in
// the same light as the land. A material used where that light is not set up is compiled with CL_LAND 0 (hero_char.gd): the
// engine's own ambient and fog then.
#ifndef CL_LAND
#define CL_LAND 1
#endif
#include "res://shaders/hero/ground_light.gdshaderinc"

uniform float cl_bounce = 0.16;          // the lit ground's share of what a point sees, standing on open grass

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
	return hl_shade(n, 1.0, cl_bounce * (1.0 - 0.75 * n.y)) * a;
}
// a slope in the surface (metres of height a metre, along the screen's x and y pixel steps) as a bent normal: Mikkelsen 2010
vec3 cl_bend(vec3 n, vec3 px, vec3 py, vec2 dh) {
	vec3 r1 = cross(py, n), r2 = cross(n, px); float d = dot(px, r1);
	return normalize(abs(d) * n - sign(d) * (dh.x * r1 + dh.y * r2));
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
