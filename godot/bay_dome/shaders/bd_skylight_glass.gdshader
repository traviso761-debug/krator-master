shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, specular_schlick_ggx;
// Ribbed crystal skylight glass for the 16 glass gores & oculus of the Pleasure Dome of the Bay.
// Crisp airy crystal by day; radiates Sultan's electrified warm golden glow across Lake Erehwon at night!

uniform vec3 day_tint = vec3(0.74, 0.89, 0.94);
uniform vec3 night_tint = vec3(1.0, 0.76, 0.36);
uniform float night_w = 0.0;        // 0.0 in bright day, 1.0 at night (sky-coupled)
uniform float night_energy = 1.65;  // glowing gemstone brightness at night
uniform float rib_freq = 14.0;      // subtle crystal fluting ribs per metre across gore

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	float ndv = clamp(dot(n, VIEW), 0.0, 1.0);
	float fresnel = pow(1.0 - ndv, 3.2);

	// Fine crystal fluting along UV.x + razor-thin mullion cross-bars along UV.y
	float flute = sin(UV.x * rib_freq * 6.283185) * 0.04;
	float mullion = smoothstep(0.986, 0.996, abs(sin(UV.y * 1.15)));

	// Lower glass near dome springing glows warmer from cove uplights at night
	float h_band = clamp((wpos.y - 24.5) / 17.0, 0.0, 1.0);
	float cove_boost = mix(1.45, 0.72, h_band);

	vec3 base_albedo = mix(day_tint * 0.42, vec3(0.08, 0.08, 0.09), mullion);
	float base_alpha = mix(0.14 + 0.42 * fresnel + abs(flute) * 0.5, 0.82, mullion);
	// Slightly higher alpha at night so the glowing golden dome reads richly from across Lake Erehwon
	float alpha_out = mix(base_alpha, clamp(base_alpha + 0.36 * (1.0 - mullion), 0.0, 0.90), night_w);

	ALBEDO = base_albedo;
	ALPHA = alpha_out;
	EMISSION = night_tint * night_w * night_energy * cove_boost * (0.45 + 0.55 * fresnel + abs(flute) * 1.2) * (1.0 - mullion);
	ROUGHNESS = mix(0.04 + abs(flute) * 0.3, 0.35, mullion);
	METALLIC = mix(0.05, 0.85, mullion);
	SPECULAR = 0.82;
}
