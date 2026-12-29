shader_type spatial;
render_mode cull_back;
// ONE LINE OF THE ORDER'S SIGNS LET INTO A STONE: what is not a sign is not there. Laid with `panel`; ids: which signs, from the left (less than nought: a space)
uniform sampler2D signs : filter_linear_mipmap_anisotropic, repeat_disable;
uniform int ids[16];
uniform float many = 9.0;
uniform vec3 col = vec3(0.62, 0.42, 0.17);
uniform float rough = 0.30;
uniform float metal = 1.0;

void fragment() {
	vec2 p = vec2(UV.x - floor(UV.x), UV.y);
	float n = floor(p.x * many);
	vec2 q = vec2(p.x * many - n, p.y);
	int id = ids[int(clamp(n, 0.0, 15.0))];
	if (id < 0) {
		discard;
	}
	vec2 g0 = vec2(dFdx(UV.x) * many, dFdx(UV.y));
	vec2 g1 = vec2(dFdy(UV.x) * many, dFdy(UV.y));
	vec2 at = (vec2(float(id % 8), float(id / 8)) * 64.0 + 6.0 + q * 52.0) / 512.0;
	float a = textureGrad(signs, at, g0 * 52.0 / 512.0, g1 * 52.0 / 512.0).r;
	ALPHA = smoothstep(0.30, 0.62, a);
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	ALBEDO = col * mix(0.75, 1.0, smoothstep(0.4, 0.9, a));
	METALLIC = metal;
	ROUGHNESS = rough;
}
