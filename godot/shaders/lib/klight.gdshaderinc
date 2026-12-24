// lib/klight: the engine's own light written out, so a shader can scale the sun by what three.js scales it by.
// (SHADER-PARITY.md row 1, 2026-12-14.) A spatial shader with no light() is lit by Godot's built-in Burley diffuse,
// Schlick-GGX specular and back light, and nothing can reach the sun's term alone; the HTML pages multiply
// directLight.color by the sky's clouds (core/atmos/host/89-atmos-h-skyhost.js ATMOS.cloudShade, the KHOOK layer
// 'atmos-cloudshade-<porosity>' on every lit material the biome core and core/world make). So the shaders that need it
// define light() as klight_std(...) and multiply ATTENUATION for the sun by k_sun_shade, which their fragment() wrote.
//
//   varying float k_sun_shade; varying float k_specular;   // declared by this include
//   fragment(): k_sun_shade = klight_cloud((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz); k_specular = SPECULAR;
//   void light() { klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT,
//       VIEW_MATRIX, k_sun_shade), ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT); }
//
// klight_std is the twin of Godot 4.7's light_compute for diffuse_burley + specular_schlick_ggx (no rim, clearcoat or
// anisotropy: none of these shaders sets them); tests/shaders/klight_match_check.gd draws a ball with both and compares.
// The cloud term is atmCloudShade (shaders/atmos_cloudshade.gdshaderinc, generated from the sky's own GLSL), on the
// local frame's position: the sky's volume clouds march the same field from the camera's local position (krator/sky.gd
// uCamPos), so the shadows sit under the clouds drawn, and both move together when the origin is re-seated.
#ifndef K_LIGHT_INC
#define K_LIGHT_INC

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/atmos_cloudshade.gdshaderinc"
#include "res://shaders/lib/ksnow.gdshaderinc"

global uniform float k_cloud_shade_on;   // 0 off (the default: a scene that never sets it draws as before), 1 on

varying float k_sun_shade;
varying float k_specular;   // the material's SPECULAR, which light() cannot read: fragment() writes it (0.5 is the engine's default)

float klight_cloud(vec3 wp) {
	if (k_cloud_shade_on < 0.5) return 1.0;
	return atmCloudShade(wp, normalize(atm_sun_dir));
}

// the ranges' shadow past the sun's shadow map (SHADER-PARITY.md, horizon shade): krator/khorizon_march.gd puts the region's
// 128 m height layer up as k_hz_h, its first texel's centre in the local frame and 1 / cell in k_hz_box; from the point,
// 22 samples toward the sun's azimuth (256 m to 46 km, each 1.28 times the last) find the steepest rise, and the sun is
// cut as it sinks under it (soft by a slope's width that grows as the sun climbs). 1 with the sun high or set, off the
// layer, or with k_hz_on 0 (every scene but the open world; --no-horizon)
global uniform sampler2D k_hz_h : filter_linear, repeat_disable;
global uniform vec4 k_hz_box;
global uniform float k_hz_on;

float klight_horizon(vec3 wp) {
	if (k_hz_on < 0.5) return 1.0;
	vec3 s = normalize(atm_sun_dir);
	float hl = length(s.xz);
	if (s.y <= 0.0 || hl < 1e-4) return 1.0;
	float sun_tan = s.y / hl;
	if (sun_tan > 1.2) return 1.0;
	vec2 dir = s.xz / hl;
	vec2 size = vec2(textureSize(k_hz_h, 0));
	float best = -1.0;
	float d = 256.0;
	for (int i = 0; i < 22; i++) {
		vec2 uv = ((wp.xz + dir * d - k_hz_box.xy) * k_hz_box.z + 0.5) / size;
		if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) break;
		float h = textureLod(k_hz_h, uv, 0.0).r;
		best = max(best, (h - wp.y) / d);
		d *= 1.28;
	}
	float soft = 0.027 * (1.0 + min(sun_tan * sun_tan, 4.0));
	return smoothstep(best - soft, best + soft, sun_tan);
}

// the sun's shade at a point: the clouds' times the ranges'
float klight_sun(vec3 wp) {
	return klight_cloud(wp) * klight_horizon(wp);
}

// a directional light's attenuation times the shade (the sun's by day; at night the shade is 1, being worked out along
// the sun below the horizon, so the moons and the giant's shine are left as they are); lamps untouched
float klight_att(float att, bool is_dir, vec3 L, mat4 view_matrix, float shade) {
	return is_dir ? att * shade : att;
}

float klight_schlick(float u) {
	float m = clamp(1.0 - u, 0.0, 1.0);
	float m2 = m * m;
	return m2 * m2 * m;
}

void klight_std(vec3 N, vec3 L, vec3 V, vec3 light_color, float att, float roughness, float metallic, float spec_amount,
		float specular, vec3 albedo, vec3 backlight, inout vec3 diffuse_light, inout vec3 specular_light) {
	float NdotL = min(dot(N, L), 1.0);
	float cNdotL = max(NdotL, 0.0);
	float cNdotV = max(dot(N, V), 1e-4);
	vec3 H = normalize(V + L);
	float cNdotH = clamp(dot(N, H), 0.0, 1.0);
	float cLdotH = clamp(dot(L, H), 0.0, 1.0);
	if (metallic < 1.0) {
		float fd90_m1 = 2.0 * cLdotH * cLdotH * roughness - 0.5;
		float FdV = 1.0 + fd90_m1 * klight_schlick(cNdotV);
		float FdL = 1.0 + fd90_m1 * klight_schlick(cNdotL);
		float diffuse_nl = (1.0 / PI) * FdV * FdL * cNdotL;
		diffuse_light += light_color * diffuse_nl * att;
		diffuse_light += light_color * (vec3(1.0 / PI) - diffuse_nl) * backlight * att;
	}
	if (roughness > 0.0) {
		float a = roughness * roughness;
		float am = cNdotH * a;
		float k = a / (1.0 - cNdotH * cNdotH + am * am);
		float D = k * k * (1.0 / PI);
		float G = 0.5 / mix(2.0 * cNdotL * cNdotV, cNdotL + cNdotV, a);
		vec3 f0 = mix(vec3(0.16 * specular * specular), albedo, metallic);
		float f90 = clamp(dot(f0, vec3(50.0 * 0.33)), metallic, 1.0);
		vec3 F = f0 + (f90 - f0) * klight_schlick(cLdotH);
		specular_light += cNdotL * D * F * G * light_color * att * spec_amount;   // (no multi-scatter term: adding Karis's fit moved metals further
		// from the engine's own, tests/shaders/klight_match_check.gd; metals sit 1.4 % brighter in the mean, at the highlight only)
	}
}

#endif
