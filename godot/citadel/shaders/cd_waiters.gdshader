shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;
// THOSE WHO WAIT at the wall of the painted evening (cd_evening.gd): cut out of one sheet (tools/make_evening.py), standing on the same lime as the sky behind them, broken and rubbed where it
// is. What is leaf in the picture (c8a054) is leaf here. Two is added to UV.x of the farther row: it lies in more of the evening.
#include "res://citadel/shaders/cd_evening.gdshaderinc"
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

void vertex() { at = VERTEX; }

void fragment() {
	float off = step(1.5, UV.x);
	vec4 p = texture(pic, vec2(UV.x - 2.0 * off, UV.y));
	vec2 q = laid(at);
	float px = max(length(vec2(length(dFdx(q)), length(dFdy(q)))) * 0.7, 1e-5);
	float lap = clamp(dot(texture(alb, q / 2.3).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.4, 1.5);
	float leaf = smoothstep(0.20, 0.05, distance(p.rgb, vec3(0.578, 0.352, 0.089))) * smoothstep(0.5, 0.9, p.a);
	float hand = 0.55 * n2(q * vec2(30.0, 13.0)) + 0.45 * n2(q * vec2(95.0, 40.0) + 7.0);
	vec3 c = p.rgb * mix(0.88, 1.10, hand);
	c = mix(c, c * vec3(0.62, 0.50, 0.66) + vec3(0.030, 0.011, 0.018), off);
	c *= mix(1.0, 0.55, smoothstep(1.72, 1.43, q.y));
	c = mix(c, gold * mix(1.0, 0.70, smoothstep(0.35, 0.85, n2(q * 17.0))) * mix(1.0, 0.7, off), leaf);
	vec3 br = broken(q, px);
	float gone = max(max(br.x, br.y), leant(q) * 0.62);
	c *= 1.0 - 0.75 * br.z;
	ALBEDO = c * mix(0.80, 1.10, lap);
	ALPHA = p.a * (1.0 - clamp(gone, 0.0, 1.0));
	METALLIC = leaf * 0.86;
	ROUGHNESS = mix(0.80, 0.34, leaf);
	SPECULAR = 0.26;
	NORMAL_MAP = texture(nrm, q / 2.3).xyz;
	NORMAL_MAP_DEPTH = mix(0.40, 0.15, leaf);
}
