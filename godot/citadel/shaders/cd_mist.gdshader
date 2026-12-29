shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, specular_disabled, diffuse_lambert_wrap;
// COLD AIR, SEEN: the breath of the ice caves lying in a hollow floor. Several of these faces lie a hand over one another, each with its own `seed`; UV is in
// metres from the hollow's middle. It turns slowly, thins toward the rim, and fades where a step or a foot stands in it.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform float reach = 7.0;
uniform float thick = 0.16;
uniform float seed = 0.0;
uniform float hole = 0.0;      // so far round the middle hardly any of it lies
uniform vec3 tint = vec3(0.80, 0.88, 0.95);
varying vec2 p;

void vertex() { p = UV; }
vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
void fragment() {
	float r = length(p);
	float a = TIME * 0.011 + r * 0.10 + seed;
	vec2 q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p;
	vec2 w = vec2(gn(q * 0.35 + seed * 3.1 + TIME * 0.02), gn(q * 0.35 - seed * 1.7 - TIME * 0.017));
	float d = gn(q * 0.55 + w * 1.4 + seed * 7.0) + 0.5 * gn(q * 1.3 + w * 2.0 - TIME * 0.05) + 0.25 * gn(q * 3.1 - w + TIME * 0.09);
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	float gap = clamp((v.z / -v.w * 1.0 + VERTEX.z) / 0.30, 0.0, 1.0);
	vec3 up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	float slant = 1.0 / max(0.22, abs(dot(normalize(VERTEX), up)));      // (looked along, one sees through more of it)
	ALBEDO = tint;
	NORMAL = up;
	float open = hole > 0.0 ? mix(0.10, 1.0, smoothstep(hole, hole + 1.7, r)) : 1.0;
	ALPHA = clamp(open * thick * smoothstep(-0.25, 0.75, d) * smoothstep(reach, reach * 0.72, r) * gap * min(slant, 2.2), 0.0, 0.8);
}
