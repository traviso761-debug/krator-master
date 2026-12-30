shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// QIBLAI ELECTRIFIED GLASS & WINDOW GLOW: realistic frosted alabaster/amber glass by day, luminous warm electric glow at night.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 day_albedo = vec3(0.16, 0.17, 0.19);
uniform vec3 glow_col = vec3(1.0, 0.68, 0.34);
uniform float day_energy = 0.08;
uniform float night_energy = 3.8;
uniform float night_mix = 0.0;
uniform float tile = 1.0;
uniform float rim = 0.65;
uniform float flick = 0.0;

void fragment() {
	vec3 t = texture(alb, UV / tile).rgb;
	float l = dot(t, vec3(0.333));
	float fr = pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 0.75);
	float fl = 1.0 + flick * (0.05 * sin(TIME * 8.3 + NODE_POSITION_WORLD.x * 2.7) + 0.04 * sin(TIME * 5.1 + NODE_POSITION_WORLD.z * 2.1));
	float e = mix(day_energy, night_energy, night_mix);
	ALBEDO = mix(day_albedo * (0.7 + 0.6 * l), t * 0.45, clamp(e * 0.25, 0.0, 1.0));
	EMISSION = glow_col * e * fl * mix(rim, 1.0, fr) * mix(0.72, 1.18, l);
	ROUGHNESS = mix(0.18, 0.35, clamp(e * 0.25, 0.0, 1.0));
	SPECULAR = 0.55;
}
