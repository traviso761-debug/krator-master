shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// PRISMATIC OCULUS LIGHT SHAFTS: soft additive beams descending from the stained-glass lantern drum onto the Broken Wheel floor.
uniform vec3 beam_color = vec3(1.0, 0.82, 0.52);
uniform float intensity = 0.16;
uniform float night_scale = 0.55;
uniform float night_mix = 0.0;

void fragment() {
	// UV.y = 0 at top (window), 1 at bottom (floor); UV.x = 0..1 across beam width
	float along = smoothstep(0.0, 0.14, UV.y) * smoothstep(1.0, 0.18, UV.y);
	float across = sin(clamp(UV.x, 0.0, 1.0) * 3.14159265);
	across = pow(max(across, 0.0), 1.6);
	float edge = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.65);
	float shimmer = 0.90 + 0.10 * sin(UV.x * 14.0 + TIME * 0.35) * cos(UV.y * 5.0 - TIME * 0.2);
	float k = intensity * mix(1.0, night_scale, night_mix);
	float a = along * across * edge * shimmer * k;
	ALBEDO = beam_color * a;
	ALPHA = clamp(a, 0.0, 0.85);
}
