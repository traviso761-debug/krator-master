shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// A LEAF OF THE SUNFALL: a blade of alabaster on a wire, in the light the roof throws down the well. It turns a little.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float energy = 2.6;
uniform float noon = 1.0;          // what the mirrors on the roof send down: 0 with all of them turned away
uniform vec3 sun = vec3(1.0, 0.92, 0.78);
varying flat float hh;

void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz;
	hh = fract(sin(dot(c, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
	float a = sin(TIME * (0.22 + 0.25 * hh) + hh * 40.0) * 0.30;
	mat2 R = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	VERTEX.xz = R * VERTEX.xz;
	NORMAL.xz = R * NORMAL.xz;
}
void fragment() {
	vec3 t = texture(alb, UV / 1.3 + vec2(hh * 7.0, 0.0)).rgb;
	float l = dot(t, vec3(0.333));
	float f = abs(dot(NORMAL, VIEW));
	ALBEDO = t * 0.7;
	EMISSION = sun * energy * mix(0.03, 1.0, noon) * (0.30 + 0.9 * hh * hh) * mix(0.55, 1.2, l) * mix(1.25, 0.8, f);
	ROUGHNESS = 0.35;
	BACKLIGHT = t * 0.6;
}
