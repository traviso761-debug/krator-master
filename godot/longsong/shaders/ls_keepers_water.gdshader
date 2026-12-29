shader_type spatial;
render_mode cull_back, depth_draw_never, diffuse_burley, specular_schlick_ggx;
// BLACK WATER (ls_z_keepers.gd, the Cistern). It has no bottom that one could see. What stands over it stands in it as well: the builder has built all of that a second time, upside down,
// and here it is seen through the surface, shaken by it, and darker the steeper one looks. `drops`: rings, where, when and how hard (as in ls_mirror.gdshader).
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D dep : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 deep = vec3(0.0035, 0.0050, 0.0048);
uniform vec3 tint = vec3(0.92, 0.97, 0.90);
uniform float steep = 0.09;
uniform float wave = 0.016;
uniform vec4 drops[8];
uniform float now = 0.0;
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

float h21(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec3 vnd(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	vec2 du = 30.0 * f * f * (f * (f - 2.0) + 1.0);
	float a = h21(i); float b = h21(i + vec2(1.0, 0.0)); float c = h21(i + vec2(0.0, 1.0)); float d = h21(i + vec2(1.0, 1.0));
	return vec3(a + (b - a) * u.x + (c - a) * u.y + (a - b - c + d) * u.x * u.y, du * (vec2(b - a, c - a) + (a - b - c + d) * u.yx));
}
float behind(vec2 uv, mat4 inv) {
	vec4 q = inv * vec4(uv * 2.0 - 1.0, texture(dep, uv).r, 1.0);
	return -q.z / q.w;
}

void fragment() {
	vec2 p = wp.xz;
	float t = TIME;
	vec2 g = vnd(p * 0.6 + vec2(0.05, 0.03) * t).yz * 0.5;
	g += vnd(mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p * 1.7 - vec2(0.09, 0.04) * t).yz * 0.30;
	g *= wave;
	for (int i = 0; i < 8; i++) {
		float age = now - drops[i].z;
		if (drops[i].w <= 0.0 || age < 0.0 || age > 7.0) { continue; }
		vec2 v = p - drops[i].xy;
		float r = length(v) + 1e-4;
		float s = r - 0.55 * age;
		g += v / r * drops[i].w * 0.16 * cos(s * 30.0) * exp(-s * s / (0.05 + 0.03 * age)) * exp(-0.55 * age) / (1.0 + 0.9 * r);
	}
	vec3 n = normalize(vec3(-g.x, 1.0, -g.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float here = -VERTEX.z;
	vec2 off = (VIEW_MATRIX * vec4(-g.x, 0.0, -g.y, 0.0)).xy * 1.4 / max(here * 0.35, 0.8);
	vec2 uv = SCREEN_UV + off;
	if (behind(uv, INV_PROJECTION_MATRIX) < here - 0.02) { uv = SCREEN_UV; }
	float cs = clamp(abs(normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz).y), 0.0, 1.0);
	float see = mix(steep, 1.0, pow(1.0 - cs, 2.7));
	EMISSION = textureLod(scr, uv, 0.6).rgb * tint * see;
	ALBEDO = deep;
	ROUGHNESS = 0.05;
	SPECULAR = 0.35;
	METALLIC = 0.0;
}
