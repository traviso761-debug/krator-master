shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated Painted Highlands 1K-PBR Folded Danxia Red-Sandstone, 10-Bed Polychrome Bentonite Badlands,
// Rilled Popcorn-Clay Slopes, Polygonal Superbloom Playa & Seasonal Snow/Bloom/Straw Shader
// (`godot/shaders/paintedhighlands_ground.gdshader`).
// Strict matte-organic & zero-bioluminescence rules: zero EMISSION, dry roughness 0.78..0.95, wet roughness >= 0.54.

#include "res://shaders/kcolour.gdshaderinc"

// 0=stripes, 1=bloom, 2=canyon, 3=cliff
uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// Seasonal PAINTED_BLOOM clock uniforms (`0..1`)
uniform float u_snow = 0.0;
uniform float u_melt = 0.20;
uniform float u_bloom = 0.85;
uniform float u_straw = 0.12;

// 1. Danxia Cross-Bedded Red Sandstone (`rock.sandstone.bedded.red`)
uniform sampler2D danxia_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D danxia_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D danxia_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. Banded Bentonite Badland Clay (`rock.badland.bedded`)
uniform sampler2D badland_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D badland_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D badland_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Syncline Playa Silt & Loess (`rock.loess`)
uniform sampler2D playa_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D playa_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D playa_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Wadi & Flash-Flood Cobble Bed (`rock.rock_wall_11`)
uniform sampler2D cobble_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cobble_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cobble_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Steppe Bunchgrass & Superbloom Meadow Turf (`bark.coir`)
uniform sampler2D turf_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 6. Seep-Moss & Hanging-Garden Apron (`bark.mossy`)
uniform sampler2D moss_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 ph_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 ph_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 ph_rot53(vec2 p) {
	return vec2(0.6018150 * p.x - 0.7986355 * p.y, 0.7986355 * p.x + 0.6018150 * p.y);
}

float ph_hash12(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float ph_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(ph_hash12(i), ph_hash12(i + vec2(1.0, 0.0)), u.x),
		mix(ph_hash12(i + vec2(0.0, 1.0)), ph_hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float ph_fbm(vec2 p, float salt) {
	return 0.54 * ph_vn(p, salt)
		+ 0.30 * ph_vn(ph_rot37(p) * 2.07 + 3.1, salt + 7.0)
		+ 0.16 * ph_vn(ph_rot53(p) * 4.19 - 1.7, salt + 13.0);
}

void ph_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	vec2 dx1 = dpdx_xz * inv_tile;
	vec2 dy1 = dpdy_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = ph_rot37(wp_xz) * sc2 + vec2(0.37, 0.71);
	vec2 dx2 = ph_rot37(dpdx_xz) * sc2;
	vec2 dy2 = ph_rot37(dpdy_xz) * sc2;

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

void ph_sample_cliff_tri(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 p, vec2 w_lat, vec3 dpdx, vec3 dpdy, float inv_tile, float blend_w,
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

// 10-bed polychrome badland bentonite-clay strata (`KSTRATA` `badland`: pink, grey, cream, maroon, gold, mauve, greengrey, ash, lignite, celadonite-teal)
vec3 ph_polychrome_bed_col(float strat_y, out int out_bed_idx) {
	vec3 beds[10] = vec3[10](
		vec3(0.46, 0.25, 0.22), // 0: pink-rose bentonite
		vec3(0.38, 0.36, 0.34), // 1: dove-grey clay
		vec3(0.54, 0.47, 0.36), // 2: cream ash-marl
		vec3(0.32, 0.14, 0.15), // 3: deep maroon mudstone
		vec3(0.50, 0.37, 0.17), // 4: ochre-gold siltstone
		vec3(0.34, 0.24, 0.33), // 5: mauve clay
		vec3(0.30, 0.35, 0.31), // 6: green-grey clay
		vec3(0.58, 0.54, 0.48), // 7: white volcanic ash
		vec3(0.11, 0.10, 0.09), // 8: black lignite coal seam
		vec3(0.16, 0.40, 0.34)  // 9: rare celadonite-teal pigment bed!
	);
	float pos = mod(strat_y * 0.16, 10.0);
	int i0 = int(floor(pos)) % 10;
	int i1 = (i0 + 1) % 10;
	float f = fract(pos);
	out_bed_idx = f > 0.5 ? i1 : i0;
	return mix(beds[i0], beds[i1], smoothstep(0.70, 0.96, f));
}

// Badland popcorn-bentonite shrink-swell crusts & fall-line drainage rills (zero Voronoi cobblestones!)
float ph_bentonite_rill_field(vec3 p, vec3 wn, out float out_rill_chute) {
	float u = p.x * 0.9239 - p.z * 0.3827;
	float v = -p.x * 0.3827 - p.z * 0.9239;
	float warp = (ph_fbm(p.xz * 0.045, 31.0) - 0.5) * 4.5;
	float r1 = 1.0 - abs(ph_vn(vec2((u + warp) * 0.22, v * 0.14 + p.y * 0.08), 37.0) * 2.0 - 1.0);
	float r2 = 1.0 - abs(ph_vn(vec2((u - warp) * 0.52, v * 0.38 + p.y * 0.18), 41.0) * 2.0 - 1.0);
	out_rill_chute = clamp(pow(1.0 - r1, 3.0) * 0.65 + pow(1.0 - r2, 3.5) * 0.45, 0.0, 1.0);
	float pop = ph_fbm(p.xz * 0.85, 43.0);
	return clamp(0.58 * pop + 0.42 * r1 - 0.35 * out_rill_chute, 0.0, 1.0);
}

// Danxia cross-bedded red-sandstone cliff strata, Liesegang iron bands & vertical desert-varnish seep streaks
float ph_danxia_cliff_field(vec3 p, out float out_fissure, out float out_varnish) {
	vec2 rxz = ph_rot37(p.xz);
	float w_mac = (ph_fbm(rxz * 0.022, 53.0) - 0.5) * 9.0;
	float yy = p.y + 0.08 * (p.x * 0.9239 - p.z * 0.3827) + w_mac;
	// Cross-bedding foreset laminae
	float cross1 = 0.5 + 0.5 * sin(yy * 0.42 + rxz.x * 0.11 + ph_vn(rxz * 0.08, 59.0) * 3.0);
	float cross2 = 0.5 + 0.5 * sin(yy * 1.15 - rxz.y * 0.16 + ph_vn(rxz * 0.22, 61.0) * 2.4);
	float ledge = smoothstep(0.16, 0.84, cross1 * 0.68 + cross2 * 0.32);

	// Vertical joint diaclases & dark Mn/Fe desert-varnish seep ribbons
	float j1 = 1.0 - abs(ph_vn(vec2(rxz.x * 0.065 + w_mac * 0.04, yy * 0.016), 67.0) * 2.0 - 1.0);
	out_fissure = pow(clamp(1.0 - j1, 0.0, 1.0), 3.6);
	float seep_str = ph_fbm(vec2(p.x * 0.055 + sin(p.z * 0.04) * 0.8, p.y * 0.012), 71.0);
	out_varnish = smoothstep(0.56, 0.82, seep_str);
	return clamp(ledge - 0.34 * out_fissure, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = ph_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	float px_3d = max(max(length(dpdx), length(dpdy)), dist * 0.0018);

	vec2 z_warp = vec2(ph_vn(v_wp.xz * 0.045, 11.0) - 0.5, ph_vn(v_wp.xz * 0.045 + 7.3, 13.0) - 0.5) * 8.0;
	vec3 base_vc = vec3(0.36, 0.24, 0.18);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz + z_warp - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	vec3 wn = ph_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float raw_wet = 0.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			wn = ph_safe_n(mix(wn, vec3(nxz.x, ny, nxz.y), 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
			raw_wet = nc.a * nc_edge;
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.15, 0.38, steep);
	float rill_slope_w = smoothstep(0.04, 0.16, steep) * (1.0 - smoothstep(0.32, 0.50, steep));
	float oct_b = smoothstep(0.24, 0.76, ph_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = ph_fbm(v_wp.xz * 0.015, 29.0);
	float det_fade = 1.0 - smoothstep(160.0, 580.0, dist);
	float micro_nyq = 1.0 - smoothstep(0.16, 0.65, px_3d);

	vec3 a_dx, a_bd, a_pl, a_cb, a_tf, a_ms;
	vec2 n_dx, n_bd, n_pl, n_cb, n_tf, n_ms;
	float r_dx, r_bd, r_pl, r_cb, r_tf, r_ms;

	ph_sample_dual(danxia_alb, danxia_nrm, danxia_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.8, oct_b, a_dx, n_dx, r_dx);
	ph_sample_dual(badland_alb, badland_nrm, badland_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.4, oct_b, a_bd, n_bd, r_bd);
	ph_sample_dual(playa_alb, playa_nrm, playa_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.8, oct_b, a_pl, n_pl, r_pl);
	ph_sample_dual(cobble_alb, cobble_nrm, cobble_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.5, oct_b, a_cb, n_cb, r_cb);
	ph_sample_dual(turf_alb, turf_nrm, turf_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.2, oct_b, a_tf, n_tf, r_tf);
	ph_sample_dual(moss_alb, moss_nrm, moss_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.3, oct_b, a_ms, n_ms, r_ms);

	// Folded NNW-strike stratigraphic coordinate `strat_y`
	float u_fold = v_wp.x * 0.9239 - v_wp.z * 0.3827;
	float v_fold = -v_wp.x * 0.3827 - v_wp.z * 0.9239;
	float fold_dip = -u_fold * 0.19 + 18.0 * sin(u_fold * 0.0032);
	float strat_y = v_wp.y - fold_dip + (ph_fbm(v_wp.xz * 0.024, 23.0) - 0.5) * 3.8;
	if (station_mode == 1) {
		strat_y = v_wp.y + 0.14 * u_fold + 12.0 * sin(v_fold * 0.008) + (mac_v - 0.5) * 3.2;
	} else if (station_mode == 2 || station_mode == 3) {
		strat_y = v_wp.y - 0.08 * u_fold + (mac_v - 0.5) * 3.0;
	}

	int bed_idx = 0;
	vec3 bed_col = ph_polychrome_bed_col(strat_y, bed_idx);

	// Detect Danxia red-sandstone cap vs polychrome badland clay from station geometry & authored vertex tint
	float is_danxia = smoothstep(0.14, 0.26, base_vc.r - base_vc.b) * smoothstep(0.36, 0.44, base_vc.r);
	if (station_mode == 2) {
		is_danxia = max(is_danxia, smoothstep(2966.0, 2973.0, v_wp.y));
	} else if (station_mode == 3) {
		float tier_ph = mod(v_wp.y - 1960.0, 68.0) / 68.0;
		is_danxia = smoothstep(0.40, 0.50, tier_ph);
	}

	// Popcorn bentonite clay & rill micro-relief
	float rill_chute = 0.0;
	float pop_h = ph_bentonite_rill_field(v_wp, wn, rill_chute);
	if (micro_nyq > 0.01 && is_danxia < 0.85) {
		float drc;
		float eps_b = 0.14;
		float gx_b = ph_bentonite_rill_field(v_wp + vec3(eps_b, 0.0, 0.0), wn, drc) - pop_h;
		float gz_b = ph_bentonite_rill_field(v_wp + vec3(0.0, 0.0, eps_b), wn, drc) - pop_h;
		wn = ph_safe_n(wn - vec3(gx_b / eps_b, 0.0, gz_b / eps_b) * (0.22 * micro_nyq * (1.0 - is_danxia) * (0.4 + 0.6 * rill_slope_w)), wn);
	}

	vec3 clay_surface = bed_col * (0.58 + 0.78 * a_bd) * (0.84 + 0.30 * pop_h) * (1.0 - 0.24 * rill_chute * rill_slope_w);
	vec3 danxia_flat = mix(vec3(0.46, 0.20, 0.13), vec3(0.58, 0.30, 0.18), 0.5 + 0.5 * sin(strat_y * 0.26)) * (0.56 + 0.82 * a_dx);

	vec3 c = mix(clay_surface, danxia_flat, is_danxia);
	vec2 tn_ground = mix(n_bd * 1.05, n_dx * 1.05, is_danxia);
	float rough = mix(0.88, 0.84, is_danxia);
	float spec = 0.11;
	float ao = clamp(cav * (1.0 - 0.20 * rill_chute * rill_slope_w), 0.28, 1.0);

	// Superbloom playa pan & stepped celadonite-teal pigment quarry pit (`bloom`, station_mode == 1)
	if (station_mode == 1) {
		float teal_ex = base_vc.g - base_vc.r;
		float pit_teal_k = smoothstep(0.08, 0.20, teal_ex);
		if (pit_teal_k > 0.01) {
			vec3 teal_col = mix(vec3(0.11, 0.36, 0.31), vec3(0.20, 0.48, 0.42), mac_v) * (0.62 + 0.72 * a_bd);
			c = mix(c, teal_col, pit_teal_k * 0.92);
			rough = mix(rough, 0.80, pit_teal_k);
		}
		float playa_flat = (1.0 - smoothstep(95.0, 155.0, length(v_wp.xz * vec2(0.88, 0.72)))) * (1.0 - cliff_w) * (1.0 - pit_teal_k);
		if (playa_flat > 0.02) {
			vec3 silt_c = mix(a_pl * vec3(0.48, 0.43, 0.34), clay_surface, 0.42);
			c = mix(c, silt_c, playa_flat * 0.65);
			tn_ground = mix(tn_ground, n_pl * 0.95, playa_flat * 0.65);
		}
	}

	// Wadi cobble bed (`stripes` strike wadi & `canyon` flash-flood channel)
	if (station_mode == 0 || station_mode == 2) {
		float wadi_m = smoothstep(0.35, 0.85, raw_wet) * (1.0 - cliff_w);
		if (station_mode == 0) {
			float wu = (v_wp.x * 0.9239 - v_wp.z * 0.3827) - (78.0 + 14.0 * sin(v_fold * 0.011));
			wadi_m = max(wadi_m, (1.0 - smoothstep(7.0, 19.0, abs(wu))) * (1.0 - cliff_w));
		}
		if (wadi_m > 0.02) {
			vec3 cob_c = a_cb * vec3(0.48, 0.43, 0.36) * (0.82 + 0.34 * mac_v);
			c = mix(c, cob_c, wadi_m * 0.78);
			tn_ground = mix(tn_ground, n_cb * 1.25, wadi_m * 0.80);
			rough = mix(rough, 0.85, wadi_m);
		}
	}

	// Seasonal green / superbloom / late-summer straw / winter snow flush on gentle ground (`steep < 0.16`)
	float flat_veg_mask = (1.0 - smoothstep(0.08, 0.22, steep)) * smoothstep(0.32, 0.76, ph_fbm(v_wp.xz * 0.048, 83.0));
	if (flat_veg_mask > 0.02) {
		vec3 green_turf = mix(a_tf * vec3(0.28, 0.42, 0.16), a_ms * vec3(0.24, 0.40, 0.15), 0.45);
		vec3 straw_turf = a_tf * vec3(0.58, 0.48, 0.26);
		float veg_amt = clamp(u_bloom * 0.62 + u_melt * 0.35 + u_straw * 0.55, 0.0, 0.72) * flat_veg_mask;
		vec3 season_turf = mix(green_turf, straw_turf, clamp(u_straw / max(u_bloom + u_straw, 0.05), 0.0, 1.0));
		c = mix(c, season_turf, veg_amt);
		tn_ground = mix(tn_ground, n_tf, veg_amt * 0.70);
		rough = mix(rough, 0.91, veg_amt);
	}

	// Steep Danxia & badland cliff triplanar pass
	if (cliff_w > 0.005) {
		vec3 an = abs(wn);
		vec2 w_lat = vec2(an.x, an.z) / max(an.x + an.z, 1e-4);
		float fissure = 0.0;
		float varnish = 0.0;
		float dc_h = ph_danxia_cliff_field(v_wp, fissure, varnish);
		float nyq_c = 1.0 - smoothstep(0.45, 2.4, px_3d);
		if (nyq_c > 0.01) {
			float eps_c = clamp(px_3d * 0.85, 0.16, 0.55);
			float df2, dv2;
			float gx = ph_danxia_cliff_field(v_wp + vec3(eps_c, 0.0, 0.0), df2, dv2) - dc_h;
			float gy = ph_danxia_cliff_field(v_wp + vec3(0.0, eps_c, 0.0), df2, dv2) - dc_h;
			float gz = ph_danxia_cliff_field(v_wp + vec3(0.0, 0.0, eps_c), df2, dv2) - dc_h;
			vec3 grad = vec3(gx, gy, gz) / eps_c;
			grad -= wn * dot(grad, wn);
			wn = ph_safe_n(wn - grad * (0.85 * cliff_w * nyq_c), wn);
		}

		vec3 cl_a; vec2 cl_n; float cl_r;
		ph_sample_cliff_tri(danxia_alb, danxia_nrm, danxia_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.8, oct_b, cl_a, cl_n, cl_r);

		vec3 dx_rock = mix(vec3(0.45, 0.19, 0.12), vec3(0.60, 0.31, 0.18), dc_h) * (0.58 + 0.82 * cl_a);
		// Dark manganese-iron desert-varnish seep streaks & fissure shadow
		dx_rock = mix(dx_rock, dx_rock * vec3(0.32, 0.28, 0.30), varnish * 0.62 * is_danxia);
		dx_rock *= 1.0 - 0.42 * fissure;

		vec3 cliff_col = mix(clay_surface * (0.82 + 0.32 * dc_h), dx_rock, max(is_danxia, 0.35));
		if (station_mode == 3) {
			// Hanging-garden emerald moss shelves along sandstone-clay seep contacts
			float seep_moss = smoothstep(0.45, 0.82, wn.y) * smoothstep(0.3, 0.8, raw_wet + 0.4 * (1.0 - is_danxia));
			cliff_col = mix(cliff_col, a_ms * vec3(0.20, 0.44, 0.15), seep_moss * 0.65);
		}
		c = mix(c, cliff_col, cliff_w);
		wn = ph_safe_n(wn + vec3(cl_n.x * w_lat.y, cl_n.y, cl_n.x * w_lat.x) * (0.92 * cliff_w * det_fade), wn);
		rough = mix(rough, clamp(0.80 + 0.14 * cl_r, 0.76, 0.95), cliff_w);
		ao *= mix(1.0, clamp(1.0 - 0.40 * fissure, 0.30, 1.0), cliff_w);
	} else {
		wn = ph_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * (0.34 * det_fade), wn);
	}

	// Seasonal winter snow blanket (`u_snow > 0.01`, clings to flats & north-shaded ledges, melts off vertical faces)
	if (u_snow > 0.01) {
		float snow_hold = (1.0 - smoothstep(0.18, 0.52, steep)) * smoothstep(0.18, 0.68, mac_v + u_snow * 0.65);
		float snow_k = clamp(snow_hold * u_snow * 1.25, 0.0, 0.94);
		c = mix(c, vec3(0.84, 0.87, 0.91) * (0.86 + 0.20 * a_pl), snow_k);
		rough = mix(rough, 0.82, snow_k);
	}

	// Damp shoreline / seep margin (`rough >= 0.54`, zero mirror sheen)
	float shore_damp = smoothstep(0.58, 0.95, raw_wet) * (1.0 - cliff_w * 0.5);
	if (shore_damp > 0.01) {
		c *= mix(1.0, 0.70, shore_damp);
		rough = mix(rough, 0.56, shore_damp * 0.65);
		spec = mix(spec, 0.17, shore_damp * 0.55);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.0)));
	NORMAL = ph_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.54, 0.97);
	SPECULAR = clamp(spec, 0.08, 0.20);
	AO = clamp(ao, 0.18, 1.0);
	AO_LIGHT_AFFECT = 0.52;
}
