shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// SOUND, STANDING IN AIR (LS-002): one sees it only where one looks along it, the way one sees heat
uniform vec3 col = vec3(0.62, 0.70, 0.80);
uniform float energy = 0.055;
void fragment() {
	float f = 1.0 - abs(dot(normalize(NORMAL), VIEW));
	ALBEDO = col * energy * (0.10 + 0.90 * smoothstep(0.30, 0.95, f));
}
