// THE EVENING ON THE PORCH'S WALL (cd_evening.gd): what its sky, its trees and its people have in common. They are painted on one lime, so where that has come off all three have come
// off with it, and where people lean on the ledge below they are rubbed thin.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.6;
uniform vec3 gold = vec3(0.60, 0.37, 0.115);
uniform vec2 rub = vec2(1.42, 1.72);
varying vec3 at;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) {
	p += 300.0;
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}
// the wall laid out flat: along it, and on round the sides of the two piers
vec2 laid(vec3 p) { return vec2(p.x + p.z * 1.7, p.y); }
// x: how far the lime is off; y: the white of its broken edge; z: a crack
vec3 broken(vec2 q, float px) {
	float f = 0.63 * n2(q * 1.13 + 60.0) + 0.26 * n2(q * 4.3 + 8.0) + 0.11 * n2(q * 15.0 + 2.0);
	f += 0.040 * smoothstep(2.0, 1.42, q.y);
	float w = 0.004 + px * 0.05;
	float off = smoothstep(0.787 - w, 0.787 + w, f);
	float rim = smoothstep(0.777 - w, 0.782, f) * (1.0 - off);
	float c = abs(n2(q * 0.92 + 1.6 * vec2(n2(q * 2.4), n2(q * 2.4 + 40.0)) + 0.22 * n2(q * 15.0)) - 0.5) / 1.9;
	float where = smoothstep(0.52, 0.66, n2(q * 0.33 + 11.0));
	float crack = clamp(0.0011 / max(px, 0.0011), 0.0, 1.0) * (1.0 - smoothstep(0.0004, 0.0011 + px * 0.6, c * 0.9)) * where;
	return vec3(off, rim, crack);
}
// how thin the paint is where caps and shoulders have been leant against the wall
float leant(vec2 q) {
	float t = smoothstep(rub.y + 0.22, rub.y - 0.16, q.y) * smoothstep(0.32, 0.62, 0.6 * n2(q * vec2(1.9, 0.6) + 33.0) + 0.4 * n2(q * vec2(6.0, 4.0)));
	return t * smoothstep(0.20, 0.80, 0.6 * n2(q * vec2(13.0, 17.0)) + 0.4 * n2(q * vec2(34.0, 40.0)) + t * 0.36) * 0.58;
}
