shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A FLOOR ONE PERSON HAS WALKED ON (ls_z_cells.gd, the oldest): boards, and along one line across them the grey is gone, the grain stands down and the wood shines.
// UV: the cell's own metres (x across, y from the door in).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.9;
uniform vec3 tint = vec3(0.34, 0.20, 0.10);
uniform float gain = 1.0;
uniform vec3 skin = vec3(0.60, 0.40, 0.22);      // wood that has been handled
uniform vec2 way[4];

float seg(vec2 p, vec2 a, vec2 b) {
	vec2 d = b - a;
	return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0));
}

void fragment() {
	vec3 a = texture(alb, UV / tile).rgb;
	float l = dot(a, vec3(0.3333));
	float d = min(min(seg(UV, way[0], way[1]), seg(UV, way[1], way[2])), seg(UV, way[2], way[3]));
	d += 0.05 * (l - 0.3);
	float w = 1.0 - smoothstep(0.06, 0.30, d);
	vec3 base = a * tint * gain;
	vec3 used = skin * mix(0.62, 1.12, smoothstep(0.10, 0.50, l));
	ALBEDO = mix(base, used, w * 0.80);
	NORMAL_MAP = texture(nrm, UV / tile).rgb;
	NORMAL_MAP_DEPTH = mix(0.8, 0.22, w);
	ROUGHNESS = mix(clamp(texture(rgh, UV / tile).r * 0.95, 0.35, 0.95), 0.30, w * 0.85);
	SPECULAR = mix(0.3, 0.5, w);
}
