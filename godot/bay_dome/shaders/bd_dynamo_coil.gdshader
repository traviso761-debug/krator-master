shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Sultan's Oil-Dynamo glowing wound-copper coils & electrical filament discharge (LORE.md:193).

uniform vec3 copper_col = vec3(0.76, 0.36, 0.16);
uniform vec3 arc_warm = vec3(1.0, 0.68, 0.24);
uniform vec3 arc_blue = vec3(0.24, 0.78, 1.0);
uniform float night_w = 0.0;
uniform float energy = 2.6;

void fragment() {
	float wind = 0.5 + 0.5 * sin(UV.y * 85.0);
	float pulse = 0.82 + 0.18 * sin(TIME * 6.5 + UV.y * 4.0);
	float spark = pow(max(0.0, sin(UV.x * 12.0 - TIME * 11.0) * cos(UV.y * 9.0 + TIME * 7.0)), 6.0);
	float power = mix(0.55, 1.35, night_w) * pulse;

	ALBEDO = copper_col * mix(0.7, 1.05, wind);
	METALLIC = 0.92;
	ROUGHNESS = mix(0.26, 0.42, wind);
	EMISSION = mix(arc_warm, arc_blue, spark * 0.65) * energy * power * (0.35 + 0.65 * wind + spark * 1.4);
}
