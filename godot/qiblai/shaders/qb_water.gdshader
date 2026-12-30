shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// QIBLAI ARCHITECTURAL WATER: lotus pools, ablution basins, turquoise rills, cobalt reflecting courts.
// Rich layered translucent depth, gentle organic ripples, subtle caustics, and quiet nocturnal sky/lantern reflections.
uniform sampler2D bed : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 bed_tile = vec2(1.6, 1.6);
uniform vec3 bed_tint = vec3(0.16, 0.56, 0.54);
uniform vec3 body_col = vec3(0.012, 0.068, 0.078);
uniform float clarity = 0.52;
uniform vec2 flow = vec2(0.0, 0.0);
uniform float ripple = 0.036;
uniform float scale = 1.75;
uniform float caustic_k = 0.42;
uniform float rough_val = 0.055;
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
	float h = gn(q + vec2(TIME * 0.16, -TIME * 0.12));
	h += 0.42 * gn(q * 2.3 + vec2(-TIME * 0.24, TIME * 0.20) + 5.1);
	h += 0.16 * gn(q * 5.2 + vec2(TIME * 0.38, TIME * 0.32) + 11.7);
	return h;
}

void fragment() {
	vec2 p = UV;
	float e = 0.04;
	float h0 = wave_h(p);
	float hx = (wave_h(p + vec2(e, 0.0)) - h0) / e;
	float hz = (wave_h(p + vec2(0.0, e)) - h0) / e;
	vec2 g = vec2(hx, hz);
	float dist_fade = 1.0 - clamp(length(CAMERA_POSITION_WORLD - wp) / 140.0, 0.0, 0.72);
	NORMAL_MAP = vec3(clamp(0.5 - g * ripple * dist_fade, 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = 1.0;

	// Subtle organic depth mottle across pool bed (avoids flat uniform wallpaper tile!)
	float depth_mottle = 0.78 + 0.30 * gn(wp.xz * 0.14);
	vec2 buv = (p + g * ripple * 0.65) / bed_tile;
	vec3 under = texture(bed, buv).rgb * bed_tint * depth_mottle;
	float cnet = pow(clamp(0.5 + 0.5 * sin((p.x * 4.8 + g.x * 2.2 + TIME * 0.8)) * cos((p.y * 5.0 + g.y * 2.2 - TIME * 0.7)), 0.0, 1.0), 3.2);
	under *= 0.74 + caustic_k * (1.0 - 0.72 * night_mix) * cnet * 1.15;

	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fres = pow(1.0 - ndv, 3.0);
	vec3 deep = body_col * mix(1.0, 0.48, night_mix);
	float cl = clarity * mix(1.0, 0.42, night_mix);
	ALBEDO = mix(mix(deep, under, cl * (1.0 - 0.50 * fres)), deep * 0.55, fres * 0.70);
	ROUGHNESS = rough_val;
	SPECULAR = 0.78;
	METALLIC = 0.04;
}
