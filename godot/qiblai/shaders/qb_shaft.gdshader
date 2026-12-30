shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// PRISMATIC OCULUS LIGHT SHAFTS: luminous volumetric cathedral shafts descending from the 8 stained-glass windows onto the Broken Wheel.
uniform vec3 beam_color = vec3(1.0, 0.82, 0.52);
uniform float intensity = 0.54;
uniform float night_scale = 0.80;
uniform float night_mix = 0.0;

void fragment() {
	// UV.y = 0 at top (window), 1 at bottom (floor); UV.x = 0..1 across beam width
	float along = smoothstep(0.0, 0.10, UV.y) * smoothstep(1.0, 0.12, UV.y);
	float core_fade = mix(1.0, 0.48, UV.y);
	float across = sin(clamp(UV.x, 0.0, 1.0) * 3.14159265);
	across = pow(max(across, 0.0), 1.35);
	float vdot = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float edge = mix(0.42, 1.0, pow(vdot, 0.55));
	float rays = 0.82 + 0.18 * sin(UV.x * 18.8495 + UV.y * 2.5);
	float mote = 0.92 + 0.08 * sin(UV.x * 29.0 + TIME * 0.45) * cos(UV.y * 19.0 - TIME * 0.30);
	float k = intensity * mix(1.0, night_scale, night_mix);
	float a = along * core_fade * across * edge * rays * mote * k;
	ALBEDO = beam_color * a;
	ALPHA = clamp(a, 0.0, 0.90);
}
