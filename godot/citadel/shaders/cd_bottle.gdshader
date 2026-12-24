shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// A BOTTLE OF INK in the window: the day comes through it. UV.y: how high in the bottle (0 its foot, 1 its neck); it is full to `full`, each a little differently.
uniform vec3 stuff : source_color = vec3(0.86, 0.015, 0.03);
uniform vec3 glass : source_color = vec3(0.52, 0.60, 0.56);
uniform float full = 0.62;
uniform vec3 day = vec3(0.0);
uniform float power = 1.5;
varying float id;

float h1(vec2 q0) { vec3 q = fract(vec3(q0.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
void vertex() { id = h1(vec2(float(INSTANCE_ID % 4096), 3.0)); }
void fragment() {
	float nv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float top = full * (0.35 + 0.65 * pow(id, 0.4));
	float in_ = 1.0 - smoothstep(top - 0.008, top + 0.008, UV.y);
	float lens = pow(nv, 1.7);
	vec3 c = mix(glass * (0.10 + 0.90 * lens) * 0.55, stuff * (0.20 + 0.95 * lens), in_);
	c += stuff * 0.6 * (1.0 - smoothstep(0.0, 0.02, abs(UV.y - top))) * lens;
	ALBEDO = mix(vec3(0.03), stuff * 0.10, in_);
	EMISSION = c * day * power;
	ROUGHNESS = 0.05;
	SPECULAR = 0.55;
}
