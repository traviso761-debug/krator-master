shader_type spatial;
render_mode cull_back;
// A CLOCK'S FACE, AND ITS HANDS (the Chroniclers' two, and the Radio Room's wall of them). A day goes once round: noon at the top, midnight at the foot, eight strokes for the
// eight watches and a dot to every hour between. The short hand is the hour, the long one the minute. On a panel (sanctum/sn_kit.gd): u's whole part tells one face from the next.
//   hour    what o'clock it is in this house, 0..24
//   off     how far each of them is ahead of it, in hours; -99: it has stopped (at `stopped`)
uniform float hour = 10.0;
uniform float base = 0.0;
uniform float off[32];
uniform float stopped = 3.1;
uniform vec3 face = vec3(0.80, 0.74, 0.60);
uniform vec3 line = vec3(0.045, 0.030, 0.022);
uniform float glow = 0.0;

float seg(vec2 p, vec2 a, vec2 b, float w0, float w1) {
	vec2 d = b - a;
	float t = clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0);
	return length(p - a - d * t) - mix(w0, w1, t);
}

void fragment() {
	float id = floor(UV.x);
	vec2 p = (vec2(UV.x - id, UV.y) - 0.5) * vec2(2.0, -2.0);
	float px = max(length(vec2(dFdx(UV.x), dFdy(UV.x))), length(vec2(dFdx(UV.y), dFdy(UV.y)))) * 2.0 + 1e-5;
	float r = length(p);
	if (r > 1.0) { discard; }
	float o = off[clamp(int(id - base), 0, 31)];
	float h = o < -50.0 ? stopped : mod(hour + o + 48.0, 24.0);
	float a = atan(p.x, p.y) / 6.2831853;                  // (0 at the top, going round with the sun)
	float k = 0.0;
	float w8 = abs(fract(a * 8.0 + 0.5) - 0.5) / 8.0 * 6.2831853 * r;
	float w24 = abs(fract(a * 24.0 + 0.5) - 0.5) / 24.0 * 6.2831853 * r;
	k = max(k, clamp((0.022 - max(w8, abs(r - 0.80) - 0.10)) / px + 0.5, 0.0, 1.0));
	k = max(k, clamp((0.020 - length(vec2(w24, r - 0.84))) / px + 0.5, 0.0, 1.0) * 0.8);
	k = max(k, clamp((0.008 - abs(r - 0.95)) / px + 0.5, 0.0, 1.0) * 0.8);
	float ah = (h - 12.0) / 24.0 * 6.2831853;
	float am = fract(h) * 6.2831853;
	float hand = min(seg(p, vec2(sin(ah), cos(ah)) * -0.12, vec2(sin(ah), cos(ah)) * 0.50, 0.050, 0.022), seg(p, vec2(sin(am), cos(am)) * -0.16, vec2(sin(am), cos(am)) * 0.80, 0.030, 0.012));
	hand = min(hand, r - 0.075);
	k = max(k, clamp(-hand / px + 0.5, 0.0, 1.0));
	vec3 c = face * (1.0 - 0.16 * smoothstep(0.2, 1.0, r));
	ALBEDO = mix(c, line, k);
	EMISSION = c * glow * (1.0 - k);
	ROUGHNESS = 0.22;
	SPECULAR = 0.4;
}
