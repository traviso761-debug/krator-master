shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// PRECIOUS OPAL: a milky stone packed with grains, each a stack of tiny spheres set its own way. A grain sends back one colour, and only to an eye in the right
// place: as one walks past, the red ones go out and the green ones light. It gives no light of its own: the colour is all in what it reflects. At any moment
// four in five are only milk, and those that answer lie much the same way, so that a stone is mostly green, or mostly blue (all of them lit at once is a mosaic).
uniform float cell = 0.028;                                  // a grain, metres
uniform vec3 body : source_color = vec3(0.74, 0.84, 0.88);   // the milk
uniform vec3 deep : source_color = vec3(0.10, 0.24, 0.34);   // what is under it
uniform float fire = 1.0;
uniform float rough = 0.10;
uniform float zone = 0.0;                                    // of a great stone: whole tracts of it, so many metres wide, lie one way, and light and go out together
uniform sampler2D grain : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;

varying vec3 wp;
varying vec3 wn;

vec3 h3(vec3 p) {
	uvec3 q = uvec3(ivec3(p) + 32768);
	q = q * 1664525u + 1013904223u;
	q.x += q.y * q.z; q.y += q.z * q.x; q.z += q.x * q.y;
	q ^= q >> uvec3(16u);
	q.x += q.y * q.z; q.y += q.z * q.x; q.z += q.x * q.y;
	return vec3(q & uvec3(0xffffu)) / 65535.0;
}

vec3 spectrum(float t) {                                      // 0 red ... 1 violet, linear
	vec3 c = clamp(vec3(1.7 - abs(t - 0.02) * 4.6, 1.35 - abs(t - 0.42) * 3.8, 1.5 - abs(t - 0.78) * 3.9), 0.0, 1.0);
	c.r += smoothstep(0.78, 1.0, t) * 0.55;
	return c * c;
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

// the grain at p: x the distance to its edge, and its own way of lying
float grains(vec3 p, out vec3 id) {
	vec3 b = floor(p);
	float d1 = 9.0;
	float d2 = 9.0;
	for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) for (int k = -1; k <= 1; k++) {
		vec3 c = b + vec3(float(i), float(j), float(k));
		vec3 o = c + h3(c) * 0.9 + 0.05 - p;
		float d = dot(o, o);
		if (d < d1) { d2 = d1; d1 = d; id = c; } else if (d < d2) { d2 = d; }
	}
	return sqrt(d2) - sqrt(d1);
}

void fragment() {
	vec3 V = normalize(CAMERA_POSITION_WORLD - wp);
	vec3 N = normalize(wn);
	vec3 R = refract(-V, N, 1.0 / 1.45);
	float px = length(fwidth(wp)) / cell;
	float far = smoothstep(0.35, 1.6, px);
	vec3 c = mix(deep, body, 0.55 + 0.35 * texture(grain, vec2(wp.x + wp.z, wp.y) * 0.7).g);
	float metal = 0.0;
	for (int l = 0; l < 2; l++) {
		vec3 id;
		vec3 p = (wp + R * cell * (0.35 + 1.5 * float(l))) / cell * (l == 0 ? 1.0 : 0.62);
		float e = grains(p + float(l) * 17.3, id);
		vec3 h = h3(id + 91.0);
		vec3 ax = normalize(h * 2.0 - 1.0 + 0.001);
		float base = 0.30;
		float many = 0.0;
		if (zone > 0.0) {
			vec3 zi;
			grains((wp + 0.35 * zone * sin(wp.yzx * 11.0) + R * cell * 2.0 * float(l)) / zone + 40.0, zi);
			vec3 zh = h3(zi + 7.0);
			ax = normalize(ax * 0.42 + normalize(zh * 2.0 - 1.0 + 0.001));
			base = 0.04 + 0.62 * h3(zi + 23.0).x;
			many = 0.34;
		}
		float a = abs(dot(ax, -R));                              // how it lies to the eye
		float t = clamp(base + (h.x - 0.5) * mix(0.42, 0.26, step(0.001, zone)) + (1.0 - a) * 0.62, 0.0, 1.0);
		float on = smoothstep(0.86, 1.16, h.y * (1.0 - many) + (0.38 + 1.9 * many) * a) * smoothstep(0.0, 0.34, e);
		on *= mix(1.0, 0.45, far) * (l == 0 ? 0.9 : 0.55) * fire;
		c = mix(c, spectrum(t) * 1.05 + 0.02, clamp(on, 0.0, 1.0) * 0.82);
		metal = max(metal, on * 0.5);
	}
	ALBEDO = c;
	METALLIC = clamp(metal, 0.0, 0.55);
	SPECULAR = 0.6;
	ROUGHNESS = rough;
	CLEARCOAT = 0.6;
	CLEARCOAT_ROUGHNESS = 0.05;
}
