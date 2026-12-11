shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated 1K-PBR Drained Pre-Breach Lakebed, +640 m Calcite Bathtub Ring, Concrete Rubble &
// Rust-Garden Shader for Dam Basins (`godot/shaders/dambasins_ground.gdshader`):
//   0=`port`      (+900 m bone-dry cracked lacustrine harbor silt, +640 m calcite ring & iron-rust hull stains)
//   1=`graveyard` (+460 m West Notch dam-breach scour throat, broken concrete gravel & rust-streaked bars)
//   2=`east`      (+1,050 m Korona moat recession strandlines & lush humid hypertree rust-garden humus)
// Strict zero-bioluminescence & matte-organic rules: zero EMISSION, dry ground roughness 0.76..0.95.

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

// 1. Desiccated Lacustrine Harbor Silt & Mudcrack Loess (`rock.loess`)
uniform sampler2D silt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D silt_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D silt_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. White Calcite Bathtub-Ring Tufa & Shell Marl (`rock.gypsum.bedded`)
uniform sampler2D calc_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D calc_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D calc_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Iron-Oxide Hull-Rust Apron (`rock.laterite`)
uniform sampler2D rust_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rust_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rust_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Scoured Breach Bedrock & Concrete Megabreccia (`rock.megabreccia`)
uniform sampler2D conc_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D conc_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D conc_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Humid East-Moat Rust-Garden Moss & Hypertree Humus (`bark.mossy`)
uniform sampler2D moss_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 db_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 db_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

float db_hash12(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float db_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(db_hash12(i), db_hash12(i + vec2(1.0, 0.0)), u.x),
		mix(db_hash12(i + vec2(0.0, 1.0)), db_hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float db_fbm(vec2 p, float salt) {
	return 0.56 * db_vn(p, salt)
		+ 0.28 * db_vn(db_rot37(p) * 2.09 + 3.4, salt + 7.0)
		+ 0.16 * db_vn(db_rot37(p) * 4.21 - 2.1, salt + 13.0);
}

void db_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = db_rot37(wp_xz) * sc2 + vec2(0.35, 0.69);
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, db_rot37(dpdx_xz) * sc2, db_rot37(dpdy_xz) * sc2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, db_rot37(dpdx_xz) * sc2, db_rot37(dpdy_xz) * sc2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, db_rot37(dpdx_xz) * sc2, db_rot37(dpdy_xz) * sc2).r;
	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void db_sample_cliff_tri(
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

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = db_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);

	vec3 base_vc = vec3(0.46, 0.42, 0.34);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	vec3 wn = db_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float raw_wet = 0.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			wn = db_safe_n(mix(wn, vec3(nxz.x, ny, nxz.y), 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
			raw_wet = nc.a * nc_edge;
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.16, 0.40, steep);
	float oct_b = smoothstep(0.24, 0.76, db_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = db_fbm(v_wp.xz * 0.015, 29.0);
	float det_fade = 1.0 - smoothstep(160.0, 580.0, dist);

	vec3 a_sl, a_ca, a_rs, a_cn, a_ms;
	vec2 n_sl, n_ca, n_rs, n_cn, n_ms;
	float r_sl, r_ca, r_rs, r_cn, r_ms;
	db_sample_dual(silt_alb, silt_nrm, silt_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.2, oct_b, a_sl, n_sl, r_sl);
	db_sample_dual(calc_alb, calc_nrm, calc_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.0, oct_b, a_ca, n_ca, r_ca);
	db_sample_dual(rust_alb, rust_nrm, rust_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.8, oct_b, a_rs, n_rs, r_rs);
	db_sample_dual(conc_alb, conc_nrm, conc_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.6, oct_b, a_cn, n_cn, r_cn);
	db_sample_dual(moss_alb, moss_nrm, moss_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.8, oct_b, a_ms, n_ms, r_ms);

	// Desiccated lacustrine silt & polygonal mudcrack pattern (`port`, `graveyard`)
	float crack = smoothstep(0.88, 0.97, 0.5 + 0.5 * sin(v_wp.x * 1.15 + mac_v * 5.0) * cos(v_wp.z * 1.08 - mac_v * 4.5));
	vec3 c = mix(a_sl * vec3(0.54, 0.48, 0.39), a_ca * vec3(0.76, 0.73, 0.66), 0.24 * mac_v) * (1.0 - 0.16 * crack);
	vec2 tn_ground = n_sl;
	float rough = 0.89;

	float rust_stain = smoothstep(0.16, 0.32, base_vc.r - base_vc.b);
	float calcite_band = smoothstep(0.62, 0.78, min(base_vc.r, min(base_vc.g, base_vc.b)));

	if (station_mode == 1) {
		// GRAVEYARD (+460 m): scoured West Notch breach throat gravel, concrete debris & ship-jam rust!
		c = mix(a_cn * vec3(0.42, 0.40, 0.38), c, 0.42) * (0.85 + 0.28 * mac_v);
		tn_ground = mix(n_cn, n_sl, 0.45);
	} else if (station_mode == 2) {
		// EAST (+1,050 m): Korona moat recession strandlines & lush humid hypertree rust-garden moss!
		float green_w = smoothstep(0.06, 0.20, base_vc.g - base_vc.r);
		c = mix(c, a_ms * vec3(0.20, 0.38, 0.16) * (0.86 + 0.28 * mac_v), clamp(0.45 + green_w * 0.50, 0.0, 0.92));
		tn_ground = mix(n_sl, n_ms, 0.65);
		rough = 0.86;
	}

	if (rust_stain > 0.02) {
		c = mix(c, a_rs * vec3(0.56, 0.25, 0.14), rust_stain * 0.78);
		tn_ground = mix(tn_ground, n_rs, rust_stain * 0.7);
	}
	if (calcite_band > 0.02) {
		c = mix(c, a_ca * vec3(0.84, 0.82, 0.76), calcite_band * 0.85);
	}

	float ao = clamp(cav, 0.26, 1.0);
	if (cliff_w > 0.005) {
		vec3 an = abs(wn);
		vec2 w_lat = vec2(an.x, an.z) / max(an.x + an.z, 1e-4);
		vec3 cn_a, ca_a; vec2 cn_n, ca_n; float cn_r, ca_r;
		db_sample_cliff_tri(conc_alb, conc_nrm, conc_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.6, cn_a, cn_n, cn_r);
		db_sample_cliff_tri(calc_alb, calc_nrm, calc_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.2, ca_a, ca_n, ca_r);
		// Horizontal white calcite bathtub-ring strandlines etched onto harbor & canyon walls!
		float bath_ring = smoothstep(0.76, 0.95, 0.5 + 0.5 * sin(v_wp.y * 0.55));
		vec3 cl_col = mix(cn_a * vec3(0.38, 0.36, 0.34), ca_a * vec3(0.86, 0.84, 0.78), bath_ring * 0.78);
		c = mix(c, cl_col, cliff_w);
		wn = db_safe_n(wn + vec3(cn_n.x * w_lat.y, cn_n.y, cn_n.x * w_lat.x) * (0.84 * cliff_w * det_fade), wn);
		rough = mix(rough, 0.85, cliff_w);
	} else {
		wn = db_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * (0.34 * det_fade), wn);
	}

	float shore_damp = smoothstep(0.58, 0.95, raw_wet) * float(station_mode == 2);
	if (shore_damp > 0.01) {
		c *= mix(1.0, 0.72, shore_damp);
		rough = mix(rough, 0.56, shore_damp * 0.65);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.0)));
	NORMAL = db_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.54, 0.96);
	SPECULAR = 0.12;
	AO = clamp(ao, 0.24, 1.0);
	AO_LIGHT_AFFECT = 0.50;
}
