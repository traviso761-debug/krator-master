shader_type canvas_item;
// The home screen's backdrop: Krator's night sky as the lore has it (data/lore/encyclopedia.json, "sky"). The Giant,
// the blue gas giant Krator orbits, banded with white storm cloud, its rings a hairline seen edge-on; the six moons
// riding along the line of the rings (the Week half coal-dark and half snow-bright, the rust-orange Thirteen, volcanic
// Day crossing the Giant's face, grooved-ice Two-Day, clouded Four-Day, the small Companion fixed beside it); the
// Cluster, golden and orange giants in amber, gold and rose dust with a teal nebula, filling one half of the night; the
// other half dark, crossed by the galaxy's faint band; and the Station, a broken grey loop with a glittering tail.
// Every motion is a bounded cycle (no counter grows without end).

uniform vec2 size = vec2(1600.0, 900.0);
uniform vec2 giant_at = vec2(0.5, 0.57);      // where the Giant hangs, of the screen
uniform float giant_r = 0.235;                // its radius, of the screen's height
uniform float dim = 0.0;                      // 1 when an area is opened over it

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float a = 0.5;
	float s = 0.0;
	for (int i = 0; i < 5; i++) {
		s += a * vnoise(p);
		p = p * 2.03 + vec2(17.1, 9.3);
		a *= 0.5;
	}
	return s;
}

// one layer of stars on a grid of cells: its brightness here
float stars(vec2 px, float cell, float keep, float radius, float seed, out float tone) {
	vec2 g = floor(px / cell);
	vec2 f = fract(px / cell);
	float h = hash(g + seed);
	tone = hash(g + seed + 7.7);
	if (h < keep) {
		return 0.0;
	}
	vec2 at = vec2(hash(g + seed + 1.3), hash(g + seed + 2.9)) * 0.8 + 0.1;
	float d = length((f - at) * cell);
	float tw = 0.78 + 0.22 * sin(TIME * (0.6 + 2.2 * tone) + tone * 40.0);
	return exp(-d * d / (radius * radius)) * tw * (0.4 + 0.6 * (h - keep) / (1.0 - keep));
}

// a moon: a small lit ball at `at` (pixels), `r` pixels across; `phase` is how much of it is in shadow
vec4 moon(vec2 px, vec2 at, float r, vec3 lit, vec3 dark, float phase) {
	vec2 d = (px - at) / r;
	float rr = dot(d, d);
	if (rr > 1.25) {
		return vec4(0.0);
	}
	float z = sqrt(max(0.0, 1.0 - rr));
	vec3 n = vec3(d, z);
	float sun = smoothstep(-0.12, 0.18, dot(n, normalize(vec3(-0.75, -0.42, 0.5))) + phase);
	vec3 c = mix(dark, lit, sun) * (0.55 + 0.45 * z);
	return vec4(c, smoothstep(1.25, 0.9, rr));
}

void fragment() {
	vec2 px = UV * size;
	float asp = size.x / size.y;
	vec2 q = px / size.y;                       // square units, the height 1
	// the Cluster's half of the sky is the left; the plain dark half the right
	float side = smoothstep(0.80, 0.10, UV.x);
	vec3 col = mix(vec3(0.010, 0.012, 0.030), vec3(0.030, 0.019, 0.026), side);
	// its dust: amber, gold and rose, with the teal-green nebula hanging in it
	float d1 = fbm(q * 2.1 + vec2(3.1, 1.7));
	float d2 = fbm(q * 4.6 - vec2(1.3, 7.2));
	vec3 dust = mix(vec3(0.62, 0.34, 0.10), vec3(0.62, 0.20, 0.26), smoothstep(0.35, 0.7, d2));
	col += dust * pow(d1, 2.4) * side * 0.85;
	float neb = smoothstep(0.42, 0.85, fbm(q * 3.2 + vec2(11.0, 4.0))) * exp(-pow(distance(q, vec2(0.20 * asp, 0.36)) / 0.26, 2.0));
	col += vec3(0.04, 0.46, 0.38) * neb * 0.55;
	// the galaxy's band across the dark half
	float gb = exp(-pow((q.y - 0.62 + (q.x - asp) * 0.42) / 0.07, 2.0)) * (1.0 - side);
	col += vec3(0.09, 0.10, 0.15) * gb * (0.35 + 0.9 * fbm(q * 9.0));
	// stars: fine ones everywhere, the Cluster's golden and orange giants on its side
	float tone = 0.0;
	float s = stars(px, 7.0, 0.90, 0.75, 1.0, tone);
	col += mix(vec3(0.75, 0.82, 1.0), vec3(1.0, 0.86, 0.62), side * 0.8 + tone * 0.2) * s * (0.55 + 0.6 * side);
	s = stars(px, 19.0, 0.86 - 0.22 * side, 1.25, 4.0, tone);
	col += mix(vec3(0.85, 0.90, 1.0), mix(vec3(1.0, 0.78, 0.38), vec3(1.0, 0.52, 0.24), tone), side) * s * (0.5 + 0.9 * side);
	s = stars(px, 61.0, 0.80 - 0.25 * side, 2.3, 9.0, tone) * side;
	col += mix(vec3(1.0, 0.80, 0.42), vec3(1.0, 0.50, 0.22), tone) * s * 1.3;

	// ---- the Giant ---------------------------------------------------------------------------------------------------
	vec2 gc = giant_at * vec2(asp, 1.0);
	vec2 gd = (q - gc) / giant_r;
	float rr = length(gd);
	float tilt = -0.21;                         // its rings, and its bands with them, lean this much
	vec2 along = vec2(cos(tilt), sin(tilt));
	vec2 across = vec2(-along.y, along.x);
	float u = dot(gd, along);
	float v = dot(gd, across);
	// giantshine: its glow on the sky round it
	col += vec3(0.10, 0.22, 0.48) * exp(-max(rr - 1.0, 0.0) * 5.5) * 0.55 * step(1.0, rr);
	if (rr < 1.0) {
		float z = sqrt(1.0 - rr * rr);
		// bands: blue, with white storm cloud, drawn along its turning (a slow drift, a bounded wobble)
		float lat = asin(clamp(v, -1.0, 1.0));
		float lon = atan(u, z) + 0.06 * sin(TIME * 0.05);
		float swirl = fbm(vec2(lon * 2.6 + 4.0, lat * 9.0)) - 0.5;
		float b = sin(lat * 13.0 + swirl * 2.6) * 0.5 + 0.5;
		float fine = fbm(vec2(lon * 7.0, lat * 34.0));
		vec3 deep = vec3(0.05, 0.16, 0.44);
		vec3 mid = vec3(0.16, 0.36, 0.72);
		vec3 cloud = vec3(0.78, 0.86, 0.96);
		vec3 gcol = mix(deep, mid, b);
		gcol = mix(gcol, cloud, smoothstep(0.62, 0.95, b * 0.75 + fine * 0.45) * 0.8);
		// a great storm, an oval of white
		vec2 sp = vec2((lon - 0.35) * 2.2, (lat + 0.33) * 5.2);
		gcol = mix(gcol, cloud, smoothstep(1.0, 0.55, length(sp)) * 0.7);
		// lit from the upper left; the night side keeps a little of its own blue
		vec3 n = vec3(gd, z);
		float lit = smoothstep(-0.25, 0.75, dot(n, normalize(vec3(-0.62, -0.40, 0.68))));
		gcol *= mix(0.10, 1.0, lit) * (0.45 + 0.55 * pow(z, 0.45));
		gcol += vec3(0.20, 0.42, 0.85) * pow(1.0 - z, 3.0) * 0.55 * lit;
		// the rings' shadow, a thin dark line across it
		gcol *= 1.0 - 0.55 * smoothstep(0.022, 0.0, abs(v + 0.035));
		col = mix(col, gcol, smoothstep(1.0, 0.985, rr));
	}
	// the rings: a hairline, seen edge-on, out to more than twice its radius
	float ring_px = abs(v) * giant_r * size.y;
	float ring_on = smoothstep(1.3, 0.3, ring_px) * smoothstep(2.45, 2.15, abs(u)) * step(1.0, rr);
	col = mix(col, vec3(0.86, 0.82, 0.72), ring_on * 0.75);

	// ---- the moons, along the line of the rings -----------------------------------------------------------------------
	vec2 gpx = gc * size.y;
	float R = giant_r * size.y;
	vec4 m = moon(px, gpx + along * R * -2.95, 7.5, vec3(0.94, 0.95, 0.97), vec3(0.05, 0.05, 0.06), 0.0);        // the Week
	col = mix(col, m.rgb, m.a);
	m = moon(px, gpx + along * R * 3.25, 6.0, vec3(0.86, 0.42, 0.20), vec3(0.20, 0.08, 0.04), 0.25);          // the Thirteen
	col = mix(col, m.rgb, m.a);
	float day_u = 0.55 * sin(TIME * 0.035);                                                                   // Day, crossing its face
	m = moon(px, gpx + along * R * day_u + across * R * 0.03, 3.6, vec3(0.80, 0.34, 0.16), vec3(0.14, 0.05, 0.03), 0.35);
	col = mix(col, m.rgb, m.a);
	m = moon(px, gpx + along * R * -1.72, 4.6, vec3(0.80, 0.90, 0.98), vec3(0.10, 0.14, 0.20), 0.3);          // Two-Day
	col = mix(col, m.rgb, m.a);
	m = moon(px, gpx + along * R * 2.18, 5.2, vec3(0.80, 0.78, 0.50), vec3(0.14, 0.14, 0.08), 0.3);           // Four-Day
	col = mix(col, m.rgb, m.a);
	m = moon(px, gpx + along * R * 1.34 + across * R * -0.10, 2.4, vec3(0.78, 0.76, 0.72), vec3(0.10, 0.10, 0.10), 0.3);   // the Companion
	col = mix(col, m.rgb, m.a);

	// ---- the Station: a broken grey loop with a glittering tail, crossing in a few minutes ----------------------------
	float st = fract(TIME / 140.0);
	vec2 sat = vec2(mix(-0.05, 1.05, st) * size.x, (0.20 + 0.10 * sin(st * 3.14159)) * size.y);
	vec2 sd = px - sat;
	float sa = atan(sd.y, sd.x);
	float loop = smoothstep(1.0, 0.2, abs(length(sd) - 4.2)) * step(0.55, abs(sa - 0.5));
	col = mix(col, vec3(0.62, 0.64, 0.68), loop * 0.85);
	float tail = smoothstep(2.0, 0.0, abs(sd.y + sd.x * 0.12)) * smoothstep(-46.0, -6.0, sd.x) * step(sd.x, -6.0);
	col += vec3(0.8, 0.8, 0.75) * tail * step(0.72, hash(floor(px * 0.5) + floor(TIME * 3.0))) * 0.8;

	col *= 1.0 - 0.55 * dim;
	COLOR = vec4(col, 1.0);
}
