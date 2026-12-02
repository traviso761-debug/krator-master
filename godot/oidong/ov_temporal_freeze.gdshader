shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

// Temporal Freezing Status shader (Longsong Procrastinator field):
// Applies a gravitational/temporal redshift + washed-out ghostly fade to frozen extraplanar entities
// while the Procrastinator remains intact. Automatically receives Skeleton3D skinning in Godot 4.

uniform sampler2D albedo_tex : source_color, hint_default_white;
uniform bool has_albedo = false;
uniform vec4 base_color : source_color = vec4(0.75, 0.72, 0.70, 1.0);
uniform float freeze_amount : hint_range(0.0, 1.0) = 1.0;
uniform float fade_alpha : hint_range(0.15, 1.0) = 0.62;
uniform float redshift_strength : hint_range(0.0, 1.0) = 0.92;

void fragment() {
	vec4 tex = has_albedo ? texture(albedo_tex, UV) : vec4(1.0);
	vec3 src = tex.rgb * base_color.rgb;
	float lum = dot(src, vec3(0.299, 0.587, 0.114));

	// Temporal Doppler redshift: compress blue/green channels down into faded deep crimson / rust-red
	vec3 redshifted = vec3(
		clamp(lum * 1.12 + src.r * 0.28 + 0.10, 0.0, 1.0),
		clamp(lum * 0.22 + src.g * 0.08, 0.0, 1.0),
		clamp(lum * 0.14 + src.b * 0.05, 0.0, 1.0)
	);
	// Wash out / fade contrast as if viewed through 10,000x slowed light
	vec3 faded = mix(redshifted, vec3(0.42, 0.14, 0.11), 0.36);
	vec3 col = mix(src, faded, freeze_amount * redshift_strength);

	float ndv = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float fresnel = pow(1.0 - ndv, 2.2);

	ALBEDO = col;
	ROUGHNESS = 0.78;
	METALLIC = 0.05;
	EMISSION = vec3(0.48, 0.07, 0.05) * (0.28 + 0.72 * fresnel) * freeze_amount;
	ALPHA = mix(1.0, clamp(fade_alpha + fresnel * 0.28, 0.35, 0.92), freeze_amount);
}
