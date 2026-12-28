shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A FLOOR THAT NEVER DRIES: stone as dark as wet stone is, and where it has been walked hollow and in its joints the water stands. What lies under water is darker still and has no grain
// of its own, only what is over it. UV in metres.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform float tile = 2.7;
uniform vec3 tint : source_color = vec3(0.36, 0.36, 0.34);
uniform float sat = 0.5;
uniform float nscale = 0.7;
uniform float water = 0.5;                  // how much of it stands under water
uniform float reach = 1.0;                  // how far apart its puddles are

const vec3 L = vec3(0.2126, 0.7152, 0.0722);
float h1(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float vn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}

void fragment() {
	vec2 uv = UV / tile;
	vec3 c = texture(alb, uv).rgb;
	float l = dot(c, L) / mean_l;
	vec3 t = mix(vec3(l), c / mean_l, sat) * tint;
	vec2 q = UV / reach;
	float low = 0.62 * vn(q * 0.62 + 5.0) + 0.38 * vn(q * 1.9 + 17.0);      // where it has been walked hollow
	float over = (low - 1.0 + water) * 3.2 + (1.0 - clamp(l, 0.0, 1.6)) * 0.85;      // how high it stands over the stone
	float pool = smoothstep(0.02, 0.22, over);
	float damp = smoothstep(-0.9, 0.05, over);
	ALBEDO = t * mix(1.0, 0.58, damp) * mix(1.0, 0.62, pool);
	ROUGHNESS = mix(mix(0.62, 0.26, damp), 0.035, pool);
	SPECULAR = 0.5;
	vec3 n = texture(nrm, uv).rgb;
	NORMAL_MAP = mix(n, vec3(0.5, 0.5, 1.0), pool * 0.97);
	NORMAL_MAP_DEPTH = nscale;
}
