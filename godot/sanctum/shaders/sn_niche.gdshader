shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE NICHE LAMPS of the ancestors' gallery: one in ten always burns; the rest wake for whoever walks past and go out behind them.
// `who` is that person (world), `woken` how many of the lamps are waking at all (0 while the gallery is empty).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 glow = vec3(1.0, 0.70, 0.38);
uniform float energy = 3.0;
uniform float tile = 0.8;
uniform vec3 who = vec3(0.0, -1000.0, 0.0);
uniform float near = 3.0;
uniform float reach = 9.0;
uniform float ember = 0.03;
varying float lit;

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	float d = length((at - who) * vec3(1.0, 0.35, 1.0));
	lit = 1.0 - smoothstep(near, reach, d);
	lit = max(lit * lit, ember);
}

void fragment() {
	vec3 t = texture(alb, UV / tile).rgb;
	float l = dot(t, vec3(0.333));
	ALBEDO = t * 0.35;
	EMISSION = glow * energy * lit * mix(0.6, 1.25, l);
	ROUGHNESS = 0.35;
}
