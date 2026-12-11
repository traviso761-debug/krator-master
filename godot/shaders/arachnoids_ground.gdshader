shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated Arachnoid Canyons 1K-PBR Radial Fe-Ti Flood-Basalt Colonnade, Chilled Jet-Black Vitrophyre
// Dike Hogbacks, Brick-Red Bole Contacts, Cream Outland-Tuff Ledges, Silica-Sulfur Fumarole Aprons &
// +4,784 m KFROST Periglacial Sorted Stone-Polygon Granite Felsenmeer Shader
// (`godot/shaders/arachnoids_ground.gdshader`).
// Strict zero-bioluminescence & matte-organic rules: zero EMISSION, dry roughness 0.76..0.95, vitrophyre >= 0.52.

#include "res://shaders/kcolour.gdshaderinc"

// 0=nexus, 1=fumarole, 2=ledges, 3=frostrim
uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// 1. Horizontal-Hexagonal Arch-Rift-Basalt (`rock.basalt.polygonal`)
uniform sampler2D basalt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D basalt_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D basalt_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. Chilled Glassy Jet-Black Obsidian-Vitrophyre Selvage (`rock.basalt.flowbanded`)
uniform sampler2D vitro_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D vitro_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D vitro_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Baked Brick-Red Contact Bole (`rock.laterite`)
uniform sampler2D bole_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bole_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bole_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Cream Outland-Tuff Ledges & Silica Sinter Aprons (`rock.tuff`)
uniform sampler2D tuff_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tuff_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tuff_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Frost-Sorted Granite Felsenmeer (`rock.granite.tor`)
uniform sampler2D granite_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D granite_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D granite_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 6. Warm Slot Seep-Moss & Sinter-Mat Biofilm (`bark.mossy`)
uniform sampler2D moss_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 ar_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 ar_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 ar_rot53(vec2 p) {
	return vec2(0.6018150 * p.x - 0.7986355 * p.y, 0.7986355 * p.x + 0.6018150 * p.y);
}

float ar_hash12(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float ar_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(ar_hash12(i), ar_hash12(i + vec2(1.0, 0.0)), u.x),
		mix(ar_hash12(i + vec2(0.0, 1.0)), ar_hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float ar_fbm(vec2 p, float salt) {
	return 0.54 * ar_vn(p, salt)
		+ 0.30 * ar_vn(ar_rot37(p) * 2.07 + 3.1, salt + 7.0)
		+ 0.16 * ar_vn(ar_rot53(p) * 4.19 - 1.7, salt + 13.0);
}

void ar_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = ar_rot37(wp_xz) * sc2 + vec2(0.37, 0.71);
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, ar_rot37(dpdx_xz) * sc2, ar_rot37(dpdy_xz) * sc2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, ar_rot37(dpdx_xz) * sc2, ar_rot37(dpdy_xz) * sc2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, ar_rot37(dpdx_xz) * sc2, ar_rot37(dpdy_xz) * sc2).r;
	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void ar_sample_cliff_tri(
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

// KFROST 16 m sorted stone-polygon border strictly for flat sub-zero ET frost-rim (`station_mode == 3`)
float ar_frost_polygon_border(vec2 wp_xz, out float out_cell_tone) {
	vec2 p = (wp_xz + vec2(ar_fbm(wp_xz * 0.04, 17.0) - 0.5, ar_fbm(wp_xz * 0.04 + 4.3, 23.0) - 0.5) * 4.2) / 16.0;
	vec2 n = floor(p);
	vec2 f = fract(p);
	float f1 = 8.0;
	float f2 = 8.0;
	vec2 best_id = n;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 cid = n + g;
			vec2 jit = vec2(ar_hash12(cid + 11.0), ar_hash12(cid + 37.0));
			vec2 o = g + 0.14 + 0.72 * jit - f;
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
	out_cell_tone = ar_hash12(best_id + 59.0);
	return 1.0 - smoothstep(0.04, 0.19, f2 - f1);
}

// Naturally eroded arch-rift-basalt colonnade & dike cliff geology: irregular multi-scale vertical prism ribs,
// deep erosional couloirs/fissures, and domain-warped lava-flow entablature benches (ZERO regular pillow/waffle grids!)
float ar_colonnade_cliff_field(vec3 p, out float out_joint) {
	vec2 rxz = ar_rot37(p.xz);
	float w_mac = (ar_fbm(rxz * 0.022, 67.0) - 0.5) * 12.0;
	float w_med = (ar_fbm(rxz * 0.075 + p.y * 0.032, 71.0) - 0.5) * 3.8;
	float yy = p.y + w_mac * 0.55 + w_med * 0.35;

	// Irregular vertical basalt cooling-column crag ribs (non-periodic C2-quintic ridge noise!)
	float col_1 = 1.0 - abs(ar_vn(vec2((rxz.x + rxz.y * 0.35) * 0.42 + w_med * 0.18, p.y * 0.022), 73.0) * 2.0 - 1.0);
	float col_2 = 1.0 - abs(ar_vn(vec2((rxz.x - rxz.y * 0.48) * 0.88 + w_med * 0.25, p.y * 0.045), 79.0) * 2.0 - 1.0);
	float prisms = smoothstep(0.14, 0.88, col_1 * 0.62 + col_2 * 0.38);

	// Domain-warped lava-flow unit & entablature benches (~26 m spacing, never short pillow tiles!)
	float flow_bench = smoothstep(0.18, 0.82, 0.5 + 0.5 * sin(yy * 0.24 + ar_fbm(rxz * 0.035, 83.0) * 3.4));

	// Deep vertical erosional couloirs & cooling diaclases
	float coul = 1.0 - abs(ar_vn(vec2(rxz.x * 0.075 + w_mac * 0.04, yy * 0.015), 89.0) * 2.0 - 1.0);
	out_joint = clamp(pow(clamp(1.0 - col_1, 0.0, 1.0), 4.0) * 0.52 + pow(clamp(1.0 - coul, 0.0, 1.0), 3.5) * 0.65, 0.0, 1.0);
	return clamp(0.58 * prisms + 0.42 * flow_bench - 0.32 * out_joint, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = ar_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	float px_3d = max(max(length(dpdx), length(dpdy)), dist * 0.0018);

	vec2 z_warp = vec2(ar_vn(v_wp.xz * 0.045, 11.0) - 0.5, ar_vn(v_wp.xz * 0.045 + 7.3, 13.0) - 0.5) * 8.0;
	vec3 base_vc = vec3(0.15, 0.16, 0.17);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz + z_warp - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	vec3 wn = ar_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float raw_wet = 0.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			wn = ar_safe_n(mix(wn, vec3(nxz.x, ny, nxz.y), 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
			raw_wet = nc.a * nc_edge;
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.14, 0.36, steep);
	float oct_b = smoothstep(0.24, 0.76, ar_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = ar_fbm(v_wp.xz * 0.016, 29.0);
	float det_fade = 1.0 - smoothstep(160.0, 580.0, dist);

	vec3 a_bs, a_vt, a_bl, a_tf, a_gr, a_ms;
	vec2 n_bs, n_vt, n_bl, n_tf, n_gr, n_ms;
	float r_bs, r_vt, r_bl, r_tf, r_gr, r_ms;

	ar_sample_dual(basalt_alb, basalt_nrm, basalt_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.4, oct_b, a_bs, n_bs, r_bs);
	ar_sample_dual(vitro_alb, vitro_nrm, vitro_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.8, oct_b, a_vt, n_vt, r_vt);
	ar_sample_dual(bole_alb, bole_nrm, bole_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.2, oct_b, a_bl, n_bl, r_bl);
	ar_sample_dual(tuff_alb, tuff_nrm, tuff_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.2, oct_b, a_tf, n_tf, r_tf);
	ar_sample_dual(granite_alb, granite_nrm, granite_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.6, oct_b, a_gr, n_gr, r_gr);
	ar_sample_dual(moss_alb, moss_nrm, moss_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.2, oct_b, a_ms, n_ms, r_ms);

	// Decode authored lithology masks from station `base_vc`
	float vitro_w = 1.0 - smoothstep(0.055, 0.095, max(base_vc.r, max(base_vc.g, base_vc.b)));
	float bole_w = smoothstep(0.10, 0.22, base_vc.r - base_vc.g) * (1.0 - smoothstep(0.42, 0.55, base_vc.g));
	float tuff_w = smoothstep(0.36, 0.50, min(base_vc.r, base_vc.g));
	float moss_w = smoothstep(0.03, 0.11, base_vc.g - max(base_vc.r, base_vc.b)) * (1.0 - cliff_w);

	vec3 col_basalt = a_bs * vec3(0.24, 0.25, 0.27) * (0.82 + 0.36 * mac_v);
	vec3 col_vitro = a_vt * vec3(0.085, 0.092, 0.105) * (0.84 + 0.32 * mac_v);
	vec3 col_bole = a_bl * vec3(0.56, 0.22, 0.15) * (0.84 + 0.32 * mac_v);
	vec3 col_tuff = a_tf * vec3(0.68, 0.62, 0.50) * (0.86 + 0.28 * mac_v);
	vec3 col_moss = a_ms * vec3(0.18, 0.42, 0.14) * (0.82 + 0.34 * mac_v);

	vec3 c = col_basalt;
	vec2 tn_ground = n_bs;
	float rough = 0.86;
	float spec = 0.12;
	float ao = clamp(cav, 0.28, 1.0);

	if (station_mode == 3) {
		// FROSTRIM (+4,784 m, ET): 16 m sorted stone-polygon granite felsenmeer pierced by black obsidian-vitrophyre dike hogbacks!
		float cell_t = 0.5;
		float ring_b = ar_frost_polygon_border(v_wp.xz, cell_t) * (1.0 - cliff_w) * (1.0 - vitro_w);
		vec3 gran_core = a_gr * mix(vec3(0.44, 0.43, 0.40), vec3(0.54, 0.52, 0.48), cell_t);
		vec3 gran_rim = a_bs * vec3(0.30, 0.30, 0.32);
		c = mix(gran_core, gran_rim, ring_b * 0.78);
		tn_ground = mix(n_gr, n_bs * 1.25, ring_b * 0.78);
		rough = mix(0.87, 0.83, ring_b);
		ao *= 1.0 - 0.16 * ring_b;
	} else if (station_mode == 1) {
		// FUMAROLE (+913 m): white silica sinter aprons, yellow sulfur fumarole throats & turquoise travertine pool rims
		float sulfur_w = smoothstep(0.22, 0.40, min(base_vc.r, base_vc.g) - base_vc.b);
		float sinter_w = tuff_w * (1.0 - sulfur_w);
		float trav_w = smoothstep(0.08, 0.18, base_vc.g - base_vc.r) * smoothstep(0.24, 0.36, base_vc.b);
		c = mix(c, a_tf * vec3(0.76, 0.74, 0.68), sinter_w * 0.88);
		c = mix(c, a_tf * vec3(0.78, 0.68, 0.18), sulfur_w * 0.90);
		c = mix(c, a_tf * vec3(0.32, 0.56, 0.50), trav_w * 0.82);
		tn_ground = mix(tn_ground, n_tf * 1.15, max(sinter_w, sulfur_w));
		rough = mix(rough, 0.82, max(sinter_w, sulfur_w));
	} else if (station_mode == 2) {
		// LEDGES (+1,629 m): cream outland-tuff colonnade stair-benches alternating with dark hex basalt
		c = mix(c, col_tuff, tuff_w * 0.88);
		tn_ground = mix(tn_ground, n_tf, tuff_w * 0.85);
	}

	// Apply brick-red contact bole, warm slot moss & glassy black vitrophyre dike selvages across all stations
	if (bole_w > 0.02) {
		c = mix(c, col_bole, bole_w * 0.84);
		tn_ground = mix(tn_ground, n_bl, bole_w * 0.80);
	}
	if (moss_w > 0.02 && station_mode != 3) {
		c = mix(c, col_moss, moss_w * 0.78);
		tn_ground = mix(tn_ground, n_ms, moss_w * 0.75);
		rough = mix(rough, 0.90, moss_w);
	}
	if (vitro_w > 0.02) {
		c = mix(c, col_vitro, vitro_w * 0.92);
		tn_ground = mix(tn_ground, n_vt * 1.15, vitro_w * 0.88);
		rough = mix(rough, 0.56, vitro_w * 0.85);
		spec = mix(spec, 0.20, vitro_w * 0.85);
	}

	// Steep arch-rift-basalt colonnade & dike cliff triplanar pass
	if (cliff_w > 0.005) {
		vec3 an = abs(wn);
		vec2 w_lat = vec2(an.x, an.z) / max(an.x + an.z, 1e-4);
		float joint = 0.0;
		float col_h = ar_colonnade_cliff_field(v_wp, joint);
		float nyq_c = 1.0 - smoothstep(0.45, 2.4, px_3d);
		if (nyq_c > 0.01) {
			float eps_c = clamp(px_3d * 0.85, 0.16, 0.55);
			float dj2;
			float gx = ar_colonnade_cliff_field(v_wp + vec3(eps_c, 0.0, 0.0), dj2) - col_h;
			float gy = ar_colonnade_cliff_field(v_wp + vec3(0.0, eps_c, 0.0), dj2) - col_h;
			float gz = ar_colonnade_cliff_field(v_wp + vec3(0.0, 0.0, eps_c), dj2) - col_h;
			vec3 grad = vec3(gx, gy, gz) / eps_c;
			grad -= wn * dot(grad, wn);
			wn = ar_safe_n(wn - grad * (0.85 * cliff_w * nyq_c), wn);
		}

		vec3 cl_a; vec2 cl_n; float cl_r;
		ar_sample_cliff_tri(basalt_alb, basalt_nrm, basalt_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.4, cl_a, cl_n, cl_r);

		vec3 cl_col = mix(vec3(0.15, 0.16, 0.18), vec3(0.28, 0.29, 0.31), col_h) * (0.58 + 0.84 * cl_a);
		// Interflow red bole horizon bands every ~46 m on deep colonnade walls
		float bole_band = smoothstep(0.90, 0.98, 0.5 + 0.5 * sin(v_wp.y * 0.135 + mac_v * 1.6)) * (1.0 - vitro_w);
		cl_col = mix(cl_col, col_bole * 0.92, max(bole_w * 0.75, bole_band * 0.68));
		if (vitro_w > 0.15) {
			cl_col = mix(cl_col, col_vitro * (0.78 + 0.42 * col_h), vitro_w * 0.88);
		}
		cl_col *= 1.0 - 0.44 * joint;

		// Warm slot seep-moss curtains on lower gorge ledges (`nexus` & `fumarole`)
		if (station_mode == 0 || station_mode == 1) {
			float seep_m = smoothstep(0.45, 0.82, wn.y) * (1.0 - smoothstep(710.0, 760.0, v_wp.y));
			cl_col = mix(cl_col, col_moss * 0.85, seep_m * 0.55);
		}

		c = mix(c, cl_col, cliff_w);
		wn = ar_safe_n(wn + vec3(cl_n.x * w_lat.y, cl_n.y, cl_n.x * w_lat.x) * (0.92 * cliff_w * det_fade), wn);
		rough = mix(rough, mix(0.84, 0.56, vitro_w), cliff_w);
		ao *= mix(1.0, clamp(1.0 - 0.42 * joint, 0.28, 1.0), cliff_w);
	} else {
		wn = ar_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * (0.34 * det_fade), wn);
	}

	// Damp river shut-in & step-pool margin (`rough >= 0.54`)
	float shore_damp = smoothstep(0.58, 0.95, raw_wet) * (1.0 - float(station_mode == 3));
	if (shore_damp > 0.01) {
		c *= mix(1.0, 0.70, shore_damp);
		rough = mix(rough, 0.55, shore_damp * 0.68);
		spec = mix(spec, 0.18, shore_damp * 0.60);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.0)));
	NORMAL = ar_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.52, 0.97);
	SPECULAR = clamp(spec, 0.08, 0.22);
	AO = clamp(ao, 0.18, 1.0);
	AO_LIGHT_AFFECT = 0.52;
}
