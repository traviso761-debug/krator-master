shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Unified 1K-PBR Western Geocultural Region Stratigraphy Shader (`godot/shaders/western_region_ground.gdshader`)
//   biome_mode:
//     0 = W Outer Wall (`tablelands`, `slumps`, `sturzstrom`, `edge`: buff loess + paleosol/calcrete over Voronoi megabreccia)
//     1 = Farside (`farport`, `front`, `strand`, `cloud`: damp sand, <+65 m scour & rose-white spray-coral steps, ash dead-belt, kelp/moss loam)
//     2 = The Crook (`shore`, `wash`, `head`: <+65 m hex arch-rift-basalt, +65 m moss forest, nephrite-skarn & travertine gorge, cryosnow & milky-quartz Hush col)
//     3 = Veiled Mountains (`hall`, `gorge`, `kanopi`, `veilpass`, `southvale`: emerald bryophyte carpet, dark-red peat trails, mossy megabreccia & White Col polygons)
// C2-quintic `mod(p, 4096.0)` noise, `0.0` EMISSION, matte botanical/rock roughness `0.78..0.94`.

#include "res://shaders/kcolour.gdshaderinc"

uniform int biome_mode = 0;
uniform int station_mode = 0;
uniform int season_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// Slot 0: Primary Loess / Sand / Tundra Soil (`rock.loess`)
uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 1: Megabreccia / Hex Basalt / Bedrock (`rock.megabreccia` or `rock.basalt.polygonal`)
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 2: Forest Bryophyte Moss & Kelp-Humus Carpet (`bark.mossy`)
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 3: Nephrite Skarn / Spray-Coral Limestone / Milky Quartz (`rock.marble012`)
uniform sampler2D s3_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 4: Red Peat / Ash / Periglacial Snow (`rock.gypsum.bedded`)
uniform sampler2D s4_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;

vec3 wr_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 wr_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 wr_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float wr_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = wr_hash22(i).x;
	float b = wr_hash22(i + vec2(1.0, 0.0)).x;
	float c = wr_hash22(i + vec2(0.0, 1.0)).x;
	float d = wr_hash22(i + vec2(1.0, 1.0)).x;
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float wr_fbm(vec2 p, float salt) {
	return 0.65 * wr_vn(p, salt)
		+ 0.35 * wr_vn(wr_rot37(p) * 2.13 + 3.4, salt + 7.0);
}

vec2 wr_voronoi_edge_id(vec2 xz, float cell_m) {
	vec2 p = mod(xz / max(cell_m, 0.2), 4096.0);
	vec2 ip = floor(p);
	vec2 fp = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	float cid = 0.5;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 o = vec2(float(i), float(j));
			vec2 h = wr_hash22(ip + o);
			vec2 r = o + 0.16 + 0.68 * h - fp;
			float d = dot(r, r);
			if (d < d1) {
				d2 = d1;
				d1 = d;
				cid = h.y;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return vec2(sqrt(d2) - sqrt(d1), cid);
}

void wr_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 wp, vec2 dpdx_xz, vec2 dpdy_xz, vec3 dpdx_3, vec3 dpdy_3,
	float inv_tile, float blend_w, float cliff_k,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp.xz * inv_tile;
	float sc2 = inv_tile * 0.62;
	// Second projection tilts onto `(0.7071*(x - z), y)` so steep cliffs have crisp non-stretched 3D grain with 0 extra fetches!
	vec2 p_cliff = vec2((wp.x - wp.z) * 0.7071 + wp.y * 0.18, wp.y * 1.05 + (wp.x + wp.z) * 0.15);
	vec2 uv2 = mix(wr_rot37(wp.xz), p_cliff, cliff_k) * sc2 + vec2(0.35, 0.69);
	vec2 duv2_dx = mix(wr_rot37(dpdx_xz), vec2((dpdx_3.x - dpdx_3.z) * 0.7071 + dpdx_3.y * 0.18, dpdx_3.y * 1.05 + (dpdx_3.x + dpdx_3.z) * 0.15), cliff_k) * sc2;
	vec2 duv2_dy = mix(wr_rot37(dpdy_xz), vec2((dpdy_3.x - dpdy_3.z) * 0.7071 + dpdy_3.y * 0.18, dpdy_3.y * 1.05 + (dpdy_3.x + dpdy_3.z) * 0.15), cliff_k) * sc2;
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
	v_wn_mesh = wr_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = wr_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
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

	vec3 vc = vec3(0.38, 0.40, 0.32);
	if (use_vc) {
		vc = COLOR.rgb;
	} else if (has_far_col_tex) {
		vec2 fuv = clamp(((wp.xz - far_col_box.xy) * far_col_box.z + vec2(0.5)) / max(far_col_box.w, 1.0), vec2(0.0), vec2(1.0));
		vc = textureLod(far_col_tex, fuv, 0.0).rgb;
	}

	vec3 cam_wp = (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float cam_d = length(wp - cam_wp);
	float detail_fade = 1.0 - smoothstep(260.0, 1350.0, cam_d);

	vec3 dpdx_3 = dFdx(wp);
	vec3 dpdy_3 = dFdy(wp);
	vec2 dpdx_xz = dpdx_3.xz;
	vec2 dpdy_xz = dpdy_3.xz;
	float macro_n = wr_fbm(wp.xz * 0.016, 5.0);
	float fine_n = mix(0.5, wr_fbm(wp.xz * 0.13, 19.0), detail_fade);
	float dual_w = smoothstep(0.28, 0.72, macro_n);

	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	float steep_k = smoothstep(0.18, 0.44, slope);
	float cliff_uv_k = smoothstep(0.24, 0.56, slope);

	vec3 a0, a1, a2, a3, a4;
	vec2 n0, n1, n2, n3, n4;
	float r0, r1, r2, r3, r4;
	wr_sample_dual(s0_alb, s0_nrm, s0_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.13, dual_w, cliff_uv_k, a0, n0, r0);
	wr_sample_dual(s1_alb, s1_nrm, s1_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.11, dual_w, cliff_uv_k, a1, n1, r1);
	wr_sample_dual(s2_alb, s2_nrm, s2_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.16, dual_w, cliff_uv_k, a2, n2, r2);
	wr_sample_dual(s3_alb, s3_nrm, s3_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.14, dual_w, cliff_uv_k, a3, n3, r3);
	wr_sample_dual(s4_alb, s4_nrm, s4_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.12, dual_w, cliff_uv_k, a4, n4, r4);

	float moss_vc = smoothstep(0.03, 0.15, vc.g - max(vc.r, vc.b) * 0.86);
	float scree_snow = smoothstep(0.60, 0.78, vc.b) * smoothstep(0.02, 0.12, vc.b - vc.g * 0.90);

	// Evaluate ONE unified Voronoi cell lookup per fragment to keep SPIR-V / NVVM pipeline IR ultra-compact!
	float vor_cell_m = 10.0;
	vec2 vor_p = wp.xz;
	if (biome_mode == 0) {
		bool old_poly = (station_mode == 2 && wp.z < -6.0 && steep_k < 0.32);
		vor_cell_m = old_poly ? 14.0 : 9.5;
		vor_p = old_poly ? wp.xz : (wp.xz + vec2(wp.y * 0.35));
	} else if (biome_mode == 2) {
		vor_cell_m = (station_mode == 0) ? 1.85 : 15.0;
	} else if (biome_mode == 3) {
		vor_cell_m = (scree_snow > 0.15) ? 14.0 : 10.5;
		vor_p = (scree_snow > 0.15) ? wp.xz : (wp.xz + vec2(wp.y * 0.30));
	}
	vec2 vor = (biome_mode == 1) ? vec2(0.5, 0.5) : wr_voronoi_edge_id(vor_p, vor_cell_m);

	vec3 alb = a0;
	vec2 nxy = n0;
	float rgh = max(r0, 0.84);

	if (biome_mode == 0) {
		// 1. W OUTER WALL (`tablelands`, `slumps`, `sturzstrom`, `edge`)
		bool has_loess = (station_mode == 0 || station_mode == 3);
		float contact_y = (station_mode == 0) ? 3594.0 : 3610.0;
		float breccia_k = has_loess ? (1.0 - smoothstep(contact_y - 4.0, contact_y + 8.0, wp.y)) : 1.0;

		// Horizontal paleosol (warm reddish-amber) & calcrete (pale buff-cream) beds inside the 100-200 m loess drape
		float bed_y = wp.y + 3.2 * (macro_n - 0.5);
		float paleosol = smoothstep(0.72, 0.92, sin(bed_y * 0.34)) * steep_k;
		float calcrete = smoothstep(0.80, 0.96, cos(bed_y * 0.52 + 1.1)) * steep_k;
		vec3 loess_col = a0 * vec3(0.96, 0.84, 0.62);
		loess_col = mix(loess_col, a0 * vec3(0.78, 0.48, 0.30), paleosol * 0.65);
		loess_col = mix(loess_col, a4 * vec3(0.90, 0.85, 0.74), calcrete * 0.55);
		loess_col = mix(loess_col, a2 * vec3(0.68, 0.78, 0.52), moss_vc * (1.0 - steep_k * 0.7));

		// Voronoi multi-clast `megabreccia` quilt on basal contacts, rotational slumps & sturzstrom lobes
		vec3 clast_tint = mix(vec3(0.58, 0.56, 0.54), vec3(0.74, 0.64, 0.52), vor.y);
		clast_tint = mix(clast_tint, vec3(0.42, 0.46, 0.50), step(0.72, vor.y));
		vec3 breccia_col = a1 * clast_tint * (0.82 + 0.24 * smoothstep(0.0, 0.12, vor.x));
		if (station_mode == 2 && wp.z < -6.0 && steep_k < 0.32) {
			// Old soliflucted sturzstrom lobe (`z < -6`): lichen-turf core with 14 m sorted stone rims
			float poly_rim = (1.0 - smoothstep(0.02, 0.09, vor.x)) * detail_fade;
			breccia_col = mix(a2 * vec3(0.66, 0.74, 0.50), breccia_col, clamp(poly_rim + 0.32, 0.0, 1.0));
		}

		alb = mix(loess_col, breccia_col, breccia_k);
		nxy = mix(n0, n1, breccia_k);
		rgh = mix(0.87, 0.83, breccia_k);

		// 4-season snow cover on W Outer Wall (`1=winter`, `2=spring` drifts, `0=autumn` high dusting on `slumps`/`sturzstrom`)
		float snow_cov = 0.0;
		if (season_mode == 1) {
			snow_cov = smoothstep(0.48, 0.16, slope) * (0.80 + 0.20 * macro_n);
		} else if (season_mode == 2) {
			snow_cov = smoothstep(0.52, 0.75, macro_n + cav * 0.4) * smoothstep(0.38, 0.14, slope);
		} else if (season_mode == 0 && (station_mode == 1 || station_mode == 2)) {
			snow_cov = smoothstep(0.66, 0.86, macro_n) * 0.38 * smoothstep(0.36, 0.12, slope);
		}
		if (snow_cov > 0.01) {
			alb = mix(alb, a4 * vec3(0.86, 0.89, 0.93), clamp(snow_cov, 0.0, 0.92));
			nxy = mix(nxy, n4 * 0.4, snow_cov);
			rgh = mix(rgh, 0.82, snow_cov);
		}

	} else if (biome_mode == 1) {
		// 2. FARSIDE (`farport`, `front`, `strand`, `cloud`)
		if (station_mode == 0 || station_mode == 2) {
			float sand_k = 1.0 - smoothstep(2.4, 8.5, wp.y);
			float coral_bench_k = (1.0 - sand_k) * (1.0 - smoothstep(52.0, 68.0, wp.y));
			float forest_k = smoothstep(52.0, 72.0, wp.y);
			if (station_mode == 2) {
				sand_k = 1.0 - smoothstep(10.0, 20.0, wp.y);
				coral_bench_k = 0.25 * (1.0 - sand_k);
				forest_k = smoothstep(11.0, 22.0, wp.y);
			}
			float ripple = 0.5 + 0.5 * sin((wp.z * 2.4 + wp.x * 0.6) + fine_n * 2.5) * detail_fade;
			vec3 sand_col = a0 * mix(vec3(0.72, 0.66, 0.52), vec3(0.84, 0.78, 0.64), 0.45 + 0.35 * ripple);
			vec3 coral_col = mix(a1 * vec3(0.72, 0.70, 0.68), a3 * vec3(0.88, 0.80, 0.80), 0.45 + 0.45 * fine_n);
			vec3 kelp_floor = mix(a2 * vec3(0.56, 0.64, 0.34), a1 * vec3(0.46, 0.45, 0.44), steep_k * 0.75);
			alb = sand_col * sand_k + coral_col * coral_bench_k + kelp_floor * forest_k;
			alb /= max(sand_k + coral_bench_k + forest_k, 0.01);
			nxy = mix(n0, mix(n3, n2, forest_k), 1.0 - sand_k);
			rgh = mix(0.82, 0.88, 1.0 - sand_k * 0.5);
		} else if (station_mode == 1) {
			float ash_vc = 1.0 - smoothstep(0.18, 0.32, max(vc.r, vc.g));
			vec3 base_f = mix(a2 * vec3(0.52, 0.70, 0.40), a1 * vec3(0.48, 0.45, 0.42), steep_k * 0.7);
			alb = mix(base_f, a4 * vec3(0.16, 0.15, 0.15), ash_vc * 0.85);
			nxy = mix(n2, n4, ash_vc);
			rgh = mix(0.86, 0.93, ash_vc);
		} else {
			alb = mix(a2 * vec3(0.46, 0.68, 0.40), a1 * vec3(0.58, 0.55, 0.50), steep_k * 0.78);
			nxy = mix(n2, n1, steep_k);
			rgh = 0.85;
		}

	} else if (biome_mode == 2) {
		// 3. THE CROOK (`shore`, `wash`, `head`)
		if (station_mode == 0) {
			float above_65 = smoothstep(61.0, 67.0, wp.y);
			float hex_joint = (1.0 - smoothstep(0.02, 0.10, vor.x)) * detail_fade;
			vec3 bas_col = a1 * mix(vec3(0.28, 0.30, 0.34), vec3(0.16, 0.17, 0.20), hex_joint * 0.75);
			float salt_rind = smoothstep(0.58, 0.82, macro_n) * (1.0 - steep_k) * 0.35;
			bas_col = mix(bas_col, a3 * vec3(0.78, 0.80, 0.78), salt_rind);
			vec3 forest_col = mix(a2 * vec3(0.42, 0.64, 0.38), a1 * vec3(0.38, 0.40, 0.42), steep_k * 0.72);
			alb = mix(bas_col, forest_col, above_65);
			nxy = mix(n1, n2, above_65);
			rgh = mix(0.80, 0.88, above_65);
		} else if (station_mode == 1) {
			float skarn_side = 1.0 - smoothstep(-14.0, 14.0, wp.z);
			float vein = smoothstep(0.54, 0.78, sin(wp.y * 0.45 + macro_n * 6.5));
			vec3 skarn_col = mix(a3 * vec3(0.34, 0.62, 0.48), a0 * vec3(0.72, 0.46, 0.28), (1.0 - vein) * 0.52);
			skarn_col = mix(a2 * vec3(0.40, 0.60, 0.36), skarn_col, clamp(steep_k + 0.42, 0.0, 1.0));
			vec3 gneiss_col = mix(a0 * vec3(0.72, 0.60, 0.44), a1 * vec3(0.64, 0.56, 0.46), steep_k * 0.8 + 0.2);
			alb = mix(gneiss_col, skarn_col, skarn_side);
			nxy = mix(n1, n3, skarn_side);
			rgh = 0.83;
		} else {
			float snow_vc = smoothstep(0.62, 0.80, vc.b) * smoothstep(0.04, 0.16, vc.b - vc.r * 0.85);
			float hush_k = smoothstep(88.0, 106.0, wp.x);
			float poly_rim = (1.0 - smoothstep(0.02, 0.09, vor.x)) * detail_fade * (1.0 - steep_k);
			vec3 tundra_c = mix(a2 * vec3(0.46, 0.62, 0.44), a1 * vec3(0.56, 0.54, 0.50), clamp(steep_k + poly_rim, 0.0, 1.0));
			vec3 hush_gran = mix(a1 * vec3(0.68, 0.70, 0.73), a3 * vec3(0.86, 0.87, 0.89), smoothstep(0.50, 0.76, macro_n));
			alb = mix(tundra_c, hush_gran, hush_k);
			if (snow_vc > 0.02) {
				float cryo_algae = smoothstep(0.56, 0.82, 0.55 * macro_n + 0.45 * fine_n);
				vec3 snow_c = mix(a4 * vec3(0.86, 0.90, 0.94), a3 * vec3(0.42, 0.76, 0.68), cryo_algae * 0.42);
				alb = mix(alb, snow_c, snow_vc * (1.0 - steep_k * 0.65));
			}
			nxy = mix(n1, n3, hush_k);
			rgh = 0.84;
		}

	} else {
		// 4. VEILED MOUNTAINS (`hall`, `gorge`, `kanopi`, `veilpass`, `southvale`)
		float peat_trail = smoothstep(0.08, 0.18, vc.r - vc.g);
		vec3 mb_wall = a1 * mix(vec3(0.40, 0.44, 0.42), vec3(0.54, 0.56, 0.52), vor.y);
		float wall_moss = smoothstep(0.35, 0.72, 0.5 + 0.5 * sin(wp.x * 0.09 + wp.z * 0.09 + macro_n * 4.5));
		mb_wall = mix(mb_wall, a2 * vec3(0.34, 0.56, 0.32), wall_moss * 0.55);

		vec3 moss_floor = a2 * mix(vec3(0.34, 0.58, 0.32), vec3(0.46, 0.68, 0.38), macro_n);
		alb = mix(moss_floor, mb_wall, steep_k);
		alb = mix(alb, a4 * vec3(0.34, 0.15, 0.11), peat_trail * (1.0 - steep_k));
		if (scree_snow > 0.02) {
			float prim = (1.0 - smoothstep(0.02, 0.09, vor.x)) * detail_fade;
			vec3 col_scree = mix(a4 * vec3(0.82, 0.86, 0.90), a1 * vec3(0.52, 0.53, 0.55), prim * 0.75);
			alb = mix(alb, col_scree, scree_snow * (1.0 - steep_k * 0.5));
		}
		nxy = mix(n2, n1, steep_k);
		rgh = mix(0.86, 0.81, steep_k);
	}

	alb = mix(alb, alb * clamp(vc * 2.15, vec3(0.58), vec3(1.42)), 0.38);
	float ao = mix(1.0, 0.74, clamp(cav * 1.15, 0.0, 1.0));
	vec3 n_pert = wr_safe_n(vec3(wn.x + nxy.x * 0.40, wn.y, wn.z + nxy.y * 0.40), wn);
	ALBEDO = clamp(alb * ao, vec3(0.02), vec3(0.92));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_pert, 0.0)).xyz);
	ROUGHNESS = clamp(rgh, 0.78, 0.95);
	METALLIC = 0.0;
	SPECULAR = 0.13;
}
