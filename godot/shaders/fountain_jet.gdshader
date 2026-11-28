// Architectural fountain water plume, parabolic umbrella bell, and tier overflow curtain built on core/water
// (shaders/lib/water_kinds.gdshaderinc: wk_streak, wk_fall_foam, atm_wave_t).
// UV.x = 0..1 around circumference, UV.y = 0..1 along flow path from nozzle/lip (0.0) to impact foot (1.0).
// COLOR.r = flow speed multiplier, COLOR.g = base aeration (1 at crest/nozzle, 0 on smooth laminar bell),
// COLOR.b = thickness/opacity weight.
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never;

#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/water_kinds.gdshaderinc"

uniform vec3 water_tint = vec3(0.32, 0.62, 0.68);   // linear clear turquoise-sky water
uniform vec3 foam_tint = vec3(0.94, 0.97, 0.99);    // linear aerated white-water
uniform float opacity = 0.88;
uniform float flow_rate = 1.35;
uniform float flutter_amp = 0.014;

varying float v_aer;
varying float v_weight;

void vertex() {
	v_aer = COLOR.g;
	v_weight = COLOR.b;
	// Subtle live breakup flutter along normal, zeroed at nozzle/lip (UV.y = 0) so attachment stays watertight
	float env = sin(UV.y * 3.14159265) * clamp(UV.y * 2.2, 0.0, 1.0);
	float ph = TIME * 5.2 - UV.y * 9.0 + UV.x * 18.849556;
	float wob = (sin(ph) * 0.6 + cos(ph * 1.7 + 2.1) * 0.4) * flutter_amp * env;
	VERTEX += NORMAL * wob;
}

void fragment() {
	// Combine core/water's periodic fall streaks (atm_wave_t) with live real-time advection so both Hold and 1x look alive
	float t_live = TIME * flow_rate * 0.42;
	float u_wrap = fract(UV.x);
	float s1 = wk_noise_p(vec2(u_wrap * 18.0, fract(t_live - UV.y * 0.85) * 8.0), 8.0);
	float s2 = wk_noise_p(vec2(u_wrap * 42.0 + 3.7, fract(t_live * 1.65 - UV.y * 1.35) * 16.0), 16.0);
	float s_core = wk_streak(u_wrap, UV.y);
	float streak = 0.42 * s1 + 0.33 * s2 + 0.25 * s_core;

	float foam = clamp(wk_fall_foam(UV.y, streak) * 0.72 + v_aer * 0.55 + smoothstep(0.55, 0.92, streak) * 0.35, 0.0, 1.0);
	vec3 vn = normalize(NORMAL);
	if (!FRONT_FACING) {
		vn = -vn;
	}
	NORMAL = vn;
	float ndv = clamp(abs(dot(vn, VIEW)), 0.0, 1.0);
	float fresnel = 0.08 + 0.92 * pow(1.0 - ndv, 3.2);

	vec3 c_lin = mix(water_tint, foam_tint, clamp(foam + fresnel * 0.35, 0.0, 1.0));
	ALBEDO = k_albedo(c_lin);
	EMISSION = k_albedo(c_lin * (0.06 + 0.08 * foam));

	// Solid core at nozzle/lip, lacy aerated droplet breakup toward skirt bottom
	float head_hold = 1.0 - 0.28 * smoothstep(0.0, 0.25, UV.y);
	float foot_lace = mix(1.0, 0.45 + 0.55 * smoothstep(0.28, 0.78, streak), smoothstep(0.45, 1.0, UV.y));
	float alpha = opacity * v_weight * head_hold * foot_lace * (0.52 + 0.48 * smoothstep(0.18, 0.75, streak + v_aer * 0.4));
	ALPHA = clamp(alpha, 0.0, 0.96);
	ROUGHNESS = mix(0.10, 0.42, foam);
	METALLIC = 0.04;
	SPECULAR = mix(0.55, 0.95, fresnel);
}
