// Dust from a footfall (hero_dust.gd): a soft puff turned to the eye, thinner with age, lit as fine dust is: bright with the
// sun behind it, hardly there with the sun at one's back.
shader_type spatial;
render_mode world_vertex_coords, blend_mix, depth_draw_never, cull_disabled, specular_disabled, fog_disabled;
#include "res://shaders/hero/char_light.gdshaderinc"

uniform vec3 earth : source_color = vec3(0.67, 0.60, 0.51);

varying flat vec4 v_i; varying vec2 v_q; varying float v_h; varying flat float v_size;

void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz; float s = length(MODEL_MATRIX[0].xyz), a = INSTANCE_CUSTOM.y * 6.283 + INSTANCE_CUSTOM.x * (INSTANCE_CUSTOM.y - 0.5) * 1.4;
	v_i = INSTANCE_CUSTOM; v_size = s; v_q = sign(UV - 0.5); vec2 q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * v_q;
	VERTEX = c + (INV_VIEW_MATRIX[0].xyz * q.x + INV_VIEW_MATRIX[1].xyz * q.y) * s;
	v_h = VERTEX.y - (c.y - INSTANCE_CUSTOM.w); NORMAL = INV_VIEW_MATRIX[2].xyz;
}

void fragment() {
	float d = dot(v_q, v_q), age = v_i.x; vec3 p = vec3(v_q * 1.1 + v_i.y * 31.0, age * 1.2 + v_i.y * 13.0);
	float n = cl_noise3(p * 2.1) * 0.55 + cl_noise3(p * 5.3) * 0.30 + cl_noise3(p * 11.0) * 0.15, body = max(1.0 - d, 0.0);
	float thick = body * smoothstep(0.34, 0.80, n + 0.22 * body);
	ALBEDO = earth; ROUGHNESS = 1.0;
	ALPHA = clamp(v_i.z * thick * smoothstep(0.0, 0.06, age) * pow(1.0 - age, 1.4) * smoothstep(0.0, 0.55 * v_size + 0.02, v_h) * 1.8, 0.0, 0.8);
	IRRADIANCE = vec4(hl_shade(vec3(0.0, 1.0, 0.0), 0.75, 0.35), 1.0);
}

float hg(float mu, float g) { float g2 = g * g; return (1.0 - g2) / (4.0 * PI * pow(max(1.0 + g2 - 2.0 * g * mu, 1e-3), 1.5)); }

void light() {
	float mu = dot(-LIGHT, VIEW);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * (0.72 * hg(mu, 0.58) + 0.28 * hg(mu, -0.15)) * 1.5;
}
