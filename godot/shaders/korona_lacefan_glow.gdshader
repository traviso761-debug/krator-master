// Korona Night-Emissive Bioluminescent Lacefan & Carnivore-Lure Rim Shader
// (`res://shaders/korona_lacefan_glow.gdshader`).
// Drives tepui `lacefan` lantern fronds, monkeycup (`Korona_ManEaterPitcher`) nectar peristomes,
// `Korona_BearTrapJaw` / `Korona_CoilTendril` / `Korona_NumbThornFlower` lure glands, and
// `Korona_PunjiPitMembrane` spore rims. Uses `atm_time` and `atm_night` from `atmos.gdshaderinc`
// so bioluminescence dims naturally in bright noon sun and blooms strongly across dusk/night/fog.
// Ground-contact vertices (`VERTEX.y <= 0.05`) are strictly pinned (`0.000 m` vertical/lateral sway).
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/kcolour.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform bool has_albedo_tex = true;
uniform bool has_normal_tex = true;
uniform bool has_orm_tex = true;

uniform vec3 base_tint : source_color = vec3(0.86, 0.94, 0.88);
uniform vec3 glow_primary : source_color = vec3(0.16, 0.96, 0.78);
uniform vec3 glow_secondary : source_color = vec3(0.78, 0.24, 0.62);

uniform float day_glow_floor : hint_range(0.0, 1.0) = 0.24;
uniform float night_glow_boost : hint_range(0.5, 6.0) = 2.65;
uniform float pulse_speed : hint_range(0.1, 4.0) = 1.15;
uniform float vein_density : hint_range(1.0, 24.0) = 9.0;
uniform float rim_power : hint_range(0.8, 6.0) = 2.25;
uniform float normal_scale : hint_range(0.0, 2.5) = 1.0;
uniform float roughness_bias : hint_range(-0.5, 0.5) = -0.06;
uniform float lure_sway_amp : hint_range(0.0, 0.08) = 0.012;
uniform float backlight_strength : hint_range(0.0, 1.0) = 0.36;
uniform float night_override : hint_range(-1.0, 1.0) = -1.0;

varying vec3 v_local_pos;
varying vec3 v_world_pos;
varying float v_root_phase;

float klg_hash(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float klg_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = klg_hash(i);
	float b = klg_hash(i + vec2(1.0, 0.0));
	float c = klg_hash(i + vec2(0.0, 1.0));
	float d = klg_hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	v_root_phase = dot(origin, vec3(0.173, 0.097, 0.139));
	v_local_pos = VERTEX;

	// Pin base resting ring (`y <= 0.06 m`) strictly motionless so `min_y = 0.000` never penetrates ground.
	float h_mask = smoothstep(0.06, 0.48, VERTEX.y);
	float t = atm_time * pulse_speed + v_root_phase;
	vec2 wind_xz = atm_wind_at(origin.xz);
	float breath = sin(t * 1.7 + VERTEX.y * 2.6) * 0.65 + cos(t * 2.9 + VERTEX.x * 4.0) * 0.35;

	VERTEX.xz += (wind_xz * 0.25 + vec2( breath, -breath * 0.7 )) * (lure_sway_amp * h_mask);
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 alb_s = has_albedo_tex ? texture(albedo_tex, UV) : vec4(1.0);
	vec3 orm_s = has_orm_tex ? texture(orm_tex, UV).rgb : vec3(1.0, 0.44, 0.0);

	vec3 lin_alb = k_tex(max(alb_s.rgb, vec3(0.0))) * k_tex(base_tint);
	ALBEDO = k_albedo(lin_alb);

	if (has_normal_tex) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
		NORMAL_MAP_DEPTH = normal_scale;
	}
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}

	AO = clamp(orm_s.r, 0.35, 1.0);
	AO_LIGHT_AFFECT = 0.55;
	ROUGHNESS = clamp(orm_s.g + roughness_bias, 0.14, 0.95);
	METALLIC = clamp(orm_s.b, 0.0, 1.0);
	SPECULAR = 0.38;

	// Night-emissive bioluminescent envelope (`atm_night` from Atmos autoload, or `night_override` for tests).
	float night_k = (night_override >= 0.0) ? night_override : clamp(atm_night, 0.0, 1.0);
	float diel_gate = mix(day_glow_floor, night_glow_boost, night_k);

	float t = atm_time * pulse_speed + v_root_phase;
	float pulse = 0.68 + 0.32 * sin(t * 2.1 - v_local_pos.y * 2.8);

	// branching lacefan & monkeycup peristome nectar veins in UV + local height space
	vec2 v_uv = UV * vein_density;
	float n_a = klg_noise(v_uv + vec2(0.0, -t * 0.35));
	float n_b = klg_noise(v_uv * 2.15 + vec2(n_a * 1.4, t * 0.22));
	float rib = 0.5 + 0.5 * cos((UV.x * vein_density * 3.14159265) + (n_a - 0.5) * 3.2);
	float vein_mask = smoothstep(0.56, 0.92, 0.55 * rib + 0.45 * n_b);
	float upper_rim = smoothstep(0.10, 0.72, clamp(v_local_pos.y * 0.65 + (1.0 - UV.y) * 0.45, 0.0, 1.0));

	float ndv = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float rim = pow(1.0 - ndv, rim_power);

	vec3 c_pri = k_tex(glow_primary);
	vec3 c_sec = k_tex(glow_secondary);
	vec3 bio_col = mix(c_sec, c_pri, clamp(vein_mask * 0.72 + rim * 0.45, 0.0, 1.0));
	float bio_mask = clamp((vein_mask * 0.78 + rim * 0.68) * (0.35 + 0.65 * upper_rim), 0.0, 1.5);

	EMISSION = k_albedo(bio_col * (diel_gate * pulse * bio_mask));
	BACKLIGHT = k_albedo((lin_alb * 0.55 + bio_col * 0.45) * backlight_strength);
}
