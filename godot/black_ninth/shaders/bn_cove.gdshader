shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE RISER OF A STEPPED CEILING, lit from the cove at its own foot (UV 0..1, v 1 at the foot: sn_kit.gd panel). The lamps stand behind a lip and are not
// seen; what is seen is painted plaster going from a colour into the dark.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 paint = vec3(0.10);
uniform vec3 glow = vec3(1.0, 0.13, 0.08);
uniform float energy = 1.4;
uniform float fall = 2.6;
uniform float beads = 0.0;               // so many lamps along one piece: a string of small ones instead of one long one
instance uniform float dim = 1.0;

void fragment() {
	float d = max(1.0 - UV.y, 0.0);      // (with four samples a pixel it is asked for points beside its triangle as well; on its edge that is far beside, and the glow below would have no bound)
	float x = fract(UV.x);
	float k = exp(-d * fall);
	if (beads > 0.0) {
		float w = abs(fract(x * beads) - 0.5) * 2.0;
		k *= mix(1.0, 1.0 - 0.75 * w * w, exp(-d * 6.0));
	}
	vec3 t = texture(alb, UV * vec2(1.3, 0.6)).rgb;
	float l = dot(t, vec3(0.3333));
	ALBEDO = paint * (0.6 + 0.8 * l);
	EMISSION = glow * energy * dim * k * mix(0.7, 1.15, l);
	ROUGHNESS = 0.65;
	SPECULAR = 0.3;
}
