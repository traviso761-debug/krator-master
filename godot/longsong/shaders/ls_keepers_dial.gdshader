shader_type spatial;
render_mode specular_schlick_ggx, diffuse_burley;
// THE FACES OF TWO THOUSAND AND ELEVEN WATCHES (ls_z_keepers.gd): one disc, UV 0..1, and everything on it is drawn here: what it is enamelled with, its marks (bars, dots, or the
// Order's eight), its hands, the small hand that beats. Which it is comes out of where it hangs. They all say the same; each beats in its own time.
// No figure and no letter is on any of them.

uniform float hour = 9.0;              // what they all say
uniform float ahead = 0.0;             // ... and one of them does not
uniform float beat = 1.0;
uniform float own_sec = 0.0;           // (LS-011: its seconds are given to it)
varying flat vec3 own;                 // three numbers of its own
varying float far;

float h11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

void vertex() {
	vec3 o = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float s = floor(o.x * 97.0) * 1.37 + floor(o.y * 89.0) * 7.11 + floor(o.z * 101.0) * 3.93;
	own = vec3(h11(s), h11(s + 17.3), h11(s + 41.9));
	far = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

// a hand from the middle: how long, how broad at its root and at its end, and a tail
float hand(vec2 p, float turn, float len, float w0, float w1, float aa) {
	float a = turn * TAU;
	vec2 d = vec2(sin(a), -cos(a));
	float l = dot(p, d);
	float x = abs(dot(p, vec2(-d.y, d.x)));
	float w = mix(w0, w1, clamp(l / len, 0.0, 1.0));
	return smoothstep(aa, -aa, x - w) * smoothstep(aa, -aa, l - len) * smoothstep(aa, -aa, -l - 0.10);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float aa = max(fwidth(p.x) + fwidth(p.y), 0.004) * 0.6;
	float k = own.x;
	vec3 face = vec3(0.86, 0.84, 0.78);
	vec3 ink = vec3(0.02, 0.02, 0.025);
	float metal = 0.0;
	if (k > 0.86) {
		face = vec3(0.022, 0.022, 0.024);
		ink = vec3(0.86, 0.72, 0.42);
	} else if (k > 0.70) {
		face = vec3(0.74, 0.62, 0.42);
	} else if (k > 0.54) {
		face = vec3(0.60, 0.60, 0.58);
		metal = 0.35;
	}
	face *= mix(0.80, 1.06, own.y);
	// its marks
	float a = atan(p.x, -p.y) / TAU;
	float n = own.z > 0.80 ? 8.0 : 12.0;
	float q = fract(a * n + 0.5) - 0.5;
	float big = step(abs(fract(a * 4.0 + 0.5) - 0.5), 0.5 / n);
	float x = q / n * TAU * r;
	float m;
	if (own.y > 0.55) {
		m = smoothstep(aa, -aa, abs(x) - mix(0.018, 0.034, big)) * smoothstep(aa, -aa, abs(r - 0.79) - mix(0.07, 0.11, big));
	} else {
		m = smoothstep(aa, -aa, length(vec2(x, r - 0.79)) - mix(0.036, 0.062, big));
	}
	float rim = smoothstep(aa, -aa, abs(r - 0.93) - 0.010) * step(0.35, own.z);
	// what it says
	float t = hour + ahead;
	float now = TIME * beat + own.x * 60.0 + own_sec;
	float per = own.z > 0.5 ? 5.0 : 2.5;
	float sec = floor(now * per) / per / 60.0;
	float hs = max(hand(p, t / 12.0, 0.50, 0.060, 0.030, aa), hand(p, fract(t), 0.76, 0.044, 0.020, aa));
	hs = max(hs, smoothstep(aa, -aa, r - 0.075));
	vec3 red = vec3(0.34, 0.03, 0.02);
	float sm;
	if (own.z > 0.5) {
		vec2 c = p - vec2(0.0, 0.46);
		float g = length(c);
		m *= smoothstep(-aa, aa, g - 0.26);
		m = max(m, smoothstep(aa, -aa, abs(g - 0.23) - 0.008) * 0.8);
		sm = hand(c, sec, 0.19, 0.012, 0.008, aa);
	} else {
		sm = hand(p, sec, 0.82, 0.010, 0.006, aa);
	}
	vec3 col = mix(face, ink, clamp(max(m, rim * 0.7), 0.0, 1.0));
	col = mix(col, mix(ink, vec3(0.03, 0.05, 0.14), step(0.40, own.y) * step(k, 0.54)), hs);
	col = mix(col, red, sm * step(k, 0.86));
	col = mix(col, ink, sm * step(0.86, k));
	col *= mix(0.45, 1.0, smoothstep(1.02, 0.90, r));
	ALBEDO = col;
	// the glass over it is a little round, and every lamp in the room is in it somewhere
	vec3 bulge = TANGENT * p.x * 0.42 - BINORMAL * p.y * 0.42;
	NORMAL = normalize(NORMAL + bulge * smoothstep(9.0, 3.0, far) + bulge * 0.35);
	ROUGHNESS = 0.10;
	SPECULAR = 0.62;
	METALLIC = metal * (1.0 - hs);
}
