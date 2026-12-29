shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// BRICK WITH THE FROST GROWING ON IT: thick within `reach` of the three pits, in feathers farther off, and first on what looks up. Lengths and the pits' middles
// are the zone's own (the wall is one mesh with it), so the caves may be set down anywhere. UV in metres.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : filter_linear_mipmap_anisotropic, repeat_enable, hint_normal;
uniform sampler2D rgh : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ice : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ice_n : filter_linear_mipmap_anisotropic, repeat_enable, hint_normal;
uniform float tile = 2.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 pit0 = vec3(-10.66, -0.5, 0.0);
uniform vec3 pit1 = vec3(0.0, -0.5, -10.66);
uniform vec3 pit2 = vec3(0.0, -0.5, 10.66);
uniform float reach = 7.5;
uniform float more = 0.0;
uniform float wet = 0.0;      // how much melt water stands in the hollows of a floor
varying vec3 lp;
varying vec3 ln;

void vertex() {
	lp = VERTEX;
	ln = NORMAL;
}
float h1(vec3 p) { p = fract(mod(p, 4096.0) * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float n3(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h1(i), h1(i + vec3(1, 0, 0)), f.x), mix(h1(i + vec3(0, 1, 0)), h1(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h1(i + vec3(0, 0, 1)), h1(i + vec3(1, 0, 1)), f.x), mix(h1(i + vec3(0, 1, 1)), h1(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void fragment() {
	float d = min(distance(lp, pit0), min(distance(lp, pit1), distance(lp, pit2)));
	float n = n3(lp * 0.55) * 0.44 + n3(lp * 1.9 + 7.0) * 0.26 + n3(lp * 7.0 + 31.0) * 0.18 + n3(lp * 26.0 + 3.0) * 0.12;
	float f = 1.12 - d / reach + (n - 0.5) * 1.5 + 0.38 * max(0.0, normalize(ln).y) + more;
	vec4 s = texture(ice, UV / 1.6);
	float hoar = smoothstep(0.34, 0.74, f + (s.g - 0.6) * 0.5);
	vec4 a = texture(alb, UV / tile);
	ALBEDO = mix(a.rgb * tint * mix(1.0, 0.62, smoothstep(0.0, 0.34, f)), s.rgb * vec3(0.86, 0.95, 1.0), hoar);
	float pool = wet * (1.0 - hoar) * smoothstep(0.46, 0.60, n3(lp * 0.62 + 17.0) * 0.62 + n3(lp * 2.3 + 5.0) * 0.26 + (1.0 - a.g) * 0.16);
	ALBEDO *= mix(1.0, 0.50, pool);
	NORMAL_MAP = mix(mix(texture(nrm, UV / tile).rgb, texture(ice_n, UV / 1.6).rgb, hoar * 0.7), vec3(0.5, 0.5, 1.0), pool * 0.94);
	NORMAL_MAP_DEPTH = 0.9;
	ROUGHNESS = mix(mix(clamp(texture(rgh, UV / tile).g, 0.45, 1.0), 0.55, hoar), 0.05, pool);
	SPECULAR = 0.3;
}
