shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// QIBLAI CARVED JALI SCREEN: pierced stone/timber geometric lattice screen (patterns/xanadu/jali).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tile_m = vec2(1.6, 1.6);
uniform vec3 tint = vec3(0.92, 0.88, 0.80);
uniform float rough_val = 0.58;

void fragment() {
	vec4 t = texture(alb, UV / tile_m);
	ALBEDO = t.rgb * tint;
	ROUGHNESS = rough_val;
	SPECULAR = 0.28;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.35;
}
