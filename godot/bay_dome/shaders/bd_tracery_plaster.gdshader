shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Pierced white plaster arabesque tracery ceiling panels with gilded bosses (ref 03).

uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile_m = 1.65;
uniform float night_w = 0.0;
uniform vec3 warm_bounce = vec3(1.0, 0.76, 0.42);

void fragment() {
	vec2 uv = UV / tile_m;
	vec3 a = texture(alb, uv).rgb;
	vec3 n = texture(nrm, uv).rgb;
	float r = texture(rgh, uv).r;

	float l = dot(a, vec3(0.299, 0.587, 0.114));
	// Deepen the recessed relief voids so the white carved arabesque pops with crisp dark shadow cavities (ref 03)
	float relief = smoothstep(0.28, 0.68, l);
	vec3 white_stucco = vec3(0.95, 0.93, 0.88) * mix(0.14, 1.0, relief);

	// Small gilded bosses at regular tile corners
	vec2 f = fract(uv) - 0.5;
	float boss = 1.0 - smoothstep(0.06, 0.085, length(f));
	vec3 gold = vec3(0.88, 0.66, 0.22);

	ALBEDO = mix(white_stucco, gold, boss);
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 1.35;
	ROUGHNESS = mix(clamp(r * 0.75 + 0.15, 0.35, 0.92), 0.24, boss);
	METALLIC = boss * 0.92;
	EMISSION = warm_bounce * night_w * 0.05 * relief;
}
