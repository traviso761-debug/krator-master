// lib/klight_horizon: the ranges' shadow, on its own for a shader that writes its own light() (grass_sward.gdshader); lib/klight
// includes it. atm_sun_dir must be declared before it (atmos.gdshaderinc or lib/khorizon.gdshaderinc).
#ifndef K_LIGHT_HORIZON_INC
#define K_LIGHT_HORIZON_INC

// the ranges' shadow past the sun's shadow map (SHADER-PARITY.md, horizon shade): krator/khorizon_march.gd puts the region's
// 128 m height layer up as k_hz_h, its first texel's centre in the local frame and 1 / cell in k_hz_box; from the point,
// 22 samples toward the sun's azimuth (256 m to 46 km, each 1.28 times the last) find the steepest rise, and the sun is
// cut as it sinks under it (soft by a slope's width that grows as the sun climbs). 1 with the sun high or set, off the
// layer, or with k_hz_on 0 (every scene but the open world; --no-horizon)
global uniform sampler2D k_hz_h : filter_linear, repeat_disable;
global uniform vec4 k_hz_box;
global uniform float k_hz_on;

// (from: the first sample's way off and how many; every sample is 1.28 times as far as the last)
float klight_horizon_from(vec3 wp, float d, int steps) {
	if (k_hz_on < 0.5) return 1.0;
	vec3 s = normalize(atm_sun_dir);
	float hl = length(s.xz);
	if (s.y <= 0.0 || hl < 1e-4) return 1.0;
	float sun_tan = s.y / hl;
	if (sun_tan > 1.2) return 1.0;
	vec2 dir = s.xz / hl;
	vec2 size = vec2(textureSize(k_hz_h, 0));
	float best = -1.0;
	for (int i = 0; i < steps; i++) {
		vec2 uv = ((wp.xz + dir * d - k_hz_box.xy) * k_hz_box.z + 0.5) / size;
		if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) break;
		float h = textureLod(k_hz_h, uv, 0.0).r;
		best = max(best, (h - wp.y) / d);
		d *= 1.28;
	}
	float soft = 0.027 * (1.0 + min(sun_tan * sun_tan, 4.0));
	return smoothstep(best - soft, best + soft, sun_tan);
}

float klight_horizon(vec3 wp) {
	return klight_horizon_from(wp, 256.0, 22);
}

// THE HILLSIDE'S OWN SHADE, for what stands a few metres over ground that climbs so (metres a metre along x and z) past the sun's shadow map: a slope
// turned from the sun shades its ledges and its shrubs too, and the march above first looks 256 m away, over the brow of many a hill
float klight_lee(vec2 climb) {
	return atm_sun_dir.y <= 0.0 ? 1.0 : smoothstep(-0.05, 0.10, dot(normalize(vec3(-climb.x, 1.0, -climb.y)), normalize(atm_sun_dir)));
}

#endif
