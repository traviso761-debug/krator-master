shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// STILL BLACK WATER UNDER A ROOF. Opaque on purpose: the screen-space reflections that make a cistern are drawn for opaque
// surfaces only, and core/water's own still water (shaders/water_still.gdshader) reads the depth and is not. Real ripples: two
// fields of quintic noise crossing, and rings where drops fall. The Sanctum's fountains and ponds in daylight use core/water.
uniform vec3 deep = vec3(0.0035, 0.0065, 0.0070);
uniform float rough = 0.025;
uniform float ripple = 0.035;
uniform float scale = 0.55;
uniform float flow = 0.05;
uniform vec4 drop = vec4(0.0, 0.0, 0.0, 0.0);   // world x, z of a drip, its reach, its strength
uniform vec3 ring = vec3(0.37, 6.0, 1.4);       // its rings: how many drops a second, how many seconds one is followed, metres a second ...
uniform vec2 ringk = vec2(9.0, 1.6);            // ... radians a metre, and how narrow the train of them is (a cistern's; a basin's are 90 and 14)
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
float field(vec2 p) {
	float t = TIME * flow;
	return gn(p * scale + vec2(t * 3.0, t * 1.7)) + 0.5 * gn(p.yx * scale * 2.3 - vec2(t * 2.0, -t * 4.0)) + 0.22 * gn(p * scale * 5.1 + vec2(-t * 6.0, t * 5.0));
}

void fragment() {
	vec2 p = wp.xz;
	float e = 0.05;
	float h = field(p);
	vec2 g = vec2(field(p + vec2(e, 0.0)) - h, field(p + vec2(0.0, e)) - h) / e * ripple;
	if (drop.w > 0.0) {
		vec2 d = p - drop.xy;
		float r = length(d);
		float t = fract(TIME * ring.x) * ring.y;
		float w = sin((r - t * ring.z) * ringk.x) * exp(-abs(r - t * ring.z) * ringk.y) * exp(-t * 0.5) * smoothstep(drop.z, 0.0, r);
		g += normalize(d + 1e-4) * w * drop.w;
	}
	float far = clamp(length(CAMERA_POSITION_WORLD - wp) / 60.0, 0.0, 1.0);
	vec3 n = normalize(vec3(-g.x, 1.0, -g.y) * vec3(1.0 - 0.6 * far, 1.0, 1.0 - 0.6 * far));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = deep;
	ROUGHNESS = rough;
	SPECULAR = 0.6;
	METALLIC = 0.0;
}
