shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, shadows_disabled;
// WHERE TWO BLOCKS OF ICE LIE AGAINST ONE ANOTHER: no wall, but what has grown between them, ferns and veins of rime with the clear ice in their gaps (cd_z_ice.gd `_garden`). UV in metres.
uniform sampler2D face : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float metres = 1.1;
uniform float cut = 0.40;
uniform vec3 tint : source_color = vec3(0.80, 0.92, 0.97);
uniform vec3 lamp = vec3(0.30, 0.52, 0.62);      // the light that has gone astray in it

void fragment() {
	float a = texture(face, UV / metres).r;
	float b = texture(face, UV.yx / metres * 2.3 + 0.31).r;
	float v = smoothstep(0.08, 0.72, a) * 0.74 + smoothstep(0.12, 0.80, b) * 0.36;
	ALBEDO = tint * (0.30 + 0.50 * v);
	EMISSION = lamp * 0.10 * v;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	ROUGHNESS = 0.8;
	SPECULAR = 0.1;
	ALPHA = v * (1.0 + 0.10 * log2(1.0 + length(fwidth(UV)) * 600.0));
	ALPHA_SCISSOR_THRESHOLD = cut;
}
