shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// LAMP GLASS: alabaster, nephrite or frosted bronze-glass with a flame or a coil in it: brighter where it is seen square on.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 glow = vec3(1.0, 0.66, 0.34);
uniform float energy = 2.0;
uniform float tile = 0.8;
uniform float rim = 0.55;
uniform float flick = 0.0;
uniform vec3 fall = vec3(0.0, 0.0, 1.0);        // a wall lit from above, standing for daylight: from this height up to this one, and its share of the light at the foot
uniform vec2 near = vec2(0.0, 1.0);             // a shade with one lamp in it: how far along UV.y, from 0 either way, its light is felt, and the share left beyond
instance uniform float dim = 1.0;

void fragment() {
	vec3 t = texture(alb, UV / tile).rgb;
	float l = dot(t, vec3(0.333));
	float fr = pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 0.8);
	float fl = 1.0 + flick * (0.06 * sin(TIME * 9.1 + NODE_POSITION_WORLD.x * 3.0) + 0.05 * sin(TIME * 5.3 + NODE_POSITION_WORLD.z * 2.0));
	float down = fall.y > fall.x ? mix(fall.z, 1.0, smoothstep(fall.x, fall.y, -UV.y)) : 1.0;       // (on a wall UV.y is minus the height, in metres)
	down *= near.x > 0.0 ? mix(near.y, 1.0, exp(-UV.y * UV.y / (near.x * near.x))) : 1.0;
	ALBEDO = t * 0.5;
	EMISSION = glow * energy * dim * fl * down * mix(rim, 1.0, fr) * mix(0.6, 1.25, l);
	ROUGHNESS = 0.35;
}
