shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated NE Outer Wall ("Glass-Skarn Bastion") 1K-PBR Banded Marble-Epidote Skarn, Red Grossular
// Garnet Skarn, Pistachio Badland Gullies & Magnetite Knobs, Polished Black Pseudotachylite Fault-Mirrors,
// Zoned White Silica Sinter Terraces, +5.9 km EF Firn Snowfields & Subterranean Marble Hall Gypsum Shader
// (`godot/shaders/neouterwall_ground.gdshader`).
// Strict zero-bioluminescence & matte-organic rules: zero EMISSION, dry ground roughness 0.76..0.95
// (polished pseudotachylite fault-mirror scarps ~0.48).

#include "res://shaders/kcolour.gdshaderinc"

// 0=vitreous, 1=garnet, 2=badlands, 3=shoulder, 4=steam, 5=portal, 6=cave
uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// 1. Banded Epidote-Calc-Silicate Skarn (`rock.skarn.banded`)
uniform sampler2D skarn_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D skarn_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D skarn_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. White Metamorphic Marble (`rock.marble.white`)
uniform sampler2D marble_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D marble_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D marble_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Impact Megabreccia & Fault-Mirror Matrix (`rock.megabreccia`)
uniform sampler2D breccia_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D breccia_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D breccia_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Polygonal Basalt Dikes (`rock.basalt.polygonal`)
uniform sampler2D basalt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D basalt_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D basalt_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Silica Sinter Terraces & Tuff (`rock.tuff`)
uniform sampler2D sinter_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sinter_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sinter_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 6. Subterranean Gypsum-Marl & Firn Crust (`rock.gypsum.bedded`)
uniform sampler2D gypsum_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gypsum_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gypsum_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 nw_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 nw_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 nw_rot53(vec2 p) {
	return vec2(0.6018150 * p.x - 0.7986355 * p.y, 0.7986355 * p.x + 0.6018150 * p.y);
}

float nw_hash12(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float nw_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(nw_hash12(i), nw_hash12(i + vec2(1.0, 0.0)), u.x),
		mix(nw_hash12(i + vec2(0.0, 1.0)), nw_hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float nw_fbm(vec2 p, float salt) {
	return 0.54 * nw_vn(p, salt)
		+ 0.30 * nw_vn(nw_rot37(p) * 2.07 + 3.1, salt + 7.0)
		+ 0.16 * nw_vn(nw_rot53(p) * 4.19 - 1.7, salt + 13.0);
}

void nw_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = nw_rot37(wp_xz) * sc2 + vec2(0.37, 0.71);
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, nw_rot37(dpdx_xz) * sc2, nw_rot37(dpdy_xz) * sc2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, nw_rot37(dpdx_xz) * sc2, nw_rot37(dpdy_xz) * sc2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, nw_rot37(dpdx_xz) * sc2, nw_rot37(dpdy_xz) * sc2).r;
	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void nw_sample_cliff_tri(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 p, vec2 w_lat, vec3 dpdx, vec3 dpdy, float inv_tile,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv_zy = p.zy * inv_tile;
	vec2 uv_xy = p.xy * inv_tile;
	vec3 a_zy = k_tex(max(textureGrad(t_a, uv_zy, dpdx.zy * inv_tile, dpdy.zy * inv_tile).rgb, vec3(0.0)));
	vec3 a_xy = k_tex(max(textureGrad(t_a, uv_xy, dpdx.xy * inv_tile, dpdy.xy * inv_tile).rgb, vec3(0.0)));
	vec2 n_zy = textureGrad(t_n, uv_zy, dpdx.zy * inv_tile, dpdy.zy * inv_tile).rg * 2.0 - 1.0;
	vec2 n_xy = textureGrad(t_n, uv_xy, dpdx.xy * inv_tile, dpdy.xy * inv_tile).rg * 2.0 - 1.0;
	float r_zy = textureGrad(t_r, uv_zy, dpdx.zy * inv_tile, dpdy.zy * inv_tile).r;
	float r_xy = textureGrad(t_r, uv_xy, dpdx.xy * inv_tile, dpdy.xy * inv_tile).r;
	out_a = a_zy * w_lat.x + a_xy * w_lat.y;
	out_n = n_zy * w_lat.x + n_xy * w_lat.y;
	out_r = r_zy * w_lat.x + r_xy * w_lat.y;
}

// Banded marble-skarn & megabreccia cliff folding + vertical erosional couloirs (ZERO regular pillow/Voronoi grids!)
float nw_skarn_cliff_field(vec3 p, out float out_marble_band, out float out_coul) {
	vec2 rxz = nw_rot37(p.xz);
	float fold_w = (nw_fbm(rxz * 0.014, 41.0) - 0.5) * 44.0 + (nw_fbm(rxz * 0.052 + p.y * 0.030, 47.0) - 0.5) * 14.0;
	float strat_y = p.y + fold_w;
	float raw_band = 0.5 + 0.5 * sin(strat_y * 0.14 + nw_fbm(rxz * 0.028, 53.0) * 5.2);
	float patch_mask = smoothstep(0.28, 0.76, nw_fbm(vec2(rxz.x * 0.022, p.y * 0.018), 57.0));
	out_marble_band = smoothstep(0.42, 0.84, raw_band) * (0.35 + 0.65 * patch_mask);
	float crag_1 = 1.0 - abs(nw_vn(vec2((rxz.x + rxz.y * 0.4) * 0.28, p.y * 0.024), 59.0) * 2.0 - 1.0);
	float crag_2 = 1.0 - abs(nw_vn(vec2((rxz.x - rxz.y * 0.5) * 0.62, p.y * 0.048), 61.0) * 2.0 - 1.0);
	float coul = 1.0 - abs(nw_vn(vec2(rxz.x * 0.055 + fold_w * 0.03, strat_y * 0.014), 67.0) * 2.0 - 1.0);
	out_coul = clamp(pow(clamp(1.0 - coul, 0.0, 1.0), 3.4) * 0.72 + pow(clamp(1.0 - crag_1, 0.0, 1.0), 4.2) * 0.40, 0.0, 1.0);
	return clamp(0.58 * (0.65 * crag_1 + 0.35 * crag_2) + 0.42 * out_marble_band - 0.30 * out_coul, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = nw_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	float px_3d = max(max(length(dpdx), length(dpdy)), dist * 0.0018);

	vec2 z_warp = vec2(nw_vn(v_wp.xz * 0.045, 11.0) - 0.5, nw_vn(v_wp.xz * 0.045 + 7.3, 13.0) - 0.5) * 8.0;
	vec3 base_vc = vec3(0.32, 0.36, 0.28);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz + z_warp - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	vec3 wn = nw_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float raw_wet = 0.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			wn = nw_safe_n(mix(wn, vec3(nxz.x, ny, nxz.y), 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
			raw_wet = nc.a * nc_edge;
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.15, 0.38, steep);
	float oct_b = smoothstep(0.24, 0.76, nw_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = nw_fbm(v_wp.xz * 0.015, 29.0);
	float det_fade = 1.0 - smoothstep(160.0, 580.0, dist);

	vec3 a_sk, a_mb, a_br, a_bs, a_sn, a_gy;
	vec2 n_sk, n_mb, n_br, n_bs, n_sn, n_gy;
	float r_sk, r_mb, r_br, r_bs, r_sn, r_gy;

	nw_sample_dual(skarn_alb, skarn_nrm, skarn_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.6, oct_b, a_sk, n_sk, r_sk);
	nw_sample_dual(marble_alb, marble_nrm, marble_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.8, oct_b, a_mb, n_mb, r_mb);
	nw_sample_dual(breccia_alb, breccia_nrm, breccia_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 4.2, oct_b, a_br, n_br, r_br);
	nw_sample_dual(basalt_alb, basalt_nrm, basalt_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.2, oct_b, a_bs, n_bs, r_bs);
	nw_sample_dual(sinter_alb, sinter_nrm, sinter_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.8, oct_b, a_sn, n_sn, r_sn);
	nw_sample_dual(gypsum_alb, gypsum_nrm, gypsum_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.0, oct_b, a_gy, n_gy, r_gy);

	float lum_vc = max(base_vc.r, max(base_vc.g, base_vc.b));
	float dark_dike_w = 1.0 - smoothstep(0.10, 0.17, lum_vc);
	float sinter_w = smoothstep(0.54, 0.67, min(base_vc.r, base_vc.g));
	float sulfur_w = smoothstep(0.16, 0.28, min(base_vc.r, base_vc.g) - base_vc.b) * sinter_w;

	vec3 c = a_sk * vec3(0.42, 0.50, 0.36) * (0.84 + 0.32 * mac_v);
	vec2 tn_ground = n_sk;
	float rough = 0.86;
	float spec = 0.12;
	float ao = clamp(cav, 0.28, 1.0);

	if (station_mode == 1) {
		// GARNET (+2,810 m): red-brown grossular-andradite garnet skarn + flame-orange garnet-lichen patches
		vec3 garn = a_sk * vec3(0.56, 0.25, 0.20) * (0.82 + 0.36 * mac_v);
		float lich = smoothstep(0.66, 0.84, nw_fbm(v_wp.xz * 0.085, 91.0)) * (1.0 - sinter_w) * (1.0 - dark_dike_w);
		c = mix(garn, a_sn * vec3(0.74, 0.34, 0.10), lich * 0.42);
		tn_ground = n_sk;
	} else if (station_mode == 2) {
		// BADLANDS (+4,784 m, ET): rilled pistachio-green epidote-skarn hills & dark magnetite ore knobs
		float rill_v = 0.5 + 0.5 * sin((v_wp.x * 0.28 + v_wp.z * 0.24) + mac_v * 5.0);
		vec3 epid = mix(a_sk * vec3(0.34, 0.48, 0.23), a_mb * vec3(0.46, 0.56, 0.32), rill_v * 0.45) * (0.84 + 0.32 * mac_v);
		c = mix(epid, a_bs * vec3(0.15, 0.11, 0.09), dark_dike_w * 0.92);
		tn_ground = mix(n_sk, n_bs * 1.25, dark_dike_w);
		rough = mix(0.87, 0.78, dark_dike_w);
	} else if (station_mode == 3) {
		// SHOULDER (+2,874 m, Csa): megabreccia & golden steppe benches + polished black pseudotachylite fault-mirror scarps!
		vec3 step_c = mix(a_br * vec3(0.46, 0.41, 0.33), a_sn * vec3(0.52, 0.46, 0.30), 0.45) * (0.84 + 0.32 * mac_v);
		c = mix(step_c, a_bs * vec3(0.065, 0.070, 0.082), dark_dike_w * 0.94);
		tn_ground = mix(n_br, n_bs * 0.65, dark_dike_w);
		rough = mix(0.88, 0.48, dark_dike_w);
		spec = mix(0.11, 0.22, dark_dike_w);
	} else if (station_mode == 5) {
		// PORTAL (+5,900 m, EF, -8 C): perennial firn snow & wind-sastrugi ice apron against banded marble-megabreccia scarp
		float snow_w = smoothstep(0.55, 0.74, base_vc.b) * (1.0 - cliff_w * 0.82);
		vec3 firn = mix(a_gy * vec3(0.76, 0.81, 0.88), vec3(0.88, 0.91, 0.96), 0.45 + 0.25 * mac_v);
		vec3 rock_p = mix(a_mb * vec3(0.54, 0.56, 0.56), a_br * vec3(0.38, 0.40, 0.41), 0.48);
		c = mix(rock_p, firn, snow_w);
		tn_ground = mix(n_mb, n_gy * 0.75, snow_w);
		rough = mix(0.85, 0.78, snow_w);
	} else if (station_mode == 6) {
		// CAVE (+5,750 m subterranean Marble Hall): white gypsum-marl floor & epidote-skarn fault-feeder throat (0 glow!)
		float throat_w = smoothstep(0.04, 0.12, base_vc.g - base_vc.r);
		vec3 gyp_flr = mix(a_gy * vec3(0.68, 0.66, 0.62), a_mb * vec3(0.74, 0.72, 0.69), 0.45) * (0.84 + 0.30 * mac_v);
		c = mix(gyp_flr, a_sk * vec3(0.28, 0.36, 0.25), throat_w * 0.85);
		tn_ground = mix(n_gy, n_sk, throat_w);
		rough = 0.84;
	}

	// Hydrothermal silica sinter stairs & zoned thermophile biofilm margins (`vitreous`, `garnet`, `steam`)
	if (sinter_w > 0.02 && (station_mode == 0 || station_mode == 1 || station_mode == 4)) {
		vec3 sin_base = a_sn * (station_mode == 1 ? vec3(0.78, 0.68, 0.64) : vec3(0.80, 0.78, 0.73));
		// Zoned 22-60 C ochre/amber/olive microbial mat along outer sinter margins (`sinter_w in [0.18..0.62]`), bare white at hot core!
		float mat_band = smoothstep(0.08, 0.32, sinter_w) * (1.0 - smoothstep(0.56, 0.85, sinter_w));
		vec3 bio_mat = mix(a_sn * vec3(0.68, 0.42, 0.14), a_sk * vec3(0.26, 0.44, 0.22), 0.5 + 0.5 * sin(mac_v * 8.0));
		vec3 sin_col = mix(sin_base, bio_mat, mat_band * 0.68);
		if (sulfur_w > 0.05) {
			sin_col = mix(sin_col, a_sn * vec3(0.80, 0.72, 0.20), sulfur_w * 0.85);
		}
		c = mix(c, sin_col, sinter_w * 0.90);
		tn_ground = mix(tn_ground, n_sn * 1.1, sinter_w);
		rough = mix(rough, 0.80, sinter_w);
	}

	// Polygonal basalt dike swarms on cauldron floors (`vitreous`, `garnet`, `steam`)
	if (dark_dike_w > 0.02 && (station_mode == 0 || station_mode == 1 || station_mode == 4)) {
		c = mix(c, a_bs * vec3(0.16, 0.17, 0.19) * (0.84 + 0.30 * mac_v), dark_dike_w * 0.90);
		tn_ground = mix(tn_ground, n_bs * 1.15, dark_dike_w);
		rough = mix(rough, 0.83, dark_dike_w);
	}

	// Steep banded marble-skarn, megabreccia & pseudotachylite fault-mirror cliff pass
	if (cliff_w > 0.005) {
		vec3 an = abs(wn);
		vec2 w_lat = vec2(an.x, an.z) / max(an.x + an.z, 1e-4);
		float mb_band = 0.0;
		float coul = 0.0;
		float cl_h = nw_skarn_cliff_field(v_wp, mb_band, coul);
		float nyq_c = 1.0 - smoothstep(0.45, 2.4, px_3d);
		if (nyq_c > 0.01) {
			float eps_c = clamp(px_3d * 0.85, 0.16, 0.55);
			float d1, d2;
			float gx = nw_skarn_cliff_field(v_wp + vec3(eps_c, 0.0, 0.0), d1, d2) - cl_h;
			float gy = nw_skarn_cliff_field(v_wp + vec3(0.0, eps_c, 0.0), d1, d2) - cl_h;
			float gz = nw_skarn_cliff_field(v_wp + vec3(0.0, 0.0, eps_c), d1, d2) - cl_h;
			vec3 grad = vec3(gx, gy, gz) / eps_c;
			grad -= wn * dot(grad, wn);
			wn = nw_safe_n(wn - grad * (0.82 * cliff_w * nyq_c), wn);
		}

		vec3 sk_a, mb_a; vec2 sk_n, mb_n; float sk_r, mb_r;
		nw_sample_cliff_tri(skarn_alb, skarn_nrm, skarn_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.8, sk_a, sk_n, sk_r);
		nw_sample_cliff_tri(marble_alb, marble_nrm, marble_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 4.0, mb_a, mb_n, mb_r);

		vec3 sk_tint = (station_mode == 1) ? vec3(0.52, 0.23, 0.18) : vec3(0.34, 0.42, 0.30);
		vec3 mb_tint = (station_mode == 5) ? vec3(0.56, 0.59, 0.62) : vec3(0.52, 0.52, 0.48);
		vec3 cl_col = mix(sk_a * sk_tint, mb_a * mb_tint, mb_band * 0.52) * (0.78 + 0.40 * cl_h);

		if (station_mode == 3 && dark_dike_w > 0.15) {
			// Polished black pseudotachylite fault-mirror face (`rough ~ 0.48`) with vertical slickenline striations!
			float slick = 0.86 + 0.24 * nw_vn(vec2((v_wp.z + v_wp.x * 0.2) * 1.4, v_wp.y * 0.08), 107.0);
			cl_col = mix(cl_col, vec3(0.06, 0.065, 0.075) * slick, dark_dike_w * 0.92);
			rough = mix(rough, 0.48, cliff_w * dark_dike_w);
			spec = mix(spec, 0.22, cliff_w * dark_dike_w);
		} else if (dark_dike_w > 0.18) {
			cl_col = mix(cl_col, sk_a * vec3(0.14, 0.15, 0.17), dark_dike_w * 0.88);
			rough = mix(rough, 0.84, cliff_w);
		} else {
			rough = mix(rough, 0.84, cliff_w);
		}

		if (station_mode == 1) {
			// Flame-orange garnet-lichen streaks on vertical grossular skarn walls
			float glich = smoothstep(0.72, 0.88, nw_fbm(vec2(v_wp.x + v_wp.z, v_wp.y * 0.6) * 0.07, 113.0));
			cl_col = mix(cl_col, vec3(0.74, 0.32, 0.08), glich * 0.36);
		}
		cl_col *= 1.0 - 0.42 * coul;
		c = mix(c, cl_col, cliff_w);
		vec2 cl_n_mix = mix(sk_n, mb_n, mb_band);
		wn = nw_safe_n(wn + vec3(cl_n_mix.x * w_lat.y, cl_n_mix.y, cl_n_mix.x * w_lat.x) * (0.88 * cliff_w * det_fade), wn);
		ao *= mix(1.0, clamp(1.0 - 0.40 * coul, 0.28, 1.0), cliff_w);
	} else {
		wn = nw_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * (0.34 * det_fade), wn);
	}

	float shore_damp = smoothstep(0.58, 0.95, raw_wet) * (1.0 - float(station_mode == 5));
	if (shore_damp > 0.01) {
		c *= mix(1.0, 0.72, shore_damp);
		rough = mix(rough, 0.56, shore_damp * 0.65);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.0)));
	NORMAL = nw_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.46, 0.96);
	SPECULAR = clamp(spec, 0.08, 0.24);
	AO = clamp(ao, 0.20, 1.0);
	AO_LIGHT_AFFECT = 0.52;
}
