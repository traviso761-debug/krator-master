// An animated fauna body (material kind 'anim', BIO.animMat's Lambert; library hook 'anim'): rays orbiting, darts and
// butterflies flitting, striders' legs and every wing flapping, all in the vertex stage (shaders/anim_body.gdshaderinc).
// Wings and hides are lit from both sides like leaves (three: directDiffuse = front + 0.35 back): BACKLIGHT.
shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled, skip_vertex_transform;

#include "res://shaders/anim_body.gdshaderinc"

void fragment() {
	vec4 tx = anm_texel(UV);
	vec3 base_c = k_tex(tx.rgb) * COLOR.rgb * colour;
	if (mode == 3 && abs(breath_albedo) > 0.001) {
		base_c *= mix(1.0, 1.0 + clamp(breath_albedo * 0.28, -0.35, 0.55), v_breath_k);
	}
	ALBEDO = k_albedo(base_c);
	if (alpha_test > 0.0) {
		ALPHA = tx.a;
		ALPHA_SCISSOR_THRESHOLD = alpha_test;
	}
	BACKLIGHT = vec3(0.35);
}
