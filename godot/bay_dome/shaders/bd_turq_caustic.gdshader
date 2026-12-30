shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Luminous turquoise mirror-pool & submerged grotto water with animated caustics and sky-coupled night underwater glow.
// Opaque so Godot SSR & ReflectionProbes paint sharp reflections of the dome & chandelier across the surface!

uniform sampler2D bed_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 deep_col = vec3(0.010, 0.14, 0.19);
uniform vec3 bed_tint = vec3(0.28, 0.78, 0.84);
uniform vec3 caustic_col = vec3(0.16, 0.90, 0.92);
uniform float night_w = 0.0;
uniform float night_caustic = 0.95;    // underwater turquoise illumination at night
uniform float ripple_k = 0.022;
uniform float bed_tile = 1.8;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float wave_h(vec2 p, float t) {
	float a = sin(p.x * 2.4 + t * 1.1) * cos(p.y * 2.1 - t * 0.85);
	float b = sin((p.x + p.y) * 3.9 - t * 1.45) * 0.55;
	float c = cos((p.x * 1.3 - p.y * 2.7) * 2.6 + t * 1.8) * 0.35;
	// Subtle concentric fountain ripple around origin
	float r = length(wpos.xz);
	float ring = sin(r * 7.5 - t * 3.2) * exp(-r * 0.16) * 0.45;
	return a + b + c + ring;
}

void fragment() {
	vec2 p = wpos.xz;
	float t = TIME;
	float e = 0.04;
	float h0 = wave_h(p, t);
	float hx = (wave_h(p + vec2(e, 0.0), t) - h0) / e;
	float hz = (wave_h(p + vec2(0.0, e), t) - h0) / e;

	NORMAL_MAP = vec3(clamp(0.5 - vec2(hx, hz) * ripple_k, 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = 1.0;

	vec2 refr = p + vec2(hx, hz) * 0.06;
	vec3 bed = texture(bed_tex, refr / bed_tile).rgb * bed_tint;

	// Shimmering caustic web
	float c1 = abs(sin(refr.x * 3.4 + sin(refr.y * 2.7 + t * 1.3)));
	float c2 = abs(cos(refr.y * 3.8 - cos(refr.x * 2.9 - t * 1.1)));
	float caust = pow(clamp(1.0 - min(c1, c2), 0.0, 1.0), 3.0);

	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fres = pow(1.0 - ndv, 4.0);

	vec3 col = mix(mix(deep_col, bed, 0.62), deep_col * 0.5, fres);
	col += caustic_col * caust * mix(0.28, 0.48, night_w);

	ALBEDO = col;
	// Underwater turquoise caustics light the pool and grotto from beneath at night!
	EMISSION = (bed * 0.35 + caustic_col * (0.25 + caust * 0.85)) * night_w * night_caustic * (1.0 - fres * 0.55);
	ROUGHNESS = 0.025;
	METALLIC = 0.02;
	SPECULAR = 0.75;
}
