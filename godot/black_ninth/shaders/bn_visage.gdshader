shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// THE IRON FACES OF THE EIGHT (bn_z_gorge.gd): plate an inch thick that has hung in the rain for nine hundred years. Rust in every hollow and in runs down from it,
// bare and grey where the wind has filed it. They have to read against a dark rock from the last bend of the road, so there is less metal in them than in the ones indoors.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm : filter_linear_mipmap_anisotropic;      // r: how open it lies

float h21(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float open = texture(orm, UV).r;
	float g = dot(texture(alb, UV * vec2(3.0, 3.6)).rgb, vec3(0.333));
	float run = vn(vec2(UV.x * 38.0, UV.y * 3.0)) * 0.6 + vn(vec2(UV.x * 95.0, UV.y * 7.0)) * 0.4;
	float rust = clamp(0.34 + 1.15 * (1.0 - smoothstep(0.35, 0.95, open)) + 1.3 * (run - 0.5) + 0.7 * (vn(UV * 9.0) - 0.5), 0.0, 1.0);
	vec3 bare = vec3(0.44, 0.41, 0.39) * mix(0.62, 1.40, clamp(g * 2.2, 0.0, 1.0));
	vec3 red = mix(vec3(0.21, 0.092, 0.040), vec3(0.36, 0.175, 0.080), vn(UV * vec2(60.0, 44.0)));
	ALBEDO = mix(bare, red, rust) * mix(0.30, 1.0, open);
	METALLIC = mix(0.40, 0.0, rust);
	ROUGHNESS = mix(0.46, 0.92, rust);
	SPECULAR = 0.4;
	NORMAL_MAP = texture(nrm, UV).xyz;
	AO = open;
	AO_LIGHT_AFFECT = 0.35;
}
