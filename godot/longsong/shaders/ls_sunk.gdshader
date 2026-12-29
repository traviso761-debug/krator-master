shader_type spatial;
render_mode blend_mix, depth_draw_never, diffuse_burley, specular_disabled, shadows_disabled;
// WHAT LIES UNDER A HAND OF WATER: brass let into black stone. It can be read by whoever stands over it; from the side there is only the sky.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 brass = vec3(0.50, 0.33, 0.12);
uniform float now = 0.0;

void fragment() {
	vec2 uv = vec2(fract(UV.x), UV.y) + 0.0016 * vec2(sin(UV.y * 60.0 + TIME * 1.3) + sin(UV.x * 34.0 - TIME * 0.9), cos(UV.x * 52.0 + TIME * 1.1));
	vec3 a = texture(alb, uv).rgb;
	float k = smoothstep(0.10, 0.42, max(a.r, a.g));
	float seen = smoothstep(0.24, 0.62, dot(NORMAL, VIEW));      // (as much as the water lets through)
	ALBEDO = brass * mix(0.75, 1.1, a.g);
	ROUGHNESS = 0.6;
	ALPHA = k * seen * 0.86;
}
