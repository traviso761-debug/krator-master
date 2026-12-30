// WHAT IS PAINTED ON A PLATE: eight sets of them, and on each a rim, a wreath of petals, of scrolls or of scales, and a flower in the middle. Drawn once and used twice: on the
// plates themselves (cd_ware.gdshader) and on what has become of them (cd_shards.gdshader)
// white and blue; turquoise and black; cream and iron red; cobalt and white; yellow and green; sea green; oxblood and white; black and gold
const vec3 WARE[8] = {vec3(0.600, 0.575, 0.520), vec3(0.018, 0.235, 0.265), vec3(0.560, 0.460, 0.320), vec3(0.010, 0.040, 0.205), vec3(0.480, 0.270, 0.045), vec3(0.165, 0.300, 0.215), vec3(0.185, 0.022, 0.016), vec3(0.016, 0.015, 0.017)};
const vec3 LINE[8] = {vec3(0.014, 0.050, 0.235), vec3(0.012, 0.013, 0.015), vec3(0.270, 0.040, 0.016), vec3(0.580, 0.560, 0.500), vec3(0.026, 0.095, 0.036), vec3(0.060, 0.130, 0.085), vec3(0.560, 0.500, 0.420), vec3(0.720, 0.440, 0.140)};

// how much of a line of half width w at distance d is seen at p metres a picture point
float ink(float d, float w, float p) { return clamp(0.5 + (w - abs(d)) / max(p, 1e-5), 0.0, 1.0); }

// how much paint there is at rho (0 its middle, 1 its rim) and phi; p = a picture point in shares of its radius, b = a number of its own, kind = 0..1 which wreath
float painted(float rho, float phi, float p, float b, float kind, int ware) {
	float m = 0.0;
	m = max(m, ink(rho - 0.965, 0.016, p));
	m = max(m, ink(rho - 0.875, 0.009, p));
	m = max(m, ink(rho - 0.470, 0.012, p));
	float t = clamp((rho - 0.50) / 0.35, 0.0, 1.0);
	float leaf = step(0.50, rho) * step(rho, 0.85);
	if (kind < 0.40) {      // petals, one line to each and a rib up the middle
		float k = floor(7.0 + 6.0 * b);
		float u = (fract(phi / 6.2832 * k) - 0.5) * 2.0;
		float half_ = 0.92 * sqrt(max(0.0, 1.0 - pow(t, 2.4)));
		float s = (abs(u) - half_) * 3.1416 * rho / k;
		m = max(m, ink(s, 0.010, p) * leaf);
		m = max(m, ink(u * 3.1416 * rho / k, 0.011, p) * leaf * step(t, 0.72));
		m = max(m, ink((abs(u) - 0.34 - 0.5 * t) * 3.1416 * rho / k, 0.007, p) * leaf * step(0.10, t) * step(t, 0.50));
	} else if (kind < 0.74) {      // a scroll
		float s = (rho - 0.675 - 0.085 * sin(phi * 9.0)) * 0.80;
		m = max(m, ink(s, 0.010, p) * leaf);
		float g = fract(phi * 9.0 / 6.2832 * 2.0) - 0.5;
		vec2 o = vec2(g * 6.2832 / 18.0 * rho, rho - 0.675 + 0.026 * sign(sin(phi * 9.0)));
		o = vec2(o.x * 0.82 + o.y * 0.57, o.y * 0.82 - o.x * 0.57);      // (a leaf to every bend, two points to it)
		m = max(m, clamp(0.5 + (0.020 - 9.0 * o.x * o.x - abs(o.y)) / p, 0.0, 1.0) * leaf);
	} else {      // scales
		vec2 s = vec2(phi / 6.2832 * 30.0, rho * 11.0);
		s.x += 0.5 * mod(floor(s.y), 2.0);
		vec2 o = vec2(fract(s.x) - 0.5, fract(s.y));
		m = max(m, ink((length(o * vec2(1.0, 0.9)) - 0.50) / 11.0, 0.009, p) * leaf);
	}
	float r8 = 0.30 + 0.09 * cos(phi * 8.0);      // the flower in its middle
	m = max(m, ink(rho - r8, 0.013, p));
	m = max(m, ink(rho - 0.060, 0.012, p));
	m = max(m, ink(sin(phi * 8.0) * rho * 0.12, 0.006, p) * step(0.10, rho) * step(rho, r8 - 0.05));
	float tone = ware == 1 || ware == 3 || ware == 6 || ware == 7 ? 0.075 : 0.20;      // (from afar: a tone. Pale lines in dark glaze are finer than dark ones in pale)
	return mix(m, tone, smoothstep(0.10, 0.45, p));
}
