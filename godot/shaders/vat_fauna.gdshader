// Phase 6 Production Vertex Animation Texture (VAT) MultiMesh Herd Shader (`godot/shaders/vat_fauna.gdshader`).
// Renders hundreds of animated PBR or vertex-coloured animals (`35..250 m` herd tier) in ONE `MultiMeshInstance3D`
// draw call (`0` Skeleton3D nodes):
//   - Wrapped 2D VAT addressing (`vat_cols`, `rows_per_frame`) so meshes of any vertex count fit cleanly in GPU limits.
//   - `UV2` encodes `(col_idx, sub_row_idx)` per vertex; `vat_pos_tex` (`RGBAF`) holds local vertex positions and
//     `vat_nrm_tex` (`RGBA8`) holds local vertex normals across baked animation frames.
//   - `INSTANCE_CUSTOM` per instance: `(start_frame, frame_count, fps, phase_offset_frames)` with smooth inter-frame lerp.
//   - Supports both PBR-textured (`has_textures = true`) and vertex-coloured `KratorFaunaAutorig` (`has_textures = false`) fauna.
//   - Strict C5 Opaque Depth-Prepass Compliance: never writes ALPHA.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/kcolour.gdshaderinc"

uniform sampler2D vat_pos_tex : filter_nearest, repeat_disable;
uniform sampler2D vat_nrm_tex : filter_nearest, repeat_disable;
uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform bool has_textures = false;
uniform int vat_cols = 1024;
uniform int rows_per_frame = 4;
uniform int total_frames = 24;
uniform float sim_time = 0.0;
uniform vec3 tint_lin = vec3(1.0);
uniform float base_roughness = 0.76;

vec3 vat_sample_pos(int frame_idx, int col_i, int sub_row_i, vec2 inv_sz) {
	int row_i = clamp(frame_idx, 0, max(total_frames - 1, 0)) * rows_per_frame + sub_row_i;
	vec2 uv = (vec2(float(col_i) + 0.5, float(row_i) + 0.5)) * inv_sz;
	return textureLod(vat_pos_tex, uv, 0.0).xyz;
}

vec3 vat_sample_nrm(int frame_idx, int col_i, int sub_row_i, vec2 inv_sz) {
	int row_i = clamp(frame_idx, 0, max(total_frames - 1, 0)) * rows_per_frame + sub_row_i;
	vec2 uv = (vec2(float(col_i) + 0.5, float(row_i) + 0.5)) * inv_sz;
	return textureLod(vat_nrm_tex, uv, 0.0).xyz * 2.0 - vec3(1.0);
}

void vertex() {
	ivec2 tsz = textureSize(vat_pos_tex, 0);
	if (tsz.x > 1 && tsz.y > 1 && total_frames > 0) {
		vec2 inv_sz = 1.0 / vec2(tsz);
		int col_i = clamp(int(floor(UV2.x + 0.5)), 0, vat_cols - 1);
		int sub_r = clamp(int(floor(UV2.y + 0.5)), 0, rows_per_frame - 1);

		float start_f = INSTANCE_CUSTOM.x;
		float count_f = max(INSTANCE_CUSTOM.y, 1.0);
		float fps = INSTANCE_CUSTOM.z > 0.01 ? INSTANCE_CUSTOM.z : 12.0;
		float phase = INSTANCE_CUSTOM.w;

		float t_now = sim_time > 0.0 ? sim_time : atm_time;
		float cyc = mod(max(t_now, 0.0) * fps + phase, count_f);
		int f0 = int(start_f) + int(floor(cyc));
		int f1 = int(start_f) + (int(floor(cyc)) + 1) % max(int(count_f), 1);
		float frac = fract(cyc);

		vec3 p0 = vat_sample_pos(f0, col_i, sub_r, inv_sz);
		vec3 p1 = vat_sample_pos(f1, col_i, sub_r, inv_sz);
		vec3 n0 = vat_sample_nrm(f0, col_i, sub_r, inv_sz);
		vec3 n1 = vat_sample_nrm(f1, col_i, sub_r, inv_sz);

		VERTEX = mix(p0, p1, frac);
		vec3 nb = mix(n0, n1, frac);
		NORMAL = length(nb) > 1e-4 ? normalize(nb) : NORMAL;
	}
}

void fragment() {
	vec3 vcol = k_tex(max(COLOR.rgb, vec3(0.02)));
	if (has_textures) {
		vec3 alb = k_tex(texture(albedo_tex, UV).rgb) * tint_lin * max(COLOR.rgb, vec3(0.25));
		vec3 orm = texture(orm_tex, UV).rgb;
		vec3 n_ts = texture(normal_tex, UV).rgb * 2.0 - vec3(1.0);

		vec3 q0 = dFdx(VERTEX);
		vec3 q1 = dFdy(VERTEX);
		vec2 st0 = dFdx(UV);
		vec2 st1 = dFdy(UV);
		vec3 N_vs = length(NORMAL) > 1e-5 ? normalize(NORMAL) : vec3(0.0, 0.0, 1.0);
		vec3 q1p = cross(q1, N_vs);
		vec3 q0p = cross(N_vs, q0);
		vec3 T_vs = q1p * st0.x + q0p * st1.x;
		vec3 B_vs = q1p * st0.y + q0p * st1.y;
		float det = max(dot(T_vs, T_vs), dot(B_vs, B_vs));
		if (det > 1e-10) {
			float sc = sign(dot(cross(q0, q1), N_vs)) * inversesqrt(det);
			vec3 nc = T_vs * (n_ts.x * sc * 0.85) - B_vs * (n_ts.y * sc * 0.85) + N_vs * n_ts.z;
			NORMAL = length(nc) > 1e-5 ? normalize(nc) : N_vs;
		}
		ALBEDO = k_albedo(alb);
		AO = clamp(mix(0.45, 1.0, orm.r), 0.25, 1.0);
		AO_LIGHT_AFFECT = 0.35;
		ROUGHNESS = clamp(orm.g, 0.04, 0.98);
		METALLIC = clamp(orm.b, 0.0, 1.0);
		SPECULAR = 0.45;
	} else {
		ALBEDO = k_albedo(vcol * tint_lin);
		ROUGHNESS = base_roughness;
		METALLIC = 0.0;
		SPECULAR = 0.35;
	}
}
