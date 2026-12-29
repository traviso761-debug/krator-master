shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// PERFECT WALLS (ls_z_abbot.gd): lime laid on by one person in one day, thrown, floated and rubbed with a stone, so that the light goes over it as over an egg. The only marks on it are
// where people have leaned: `spots` (in the world: x, y, z, how large), as dark and as smooth as a much read page.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean_c = vec3(0.6);
uniform vec3 tint = vec3(0.80, 0.755, 0.665);
uniform float tile = 2.6;
uniform float grain = 0.30;
uniform vec4 spots[16];
uniform int spots_n = 0;
uniform vec3 grease = vec3(0.50, 0.40, 0.285);
varying vec3 wp;
varying vec3 wn;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}
float v3(vec3 p) { return (vn(p.xy + p.z * 0.31) + vn(p.yz + p.x * 0.37) + vn(p.zx + p.y * 0.29)) / 3.0; }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(wn);
	vec3 w = pow(abs(n), vec3(5.0));
	w /= w.x + w.y + w.z;
	vec3 q = wp / tile;
	vec3 a = (texture(alb, q.zy).rgb * w.x + texture(alb, q.xz).rgb * w.y + texture(alb, q.xy).rgb * w.z) / mean_c;
	vec2 bx = texture(nrm, q.zy).xy * 2.0 - 1.0;
	vec2 by = texture(nrm, q.xz).xy * 2.0 - 1.0;
	vec2 bz = texture(nrm, q.xy).xy * 2.0 - 1.0;
	vec3 bend = vec3(0.0, -bx.y, bx.x) * w.x + vec3(by.x, 0.0, -by.y) * w.y + vec3(bz.x, -bz.y, 0.0) * w.z;
	vec3 c = mix(vec3(1.0), a, grain) * tint;
	float big = v3(wp * 0.55) * 0.6 + v3(wp * 1.6 + 9.0) * 0.4;
	c *= mix(0.90, 1.07, smoothstep(0.25, 0.75, big));
	c *= mix(vec3(1.0, 0.985, 0.955), vec3(1.0, 1.0, 1.0), smoothstep(0.35, 0.65, v3(wp * 0.23 + 4.0)));
	float ro = 0.72 + 0.14 * (v3(wp * 2.7) - 0.5);
	float sp = 0.0;
	for (int i = 0; i < spots_n; i++) {
		vec3 d = wp - spots[i].xyz;
		float r = length(d * vec3(1.0, 0.82, 1.0)) / spots[i].w + 0.35 * (v3(wp * 9.0 + float(i)) - 0.5);
		sp = max(sp, 1.0 - smoothstep(0.35, 1.0, r));
	}
	c = mix(c, c * grease, sp * (0.62 + 0.38 * v3(wp * 23.0)));
	ro = mix(ro, 0.36, sp);
	ALBEDO = c;
	ROUGHNESS = ro;
	SPECULAR = 0.32;
	vec3 soft = vec3(v3(wp * 1.9) - 0.5, v3(wp * 1.9 + 20.0) - 0.5, v3(wp * 1.9 + 40.0) - 0.5);
	vec3 N = normalize(n + bend * 0.13 * mix(1.0, 0.3, sp) + soft * 0.075);
	NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz);
}
