shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE PLATE OVER THE OATH (ls_z_keepers.gd): brass with a hole in it for everybody who has said it, and a light behind. `pic`: where the holes are. `next`: where there will be one:
// it has been marked with the point of a compass, and not been drilled.
uniform sampler2D pic : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 glow = vec3(1.0, 0.66, 0.32);
uniform float energy = 7.0;
uniform vec2 next = vec2(0.5, 0.97);

void fragment() {
	float h = texture(pic, UV).r;
	float d = length(UV - next);
	float mark = smoothstep(0.0022, 0.0012, abs(d - 0.0105)) + smoothstep(0.0028, 0.0016, d);
	ALBEDO = vec3(0.30, 0.20, 0.09) * (1.0 - h);
	METALLIC = 0.7;
	ROUGHNESS = 0.42;
	EMISSION = glow * (h * energy + mark * 0.35 + 0.010);
}
