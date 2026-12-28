shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;
// WHAT HAS BEEN SPILT, or has settled: laid a few millimetres over a floor or a wall. UV in metres from its middle. kind 0: a ring round a vat's foot, splashed
// outward from r0 and gone at r1; kind 1: soot, thick at its foot and drawn out upward (r0 half its width, r1 its height)
uniform vec3 col = vec3(0.30, 0.01, 0.01);
uniform int kind = 0;
uniform float r0 = 1.55;
uniform float r1 = 2.3;
uniform float k = 0.8;
uniform float rough = 0.35;
uniform vec4 clean = vec4(0.0);         // x, y, how large, how clean: a place where somebody has wiped it

float h1(vec2 p) { p = mod(p, 1024.0); return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}
float fb(vec2 p) { return 0.5 * vn(p) + 0.28 * vn(p * 2.1 + 7.1) + 0.14 * vn(p * 4.3 + 3.3) + 0.08 * vn(p * 9.1 + 1.7); }

void fragment() {
	float a = 0.0;
	if (kind == 0) {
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
	ALBEDO = col;
	ALPHA = clamp(a * k, 0.0, 1.0);
	ROUGHNESS = rough;
	SPECULAR = 0.4;
}
