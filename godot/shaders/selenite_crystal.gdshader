shader_type spatial;
render_mode blend_mix, depth_prepass_alpha, cull_back, specular_schlick_ggx;

// Giant Monoclinic Selenite / Gypsum Crystal Shader (`godot/shaders/selenite_crystal.gdshader`)
// Faithfully implements Naica / Hearth-Hold & Marble-Hall selenite optics:
//   - Blurred screen-space internal refraction through milky-clear gypsum cleavage planes
//   - Longitudinal monoclinic crystal growth striations & micro-facet normal detail
//   - Grazing-angle Fresnel path-length scattering driven by viewer headlamp proximity,
//     overhead vent daylight shafts (`INSTANCE_CUSTOM.r`), and warm 55 C feeder-well glow (`INSTANCE_CUSTOM.g`)

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D selenite_alb : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D selenite_nrm : hint_normal, filter_linear_mipmap, repeat_enable;

uniform vec4 body_tint : source_color = vec4(0.84, 0.90, 0.88, 0.88);
uniform vec3 scatter_cool : source_color = vec3(0.80, 0.91, 0.87);
uniform vec3 scatter_warm : source_color = vec3(1.00, 0.72, 0.40);
uniform float base_roughness : hint_range(0.05, 0.65) = 0.15;
uniform float refraction_strength : hint_range(0.0, 0.12) = 0.032;
uniform float lamp_enabled : hint_range(0.0, 1.0) = 1.0;
uniform float vent_daylight : hint_range(0.0, 1.5) = 1.0;
uniform float well_glow_strength : hint_range(0.0, 1.5) = 0.85;
uniform float scatter_gain : hint_range(0.0, 2.5) = 1.0;
uniform float striation_freq : hint_range(2.0, 40.0) = 16.0;

varying float v_vent_glow;
varying float v_well_glow;
varying float v_seed_var;
varying vec3 v_local_pos;
varying vec3 v_world_pos;

float c2_fade(float t) {
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
}

float hash21(vec2 p) {
	vec2 q = mod(p, 4096.0);
	return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = vec2(c2_fade(f.x), c2_fade(f.y));
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void vertex() {
	v_vent_glow = INSTANCE_CUSTOM.r;
	v_well_glow = INSTANCE_CUSTOM.g;
	v_seed_var = INSTANCE_CUSTOM.b;
	v_local_pos = VERTEX;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Longitudinal monoclinic cleavage striations along the crystal growth axis (`UV.y`)
	vec2 uv_tex = vec2(UV.x * 2.0 + v_seed_var * 1.7, UV.y * 0.85);
	vec3 tex_c = texture(selenite_alb, uv_tex).rgb;
	float stria = 0.5 + 0.5 * sin((UV.x * striation_freq + v_seed_var * 9.0) * 6.2831853 + noise2(uv_tex * 6.0) * 2.2);
	float veil = noise2(vec2(UV.x * 5.0, UV.y * 3.2 + v_seed_var * 13.0));

	NORMAL_MAP = texture(selenite_nrm, uv_tex * 1.6).rgb;
	NORMAL_MAP_DEPTH = 0.55;

	float ndotv = clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
	float th = 1.0 - ndotv;
	float fresnel = pow(th, 3.2);

	// Internal blurred transmission through the crystal prism
	vec2 refr_uv = clamp(SCREEN_UV + NORMAL.xy * refraction_strength * (0.45 + 0.55 * th), vec2(0.002), vec2(0.998));
	float milkiness = clamp(0.28 + 0.34 * veil + 0.16 * stria, 0.18, 0.82);
	vec3 behind = textureLod(screen_tex, refr_uv, mix(1.2, 3.4, milkiness)).rgb;

	vec3 crystal_albedo = mix(tex_c * body_tint.rgb, vec3(0.94, 0.97, 0.96), 0.30 * stria);
	ALBEDO = mix(behind * body_tint.rgb * 1.08, crystal_albedo, milkiness * 0.72 + 0.22 * fresnel);

	ROUGHNESS = clamp(base_roughness + 0.10 * veil - 0.04 * stria, 0.08, 0.36);
	METALLIC = 0.03;
	SPECULAR = 0.68;

	// Grazing-angle internal optical light-piping from headlamp, vent daylight shafts, and 55 C feeder wells
	float view_dist = length(CAMERA_POSITION_WORLD - v_world_pos);
	float lamp = lamp_enabled * exp(-view_dist / 30.0);
	float vent_term = v_vent_glow * vent_daylight;
	float well_term = v_well_glow * well_glow_strength;

	float path_k = 0.24 + 0.76 * th * th;
	vec3 sss_rad = scatter_cool * ((0.035 + 0.72 * lamp + 0.95 * vent_term) * path_k + 0.55 * lamp * pow(th, 4.5))
		+ scatter_warm * (well_term * (0.30 + 0.70 * th * th));
	EMISSION = sss_rad * scatter_gain * (0.86 + 0.24 * stria);

	ALPHA = clamp(body_tint.a + 0.12 * fresnel, 0.82, 0.98);
}
