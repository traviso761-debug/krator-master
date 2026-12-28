shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
// THE DAY, FALLING: five grams of sand a second from the crown of the Upper Glass to the wheel in the Lower. Time is slow down there, so the sand is: it leaves the
// Assembly's floor at twenty metres a second, is seen as single grains from the second landing of the stacks, drifts like snow at the fourth, and stands as a pillar over
// the wheel, where a grain has been on its way for forty minutes. Nothing is added on the way; the same grains only stand closer.
// One upright card about the axis, turned to whoever looks (x across it in metres, y up); every grain has its own place round the axis, so walking round it one sees
// round it. How fast it goes is a matter of how deep it is (world y), and of nothing else, so whatever room draws a piece of it draws the same sand.
uniform vec3 lit = vec3(1.0);              // the light that comes down with it
uniform vec3 sand = vec3(0.80, 0.63, 0.38);
uniform float mist = 0.0;                  // what is too fine to be seen as grains
uniform float top = 62.0;                  // where it leaves the glass
uniform float floor_y = 40.0;              // from here down it slows
uniform float deep = 9.4;                  // metres in which it slows by e
uniform float grain = 0.0022;
uniform float wink = 1.0;                  // (the lid at the top goes to for a breath, at every bell)
instance uniform float dim = 1.0;
varying vec3 wp;
varying vec2 right2;
varying float across;

float h1(float n) { return fract(sin(n * 12.9898 + 4.1414) * 43758.5453); }
float speed(float y) { return y > floor_y ? sqrt(max(18.0 * (top - y), 0.04)) : sqrt(18.0 * (top - floor_y)) * exp(-(floor_y - y) / deep); }
float way(float y) {                       // how long a grain that is here has been falling, less what it took to the floor
	float v0 = sqrt(18.0 * (top - floor_y));
	return y > floor_y ? (sqrt(max(top - y, 0.0)) - sqrt(top - floor_y)) / 2.1213 : deep / v0 * (exp((floor_y - y) / deep) - 1.0);
}
float wide(float y) {                      // the pillar's radius
	float d = max(floor_y - y, 0.0);
	return mix(0.008, 0.36, smoothstep(6.0, 70.0, d) * smoothstep(0.0, 1.0, d / 58.0));
}

void vertex() {
	vec3 axis = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 to = CAMERA_POSITION_WORLD.xz - axis.xz;
	to /= max(length(to), 0.001);
	right2 = vec2(to.y, -to.x);
	wp = vec3(axis.x + right2.x * VERTEX.x, axis.y + VERTEX.y, axis.z + right2.y * VERTEX.x);
	across = VERTEX.x;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
}

void fragment() {
	float y = wp.y;
	float v = speed(y);
	float T = way(y);
	float R = wide(y);
	float w = max(length(vec2(dFdx(across), dFdy(across))), 1e-5);
	float t = mod(TIME, 512.0);
	// how close two grains of one string are: a hand's breadth where they fly, a finger's where they stand. Strings of two gauges, one fading into the other
	float space = max(0.010, v * 0.020);
	float lev = log2(max(v / (space * 0.5), 1.0)) * 0.5;
	float l0 = floor(lev);
	float lf = lev - l0;
	float streak = grain * 0.5 + v * 0.0085;
	float dense = clamp(grain * 1.6 / streak, 0.10, 1.0);
	float clear = 1.0;
	float tone = 0.0;
	float got = 0.0;
	for (int j = 0; j < 30; j++) {
		float fj = float(j);
		float odd = mod(fj, 2.0);
		float rate = 0.5 * exp2(2.0 * (l0 + odd));
		float s = (T - t) * rate + h1(fj * 3.7) * 64.0;
		float n = floor(s);
		float f = s - n - 0.5;
		n = mod(n, 256.0);
		float g = h1(n + fj * 17.0);
		float th = 6.2831853 * h1(fj * 1.31 + 0.5);
		float r = R * sqrt(h1(fj * 7.77 + 2.0));
		vec2 at = vec2(cos(th), sin(th)) * r + (vec2(h1(n * 1.7 + fj), h1(n * 2.3 + fj * 5.0)) - 0.5) * R * 0.5;
		float dx = abs(across - dot(at, right2));
		float dy = abs(f / rate * v);
		float gx = grain * (0.6 + 0.8 * g);
		float soft = max(w, gx * 0.5);
		float a = smoothstep(gx + soft, max(gx - soft, 0.0), dx) * min(1.0, gx / w) * smoothstep(streak + max(grain, w), max(streak - grain, 0.0), dy);
		a *= dense * mix(1.0 - lf, lf, odd) * 1.6;
		a = clamp(a, 0.0, 1.0);
		tone += a * clear * (0.62 + 0.76 * g);
		got += a * clear;
		clear *= 1.0 - a;
	}
	float haze = mist * exp(-across * across / (R * R * 0.6)) * smoothstep(20.0, 60.0, floor_y - y);
	// from far off the whole thread is thinner than a pixel, and is still there
	float line = clamp(0.0036 / w, 0.0, 1.0) * exp(-across * across / max(R * R, w * w * 0.7)) * 0.75 * (1.0 - smoothstep(0.0, 30.0, floor_y - y));
	float al = 1.0 - clear * (1.0 - haze * 0.5) * (1.0 - line);
	tone = got > 0.001 ? tone / got : 1.0;
	ALBEDO = sand * lit * wink * dim * mix(tone, 0.9, clamp((haze + line) / max(al, 0.001), 0.0, 1.0));
	ALPHA = clamp(al, 0.0, 1.0) * clamp(dim, 0.0, 1.0);
	FOG = vec4(0.0);
}
