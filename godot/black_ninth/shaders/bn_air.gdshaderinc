// WHAT THE LAND NEAR BY AND THE RIM FAR OFF HAVE IN COMMON (bn_land.gdshader, bn_rim.gdshader): the last of the sun over the shadow of the rim, and the air
// between. Set by bn_land.gd, `sun` and `air`, after the sky has set its lamps (black_ninth.gd, `_after_sky`)

uniform vec3 sun_dir = vec3(-1.0, 0.03, 0.0);
uniform vec3 sun_col = vec3(0.0);          // what the engine's sun has lost
uniform vec2 rim = vec2(1200.0, 3600.0);    // how high the rim is on the sun's side, and how far
// THE AIR BETWEEN. A basin without wind fills with haze from below: what stands far off is lost at its foot first, and keeps its top
uniform vec4 haze = vec4(0.00003, 0.0009, 95.0, -36.0);      // a metre of it anywhere, a metre of it on the floor, how high it lies, where the floor is
uniform vec2 mist = vec2(0.0, 7.0);      // and what lies on the floor when the air has stood still all night: a metre of it down there, how high it lies
uniform vec3 haze_col = vec3(0.0);
uniform vec3 glow_dir = vec3(0.0, 1.0, 0.0);      // toward what lights it, and how much more it is on that side
uniform vec3 glow_col = vec3(0.0);

float h21(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float air(vec3 eye, vec3 p) {
	vec3 v = p - eye;
	float h = haze.z * mix(0.65, 1.40, vn(p.xz / 1300.0 + 2.0));      // (its top is no lid)
	float a = exp(-max(eye.y - haze.w, 0.0) / h);
	float b = exp(-max(p.y - haze.w, 0.0) / h);
	float m = abs(v.y) < 2.0 ? 0.5 * (a + b) : h * (a - b) / v.y;
	float far = length(v);
	float t = far * (haze.x + haze.y * m);
	if (mist.x > 0.0) {      // (in banks: thin where the ground rises, and never up to the house)
		a = exp(-max(eye.y - haze.w, 0.0) / mist.y);
		b = exp(-max(p.y - haze.w, 0.0) / mist.y);
		m = abs(v.y) < 1.0 ? 0.5 * (a + b) : mist.y * (a - b) / v.y;
		t += max(far - 25.0, 0.0) * mist.x * m * (0.35 + 1.3 * vn(p.xz / 150.0 + 7.0) * mix(0.6, 1.4, vn(p.xz / 47.0 + 3.0)));
	}
	return 1.0 - exp(-t);
}

// what of that air one sees in this direction
vec3 air_colour(vec3 eye, vec3 p) {
	float g = max(dot(normalize(p - eye), glow_dir), 0.0);
	g *= g;
	return haze_col + glow_col * g * g;
}

// the last of the sun: whatever is above the line that the rim's shadow draws
vec3 last_sun(vec3 p, vec3 n) {
	if (sun_col.r <= 0.0005) {
		return vec3(0.0);
	}
	vec2 h = normalize(sun_dir.xz);
	float along = -dot(p.xz, h);
	float across = dot(p.xz, vec2(-h.y, h.x));
	float line = rim.x * (0.90 + 0.22 * vn(vec2(across / 330.0, 2.5)) + 0.07 * vn(vec2(across / 90.0, 8.5))) - (along + rim.y) * (sun_dir.y / length(sun_dir.xz));
	return sun_col * max(dot(n, sun_dir), 0.0) * smoothstep(line - 14.0, line + 14.0, p.y);
}
