shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Double Delta Dual-Lobe Sedimentary, Glauconite-Amber Scour, Ria Carbonate Bluff & Serpentinite Fault-Lip Ground Shader
// (`godot/shaders/doubledelta_ground.gdshader`)
//   station_mode == 0 (`bioherm`): Golden calcareous Riwa-Wata silt flats, spicule sponge bioherm hummocks, shell levees & peat rafts
//   station_mode == 1 (`bitumen`): Slate-blue Mere-Upe glauconitic clay scours, black `coal=228` lignite ledges, asphalt collars & peat
//   station_mode == 2 (`throat`):  Delta silt convergence -> `0 m` oyster limestone notch -> `+41.3 m` slipway -> `>= +68 m` loess Ria bluff
//   station_mode == 3 (`bar`):     Sun-bleached Sea-Byssus shell-and-cobble surf-bars & tidal silt-plume flats
//   station_mode == 4 (`lip`):     Sharp NNE fault contact: West waxy dark-green serpentinite & brick-red `Ni=180` laterite vs East silt spit
// Tracks `water_offset_m` (`0.0 m` calm, `-2.2 m` pre-bore drawdown, `+4.2 m` Ghost-Tsunami bore surge).
// Strictly `0.0` EMISSION at all hours; matte sedimentary surfaces (`ROUGHNESS >= 0.74..0.94`, asphalt rims `0.58`).

#include "res://shaders/kcolour.gdshaderinc"

uniform int station_mode = 0;
uniform float water_offset_m = 0.0;
uniform float trimline_m = 38.0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2304.0, -2304.0, 0.03125, 145.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-360.0, -360.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(361.0, 361.0);

// s0: Golden Riwa-Wata silt, spicule bioherm & shell-lag chenier (`ground.damp_beach_sand`)
uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s1: Northern Mere-Upe slate-blue glauconitic clay scour & mire (`rock.marl.blue`)
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s2: Compaction-faulted fibrous peat, floating peat rafts & black lignite (`ground.peat.black`)
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s3: Ria Sound bedded carbonate limestone cliff (`rock.limestone.karst`)
uniform sampler2D s3_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s4: Western Fault-Lip waxy green serpentinite & laterite (`rock.serpentinite`)
uniform sampler2D s4_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_vc;

vec3 dd_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 dd_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 dd_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float dd_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(dd_hash22(i).x, dd_hash22(i + vec2(1.0, 0.0)).x, u.x),
		mix(dd_hash22(i + vec2(0.0, 1.0)).x, dd_hash22(i + vec2(1.0, 1.0)).x, u.x),
		u.y
	);
}

float dd_fbm(vec2 p, float salt) {
	return 0.65 * dd_vn(p, salt) + 0.35 * dd_vn(dd_rot37(p) * 2.13 + 3.4, salt + 7.0);
}

void dd_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 wp, vec2 dpdx_xz, vec2 dpdy_xz, vec3 dpdx_3, vec3 dpdy_3,
	float inv_tile, float blend_w, float cliff_k,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp.xz * inv_tile;
	float sc2 = inv_tile * 0.59;
	vec2 p_cliff = vec2((wp.x - wp.z) * 0.7071 + wp.y * 0.15, wp.y * 1.05 + (wp.x + wp.z) * 0.14);
	vec2 uv2 = mix(dd_rot37(wp.xz), p_cliff, cliff_k) * sc2 + vec2(0.29, 0.69);
	vec2 duv2_dx = mix(dd_rot37(dpdx_xz), vec2((dpdx_3.x - dpdx_3.z) * 0.7071 + dpdx_3.y * 0.15, dpdx_3.y * 1.05 + (dpdx_3.x + dpdx_3.z) * 0.14), cliff_k) * sc2;
	vec2 duv2_dy = mix(dd_rot37(dpdy_xz), vec2((dpdy_3.x - dpdy_3.z) * 0.7071 + dpdy_3.y * 0.15, dpdy_3.y * 1.05 + (dpdy_3.x + dpdy_3.z) * 0.14), cliff_k) * sc2;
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
	v_wn_mesh = dd_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
	v_vc = COLOR.rgb;
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = dd_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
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
	float cliff_k = smoothstep(0.20, 0.52, slope);
	vec3 dpdx_3 = dFdx(wp);
	vec3 dpdy_3 = dFdy(wp);
	vec2 dpdx_xz = dpdx_3.xz;
	vec2 dpdy_xz = dpdy_3.xz;
	float macro_n = dd_fbm(wp.xz * 0.016, 19.0);
	float fine_n = dd_fbm(wp.xz * 0.13, 37.0);

	vec3 a_slt, a_blu, a_pea, a_lim, a_ser;
	vec2 n_slt, n_blu, n_pea, n_lim, n_ser;
	float r_slt, r_blu, r_pea, r_lim, r_ser;
	dd_sample_dual(s0_alb, s0_nrm, s0_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.22, macro_n, cliff_k, a_slt, n_slt, r_slt);
	dd_sample_dual(s1_alb, s1_nrm, s1_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.24, macro_n, cliff_k, a_blu, n_blu, r_blu);
	dd_sample_dual(s2_alb, s2_nrm, s2_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.26, macro_n, cliff_k, a_pea, n_pea, r_pea);
	dd_sample_dual(s3_alb, s3_nrm, s3_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.18, macro_n, cliff_k, a_lim, n_lim, r_lim);
	dd_sample_dual(s4_alb, s4_nrm, s4_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.22, macro_n, cliff_k, a_ser, n_ser, r_ser);

	// Southern Riwa-Wata golden calcareous silt & reed-turf baseline
	vec3 silt_col = a_slt * vec3(0.68, 0.60, 0.43);
	vec3 marsh_turf = mix(silt_col, mix(a_pea, a_slt, 0.5) * vec3(0.32, 0.44, 0.24), smoothstep(0.6, 3.2, wp.y) * (0.58 + 0.3 * macro_n));
	vec3 alb = marsh_turf;
	vec2 nrm_xy = n_slt;
	float rgh = 0.87;

	if (station_mode == 1) {
		// `bitumen` (`scour`): Northern Mere-Upe slate-blue glauconitic clay scours, black `coal=228` lignite ledges & asphalt collars!
		float is_blue = smoothstep(0.02, 0.10, vc.b - vc.r);
		float is_tar = 1.0 - smoothstep(0.09, 0.16, max(vc.r, max(vc.g, vc.b)));
		float lig_band = smoothstep(0.5, 1.4, wp.y) * (1.0 - smoothstep(2.9, 3.8, wp.y)) * smoothstep(0.08, 0.28, slope);
		vec3 peat_plain = mix(a_pea * vec3(0.34, 0.30, 0.22), marsh_turf, 0.55);
		vec3 blue_scour = a_blu * vec3(0.38, 0.48, 0.56);
		alb = mix(peat_plain, blue_scour, is_blue * 0.90);
		alb = mix(alb, a_pea * vec3(0.09, 0.09, 0.10), lig_band * 0.88);
		alb = mix(alb, a_pea * vec3(0.05, 0.05, 0.06), is_tar * 0.94);
		nrm_xy = mix(mix(n_pea, n_blu, is_blue), n_pea, is_tar);
		rgh = mix(0.88, 0.58, is_tar * 0.85);
	} else if (station_mode == 2) {
		// `throat`: Delta flats -> `0 m` visor-oyster limestone notch -> `+38.0 m` trimline -> `+41.3 m` slipway -> `>= +68 m` loess bluff!
		float in_bluff = smoothstep(3.2, 7.5, wp.y);
		float bed_ph = fract((wp.y + 1.8 * macro_n + 0.5 * fine_n) / 4.6);
		float marl_part = smoothstep(0.12, 0.22, bed_ph) * (1.0 - smoothstep(0.36, 0.46, bed_ph));
		vec3 carb_cliff = mix(a_lim * vec3(0.80, 0.77, 0.68), a_slt * vec3(0.58, 0.54, 0.45), marl_part * 0.65);
		// `0..+2.2 m` nacreous grey-white visor-oyster tidal notch at cliff foot
		float notch_k = smoothstep(-0.6, 0.2, wp.y) * (1.0 - smoothstep(1.8, 3.2, wp.y)) * smoothstep(12.0, 34.0, wp.x);
		// Above `+68 m`: golden-buff loess cap (`rock.loess` tint) & lush emerald Ria Sound tea-terrace turf
		float loess_k = smoothstep(64.0, 74.0, wp.y);
		vec3 loess_top = mix(a_slt * vec3(0.72, 0.60, 0.38), marsh_turf * vec3(0.86, 1.05, 0.84), (1.0 - cliff_k) * 0.72);
		vec3 bluff_surf = mix(carb_cliff, loess_top, loess_k);
		//Below +38 m on flatter benches (save the dressed +41.3 m slipway): tsunami-scoured bare marl/limestone
		float above_trim = smoothstep(trimline_m - 1.5, trimline_m + 3.5, wp.y);
		bluff_surf = mix(bluff_surf, mix(bluff_surf, marsh_turf, 0.48), above_trim * (1.0 - cliff_k) * (1.0 - loess_k));
		alb = mix(marsh_turf, bluff_surf, in_bluff);
		alb = mix(alb, a_lim * vec3(0.84, 0.83, 0.80), notch_k * 0.75);
		nrm_xy = mix(n_slt, n_lim, in_bluff);
		rgh = mix(0.87, 0.83, in_bluff);
	} else if (station_mode == 3) {
		// `bar`: Sun-bleached Sea-Byssus shell-and-cobble barrier surf-bars & golden silt-plume flats
		float shell_crest = smoothstep(0.55, 0.72, vc.r) * smoothstep(0.4, 2.2, wp.y);
		vec3 lag_col = mix(a_slt * vec3(0.78, 0.73, 0.59), a_lim * vec3(0.74, 0.71, 0.62), 0.42 + 0.3 * fine_n);
		alb = mix(marsh_turf, lag_col, shell_crest * 0.84);
		nrm_xy = mix(n_slt, n_lim, shell_crest * 0.55);
	} else if (station_mode == 4) {
		// `lip`: Sharp NNE fault contact (`x_chan = -18 + 0.12*z + 14*sin(z*0.014)`):
		//   West (`x < x_chan - 52`): waxy dark-green Arch `serpentinite` + brick-red `Ni=180` laterite cap!
		//   East (`x > x_chan + 52`): flat Double Delta calcareous silt & spicule bioherm spit!
		float x_chan = -18.0 + 0.12 * wp.z + 14.0 * sin(wp.z * 0.014);
		float west_ultra = 1.0 - smoothstep(-58.0, -46.0, wp.x - x_chan);
		float lat_cap = smoothstep(11.0, 26.0, wp.y) * (1.0 - cliff_k * 0.65);
		float jade_vein = smoothstep(0.82, 0.95, 1.0 - abs(sin((wp.x * 0.09 + wp.z * 0.07) + 2.6 * macro_n)));
		vec3 serp_rock = mix(a_ser * vec3(0.18, 0.33, 0.26), a_ser * vec3(0.24, 0.62, 0.42), jade_vein * 0.70);
		vec3 laterite_soil = mix(a_slt * vec3(0.58, 0.23, 0.15), a_ser * vec3(0.44, 0.22, 0.16), 0.38 + 0.3 * macro_n);
		vec3 ultra_surf = mix(serp_rock, laterite_soil, lat_cap * 0.85);
		alb = mix(marsh_turf, ultra_surf, west_ultra);
		nrm_xy = mix(n_slt, n_ser, west_ultra);
		rgh = mix(0.87, 0.79, west_ultra * (1.0 - lat_cap));
	} else {
		// `bioherm` (0): Spicule-bound pale ochre sponge bioherm hummocks, shell cheniers & dark fibrous floating peat rafts!
		float is_peat_raft = (1.0 - smoothstep(0.24, 0.34, vc.r)) * smoothstep(0.22, 0.34, vc.g);
		float is_bioherm = smoothstep(0.54, 0.70, vc.r);
		vec3 bioherm_silt = mix(a_slt * vec3(0.74, 0.67, 0.50), a_lim * vec3(0.78, 0.73, 0.58), 0.35 * fine_n);
		alb = mix(marsh_turf, bioherm_silt, is_bioherm * 0.80);
		alb = mix(alb, a_pea * vec3(0.24, 0.28, 0.16), is_peat_raft * 0.86);
		nrm_xy = mix(n_slt, n_pea, is_peat_raft * 0.8);
	}

	// Wet drawdown / tidal mud sheen between `water_offset_m` and `+0.85 m`
	float wet_band = (1.0 - smoothstep(0.15, 1.15, wp.y)) * smoothstep(water_offset_m - 0.5, water_offset_m + 0.25, wp.y);
	alb = mix(alb, alb * 0.64, wet_band * 0.72);
	rgh = mix(rgh, 0.72, wet_band * 0.65);

	alb *= mix(1.0, 0.72, clamp(cav * 0.85, 0.0, 1.0));

	vec3 t_world = dd_safe_n(vec3(1.0, 0.0, 0.0) - wn * wn.x, vec3(1.0, 0.0, 0.0));
	vec3 b_world = dd_safe_n(cross(wn, t_world), vec3(0.0, 0.0, 1.0));
	vec3 n_world = normalize(wn + (t_world * nrm_xy.x + b_world * nrm_xy.y) * 0.50);

	ALBEDO = clamp(alb, vec3(0.015), vec3(0.92));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);
	ROUGHNESS = clamp(rgh, 0.56, 0.94);
	METALLIC = 0.0;
	SPECULAR = 0.16;
}
