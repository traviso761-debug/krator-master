shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// A LAMP'S HORN: one an instance. custom.x: how much of it burns; custom.y: its own flicker, and what beast it was. UV.y: 0 at its foot, 1 at its head.
uniform vec3 glow = vec3(1.0, 0.44, 0.13);
uniform float energy = 2.6;
uniform vec3 horn = vec3(0.34, 0.20, 0.085);
varying flat float lv;
varying flat float own;

void vertex() {
	lv = INSTANCE_CUSTOM.x;
	own = INSTANCE_CUSTOM.y;
}

void fragment() {
	float f = 1.0 + 0.05 * sin(TIME * 7.3 + own * 40.0) + 0.04 * sin(TIME * 4.1 + own * 71.0);
	float streak = 0.82 + 0.18 * sin(UV.x * 47.0 + sin(UV.y * 5.0 + own * 9.0) * 1.7 + own * 30.0);
	float hot = exp(-pow((UV.y - 0.36) / 0.34, 2.0));
	float face = pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 0.8);
	ALBEDO = horn * mix(0.7, 1.25, own) * streak;
	EMISSION = glow * energy * lv * f * streak * mix(0.30, 1.0, hot) * mix(0.45, 1.0, face);
	ROUGHNESS = 0.38;
	SPECULAR = 0.4;
}
