shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A HANGING LAMP OF ENAMELLED GLASS, one turn of it from its foot (UV.y 1) to its lip (0): tools/make_lamps.py draws the enamel, and in its alpha how much of the light comes
// through it: all of it where the glass was left clear, half through the blue, none through the gold. The flame hangs in the belly, so that is where it is brightest.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 glow = vec3(1.0, 0.66, 0.34);
uniform float energy = 2.0;
uniform float flick = 1.0;

void fragment() {
	vec4 t = texture(alb, UV);
	float v = 1.0 - UV.y;
	float fr = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float d = (v - 0.38) / 0.24;
	float at = mix(0.22, 1.0, exp(-d * d)) * mix(0.42, 1.18, fr * fr);
	float fl = 1.0 + flick * (0.05 * sin(TIME * 9.1 + NODE_POSITION_WORLD.x * 3.0) + 0.04 * sin(TIME * 5.3 + NODE_POSITION_WORLD.z * 2.0));
	float gold = smoothstep(0.16, 0.06, t.a);
	ALBEDO = t.rgb * mix(0.42, 0.85, gold);
	EMISSION = glow * t.rgb * t.a * energy * at * fl;
	METALLIC = gold;
	ROUGHNESS = mix(0.16, 0.34, gold);
	SPECULAR = 0.6;
}
