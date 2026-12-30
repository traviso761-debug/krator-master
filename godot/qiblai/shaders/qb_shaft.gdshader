shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// PRISMATIC OCULUS LIGHT SHAFTS (`qb_shaft.gdshader` — Pass 5 SnKit.panel UV fix!).
// NOTE: SnKit.panel() encodes UV.x = pid + [0..1] and UV.y = 0 at top -> 1 at bottom!
// Luminous colored prismatic cathedral shafts descending by day (`05`); faint moonlit incense haze at night (`06`).
uniform vec3 beam_color = vec3(1.0, 0.82, 0.52);
uniform float intensity = 0.40;
uniform float night_scale = 0.0;
uniform float night_mix = 0.0;

void fragment() {
	float k = intensity * mix(1.0, night_scale, night_mix);
	if (k < 0.004) discard;
	float ux = fract(UV.x);
	float uy = clamp(UV.y, 0.0, 1.0);
	float along = smoothstep(0.0, 0.28, uy) * smoothstep(1.0, 0.18, uy);
	float core_fade = mix(0.84, 0.24, uy);
	float across = sin(ux * 3.14159265);
	across = pow(max(across, 0.0), 3.6);
	float vdot = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float edge = smoothstep(0.24, 0.78, vdot);
	// True prismatic spectral band dispersion + drifting sacred incense dust motes (`05` Rainbow Temple!)
	float rays = 0.82 + 0.18 * sin(ux * 18.8495 + uy * 2.2);
	float mote = 0.84 + 0.16 * sin(ux * 37.0 + TIME * 0.45) * cos(uy * 29.0 - TIME * 0.30);
	vec3 prism_shift = vec3(
		0.82 + 0.32 * sin(ux * 6.283 + 0.0),
		0.82 + 0.32 * sin(ux * 6.283 + 2.094),
		0.82 + 0.32 * sin(ux * 6.283 + 4.188)
	);
	vec3 spec_col = mix(beam_color, beam_color * prism_shift * 1.18, 0.42);
	float a = along * core_fade * across * edge * rays * mote * k;
	if (a < 0.003) discard;
	ALBEDO = spec_col * 1.65;
	ALPHA = clamp(a, 0.0, 0.19);
}
