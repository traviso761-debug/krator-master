shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Photocatalytic White-Life-on-Black-Lava Ground Shader (`godot/shaders/leucoxene_ground.gdshader`)
//   station_mode == 0 (`upper-lee`): 5-age Throne basalt flow lobes (<30 yr fresh glassy pahoehoe/aa -> 4,500 yr weathered basalt)
//   station_mode == 1 (`heartland`): High-Ti `tibasalt` with white leucoxene-speckled vesicles, rust-red iron-eater seams & saltpeter hollows
//   station_mode == 2 (`cloud-edge`): Lower photocatalytic ecotone (+4,500 m bare UVA basalt -> <+4,495 m mossy kipuka loam)
// Reads baked 256x256 `collar_tail_tex` (R = bare bleached black H2O2 peroxide collar, G = fall-line green partner tail, B = saltpeter crust)
// and live dawn `hoar_k` frost crystal dusting. Strictly `0.0` EMISSION at all hours!

#include "res://shaders/kcolour.gdshaderinc"

uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

uniform bool has_collar_tail_tex = false;
uniform sampler2D collar_tail_tex : filter_linear, repeat_disable;
uniform vec4 collar_tail_box = vec4(-320.0, -320.0, 640.0, 640.0);

uniform float hoar_k : hint_range(0.0, 1.0) = 0.0;

// Slot 0: High-Ti weathered basalt (`rock.basalt.titanium`)
uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 1: Fresh vesicular / pahoehoe black basalt (`rock.basalt.vesicular`)
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 2: Scoria / cinders (`ground.scoria`)
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 3: Partner biocrust & teal cushion moss (`ground.biocrust.fog`)
uniform sampler2D s3_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 4: Saltpeter efflorescence & hoar rime (`ground.efflorescence`)
uniform sampler2D s4_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;

vec3 lx_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 lx_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 lx_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float lx_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(lx_hash22(i).x, lx_hash22(i + vec2(1.0, 0.0)).x, u.x),
		mix(lx_hash22(i + vec2(0.0, 1.0)).x, lx_hash22(i + vec2(1.0, 1.0)).x, u.x),
		u.y
	);
}

float lx_fbm(vec2 p, float salt) {
	return 0.65 * lx_vn(p, salt) + 0.35 * lx_vn(lx_rot37(p) * 2.13 + 3.4, salt + 7.0);
}

void lx_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 wp, vec2 dpdx_xz, vec2 dpdy_xz, vec3 dpdx_3, vec3 dpdy_3,
	float inv_tile, float blend_w, float cliff_k,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp.xz * inv_tile;
	float sc2 = inv_tile * 0.61;
	vec2 p_cliff = vec2((wp.x - wp.z) * 0.7071 + wp.y * 0.18, wp.y * 1.05 + (wp.x + wp.z) * 0.15);
	vec2 uv2 = mix(lx_rot37(wp.xz), p_cliff, cliff_k) * sc2 + vec2(0.31, 0.67);
	vec2 duv2_dx = mix(lx_rot37(dpdx_xz), vec2((dpdx_3.x - dpdx_3.z) * 0.7071 + dpdx_3.y * 0.18, dpdx_3.y * 1.05 + (dpdx_3.x + dpdx_3.z) * 0.15), cliff_k) * sc2;
	vec2 duv2_dy = mix(lx_rot37(dpdy_xz), vec2((dpdy_3.x - dpdy_3.z) * 0.7071 + dpdy_3.y * 0.18, dpdy_3.y * 1.05 + (dpdy_3.x + dpdy_3.z) * 0.15), cliff_k) * sc2;
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, duv2_dx, duv2_dy).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, duv2_dx, duv2_dy).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, duv2_dx, duv2_dy).r;
	float w = max(blend_w * 0.45, cliff_k * 0.92);
	out_a = mix(a1, a2, w);
	out_n = mix(n1, n2, w);
	out_r = mix(r1, r2, w);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn_mesh = lx_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = lx_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 0.0;
	if (has_nc_tex) {
		vec2 gf = (wp.xz - nc_box.xy) * nc_box.z;
		if (gf.x >= 0.0 && gf.y >= 0.0 && gf.x <= nc_dims.x - 1.0 && gf.y <= nc_dims.y - 1.0) {
			vec4 nc = textureLod(normal_cav_tex, (gf + vec2(0.5)) / nc_dims, 0.0);
			vec2 nxz = nc.xy * 2.0 - 1.0;
			wn = normalize(vec3(nxz.x, sqrt(max(1.0 - dot(nxz, nxz), 0.02)), nxz.y));
			cav = nc.z;
		}
	}

	vec3 vc = vec3(0.10, 0.10, 0.11);
	if (use_vc) {
		vc = COLOR.rgb;
	} else if (has_far_col_tex) {
		vec2 fuv = clamp(((wp.xz - far_col_box.xy) * far_col_box.z + vec2(0.5)) / max(far_col_box.w, 1.0), vec2(0.0), vec2(1.0));
		vc = k_tex(textureLod(far_col_tex, fuv, 0.0).rgb);
	}

	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_k = smoothstep(0.26, 0.56, slope);
	vec3 dpdx_3 = dFdx(wp);
	vec3 dpdy_3 = dFdy(wp);
	vec2 dpdx_xz = dpdx_3.xz;
	vec2 dpdy_xz = dpdy_3.xz;
	float macro_n = lx_fbm(wp.xz * 0.015, 3.0);
	float fine_n = lx_fbm(wp.xz * 0.16, 11.0);

	vec3 a_ti, a_ves, a_sco, a_moss, a_salt;
	vec2 n_ti, n_ves, n_sco, n_moss, n_salt;
	float r_ti, r_ves, r_sco, r_moss, r_salt;
	lx_sample_dual(s0_alb, s0_nrm, s0_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.24, macro_n, cliff_k, a_ti, n_ti, r_ti);
	lx_sample_dual(s1_alb, s1_nrm, s1_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.28, macro_n, cliff_k, a_ves, n_ves, r_ves);
	lx_sample_dual(s2_alb, s2_nrm, s2_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.30, macro_n, cliff_k, a_sco, n_sco, r_sco);
	lx_sample_dual(s3_alb, s3_nrm, s3_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.34, macro_n, cliff_k, a_moss, n_moss, r_moss);
	lx_sample_dual(s4_alb, s4_nrm, s4_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.36, macro_n, cliff_k, a_salt, n_salt, r_salt);

	vec3 alb = a_ti * vec3(0.30, 0.31, 0.34);
	vec2 nrm_xy = n_ti;
	float rgh = clamp(mix(r_ti, 0.87, 0.55), 0.78, 0.95);

	if (station_mode == 0) {
		// Upper Lee: 5 basalt flow lobes across `xw`
		float wob = 14.0 * sin(wp.z * 0.017 + 0.6) + 7.0 * cos(wp.z * 0.041);
		float xw = wp.x + wob;
		float young_k = 1.0 - smoothstep(-172.0, -162.0, xw);
		float dec_k = smoothstep(-170.0, -160.0, xw) * (1.0 - smoothstep(-66.0, -56.0, xw));
		float old_k = smoothstep(160.0, 174.0, xw);
		vec3 fresh_black = a_ves * vec3(0.14, 0.145, 0.158);
		vec3 mid_basalt = mix(a_ves * vec3(0.22, 0.225, 0.24), a_sco * vec3(0.28, 0.27, 0.26), 0.35 + 0.35 * macro_n);
		vec3 anc_basalt = mix(a_ti * vec3(0.34, 0.35, 0.37), a_moss * vec3(0.28, 0.42, 0.30), 0.28 * old_k * (1.0 - cliff_k));
		alb = mix(mid_basalt, fresh_black, young_k + 0.55 * dec_k);
		alb = mix(alb, anc_basalt, old_k);
		nrm_xy = mix(mix(n_sco, n_ves, young_k + 0.5 * dec_k), n_ti, old_k);
		// Natural saltpeter hollow on 4,500-yr flow (`z > 72`)
		float sh = smoothstep(72.0, 132.0, wp.z) * smoothstep(182.0, 212.0, xw) * (1.0 - smoothstep(275.0, 308.0, xw)) * (1.0 - cliff_k);
		alb = mix(alb, a_salt * vec3(1.05, 1.06, 1.08), sh * 0.86);
		nrm_xy = mix(nrm_xy, n_salt, sh * 0.75);
	} else if (station_mode == 1) {
		// Heartland: Godthrone titanium basalt speckled with fine sub-decimetre white leucoxene vesicle rims + rust-red iron-eater fracture seams!
		float ti_grain = smoothstep(0.42, 0.72, dot(a_ti, vec3(0.333)) * 2.15);
		float speckle = ti_grain * smoothstep(0.46, 0.80, lx_fbm(lx_rot37(wp.xz * 13.5), 19.0)) * (0.45 + 0.55 * macro_n);
		float iron_seam = smoothstep(0.76, 0.94, 1.0 - abs(sin(wp.x * 0.038 + wp.z * 0.024 + 2.4 * macro_n))) * (1.0 - cliff_k * 0.4);
		alb = mix(a_ti * vec3(0.28, 0.29, 0.32), a_ves * vec3(0.24, 0.24, 0.26), 0.35 * cliff_k);
		alb = mix(alb, vec3(0.72, 0.75, 0.80), speckle * 0.32);
		alb = mix(alb, a_sco * vec3(0.68, 0.22, 0.14), iron_seam * 0.76);
		// Vertex colour white lift in saltpeter scrape hollows
		float hollow_white = smoothstep(0.45, 0.78, dot(vc, vec3(0.333)));
		alb = mix(alb, a_salt * vec3(1.08, 1.09, 1.11), hollow_white * 0.88);
		nrm_xy = mix(n_ti, n_salt, hollow_white * 0.75);
	} else {
		// Cloud-Edge: bare black basalt above +4,500 m -> damp mossy kipuka loam below +4,495 m
		float kipuka_k = smoothstep(4501.0, 4464.0, wp.y) * (1.0 - cliff_k * 0.75);
		vec3 high_basalt = mix(a_ves * vec3(0.21, 0.22, 0.24), a_ti * vec3(0.30, 0.31, 0.33), 0.45);
		vec3 cloud_moss = mix(a_moss * vec3(0.34, 0.56, 0.34), a_sco * vec3(0.32, 0.28, 0.22), 0.28 * fine_n);
		alb = mix(high_basalt, cloud_moss, kipuka_k);
		nrm_xy = mix(n_ves, n_moss, kipuka_k);
	}

	// Baked Dish H2O2 Peroxide Collars (R), Fall-Line Green Partner Tails (G) & Tail-End Saltpeter Blooms (B)
	if (has_collar_tail_tex) {
		vec2 cuv = (wp.xz - collar_tail_box.xy) / max(collar_tail_box.zw, vec2(1.0));
		if (cuv.x >= 0.0 && cuv.y >= 0.0 && cuv.x <= 1.0 && cuv.y <= 1.0) {
			vec4 ct = textureLod(collar_tail_tex, cuv, 0.0);
			float collar_r = ct.r;
			float tail_g = ct.g * (1.0 - collar_r);
			float salt_b = ct.b * (1.0 - collar_r);
			// Green partner tail: native teal cushion biocrust near dish grading into golden-emerald grass strip
			vec3 partner_col = mix(a_moss * vec3(0.24, 0.58, 0.48), a_moss * vec3(0.42, 0.62, 0.28), clamp(fine_n * 1.2, 0.0, 1.0));
			alb = mix(alb, partner_col, clamp(tail_g * 0.88, 0.0, 0.92));
			nrm_xy = mix(nrm_xy, n_moss, clamp(tail_g * 0.75, 0.0, 0.85));
			// Tail-end accumulated saltpeter crust
			alb = mix(alb, a_salt * vec3(1.06, 1.07, 1.10), clamp(salt_b * 0.86, 0.0, 0.90));
			// 30-90 cm sterile H2O2 peroxide collar: scoured bare oxidised black basalt (`0` vegetation!)
			vec3 sterile_black = a_ves * vec3(0.11, 0.112, 0.122);
			alb = mix(alb, sterile_black, clamp(collar_r * 0.95, 0.0, 0.96));
			rgh = mix(rgh, 0.89, clamp(collar_r, 0.0, 1.0));
		}
	}

	// Dawn hoar-frost rime (`05:00..07:45`)
	if (hoar_k > 0.01) {
		float frost_mask = hoar_k * (1.0 - cliff_k * 0.65) * smoothstep(0.28, 0.74, 0.55 * fine_n + 0.45 * macro_n);
		alb = mix(alb, mix(a_salt, vec3(0.88, 0.92, 0.97), 0.55), frost_mask * 0.72);
		rgh = mix(rgh, 0.80, frost_mask * 0.5);
	}

	alb *= mix(1.0, 0.72, clamp(cav * 0.85, 0.0, 1.0));

	vec3 t_world = lx_safe_n(vec3(1.0, 0.0, 0.0) - wn * wn.x, vec3(1.0, 0.0, 0.0));
	vec3 b_world = lx_safe_n(cross(wn, t_world), vec3(0.0, 0.0, 1.0));
	vec3 n_world = normalize(wn + (t_world * nrm_xy.x + b_world * nrm_xy.y) * 0.52);

	ALBEDO = clamp(alb, vec3(0.01), vec3(0.96));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);
	ROUGHNESS = clamp(rgh, 0.78, 0.96);
	METALLIC = 0.0;
	SPECULAR = 0.16;
	EMISSION = vec3(0.0);
}
