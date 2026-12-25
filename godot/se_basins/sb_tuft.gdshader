// sb_flora.gd's tufts: the vertex colour under the engine's light, the sun dimmed by the clouds and the far ranges as the
// ground's is (lib/klight): a StandardMaterial3D stood sunlit in a mountain's shadow
shader_type spatial;
render_mode cull_disabled;

#include "res://shaders/lib/klight.gdshaderinc"

varying vec3 v_col;

void vertex() {
	v_col = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
}

void fragment() {
	if (!FRONT_FACING) NORMAL = -NORMAL;
	ALBEDO = v_col;
	ROUGHNESS = 0.82;
	k_specular = SPECULAR;
	k_sun_shade = klight_sun((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void light() {
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
}
