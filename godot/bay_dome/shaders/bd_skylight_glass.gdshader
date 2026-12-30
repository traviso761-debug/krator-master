shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, specular_schlick_ggx;
// Ribbed crystal skylight glass for the 16 glass gores, oculus & panoramic windows of the Pleasure Dome of the Bay.
// Day (night_w = 0): crisp cool crystal glass letting sky-blue daylight & real sunbeams flood the Rotunda (ZERO warm glow!).
// Night (night_w = 1):
//   - Viewed from INSIDE the Rotunda: ultra-clear crystal with golden grazing Fresnel reflection so stars & Gas Giant shine right through!
//   - Viewed from OUTSIDE across Lake Erehwon: rich backlit warm-gold jewel radiance so the Pleasure Dome blazes across dark water!

uniform vec3 day_tint = vec3(0.76, 0.90, 0.97);
uniform vec3 night_tint = vec3(1.0, 0.76, 0.36);
uniform float night_w = 0.0;        // 0.0 in bright day, 1.0 at night (sky-coupled)
uniform float night_energy = 1.75;  // exterior glowing gemstone brightness at night
uniform float rib_freq = 14.0;      // subtle crystal fluting ribs per metre across gore

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	float ndv = clamp(dot(n, VIEW), 0.0, 1.0);
	float fresnel = pow(1.0 - ndv, 3.0);

	// Smooth camera-distance blend: 0.0 when standing inside the Rotunda, 1.0 when viewing from outside across the island/lake!
	float cam_r = length(CAMERA_POSITION_WORLD.xz);
	float in_y = step(7.2, CAMERA_POSITION_WORLD.y) * step(CAMERA_POSITION_WORLD.y, 43.0);
	float outside_w = mix(1.0, smoothstep(14.5, 17.5, cam_r), in_y);

	// Fine crystal fluting along UV.x + razor-thin mullion cross-bars along UV.y
	float flute = sin(UV.x * rib_freq * 6.283185) * 0.032;
	float mullion = smoothstep(0.988, 0.997, abs(sin(UV.y * 1.15)));

	// Lower glass near dome springing glows warmer from cove uplights when seen from outside
	float h_band = clamp((wpos.y - 24.5) / 17.0, 0.0, 1.0);
	float cove_boost = mix(1.42, 0.78, h_band);

	vec3 base_albedo = mix(day_tint * mix(0.28, 0.42, outside_w), vec3(0.08, 0.08, 0.09), mullion);

	// Crisp transparent crystal inside (day & night -> stars and ringed Gas Giant shine clearly through!)
	float alpha_in = mix(0.07 + 0.28 * fresnel + abs(flute) * 0.35, 0.78, mullion);
	// Exterior: clear cool crystal by day, richer backlit glowing gemstone pane at night!
	float alpha_out_day = mix(0.18 + 0.40 * fresnel + abs(flute) * 0.4, 0.82, mullion);
	float alpha_out_night = mix(0.48 + 0.36 * fresnel + abs(flute) * 0.4, 0.86, mullion);
	float alpha_out = mix(alpha_out_day, alpha_out_night, night_w);

	float final_alpha = mix(alpha_in, alpha_out, outside_w);

	// Emission is STRICTLY 0.0 when night_w == 0.0 (pure daylight!).
	// At night: delicate golden Fresnel/flute glint from inside; radiant golden backlit dome jewel from outside!
	vec3 em_in = night_tint * night_w * (0.04 + 0.42 * fresnel + abs(flute) * 0.85) * (1.0 - mullion);
	vec3 em_out = night_tint * night_w * night_energy * cove_boost * (0.52 + 0.48 * fresnel + abs(flute) * 1.1) * (1.0 - mullion);

	ALBEDO = base_albedo;
	ALPHA = final_alpha;
	EMISSION = mix(em_in, em_out, outside_w);
	ROUGHNESS = mix(0.03 + abs(flute) * 0.22, 0.35, mullion);
	METALLIC = mix(0.04, 0.85, mullion);
	SPECULAR = 0.86;
}
