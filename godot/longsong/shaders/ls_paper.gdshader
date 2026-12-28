shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// OILED PAPER WITH A LIGHT BEHIND IT: a lantern's skin, a window's pane. UV in metres. `spot`: where the flame stands behind it (UV, and how far its light is felt);
// `ribs`: a hoop every so many metres; `lattice`: battens. `up`: how much of the day there is (the host says it, longsong.gd `by_sun`): a window's paper is lit by the
// day (`day` 1), a lantern's is not. (After black_ninth/shaders/bn_paper.gdshader.)
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 glow = vec3(1.0, 0.55, 0.20);
uniform float energy = 0.8;
uniform vec3 skin = vec3(0.50, 0.38, 0.22);
uniform float tile = 0.7;
uniform float ribs = 0.0;
uniform vec3 spot = vec3(0.0, 0.0, 0.0);
uniform float low = 0.35;
uniform float flick = 1.0;
uniform float day = 0.0;
uniform float up = 1.0;
uniform float lattice = 0.0;
instance uniform float dim = 1.0;
varying flat float own;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	own = w.x * 3.1 + w.z * 2.3 + float(INSTANCE_ID) * 1.7;
}

void fragment() {
	vec3 t = texture(alb, UV / tile).rgb;
	float l = dot(t, vec3(0.3333));
	float k = 1.0;
	if (spot.z > 0.0) {
		vec2 d = (UV - spot.xy) / spot.z;
		k = mix(low, 1.0, exp(-dot(d, d)));
	}
	if (ribs > 0.0) {
		float w = fwidth(UV.y) + 1e-5;
		float r = abs(fract(UV.y / ribs + 0.5) - 0.5) * ribs;
		k *= 1.0 - 0.55 * (1.0 - smoothstep(0.0022, 0.0022 + max(w, 0.002), r)) * clamp(0.02 / w, 0.0, 1.0);
	}
	if (lattice > 0.0) {
		vec2 w = fwidth(UV) + 1e-5;
		vec2 r = abs(fract(UV / lattice + 0.5) - 0.5) * lattice;
		vec2 b = 1.0 - smoothstep(vec2(0.007), vec2(0.007) + w, r);
		k *= 1.0 - 0.85 * max(b.x, b.y);
	}
	float fl = 1.0 + (1.0 - day) * flick * (0.05 * sin(TIME * 8.3 + own) + 0.05 * sin(TIME * 4.7 + own * 1.3));
	float fr = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 0.6);
	ALBEDO = skin * (0.5 + 0.9 * l);
	EMISSION = glow * energy * dim * k * fl * mix(0.55, 1.15, l) * mix(0.6, 1.0, fr) * mix(1.0, up, day);
	ROUGHNESS = 0.7;
	SPECULAR = 0.3;
	BACKLIGHT = skin * 0.5;
}
