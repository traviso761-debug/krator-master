shader_type spatial;
render_mode cull_back, depth_draw_opaque, diffuse_burley, specular_schlick_ggx, blend_mix;
// BLOWN GLASS, OLD: clear where one looks through it square on, and nearly solid at its edge, with the seeds and the slow waves that glass had when somebody blew it.
uniform vec3 tint = vec3(0.70, 0.80, 0.72);
uniform float body = 0.06;
uniform float edge = 0.62;
uniform vec3 glow = vec3(0.0);           // the sun in it
instance uniform float dim = 1.0;
varying vec3 op;

float h1(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h1(i), h1(i + vec3(1, 0, 0)), f.x), mix(h1(i + vec3(0, 1, 0)), h1(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h1(i + vec3(0, 0, 1)), h1(i + vec3(1, 0, 1)), f.x), mix(h1(i + vec3(0, 1, 1)), h1(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex() { op = VERTEX; }
void fragment() {
	vec3 n = NORMAL;
	float w = vn(op * vec3(1.6, 5.0, 1.6));
	n = normalize(n + 0.05 * vec3(dFdx(w), dFdy(w), 0.0) / max(fwidth(op.y), 0.0005) * 0.01);
	float f = 1.0 - clamp(dot(n, VIEW), 0.0, 1.0);
	float rim = pow(f, 2.6);
	float seed = smoothstep(0.90, 0.96, vn(op * 38.0)) * 0.35;
	ALBEDO = tint * 0.35;
	EMISSION = glow * dim * (rim * 1.2 + seed + 0.03);
	ALPHA = clamp(body + rim * edge + seed * 0.4, 0.0, 0.95);
	ROUGHNESS = 0.05;
	SPECULAR = 0.8;
	NORMAL = n;
}
