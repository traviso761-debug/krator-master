shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE PLANK IN THE LOBBY (ls_z_cells.gd): black with handling, and where the mallet falls, most of its thickness has been knocked out of it. The hollow cuts through
// the years of the tree: they come out as rings, long ones, the way they do in a spoon.
// UV: the plank's own metres (x up, y along the grain).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.25;
uniform vec2 at = vec2(-0.01, 0.17);
uniform vec3 old = vec3(0.060, 0.030, 0.017);
uniform vec3 pale = vec3(0.56, 0.36, 0.18);

void fragment() {
	vec3 t = texture(alb, UV / tile).rgb;
	float l = dot(t, vec3(0.3333));
	vec2 d = UV - at;
	float a = atan(d.y, d.x);
	float r = length(d) * (1.0 + 0.05 * cos(3.0 * a + 0.7) + 0.04 * cos(5.0 * a + 2.0));
	float deep = 0.083 * pow(max(0.0, 1.0 - r * r / 0.0240), 1.5);
	float w = 1.0 - smoothstep(0.070, 0.158, r + 0.16 * (l - 0.17));
	float year = (deep * 1.15 - 8.0 * d.x * d.x + 0.030 * d.y + 0.020 * l + 0.0016 * sin(UV.y * 31.0 + UV.x * 9.0)) / 0.0110;
	float ring = smoothstep(0.55, 0.95, abs(fract(year) * 2.0 - 1.0));
	vec3 dark = old * mix(0.35, 1.7, smoothstep(0.07, 0.30, l));
	vec3 fresh = pale * mix(0.80, 1.12, smoothstep(0.08, 0.30, l)) * (1.0 - 0.34 * ring);
	fresh *= mix(1.0, 0.78, smoothstep(0.055, 0.0, r));      // (and in the middle, where it still falls, it is polished)
	ALBEDO = mix(dark, fresh, w);
	NORMAL_MAP = texture(nrm, UV / tile).rgb;
	NORMAL_MAP_DEPTH = mix(0.9, 0.18, w);
	ROUGHNESS = mix(clamp(texture(rgh, UV / tile).r * 0.8, 0.35, 0.9), mix(0.42, 0.24, smoothstep(0.07, 0.0, r)), w);
	SPECULAR = mix(0.35, 0.5, w);
}
