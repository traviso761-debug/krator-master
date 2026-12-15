shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated Clivobredos ("The Cliff Lungs") Multi-Zone 1K-PBR Impact-Wall Megabreccia, Frost-Sorted Paramo,
// Gunglomagos Breath-Meadow, Spiral Cloud-Belt, Sturzstrom Husk-Talus, Irrigated Terrace & Cassiterite Gravel Shader
// (`godot/shaders/clivobredos_ground.gdshader`).
// Binds 6 verified hydrated 1K (albedo + normal + roughness) PBR material sets directly onto `Terrain` and `FarTerrain`.
// Enforces the strict Clivobredos matte-organic & zero-bioluminescence rules: zero EMISSION, dry roughness 0.78..0.95,
// wet condensate collar / well roughness >= 0.54, SPECULAR <= 0.20.

#include "res://shaders/kcolour.gdshaderinc"

// 0=mouths, 1=bells, 2=stair, 3=husks, 4=mariobredos, 5=tin-flume
uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// 1. Impact-Crater Wall Megabreccia (`rock.megabreccia`)
uniform sampler2D rock_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. Lichen-Crusted Paramo & Cloud-Belt Rock Ledges (`rock.lichen.ledges`)
uniform sampler2D ledge_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ledge_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ledge_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Bryophyte Cloud-Moss, Hyperjungle Floor & Gunglomagos Breath-Meadow Turf (`bark.mossy`)
uniform sampler2D moss_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Golden-Olive Paramo Tussock Straw, Fibrous Humus & Cultivated Terrace Loam (`bark.coir`)
uniform sampler2D peat_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D peat_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D peat_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Dark Wet Condensate Apron, Uelos Well Rim & Stream Bed (`rock.wet.dark`)
uniform sampler2D wet_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wet_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wet_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 6. Angular Sturzstrom Husk-Landslide Talus & Gowld Bruk Cassiterite Gravel (`rock.rubble.sturzstrom`)
uniform sampler2D scree_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scree_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scree_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 cb_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 cb_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 cb_rot53(vec2 p) {
	return vec2(0.6018150 * p.x - 0.7986355 * p.y, 0.7986355 * p.x + 0.6018150 * p.y);
}

float cb_hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// C2-quintic value noise so finite-difference gradients never reveal grid lines
float cb_vn(vec2 p, float salt) {
	vec2 q = p + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = cb_hash12(i);
	float b = cb_hash12(i + vec2(1.0, 0.0));
	float c = cb_hash12(i + vec2(0.0, 1.0));
	float d = cb_hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float cb_fbm(vec2 p, float salt) {
	float v = 0.54 * cb_vn(p, salt);
	v += 0.30 * cb_vn(cb_rot37(p) * 2.07 + 3.1, salt + 7.0);
	v += 0.16 * cb_vn(cb_rot53(p) * 4.19 - 1.7, salt + 13.0);
	return v;
}

void cb_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	vec2 dx1 = dpdx_xz * inv_tile;
	vec2 dy1 = dpdy_xz * inv_tile;

	float sc2 = inv_tile * 0.41;
	vec2 uv2 = cb_rot37(wp_xz) * sc2 + vec2(0.37, 0.71);
	vec2 dx2 = cb_rot37(dpdx_xz) * sc2;
	vec2 dy2 = cb_rot37(dpdy_xz) * sc2;

	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dx1, dy1).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, dx2, dy2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dx1, dy1).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, dx2, dy2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dx1, dy1).r;
	float r2 = textureGrad(t_r, uv2, dx2, dy2).r;

	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void cb_sample_cliff_tri(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 p, vec2 w_lat, vec3 dpdx, vec3 dpdy, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv_zy = p.zy * inv_tile;
	vec2 uv_xy = p.xy * inv_tile;
	vec2 dx_zy = dpdx.zy * inv_tile, dy_zy = dpdy.zy * inv_tile;
	vec2 dx_xy = dpdx.xy * inv_tile, dy_xy = dpdy.xy * inv_tile;

	vec3 a_zy = k_tex(max(textureGrad(t_a, uv_zy, dx_zy, dy_zy).rgb, vec3(0.0)));
	vec3 a_xy = k_tex(max(textureGrad(t_a, uv_xy, dx_xy, dy_xy).rgb, vec3(0.0)));
	vec2 n_zy = textureGrad(t_n, uv_zy, dx_zy, dy_zy).rg * 2.0 - 1.0;
	vec2 n_xy = textureGrad(t_n, uv_xy, dx_xy, dy_xy).rg * 2.0 - 1.0;
	float r_zy = textureGrad(t_r, uv_zy, dx_zy, dy_zy).r;
	float r_xy = textureGrad(t_r, uv_xy, dx_xy, dy_xy).r;

	float sc2 = inv_tile * 0.39;
	vec2 uv_zy2 = cb_rot37(p.zy) * sc2 + vec2(0.41, 0.67);
	vec2 uv_xy2 = cb_rot37(p.xy) * sc2 + vec2(0.41, 0.67);
	vec3 a_zy2 = k_tex(max(textureGrad(t_a, uv_zy2, cb_rot37(dpdx.zy) * sc2, cb_rot37(dpdy.zy) * sc2).rgb, vec3(0.0)));
	vec3 a_xy2 = k_tex(max(textureGrad(t_a, uv_xy2, cb_rot37(dpdx.xy) * sc2, cb_rot37(dpdy.xy) * sc2).rgb, vec3(0.0)));
	vec2 n_zy2 = textureGrad(t_n, uv_zy2, cb_rot37(dpdx.zy) * sc2, cb_rot37(dpdy.zy) * sc2).rg * 2.0 - 1.0;
	vec2 n_xy2 = textureGrad(t_n, uv_xy2, cb_rot37(dpdx.xy) * sc2, cb_rot37(dpdy.xy) * sc2).rg * 2.0 - 1.0;

	vec3 a1 = a_zy * w_lat.x + a_xy * w_lat.y;
	vec3 a2 = a_zy2 * w_lat.x + a_xy2 * w_lat.y;
	out_a = mix(a1, a2, blend_w * 0.52);
	out_n = mix(n_zy * w_lat.x + n_xy * w_lat.y, n_zy2 * w_lat.x + n_xy2 * w_lat.y, blend_w * 0.52);
	out_r = r_zy * w_lat.x + r_xy * w_lat.y;
}

float cb_voronoi_joint(vec2 p, float salt, out vec2 out_cell_id) {
	vec2 n = floor(p);
	vec2 f = fract(p);
	float f1 = 8.0;
	float f2 = 8.0;
	vec2 best_id = n;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 cid = n + g;
			vec2 jit = vec2(
				cb_hash12(cid + vec2(salt, salt * 0.73)),
				cb_hash12(cid + vec2(salt * 1.37 + 19.1, salt * 2.11 + 7.3))
			);
			vec2 o = g + 0.10 + 0.80 * jit - f;
			float d = length(o);
			if (d < f1) {
				f2 = f1;
				f1 = d;
				best_id = cid;
			} else if (d < f2) {
				f2 = d;
			}
		}
	}
	out_cell_id = best_id;
	return f2 - f1;
}

// Wind-combed paramo tussock moorland, peaty seep hollows & frost-shattered gravel patches (`mouths`, `mariobredos`, `husks` rim)
float cb_paramo_polygon_field(vec2 p, out float out_stone_rim, out float out_lichen) {
	vec2 w = vec2(cb_fbm(p * 0.08, 17.0) - 0.5, cb_fbm(p * 0.08 + 5.7, 23.0) - 0.5) * 3.6;
	vec2 q = cb_rot37(p + w);

	// Natural organic frost-shattered gravel lenses & wind-scoured deflation hollows (zero Voronoi polygon grids!)
	float grav_mac = cb_fbm(p * 0.042, 31.0);
	float grav_med = cb_fbm(q * 0.19, 37.0);
	out_stone_rim = smoothstep(0.56, 0.80, grav_mac * 0.62 + grav_med * 0.38);

	// Wind-combed golden-olive tussock hummocks & cushion ridges
	float t1 = 1.0 - abs(cb_vn(vec2(q.x * 0.58, q.y * 0.82), 41.0) * 2.0 - 1.0);
	float t2 = cb_vn(cb_rot53(q) * 1.24, 43.0);
	float tuss = smoothstep(0.20, 0.86, t1 * 0.60 + t2 * 0.40) * (1.0 - out_stone_rim * 0.68);
	out_lichen = smoothstep(0.48, 0.80, cb_fbm(p * 0.26, 47.0)) * out_stone_rim;
	return clamp(tuss + out_stone_rim * 0.34, 0.0, 1.0);
}

// Hyperjungle & spiral cloud-belt bryophyte hummock + surface buttress-root vein relief (`bells`, `stair`, `tin-flume`)
float cb_forest_humus_field(vec2 p, out float out_root_vein) {
	vec2 w = vec2(cb_vn(p * 0.22, 53.0) - 0.5, cb_vn(p * 0.22 + 4.1, 59.0) - 0.5) * 0.95;
	vec2 q = p + w;
	float h1 = 1.0 - abs(cb_vn(q * 0.50, 61.0) * 2.0 - 1.0);
	float h2 = cb_vn(cb_rot37(q) * 0.94, 67.0);
	float hum = smoothstep(0.18, 0.88, h1 * 0.64 + h2 * 0.36);
	float rv1 = 1.0 - abs(cb_vn(cb_rot53(q) * 1.38, 71.0) * 2.0 - 1.0);
	out_root_vein = pow(clamp(rv1, 0.0, 1.0), 5.0) * smoothstep(0.34, 0.72, cb_vn(p * 0.16, 73.0));
	return clamp(hum + out_root_vein * 0.36, 0.0, 1.0);
}

// Natural eroded Outer-Wall megabreccia scarp geology: dipping impact-sheet strata benches, vertical erosional couloirs & breccia lenses
float cb_megabreccia_cliff_relief(vec3 p, out float out_fissure, out float out_clast_id) {
	vec2 rxz = cb_rot37(p.xz);
	float w_mac = (cb_fbm(rxz * 0.018, 79.0) - 0.5) * 16.0;
	float w_med = (cb_fbm(rxz * 0.068 + p.y * 0.032, 83.0) - 0.5) * 4.2;
	float yy = p.y + 0.055 * p.x - 0.038 * p.z + w_mac + w_med;

	// Multi-scale dipping impact-sheet strata & slump-bench ledges (zero Voronoi cobblestone cells!)
	float st_coarse = 0.5 + 0.5 * sin(yy * 0.19 + cb_fbm(rxz * 0.035, 89.0) * 3.8);
	float st_fine = 0.5 + 0.5 * sin(yy * 0.62 + cb_vn(rxz * 0.11 + yy * 0.04, 93.0) * 2.6);
	float bench = smoothstep(0.18, 0.82, st_coarse * 0.68 + st_fine * 0.32);

	// Natural irregular breccia lithology lenses (anorthositic/granitic vs dark shock-melt bands)
	out_clast_id = cb_fbm(vec2(rxz.x * 0.042 + w_med * 0.06, yy * 0.048), 97.0);
	float crag_rib = 1.0 - abs(cb_vn(vec2(rxz.x * 0.095 + w_med * 0.12, yy * 0.032), 101.0) * 2.0 - 1.0);

	// Deep vertical erosional couloirs & joint diaclases
	float coul_1 = 1.0 - abs(cb_vn(vec2(rxz.x * 0.055 + rxz.y * 0.035 + w_mac * 0.03, yy * 0.014), 103.0) * 2.0 - 1.0);
	float coul_2 = 1.0 - abs(cb_vn(vec2(rxz.x * 0.16 - rxz.y * 0.08 + w_med * 0.09, yy * 0.055), 107.0) * 2.0 - 1.0);
	float c_mask = smoothstep(0.36, 0.78, cb_fbm(rxz * 0.032 + yy * 0.018, 109.0));
	out_fissure = clamp(
		pow(clamp(1.0 - coul_1, 0.0, 1.0), 3.5) * 0.68 +
		pow(clamp(1.0 - coul_2, 0.0, 1.0), 4.0) * 0.52 * c_mask,
		0.0, 1.0
	);
	return clamp(0.54 * bench + 0.46 * smoothstep(0.15, 0.88, crag_rib) - 0.34 * out_fissure, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = cb_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	float px_3d = max(max(length(dpdx), length(dpdy)), dist * 0.0018);

	// 1. Base authored station vertex / far-terrain color
	vec2 z_warp = vec2(cb_vn(v_wp.xz * 0.045, 11.0) - 0.5, cb_vn(v_wp.xz * 0.045 + 7.3, 13.0) - 0.5) * 9.0;
	vec3 base_vc = vec3(0.16, 0.15, 0.12);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz + z_warp - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	// 2. Smooth heightfield normal, cavity AO & narrow shoreline water-proximity
	vec3 wn = cb_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float raw_wet = 0.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			vec3 nc_wn = cb_safe_n(vec3(nxz.x, ny, nxz.y), wn);
			wn = cb_safe_n(mix(wn, nc_wn, 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
			raw_wet = nc.a * nc_edge;
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.12, 0.34, steep);
	float scree_w = smoothstep(0.05, 0.16, steep) * (1.0 - smoothstep(0.26, 0.44, steep));

	float oct_b = smoothstep(0.24, 0.76, cb_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = cb_fbm(v_wp.xz * 0.014, 29.0);
	float det_fade = 1.0 - smoothstep(150.0, 560.0, dist);
	float micro_nyq = 1.0 - smoothstep(0.16, 0.65, px_3d);

	vec3 a_rock, a_ledge, a_moss, a_peat, a_wet, a_scree;
	vec2 n_rock, n_ledge, n_moss, n_peat, n_wet, n_scree;
	float r_rock, r_ledge, r_moss, r_peat, r_wet, r_scree;

	cb_sample_dual(rock_alb, rock_nrm, rock_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.8, oct_b, a_rock, n_rock, r_rock);
	cb_sample_dual(ledge_alb, ledge_nrm, ledge_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.0, oct_b, a_ledge, n_ledge, r_ledge);
	cb_sample_dual(moss_alb, moss_nrm, moss_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.3, oct_b, a_moss, n_moss, r_moss);
	cb_sample_dual(peat_alb, peat_nrm, peat_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.2, oct_b, a_peat, n_peat, r_peat);
	cb_sample_dual(wet_alb, wet_nrm, wet_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.6, oct_b, a_wet, n_wet, r_wet);
	cb_sample_dual(scree_alb, scree_nrm, scree_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.7, oct_b, a_scree, n_scree, r_scree);

	// Calibrated matte-organic Clivobredos material palettes
	vec3 col_breccia = mix(a_rock * vec3(0.46, 0.44, 0.42), a_ledge * vec3(0.42, 0.43, 0.39), 0.38) * (0.78 + 0.40 * mac_v);
	vec3 col_paramo_straw = mix(a_peat * vec3(0.54, 0.46, 0.25), a_moss * vec3(0.32, 0.38, 0.18), 0.35 + 0.25 * mac_v);
	vec3 col_paramo_hollow = a_peat * vec3(0.24, 0.20, 0.13);
	vec3 col_gunglomagos = mix(a_moss * vec3(0.22, 0.56, 0.16), a_moss * vec3(0.34, 0.64, 0.20), smoothstep(0.28, 0.74, mac_v));
	vec3 col_frost_straw = a_peat * vec3(0.64, 0.52, 0.29);
	vec3 col_hyper_humus = mix(a_peat * vec3(0.18, 0.14, 0.09), a_moss * vec3(0.16, 0.38, 0.12), smoothstep(0.26, 0.72, mac_v));
	vec3 col_cloud_moss = mix(a_moss * vec3(0.20, 0.44, 0.16), a_ledge * vec3(0.36, 0.40, 0.34), 0.28 * (1.0 - mac_v));
	vec3 col_sturzstrom = mix(a_scree * vec3(0.50, 0.47, 0.43), col_breccia, 0.42);
	vec3 col_wet_collar = a_wet * vec3(0.20, 0.21, 0.19);

	vec3 c = col_breccia;
	vec2 tn_ground = n_rock * 0.90;
	float rough = 0.88;
	float spec = 0.12;
	float ao = clamp(cav, 0.30, 1.0);

	// 3. Station-Specific Dedicated Ground Micro-Topography
	if (station_mode == 0 || station_mode == 4) {
		// MOUTHS (+3,001 m) & MARIOBREDOS (+3,120 m):
		// Frost-sorted paramo tussock & stone-ring polygons + vivid SE Gunglomagos breath-meadow plumes + wet collar mats!
		float st_rim = 0.0;
		float lich_w = 0.0;
		float p_rel = cb_paramo_polygon_field(v_wp.xz, st_rim, lich_w);
		if (micro_nyq > 0.01) {
			float ds, dl;
			float eps_p = 0.12;
			float px2 = cb_paramo_polygon_field(v_wp.xz + vec2(eps_p, 0.0), ds, dl) - p_rel;
			float pz2 = cb_paramo_polygon_field(v_wp.xz + vec2(0.0, eps_p), ds, dl) - p_rel;
			wn = cb_safe_n(wn - vec3(px2 / eps_p, 0.0, pz2 / eps_p) * (0.20 * micro_nyq * (1.0 - cliff_w)), wn);
		}

		vec3 tuss_c = mix(col_paramo_hollow, col_paramo_straw, p_rel);
		vec3 rim_c = mix(a_scree * vec3(0.38, 0.37, 0.35), a_ledge * vec3(0.46, 0.48, 0.42), lich_w);
		c = mix(tuss_c, rim_c, st_rim * 0.85);
		tn_ground = mix(mix(n_peat, n_moss, p_rel * 0.5), n_scree * 1.20, st_rim * 0.85);
		rough = mix(0.90, 0.86, st_rim);
		ao *= mix(0.70, 1.0, p_rel);

		// Vivid emerald SE Gunglomagos fall-out lawn & frost-killed rim (authored in base_vc green excess with organic fBm edge feathering!)
		float edge_jit = (cb_fbm(v_wp.xz * 0.14, 157.0) - 0.5) * 0.048;
		float green_ex = (base_vc.g - max(base_vc.r, base_vc.b)) + edge_jit;
		float lawn_k = smoothstep(0.020, 0.088, green_ex) * (1.0 - cliff_w);
		if (lawn_k > 0.01) {
			float rv_l = 0.0;
			float hum_l = cb_forest_humus_field(v_wp.xz * 1.15, rv_l);
			vec3 gl_col = mix(col_gunglomagos * 0.80, col_gunglomagos * 1.12, hum_l);
			c = mix(c, gl_col, lawn_k * 0.92);
			tn_ground = mix(tn_ground, n_moss * 1.15, lawn_k * 0.90);
			rough = mix(rough, 0.88, lawn_k);
		}
		float straw_rim = smoothstep(0.24, 0.28, base_vc.r + edge_jit * 0.6) * (1.0 - lawn_k) * (1.0 - cliff_w);
		if (straw_rim > 0.02) {
			c = mix(c, col_frost_straw, straw_rim * 0.55);
		}

		// Wet condensate collar aprons around live mouths (damp matte-dark flesh/stone, rough >= 0.56)
		float collar_w = 0.0;
		if (station_mode == 0) {
			collar_w = max(
				1.0 - smoothstep(5.5, 14.0, length(v_wp.xz - vec2(-8.0, -42.0))),
				1.0 - smoothstep(5.5, 13.5, length(v_wp.xz - vec2(118.0, -40.0)))
			) * (1.0 - cliff_w);
		} else {
			collar_w = (1.0 - smoothstep(6.5, 16.5, length(v_wp.xz - vec2(-14.0, -76.0)))) * (1.0 - cliff_w);
			// Compacted Talovolci cobble-earth hamlet yard + 4 stepped irrigated terrace loam beds (zero Voronoi tiles!)
			float yard_w = (1.0 - smoothstep(20.0, 36.0, length(v_wp.xz - vec2(-32.0, -28.0)))) * (1.0 - cliff_w);
			if (yard_w > 0.01) {
				float trample = cb_fbm(cb_rot37(v_wp.xz) * 0.34, 113.0);
				float cob = smoothstep(0.32, 0.76, cb_fbm(v_wp.xz * 1.35, 115.0));
				vec3 flag_c = mix(col_paramo_hollow * 1.15, mix(col_sturzstrom, a_ledge * vec3(0.42, 0.40, 0.36), 0.48), cob * (0.55 + 0.45 * trample));
				c = mix(c, flag_c, yard_w * 0.84);
				tn_ground = mix(tn_ground, mix(n_peat, n_scree, cob) * 1.10, yard_w * 0.85);
				rough = mix(rough, 0.88, yard_w);
			}
			float terr_w = (1.0 - smoothstep(30.0, 37.0, abs(v_wp.x - 30.0))) * (1.0 - smoothstep(28.0, 34.0, abs(v_wp.z + 6.0))) * (1.0 - cliff_w);
			if (terr_w > 0.01) {
				float furrow = 0.5 + 0.5 * sin(v_wp.x * 3.4 + cb_vn(v_wp.xz * 0.4, 119.0) * 1.2);
				vec3 loam_c = mix(a_peat * vec3(0.18, 0.15, 0.10), col_gunglomagos * 0.78, 0.35 + 0.42 * furrow);
				c = mix(c, loam_c, terr_w * 0.88);
				tn_ground = mix(tn_ground, mix(n_peat, n_moss, furrow) * 1.12, terr_w * 0.88);
				rough = mix(rough, 0.89, terr_w);
			}
		}
		if (collar_w > 0.01) {
			c = mix(c, col_wet_collar, collar_w * 0.88);
			tn_ground = mix(tn_ground, n_wet * 1.10, collar_w * 0.85);
			rough = mix(rough, 0.58, collar_w * 0.80);
			spec = mix(spec, 0.18, collar_w * 0.75);
		}
	} else if (station_mode == 1 || station_mode == 5) {
		// BELLS (+529 m Hyperjungle Scarp Foot) & TIN-FLUME (+740 m Gowld Bruk Cassiterite Placer Bench):
		float rv = 0.0;
		float hum = cb_forest_humus_field(v_wp.xz * 0.90, rv);
		if (micro_nyq > 0.01) {
			float drv;
			float eps_h = 0.14;
			float hx = cb_forest_humus_field((v_wp.xz + vec2(eps_h, 0.0)) * 0.90, drv) - hum;
			float hz = cb_forest_humus_field((v_wp.xz + vec2(0.0, eps_h)) * 0.90, drv) - hum;
			wn = cb_safe_n(wn - vec3(hx / eps_h, 0.0, hz / eps_h) * (0.22 * micro_nyq * (1.0 - cliff_w)), wn);
		}
		float leaf_m = smoothstep(0.42, 0.78, cb_fbm(v_wp.xz * 0.085, 127.0));
		vec3 flr_c = mix(col_hyper_humus, a_peat * vec3(0.28, 0.18, 0.095), leaf_m * 0.55);
		flr_c = mix(flr_c, col_cloud_moss, hum * 0.52);
		flr_c = mix(flr_c, a_peat * vec3(0.24, 0.16, 0.10), rv * 0.75);
		c = flr_c;
		tn_ground = mix(n_peat, n_moss, hum) * 1.12;
		rough = mix(0.85, 0.93, hum);
		ao *= mix(0.70, 1.0, hum);

		if (station_mode == 1) {
			// Wet sump drip-aprons under Live Bells #0 (-12, -6) and #1 (86, -2)
			float sump_w = max(
				1.0 - smoothstep(8.0, 17.5, length(v_wp.xz - vec2(-12.0, -6.0))),
				1.0 - smoothstep(7.2, 16.0, length(v_wp.xz - vec2(86.0, -2.0)))
			) * (1.0 - cliff_w);
			if (sump_w > 0.01) {
				c = mix(c, mix(col_wet_collar, col_cloud_moss * 0.68, 0.35), sump_w * 0.84);
				tn_ground = mix(tn_ground, n_wet * 1.15, sump_w * 0.80);
				rough = mix(rough, 0.60, sump_w * 0.75);
			}
		} else {
			// Gowld Bruk heavy black-cassiterite & granite cobble placer gravel bar along stream!
			float st_x = -22.0 + 16.0 * sin(v_wp.z * 0.015);
			float bar_w = (1.0 - smoothstep(8.5, 21.0, abs(v_wp.x - st_x))) * (1.0 - smoothstep(18.0, 38.0, v_wp.z - 42.0)) * (1.0 - cliff_w);
			if (bar_w > 0.01) {
				float tin_streak = smoothstep(0.46, 0.80, cb_fbm(vec2(v_wp.x * 0.32, v_wp.z * 0.09), 131.0));
				vec3 grav_c = mix(a_scree * vec3(0.44, 0.41, 0.38), a_wet * vec3(0.16, 0.165, 0.18), tin_streak * 0.76);
				c = mix(c, grav_c, bar_w * 0.92);
				tn_ground = mix(tn_ground, n_scree * 1.30, bar_w * 0.90);
				rough = mix(rough, mix(0.84, 0.64, tin_streak), bar_w);
			}
		}
	} else if (station_mode == 2) {
		// STAIR (+2,023 m Spiral Cloud-Belt Slump Benches & Twin Megabreccia Ravines):
		float rv_s = 0.0;
		float hum_s = cb_forest_humus_field(v_wp.xz, rv_s);
		if (micro_nyq > 0.01) {
			float drv2;
			float eps_s = 0.14;
			float sx = cb_forest_humus_field(v_wp.xz + vec2(eps_s, 0.0), drv2) - hum_s;
			float sz = cb_forest_humus_field(v_wp.xz + vec2(0.0, eps_s), drv2) - hum_s;
			wn = cb_safe_n(wn - vec3(sx / eps_s, 0.0, sz / eps_s) * (0.20 * micro_nyq * (1.0 - cliff_w)), wn);
		}
		float rav1 = exp(-pow((v_wp.x - (-16.0 + 9.0 * sin(v_wp.z * 0.013))) / 19.0, 2.0));
		float rav2 = exp(-pow((v_wp.x - (48.0 + 7.0 * cos(v_wp.z * 0.015))) / 15.0, 2.0));
		float chute_k = clamp(max(rav1, rav2), 0.0, 1.0);

		vec3 bench_c = mix(col_hyper_humus * 1.15, col_cloud_moss, 0.35 + 0.65 * hum_s);
		bench_c = mix(bench_c, a_peat * vec3(0.28, 0.20, 0.12), rv_s * 0.70);
		vec3 chute_c = mix(col_sturzstrom, col_wet_collar * 1.25, 0.38);
		c = mix(bench_c, chute_c, chute_k * 0.82);
		tn_ground = mix(mix(n_peat, n_moss, hum_s) * 1.10, n_scree * 1.25, chute_k * 0.82);
		rough = mix(0.90, 0.84, chute_k);
		ao *= mix(0.72, 1.0, hum_s);
	} else {
		// HUSKS (+2,380 m Sturzstrom Megabreccia Landslide Chute & Intact Eastern Levtobredos Buttress):
		float z_rim_h = 92.0 + 12.0 * sin(v_wp.x * 0.012);
		float on_plat = smoothstep(4.0, -8.0, z_rim_h - v_wp.z);

		// Natural multi-octave Sturzstrom rock-avalanche debris ridges & downslope scree streaks (zero Voronoi tiles!)
		vec2 q_tal = cb_rot37(v_wp.xz);
		float r_tal1 = 1.0 - abs(cb_vn(vec2(v_wp.x * 0.22 + (cb_vn(v_wp.xz * 0.06, 137.0) - 0.5) * 2.5, v_wp.z * 0.085), 139.0) * 2.0 - 1.0);
		float r_tal2 = cb_fbm(q_tal * 0.34, 141.0);
		float blk_v = cb_fbm(v_wp.xz * 0.075, 143.0);
		float clast_edge = smoothstep(0.18, 0.86, r_tal1 * 0.58 + r_tal2 * 0.42);

		if (micro_nyq > 0.01 && on_plat < 0.85) {
			float eps_t = 0.14;
			float rx_p = 1.0 - abs(cb_vn(vec2((v_wp.x + eps_t) * 0.22, v_wp.z * 0.085), 139.0) * 2.0 - 1.0);
			float rz_p = 1.0 - abs(cb_vn(vec2(v_wp.x * 0.22, (v_wp.z + eps_t) * 0.085), 139.0) * 2.0 - 1.0);
			float tx = smoothstep(0.18, 0.86, rx_p * 0.58 + cb_fbm(cb_rot37(v_wp.xz + vec2(eps_t, 0.0)) * 0.34, 141.0) * 0.42) - clast_edge;
			float tz = smoothstep(0.18, 0.86, rz_p * 0.58 + cb_fbm(cb_rot37(v_wp.xz + vec2(0.0, eps_t)) * 0.34, 141.0) * 0.42) - clast_edge;
			wn = cb_safe_n(wn - vec3(tx / eps_t, 0.0, tz / eps_t) * (0.18 * micro_nyq * (1.0 - cliff_w)), wn);
		}

		vec3 talus_blk = mix(col_sturzstrom * (0.80 + 0.36 * blk_v), a_ledge * vec3(0.46, 0.44, 0.38), 0.34 * blk_v);
		// Pioneer bryophyte moss colonizing sheltered talus hollows + shredded bone-pale huscos debris streaks
		float tal_moss = smoothstep(0.54, 0.84, cb_fbm(v_wp.xz * 0.11, 147.0)) * (1.0 - clast_edge * 0.5);
		talus_blk = mix(talus_blk, col_cloud_moss * 0.85, tal_moss * 0.46);
		float husk_shred = exp(-pow((v_wp.x + 12.0) / 56.0, 2.0)) * smoothstep(0.58, 0.86, cb_fbm(v_wp.xz * 0.16, 149.0));
		talus_blk = mix(talus_blk, a_peat * vec3(0.68, 0.64, 0.54), husk_shred * 0.48);
		vec3 talus_c = mix(col_breccia * 0.60, talus_blk, clast_edge);

		float sr_h = 0.0, li_h = 0.0;
		float pr_h = cb_paramo_polygon_field(v_wp.xz, sr_h, li_h);
		vec3 plat_c = mix(mix(col_paramo_hollow, col_paramo_straw, pr_h), col_breccia, sr_h * 0.80);

		// SE Gunglomagos breath-meadow plume downwind of taboo Levtobredos Mirror Lung (64, 82)
		float g_ex_h = base_vc.g - max(base_vc.r, base_vc.b);
		float mir_lawn = smoothstep(0.025, 0.09, g_ex_h) * on_plat;
		plat_c = mix(plat_c, col_gunglomagos, mir_lawn * 0.90);

		c = mix(talus_c, plat_c, on_plat);
		tn_ground = mix(n_scree * 1.28, mix(n_peat, n_moss, mir_lawn), on_plat);
		rough = mix(0.88, 0.90, on_plat);
		ao *= mix(mix(0.68, 1.0, clast_edge), 1.0, on_plat);
	}

	// Blend angular sturzstrom talus scree onto intermediate slope toes
	if (scree_w > 0.03) {
		c = mix(c, col_sturzstrom, scree_w * 0.74);
		tn_ground = mix(tn_ground, n_scree * 1.24, scree_w * 0.75);
		rough = mix(rough, 0.89, scree_w * 0.75);
	}

	if (det_fade > 0.01 && cliff_w < 0.98) {
		float flat_n_amp = 0.84 * det_fade * (1.0 - cliff_w);
		wn = cb_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * flat_n_amp, wn);
	}

	// 4. Impact-Wall Megabreccia Cliff Triplanar & 4-Step POM (`cliff_w > 0.02`)
	if (cliff_w > 0.02) {
		vec2 w2 = abs(wn.xz);
		w2 *= w2;
		w2 *= w2;
		vec2 w_lat = w2 / max(w2.x + w2.y, 1e-4);

		vec3 p_cliff = v_wp;
		float pom_w = (1.0 - smoothstep(32.0, 96.0, dist)) * cliff_w;
		if (pom_w > 0.01) {
			vec3 v_dir = cb_safe_n(-v_cam_rel, wn);
			float ndv = max(dot(wn, v_dir), 0.24);
			vec3 t_step = (v_dir - wn * dot(v_dir, wn)) / ndv * (0.32 * pom_w / 4.0);
			vec3 cur_p = v_wp;
			float df, dc;
			for (int s = 0; s < 4; s++) {
				float d_h = 1.0 - cb_megabreccia_cliff_relief(cur_p, df, dc);
				if (float(s) * 0.25 >= d_h) break;
				cur_p -= t_step;
			}
			p_cliff = cur_p;
		}

		float fissure = 0.0;
		float clast_id = 0.5;
		float h_c = cb_megabreccia_cliff_relief(p_cliff, fissure, clast_id);
		float nyq_c = 1.0 - smoothstep(0.45, 2.5, px_3d);
		if (nyq_c > 0.01) {
			float eps_c = clamp(px_3d * 0.85, 0.16, 0.55);
			float df2, dc2;
			float gx = cb_megabreccia_cliff_relief(p_cliff + vec3(eps_c, 0.0, 0.0), df2, dc2) - h_c;
			float gy = cb_megabreccia_cliff_relief(p_cliff + vec3(0.0, eps_c, 0.0), df2, dc2) - h_c;
			float gz = cb_megabreccia_cliff_relief(p_cliff + vec3(0.0, 0.0, eps_c), df2, dc2) - h_c;
			vec3 grad = vec3(gx, gy, gz) / eps_c;
			grad -= wn * dot(grad, wn);
			wn = cb_safe_n(wn - grad * (0.90 * cliff_w * nyq_c), wn);
		}

		vec3 cl_a; vec2 cl_n; float cl_r;
		cb_sample_cliff_tri(rock_alb, rock_nrm, rock_rgh, p_cliff, w_lat, dpdx, dpdy, 1.0 / 4.0, oct_b, cl_a, cl_n, cl_r);

		// Angular impact-breccia clast lithology contrast (pale anorthosite/granite clasts in dark shock-melt matrix!)
		vec3 matrix_col = vec3(0.15, 0.145, 0.14);
		vec3 clast_warm = vec3(0.36, 0.32, 0.27);
		vec3 clast_cool = vec3(0.28, 0.30, 0.32);
		vec3 lith = mix(matrix_col, mix(clast_cool, clast_warm, smoothstep(0.25, 0.85, clast_id)), smoothstep(0.22, 0.65, h_c));
		vec3 rock_col = lith * (0.64 + 0.86 * cl_a) * (0.78 + 0.40 * h_c);
		rock_col *= 1.0 - 0.45 * fissure;

		// Cloud-belt & lower-scarp bryophyte moss shelves (`1,050..2,350 m` & lower scarp toes)
		float moss_alt = smoothstep(500.0, 750.0, p_cliff.y) * (1.0 - smoothstep(2250.0, 2650.0, p_cliff.y));
		float shelf = smoothstep(0.58, 0.86, wn.y) * cliff_w * (0.35 + 0.65 * moss_alt);
		rock_col = mix(rock_col, col_cloud_moss * 0.86, shelf * 0.68);

		c = mix(c, rock_col, cliff_w);
		wn = cb_safe_n(wn + vec3(cl_n.x * w_lat.y, cl_n.y, cl_n.x * w_lat.x) * (0.95 * cliff_w * det_fade), wn);
		rough = mix(rough, clamp(0.80 + 0.14 * cl_r, 0.76, 0.95), cliff_w);
		ao *= mix(1.0, clamp(1.0 - 0.42 * fissure - 0.22 * (1.0 - h_c), 0.28, 1.0), cliff_w);
	}

	// 5. Tightly-bounded shoreline dampness right at uelos spring / stream contact (`rough >= 0.56`)
	float shore_damp = smoothstep(0.62, 0.96, raw_wet) * (1.0 - cliff_w * 0.6);
	if (shore_damp > 0.01) {
		c *= mix(1.0, 0.72, shore_damp);
		rough = mix(rough, 0.56, shore_damp * 0.65);
		spec = mix(spec, 0.18, shore_damp * 0.60);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.0)));
	NORMAL = cb_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.54, 0.97);
	SPECULAR = clamp(spec, 0.08, 0.20);
	AO = clamp(ao, 0.18, 1.0);
	AO_LIGHT_AFFECT = 0.52;
}
