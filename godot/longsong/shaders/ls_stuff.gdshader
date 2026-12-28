shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A PICTURE LAID BY THE METRE: the Order's own patterns (core/materials/patterns/order), which are not square and are not stone: glyph tiles, mosaic,
// chased gilt, painted walls. UV in metres (sanctum/sn_kit.gd); `tile`: how wide and how high one picture is there; `org`: where it begins. Or, with `fit`,
// UV 0..1 over the whole face (sn_kit.gd, `panel`), and `win` is the piece of the picture that goes on it.
// `noblue`: the house keeps its blue for glass and mosaic, so paint that is blue in the picture is malachite here. `gild`: what is yellow in it is metal.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tile = vec2(1.0);
uniform vec2 org = vec2(0.0);
uniform bool fit = false;
uniform vec4 win = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec3 tint = vec3(1.0);
uniform float sat = 1.0;
uniform float nscale = 0.7;
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float metal = 0.0;
uniform float gild = 0.0;
uniform float noblue = 0.0;
uniform float spec = 0.45;
uniform float age = 0.0;            // faded and rubbed, in patches metres wide
uniform vec3 under = vec3(0.60, 0.55, 0.46);        // what shows where it is rubbed through

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 uv = fit ? mix(win.xy, win.zw, UV) : (UV - org) / tile;
	vec3 a = texture(alb, uv).rgb;
	float l = dot(a, vec3(0.2126, 0.7152, 0.0722));
	if (noblue > 0.0) {
		float b = smoothstep(0.0, 0.10, a.b - max(a.r, a.g * 1.05)) * noblue;
		a = mix(a, vec3(0.16, 0.62, 0.40) * (l * 1.35 + 0.006), b);
	}
	float y = smoothstep(0.05, 0.22, min(a.r, a.g) - a.b) * smoothstep(0.06, 0.22, a.r) * smoothstep(0.42, 0.60, a.g / max(a.r, 1e-3));
	float m = max(metal, y * gild);
	a = mix(vec3(dot(a, vec3(0.2126, 0.7152, 0.0722))), a, sat) * tint;
	float r = texture(rgh, uv).r * rough_mul + rough_add;
	if (age > 0.0) {
		vec2 q = fit ? UV * 7.0 : UV;
		float w = smoothstep(0.52, 0.86, vn(q * 0.45) * 0.55 + vn(q * 2.1 + 9.0) * 0.30 + vn(q * 11.0) * 0.15) * age;
		a = mix(a, under * (0.7 + 0.6 * vn(q * 23.0)), w * 0.75);
		a *= 1.0 - 0.18 * age * vn(q * 0.21 + 4.0);
		m *= 1.0 - w;
		r = mix(r, 0.9, w);
	}
	ALBEDO = a;
	METALLIC = m;
	ROUGHNESS = clamp(mix(r, min(r, 0.42), y * gild), 0.05, 1.0);
	SPECULAR = spec;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = nscale;
}
