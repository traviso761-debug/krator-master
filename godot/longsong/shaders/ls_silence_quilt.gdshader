shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// FELT, QUILTED (the Radio Room's walls and the foot of its vault): lozenges drawn in with a brass stud at every crossing. UV in metres.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 col = vec3(0.115, 0.150, 0.105);
uniform vec3 mean_c = vec3(0.4);
uniform float size = 0.46;
uniform float tile = 0.9;
uniform float puff = 0.055;

float pillow(vec2 u) {
	vec2 q = vec2(u.x * 1.25 + u.y, u.x * 1.25 - u.y) / size;
	vec2 f = fract(q) - 0.5;
	return pow(max(cos(f.x * PI) * cos(f.y * PI), 0.0), 0.42);
}

void fragment() {
	vec2 q = vec2(UV.x * 1.25 + UV.y, UV.x * 1.25 - UV.y) / size;
	vec2 g = 0.5 - abs(fract(q) - 0.5);
	float h = pillow(UV);
	float e = max(0.004, 0.7 * fwidth(UV.x) + 0.7 * fwidth(UV.y));
	vec2 s = vec2(pillow(UV + vec2(e, 0.0)) - pillow(UV - vec2(e, 0.0)), pillow(UV + vec2(0.0, e)) - pillow(UV - vec2(0.0, e))) / (2.0 * e) * puff;
	vec3 t = texture(alb, UV / tile).rgb / mean_c;
	float l = dot(t, vec3(0.2126, 0.7152, 0.0722));
	float px = fwidth(UV.x) + fwidth(UV.y) + 1e-5;
	float stud = clamp((0.016 - length(g) * size * 0.62) / px + 0.5, 0.0, 1.0);
	ALBEDO = mix(col * mix(0.7, 1.25, clamp(l * 0.5, 0.0, 1.0)) * mix(0.30, 1.05, h), vec3(0.62, 0.42, 0.17), stud);
	METALLIC = stud;
	ROUGHNESS = mix(0.95, 0.32, stud);
	SPECULAR = 0.2;
	NORMAL_MAP = normalize(vec3(-s.x, s.y, 1.0)) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.0;
}
