// The shader library: hook 'breakup' (godot/README.md, "The shader library"). The twin of KMAT.breakupHook
// (core/materials/record/25-matlib-host.js), read from a material record's `breakup` {mix, macro, cell}: a world-space
// value noise of `cell` metres blends every map with a copy shifted by KM_OFF (up to `mix`), the same mask for colour,
// normal and roughness so they stay in register; a slower noise (cell * 2.7) varies the brightness by +-`macro`.
// The hash is sine-free (Hoskins' hash13), the same expression as three's kmH: fract(sin(large)) differed between GPUs.
// Pure functions: include anywhere.
#ifndef K_BREAKUP
#define K_BREAKUP

const vec2 KM_OFF = vec2(0.371, 0.613);

float km_h(vec3 q) { vec3 p = fract(q * 0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x + p.y) * p.z); }
float km_n(vec3 p) {
	vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(km_h(i), km_h(i + vec3(1., 0., 0.)), f.x), mix(km_h(i + vec3(0., 1., 0.)), km_h(i + vec3(1., 1., 0.)), f.x), f.y),
	           mix(mix(km_h(i + vec3(0., 0., 1.)), km_h(i + vec3(1., 0., 1.)), f.x), mix(km_h(i + vec3(0., 1., 1.)), km_h(i + vec3(1., 1., 1.)), f.x), f.y), f.z);
}

// the blend toward the shifted copy at world point wp: 0..mx
float bu_mask(vec3 wp, float mx, float cell) {
	return smoothstep(0.3, 0.7, km_n(wp / max(cell, 1e-3))) * mx;
}

// the brightness factor: 1 +- macro
float bu_bright(vec3 wp, float macro, float cell) {
	return 1.0 + macro * (km_n(wp / (max(cell, 1e-3) * 2.7) + 19.1) * 2.0 - 1.0);
}

// a map sampled with its shifted copy blended in by m (bu_mask)
vec4 bu_tex(sampler2D t, vec2 uv, float m) {
	return mix(texture(t, uv), texture(t, uv + KM_OFF), m);
}

// a normal map's tangent-space normal, blended the same way (reconstructs z from .rg so both RGB8 and 2-channel RGTC/BC5 maps work)
vec3 bu_normal(sampler2D t, vec2 uv, float m) {
	vec2 xy = mix(texture(t, uv).rg, texture(t, uv + KM_OFF).rg, m) * 2.0 - 1.0;
	return normalize(vec3(xy, sqrt(max(0.0, 1.0 - min(dot(xy, xy), 1.0)))));
}
#endif
