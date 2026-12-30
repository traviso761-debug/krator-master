shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A PUMPKIN'S SKIN (cd_yard_shed.gd gourds): ribs with a dark furrow between them, pale scratches that run from the stalk down, green about the stalk where it was the last to ripen, a pale
// patch where it lay. UV.x: which rib (ten to a gourd, twenty numbers to each), and how far across it; UV.y: 0 at the flower, 1 at the stalk.
uniform vec3 tint = vec3(0.44, 0.13, 0.016);         // linear
uniform vec3 deep = vec3(0.20, 0.044, 0.006);         // the furrow
uniform vec3 unripe = vec3(0.050, 0.075, 0.020);
uniform vec3 lain = vec3(0.50, 0.33, 0.13);
uniform float shine = 0.42;
varying vec3 nn;

float h1(vec2 q) { vec3 p3 = fract(vec3(q.xyx) * 0.1031); p3 += dot(p3, p3.yzx + 33.33); return fract((p3.x + p3.y) * p3.z); }
float vn(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	float id = floor(UV.x / 20.0);
	float a = UV.x - id * 20.0;                       // 0 .. 10 round it
	float r = abs(fract(a) - 0.5) * 2.0;              // 0 on the rib's back, 1 in the furrow
	vec2 w = vec2(a, UV.y);
	float one = h1(vec2(id, 3.0));
	vec3 c = tint * mix(vec3(0.80, 0.70, 0.60), vec3(1.10, 1.22, 1.35), one);
	c = mix(c, deep, smoothstep(0.62, 1.0, r) * 0.80);
	float fine = clamp(1.0 - fwidth(a) * 6.0, 0.0, 1.0);
	float s = vn(vec2(a * 9.0 + id * 7.0, UV.y * 3.0));
	c *= mix(1.0, 0.78 + 0.44 * s, 0.75 * fine + 0.1);
	float scratch = smoothstep(0.80, 0.90, vn(vec2(a * 26.0 + id * 3.0, UV.y * 5.0 + a))) * fine;
	c = mix(c, lain, scratch * 0.55);
	float pits = smoothstep(0.86, 0.92, vn(vec2(a * 14.0, UV.y * 46.0) + id * 11.0)) * fine;
	c = mix(c, deep * 0.6, pits * 0.5);
	float g = smoothstep(0.80 + 0.12 * vn(vec2(a * 2.0, id)), 1.0, UV.y + 0.05 * (s - 0.5));
	c = mix(c, unripe, g * mix(0.35, 0.95, h1(vec2(id, 9.0))));
	vec2 spot = vec2(abs(fract((a - 10.0 * h1(vec2(id, 5.0))) / 10.0 + 0.5) - 0.5) * 3.2, UV.y - 0.30);
	c = mix(c, lain, smoothstep(0.42, 0.26, length(spot) + 0.10 * (vn(vec2(a * 3.0, UV.y * 9.0)) - 0.5)) * 0.62);
	ALBEDO = c;
	ROUGHNESS = mix(shine, 0.78, 0.5 * scratch + 0.4 * g) + 0.10 * (s - 0.5);
	SPECULAR = 0.42;
}
