shader_type canvas_item;
// One of the home screen's four areas: a pane of the Ancients' coloured glass in a frame of their white metal, the
// night sky showing faintly through it. Cut corners, a bright rim with a hairline inside it, heavier brackets at the
// corners, and in an outer corner the area's own sign drawn in fine line:
//   0 Characters + Combat   a round shield over two crossed spears
//   1 Biomes + World        the double-walled crater in contour, with a compass ring
//   2 Kits, Fauna + Objects the Hexahedron, an arcology drawn as its builders drew it, on a measured grid
//   3 Lore                  the Giant with its hairline rings, its moons along them, and the broken Station
//   4 none (the character screen)

uniform vec4 tint : source_color = vec4(0.66, 0.25, 0.17, 1.0);
uniform vec2 size = vec2(780.0, 365.0);
uniform float hover = 0.0;
uniform float maxed = 0.0;
uniform int motif = 4;
uniform vec2 motif_at = vec2(0.84, 0.70);     // where the sign's middle stands, of the pane
uniform float glass = 0.80;                   // how much of the pane is its own colour (the rest is the sky behind)
uniform float cut = 18.0;                     // the cut of the corners, pixels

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

float ring(vec2 m, float r, float w) {
	return smoothstep(w, w * 0.35, abs(length(m) - r));
}

float seg(vec2 p, vec2 a, vec2 b, float w) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return smoothstep(w, w * 0.35, length(pa - ba * h));
}

float sign_of(vec2 m, float w) {
	float k = 0.0;
	float r = length(m);
	float a = atan(m.y, m.x);
	if (motif == 0) {
		// two spears crossed, their leaf heads up, behind a round shield with its boss and rivets
		for (int i = 0; i < 2; i++) {
			float sx = i == 0 ? 1.0 : -1.0;
			vec2 lo = vec2(-0.92 * sx, 0.92);
			vec2 hi = vec2(0.80 * sx, -0.80);
			float shaft = seg(m, lo, hi, w) * step(0.66, r);
			vec2 dir = normalize(hi - lo);
			vec2 nrm = vec2(-dir.y, dir.x);
			vec2 tip = hi + dir * 0.20;
			float head = max(max(seg(m, hi + nrm * 0.055, tip, w), seg(m, hi - nrm * 0.055, tip, w)), max(seg(m, hi + nrm * 0.055, hi - dir * 0.05, w), seg(m, hi - nrm * 0.055, hi - dir * 0.05, w)));
			k = max(k, max(shaft, head));
		}
		k = max(k, max(ring(m, 0.62, w * 1.4), max(ring(m, 0.55, w), ring(m, 0.15, w * 1.2))));
		float spoke = smoothstep(w * 1.6, w * 0.4, abs(fract(a / 6.28318 * 8.0 + 0.5) - 0.5) * r * 0.78) * step(0.19, r) * step(r, 0.52);
		k = max(k, spoke * 0.6);
		vec2 riv = vec2(cos(floor(a / 0.7854 + 0.5) * 0.7854), sin(floor(a / 0.7854 + 0.5) * 0.7854)) * 0.585;
		k = max(k, smoothstep(0.022, 0.012, length(m - riv)));
	} else if (motif == 1) {
		// the crater: two walls, bold, with the ground's contours between and outside them, wobbling as ground does
		float wob = (vnoise(vec2(a * 2.2 + 3.0, r * 2.0)) - 0.5) * 0.16 + (vnoise(vec2(a * 7.0, r * 6.0)) - 0.5) * 0.05;
		float rw = r + wob;
		float lines = smoothstep(w, w * 0.35, abs(fract(rw * 7.5) - 0.5) / 7.5) * step(rw, 0.93) * 0.55;
		float walls = max(smoothstep(w * 1.9, w * 0.5, abs(rw - 0.80)), smoothstep(w * 1.9, w * 0.5, abs(rw - 0.44)));
		// the sea ringed between the walls: fine hatching
		float sea = step(0.50, rw) * step(rw, 0.62) * smoothstep(0.35, 0.15, abs(fract((m.x + m.y) * 26.0) - 0.5)) * 0.35;
		// a compass ring: ticks every fifteen degrees, long at the quarters, and the north point
		float tick = smoothstep(0.012, 0.004, abs(fract(a / 6.28318 * 24.0 + 0.5) - 0.5) * r * 0.262) * step(0.97, r) * step(r, 1.02 + 0.05 * step(abs(fract(a / 6.28318 * 4.0 + 0.5) - 0.5), 0.04));
		float north = max(seg(m, vec2(0.0, -1.20), vec2(-0.05, -1.07), w), seg(m, vec2(0.0, -1.20), vec2(0.05, -1.07), w));
		k = max(max(lines, walls), max(sea, max(tick * 0.8, max(ring(m, 0.97, w * 0.8) * 0.6, north))));
	} else if (motif == 2) {
		// the Hexahedron, as a drawing: a cube seen on its corner, its floors ruled across it, on a grid of points
		float hexa = 0.0;
		for (int i = 0; i < 6; i++) {
			float a0 = 0.5236 + 1.0472 * float(i);
			float a1 = a0 + 1.0472;
			vec2 v0 = vec2(cos(a0), sin(a0)) * 0.80;
			vec2 v1 = vec2(cos(a1), sin(a1)) * 0.80;
			hexa = max(hexa, seg(m, v0, v1, w * 1.3));
			if (i == 1 || i == 3 || i == 5) {
				hexa = max(hexa, seg(m, vec2(0.0), v0 * 1.0, w * 1.1));
			}
		}
		// its storeys: lines across the two upright faces, from each outer edge to the near corner
		for (int f = 1; f < 5; f++) {
			float t = float(f) / 5.0;
			vec2 corner_at = vec2(0.0, 0.80 * t);
			hexa = max(hexa, seg(m, vec2(-0.693, -0.40 + 0.80 * t), corner_at, w * 0.7) * 0.5);
			hexa = max(hexa, seg(m, vec2(0.693, -0.40 + 0.80 * t), corner_at, w * 0.7) * 0.5);
		}
		vec2 gp = fract(m * 5.0 + 0.5) - 0.5;
		float grid = smoothstep(0.05, 0.02, length(gp)) * step(r, 1.15) * 0.45;
		// a dimension line under it, with its end ticks
		float dimline = max(seg(m, vec2(-0.69, 1.02), vec2(0.69, 1.02), w * 0.8), max(seg(m, vec2(-0.69, 0.96), vec2(-0.69, 1.08), w), seg(m, vec2(0.69, 0.96), vec2(0.69, 1.08), w)));
		k = max(hexa, max(grid, dimline * 0.8));
	} else if (motif == 3) {
		// the Giant: its disc and its bands, the hairline of its rings, the six moons along it, the broken Station
		float tl = -0.21;
		vec2 al = vec2(cos(tl), sin(tl));
		vec2 ac = vec2(-al.y, al.x);
		float u = dot(m, al);
		float v = dot(m, ac);
		k = ring(m, 0.46, w * 1.4);
		float bands = smoothstep(w, w * 0.35, abs(fract(v * 9.0 + 0.11 * sin(u * 7.0)) - 0.5) / 9.0) * step(r, 0.45) * 0.5;
		float line = smoothstep(w, w * 0.35, abs(v)) * step(0.50, abs(u)) * step(abs(u), 1.16);
		k = max(k, max(bands, line));
		float mu[6] = float[6](-1.05, -0.74, -0.58, 0.60, 0.84, 1.08);
		float mr[6] = float[6](0.055, 0.035, 0.024, 0.020, 0.040, 0.050);
		for (int i = 0; i < 6; i++) {
			k = max(k, ring(m - al * mu[i], mr[i], w));
		}
		// orbits, faint: the moons' paths seen nearly edge-on
		k = max(k, ring(vec2(u, v * 7.0), 0.84, w * 2.0) * 0.28);
		k = max(k, ring(vec2(u, v * 7.0), 1.08, w * 2.0) * 0.22);
		vec2 sd = m - vec2(-0.78, -0.72);
		k = max(k, ring(sd, 0.085, w) * step(0.7, abs(atan(sd.y, sd.x) - 0.4)));
		k = max(k, seg(m, vec2(-0.70, -0.70), vec2(-0.52, -0.66), w * 0.6) * 0.5);
	}
	return k;
}

void fragment() {
	vec2 p = UV * size;
	float dx = min(p.x, size.x - p.x);
	float dy = min(p.y, size.y - p.y);
	float d = min(min(dx, dy), (dx + dy - cut) * 0.7071);      // how far inside the cut-cornered edge
	float inside = smoothstep(0.0, 1.2, d);
	// the glass: lighter at its head, a faint grain, a slow sheen passing over it
	vec3 base = tint.rgb * mix(1.10, 0.70, smoothstep(0.0, 1.0, UV.y));
	base += tint.rgb * 0.16 * smoothstep(0.30, 0.0, UV.y);
	base = mix(base, tint.rgb * 0.26, maxed);
	base += (hash(floor(p)) - 0.5) * 0.022;
	float sweep = fract(TIME * 0.045 + tint.r * 3.7);
	base += tint.rgb * 0.22 * exp(-pow((UV.x + UV.y * 0.4 - sweep * 2.2 + 0.4) / 0.07, 2.0)) * (0.35 + 0.65 * hover) * (1.0 - maxed);
	base += tint.rgb * 0.10 * hover * (1.0 - maxed);
	// the area's sign
	float unit = min(size.x, size.y) * 0.36;
	vec2 m = (p - motif_at * size) / unit;
	float k = sign_of(m, 1.5 / unit) * (1.0 - 0.75 * maxed);
	vec3 pale = mix(tint.rgb, vec3(1.0, 0.97, 0.88), 0.72);
	vec3 col = mix(base, pale, k * (0.20 + 0.12 * hover));
	// the frame: a bright rim, a hairline inside it, brackets at the corners
	float corner = step(max(dx, dy), 54.0) * step(min(dx, dy), 54.0) * step(dx + dy, 84.0 + cut);
	float rim = 1.0 - smoothstep(1.6 + corner * 1.6, 2.8 + corner * 1.6, d);
	float hair = exp(-pow((d - 7.5) / 0.75, 2.0)) * 0.30;
	vec3 metal = mix(tint.rgb, vec3(0.93, 0.92, 0.88), 0.45 + 0.35 * corner + 0.20 * hover);
	col = mix(col, metal, clamp(rim + hair * (0.6 + 0.4 * hover), 0.0, 1.0));
	float alpha = inside * mix(glass, 1.0, clamp(rim + k * 0.5, 0.0, 1.0));
	alpha = mix(alpha, inside * 0.97, maxed);
	COLOR = vec4(col, alpha);
}
