shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// BOARDS, OR CLAY TILES, THAT PEOPLE HAVE WALKED ON (ls_z_readers.gd, `walked`; the Secretary's floor and the Study's as well). The house's own stone shader on one picture, and along the ways people have
// always gone the wax is off it: it is paler and duller there, and its grain has gone down. UV: the zone's own metres, and `worn` too.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.9;
uniform vec3 tint = vec3(1.0);          // linear
uniform float mean_l = 0.3;
uniform float macro_k = 0.3;
uniform float sat = 1.0;
uniform float rough_mul = 0.6;
uniform float rough_add = 0.0;
uniform float nscale = 0.3;
uniform float spec = 0.5;
uniform vec4 worn[36];                  // as sn_floor's: xy from point to point, z 1 where a line ends, w half its width there
uniform int worn_n = 0;
uniform float worn_k = 0.7;
uniform vec2 worn_to = vec2(1.4, -0.08);       // how much paler, how much duller

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}
float ways(vec2 m) {
	float k = 0.0;
	for (int i = 0; i < worn_n - 1; i++) {
		if (worn[i].z > 0.5) { continue; }
		vec2 a = worn[i].xy;
		vec2 d = worn[i + 1].xy - a;
		float t = clamp(dot(m - a, d) / max(dot(d, d), 1e-4), 0.0, 1.0);
		k = max(k, 1.0 - length(m - a - d * t) / mix(worn[i].w, worn[i + 1].w, t));
	}
	return k;
}

void fragment() {
	vec2 uv = UV / tile;
	vec3 a = texture(alb, uv).rgb;
	float own = dot(a, vec3(0.333));
	float slow = dot(textureLod(alb, uv * 0.093 + 0.31, 4.0).rgb, vec3(0.333)) + dot(textureLod(alb, uv.yx * 0.031 + 0.67, 5.0).rgb, vec3(0.333));
	a *= mix(1.0, clamp(slow * 0.5 / max(mean_l, 0.02), 0.55, 1.6), macro_k);
	float l = dot(a, vec3(0.2126, 0.7152, 0.0722));
	vec3 c = mix(vec3(l), a, sat) * tint;
	// what lies high goes first: the dark of the joints and the knots stays
	float w = ways(UV) + (vn(UV * 0.9) - 0.5) * 0.34 + (vn(UV * 4.3 + 3.0) - 0.5) * 0.14 + (own / max(mean_l, 0.02) - 1.0) * 0.12;
	w = smoothstep(0.02, 0.62, w) * worn_k;
	float cl = dot(c, vec3(0.2126, 0.7152, 0.0722));
	ALBEDO = mix(c, mix(c, vec3(cl), 0.10) * worn_to.x + 0.003, w);
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = nscale * (1.0 - 0.55 * w);
	ROUGHNESS = clamp(texture(rgh, uv).r * rough_mul + rough_add + worn_to.y * w, 0.2, 1.0);
	SPECULAR = spec;
}
