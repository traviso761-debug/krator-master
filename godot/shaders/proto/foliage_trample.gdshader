// Prototype 3: Canopy Dome Normals + Chlorophyll BACKLIGHT + Viscoelastic Foliage Trampling
// (`godot/shaders/proto/foliage_trample.gdshader`).
// Dedicated alpha-scissor cutout shader (`ALPHA_SCISSOR_THRESHOLD`, never transparent blending):
//   1. Auto-computed `crown_c` (xyz = crown centroid, w = dome normal blend) and `crown_b` (foot_y, top_y, radius, shade)
//      from `KProtoFlora.compute_crown_params()`, plus grazing edge-on card dissolve.
//   2. Chlorophyll-weighted `BACKLIGHT` subsurface sun transmittance + derivative-free close-up vein normal relief.
//   3. Live 2D world-space `trample_tex` (`R = depression`, `G/B = push_dir_xz * 0.5 + 0.5`) bending grass & understory
//      outward and downward along walker/beast footsteps with length-preserving arc compression.
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, skip_vertex_transform;

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/foliage.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D trample_tex : filter_linear, repeat_disable;

uniform vec3 colour = vec3(1.0);
uniform float alpha_test : hint_range(0.05, 0.85) = 0.38;
uniform float sway_a : hint_range(0.0, 0.4) = 0.075;
uniform float back_light : hint_range(0.0, 1.2) = 0.48;
uniform vec4 crown_c = vec4(0.0, 2.5, 0.0, 0.80);
uniform vec4 crown_b = vec4(1.0, 5.0, 2.2, 0.44);
uniform bool is_ground_foliage = false;
uniform vec4 trample_box = vec4(0.0, 0.0, 0.05, 1.0); // (center_x, center_z, 1 / full_size_m, bend_distance_m)
uniform bool flat_baseline = false;

varying vec3 v_wp;
varying vec3 v_local_p;
varying vec3 v_geom_nw;
varying vec3 v_dome_nw;
varying float v_depth;
varying float v_trampled;

float ft_back_gate(float d) {
	return clamp(-d * 0.68 + 0.36 * (1.0 - abs(d)), 0.0, 1.0);
}

vec3 ft_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-6 ? v * inversesqrt(l2) : fb;
}

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	v_local_p = VERTEX;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float sc = length(MODEL_MATRIX[0].xyz);

	float h_weight = is_ground_foliage ? clamp(VERTEX.y / 0.85, 0.0, 1.25) : smoothstep(crown_b.x * 0.5, crown_b.y, VERTEX.y);
	wp += fol_sway(VERTEX, origin, max(sc, 0.35), h_weight, atm_time, atm_wind, sway_a);

	// Apply viscoelastic walker/beast trampling field on ground grass, ferns, and low shrubs
	v_trampled = 0.0;
	if (!flat_baseline && is_ground_foliage && trample_box.z > 1e-5 && trample_box.w > 0.01) {
		vec2 tuv = (wp.xz - trample_box.xy) * trample_box.z + vec2(0.5);
		if (tuv.x > 0.01 && tuv.x < 0.99 && tuv.y > 0.01 && tuv.y < 0.99) {
			vec4 tr = textureLod(trample_tex, tuv, 0.0);
			float dep = clamp(tr.r, 0.0, 1.0);
			if (dep > 0.005) {
				vec2 push_dir = tr.gb * 2.0 - vec2(1.0);
				float plen = length(push_dir);
				push_dir = plen > 1e-3 ? (push_dir / plen) : normalize(wp.xz - trample_box.xy + vec2(1e-4));
				float bend_k = dep * clamp(VERTEX.y / 0.72, 0.0, 1.15);
				float push_m = bend_k * trample_box.w;
				wp.xz += push_dir * push_m;
				// Length-conserving vertical fold so trampled grass lies flat on soil instead of stretching
				wp.y = mix(wp.y, origin.y + 0.02 + VERTEX.y * 0.08, clamp(dep * 0.96, 0.0, 0.97));
				v_trampled = dep;
			}
		}
	}

	v_wp = wp;
	vec3 nw_g = ft_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
	v_geom_nw = nw_g;

	vec3 off = VERTEX - crown_c.xyz;
	off.y *= 1.28;
	v_dome_nw = ft_safe_n(mat3(MODEL_MATRIX) * off, vec3(0.0, 1.0, 0.0));

	vec3 n_vtx = nw_g;
	if (!flat_baseline) {
		if (is_ground_foliage) {
			n_vtx = ft_safe_n(mix(nw_g, vec3(0.0, 1.0, 0.0), 0.58), vec3(0.0, 1.0, 0.0));
		} else if (crown_c.w > 0.0) {
			n_vtx = ft_safe_n(mix(nw_g, v_dome_nw, crown_c.w), v_dome_nw);
		}
	}

	VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
	NORMAL = ft_safe_n((VIEW_MATRIX * vec4(n_vtx, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	v_depth = -VERTEX.z;
}

void fragment() {
	vec2 dtx = dFdx(UV);
	vec2 dty = dFdy(UV);
	vec4 tx = texture(albedo_tex, UV);

	if (IN_SHADOW_PASS) {
		ALPHA = fol_far_alpha(tx.a, v_depth);
		ALPHA_SCISSOR_THRESHOLD = alpha_test;
	} else {
		vec3 V_dir = ft_safe_n(CAMERA_POSITION_WORLD - v_wp, vec3(0.0, 0.0, 1.0));
		vec3 sun_w = ft_safe_n(atm_sun_dir, vec3(0.0, 1.0, 0.0));
		vec3 gn_raw = ft_safe_n(v_geom_nw, vec3(0.0, 1.0, 0.0));
		vec3 gn_face = FRONT_FACING ? gn_raw : -gn_raw;

		vec3 N_world = gn_face;
		float card_alpha = tx.a;
		if (!flat_baseline) {
			if (is_ground_foliage) {
				N_world = ft_safe_n(mix(gn_face, vec3(0.0, 1.0, 0.0), 0.62), vec3(0.0, 1.0, 0.0));
			} else {
				// Keep dome normal outward on BOTH front & back faces so interior backfaces never invert shading!
				vec3 up_blend = ft_safe_n(mix(gn_face, vec3(0.0, 1.0, 0.0), FRONT_FACING ? 0.40 : 0.22), vec3(0.0, 1.0, 0.0));
				N_world = ft_safe_n(mix(up_blend, v_dome_nw, crown_c.w * (FRONT_FACING ? 1.0 : 0.72)), v_dome_nw);
				// Dissolve razor-thin edge-on planar quads close to camera
				float edge_dot = abs(dot(gn_raw, V_dir));
				card_alpha *= mix(1.0, smoothstep(0.10, 0.36, edge_dot), 1.0 - smoothstep(24.0, 75.0, v_depth));
			}
		}

		vec3 lin_c = k_tex(max(tx.rgb, vec3(0.0))) * colour * max(COLOR.rgb, vec3(0.08));
		// Crushed trampled grass stems darken from bruised moisture/soil contact
		lin_c *= mix(1.0, 0.56, v_trampled);

		ALBEDO = k_albedo(clamp(lin_c, vec3(0.0), vec3(4.0)));
		vec3 vn = ft_safe_n((VIEW_MATRIX * vec4(N_world, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
		NORMAL = flat_baseline ? vn : ft_safe_n(fol_vein_normal(vn, fract(UV), v_depth), vn);

		if (flat_baseline) {
			ROUGHNESS = 0.74;
			SPECULAR = 0.14;
			AO = 1.0;
			AO_LIGHT_AFFECT = 0.0;
			BACKLIGHT = vec3(0.0);
		} else {
			ROUGHNESS = mix(0.46, 0.62, v_trampled);
			SPECULAR = 0.26;
			float cs = is_ground_foliage ? mix(0.54, 1.0, clamp(v_local_p.y / 0.65, 0.0, 1.0)) : fol_crown_shade(v_local_p, crown_c.xyz, crown_b);
			AO = clamp(cs * (1.0 - v_trampled * 0.28), 0.32, 1.0);
			AO_LIGHT_AFFECT = 0.45;
			BACKLIGHT = fol_transmittance(lin_c, back_light) * ft_back_gate(dot(N_world, sun_w));
		}

		ALPHA = fol_far_alpha(card_alpha, v_depth);
		ALPHA_SCISSOR_THRESHOLD = alpha_test;
		bool flat_uv = (dot(dtx, dtx) + dot(dty, dty) < 1e-10);
		ALPHA_ANTIALIASING_EDGE = flat_uv ? 0.0 : 0.22;
		ALPHA_TEXTURE_COORDINATE = flat_uv ? (v_wp.xz * 16.0) : UV * vec2(textureSize(albedo_tex, 0));
	}
}
