shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// GRASS, blade by blade, where one stands; farther off it goes down into the ground, which has its colour. UV: x a number of its own, y from its foot (0) to its tip (1).
uniform vec3 foot = vec3(0.030, 0.042, 0.010);
uniform vec3 tip = vec3(0.155, 0.205, 0.050);
uniform vec3 dry = vec3(0.30, 0.25, 0.105);
uniform float share_dry = 0.10;
uniform float from = 18.0;
uniform float to = 32.0;
uniform float sway = 0.045;
varying float tone;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float d = distance(w, CAMERA_POSITION_WORLD);
	float k = 1.0 - smoothstep(from, to, d + (UV.x - 0.5) * 8.0);
	tone = vn(w.xz * 0.45) * 0.7 + vn(w.xz * 2.3) * 0.3;
	float g = 0.5 + 0.5 * sin(TIME * 0.8 + w.x * 0.35 + w.z * 0.21);
	VERTEX.y *= k * mix(0.75, 1.25, tone);
	VERTEX.xz += vec2(sin(TIME * 1.7 + w.x * 1.1 + UV.x * 6.0), cos(TIME * 1.3 + w.z * 0.9 + UV.x * 9.0)) * sway * UV.y * UV.y * g * k;
	NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), 0.72));
}

void fragment() {
	float v = clamp(UV.y, 0.0, 1.0);      // (at a blade's edge it can be less than nothing, and then there would be a light in the grass)
	vec3 c = mix(foot, tip * mix(0.72, 1.22, tone), pow(v + 1e-4, 0.8));
	c = mix(c, dry * (0.4 + 0.6 * v), step(1.0 - share_dry, fract(UV.x * 7.31)));
	c *= 0.82 + 0.36 * fract(UV.x * 3.17);
	ALBEDO = c;
	BACKLIGHT = c * 0.55 * v;
	ROUGHNESS = 0.72;
	SPECULAR = 0.22;
	NORMAL = normalize(FRONT_FACING ? NORMAL : -NORMAL);
}
