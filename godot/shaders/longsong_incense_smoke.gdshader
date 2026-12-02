// Longsong Monastery — Curling Translucent Juniper & Sandalwood Incense Smoke Ribbon Shader.
// Designed for crossed helical smoke ribbons or open plume cones rising from ritual braziers and censers.
// Mesh contract: UV.x = [0..1] across ribbon width (or around plume), UV.y = 0.0 at censer lip -> 1.0 at upper wisp tip.
shader_type spatial;
render_mode cull_disabled, depth_draw_never, blend_mix, shadows_disabled;

#include "res://shaders/kcolour.gdshaderinc"

uniform vec3 smoke_tint = vec3(0.74, 0.77, 0.84);
uniform vec3 underglow_color = vec3(0.96, 0.58, 0.24);
uniform float underglow_strength : hint_range(0.0, 3.0) = 0.65;
uniform float opacity : hint_range(0.0, 1.0) = 0.42;
uniform float rise_speed : hint_range(0.05, 2.5) = 0.36;
uniform float curl_amp : hint_range(0.0, 0.6) = 0.14;
uniform vec2 wind_drift = vec2(0.07, 0.025);

float smk_hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float smk_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(smk_hash(i), smk_hash(i + vec2(1.0, 0.0)), u.x),
		mix(smk_hash(i + vec2(0.0, 1.0)), smk_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float smk_fbm(vec2 p) {
	float v = 0.0;
	float a = 0.54;
	mat2 rot = mat2(vec2(0.84, 0.54), vec2(-0.54, 0.84));
	for (int i = 0; i < 4; i++) {
		v += a * smk_noise(p);
		p = rot * p * 2.03 + vec2(5.7, 13.1);
		a *= 0.50;
	}
	return v;
}

void vertex() {
	float h = clamp(UV.y, 0.0, 1.0);
	float env = smoothstep(0.0, 0.18, h) * pow(h, 0.85);
	float t = TIME * rise_speed;
	float ph = h * 6.5 - t * 2.8 + UV.x * 3.14159265;
	vec2 curl = vec2(
		sin(ph) + 0.45 * cos(ph * 1.9 + 1.2),
		cos(ph * 0.88 + 0.7) + 0.45 * sin(ph * 1.7 - 0.8)
	) * curl_amp * env;
	VERTEX.xz += curl + wind_drift * (h * h * 2.4);
	// Gentle plume expansion aloft
	VERTEX.xz *= (1.0 + 0.42 * h);
}

void fragment() {
	float h = clamp(UV.y, 0.0, 1.0);
	float t = TIME * rise_speed;

	// Domain-warped curling smoke wisps
	vec2 base_uv = vec2(UV.x * 2.6, h * 3.4 - t * 1.35);
	float warp = smk_fbm(base_uv + vec2(0.0, -t * 0.45));
	float wisp1 = smk_fbm(base_uv * 1.65 + vec2((warp - 0.5) * 1.55, -t * 0.65));
	float wisp2 = smk_fbm(vec2(UV.x * 5.2 - warp * 1.1, h * 6.2 - t * 2.05));
	float density = clamp(0.58 * wisp1 + 0.42 * wisp2, 0.0, 1.0);

	// Ribbon lateral taper + vertical birth/dissipation envelope
	float ribbon_edge = sin(clamp(UV.x, 0.0, 1.0) * 3.14159265);
	ribbon_edge = smoothstep(0.0, 0.55, ribbon_edge);
	float v_env = smoothstep(0.0, 0.12, h) * smoothstep(1.0, 0.36, h);

	vec3 vn = normalize(NORMAL);
	if (!FRONT_FACING) {
		vn = -vn;
	}
	NORMAL = vn;

	float filagree = smoothstep(0.30, 0.78, density + 0.16 * (1.0 - h));
	float warm_zone = exp(-h * 4.2) * underglow_strength;
	vec3 col_lin = mix(smoke_tint * (0.82 + 0.28 * density), underglow_color, clamp(warm_zone * 0.55, 0.0, 0.75));

	ALBEDO = k_albedo(col_lin);
	EMISSION = k_albedo(underglow_color * warm_zone * 0.38 * filagree);
	ROUGHNESS = 0.92;
	METALLIC = 0.0;
	SPECULAR = 0.04;
	ALPHA = clamp(opacity * ribbon_edge * v_env * filagree, 0.0, 0.85);
}
