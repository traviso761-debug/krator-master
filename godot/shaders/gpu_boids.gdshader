// Phase 6 Production GPU Compute-Driven Avian & Aquatic Boids MultiMesh Shader (`godot/shaders/gpu_boids.gdshader`).
// Renders hundreds/thousands of birds or schooling fish updated by `KratorFaunaLod.GpuBoidsFlock` (`RenderingDevice`
// `#version 450` compute shader with CPU twin fallback), adding articulated two-joint wing/fin flapping in vertex():
//   - `INSTANCE_CUSTOM` per agent: `(flap_phase, flap_amp, flap_freq, glide_blend)`.
//   - Supports both PBR-textured (`has_textures = true`) and vertex-coloured procedural meshes (`has_textures = false`).
//   - Strict C5 Opaque Depth-Prepass Compliance: never writes ALPHA.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/kcolour.gdshaderinc"

uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform bool has_textures = false;
uniform float wing_root_x = 0.08;
uniform float wing_span_x = 0.65;
uniform float sim_time = 0.0;

void vertex() {
	float phase = INSTANCE_CUSTOM.x;
	float amp = INSTANCE_CUSTOM.y > 0.01 ? INSTANCE_CUSTOM.y : 0.68;
	float freq = INSTANCE_CUSTOM.z > 0.01 ? INSTANCE_CUSTOM.z : 8.5;
	float glide = clamp(INSTANCE_CUSTOM.w, 0.0, 1.0);

	float ax = abs(VERTEX.x);
	if (ax > wing_root_x) {
		float w_t = clamp((ax - wing_root_x) / max(wing_span_x - wing_root_x, 0.05), 0.0, 1.4);
		float theta = sim_time * freq + phase;
		float inner_ang = sin(theta) * amp * (1.0 - glide * 0.82);
		float outer_lag = sin(theta - 0.55) * amp * 0.45 * (1.0 - glide * 0.82) * smoothstep(0.35, 1.0, w_t);
		float ang = (inner_ang + outer_lag) * w_t + glide * 0.14 * w_t;

		float sx = sign(VERTEX.x);
		float dx = ax - wing_root_x;
		float ca = cos(ang);
		float sa = sin(ang);
		float new_dx = dx * ca - VERTEX.y * sa;
		float new_y = dx * sa + VERTEX.y * ca;
		VERTEX.x = sx * (wing_root_x + new_dx);
		VERTEX.y = new_y;

		vec3 n = NORMAL;
		float nx_a = n.x * sx;
		NORMAL = normalize(vec3(sx * (nx_a * ca - n.y * sa), nx_a * sa + n.y * ca, n.z));
	}
	VERTEX.y -= sin(sim_time * freq + phase) * 0.025 * (1.0 - glide * 0.8);
}

void fragment() {
	if (has_textures) {
		vec3 alb = k_tex(texture(albedo_tex, UV).rgb) * max(COLOR.rgb, vec3(0.35));
		vec3 orm = texture(orm_tex, UV).rgb;
		ALBEDO = k_albedo(alb);
		AO = clamp(mix(0.5, 1.0, orm.r), 0.3, 1.0);
		ROUGHNESS = clamp(orm.g, 0.04, 0.96);
		METALLIC = clamp(orm.b, 0.0, 1.0);
		SPECULAR = 0.48;
	} else {
		vec3 vcol = k_tex(max(COLOR.rgb, vec3(0.05)));
		ALBEDO = k_albedo(vcol);
		ROUGHNESS = 0.62;
		METALLIC = 0.0;
		SPECULAR = 0.38;
	}
}
