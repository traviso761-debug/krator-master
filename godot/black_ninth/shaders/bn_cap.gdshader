shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// A CELL OF THE COMB WITH ITS CAP ON: undyed felt laced over the mouth of a sleeping hole, and somebody's tallow light behind it. One part, put many times:
// every one draws its own number, and out of that where its light stands, how low it has burnt, and whose shadow is on the cloth. `awake`: what share of the
// sixty-four still has a light (the zone says so by the hour); one puts his out, and it is that one that is out until tomorrow.
// The part's own axes: x along the wall, y up, the middle of the mouth at the origin (metres).
uniform float awake = 0.45;
uniform float night = 0.0;             // which night it is: tomorrow others read late
uniform vec3 glow = vec3(1.0, 0.50, 0.17);
uniform float energy = 0.62;
uniform vec3 felt = vec3(0.40, 0.345, 0.265);
varying vec3 loc;
varying flat float own;

float h(float a) { return fract(sin(a * 127.1 + 311.7) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453), b = fract(sin(dot(i + vec2(1, 0), vec2(127.1, 311.7))) * 43758.5453);
	float c = fract(sin(dot(i + vec2(0, 1), vec2(127.1, 311.7))) * 43758.5453), d = fract(sin(dot(i + vec2(1, 1), vec2(127.1, 311.7))) * 43758.5453);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
float egg(vec2 p, vec2 c, vec2 r) { p = (p - c) / r; return (length(p) - 1.0) * min(r.x, r.y); }
float stick(vec2 p, vec2 a, vec2 b, float r) { vec2 q = p - a, d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)) - r; }
float melt(float a, float b, float k) { float m = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0); return mix(b, a, m) - k * m * (1.0 - m); }

// who is in there, as far as a shadow says it (below 0: him). All of them sit or lie on the floor, y -0.77
float who(vec2 p, float k, float t) {
	float br = 0.006 * sin(t * 1.3 + k * 40.0);
	if (k < 0.24) {      // sits over a book, or over his feet
		float b = egg(p, vec2(0.0, -0.47 + br), vec2(0.27, 0.36));
		b = melt(b, egg(p, vec2(0.0, -0.66), vec2(0.47, 0.17)), 0.10);
		b = melt(b, stick(p, vec2(0.01, -0.16), vec2(0.06, 0.02 + br), 0.045), 0.05);
		return melt(b, egg(p, vec2(0.085, 0.08 + br), vec2(0.092, 0.118)), 0.03);
	}
	if (k < 0.42) {      // sits up straight, and mends something: an arm goes out and comes back
		float s = 0.5 + 0.5 * sin(t * 1.1 + k * 90.0);
		float b = egg(p, vec2(0.0, -0.42 + br), vec2(0.22, 0.38));
		b = melt(b, egg(p, vec2(0.0, -0.67), vec2(0.44, 0.15)), 0.10);
		b = melt(b, stick(p, vec2(0.12, -0.20), vec2(0.36, -0.26 + 0.10 * s), 0.035), 0.05);
		b = min(b, stick(p, vec2(0.36, -0.26 + 0.10 * s), vec2(0.27 + 0.10 * s, -0.10 + 0.14 * s), 0.028));
		b = melt(b, stick(p, vec2(0.0, -0.10), vec2(0.0, 0.05), 0.045), 0.05);
		return melt(b, egg(p, vec2(0.015, 0.17 + br), vec2(0.088, 0.115)), 0.02);
	}
	if (k < 0.62) {      // on his back with his knees up
		float b = stick(p, vec2(-0.62, -0.66), vec2(0.10, -0.64 + br), 0.105);
		b = melt(b, stick(p, vec2(0.06, -0.64), vec2(0.34, -0.26), 0.080), 0.06);
		b = melt(b, stick(p, vec2(0.34, -0.26), vec2(0.52, -0.70), 0.060), 0.04);
		return melt(b, egg(p, vec2(-0.80, -0.60), vec2(0.115, 0.095)), 0.03);
	}
	if (k < 0.76) {      // his robe on its peg, and he is under a blanket
		float b = stick(p, vec2(-0.30, 0.20), vec2(0.30, 0.20), 0.045);
		b = melt(b, egg(p, vec2(0.0, -0.12), vec2(0.20 + 0.05 * (0.3 - p.y), 0.42)), 0.05);
		return min(b, stick(p, vec2(-0.75, -0.72), vec2(0.75, -0.70), 0.09 + br));
	}
	if (k < 0.86) {      // two of them, heads together (it is not allowed)
		float a = melt(egg(p, vec2(-0.33, -0.48 + br), vec2(0.23, 0.33)), egg(p, vec2(-0.19, -0.02), vec2(0.088, 0.112)), 0.08);
		float b = melt(egg(p, vec2(0.31, -0.50), vec2(0.22, 0.31)), egg(p, vec2(0.16, -0.06 - br), vec2(0.086, 0.110)), 0.08);
		return min(a, b);
	}
	return 1.0;          // nobody. He has gone out for a moment, by the wall
}

void vertex() {
	loc = VERTEX;
	own = float(INSTANCE_ID) + 1.0;
}

void fragment() {
	float r0 = h(own * 1.37), r1 = h(own * 2.11 + 3.0), r2 = h(own * 3.77 + 9.0), r3 = h(own * 5.3 + 1.7 + floor(night) * 7.13);
	float lit = smoothstep(0.0, 0.03, awake - r3);
	vec2 p = loc.xy;
	float weave = 0.80 + 0.26 * n2(p * vec2(95.0, 60.0) + own * 7.0) + 0.22 * n2(p * 17.0 + own * 3.0) - 0.18 * n2(p * 5.0 + own);
	// the flame: on the floor to one side, behind him
	float sg = r0 < 0.5 ? -1.0 : 1.0;
	vec2 f = vec2(sg * mix(0.30, 0.62, r1), mix(-0.62, -0.30, r2));
	vec2 d = p - f;
	float fl = 1.0 + 0.045 * sin(TIME * 7.9 + own) + 0.045 * sin(TIME * 4.9 + own * 1.7);
	float k = 0.30 + 1.15 / (1.0 + dot(d, d) * 5.5);
	// his shadow is larger than he is, and softer the farther from the cloth
	float s = mix(0.86, 1.18, h(own * 9.1));
	vec2 q = vec2(-sg * p.x + (r1 - 0.5) * 0.30, p.y + 0.77) / s - vec2(0.0, 0.77);
	float w = who(q, h(own * 7.7 + 2.0), TIME);
	k *= mix(0.16, 1.0, smoothstep(-0.028, 0.040 + 0.03 * r2, w));
	k *= smoothstep(0.0, 0.05, 0.80 - abs(p.y)) * mix(0.55, 1.0, smoothstep(0.0, 0.16, 1.552 - 0.577 * abs(p.y) / 0.77 - abs(p.x)));      // where it is laced down
	ALBEDO = felt * weave;
	EMISSION = glow * energy * k * fl * lit * weave * weave;
	ROUGHNESS = 0.95;
	SPECULAR = 0.12;
	BACKLIGHT = felt * 0.25;
}
