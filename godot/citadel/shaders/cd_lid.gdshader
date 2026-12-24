shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE STAGE'S EYELID (cd_harem_vision.gd): a satin curtain that is drawn up into the arc it hangs from. UV: across and down its folds, in metres; UV2.x: the height it is
// drawn to at that place; UV2.y: how far a lash hangs out below that. `shine`: gold thread instead of satin.
uniform sampler2D grain : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint : source_color = vec4(0.55, 0.06, 0.12, 1.0);
uniform vec4 low : source_color = vec4(0.10, 0.01, 0.03, 1.0);
uniform float open = 0.0;
uniform float shine = 0.0;
varying vec2 q;
void vertex() {
	float a = open * 0.93;
	VERTEX.y = mix(VERTEX.y, UV2.x, a) + UV2.y;
	float f = 0.035 + 0.055 * a;
	VERTEX.z += f * sin(UV.x * 17.0 + 0.8 * sin(UV.x * 3.1));
	NORMAL = normalize(vec3(-f * 17.0 * cos(UV.x * 17.0 + 0.8 * sin(UV.x * 3.1)) * 0.7, 0.0, 1.0));
	TANGENT = vec3(1.0, 0.0, 0.0);
	BINORMAL = vec3(0.0, 1.0, 0.0);
	q = UV;
}
void fragment() {
	vec3 n = NORMAL * (FRONT_FACING ? 1.0 : -1.0);
	float s = sin(q.x * 17.0 + 0.8 * sin(q.x * 3.1)) * 0.5 + 0.5;
	float g = texture(grain, q * 1.7).r;
	ALBEDO = mix(low.rgb, tint.rgb, 0.25 + 0.75 * s) * (0.8 + 0.4 * g);
	NORMAL = n;
	ROUGHNESS = 0.42;
	SPECULAR = 0.55;
	METALLIC = shine * 0.85;
}
