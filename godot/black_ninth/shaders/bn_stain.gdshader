shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;
// WHAT HAS BEEN SPILT, or has settled: laid a few millimetres over a floor or a wall. UV in metres from its middle. kind 0: a ring round a vat's foot, splashed
// outward from r0 and gone at r1; kind 1: soot, thick at its foot and drawn out upward (r0 half its width, r1 its height); kind 2: where water has stood on a
// wall, UV.y the height over it: wet to a hand's breadth, and above that what it left each time it sank, crisp at its top and thinning downward
uniform vec3 col = vec3(0.30, 0.01, 0.01);
uniform int kind = 0;
uniform float r0 = 1.55;
uniform float r1 = 2.3;
uniform float k = 0.8;
uniform float rough = 0.35;
uniform float foot = 0.0;               // 1: r0 is the foot of something that stands there, and what lies against it lies in its shadow
uniform vec4 clean = vec4(0.0);         // x, y, how large, how clean: a place where somebody has wiped it

float h1(vec2 p) { p = mod(p, 1024.0); return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}
const float STOOD[3] = {0.17, 0.56, 0.99};
const float THICK[3] = {0.075, 0.050, 0.034};
const float MUCH[3] = {1.0, 0.62, 0.45};
float fb(vec2 p) { return 0.5 * vn(p) + 0.28 * vn(p * 2.1 + 7.1) + 0.14 * vn(p * 4.3 + 3.3) + 0.08 * vn(p * 9.1 + 1.7); }

void fragment() {
	float a = 0.0;
	float salt = 1.0;
	if (kind == 2) {
		float y = UV.y + 0.060 * (fb(vec2(UV.x * 0.55, 4.0)) - 0.5) + 0.022 * (fb(UV * vec2(11.0, 4.0)) - 0.5);
		salt = 0.0;
		for (int i = 0; i < 3; i++) {
			float d = y - STOOD[i];
			float line = d > 0.0 ? 1.0 - smoothstep(0.0, 0.012, d) : exp(d / THICK[i]);
			salt = max(salt, line * MUCH[i] * smoothstep(0.30, 0.60, fb(vec2(UV.x * 1.6 + 5.0 * float(i), 2.0 * y + float(i)))));
		}
		salt *= 0.50 + 0.80 * fb(UV * 19.0);
		float wet = 0.62 * (1.0 - smoothstep(0.02, 0.24, UV.y + 0.14 * (fb(UV * 5.0) - 0.5)));
		a = max(salt, wet);
		salt = clamp(salt / max(a, 1e-3), 0.0, 1.0);
	} else if (kind == 0) {
		float d = length(UV);
		float an = atan(UV.y, UV.x);
		float reach = mix(r0, r1, 0.25 + 0.9 * pow(fb(vec2(an * 2.4 + 9.0, r0)), 1.6));
		a = 1.0 - smoothstep(reach - 0.10, reach + 0.02, d + 0.10 * (fb(UV * 7.0) - 0.5));
		float n = fb(UV * 16.0);
		a = max(a * (0.65 + 0.5 * fb(UV * 3.1)), smoothstep(0.735, 0.76, n) * (1.0 - smoothstep(r1 * 0.9, r1 * 1.25, d)));      // drops
		a *= smoothstep(r0 - 0.03, r0, d);
	} else {
		float x = UV.x / r0;
		float y = UV.y / r1;
		float w = mix(0.42, 0.95, smoothstep(0.0, 0.5, y)) * (1.0 - 0.35 * smoothstep(0.6, 1.0, y));
		float n = fb(vec2(UV.x * 3.0, UV.y * 1.4)) - 0.5;
		a = (1.0 - smoothstep(w * 0.25, w, abs(x) + 0.35 * n)) * (1.0 - smoothstep(0.45, 1.0, y + 0.3 * n)) * smoothstep(-0.10, 0.04, y);
		a *= 0.75 + 0.5 * fb(UV * 9.0);
	}
	if (clean.w > 0.0) {
		vec2 q = (UV - clean.xy) / clean.z;
		a *= 1.0 - clean.w * exp(-dot(q, q));
	}
	vec3 c = col;
	float dark = foot * (1.0 - smoothstep(r0 - 0.02, r0 + 0.32, length(UV) + 0.05 * (fb(UV * 5.0) - 0.5)));      // (no gloss in it, and nothing of the floor below: with
	c *= 1.0 - 0.94 * dark;                                                                                           // either of them the foot of a vat had a pale rim instead of a dark one)
	ALBEDO = c * mix(0.05, 1.0, salt);
	ALPHA = clamp(max(a * k, 0.97 * dark), 0.0, 1.0);
	ROUGHNESS = mix(mix(0.10, rough, salt), 1.0, dark);
	SPECULAR = 0.4 * (1.0 - dark);
}
