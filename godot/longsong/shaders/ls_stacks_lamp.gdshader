shader_type spatial;
render_mode cull_back;
// THE GREEN GLASS OF A LAMP THAT COMES ON FOR WHOEVER WALKS BY (ls_z_stacks.gd): `lit` is each lamp's own. There is no flame in it: a coil, that takes a moment.
instance uniform float lit = 0.0;
uniform vec3 glass = vec3(0.020, 0.075, 0.040);
uniform vec3 glow = vec3(0.045, 0.60, 0.17);
uniform float energy = 0.95;
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	ALBEDO = glass * (0.7 + 0.6 * rim);
	ROUGHNESS = 0.12;
	SPECULAR = 0.6;
	float heart = 1.0 - 0.55 * rim;
	EMISSION = mix(glow, vec3(0.72, 1.0, 0.50), pow(1.0 - rim, 2.0) * 0.42 * lit) * energy * lit * heart;
}
