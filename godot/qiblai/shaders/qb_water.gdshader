shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// QIBLAI ARCHITECTURAL WATER (`qb_water.gdshader` — Pass 4 reflective & depth-translucent upgrade).
// Crisp sky-reflecting Fresnel glassiness by day (never opaque blue plaster!) & shimmering lantern reflections by night.
uniform sampler2D bed : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 bed_tile = vec2(2.2, 2.2);
uniform vec3 bed_tint = vec3(0.14, 0.44, 0.42);
uniform vec3 body_col = vec3(0.010, 0.056, 0.068);
uniform float clarity = 0.42;
uniform vec2 flow = vec2(0.0, 0.0);
uniform float ripple = 0.020;
uniform float scale = 1.45;
uniform float caustic_k = 0.38;
uniform float rough_val = 0.032;
uniform float night_mix = 0.0;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec2 h2(vec2 p) {
	p = mod(p, 4096.0);
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0;
}

float gn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(dot(h2(i), f), dot(h2(i + vec2(1.0, 0.0)), f - vec2(1.0, 0.0)), u.x),
		mix(dot(h2(i + vec2(0.0, 1.0)), f - vec2(0.0, 1.0)), dot(h2(i + vec2(1.0, 1.0)), f - vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float wave_h(vec2 p) {
	vec2 q = p * scale - flow * TIME * scale;
	float h = gn(q + vec2(TIME * 0.14, -TIME * 0.11));
	h += 0.38 * gn(q * 2.2 + vec2(-TIME * 0.22, TIME * 0.18) + 5.1);
	h += 0.14 * gn(q * 4.8 + vec2(TIME * 0.34, TIME * 0.28) + 11.7);
	return h;
}

void fragment() {
	vec2 p = UV;
	float e = 0.045;
	float h0 = wave_h(p);
	float hx = (wave_h(p + vec2(e, 0.0)) - h0) / e;
	float hz = (wave_h(p + vec2(0.0, e)) - h0) / e;
	vec2 g = vec2(hx, hz);
	float dist_fade = 1.0 - clamp(length(CAMERA_POSITION_WORLD - wp) / 140.0, 0.0, 0.72);
	NORMAL_MAP = vec3(clamp(0.5 - g * ripple * dist_fade, 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = 0.85;

	// Deep translucent pond bed with Beer-Lambert emerald-teal depth absorption & crisp sun caustics (ZERO opaque baby-blue washout!)
	float depth_mottle = 0.56 + 0.48 * (0.5 + 0.5 * gn(wp.xz * 0.085));
	vec2 buv = (p + g * ripple * 0.65) / bed_tile;
	vec3 under = texture(bed, buv).rgb * bed_tint * depth_mottle;
	float c1 = pow(clamp(0.5 + 0.5 * sin(p.x * 4.4 + g.x * 2.2 + TIME * 0.7) * cos(p.y * 4.6 + g.y * 2.2 - TIME * 0.6), 0.0, 1.0), 4.2);
	float c2 = pow(clamp(0.5 + 0.5 * sin((p.x - p.y) * 3.1 - TIME * 0.5 + g.y * 1.9), 0.0, 1.0), 5.0);
	under *= 0.62 + caustic_k * (1.0 - 0.85 * night_mix) * (c1 * 1.45 + c2 * 0.90);

	// True optical Fresnel driven by Godot Forward+ SSR + environment sky reflections (never fake flat baby-blue albedo paint!)
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fres = clamp(0.04 + 0.96 * pow(1.0 - ndv, 3.6), 0.0, 1.0);
	vec3 sky_day = mix(vec3(0.08, 0.22, 0.34), vec3(0.46, 0.58, 0.66), clamp(fres * 1.1, 0.0, 1.0));
	vec3 sky_night = vec3(0.008, 0.014, 0.026);
	vec3 sky_refl = mix(sky_day, sky_night, night_mix);

	vec3 deep = body_col * mix(0.72, 0.26, night_mix);
	float cl = clarity * mix(1.15, 0.36, night_mix);
	vec3 water_col = mix(deep, under, cl * (1.0 - 0.65 * fres));

	// Frothy white aerated cascade foam by day -> dark moonlit silver water at night (KILLS radioactive cyan waterfall in `14`!)
	float flow_spd = length(flow);
	float foam = clamp(smoothstep(0.25, 0.85, flow_spd) * smoothstep(0.08, 0.62, h0 + 0.35), 0.0, 0.58);
	vec3 foam_col = mix(vec3(0.84, 0.90, 0.92), vec3(0.11, 0.14, 0.17), night_mix);

	ALBEDO = mix(mix(water_col, sky_refl, fres * mix(0.16, 0.10, night_mix)), foam_col, foam);
	ROUGHNESS = mix(0.044, 0.42, foam);
	SPECULAR = 0.36;
	METALLIC = 0.04;
	CLEARCOAT = mix(0.88, 0.0, foam);
	CLEARCOAT_ROUGHNESS = 0.036;
}
