shader_type spatial;
render_mode blend_mul, unshaded, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
// THE SHADOW OF A BALL (cd_z_waiting.gd's dial): dark in the middle, soft at its edge, as wide a softness as the sun's own width gives it at that distance.
// The engine's shadow map is too coarse for a thing a hand wide; this one is laid where the sky's sun says. UV 0..1 over the ellipse and its soft rim.
uniform float dark = 0.0;      // 0: nothing falls; 1: full sun beside it
uniform float soft = 0.22;
void fragment() {
	float d = length(UV * 2.0 - 1.0);
	float s = 1.0 - smoothstep(1.0 - 2.0 * soft, 1.0, d);
	ALBEDO = vec3(1.0) - vec3(0.62, 0.58, 0.50) * s * dark;
}
