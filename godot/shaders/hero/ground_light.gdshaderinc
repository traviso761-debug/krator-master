// The hero rim's light that the engine's sun and sky do not carry: shade lit by the share of the sky a point sees and by
// the sunlit land it faces, and air the colour of the sky behind it. Set on every material by hero_light.gd (bind).
// Colours are linear and in the frame's own units (the sky's energy is already in them).

uniform vec3 hl_sun = vec3(-0.97, 0.24, 0.0);        // toward the sun
uniform float hl_sun_alt = 14.0;                     // its altitude, degrees
uniform vec4 hl_sun_w = vec4(0.0, 0.5, 0.5, 0.0);    // how the baked horizons (bearings 225, 255, 285, 315) mix for its bearing
uniform vec3 hl_sun_col = vec3(1.5, 1.2, 0.9);
uniform vec3 hl_zen = vec3(0.25, 0.32, 0.42);
uniform vec3 hl_west = vec3(0.55, 0.48, 0.40);
uniform vec3 hl_east = vec3(0.30, 0.34, 0.40);
uniform vec3 hl_bounce = vec3(0.40, 0.33, 0.24);
uniform vec3 hl_air_sun = vec3(0.85, 0.70, 0.52);
uniform vec3 hl_air_away = vec3(0.50, 0.55, 0.62);
uniform vec4 hl_air = vec4(1.6, 9000.0, 1500.0, 1.0);   // most optical depth, metres to it, height scale, amount

// ---- noise: C2 value and gradient noise on wrapped integer cells
uint hl_h2(ivec2 p) {
	uvec2 q = uvec2(p & ivec2(4095)) * uvec2(1597334677u, 3812015801u);
	uint h = (q.x ^ q.y) * 1597334677u;
	return h ^ (h >> 16u);
}
float hl_hash(ivec2 p) { return float(hl_h2(p)) * (1.0 / 4294967295.0); }
vec2 hl_hash2(ivec2 p) { uint h = hl_h2(p); return vec2(float(h & 0xffffu), float((h * 2654435761u) >> 16u)) / 65535.0; }
float hl_vnoise(vec2 p) {
	vec2 f = floor(p); ivec2 i = ivec2(f); f = p - f;
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(hl_hash(i), hl_hash(i + ivec2(1, 0)), u.x), mix(hl_hash(i + ivec2(0, 1)), hl_hash(i + ivec2(1, 1)), u.x), u.y);
}
float hl_fbm(vec2 p, int n) {
	float a = 0.5, t = 0.0, s = 0.0;
	for (int k = 0; k < n; k++) { t += a * hl_vnoise(p); s += a; p = mat2(vec2(1.62, 1.18), vec2(-1.18, 1.62)) * p + 17.3; a *= 0.5; }
	return t / s;
}

// ---- shade: N in world space, sky = share of the sky seen (0.5 for an open wall, 1 for open ground), bounce = share of
// the view filled with sunlit land
vec3 hl_shade(vec3 n, float sky, float bounce) {
	vec2 h = n.xz; vec2 s = normalize(hl_sun.xz + vec2(1e-5));
	float w = 0.5 + 0.5 * dot(h, s) / max(length(h) + 0.35, 0.35);
	vec3 low = mix(hl_east, hl_west, w * w * (3.0 - 2.0 * w));
	return mix(low, hl_zen, clamp(0.25 + 0.75 * n.y, 0.0, 1.0)) * sky + hl_bounce * bounce;
}

// a hollow lit by its own walls' light keeps their colour instead of going black
vec3 hl_multi(float a, vec3 alb) {
	vec3 x = 2.0404 * alb - 0.3324, y = -4.7951 * alb + 0.6417, z = 2.7552 * alb + 0.6903;
	return max(vec3(a), ((a * x + y) * a + z) * a);
}

// the sun past the reach of the shadow maps, from the horizons traced into the land
float hl_far_sun(vec4 hor) {
	float a = dot(hor, hl_sun_w) * 48.0;
	return smoothstep(a - 1.6, a + 1.6, hl_sun_alt);
}

// the shadows of clouds on the land beyond the rim, 0..1: broad, soft, drifting; none within a few hundred metres
uniform float hl_clouds = 0.62;
float hl_cloud_shade(vec2 p, float dist) {
	vec2 q = p * 0.00034 + vec2(TIME * 0.0016, -TIME * 0.0007) + 5.3;
	float a = hl_fbm(q, 4) + 0.16 * (hl_vnoise(p * 0.0011 + 2.0) - 0.5);
	return 1.0 - hl_clouds * smoothstep(0.47, 0.60, a) * smoothstep(350.0, 1100.0, dist);
}

// ---- air: rgb and how much of it, for a point w seen from e
vec4 hl_haze(vec3 w, vec3 e) {
	vec3 d = w - e; float l = max(length(d), 0.01); vec3 v = d / l;
	// thicker low down in the rift
	float lo = exp(-clamp(0.5 * (w.y + min(e.y, w.y + 900.0)), -3200.0, 2500.0) / hl_air.z);
	float t = hl_air.x * (1.0 - exp(-l * lo / hl_air.y)) * hl_air.w;
	float mu = dot(v, hl_sun);
	float k = 0.5 + 0.5 * mu;
	vec3 c = mix(hl_air_away, hl_air_sun, k * k * k);
	c += hl_air_sun * 0.55 * pow(max(mu, 0.0), 14.0);
	// the furthest land runs into the sky over it, which is the warmer the nearer the sun
	c *= mix(vec3(1.0), vec3(1.0, 0.955, 0.80), k * k * k * k * smoothstep(20000.0, 90000.0, l));
	return vec4(c, 1.0 - exp(-t));
}
