shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
// CLOTH FROM THE INDIGO VATS, HUNG OUT TO DRY: every length has been dipped once more than the one before it, from linen that has not been in at all to a blue in which
// one can no longer see the weave; dry and pale at its head, wet and deep at its foot. UV (cd_parts.gd `cloth`, as a picture): x the length's number, and 0..1 across it;
// y 0..1 from its head.
uniform float n = 60.0;
uniform float first = 0.0;
uniform vec2 size = vec2(1.02, 7.6);
uniform float sway = 0.34;
uniform float thin = 0.85;              // how much of the sun comes through
const vec3 DIP = vec3(0.0105, 0.0400, 0.2550);      // what one full dip leaves of the light

vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
float blow(vec3 w, float v) { return (sin(TIME * 0.62 + w.x * 0.42 + w.z * 0.6 - v * 1.9) + 0.35 * sin(TIME * 1.37 + w.x * 1.1 - v * 4.2)) * v * v; }

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float v = UV.y;
	float a = blow(w, v), b = blow(w, v + 0.02);
	VERTEX += NORMAL * a * sway;
	NORMAL = normalize(NORMAL + vec3(0.0, 1.0, 0.0) * (b - a) * sway / (0.02 * size.y));
}

void fragment() {
	float id = floor(UV.x) - first;
	float k = 1.24 * pow(clamp(id / max(n - 1.0, 1.0), 0.0, 1.0), 0.92);
	vec2 p = vec2(fract(UV.x), UV.y) * size;
	float runs = gn(vec2(p.x * 7.0 + id * 3.0, p.y * 0.35)) + 0.5 * gn(vec2(p.x * 19.0, p.y * 0.8 + id));
	float wet = smoothstep(0.42, 1.0, UV.y + 0.22 * runs);
	float uneven = gn(p * vec2(1.6, 0.9) + id * 7.0);
	float crease = smoothstep(0.24, 0.34, abs(gn(vec2(p.x * 2.3 + id, p.y * 0.18))));                      // (where it was folded in the vat it took less)
	vec3 c = vec3(0.58, 0.53, 0.43) * pow(DIP, vec3(k * (1.0 + 0.22 * wet) * (1.0 + 0.14 * uneven - 0.10 * crease)));
	c *= (1.0 - 0.38 * wet) * (1.0 + 0.10 * uneven);
	float far = fwidth(p.x);
	c *= 1.0 - 0.10 * (1.0 - smoothstep(0.0006, 0.003, far)) * (0.5 + 0.5 * sin(p.x * 1900.0) * sin(p.y * 1900.0));
	ALBEDO = c;
	ROUGHNESS = mix(0.85, 0.40, wet);
	SPECULAR = 0.25;
	BACKLIGHT = c * thin * (1.0 - 0.45 * wet);
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
