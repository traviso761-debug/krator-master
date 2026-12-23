shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// THE PLANE THAT READS: a sheet of cyan light with a grid in it. k: how bright (the reader's tick sets it). The one transparent
// thing in the Throat; additive, so it needs no sorting.
uniform float k = 0.1;
void fragment() {
	vec2 u = vec2(fract(UV.x), UV.y);
	vec2 g = abs(fract(u * vec2(24.0, 34.0)) - 0.5);
	vec2 w = fwidth(u * vec2(24.0, 34.0)) + 1e-4;
	float l = max(smoothstep(0.5 - w.x * 1.4, 0.5, g.x), smoothstep(0.5 - w.y * 1.4, 0.5, g.y));
	float e = smoothstep(0.0, 0.03, u.x) * smoothstep(1.0, 0.97, u.x);
	float run = exp(-pow((fract(u.y * 1.0 - TIME * 0.6) - 0.5) * 14.0, 2.0));
	ALBEDO = vec3(0.05, 0.62, 0.80) * (0.10 + 0.55 * l + 1.1 * run) * k * e;
}
