shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Springhollows (Sikwingi-Khaloyi) Cherty-Dolomite, Purple-Red St. Francois Rhyolite Porphyry,
// Saffron Terrace Loam, Artesian Spring Sphagnum & 412-Year Caliche Bleach-Scar Ground & Cliff Shader
// (`godot/shaders/springhollows_ground.gdshader`)
//   station_mode == 0 (`spring`):         95 m tiered cream cherty-dolomite palisade, emerald spring moss & E porphyry riffle dike
//   station_mode == 1 (`shutin`):         Strike-aligned purple-red rhyolite porphyry shut-in gorge, wet splash margins & W dolomite benches
//   station_mode == 2 (`fenestre`):       Chinkapin-oak cherty-dolomite plateau, E red-porphyry vein & -26 m MVT limestone/onyx cavern
//   station_mode == 3 (`glade`):          Red-porphyry & white-chert pine glade, saffron terraces, onyx kipuka & bone-white Bleach-Scar
//   station_mode == 4 (`porphyryrelict`): +2,570 m purple-red porphyry Carnelian sky-island dome above dolomite oak hollows
// Strictly `0.0` EMISSION on ground/rock at all hours; matte soil/dolomite (`ROUGHNESS >= 0.80`), wet porphyry splash `0.56..0.78`.

#include "res://shaders/kcolour.gdshaderinc"

uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2304.0, -2304.0, 0.03125, 145.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-360.0, -360.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(361.0, 361.0);

// s0: Cream cherty-dolomite (`rock.limestone.karst`)
uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s1: Purple-red St. Francois rhyolite porphyry (`rock.megabreccia.polished`)
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s2: White-chert gravel & dry-stone terrace loam (`ground.gravel042`)
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s3: Artesian spring sphagnum moss & oak-cypress forest turf (`ground.sphagnum`)
uniform sampler2D s3_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s4: 412-year Ancient defoliant Bleach-Scar caliche travertine hardpan (`ground.travertine.white`)
uniform sampler2D s4_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_vc;

vec3 sp_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 sp_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 sp_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float sp_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(sp_hash22(i).x, sp_hash22(i + vec2(1.0, 0.0)).x, u.x),
		mix(sp_hash22(i + vec2(0.0, 1.0)).x, sp_hash22(i + vec2(1.0, 1.0)).x, u.x),
		u.y
	);
}

float sp_fbm(vec2 p, float salt) {
	return 0.65 * sp_vn(p, salt) + 0.35 * sp_vn(sp_rot37(p) * 2.13 + 3.4, salt + 7.0);
}

void sp_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 wp, vec2 dpdx_xz, vec2 dpdy_xz, vec3 dpdx_3, vec3 dpdy_3,
	float inv_tile, float blend_w, float cliff_k,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp.xz * inv_tile;
	float sc2 = inv_tile * 0.59;
	vec2 p_cliff = vec2((wp.x - wp.z) * 0.7071 + wp.y * 0.15, wp.y * 1.05 + (wp.x + wp.z) * 0.14);
	vec2 uv2 = mix(sp_rot37(wp.xz), p_cliff, cliff_k) * sc2 + vec2(0.29, 0.69);
	vec2 duv2_dx = mix(sp_rot37(dpdx_xz), vec2((dpdx_3.x - dpdx_3.z) * 0.7071 + dpdx_3.y * 0.15, dpdx_3.y * 1.05 + (dpdx_3.x + dpdx_3.z) * 0.14), cliff_k) * sc2;
	vec2 duv2_dy = mix(sp_rot37(dpdy_xz), vec2((dpdy_3.x - dpdy_3.z) * 0.7071 + dpdy_3.y * 0.15, dpdy_3.y * 1.05 + (dpdy_3.x + dpdy_3.z) * 0.14), cliff_k) * sc2;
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

float sp_dike_mask(vec2 xz, vec2 center, float strike, float hw, float wob) {
	vec2 d = xz - center;
	float perp = -d.x * sin(strike) + d.y * cos(strike) + wob;
	return 1.0 - smoothstep(-8.0, 12.0, abs(perp) - hw);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn_mesh = sp_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
	v_vc = COLOR.rgb;
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = sp_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 0.0;
	// Only sample heightfield `normal_cav_tex` on actual terrain (custom 3D roof caps set `use_vc = false` without far_col_tex!)
	if (has_nc_tex && use_vc) {
		vec2 gf = (wp.xz - nc_box.xy) * nc_box.z;
		if (gf.x >= 0.0 && gf.y >= 0.0 && gf.x <= nc_dims.x - 1.0 && gf.y <= nc_dims.y - 1.0) {
			vec4 nc = textureLod(normal_cav_tex, (gf + vec2(0.5)) / nc_dims, 0.0);
			vec2 nxz = nc.xy * 2.0 - 1.0;
			wn = normalize(vec3(nxz.x, sqrt(max(1.0 - dot(nxz, nxz), 0.02)), nxz.y));
			cav = nc.z;
		}
	}

	vec3 vc = v_vc;
	if (!use_vc && has_far_col_tex) {
		vec2 fuv = (wp.xz - far_col_box.xy) * far_col_box.z / max(far_col_box.w - 1.0, 1.0);
		vc = textureLod(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0)), 0.0).rgb;
	}

	float slope = 1.0 - abs(clamp(wn.y, -1.0, 1.0));
	float overhang = smoothstep(0.0, -0.35, wn.y);
	float cliff_k = max(smoothstep(0.18, 0.50, slope), overhang);

	vec3 dpdx_3 = dFdx(wp);
	vec3 dpdy_3 = dFdy(wp);
	vec2 dpdx_xz = dpdx_3.xz;
	vec2 dpdy_xz = dpdy_3.xz;
	float macro_n = sp_fbm(wp.xz * 0.015, 17.0);
	float fine_n = sp_fbm(wp.xz * 0.12, 41.0);
	float dike_wob = (sp_fbm(wp.xz * 0.008, 74.0) - 0.5) * 7.5;

	vec3 a_dol, a_por, a_cht, a_mos, a_blc;
	vec2 n_dol, n_por, n_cht, n_mos, n_blc;
	float r_dol, r_por, r_cht, r_mos, r_blc;
	sp_sample_dual(s0_alb, s0_nrm, s0_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.18, macro_n, cliff_k, a_dol, n_dol, r_dol);
	sp_sample_dual(s1_alb, s1_nrm, s1_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.22, macro_n, cliff_k, a_por, n_por, r_por);
	sp_sample_dual(s2_alb, s2_nrm, s2_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.28, macro_n, cliff_k, a_cht, n_cht, r_cht);
	sp_sample_dual(s3_alb, s3_nrm, s3_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.30, macro_n, cliff_k, a_mos, n_mos, r_mos);
	sp_sample_dual(s4_alb, s4_nrm, s4_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.24, macro_n, cliff_k, a_blc, n_blc, r_blc);

	// 1. Cream cherty-dolomite (`carbonate-shelf`) with crisp horizontal white-chert nodule seams!
	float bed_ph = fract((wp.y + 1.4 * macro_n + 0.35 * fine_n) / 3.4);
	float chert_band = smoothstep(0.14, 0.22, bed_ph) * (1.0 - smoothstep(0.32, 0.40, bed_ph));
	vec3 dolomite_rock = mix(a_dol * vec3(0.84, 0.80, 0.71), a_cht * vec3(0.92, 0.90, 0.85), chert_band * 0.72);
	// Warm honey-cream cave-onyx flowstone tint below y < -2.5 m inside subterranean karst halls
	float sub_cave = 1.0 - smoothstep(-6.0, -1.2, wp.y);
	vec3 cave_onyx = mix(a_dol * vec3(0.78, 0.68, 0.52), a_blc * vec3(0.88, 0.80, 0.64), 0.5 + 0.5 * sin(wp.y * 1.35 + fine_n * 2.4));

	// 2. St. Francois purple-red rhyolite porphyry (`#7c3c46` matrix speckled with pink feldspar phenocrysts)
	float pheno = smoothstep(0.68, 0.86, fine_n);
	vec3 porphyry_rock = mix(a_por * vec3(0.49, 0.22, 0.27), a_cht * vec3(0.76, 0.54, 0.56), pheno * 0.38);

	// 3. Ozark oak-cypress mossy forest turf & chert-gravel glade floor
	vec3 oak_turf = mix(a_mos * vec3(0.24, 0.41, 0.21), a_cht * vec3(0.42, 0.45, 0.28), 0.36 + 0.34 * macro_n);
	vec3 chert_glade = mix(a_cht * vec3(0.74, 0.71, 0.62), oak_turf, 0.45 + 0.25 * macro_n);

	float porph_k = 0.0;
	if (station_mode == 0) {
		porph_k = sp_dike_mask(wp.xz, vec2(195.0, 18.0), 1.12, 26.0, dike_wob);
	} else if (station_mode == 1) {
		porph_k = sp_dike_mask(wp.xz, vec2(0.0, 0.0), 1.18, 64.0, dike_wob);
	} else if (station_mode == 2) {
		porph_k = sp_dike_mask(wp.xz, vec2(54.0, 8.0), 0.46, 28.0, dike_wob);
	} else if (station_mode == 3) {
		porph_k = sp_dike_mask(wp.xz, vec2(68.0, -42.0), 0.54, 48.0, dike_wob) * (1.0 - smoothstep(60.0, 260.0, length(wp.xz - vec2(68.0, -42.0))));
	} else {
		porph_k = sp_dike_mask(wp.xz, vec2(12.0, 8.0), 0.62, 66.0, dike_wob);
	}

	vec3 host_rock = mix(dolomite_rock, porphyry_rock, porph_k);
	vec3 host_soil = mix(oak_turf, mix(porphyry_rock, chert_glade, 0.42), porph_k * 0.80);
	float rock_expose = clamp(cliff_k + porph_k * smoothstep(0.28, 0.68, macro_n) * 0.55, 0.0, 1.0);

	vec3 alb = mix(host_soil, host_rock, rock_expose);
	vec2 nrm_xy = mix(mix(n_mos, n_cht, 0.4), mix(n_dol, n_por, porph_k), rock_expose);
	float rgh = mix(0.88, mix(0.83, 0.79, porph_k), rock_expose);

	if (station_mode == 0) {
		// `spring`: Damp emerald sphagnum & chert cobble shoals along the +0.14..-2.8 m cypress run
		float spring_shoal = (1.0 - smoothstep(0.2, 2.8, wp.y)) * smoothstep(-86.0, -20.0, wp.x);
		vec3 shoal_col = mix(a_cht * vec3(0.58, 0.58, 0.52), a_mos * vec3(0.18, 0.44, 0.28), 0.55 + 0.3 * fine_n);
		alb = mix(alb, shoal_col, spring_shoal * (1.0 - cliff_k) * 0.78);
		alb = mix(alb, cave_onyx, sub_cave * (1.0 - smoothstep(-195.0, -82.0, -wp.x - 270.0)) * (1.0 - smoothstep(-94.0, -76.0, wp.x)) * 0.85);
	} else if (station_mode == 1) {
		// `shutin`: Wet water-polished purple-red porphyry splash walls inside the 18 m whitewater chute (`|z| < 22, |x| < 78`)!
		float chute_splash = porph_k * (1.0 - smoothstep(10.0, 24.0, abs(wp.z))) * (1.0 - smoothstep(-2.0, 9.5, wp.y));
		alb = mix(alb, porphyry_rock * 0.72, chute_splash * 0.65);
		rgh = mix(rgh, 0.58, chute_splash * 0.75);
	} else if (station_mode == 2) {
		// `fenestre`: Subterranean -26 m MVT limestone/onyx & purple-red porphyry-vein cathedral walls + Sr/Zn blue-grey galena gossan!
		vec3 mvt_wall = mix(cave_onyx, porphyry_rock, porph_k * 0.85);
		float galena_vein = porph_k * smoothstep(0.80, 0.94, 1.0 - abs(sin(wp.x * 0.19 + wp.y * 0.24 + 2.4 * macro_n)));
		mvt_wall = mix(mvt_wall, a_por * vec3(0.42, 0.46, 0.53), galena_vein * 0.75);
		alb = mix(alb, mvt_wall, sub_cave * 0.92);
		nrm_xy = mix(nrm_xy, mix(n_dol, n_por, porph_k), sub_cave);
		rgh = mix(rgh, 0.76, sub_cave * 0.65);
	} else if (station_mode == 3) {
		// `glade`: Geometric 412-year Ancient defoliant caliche Bleach-Scar `(-148, 112, ang=-0.52, hw=58, hl=220)` + saffron terraces + onyx kipuka!
		vec2 d_sc = wp.xz - vec2(-148.0, 112.0);
		float ca = cos(-0.52), sa = sin(-0.52);
		float along = d_sc.x * ca + d_sc.y * sa;
		float perp = -d_sc.x * sa + d_sc.y * ca;
		float scar_k = (1.0 - smoothstep(58.0 * 0.58, 58.0 * 1.04, abs(perp))) * (1.0 - smoothstep(220.0 * 0.78, 220.0 * 1.08, abs(along)));
		float front_k = (1.0 - smoothstep(0.0, 18.0, abs(abs(perp) - 51.0))) * (1.0 - smoothstep(180.0, 245.0, abs(along)));
		vec3 caliche = mix(a_blc * vec3(0.84, 0.82, 0.76), a_cht * vec3(0.76, 0.74, 0.68), 0.35 * fine_n);
		alb = mix(alb, caliche, scar_k * 0.92);
		alb = mix(alb, mix(porphyry_rock, oak_turf, 0.45), front_k * 0.55);
		alb = mix(alb, cave_onyx, sub_cave * 0.90);
		nrm_xy = mix(nrm_xy, n_blc, scar_k * 0.85);
		rgh = mix(rgh, 0.85, scar_k);
	} else if (station_mode == 4) {
		// `porphyryrelict`: Ruby-crimson Carnelian *Erythrophyll* chitin-crust biofilm tint over high purple-red porphyry crown (`wp.y > 15.5 m`)!
		float carn_crown = porph_k * smoothstep(14.5, 22.0, wp.y) * (1.0 - cliff_k * 0.55);
		vec3 carn_crust = mix(porphyry_rock, a_por * vec3(0.62, 0.16, 0.22), 0.45 + 0.35 * macro_n);
		alb = mix(alb, carn_crust, carn_crown * 0.76);
	}

	// Terraced dry-stone saffron/whorl-olive loam tint from baked vertex colour (`vc.r > vc.g * 0.92` on non-porphyry benches)
	float terr_hint = smoothstep(0.32, 0.48, vc.r) * (1.0 - porph_k) * (1.0 - cliff_k) * (1.0 - sub_cave);
	if (station_mode != 3 || wp.x > -60.0) {
		alb = mix(alb, mix(alb, a_cht * vec3(0.50, 0.43, 0.29), 0.42), terr_hint * 0.55);
	}

	alb *= mix(1.0, 0.78, clamp(cav * 0.85, 0.0, 0.55));

	vec3 t_world = normalize(vec3(1.0, 0.0, 0.0) - wn * wn.x);
	vec3 b_world = cross(wn, t_world);
	vec3 bumped_w = normalize(wn + (t_world * nrm_xy.x + b_world * nrm_xy.y) * 0.40);

	ALBEDO = clamp(alb, vec3(0.015), vec3(0.95));
	NORMAL = normalize((VIEW_MATRIX * vec4(bumped_w, 0.0)).xyz);
	ROUGHNESS = clamp(rgh + (r_dol - 0.5) * 0.07, 0.56, 0.95);
	METALLIC = 0.0;
	SPECULAR = 0.16;
	EMISSION = vec3(0.0);
}
