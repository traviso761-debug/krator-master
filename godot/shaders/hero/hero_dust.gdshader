// Dust from a footfall (hero_dust.gd): slices turned to the eye, all cut through one cloud, thickest on the ground and torn into
// wisps with age, lit as fine dust is: bright with the sun behind it, hardly there with the sun at one's back.
shader_type spatial;
render_mode world_vertex_coords, blend_mix, depth_draw_never, cull_disabled, specular_disabled, fog_disabled;
#include "res://shaders/hero/char_light.gdshaderinc"

uniform vec3 earth : source_color = vec3(0.67, 0.60, 0.51);
uniform vec3 drift = vec3(0.0);                       // how far the air has carried the cloud

varying flat vec4 v_i; varying vec2 v_q; varying float v_h; varying flat float v_size; varying vec3 v_p;

void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz; float s = length(MODEL_MATRIX[0].xyz), a = INSTANCE_CUSTOM.y * 6.283 + INSTANCE_CUSTOM.x * (INSTANCE_CUSTOM.y - 0.5) * 1.4;
	v_i = INSTANCE_CUSTOM; v_size = s; v_q = sign(UV - 0.5); vec2 q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * v_q;
	VERTEX = c + (INV_VIEW_MATRIX[0].xyz * q.x + INV_VIEW_MATRIX[1].xyz * q.y) * s;
	v_p = VERTEX; v_h = VERTEX.y - (c.y - INSTANCE_CUSTOM.w); NORMAL = INV_VIEW_MATRIX[2].xyz;
}

void fragment() {
	float age = v_i.x, body = max(1.0 - dot(v_q, v_q), 0.0);
	// one cloud for all of them: with a noise of its own to each puff, a dozen laid over each other come out as one smooth ball
	vec3 p = (v_p - drift) * 4.4 - vec3(0.0, TIME * 0.5, 0.0); float w = cl_noise3(p * 0.8 + 7.0) - 0.5; p += vec3(w, -0.6 * w, 0.8 * w) * 1.8;
	float n = cl_noise3(p) * 0.50 + cl_noise3(p * 2.3) * 0.32 + cl_noise3(p * 5.1) * 0.18, edge = mix(0.27, 0.55, sqrt(age));
	float thick = body * smoothstep(edge, edge + 0.32, n + 0.10 * body) * exp(-max(v_h, 0.0) / (0.05 + 0.45 * v_size)) * smoothstep(0.0, 0.05, v_h);
	ALBEDO = earth; ROUGHNESS = 1.0;
	ALPHA = clamp(v_i.z * thick * smoothstep(0.0, 0.06, age) * pow(1.0 - age, 1.2) * 4.2, 0.0, 0.85);
	IRRADIANCE = vec4(hl_shade(vec3(0.0, 1.0, 0.0), 0.75, 0.35), 1.0);
}

float hg(float mu, float g) { float g2 = g * g; return (1.0 - g2) / (4.0 * PI * pow(max(1.0 + g2 - 2.0 * g * mu, 1e-3), 1.5)); }

void light() {
	float mu = dot(-LIGHT, VIEW);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * (0.72 * hg(mu, 0.58) + 0.28 * hg(mu, -0.15)) * 1.5;
}
