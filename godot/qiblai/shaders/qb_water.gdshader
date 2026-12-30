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
	float flow_spd = length(flow);
	float is_fall = smoothstep(0.30, 0.65, flow_spd);
	float e = 0.055;
	float h0 = wave_h(p * (is_fall > 0.5 ? vec2(2.6, 0.45) : vec2(1.0, 1.0)));
	float hx = (wave_h(p + vec2(e, 0.0)) - h0) / e;
	float hz = (wave_h(p + vec2(0.0, e)) - h0) / e;
	vec2 g = vec2(hx, hz);
	float dist_fade = 1.0 - clamp(length(CAMERA_POSITION_WORLD - wp) / 140.0, 0.0, 0.78);
	// Living alpine pond dual-frequency ripples (`0.017`) breaking glass-flat CGI mirror by day & stretching warm golden bridge reflections at night (`13`, `14`, `24`, `29`)!
	float rip_amp = mix(0.017, 0.034, is_fall);
	NORMAL_MAP = vec3(clamp(0.5 - g * rip_amp * dist_fade, 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = mix(0.62, 1.05, is_fall);

	// Detiled multi-scale submerged dark pond bed with organic shadow depth (KILLS repeating blue paisley wallpaper in `13`!)
	float depth_mottle = 0.50 + 0.50 * (0.5 + 0.5 * gn(wp.xz * 0.095 + vec2(3.1, 7.2)));
	float macro_var = 0.72 + 0.36 * (0.5 + 0.5 * gn(wp.xz * 0.028 - vec2(5.4, 2.1)));
	vec2 buv1 = (wp.xz + g * 0.08) / 5.4;
	vec2 buv2 = (wp.zx * 0.67 + vec2(1.7, 3.3)) / 9.2;
	vec3 under = mix(texture(bed, buv1).rgb, texture(bed, buv2).rgb, 0.5) * bed_tint * depth_mottle * macro_var;
	float c1 = pow(clamp(0.5 + 0.5 * sin(wp.x * 2.1 + g.x * 1.4 + TIME * 0.65) * cos(wp.z * 2.3 + g.y * 1.4 - TIME * 0.55), 0.0, 1.0), 4.6);
	under *= 0.68 + caustic_k * (1.0 - 0.82 * night_mix) * c1 * 1.35;

	// True optical Fresnel driven by Godot Forward+ SSR + realistic moonlit night sky & shallow pond-depth sheen (NEVER #000000 black ink void in `14`, `24`, `29`!)
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fres = clamp(0.05 + 0.95 * pow(1.0 - ndv, 3.6), 0.0, 1.0);
	vec3 sky_day = mix(vec3(0.06, 0.16, 0.24), vec3(0.42, 0.54, 0.64), clamp(fres * 1.05, 0.0, 1.0));
	// Deep luminous indigo-teal nocturnal sky reflection + subtle rippled wave-crest moonlight shimmer
	float crest_glint = smoothstep(0.32, 0.82, 0.5 + 0.5 * (hx * 0.7 + hz * 0.7));
	vec3 sky_night = mix(vec3(0.014, 0.026, 0.048), vec3(0.048, 0.072, 0.115), fres) + vec3(0.020, 0.028, 0.044) * crest_glint * fres;
	vec3 sky_refl = mix(sky_day, sky_night, night_mix);

	vec3 deep = body_col * mix(0.68, 0.55, night_mix) + vec3(0.006, 0.016, 0.026) * night_mix;
	float cl = clarity * mix(0.85, 0.42, night_mix);
	vec3 water_col = mix(deep, under, cl * (1.0 - 0.70 * fres));

	// Streaky falling cascade water sheets & aerated white splash froth by day -> soft moonlit silver foam by night!
	float streak = 0.5 + 0.5 * gn(vec2(p.x * 4.8 + wp.y * 0.6, p.y * 0.9 - TIME * 2.2));
	float streak2 = 0.5 + 0.5 * gn(vec2(p.x * 11.5, p.y * 1.8 - TIME * 3.4 + 4.1));
	float foam = clamp(is_fall * smoothstep(0.24, 0.74, streak * 0.6 + streak2 * 0.4), 0.0, 0.78);
	vec3 foam_col = mix(vec3(0.88, 0.93, 0.95), vec3(0.14, 0.18, 0.24), night_mix);

	ALBEDO = mix(mix(water_col, sky_refl, fres * mix(0.32, 0.58, night_mix)), foam_col, foam);
	// Soft nocturnal sky-bounce luminance preventing pure black water pools while preserving crisp SSR reflections of bridges & pavilions!
	EMISSION = mix(vec3(0.0), (sky_night * (0.28 + 0.55 * fres) + deep * 0.35 + foam_col * foam * 0.22), night_mix);
	ROUGHNESS = mix(mix(0.045, 0.068, night_mix), 0.36, foam);
	SPECULAR = mix(0.88, 0.78, night_mix);
	METALLIC = mix(0.12, 0.02, foam);
	CLEARCOAT = mix(0.85, 0.0, foam);
	CLEARCOAT_ROUGHNESS = mix(0.04, 0.07, night_mix);
}
