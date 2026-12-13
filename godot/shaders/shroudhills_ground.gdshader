shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Shrouded Hills (*Shruda-Khiltae*) 1K-PBR Cloud-Rainforest, Ironstone-Coal Ravine & Cloak-Tor Ground Shader
// (`godot/shaders/shroudhills_ground.gdshader`)
//   station_mode == 0 (`cove`):     Black-shingle cobble mouth, granite headlands, mossy cloud-forest bluffs
//   station_mode == 1 (`canopy`):   `shroudhills-ironcoal` rust-banded ironstone & black `coal=219` ravine seams + dressed granite safe trail
//   station_mode == 2 (`cloaktor`): `shroudhills-granite` pale storm-washed granite dome (`y > 128 m`) marbled in scarlet/saffron lithophyte cloaks
// Strictly `0.0` EMISSION at all hours; matte surfaces (`ROUGHNESS >= 0.76..0.94`).

#include "res://shaders/kcolour.gdshaderinc"

uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2304.0, -2304.0, 0.03125, 145.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-340.0, -340.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(341.0, 341.0);

// s0: Humid mossy cloud-forest floor (`ground.cloudforest.litter`)
uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s1: Pale storm-washed granite & quartz tor (`rock.granite.tor`)
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s2: Rust-banded ironstone caprock (`rock.ironstone.banded`)
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s3: Jet-black `coal = 219` coal seam & dark cobble shingle (`rock.coal`)
uniform sampler2D s3_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s4: Dressed granite safe-trail flagstones & mossy carpet (`paving.flagstone`)
uniform sampler2D s4_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_vc;

vec3 sh_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 sh_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 sh_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float sh_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(sh_hash22(i).x, sh_hash22(i + vec2(1.0, 0.0)).x, u.x),
		mix(sh_hash22(i + vec2(0.0, 1.0)).x, sh_hash22(i + vec2(1.0, 1.0)).x, u.x),
		u.y
	);
}

float sh_fbm(vec2 p, float salt) {
	return 0.65 * sh_vn(p, salt) + 0.35 * sh_vn(sh_rot37(p) * 2.13 + 3.4, salt + 7.0);
}

void sh_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 wp, vec2 dpdx_xz, vec2 dpdy_xz, vec3 dpdx_3, vec3 dpdy_3,
	float inv_tile, float blend_w, float cliff_k,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp.xz * inv_tile;
	float sc2 = inv_tile * 0.61;
	vec2 p_cliff = vec2((wp.x - wp.z) * 0.7071 + wp.y * 0.15, wp.y * 1.05 + (wp.x + wp.z) * 0.14);
	vec2 uv2 = mix(sh_rot37(wp.xz), p_cliff, cliff_k) * sc2 + vec2(0.27, 0.73);
	vec2 duv2_dx = mix(sh_rot37(dpdx_xz), vec2((dpdx_3.x - dpdx_3.z) * 0.7071 + dpdx_3.y * 0.15, dpdx_3.y * 1.05 + (dpdx_3.x + dpdx_3.z) * 0.14), cliff_k) * sc2;
	vec2 duv2_dy = mix(sh_rot37(dpdy_xz), vec2((dpdy_3.x - dpdy_3.z) * 0.7071 + dpdy_3.y * 0.15, dpdy_3.y * 1.05 + (dpdy_3.x + dpdy_3.z) * 0.14), cliff_k) * sc2;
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
	v_wn_mesh = sh_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
	v_vc = COLOR.rgb;
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = sh_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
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

	vec3 vc = v_vc;
	if (!use_vc && has_far_col_tex) {
		vec2 fuv = (wp.xz - far_col_box.xy) * far_col_box.z / max(far_col_box.w - 1.0, 1.0);
		vc = textureLod(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0)), 0.0).rgb;
	}

	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_k = smoothstep(0.22, 0.54, slope);
	vec3 dpdx_3 = dFdx(wp);
	vec3 dpdy_3 = dFdy(wp);
	vec2 dpdx_xz = dpdx_3.xz;
	vec2 dpdy_xz = dpdy_3.xz;
	float macro_n = sh_fbm(wp.xz * 0.017, 13.0);
	float fine_n = sh_fbm(wp.xz * 0.14, 31.0);

	vec3 a_for, a_grn, a_irn, a_coa, a_flg;
	vec2 n_for, n_grn, n_irn, n_coa, n_flg;
	float r_for, r_grn, r_irn, r_coa, r_flg;
	sh_sample_dual(s0_alb, s0_nrm, s0_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.24, macro_n, cliff_k, a_for, n_for, r_for);
	sh_sample_dual(s1_alb, s1_nrm, s1_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.18, macro_n, cliff_k, a_grn, n_grn, r_grn);
	sh_sample_dual(s2_alb, s2_nrm, s2_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.22, macro_n, cliff_k, a_irn, n_irn, r_irn);
	sh_sample_dual(s3_alb, s3_nrm, s3_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.28, macro_n, cliff_k, a_coa, n_coa, r_coa);
	sh_sample_dual(s4_alb, s4_nrm, s4_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.34, macro_n, cliff_k, a_flg, n_flg, r_flg);

	// Mossy humid cloud-rainforest floor base
	vec3 forest_floor = mix(a_for * vec3(0.28, 0.36, 0.22), a_for * vec3(0.20, 0.42, 0.22), 0.45 + 0.4 * macro_n);
	vec3 alb = forest_floor;
	vec2 nrm_xy = n_for;
	float rgh = 0.89;

	// Detect dressed granite safe footpath (`vc` pale neutral grey on flat bench) & dark cobble stream/cove beds
	float is_grey_flag = smoothstep(0.46, 0.56, min(vc.r, min(vc.g, vc.b))) * (1.0 - smoothstep(0.03, 0.08, abs(vc.r - vc.g))) * (1.0 - cliff_k);
	float is_dark_cobble = (1.0 - smoothstep(0.22, 0.34, max(vc.r, max(vc.g, vc.b)))) * (1.0 - cliff_k);

	if (station_mode == 1) {
		// `canopy`: `shroudhills-ironcoal` rust-banded ironstone caprock over jet-black `coal = 219` coal seams!
		float strat_y = wp.y - 0.0165 * wp.z + 2.4 * macro_n + 0.7 * fine_n;
		float bed_ph = fract(strat_y / 7.5);
		float coal_seam = smoothstep(0.10, 0.16, bed_ph) * (1.0 - smoothstep(0.32, 0.38, bed_ph));
		vec3 ironcoal_wall = mix(a_irn * vec3(0.56, 0.38, 0.24), a_coa * vec3(0.08, 0.085, 0.095), coal_seam * 0.92);
		alb = mix(forest_floor, ironcoal_wall, cliff_k * 0.90);
		nrm_xy = mix(n_for, mix(n_irn, n_coa, coal_seam), cliff_k * 0.90);
		rgh = mix(0.89, 0.80, cliff_k * coal_seam);
	} else if (station_mode == 2) {
		// `cloaktor`: treeless storm-washed pale `shroudhills-granite` dome (`y > 118..146 m`) draped in scarlet/saffron lithophyte cloaks!
		float tor_k = smoothstep(118.0, 146.0, wp.y);
		float quartz_rib = smoothstep(0.76, 0.92, 1.0 - abs(sin((wp.x * 0.07 - wp.z * 0.05) + 2.5 * macro_n)));
		vec3 pale_granite = mix(a_grn * vec3(0.74, 0.73, 0.70), a_grn * vec3(0.88, 0.87, 0.85), quartz_rib * 0.65);
		// FBM-banded scarlet (`shroud_cloak_bromeliad`) & saffron (`saffroncloak`) lithophyte tapestries across un-paved dome flanks
		float d_summit = length(wp.xz);
		float d_tarn = length((wp.xz - vec2(58.0, 18.0)) / vec2(15.2, 12.2));
		float cloak_noise = sh_fbm(wp.xz * 0.028 + vec2(2.1, -1.4), 47.0);
		float cloak_mask = smoothstep(0.38, 0.58, cloak_noise) * tor_k * (1.0 - cliff_k * 0.45) * smoothstep(9.5, 13.5, d_summit) * smoothstep(1.02, 1.22, d_tarn) * (1.0 - is_grey_flag);
		float grain = clamp(0.62 + 0.68 * a_grn.r, 0.45, 1.25);
		vec3 cloak_col = mix(vec3(0.44, 0.032, 0.020), vec3(0.58, 0.25, 0.022), smoothstep(0.48, 0.74, cloak_noise)) * grain;
		vec3 dome_surf = mix(pale_granite, cloak_col, cloak_mask * 0.90);
		alb = mix(mix(forest_floor, pale_granite, cliff_k * 0.88), dome_surf, tor_k);
		nrm_xy = mix(n_for, n_grn, max(tor_k, cliff_k));
		rgh = mix(0.88, 0.82, tor_k);
	} else {
		// `cove` (0): granite headlands + ironstone ravine bluffs + black-shingle cobble mouth
		vec3 headland_rock = mix(a_grn * vec3(0.62, 0.61, 0.59), a_irn * vec3(0.50, 0.36, 0.25), 0.35 * macro_n);
		alb = mix(forest_floor, headland_rock, cliff_k * 0.88);
		nrm_xy = mix(n_for, n_grn, cliff_k * 0.88);
		float tidal_k = 1.0 - smoothstep(-0.2, 1.8, wp.y);
		alb = mix(alb, a_coa * vec3(0.20, 0.21, 0.23), tidal_k * 0.82);
		rgh = mix(rgh, 0.78, tidal_k * 0.65);
	}

	// Safe Smudge-Myrtle dressed-granite footpath & black-shingle stream/beach cobbles
	if (station_mode != 2 || wp.y < 135.0) {
		alb = mix(alb, a_flg * vec3(0.66, 0.66, 0.68), is_grey_flag * 0.84);
		nrm_xy = mix(nrm_xy, n_flg, is_grey_flag * 0.80);
	}
	alb = mix(alb, a_coa * vec3(0.18, 0.19, 0.21), is_dark_cobble * 0.82);

	alb *= mix(1.0, 0.70, clamp(cav * 0.85, 0.0, 1.0));

	vec3 t_world = sh_safe_n(vec3(1.0, 0.0, 0.0) - wn * wn.x, vec3(1.0, 0.0, 0.0));
	vec3 b_world = sh_safe_n(cross(wn, t_world), vec3(0.0, 0.0, 1.0));
	vec3 n_world = normalize(wn + (t_world * nrm_xy.x + b_world * nrm_xy.y) * 0.52);

	ALBEDO = clamp(alb, vec3(0.015), vec3(0.92));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);
	ROUGHNESS = clamp(rgh, 0.76, 0.94);
	METALLIC = 0.0;
	SPECULAR = 0.16;
}
