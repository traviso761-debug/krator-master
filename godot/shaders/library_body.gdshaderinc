// The body of the material-library surface, shared by its three shaders (GODOT-LOOK-PLAN.md C5; the proposal's K5):
//   library.gdshader           opaque, back faces culled
//   library_twosided.gdshader  opaque, both faces (a record three draws DoubleSide, or an instanced piece that is mirrored)
//   library_cutout.gdshader    both faces and an alpha scissor (K_LIB_CUTOUT): the only one that writes ALPHA
// krator/kmat.gd picks one from a record (KratorKmat.variant); KratorKmat.is_lib answers "a library surface?" for all
// three. One define here, against the library's own rule (options are uniforms): a render mode and whether ALPHA is
// written at all cannot be a uniform.
#include "res://shaders/kcolour.gdshaderinc"   // three draws most library surfaces front-only; a few are double-sided, and glTF carries the flag per material
#include "res://shaders/lib/breakup.gdshaderinc"
#include "res://shaders/lib/world-uv.gdshaderinc"
#include "res://shaders/lib/triplanar.gdshaderinc"
#include "res://shaders/lib/weather.gdshaderinc"
#include "res://shaders/lib/detail.gdshaderinc"
#include "res://shaders/lib/klight.gdshaderinc"   // the sun under the sky's clouds (SHADER-PARITY.md row 1)
#include "res://shaders/lib/lampglow.gdshaderinc"   // the street lamps' map at night (krator/lamp_glow.gd)

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_g, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrc_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_normal = true;
uniform bool has_rough = true;
uniform bool use_nrc = false;             // Stage 5 M1 packVersion 2: RG=normal (xy or hemi-oct8), B=roughness, A=cavity
uniform int normal_enc = 0;               // 0 = xy6/xy8, 1 = Cigolle Hemisphere Octahedral (oct8)
uniform float cavity_k : hint_range(0.0, 1.0) = 0.85;
uniform float pom_depth : hint_range(0.0, 0.08) = 0.0;
uniform float pom_shadow : hint_range(0.0, 1.0) = 0.45;
uniform vec4 mip_var_lo = vec4(0.0);      // M2 Specular AA normal variance for mips 0..3
uniform vec4 mip_var_hi = vec4(0.0);      // M2 Specular AA normal variance for mips 4..7
uniform bool tint = true;                 // the record's tint: vertex colour multiplies the map
uniform vec3 uv_scale = vec3(1.0);
uniform vec3 uv_offset = vec3(0.0);
uniform float normal_scale = 1.0;
uniform float roughness_k : hint_range(0.0, 1.0) = 1.0;
uniform float metal : hint_range(0.0, 1.0) = 0.0;
uniform float specular_k : hint_range(0.0, 1.0) = 0.5;
uniform float bu_mix = 0.0;               // breakup {mix, macro, cell}
uniform float bu_macro = 0.0;
uniform float bu_cell = 8.0;
uniform bool world_uv = false;
uniform vec2 tile_m = vec2(2.0);
uniform bool world_uv_offset = true;
uniform vec3 colour = vec3(1.0);
uniform bool has_albedo = true;
uniform bool flip_v = false;
uniform vec3 emission = vec3(0.0);
uniform bool unlit = false;
uniform float alpha_test : hint_range(0.0, 1.0) = 0.0;
uniform bool triplanar = false;
uniform float tri_per_m = 2.0;
uniform float tri_gain = 1.0;
// the weathering stack's amounts for this surface's class (krator/kweather.gd): drift, run-off and under, moss, top.
// The stack itself is off until a look turns it on (the global k_weather.x; lib/weather.gdshaderinc)
uniform vec4 weather_k = vec4(0.6, 0.4, 0.15, 0.3);
uniform bool form_uv2 = false;   // the mesh's second UV set is the export form's fields: u the height above the building's base (krator/world_import.gd _form)
// detail at arm's length (M9; lib/detail.gdshaderinc): this surface's layer of the shared detail-normal array (under 0:
// none) and how many detail tiles one tile of its own uv holds
uniform float detail_layer = -1.0;
uniform vec2 detail_scale = vec2(6.0);
// M10: this material's meshes carry tangents (krator/world_import.gd sets it per mesh), so the normal map can stand on
// the engine's own frame when the look asks (k_surface.y); without them, and for triplanar, the derivative frame stays
uniform bool mesh_tangents = false;
// Zero-triangle procedural architectural edge beveling (encoded in UV2 on kit prototypes; off by default)
uniform bool crease_uv2 = false;
uniform float edge_bevel : hint_range(0.0, 0.15) = 0.0;
// Royal Xanadu architectural exterior polish for MultiMesh kit lots (per-lot warmth/value harmony, plinth foot & soffit AO)
uniform float kit_lot_polish : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_wp;
varying vec2 v_uv;
varying vec3 v_op;
varying vec3 v_on;
varying vec3 v_wn;
varying vec2 v_form;
varying vec2 v_crease;
varying vec3 v_lot_info;

float klib_lot_hash(vec2 p, float salt) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973) + salt);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec3 m1_decode_normal(vec2 rg01, int enc) {
	if (enc == 1) {
		vec2 e = rg01 * 2.0 - 1.0;
		vec2 p = vec2(e.x + e.y, e.x - e.y) * 0.5;
		return normalize(vec3(p.x, p.y, max(0.0, 1.0 - abs(p.x) - abs(p.y))));
	}
	vec2 xy = rg01 * 2.0 - 1.0;
	return normalize(vec3(xy, sqrt(max(0.0, 1.0 - dot(xy, xy)))));
}

float m1_rough_aa(float base_r, vec2 dx_uv, vec2 dy_uv, float tex_sz) {
	float px = max(dot(dx_uv, dx_uv), dot(dy_uv, dy_uv)) * (tex_sz * tex_sz);
	float mip = clamp(0.5 * log2(max(px, 1.0)), 0.0, 7.0);
	int i0 = int(floor(mip));
	float f = mip - float(i0);
	float v0 = i0 < 4 ? mip_var_lo[i0] : mip_var_hi[i0 - 4];
	int i1 = min(i0 + 1, 7);
	float v1 = i1 < 4 ? mip_var_lo[i1] : mip_var_hi[i1 - 4];
	float vr = mix(v0, v1, f);
	return sqrt(clamp(base_r * base_r + min(vr * 1.5, 0.45), 0.0004, 1.0));
}

float m3_pom_recess(vec2 p_uv, vec2 dx_uv, vec2 dy_uv) {
	if (use_nrc) {
		return 1.0 - textureGrad(nrc_tex, p_uv, dx_uv, dy_uv).a;
	}
	return clamp((textureGrad(rough_tex, p_uv, dx_uv, dy_uv).g - 0.35) * 1.6, 0.0, 1.0);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_op = VERTEX;
	v_on = NORMAL;
	v_wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	v_form = form_uv2 ? UV2 : vec2(-1.0, 0.0);
	v_crease = crease_uv2 ? UV2 : vec2(0.0);
	vec2 lot_cell = floor((MODEL_MATRIX[3].xz + k_world_origin.xz) * 0.5 + 0.5);
	v_lot_info = vec3(lot_cell, VERTEX.y * max(length(MODEL_MATRIX[1].xyz), 0.25));
	v_uv = UV * uv_scale.xy + uv_offset.xy;
	if (world_uv) {
		v_uv = wuv_box(UV, NORMAL, wuv_instance_scale(MODEL_MATRIX), 1.0 / tile_m) + (world_uv_offset ? wuv_box_offset(MODEL_MATRIX[3].xz) : vec2(0.0));
	}
	if (flip_v) {
		v_uv.y = 1.0 - v_uv.y;
	}
}

void fragment() {
#ifdef K_LIB_CUTAWAY
	if (dot(v_wn, CAMERA_POSITION_WORLD - v_wp) < 0.0) {
		discard;
	}
#endif
	vec2 uv = v_uv;
	vec2 dx_uv = dFdx(uv);
	vec2 dy_uv = dFdy(uv);
	vec3 q0 = dFdx(VERTEX), q1 = dFdy(VERTEX);
	vec2 st0 = dx_uv, st1 = dy_uv;
	vec3 N_geom = length(NORMAL) > 1e-5 ? normalize(NORMAL) : vec3(0.0, 0.0, 1.0);
	vec3 q1perp = cross(q1, N_geom), q0perp = cross(N_geom, q0);
	vec3 T_vs = q1perp * st0.x + q0perp * st1.x;
	vec3 B_vs = q1perp * st0.y + q0perp * st1.y;
	float det = max(dot(T_vs, T_vs), dot(B_vs, B_vs));
	float sc = det == 0.0 ? 0.0 : sign(dot(cross(q0, q1), N_geom)) * inversesqrt(det);

	// Zero-triangle procedural architectural edge beveling & distance-AA arris wear
	float edge_wear = 0.0;
	if (crease_uv2 && edge_bevel > 0.0005 && !unlit) {
		float area2 = dot(cross(q0, q1), N_geom);
		if (abs(area2) > 1e-10) {
			float inv_a = 1.0 / area2;
			vec2 dc_dx = dFdx(v_crease);
			vec2 dc_dy = dFdy(v_crease);
			vec3 gu = q1perp * (dc_dx.x * inv_a) + q0perp * (dc_dy.x * inv_a);
			vec3 gv = q1perp * (dc_dx.y * inv_a) + q0perp * (dc_dy.y * inv_a);
			float lu = length(gu);
			float lv = length(gv);
			float px_m = sqrt(max(dot(q0, q0), dot(q1, q1)));
			float aa_fade = 1.0 - smoothstep(edge_bevel * 0.70, edge_bevel * 2.40, px_m);
			if (aa_fade > 0.001 && (lu + lv) > 1e-4) {
				vec3 tilt = vec3(0.0);
				if (lu > 1e-4) {
					float r_u = min(edge_bevel, 0.34 / lu);
					float d_u = max(0.0, 1.0 - abs(v_crease.x)) / lu;
					float w_u = smoothstep(r_u, 0.0, d_u);
					tilt += (gu / lu) * (sign(v_crease.x) * w_u * 0.72);
					edge_wear = max(edge_wear, w_u);
				}
				if (lv > 1e-4) {
					float r_v = min(edge_bevel, 0.34 / lv);
					float d_v = max(0.0, 1.0 - abs(v_crease.y)) / lv;
					float w_v = smoothstep(r_v, 0.0, d_v);
					tilt += (gv / lv) * (sign(v_crease.y) * w_v * 0.72);
					edge_wear = max(edge_wear, w_v);
				}
				edge_wear *= aa_fade;
				N_geom = normalize(N_geom + tilt * aa_fade);
				NORMAL = N_geom;
			}
		}
	}

	// Stage 5 M3 Planar Secant POM + 4-step self-occlusion (faded 14..24 m; gated by KratorLook k_surface.z)
	float pom_occ = 1.0;
	float eye_dist = length(VERTEX);
	float pom_fade = 1.0 - smoothstep(14.0, 24.0, eye_dist);
	float eff_pom = pom_depth * k_surface.z * pom_fade;
	if (eff_pom > 0.0001 && (use_nrc || has_rough) && !triplanar && alpha_test <= 0.0 && det > 0.0 && !unlit) {
		vec3 T_unit = normalize(T_vs * sc);
		vec3 B_unit = normalize(-B_vs * sc);
		vec3 V_vs = normalize(VIEW);
		vec3 v_ts = vec3(dot(V_vs, T_unit), dot(V_vs, B_unit), max(dot(V_vs, N_geom), 0.20));
		vec2 full_parallax = (v_ts.xy / v_ts.z) * eff_pom;
		vec2 d_uv = full_parallax / 10.0;
		vec2 cur_uv = uv, prev_uv = uv;
		float cur_l = 0.0, prev_l = 0.0;
		float cur_d = m3_pom_recess(cur_uv, dx_uv, dy_uv);
		float prev_d = cur_d;
		for (int s = 0; s < 10; s++) {
			if (cur_l >= cur_d) {
				break;
			}
			prev_uv = cur_uv;
			prev_d = cur_d;
			prev_l = cur_l;
			cur_uv -= d_uv;
			cur_l += 0.1;
			cur_d = m3_pom_recess(cur_uv, dx_uv, dy_uv);
		}
		// 2-step Secant root refinement between [prev_l, cur_l]
		float l0 = prev_l, l1 = cur_l;
		float f0 = prev_d - l0, f1 = cur_d - l1;
		float l_best = l1;
		for (int r = 0; r < 2; r++) {
			float denom = f1 - f0;
			if (abs(denom) < 1e-5) {
				break;
			}
			l_best = clamp(l1 - f1 * (l1 - l0) / denom, prev_l, cur_l);
			vec2 mid_uv = uv - full_parallax * l_best;
			float fm = m3_pom_recess(mid_uv, dx_uv, dy_uv) - l_best;
			if (fm > 0.0) {
				l0 = l_best;
				f0 = fm;
			} else {
				l1 = l_best;
				f1 = fm;
			}
		}
		uv -= full_parallax * l_best;

		// 4-step zenith/overhead tangent self-shadowing inside mortar & tile channels
		if (pom_shadow > 0.001 && l_best > 0.03) {
			vec3 up_vs = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
			vec3 l_ts = normalize(vec3(dot(up_vs, T_unit), dot(up_vs, B_unit), max(dot(up_vs, N_geom), 0.32)));
			vec2 sh_step = (l_ts.xy / l_ts.z) * eff_pom * 0.25;
			float sh_occ = 0.0;
			for (int k = 1; k <= 4; k++) {
				float fk = float(k) * 0.25;
				float ray_l = l_best * (1.0 - fk);
				float surf_d = m3_pom_recess(uv + sh_step * float(k), dx_uv, dy_uv);
				sh_occ = max(sh_occ, (ray_l - surf_d) * (1.15 - 0.2 * float(k)));
			}
			pom_occ = 1.0 - clamp(sh_occ * 1.6, 0.0, 0.72) * pom_shadow * pom_fade;
		}
	}

	float m = bu_mask(v_wp, bu_mix, bu_cell);
	vec4 a = has_albedo ? (triplanar ? tri_sample(albedo_tex, v_op, v_on, tri_per_m) : bu_tex(albedo_tex, uv, m)) : vec4(1.0);
	vec3 c = (has_albedo ? k_tex(a.rgb) * (triplanar ? tri_gain : 1.0) : vec3(1.0)) * colour * (tint ? COLOR.rgb : vec3(1.0));
	c *= bu_bright(v_wp, bu_macro, bu_cell);
	ALBEDO = unlit ? vec3(0.0) : k_albedo(c);
	EMISSION = unlit ? c : emission;

	vec3 n_ts = vec3(0.0, 0.0, 1.0);   // the tangent-space normal the maps give, and whether any did
	bool has_n = false;
	if (use_nrc) {
		vec4 nrc = mix(textureGrad(nrc_tex, uv, dx_uv, dy_uv), textureGrad(nrc_tex, uv + KM_OFF, dx_uv, dy_uv), m);
		float r_base = roughness_k * nrc.b;
		float tsz = float(max(textureSize(nrc_tex, 0).x, 1));
		ROUGHNESS = m1_rough_aa(r_base, dx_uv, dy_uv, tsz);
		AO = mix(1.0, nrc.a, cavity_k) * pom_occ;
		AO_LIGHT_AFFECT = 0.28;
		n_ts = m1_decode_normal(nrc.rg, normal_enc);
		n_ts.xy *= normal_scale;
		has_n = true;
	} else {
		if (has_rough) {
			float r_map = bu_tex(rough_tex, uv, m).g;
			ROUGHNESS = roughness_k * r_map;
			if (pom_occ < 0.999) {
				AO = pom_occ;
				AO_LIGHT_AFFECT = 0.28;
			}
		} else {
			ROUGHNESS = roughness_k;
		}
		if (has_normal) {
			n_ts = bu_normal(normal_tex, uv, m);
			n_ts.xy *= normal_scale;
			has_n = true;
		}
	}
	// detail at arm's length (M9): the class's detail normal over the map's, gone by six metres
	if (k_surface.x > 0.0 && detail_layer >= 0.0 && !triplanar) {
		n_ts = normalize(vec3(n_ts.xy + kd_detail(uv * detail_scale, detail_layer, length(VERTEX)) * k_surface.x, n_ts.z));
		has_n = true;
	}
	if (has_n) {
		if (mesh_tangents && k_surface.y > 0.5 && !triplanar) {
			// M10: the mesh's own tangent frame (the engine's path). BINORMAL runs against the uv's v (measured on 4.7.2:
			// it is minus the derivative frame's B), and flip_v turns the map's v over
			vec3 n_comb = TANGENT * n_ts.x + BINORMAL * (flip_v ? -n_ts.y : n_ts.y) + N_geom * n_ts.z;
			NORMAL = length(n_comb) > 1e-5 ? normalize(n_comb) : N_geom;
		} else {
			vec3 n_comb = T_vs * (n_ts.x * sc) - B_vs * (n_ts.y * sc) + N_geom * n_ts.z;
			NORMAL = length(n_comb) > 1e-5 ? normalize(n_comb) : N_geom;
		}
	}
	// the weathering stack (M7; lib/weather.gdshaderinc), on the colour and the roughness the maps gave. Off (k_weather.x
	// is 0) it returns at once, and the surface is as it was
	if (!unlit) {
		float r_w = ROUGHNESS;
		vec3 wn_safe = length(v_wn) > 1e-5 ? normalize(v_wn) : vec3(0.0, 1.0, 0.0);
		// textured moss and lichen, placed by the normal the maps gave (off while k_moss is 0)
		if (k_moss.x > 0.0 || k_moss.y > 0.0) {
			vec3 n_w = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
			kw_moss(v_wp, wn_safe, n_w, weather_k, c, r_w);
			NORMAL = normalize((VIEW_MATRIX * vec4(n_w, 0.0)).xyz);
		}
		kw_weather(v_wp, wn_safe, weather_k, c, r_w);
		float foot_h = v_form.x;
		if (kit_lot_polish > 0.001) {
			float lot_w = clamp(weather_k.x, 0.0, 1.0) * kit_lot_polish * (1.0 - metal * 0.85);
			if (lot_w > 0.01) {
				float hv = klib_lot_hash(v_lot_info.xy, 0.17) - 0.5;
				float hw = klib_lot_hash(v_lot_info.xy, 0.61) - 0.5;
				c *= 1.0 + hv * 0.11 * lot_w;
				c *= mix(vec3(1.0), vec3(1.0 + hw * 0.07, 1.0 + hw * 0.015, 1.0 - hw * 0.075), lot_w);
				r_w = clamp(r_w + hv * 0.05 * lot_w, 0.04, 1.0);
			}
			if (foot_h < 0.0 && v_lot_info.z >= -0.06) {
				foot_h = max(v_lot_info.z, 0.0);
				float steep_w = 1.0 - smoothstep(0.35, 0.72, abs(wn_safe.y));
				float plinth_ao = mix(1.0 - 0.16 * steep_w * kit_lot_polish, 1.0, smoothstep(0.0, 0.85, foot_h));
				AO *= plinth_ao;
				AO_LIGHT_AFFECT = max(AO_LIGHT_AFFECT, 0.26 * kit_lot_polish);
			}
			float soffit = smoothstep(0.25, 0.85, -wn_safe.y) * kit_lot_polish;
			if (soffit > 0.001) {
				AO *= 1.0 - 0.22 * soffit;
				AO_LIGHT_AFFECT = max(AO_LIGHT_AFFECT, 0.24 * soffit);
			}
		}
		kw_foot(foot_h, v_wp, wn_safe, weather_k, c, r_w);
		if (edge_wear > 0.001) {
			c *= 1.0 + 0.06 * edge_wear;
			r_w = clamp(r_w - 0.045 * edge_wear, 0.08, 1.0);
		}
		ALBEDO = k_albedo(max(c, vec3(0.0)));
		ROUGHNESS = clamp(r_w, 0.04, 1.0);
	}
	METALLIC = metal;
	SPECULAR = specular_k;
	// snow above the ground's snow line on roofs, sills and ledges (lib/ksnow)
	ALBEDO = mix(ALBEDO, KSNOW_COLOR, ksnow(v_wp, length(v_wn) > 1e-5 ? normalize(v_wn).y : 0.0, 0.92));
	k_specular = SPECULAR;
	k_sun_shade = klight_sun(v_wp);
	// the street lamps' glow (off by day and where no town has a lamp map)
	if (!unlit) {
		EMISSION += lamp_glow(v_wp, length(v_wn) > 1e-5 ? normalize(v_wn) : vec3(0.0, 1.0, 0.0), ALBEDO);
	}
#ifdef K_LIB_CUTOUT
	// the cut-out variant alone (library_cutout.gdshader): a shader that writes ALPHA at all leaves the opaque pass, and
	// with it the depth prepass and early depth rejection
	if (alpha_test > 0.0 && has_albedo) {
		ALPHA = a.a;
		ALPHA_SCISSOR_THRESHOLD = alpha_test;
		ALPHA_ANTIALIASING_EDGE = 0.2;
		ALPHA_TEXTURE_COORDINATE = uv * vec2(textureSize(albedo_tex, 0));
	} else {
		ALPHA = 1.0;
		ALPHA_SCISSOR_THRESHOLD = 0.0;
	}
#endif
}

// the engine's light written out (lib/klight), so the sun alone takes the clouds' shade (three: KHOOK atmos-cloudshade)
void light() {
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
}
