// Rain rings on water (core/water's W.RIPPLE; twin KWater.rain_ripple and rain_normal, krator/water.gd): where it rains,
// drops land on two lattices of cells (0.6 m and 0.37 m), each cell's drop a ring that spreads to 0.9 of a cell and
// fades. How many cells are lit is the rain (the global atm_rain, 0..1, which krator/atmos.gd writes each frame), so a
// water shader that includes this and ends its normal in wk_rain_n rings under any rain with nothing set by a scene.
//   n = wk_rain_n(n, p);      n the surface's normal (y up, the water's own frame), p its world xz in metres
// Dry (atm_rain 0): the normal is returned as it came, at the cost of one comparison.
// The clock is atm_wave_t, which wraps at the wave period: wk_rain_c is a whole number of ring cycles a period over the
// period (KWater's round(period / 0.9) / period; 667 / 600 for the 600 s every export has), so the rings do not jump there.
// Past a few metres a pixel a ring is finer than a pixel: the rings fade out there (the twin does not, it has no pixel).
#ifndef K_WATER_RAIN
#define K_WATER_RAIN
#include "res://shaders/lib/water_kinds.gdshaderinc"

global uniform float atm_rain;
uniform float wk_rain_c = 1.1116667;

vec2 wk_rain_g(vec2 p) {
	if (atm_rain <= 0.0) {
		return vec2(0.0);
	}
	float fw = max(fwidth(p.x), fwidth(p.y));
	float keep = 1.0 - smoothstep(0.06, 0.24, fw);
	if (keep <= 0.0) {
		return vec2(0.0);
	}
	vec2 g = vec2(0.0);
	for (int o = 0; o < 2; o++) {
		float cell_m = o == 0 ? 0.6 : 0.37;
		vec2 q = p / cell_m;
		vec2 cell = floor(q);
		float ph0 = atm_wave_t * wk_rain_c + float(o) * 0.37;
		for (int dy = -1; dy <= 1; dy++) {
			for (int dx = -1; dx <= 1; dx++) {
				vec2 c = cell + vec2(float(dx), float(dy));
				float h1 = wk_hash(c);
				float h2 = wk_hash(c + vec2(17.3, 4.1));
				float h3 = wk_hash(c + vec2(5.7, 31.9));
				float on = step(fract(h1 * 7.13 + h2 * 3.71), atm_rain);
				vec2 e = q - (c + vec2(0.25) + 0.5 * vec2(h1, h2));
				float r = length(e);
				float ph = fract(ph0 + h3);
				float u = r - ph * 0.9;
				float sv = sin(6.283185307 * 2.5 * u) * exp(-u * u * 60.0) * (1.0 - ph) * (1.0 - ph) * on;
				if (r > 1.0e-4) {
					g += e * (sv / r);
				}
			}
		}
	}
	return g * (0.45 * smoothstep(0.0, 0.15, atm_rain) * keep);
}

vec3 wk_rain_n(vec3 n, vec2 p) {
	if (atm_rain <= 0.0) {
		return n;
	}
	vec2 g = wk_rain_g(p);
	float ny = max(n.y, 1.0e-3);
	return normalize(vec3(n.x / ny - g.x, 1.0, n.z / ny - g.y));
}
#endif
