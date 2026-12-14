// Prototype 1B: Contact-Shadowed Secant POM + Baked Vertex Curvature/Cavity Wear (`godot/shaders/proto/pom_cavity.gdshader`).
// Upgrades planar & triplanar masonry/roof surfaces with:
//   - 12-step linear + 2-step secant Parallax Occlusion Mapping reading height from `height_tex.r`.
//   - Self-shadowing POM micro-raymarch toward `atm_sun_dir` so recessed mortar beds cast crisp grazing shadows.
//   - Baked vertex `COLOR` channels from `KProtoArch.bake_mesh_cavity_curvature`:
//       COLOR.r = convex dihedral arris exposure (stone edge chipping & roughness polish)
//       COLOR.g = geometric + ground ambient occlusion
//       COLOR.b = concave dihedral valley / mortar dirt accumulation
//   - Strict C5 Opaque Depth-Prepass Compliance (never writes ALPHA) & Godot 4.7.2 BINORMAL sign convention.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/kcolour.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_g, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D height_tex : filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec2 tile_m = vec2(1.92, 1.92);
uniform vec3 colour = vec3(1.0);
uniform float pom_depth : hint_range(0.0, 0.08) = 0.036;
uniform float pom_shadow_k : hint_range(0.0, 1.0) = 0.72;
uniform float normal_scale : hint_range(0.0, 2.0) = 1.05;
uniform float roughness_k : hint_range(0.05, 1.5) = 1.0;
uniform float metal : hint_range(0.0, 1.0) = 0.0;
uniform float wear_strength : hint_range(0.0, 1.5) = 1.0;
uniform float cavity_strength : hint_range(0.0, 1.5) = 1.0;
uniform bool use_world_box_uv = true;
uniform bool flat_baseline = false;

varying vec3 v_wp;
varying vec3 v_wn;
varying vec2 v_uv;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	if (use_world_box_uv) {
		vec3 an = abs(v_wn);
		vec2 puv;
		if (an.y >= an.x && an.y >= an.z) {
			puv = v_wp.xz;
		} else if (an.x >= an.z) {
			puv = vec2(v_wp.z * sign(v_wn.x), -v_wp.y);
		} else {
			puv = vec2(v_wp.x * sign(v_wn.z), -v_wp.y);
		}
		v_uv = puv / max(tile_m, vec2(0.05));
	} else {
		v_uv = UV / max(tile_m, vec2(0.05));
	}
}

void fragment() {
	vec2 uv = v_uv;
	vec2 dx_uv = dFdx(uv);
	vec2 dy_uv = dFdy(uv);

	// Screen-space derivative tangent frame (works cleanly on both UV-mapped roofs and world-box-UV walls)
	vec3 q0 = dFdx(VERTEX);
	vec3 q1 = dFdy(VERTEX);
	vec3 N_vs = length(NORMAL) > 1e-5 ? normalize(NORMAL) : vec3(0.0, 0.0, 1.0);
	vec3 q1perp = cross(q1, N_vs);
	vec3 q0perp = cross(N_vs, q0);
	vec3 T_raw = q1perp * dx_uv.x + q0perp * dy_uv.x;
	vec3 B_raw = q1perp * dx_uv.y + q0perp * dy_uv.y;
	float det = max(dot(T_raw, T_raw), dot(B_raw, B_raw));
	float sc = det > 1e-10 ? sign(dot(cross(q0, q1), N_vs)) * inversesqrt(det) : 0.0;

	float pom_self_shadow = 1.0;
	float dist_m = length(VERTEX);
	float pom_fade = (1.0 - smoothstep(14.0, 32.0, dist_m));

	if (!flat_baseline && pom_depth > 0.0005 && pom_fade > 0.005 && det > 1e-10) {
		vec3 T_u = normalize(T_raw * sc);
		vec3 B_u = normalize(-B_raw * sc);
		vec3 V_vs = normalize(VIEW);
		vec3 v_ts = vec3(dot(V_vs, T_u), dot(V_vs, B_u), max(dot(V_vs, N_vs), 0.20));

		float eff_depth = pom_depth * pom_fade;
		const int STEPS = 12;
		float step_l = 1.0 / float(STEPS);
		vec2 d_uv = (v_ts.xy / v_ts.z) * eff_depth * step_l;

		vec2 cur_uv = uv;
		float cur_layer = 0.0;
		float cur_d = 1.0 - textureGrad(height_tex, cur_uv, dx_uv, dy_uv).r;
		vec2 prev_uv = cur_uv;
		float prev_d = cur_d;
		float prev_layer = 0.0;

		for (int i = 0; i < STEPS; i++) {
			if (cur_layer >= cur_d) {
				break;
			}
			prev_uv = cur_uv;
			prev_d = cur_d;
			prev_layer = cur_layer;
			cur_uv -= d_uv;
			cur_layer += step_l;
			cur_d = 1.0 - textureGrad(height_tex, cur_uv, dx_uv, dy_uv).r;
		}
		// Secant linear refinement + 1 midpoint polish step
		float af = cur_d - cur_layer;
		float bf = prev_d - prev_layer;
		float w = abs(af - bf) > 1e-5 ? clamp(af / (af - bf), 0.0, 1.0) : 0.0;
		uv = mix(cur_uv, prev_uv, w);
		float hit_depth = mix(cur_layer, prev_layer, w);

		// Contact self-shadow raymarch toward sun direction in tangent space
		if (pom_shadow_k > 0.01 && hit_depth > 0.03) {
			vec3 sun_vs = normalize((VIEW_MATRIX * vec4(normalize(atm_sun_dir), 0.0)).xyz);
			float sun_ndn = dot(sun_vs, N_vs);
			if (sun_ndn > 0.05) {
				vec3 l_ts = vec3(dot(sun_vs, T_u), dot(sun_vs, B_u), max(sun_ndn, 0.18));
				vec2 l_duv = (l_ts.xy / l_ts.z) * eff_depth * (hit_depth / 5.0);
				float dl = hit_depth / 5.0;
				vec2 suv = uv;
				float sl = hit_depth;
				float occ = 0.0;
				for (int j = 0; j < 5; j++) {
					suv += l_duv;
					sl -= dl;
					float sd = 1.0 - textureGrad(height_tex, suv, dx_uv, dy_uv).r;
					occ = max(occ, (sl - sd) * (1.0 - float(j) * 0.16));
				}
				pom_self_shadow = mix(1.0, 1.0 - clamp(occ * 3.4, 0.0, 0.78), pom_shadow_k * pom_fade);
			}
		}
	}

	vec3 alb_tx = k_tex(textureGrad(albedo_tex, uv, dx_uv, dy_uv).rgb) * colour;
	float rgh = clamp(textureGrad(rough_tex, uv, dx_uv, dy_uv).g * roughness_k, 0.05, 1.0);
	float h_val = textureGrad(height_tex, uv, dx_uv, dy_uv).r;

	if (!flat_baseline) {
		// Vertex curvature/AO baked by KProtoArch.bake_mesh_cavity_curvature:
		//   COLOR.r = convex arris exposure, COLOR.g = mesh/ground AO, COLOR.b = concave valley dirt
		float convex_e = clamp(COLOR.r, 0.0, 1.0) * wear_strength;
		float vert_ao = mix(1.0, clamp(COLOR.g, 0.15, 1.0), cavity_strength);
		float concave_c = clamp(COLOR.b, 0.0, 1.0) * cavity_strength;

		// Micro-mortar cavity from heightmap + macro vertex valley dirt
		float mortar_mask = smoothstep(0.46, 0.12, h_val);
		float damp_dirt = clamp(concave_c * 0.75 + mortar_mask * 0.35, 0.0, 1.0);
		alb_tx = mix(alb_tx, alb_tx * vec3(0.52, 0.50, 0.44), damp_dirt * 0.62);

		// Sun-bleached / chipped arris highlight along exposed stone corners & ridge edges
		float chip_noise = fract(sin(dot(floor(uv * 28.0), vec2(12.9898, 78.233))) * 43758.5453);
		float arris_chip = convex_e * smoothstep(0.32, 0.85, h_val + chip_noise * 0.25);
		alb_tx = mix(alb_tx, alb_tx * vec3(1.24, 1.20, 1.12) + vec3(0.028, 0.024, 0.018), clamp(arris_chip * 0.75, 0.0, 0.65));
		rgh = clamp(rgh - arris_chip * 0.14 + damp_dirt * 0.16, 0.06, 0.98);

		alb_tx *= pom_self_shadow;
		AO = clamp(vert_ao * mix(0.62, 1.0, h_val) * pom_self_shadow, 0.12, 1.0);
		AO_LIGHT_AFFECT = 0.42;
	} else {
		AO = 1.0;
		AO_LIGHT_AFFECT = 0.0;
	}

	vec3 n_ts = textureGrad(normal_tex, uv, dx_uv, dy_uv).rgb * 2.0 - 1.0;
	n_ts.xy *= (flat_baseline ? normal_scale * 0.65 : normal_scale);
	n_ts = normalize(n_ts);
	if (det > 1e-10) {
		vec3 n_comb = T_raw * (n_ts.x * sc) - B_raw * (n_ts.y * sc) + N_vs * n_ts.z;
		NORMAL = length(n_comb) > 1e-5 ? normalize(n_comb) : N_vs;
	}

	ALBEDO = k_albedo(max(alb_tx, vec3(0.0)));
	ROUGHNESS = rgh;
	METALLIC = metal;
	SPECULAR = 0.48;
}
