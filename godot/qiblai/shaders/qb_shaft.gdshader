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
	float along = smoothstep(0.0, 0.14, uy) * smoothstep(1.0, 0.12, uy);
	float core_fade = mix(1.0, 0.30, uy);
	float across = sin(ux * 3.14159265);
	across = pow(max(across, 0.0), 2.1);
	float vdot = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float edge = smoothstep(0.08, 0.52, vdot);
	float rays = 0.82 + 0.18 * sin(ux * 18.8495 + uy * 2.5);
	float mote = 0.92 + 0.08 * sin(ux * 29.0 + TIME * 0.45) * cos(uy * 19.0 - TIME * 0.30);
	float a = along * core_fade * across * edge * rays * mote * k;
	if (a < 0.003) discard;
	ALBEDO = beam_color * 1.85;
	ALPHA = clamp(a, 0.0, 0.36);
}
