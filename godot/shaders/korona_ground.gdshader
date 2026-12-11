shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated Korona Multi-Province 1K-PBR Tepui, Peat-Bog, Rainforest-Humus, Desert-Wadi & Cryo-Table Ground Shader
// (`godot/shaders/korona_ground.gdshader`).
// Binds 6 verified hydrated 1K (albedo + normal + roughness) PBR material sets directly so `Terrain` and `FarTerrain`
// share rich, non-repeating, matte-organic micro-topography across all 9 Korona stations with zero LFS fallback blankness
// and zero glossy wet-plastic sheen.

#include "res://shaders/kcolour.gdshaderinc"

uniform int station_mode = 0; // 0=summit, 1=sima, 2=hollow, 3=planthell, 4=basin, 5=gorge, 6=trench, 7=hoar, 8=silkhead
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-240.0, -240.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(241.0, 241.0);

// 1. Dark Precambrian Tepui Orthoquartzite (`rock.quartzite.tepui`)
uniform sampler2D rock_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. Crustose Lichen-Dappled Rock-Table Pavement (`rock.lichen.circles`)
uniform sampler2D pave_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pave_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pave_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Fibrous Acid Sphagnum-Peat Hag Mat (`bark.coir`)
uniform sampler2D peat_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D peat_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D peat_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Deep Bryophyte Moss & Sub-Canopy Humus (`bark.mossy`)
uniform sampler2D moss_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Cross-Bedded Red-Arkose Wadi Sand & Slickrock (`rock.sandstone.bedded.red`)
uniform sampler2D arid_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arid_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arid_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 6. Angular Talus Scree, Volcanic Clasts & Frost-Shattered Fellfield (`rock.rubble.sturzstrom`)
uniform sampler2D scree_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scree_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scree_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 kr_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 kr_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 kr_rot53(vec2 p) {
	return vec2(0.6018150 * p.x - 0.7986355 * p.y, 0.7986355 * p.x + 0.6018150 * p.y);
}

float kr_hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float kr_vn(vec2 p, float salt) {
	vec2 q = p + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = kr_hash12(i);
	float b = kr_hash12(i + vec2(1.0, 0.0));
	float c = kr_hash12(i + vec2(0.0, 1.0));
	float d = kr_hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float kr_fbm(vec2 p, float salt) {
	float v = 0.54 * kr_vn(p, salt);
	v += 0.30 * kr_vn(kr_rot37(p) * 2.07 + 3.1, salt + 7.0);
	v += 0.16 * kr_vn(kr_rot53(p) * 4.19 - 1.7, salt + 13.0);
	return v;
}

// Dual-grid irrational-angle (`37 deg`) planar 1K PBR sampler: eliminates periodic tiling across open ground
void kr_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	vec2 dx1 = dpdx_xz * inv_tile;
	vec2 dy1 = dpdy_xz * inv_tile;

	float sc2 = inv_tile * 0.43;
	vec2 uv2 = kr_rot37(wp_xz) * sc2 + vec2(0.37, 0.71);
	vec2 dx2 = kr_rot37(dpdx_xz) * sc2;
	vec2 dy2 = kr_rot37(dpdy_xz) * sc2;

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

// Dual-scale SPIR-V-safe (`w2*w2`) world-triplanar cliff sampler
void kr_sample_cliff_tri(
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
	vec2 uv_zy2 = kr_rot37(p.zy) * sc2 + vec2(0.41, 0.67);
	vec2 uv_xy2 = kr_rot37(p.xy) * sc2 + vec2(0.41, 0.67);
	vec3 a_zy2 = k_tex(max(textureGrad(t_a, uv_zy2, kr_rot37(dpdx.zy) * sc2, kr_rot37(dpdy.zy) * sc2).rgb, vec3(0.0)));
	vec3 a_xy2 = k_tex(max(textureGrad(t_a, uv_xy2, kr_rot37(dpdx.xy) * sc2, kr_rot37(dpdy.xy) * sc2).rgb, vec3(0.0)));
	vec2 n_zy2 = textureGrad(t_n, uv_zy2, kr_rot37(dpdx.zy) * sc2, kr_rot37(dpdy.zy) * sc2).rg * 2.0 - 1.0;
	vec2 n_xy2 = textureGrad(t_n, uv_xy2, kr_rot37(dpdx.xy) * sc2, kr_rot37(dpdy.xy) * sc2).rg * 2.0 - 1.0;

	vec3 a1 = a_zy * w_lat.x + a_xy * w_lat.y;
	vec3 a2 = a_zy2 * w_lat.x + a_xy2 * w_lat.y;
	out_a = mix(a1, a2, blend_w * 0.52);
	out_n = mix(n_zy * w_lat.x + n_xy * w_lat.y, n_zy2 * w_lat.x + n_xy2 * w_lat.y, blend_w * 0.52);
	out_r = r_zy * w_lat.x + r_xy * w_lat.y;
}

// Jittered 2D Voronoi cell F1/F2 edge distance (`F2 - F1`: 0 on irregular polygon fracture joint .. >0.5 inside slab center)
float kr_voronoi_joint(vec2 p, float salt, out vec2 out_cell_id) {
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
				kr_hash12(cid + vec2(salt, salt * 0.73)),
				kr_hash12(cid + vec2(salt * 1.37 + 19.1, salt * 2.11 + 7.3))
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

// Irregular Precambrian Roraima orthoquartzite bedrock slab & weathered grike-fissure field:
// Zero rectilinear grid! Combines multi-scale jittered Voronoi rock polygons + sporadic domain-warped fracture crevices
// that pinch closed across intact bedrock tables and widen into mossy/peat-filled grikes only in weathered pockets.
float kr_tepui_clint_field(vec2 p, out float out_lichen) {
	vec2 w = vec2(kr_fbm(p * 0.085, 17.0) - 0.5, kr_fbm(p * 0.085 + 6.3, 23.0) - 0.5) * 4.2;
	vec2 q = kr_rot37(p + w);

	vec2 cid_mac;
	vec2 cid_sub;
	// Primary 5.8 m irregular polygonal orthoquartzite slabs
	float e_mac = kr_voronoi_joint(q * 0.172, 11.0, cid_mac);
	// Secondary 2.4 m internal sub-fractures present only on ~42% of weathered blocks
	float e_sub = kr_voronoi_joint(kr_rot53(q) * 0.41 + 3.7, 29.0, cid_sub);
	float sub_gate = smoothstep(0.52, 0.78, kr_hash12(cid_mac + vec2(43.0, 17.0)));

	// Variable grike aperture so joints pinch into hairline rock seams across half the slab field!
	float open_mac = 0.025 + 0.145 * smoothstep(0.28, 0.76, kr_fbm(p * 0.075, 31.0));
	float open_sub = 0.055 * sub_gate * smoothstep(0.40, 0.78, kr_vn(p * 0.16, 37.0));

	float clint_mac = smoothstep(0.012, open_mac, e_mac);
	float clint_sub = mix(1.0, smoothstep(0.008, max(open_sub, 0.02), e_sub), sub_gate * 0.75);
	float clint = clint_mac * clint_sub;

	// Per-block elevation offset & shallow weathered rain-pan micro-relief
	float blk_step = 0.86 + 0.14 * kr_hash12(cid_mac + vec2(7.1, 13.9));
	float pan = kr_fbm(q * 0.55, 41.0);
	out_lichen = smoothstep(0.46, 0.80, kr_fbm(p * 0.21 + cid_mac * 0.13, 47.0)) * smoothstep(0.35, 0.85, clint);
	return clamp(clint * blk_step * (0.84 + 0.16 * pan), 0.0, 1.0);
}

// Raised fibrous sphagnum-peat hummock & root-vein micro-topography (0 in dark peat hollow .. 1 on mossy hag crown)
float kr_peat_hummock_field(vec2 p, out float out_root_vein) {
	vec2 w = vec2(kr_vn(p * 0.22, 53.0) - 0.5, kr_vn(p * 0.22 + 4.1, 59.0) - 0.5) * 0.95;
	vec2 q = p + w;
	float h1 = 1.0 - abs(kr_vn(q * 0.52, 61.0) * 2.0 - 1.0);
	float h2 = kr_vn(kr_rot37(q) * 0.92, 67.0);
	float hum = smoothstep(0.18, 0.88, h1 * 0.64 + h2 * 0.36);
	// Sinuate buttress/bog surface root veins
	float rv1 = 1.0 - abs(kr_vn(kr_rot53(q) * 1.45, 71.0) * 2.0 - 1.0);
	out_root_vein = pow(clamp(rv1, 0.0, 1.0), 5.0) * smoothstep(0.35, 0.72, kr_vn(p * 0.16, 73.0));
	return clamp(hum + out_root_vein * 0.35, 0.0, 1.0);
}

// Stepped Roraima orthoquartzite cliff relief (0..1)
float kr_cliff_relief(vec3 p, out float out_fissure, out float out_bed) {
	vec2 rxz = kr_rot37(p.xz);
	float w_mac = (kr_vn(rxz * 0.028, 79.0) - 0.5) * 6.5;
	float w_med = (kr_vn(rxz * 0.095 + p.y * 0.05, 83.0) - 0.5) * 2.2;
	float yy = p.y + 0.05 * p.x - 0.04 * p.z + w_mac + w_med;

	// Horizontal Roraima sandstone bedding benches with crisp chamfered lips
	float s_cyc = yy * 0.22 + kr_vn(rxz * 0.06, 89.0) * 1.2;
	float s_fr = fract(s_cyc);
	float bench = smoothstep(0.06, 0.32, s_fr) * (1.0 - smoothstep(0.68, 0.94, s_fr));
	out_bed = kr_vn(vec2(yy * 0.16, rxz.x * 0.03), 97.0);

	// Blocky vertical orthoquartzite joint columns & fracture chutes
	float r1 = 1.0 - abs(kr_vn(vec2(rxz.x * 0.14 + w_med * 0.16, yy * 0.09), 101.0) * 2.0 - 1.0);
	float r2 = 1.0 - abs(kr_vn(vec2(rxz.y * 0.27 - yy * 0.07, yy * 0.22), 103.0) * 2.0 - 1.0);
	float crag = smoothstep(0.08, 0.92, r1) * 0.58 + smoothstep(0.08, 0.92, r2) * 0.42;
	float c_mask = smoothstep(0.42, 0.80, kr_vn(rxz * 0.055 + yy * 0.03, 107.0));
	out_fissure = clamp((pow(clamp(1.0 - r1, 0.0, 1.0), 4.0) * 0.75 + pow(clamp(1.0 - r2, 0.0, 1.0), 5.0) * 0.55) * c_mask, 0.0, 1.0);
	return clamp(0.44 * bench + 0.56 * crag - 0.30 * out_fissure, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = kr_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	float px_3d = max(max(length(dpdx), length(dpdy)), dist * 0.0018);

	// 1. Base authored station vertex / far-terrain color
	vec2 z_warp = vec2(kr_vn(v_wp.xz * 0.045, 11.0) - 0.5, kr_vn(v_wp.xz * 0.045 + 7.3, 13.0) - 0.5) * 10.0;
	vec3 base_vc = vec3(0.14, 0.13, 0.12);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz + z_warp - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	// 2. Smooth heightfield normal, cavity AO & narrow shoreline water-proximity
	vec3 wn = kr_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float raw_wet = 0.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			vec3 nc_wn = kr_safe_n(vec3(nxz.x, ny, nxz.y), wn);
			wn = kr_safe_n(mix(wn, nc_wn, 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
			raw_wet = nc.a * nc_edge;
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.11, 0.32, steep);
	float scree_w = smoothstep(0.05, 0.15, steep) * (1.0 - smoothstep(0.24, 0.42, steep));

	// Dual-grid macro blend weight
	float oct_b = smoothstep(0.24, 0.76, kr_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = kr_fbm(v_wp.xz * 0.014, 29.0);
	float det_fade = 1.0 - smoothstep(140.0, 520.0, dist);
	float micro_nyq = 1.0 - smoothstep(0.16, 0.65, px_3d);

	// Sample needed 1K PBR sets cleanly
	vec3 a_rock, a_pave, a_peat, a_moss, a_arid, a_scree;
	vec2 n_rock, n_pave, n_peat, n_moss, n_arid, n_scree;
	float r_rock, r_pave, r_peat, r_moss, r_arid, r_scree;

	kr_sample_dual(rock_alb, rock_nrm, rock_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.4, oct_b, a_rock, n_rock, r_rock);
	kr_sample_dual(pave_alb, pave_nrm, pave_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.8, oct_b, a_pave, n_pave, r_pave);
	kr_sample_dual(peat_alb, peat_nrm, peat_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.1, oct_b, a_peat, n_peat, r_peat);
	kr_sample_dual(moss_alb, moss_nrm, moss_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.3, oct_b, a_moss, n_moss, r_moss);
	kr_sample_dual(arid_alb, arid_nrm, arid_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.2, oct_b, a_arid, n_arid, r_arid);
	kr_sample_dual(scree_alb, scree_nrm, scree_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.6, oct_b, a_scree, n_scree, r_scree);

	// Color-calibrated, authentic material surfaces (strictly matte-organic roughness; desaturated charcoal-slate Roraima orthoquartzite!)
	float rock_lum = dot(a_rock, vec3(0.30, 0.59, 0.11));
	vec3 rock_neut = mix(vec3(rock_lum), a_rock, 0.20);
	vec3 col_ortho = rock_neut * vec3(0.31, 0.315, 0.345) * (0.76 + 0.42 * mac_v);
	float pave_lum = dot(a_pave, vec3(0.30, 0.59, 0.11));
	vec3 col_lichen = mix(col_ortho, mix(vec3(pave_lum), a_pave, 0.45) * vec3(0.40, 0.43, 0.37), 0.58);
	vec3 col_peat_dark = a_peat * vec3(0.14, 0.11, 0.085) * (0.80 + 0.36 * mac_v);
	vec3 col_sphagnum = mix(a_moss * vec3(0.24, 0.39, 0.15), a_peat * vec3(0.32, 0.22, 0.11), 0.35 * kr_vn(v_wp.xz * 0.18, 37.0));
	vec3 col_humus = mix(a_peat * vec3(0.19, 0.14, 0.09), a_moss * vec3(0.18, 0.34, 0.13), smoothstep(0.32, 0.72, mac_v));
	vec3 col_meadow = mix(a_moss * vec3(0.24, 0.46, 0.16), a_peat * vec3(0.28, 0.23, 0.14), 0.24 * (1.0 - mac_v));
	vec3 col_arkose = mix(a_arid * vec3(0.72, 0.44, 0.27), a_scree * vec3(0.54, 0.36, 0.24), smoothstep(0.45, 0.78, mac_v));
	vec3 col_halite = mix(a_arid * vec3(0.82, 0.80, 0.75), vec3(0.78, 0.76, 0.72), 0.55);

	vec3 c = col_ortho;
	vec2 tn_ground = n_rock * 0.85;
	float rough = 0.88;
	float spec = 0.12;
	float ao = clamp(cav, 0.30, 1.0);

	// 3. Station-Specific Dedicated Ground Micro-Topography & Province Blending
	if (station_mode == 0 || station_mode == 8 || (station_mode == 1 && v_wp.y > 1835.0)) {
		// SUMMIT (+1,960 m), SILKHEAD (+3,620 m) & SIMA UPPER RIM:
		// Jointed Precambrian orthoquartzite grike-and-clint slab pavement + crustose lichen + bog/silt pockets!
		float lich_w = 0.0;
		float clint = kr_tepui_clint_field(v_wp.xz, lich_w);
		float grike = 1.0 - clint;

		// Finite-difference slab bevel normals so every orthoquartzite block edge catches crisp oblique light!
		if (micro_nyq > 0.01) {
			float dl;
			float eps_p = 0.11;
			float cx = kr_tepui_clint_field(v_wp.xz + vec2(eps_p, 0.0), dl) - clint;
			float cz = kr_tepui_clint_field(v_wp.xz + vec2(0.0, eps_p), dl) - clint;
			wn = kr_safe_n(wn - vec3(cx / eps_p, 0.0, cz / eps_p) * (0.20 * micro_nyq * (1.0 - cliff_w)), wn);
		}

		vec3 slab_col = mix(col_ortho, col_lichen, lich_w * 0.72);
		// Subtle weathered iron-manganese rind along irregular joint shoulders (never orange tile borders!)
		float rim_band = smoothstep(0.42, 0.78, clint) * (1.0 - smoothstep(0.78, 0.96, clint));
		slab_col = mix(slab_col, col_ortho * vec3(1.12, 0.94, 0.84), rim_band * 0.32);

		// Mix dark wet quartzite joint gravel with sporadic mossy grike turf so crevices look irregular & natural
		float moss_in_grike = smoothstep(0.36, 0.74, kr_fbm(v_wp.xz * 0.14, 49.0));
		vec3 grike_col = mix(col_ortho * 0.52, mix(col_peat_dark, col_sphagnum, 0.46), moss_in_grike);
		c = mix(grike_col, slab_col, clint);
		tn_ground = mix(n_moss * 0.95, mix(n_rock, n_pave, lich_w), clint);
		rough = mix(0.92, clamp(0.80 + 0.14 * r_rock, 0.78, 0.95), clint);
		ao *= mix(0.62, 1.0, clint);

		// Summit leached bog & rainbow-fan silt pockets (from vertex color green/warm bias)
		float bog_pocket = smoothstep(0.018, 0.065, base_vc.g - base_vc.b) * (1.0 - cliff_w);
		if (bog_pocket > 0.02) {
			float rv_s = 0.0;
			float hum_s = kr_peat_hummock_field(v_wp.xz, rv_s);
			vec3 bp_col = mix(col_peat_dark, col_sphagnum, hum_s);
			c = mix(c, bp_col, bog_pocket * 0.88);
			tn_ground = mix(tn_ground, mix(n_peat, n_moss, hum_s), bog_pocket * 0.85);
			rough = mix(rough, 0.90, bog_pocket);
		}
	} else if (station_mode == 1 || station_mode == 2) {
		// SIMA REFUGIUM FLOOR & HOLLOW QUAKING ACID PEAT BOG:
		// Raised sphagnum-moss hummocks, dark matte-velvet peat-muck hollows, and crushed-quartzite Ham-cairn causeway!
		float rv = 0.0;
		float hum = kr_peat_hummock_field(v_wp.xz, rv);
		if (micro_nyq > 0.01) {
			float drv;
			float eps_h = 0.14;
			float hx = kr_peat_hummock_field(v_wp.xz + vec2(eps_h, 0.0), drv) - hum;
			float hz = kr_peat_hummock_field(v_wp.xz + vec2(0.0, eps_h), drv) - hum;
			wn = kr_safe_n(wn - vec3(hx / eps_h, 0.0, hz / eps_h) * (0.24 * micro_nyq * (1.0 - cliff_w)), wn);
		}
		// Crimson sundew/sphagnum blush on high bog hummocks
		float ruby_moss = smoothstep(0.62, 0.92, hum) * smoothstep(0.45, 0.80, kr_vn(v_wp.xz * 0.19, 113.0));
		vec3 hag_top = mix(col_sphagnum, a_peat * vec3(0.40, 0.14, 0.10), ruby_moss * 0.55);
		c = mix(col_peat_dark * 0.82, hag_top, hum);
		tn_ground = mix(n_peat, n_moss, hum) * 1.10;
		rough = mix(0.86, 0.94, hum);
		ao *= mix(0.68, 1.0, hum);

		// Hollow safe Ham-cairn causeway (authored brighter stone-grey in base_vc!)
		if (station_mode == 2) {
			float path_w = smoothstep(0.11, 0.19, dot(base_vc, vec3(0.3333))) * (1.0 - cliff_w);
			if (path_w > 0.02) {
				vec3 path_stone = mix(a_scree * vec3(0.38, 0.36, 0.33), col_lichen, 0.45);
				c = mix(c, path_stone, path_w * 0.90);
				tn_ground = mix(tn_ground, n_scree * 1.15, path_w * 0.90);
				rough = mix(rough, 0.88, path_w);
			}
		}
	} else if (station_mode == 3) {
		// PLANT HELL (-1,490 m, 1.93 atm):
		// Sub-canopy rainforest humus, tangled surface buttress-root veins, damp fallen-leaf tannins,
		// Obsidian Pancake Dome #1 volcanic-glass scree apron, and compacted KT7 milking compound pad!
		float rv_p = 0.0;
		float hum_p = kr_peat_hummock_field(v_wp.xz * 0.85, rv_p);
		if (micro_nyq > 0.01) {
			float drv2;
			float eps_p2 = 0.14;
			float px2 = kr_peat_hummock_field((v_wp.xz + vec2(eps_p2, 0.0)) * 0.85, drv2) - hum_p;
			float pz2 = kr_peat_hummock_field((v_wp.xz + vec2(0.0, eps_p2)) * 0.85, drv2) - hum_p;
			wn = kr_safe_n(wn - vec3(px2 / eps_p2, 0.0, pz2 / eps_p2) * (0.22 * micro_nyq * (1.0 - cliff_w)), wn);
		}
		float leaf_patch = smoothstep(0.44, 0.78, kr_fbm(v_wp.xz * 0.09, 127.0));
		vec3 litter_col = mix(col_humus, a_peat * vec3(0.30, 0.17, 0.085), leaf_patch * 0.65);
		litter_col = mix(litter_col, col_sphagnum * 0.85, hum_p * 0.48);
		litter_col = mix(litter_col, a_peat * vec3(0.24, 0.16, 0.10), rv_p * 0.75);
		c = litter_col;
		tn_ground = mix(n_peat, n_moss, hum_p) * 1.12;
		rough = mix(0.85, 0.93, hum_p);
		ao *= mix(0.72, 1.0, hum_p);

		// Obsidian Pancake Dome #1 & frothy perlite talus apron (`(-255, -245)`, `r < 265 m`)
		float d_dome = length(v_wp.xz - vec2(-255.0, -245.0));
		float dome_apron = 1.0 - smoothstep(185.0, 265.0, d_dome);
		if (dome_apron > 0.01) {
			float perlite_swirl = smoothstep(0.52, 0.82, kr_fbm(v_wp.xz * 0.075 + v_wp.y * 0.09, 131.0));
			vec3 obs_clast = mix(a_rock * vec3(0.13, 0.135, 0.155), a_scree * vec3(0.48, 0.46, 0.44), perlite_swirl * 0.72);
			c = mix(c, obs_clast, dome_apron * 0.92);
			tn_ground = mix(tn_ground, n_scree * 1.25, dome_apron * 0.92);
			rough = mix(rough, mix(0.58, 0.88, perlite_swirl), dome_apron);
		}

		// Staked KT7 Carnivore-Milking Compound compacted earth & obsidian-grit pad (`(-56, +62)`, `r < 32 m`)
		float pad_w = 1.0 - smoothstep(18.0, 32.0, length(v_wp.xz - vec2(-56.0, 62.0)));
		if (pad_w > 0.01) {
			vec3 pad_earth = mix(a_peat * vec3(0.26, 0.20, 0.14), a_scree * vec3(0.30, 0.26, 0.22), 0.52);
			c = mix(c, pad_earth, pad_w * 0.85);
			tn_ground = mix(tn_ground, n_scree * 0.95, pad_w * 0.85);
			rough = mix(rough, 0.90, pad_w);
		}
	} else if (station_mode == 4) {
		// BASIN (+379 m Fertile Tiers' Lake Shore + Leached SW Sphagnum Bog):
		float bog_d = length(v_wp.xz - vec2(-96.0, 78.0));
		float sw_bog = 1.0 - smoothstep(34.0, 56.0, bog_d);
		float shore_shingle = 1.0 - smoothstep(379.15, 380.4, v_wp.y);

		float m_patch = kr_fbm(v_wp.xz * 0.065, 137.0);
		vec3 meadow = mix(col_meadow, a_moss * vec3(0.32, 0.50, 0.18), smoothstep(0.35, 0.75, m_patch));
		vec3 shingle = mix(a_scree * vec3(0.36, 0.34, 0.30), col_ortho * 1.15, 0.45);
		c = mix(meadow, shingle, shore_shingle * 0.78);
		tn_ground = mix(n_moss * 1.05, n_scree * 1.20, shore_shingle * 0.78);
		rough = mix(0.90, 0.84, shore_shingle);

		if (sw_bog > 0.01) {
			float rv_b = 0.0;
			float hum_b = kr_peat_hummock_field(v_wp.xz, rv_b);
			c = mix(c, mix(col_peat_dark, col_sphagnum, hum_b), sw_bog * 0.92);
			tn_ground = mix(tn_ground, mix(n_peat, n_moss, hum_b), sw_bog * 0.90);
			rough = mix(rough, 0.90, sw_bog);
		}
	} else if (station_mode == 5) {
		// GORGE (-380 m Rain-Shadow Red-Arkose Desert Wadi + Single Leached Oasis Collar at `(10, -12)`):
		float sp_d = length(v_wp.xz - vec2(10.0, -12.0));
		float oasis_w = 1.0 - smoothstep(23.0, 43.0, sp_d);

		// Erg sand sheet vs coarse arkose cobble pavement mosaic + asymmetric eolian wind-ripples (`0.58 m`)
		float reg_w = smoothstep(0.46, 0.76, kr_fbm(v_wp.xz * 0.028, 149.0));
		c = mix(col_arkose, a_scree * vec3(0.48, 0.30, 0.20), reg_w * 0.75);
		tn_ground = mix(n_arid * 0.95, n_scree * 1.25, reg_w * 0.75);
		rough = mix(0.87, 0.92, reg_w);

		float rip_fade = (1.0 - smoothstep(40.0, 145.0, dist)) * micro_nyq * (1.0 - reg_w * 0.8) * (1.0 - oasis_w) * (1.0 - cliff_w);
		if (rip_fade > 0.02) {
			vec2 wdir = normalize(vec2(0.38, 0.925));
			float ru = dot(v_wp.xz, wdir) / 0.58 + (kr_vn(v_wp.xz * 0.30, 151.0) - 0.5) * 1.25;
			float rf = fract(ru);
			float rp = rf < 0.68 ? smoothstep(0.0, 1.0, rf / 0.68) : 1.0 - smoothstep(0.0, 1.0, (rf - 0.68) / 0.32);
			float rg = (rf < 0.68 ? 1.4 : -3.0) * 0.055;
			wn = kr_safe_n(wn - vec3(wdir.x * rg, 0.0, wdir.y * rg) * rip_fade, wn);
			c *= 1.0 + rip_fade * 0.07 * (rp - 0.5) * 2.0;
		}

		if (oasis_w > 0.01) {
			float rv_g = 0.0;
			float hum_g = kr_peat_hummock_field(v_wp.xz, rv_g);
			c = mix(c, mix(col_peat_dark, col_sphagnum, hum_g), oasis_w * 0.94);
			tn_ground = mix(tn_ground, mix(n_peat, n_moss, hum_g) * 1.10, oasis_w * 0.92);
			rough = mix(rough, 0.89, oasis_w);
		}
	} else if (station_mode == 6) {
		// TRENCH (+1,620 m Orographic Knife-Crest Divide):
		// Jointed black orthoquartzite crest (`|dx| <= 34 m`), lush cloud-seep moss/peat west (`dx < -34 m`),
		// dry red-arkose talus & sand east (`34 < dx < 385 m`), and polygonal halite salt pan (`dx > 385 m`)!
		float ridge_x = 18.0 * sin(v_wp.z * 0.011);
		float dx = v_wp.x - ridge_x;
		float w_west = smoothstep(-22.0, -48.0, dx);
		float w_east = smoothstep(22.0, 48.0, dx);
		float w_salt = smoothstep(370.0, 410.0, dx);
		float w_crest = clamp(1.0 - w_west - w_east, 0.0, 1.0);

		float lich_t = 0.0;
		float clint_t = kr_tepui_clint_field(v_wp.xz, lich_t);
		vec3 crest_c = mix(col_peat_dark, mix(col_ortho, col_lichen, lich_t * 0.7), clint_t);

		float rv_t = 0.0;
		float hum_t = kr_peat_hummock_field(v_wp.xz, rv_t);
		vec3 west_c = mix(col_peat_dark, col_sphagnum, 0.35 + 0.65 * hum_t);

		vec3 east_c = mix(col_arkose, a_scree * vec3(0.50, 0.34, 0.22), 0.55);
		// Polygonal salt-thrust ridges on far east playa
		if (w_salt > 0.01) {
			vec2 qp = v_wp.xz * 0.42 + vec2(kr_vn(v_wp.xz * 0.14, 157.0), kr_vn(v_wp.xz * 0.14 + 3.9, 163.0)) * 0.8;
			float pr = smoothstep(0.78, 0.96, max(abs(fract(qp.x) - 0.5) * 2.0, abs(fract(qp.y) - 0.5) * 2.0));
			east_c = mix(east_c, col_halite * (1.0 + 0.14 * pr), w_salt);
		}

		c = crest_c * w_crest + west_c * w_west + east_c * w_east;
		tn_ground = n_rock * w_crest + n_moss * w_west + n_scree * w_east;
		rough = 0.88 * w_crest + 0.91 * w_west + 0.89 * w_east;
		ao *= mix(1.0, mix(0.66, 1.0, clint_t), w_crest);
	} else {
		// HOAR (+3,760 m Cryo Frost-Shattered Fellfield Stone-Ring Polygons & Wind-Scoured Granular Rime-Snow Drifts):
		vec2 cid_hoar;
		vec2 h_warp = vec2(kr_vn(v_wp.xz * 0.14, 167.0) - 0.5, kr_vn(v_wp.xz * 0.14 + 5.1, 173.0) - 0.5) * 1.4;
		float e_hoar = kr_voronoi_joint((v_wp.xz + h_warp) * 0.38, 61.0, cid_hoar);
		float stone_ring = 1.0 - smoothstep(0.02, 0.18, e_hoar);

		if (micro_nyq > 0.01) {
			vec2 dcid;
			float eps_hr = 0.10;
			float srx = (1.0 - smoothstep(0.02, 0.18, kr_voronoi_joint((v_wp.xz + vec2(eps_hr, 0.0) + h_warp) * 0.38, 61.0, dcid))) - stone_ring;
			float srz = (1.0 - smoothstep(0.02, 0.18, kr_voronoi_joint((v_wp.xz + vec2(0.0, eps_hr) + h_warp) * 0.38, 61.0, dcid))) - stone_ring;
			wn = kr_safe_n(wn - vec3(srx / eps_hr, 0.0, srz / eps_hr) * (0.16 * micro_nyq * (1.0 - cliff_w)), wn);
		}

		vec3 fell_center = mix(col_ortho * 1.08, a_scree * vec3(0.32, 0.33, 0.35), 0.45);
		vec3 fell_rim = mix(a_scree * vec3(0.24, 0.25, 0.28), col_lichen * 0.92, 0.35);
		vec3 fell_col = mix(fell_center, fell_rim, stone_ring);

		// Wind-scoured granular rime-snow drifts settling in polygon hollows while frost-heaved stone rings poke through!
		float snow_auth = smoothstep(0.28, 0.58, dot(base_vc, vec3(0.299, 0.587, 0.114)));
		float drift_mod = kr_fbm(v_wp.xz * 0.075, 179.0);
		float sastrugi = kr_vn(vec2(v_wp.x * 0.55 + v_wp.z * 0.18, v_wp.z * 1.35), 183.0);
		float snow_k = clamp(snow_auth * smoothstep(0.30, 0.72, drift_mod + 0.14 * sastrugi) * (1.0 - stone_ring * 0.68) * (1.0 - cliff_w * 0.84), 0.0, 1.0);
		vec3 rime_col = mix(vec3(0.68, 0.74, 0.82), vec3(0.84, 0.88, 0.93), sastrugi);
		c = mix(fell_col, rime_col, snow_k);
		tn_ground = mix(mix(n_rock * 1.05, n_scree * 1.35, stone_ring), n_pave * 0.60, snow_k);
		rough = mix(0.89, 0.83, snow_k);
		ao *= mix(1.0 - 0.24 * stone_ring, 0.94 + 0.06 * sastrugi, snow_k);
	}

	// Blend angular talus scree clasts onto intermediate 16..34 deg slope toes
	if (scree_w > 0.03) {
		vec3 talus_c = mix(c, a_scree * (station_mode == 5 ? vec3(0.52, 0.33, 0.22) : vec3(0.34, 0.33, 0.33)), 0.72);
		c = mix(c, talus_c, scree_w * 0.80);
		tn_ground = mix(tn_ground, n_scree * 1.25, scree_w * 0.80);
		rough = mix(rough, 0.90, scree_w * 0.80);
	}

	// Apply planar tangent normal perturbation on non-cliff ground
	if (det_fade > 0.01 && cliff_w < 0.98) {
		float flat_n_amp = 0.82 * det_fade * (1.0 - cliff_w);
		wn = kr_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * flat_n_amp, wn);
	}

	// 4. Stepped Roraima Orthoquartzite / Arkose / Obsidian Cliff Triplanar & 4-Step POM (`cliff_w > 0.02`)
	if (cliff_w > 0.02) {
		vec2 w2 = abs(wn.xz);
		w2 *= w2;
		w2 *= w2;
		vec2 w_lat = w2 / max(w2.x + w2.y, 1e-4);

		vec3 p_cliff = v_wp;
		float pom_w = (1.0 - smoothstep(30.0, 90.0, dist)) * cliff_w;
		if (pom_w > 0.01) {
			vec3 v_dir = kr_safe_n(-v_cam_rel, wn);
			float ndv = max(dot(wn, v_dir), 0.24);
			vec3 t_step = (v_dir - wn * dot(v_dir, wn)) / ndv * (0.30 * pom_w / 4.0);
			vec3 cur_p = v_wp;
			float df, db;
			for (int s = 0; s < 4; s++) {
				float d_h = 1.0 - kr_cliff_relief(cur_p, df, db);
				if (float(s) * 0.25 >= d_h) break;
				cur_p -= t_step;
			}
			p_cliff = cur_p;
		}

		float fissure = 0.0;
		float bed = 0.5;
		float h_c = kr_cliff_relief(p_cliff, fissure, bed);
		float nyq_c = 1.0 - smoothstep(0.45, 2.5, px_3d);
		if (nyq_c > 0.01) {
			float eps_c = clamp(px_3d * 0.85, 0.15, 0.55);
			float df2, db2;
			float gx = kr_cliff_relief(p_cliff + vec3(eps_c, 0.0, 0.0), df2, db2) - h_c;
			float gy = kr_cliff_relief(p_cliff + vec3(0.0, eps_c, 0.0), df2, db2) - h_c;
			float gz = kr_cliff_relief(p_cliff + vec3(0.0, 0.0, eps_c), df2, db2) - h_c;
			vec3 grad = vec3(gx, gy, gz) / eps_c;
			grad -= wn * dot(grad, wn);
			wn = kr_safe_n(wn - grad * (0.90 * cliff_w * nyq_c), wn);
		}

		vec3 cl_a; vec2 cl_n; float cl_r;
		if (station_mode == 5) {
			kr_sample_cliff_tri(arid_alb, arid_nrm, arid_rgh, p_cliff, w_lat, dpdx, dpdy, 1.0 / 3.8, oct_b, cl_a, cl_n, cl_r);
		} else {
			kr_sample_cliff_tri(rock_alb, rock_nrm, rock_rgh, p_cliff, w_lat, dpdx, dpdy, 1.0 / 3.6, oct_b, cl_a, cl_n, cl_r);
		}

		float dip_y = p_cliff.y + 0.010 * (0.62 * p_cliff.x - 0.78 * p_cliff.z) + (kr_vn(p_cliff.xz * 0.012, 191.0) - 0.5) * 9.0;
		float b_idx = fract(dip_y * 0.058 + kr_vn(vec2(dip_y * 0.09, 2.7), 193.0) * 0.32);
		vec3 wall_dark = (station_mode == 5) ? vec3(0.36, 0.16, 0.10) : vec3(0.11, 0.105, 0.115);
		vec3 wall_band = (station_mode == 5) ? vec3(0.64, 0.36, 0.20) : vec3(0.25, 0.21, 0.18);
		vec3 wall_rust = vec3(0.42, 0.20, 0.11);

		vec3 strat = mix(wall_dark, wall_band, smoothstep(0.16, 0.52, b_idx));
		float rust_seam = (1.0 - smoothstep(0.02, 0.11, abs(b_idx - 0.74)));
		strat = mix(strat, wall_rust, rust_seam * 0.75);
		vec3 rock_col = strat * (0.62 + 0.85 * cl_a) * (0.76 + 0.42 * h_c);
		rock_col *= 1.0 - 0.46 * fissure;

		// Hoar frozen blue seep-line streaks on cliff face
		if (station_mode == 7 && p_cliff.z > 176.0) {
			float ice_col_w = exp(-pow((p_cliff.x - 22.0) / 18.0, 2.0)) + exp(-pow((p_cliff.x + 58.0) / 14.0, 2.0));
			rock_col = mix(rock_col, vec3(0.42, 0.64, 0.82), clamp(ice_col_w, 0.0, 0.88));
		}
		// Mossy micro-ledges on humid stations
		if (station_mode != 5 && station_mode != 7) {
			float shelf = smoothstep(0.64, 0.88, wn.y) * cliff_w;
			rock_col = mix(rock_col, col_sphagnum * 0.85, shelf * 0.65);
		}

		c = mix(c, rock_col, cliff_w);
		wn = kr_safe_n(wn + vec3(cl_n.x * w_lat.y, cl_n.y, cl_n.x * w_lat.x) * (0.95 * cliff_w * det_fade), wn);
		rough = mix(rough, clamp(0.80 + 0.14 * cl_r, 0.74, 0.95), cliff_w);
		ao *= mix(1.0, clamp(1.0 - 0.42 * fissure - 0.22 * (1.0 - h_c), 0.28, 1.0), cliff_w);
	}

	// 5. Tightly-bounded shoreline dampness ONLY right at water contact (`raw_wet > 0.62`), NEVER shiny plastic (`rough >= 0.56`)!
	float shore_damp = smoothstep(0.62, 0.96, raw_wet) * (1.0 - cliff_w * 0.6);
	if (shore_damp > 0.01) {
		c *= mix(1.0, 0.72, shore_damp);
		rough = mix(rough, 0.56, shore_damp * 0.65);
		spec = mix(spec, 0.20, shore_damp * 0.60);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.0)));
	NORMAL = kr_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.54, 0.97);
	SPECULAR = clamp(spec, 0.08, 0.22);
	AO = clamp(ao, 0.18, 1.0);
	AO_LIGHT_AFFECT = 0.52;
}
