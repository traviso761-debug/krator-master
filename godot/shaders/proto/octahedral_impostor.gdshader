// Prototype 4: Hemisphere Octahedral Impostor Far-LOD Shader (`godot/shaders/proto/octahedral_impostor.gdshader`).
// Renders a full 3D tree/landmark in 2 triangles (`MultiMeshInstance3D`-compatible) from a baked NxN hemi-octahedral
// G-buffer atlas (`albedo_atlas` + `normal_depth_atlas` baked by `KProtoImpostor`):
//   - View-ray oriented billboard quad matching the baker's exact orthographic frame (holds volume from 0° horizon
//     all the way to 90° top-down mesa/aerial views where crossed flat billboards collapse into X-lines).
//   - Continuous 3-cell octahedral simplex barycentric interpolation + depth-weighted view blending + per-pixel depth offset.
//   - Live dynamic relighting: transforms baked local-space normals through `MODEL_MATRIX` & `VIEW_MATRIX` so live
//     `KratorSky` sun rotation, shadows, chlorophyll `BACKLIGHT` transmittance, and wind sway all react dynamically!
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, skip_vertex_transform;

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/foliage.gdshaderinc"

uniform sampler2D albedo_atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D normal_depth_atlas : filter_linear_mipmap, repeat_disable;

uniform float grid_n = 8.0;                        // NxN views across hemisphere octahedron
uniform float bound_radius = 4.2;                  // bounding sphere radius of baked asset (in local space)
uniform vec3 bound_center = vec3(0.0, 3.6, 0.0);   // bounding sphere centre (in local space)
uniform float alpha_test : hint_range(0.05, 0.85) = 0.36;
uniform float parallax_k : hint_range(0.0, 0.35) = 0.14;
uniform float back_light : hint_range(0.0, 1.0) = 0.42;
uniform float sway_a : hint_range(0.0, 0.25) = 0.05;

varying vec2 v_quad_uv;      // [0..1]^2 across impostor quad
varying vec2 v_cell_0;       // integer cell indices [0..grid_n-1] of simplex corner 0
varying vec2 v_cell_1;       // simplex corner 1
varying vec2 v_cell_2;       // simplex corner 2
varying vec3 v_bary;         // simplex barycentric weights
varying vec3 v_wp;
varying vec3 v_view_dir_loc; // local-space unit vector from center toward camera
varying mat3 v_model_rot;

// Project unit upper-hemisphere direction (y >= 0) onto [0..1]^2 hemi-octahedron
vec2 oct_hemi_encode(vec3 d) {
	vec3 n = d;
	n.y = max(n.y, 0.001);
	n /= (abs(n.x) + n.y + abs(n.z));
	return vec2(n.x + n.z, n.z - n.x) * 0.5 + vec2(0.5);
}

// Reconstruct unit upper-hemisphere direction from [0..1]^2 hemi-octahedron coordinate
vec3 oct_hemi_decode(vec2 e01) {
	vec2 e = e01 * 2.0 - vec2(1.0);
	vec3 v = vec3(e.x - e.y, 0.0, e.x + e.y) * 0.5;
	v.y = max(0.0, 1.0 - abs(v.x) - abs(v.z));
	return normalize(v);
}

// Exact orthonormal camera basis matching `KProtoImpostor.cell_basis(dir)`
void oct_cell_basis(vec3 view_dir, out vec3 r_axis, out vec3 u_axis) {
	vec3 up_ref = abs(view_dir.y) < 0.985 ? vec3(0.0, 1.0, 0.0) : vec3(0.0, 0.0, -1.0);
	r_axis = normalize(cross(up_ref, view_dir));
	u_axis = normalize(cross(view_dir, r_axis));
}

void vertex() {
	vec3 inst_origin = MODEL_MATRIX[3].xyz;
	float sc_x = length(MODEL_MATRIX[0].xyz);
	float sc_y = length(MODEL_MATRIX[1].xyz);
	float sc_z = length(MODEL_MATRIX[2].xyz);
	float sc = max((sc_x + sc_y + sc_z) / 3.0, 1e-4);
	mat3 m_rot = mat3(
		MODEL_MATRIX[0].xyz / max(sc_x, 1e-4),
		MODEL_MATRIX[1].xyz / max(sc_y, 1e-4),
		MODEL_MATRIX[2].xyz / max(sc_z, 1e-4)
	);
	v_model_rot = m_rot;

	vec3 center_w = (MODEL_MATRIX * vec4(bound_center, 1.0)).xyz;
	vec3 to_cam_w = CAMERA_POSITION_WORLD - center_w;
	float dist_cam = length(to_cam_w);
	vec3 cam_dir_w = dist_cam > 1e-3 ? (to_cam_w / dist_cam) : vec3(0.0, 0.0, 1.0);
	// In IN_SHADOW_PASS, INV_VIEW_MATRIX[2].xyz points toward the directional sun; align quad to the active pass ray!
	vec3 dir_w = IN_SHADOW_PASS ? normalize(INV_VIEW_MATRIX[2].xyz) : cam_dir_w;
	vec3 dir_loc = normalize(transpose(m_rot) * dir_w);
	dir_loc.y = max(dir_loc.y, 0.01);
	dir_loc = normalize(dir_loc);
	v_view_dir_loc = dir_loc;

	// Map view direction to octahedral grid [0..N-1]^2 and decompose into 3-corner triangle simplex
	float nm1 = max(grid_n - 1.0, 1.0);
	vec2 grid_coord = clamp(oct_hemi_encode(dir_loc), vec2(0.0), vec2(1.0)) * nm1;
	vec2 base_cell = min(floor(grid_coord), vec2(nm1 - 1.0));
	vec2 f = clamp(grid_coord - base_cell, vec2(0.0), vec2(1.0));

	v_cell_0 = base_cell;
	v_cell_2 = base_cell + vec2(1.0, 1.0);
	if (f.x >= f.y) {
		v_cell_1 = base_cell + vec2(1.0, 0.0);
		v_bary = vec3(1.0 - f.x, f.x - f.y, f.y);
	} else {
		v_cell_1 = base_cell + vec2(0.0, 1.0);
		v_bary = vec3(1.0 - f.y, f.y - f.x, f.x);
	}

	// Orient the 2-triangle quad `UV in [0..1]^2` perpendicular to active pass ray around `center_w`
	vec3 r_w, u_w;
	oct_cell_basis(dir_w, r_w, u_w);
	v_quad_uv = UV;
	vec2 q = (UV - vec2(0.5)) * 2.0; // [-1..+1]^2

	// Gentle upper-crown wind sway anchored at tree foot (q.y = -1 -> weight 0, q.y = +1 -> weight 1)
	float w_sway = clamp((q.y + 1.0) * 0.5, 0.0, 1.0);
	vec3 sway_off = fol_sway(vec3(q.x, w_sway, 0.0), inst_origin, sc, w_sway, atm_time, atm_wind, sway_a);

	float r_world = bound_radius * sc;
	// Push shadow-caster plane behind the sphere center away from the sun so camera-facing crown quads never self-shadow!
	vec3 shadow_push = IN_SHADOW_PASS ? (-dir_w * (r_world * 1.28)) : vec3(0.0);
	vec3 wp = center_w + (r_w * q.x - u_w * q.y) * r_world + sway_off + shadow_push;
	v_wp = wp;

	VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(dir_w, 0.0)).xyz);
}

vec2 oct_tile_uv(vec2 cell_ij, vec2 local_uv, vec3 view_loc) {
	float inv_n = 1.0 / max(grid_n, 1.0);
	float nm1 = max(grid_n - 1.0, 1.0);
	// Project fragment point into cell_ij's own baked orthographic basis so grazing blends don't shear!
	vec3 cell_dir = oct_hemi_decode(cell_ij / nm1);
	vec3 c_r, c_u;
	oct_cell_basis(cell_dir, c_r, c_u);
	vec3 cur_r, cur_u;
	oct_cell_basis(view_loc, cur_r, cur_u);
	vec2 q = local_uv - vec2(0.5);
	vec3 p3 = cur_r * q.x - cur_u * q.y;
	vec2 proj_uv = vec2(dot(p3, c_r), -dot(p3, c_u)) + vec2(0.5);
	vec2 safe_uv = clamp(proj_uv, vec2(0.015), vec2(0.985));
	return (cell_ij + safe_uv) * inv_n;
}

void fragment() {
	float inv_n = 1.0 / max(grid_n, 1.0);

	// First pass: read depth from the 3 simplex tiles for per-tile parallax + depth-sharpened blending
	vec2 uv0 = oct_tile_uv(v_cell_0, v_quad_uv, v_view_dir_loc);
	vec2 uv1 = oct_tile_uv(v_cell_1, v_quad_uv, v_view_dir_loc);
	vec2 uv2 = oct_tile_uv(v_cell_2, v_quad_uv, v_view_dir_loc);

	vec4 nd0 = texture(normal_depth_atlas, uv0);
	vec4 nd1 = texture(normal_depth_atlas, uv1);
	vec4 nd2 = texture(normal_depth_atlas, uv2);

	// Subtle per-cell depth parallax shift (depth 0.5 = sphere center, <0.5 = front crown branches, >0.5 = back crown)
	float nm1 = max(grid_n - 1.0, 1.0);
	if (parallax_k > 0.001) {
		vec3 d0 = oct_hemi_decode(v_cell_0 / nm1);
		vec3 d1 = oct_hemi_decode(v_cell_1 / nm1);
		vec3 d2 = oct_hemi_decode(v_cell_2 / nm1);
		vec3 r0, u0, r1, u1, r2, u2;
		oct_cell_basis(d0, r0, u0);
		oct_cell_basis(d1, r1, u1);
		oct_cell_basis(d2, r2, u2);
		vec2 sh0 = vec2(dot(v_view_dir_loc - d0, r0), -dot(v_view_dir_loc - d0, u0)) * ((0.5 - nd0.a) * parallax_k);
		vec2 sh1 = vec2(dot(v_view_dir_loc - d1, r1), -dot(v_view_dir_loc - d1, u1)) * ((0.5 - nd1.a) * parallax_k);
		vec2 sh2 = vec2(dot(v_view_dir_loc - d2, r2), -dot(v_view_dir_loc - d2, u2)) * ((0.5 - nd2.a) * parallax_k);
		uv0 = clamp(uv0 + sh0 * inv_n, v_cell_0 * inv_n + vec2(0.004 * inv_n), (v_cell_0 + vec2(1.0)) * inv_n - vec2(0.004 * inv_n));
		uv1 = clamp(uv1 + sh1 * inv_n, v_cell_1 * inv_n + vec2(0.004 * inv_n), (v_cell_1 + vec2(1.0)) * inv_n - vec2(0.004 * inv_n));
		uv2 = clamp(uv2 + sh2 * inv_n, v_cell_2 * inv_n + vec2(0.004 * inv_n), (v_cell_2 + vec2(1.0)) * inv_n - vec2(0.004 * inv_n));
		nd0 = texture(normal_depth_atlas, uv0);
		nd1 = texture(normal_depth_atlas, uv1);
		nd2 = texture(normal_depth_atlas, uv2);
	}

	vec4 a0 = texture(albedo_atlas, uv0);
	vec4 a1 = texture(albedo_atlas, uv1);
	vec4 a2 = texture(albedo_atlas, uv2);

	// Depth-and-alpha-aware weights prevent ghosting/double-trunks during view transitions while staying C0 smooth!
	float w0 = v_bary.x * (0.25 + a0.a) * (1.25 - nd0.a * 0.5);
	float w1 = v_bary.y * (0.25 + a1.a) * (1.25 - nd1.a * 0.5);
	float w2 = v_bary.z * (0.25 + a2.a) * (1.25 - nd2.a * 0.5);
	float w_sum = max(w0 + w1 + w2, 1e-5);
	vec3 wb = vec3(w0, w1, w2) / w_sum;

	float alpha_blend = a0.a * v_bary.x + a1.a * v_bary.y + a2.a * v_bary.z;

	if (IN_SHADOW_PASS) {
		ALPHA = alpha_blend;
		ALPHA_SCISSOR_THRESHOLD = alpha_test;
	} else {
		// Weight RGB only by occupied texels so transparent background pixels never darken foliage silhouettes
		float aw0 = wb.x * max(a0.a, 0.001);
		float aw1 = wb.y * max(a1.a, 0.001);
		float aw2 = wb.z * max(a2.a, 0.001);
		float aw_sum = max(aw0 + aw1 + aw2, 1e-5);

		vec3 srgb_c = (a0.rgb * aw0 + a1.rgb * aw1 + a2.rgb * aw2) / aw_sum;
		vec3 n_loc = ((nd0.rgb * aw0 + nd1.rgb * aw1 + nd2.rgb * aw2) / aw_sum) * 2.0 - vec3(1.0);
		n_loc = length(n_loc) > 1e-4 ? normalize(n_loc) : v_view_dir_loc;

		vec3 n_world = normalize(v_model_rot * n_loc);
		vec3 sun_w = normalize(atm_sun_dir);
		vec3 lin_c = k_tex(max(srgb_c, vec3(0.0))) * max(COLOR.rgb, vec3(0.15));

		ALBEDO = k_albedo(lin_c);
		NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);
		ROUGHNESS = 0.58;
		SPECULAR = 0.22;
		AO = clamp(0.58 + 0.42 * n_loc.y, 0.42, 1.0);
		AO_LIGHT_AFFECT = 0.35;

		float back_g = clamp(-dot(n_world, sun_w) * 0.65 + 0.35 * (1.0 - abs(dot(n_world, sun_w))), 0.0, 1.0);
		BACKLIGHT = fol_transmittance(lin_c, back_light) * back_g;

		ALPHA = alpha_blend;
		ALPHA_SCISSOR_THRESHOLD = alpha_test;
	}
}
