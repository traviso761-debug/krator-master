shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A THICK GLASS STAR IN A DOME, the day behind it. UV: from its middle, in its own radii (-1..1).
uniform vec3 day = vec3(0.6);
uniform vec3 tint = vec3(1.0, 0.95, 0.85);
uniform float energy = 5.0;
void fragment() {
	float r = length(UV);
	float a = atan(UV.y, UV.x);
	float facet = 0.80 + 0.20 * abs(cos(a * 4.0));
	float body = mix(1.25, 0.42, smoothstep(0.0, 0.95, r)) * facet;
	float ring = 1.0 - 0.35 * smoothstep(0.05, 0.0, abs(r - 0.42));
	vec3 t = pow(tint, vec3(mix(0.55, 1.7, smoothstep(0.0, 0.9, r))));
	EMISSION = t * day * energy * body * ring;
	ALBEDO = tint * 0.06;
	ROUGHNESS = 0.08;
	SPECULAR = 0.6;
}
