shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated 1K-PBR Walking-Steppe Loess, Mountain Snowbed & 18-Step Evaporite Strandline Shader
// for N Semiarid (`godot/shaders/nsemiarid_ground.gdshader`):
//   0=`steppe`      (+680 m 1.42 atm wind-swept loess steppe, barchan gravel arcs & alkali dust pans)
//   1=`high`        (+3,560 m 1.01 atm high steppe crags & south-aspect lingering snowbeds)
//   2=`strandlines` (+740 m 18+ dead-level concentric aragonite/selenite lake-recession steps & rose potash pan)
// Strict zero-ground-emission & matte-organic rules: zero EMISSION, dry ground roughness 0.76..0.95.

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

// 1. Wind-Rippled Steppe Loess (`rock.loess`)
uniform sampler2D loes_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D loes_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D loes_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. Aragonite / Selenite Evaporite Crust & Snow (`rock.gypsum.bedded`)
uniform sampler2D evap_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D evap_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D evap_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Dry Steppe Bunchgrass Turf (`bark.mossy`)
uniform sampler2D turf_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Desert Gravel Pavement & Mountain Crag Rock (`rock.basalt.frostshatter`)
uniform sampler2D grav_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grav_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grav_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 ns_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 ns_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

float ns_hash12(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float ns_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(ns_hash12(i), ns_hash12(i + vec2(1.0, 0.0)), u.x),
		mix(ns_hash12(i + vec2(0.0, 1.0)), ns_hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float ns_fbm(vec2 p, float salt) {
	return 0.56 * ns_vn(p, salt)
		+ 0.28 * ns_vn(ns_rot37(p) * 2.09 + 3.4, salt + 7.0)
		+ 0.16 * ns_vn(ns_rot37(p) * 4.21 - 2.1, salt + 13.0);
}

void ns_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = ns_rot37(wp_xz) * sc2 + vec2(0.35, 0.69);
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, ns_rot37(dpdx_xz) * sc2, ns_rot37(dpdy_xz) * sc2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, ns_rot37(dpdx_xz) * sc2, ns_rot37(dpdy_xz) * sc2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, ns_rot37(dpdx_xz) * sc2, ns_rot37(dpdy_xz) * sc2).r;
	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void ns_sample_cliff_tri(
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
	v_wn_mesh = ns_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);

	vec3 base_vc = vec3(0.42, 0.36, 0.25);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	vec3 wn = ns_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float raw_wet = 0.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			wn = ns_safe_n(mix(wn, vec3(nxz.x, ny, nxz.y), 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
			raw_wet = nc.a * nc_edge;
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.16, 0.40, steep);
	float oct_b = smoothstep(0.24, 0.76, ns_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = ns_fbm(v_wp.xz * 0.015, 29.0);
	float det_fade = 1.0 - smoothstep(160.0, 580.0, dist);

	vec3 a_ls, a_ev, a_tf, a_gr;
	vec2 n_ls, n_ev, n_tf, n_gr;
	float r_ls, r_ev, r_tf, r_gr;
	ns_sample_dual(loes_alb, loes_nrm, loes_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.4, oct_b, a_ls, n_ls, r_ls);
	ns_sample_dual(evap_alb, evap_nrm, evap_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.0, oct_b, a_ev, n_ev, r_ev);
	ns_sample_dual(turf_alb, turf_nrm, turf_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.8, oct_b, a_tf, n_tf, r_tf);
	ns_sample_dual(grav_alb, grav_nrm, grav_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.6, oct_b, a_gr, n_gr, r_gr);

	// Aeolian wind-ripple micro-relief across the Walking Steppe (`steppe`)
	float wind_rip = 0.5 + 0.5 * sin(v_wp.x * 1.45 + v_wp.z * 0.38 + mac_v * 5.0);
	vec3 c = mix(a_ls * vec3(0.56, 0.46, 0.33), a_tf * vec3(0.38, 0.44, 0.24), 0.34 * mac_v) * (0.88 + 0.22 * mac_v + 0.06 * wind_rip);
	vec2 tn_ground = mix(n_ls, n_tf, 0.30);
	float rough = 0.89;

	if (station_mode == 0) {
		// Pale alkali dust blowouts & barchan gravel arcs on `steppe`
		float alkali_w = smoothstep(0.54, 0.72, min(base_vc.r, base_vc.g));
		c = mix(c, a_ev * vec3(0.76, 0.72, 0.64), alkali_w * 0.82);
		tn_ground = mix(tn_ground, n_ev, alkali_w);
	} else if (station_mode == 1) {
		// HIGH (+3,560 m): high steppe crags & south-aspect lingering snowbeds (`base_vc.b > 0.65`)
		float snow_w = smoothstep(0.60, 0.78, base_vc.b) * (1.0 - cliff_w * 0.75);
		vec3 hi_turf = mix(a_gr * vec3(0.36, 0.34, 0.32), a_tf * vec3(0.34, 0.40, 0.24), 0.45) * (0.86 + 0.28 * mac_v);
		vec3 snow_c = mix(a_ev * vec3(0.82, 0.86, 0.92), vec3(0.90, 0.93, 0.97), 0.45);
		c = mix(hi_turf, snow_c, snow_w);
		tn_ground = mix(n_gr, n_ev * 0.7, snow_w);
		rough = mix(0.87, 0.78, snow_w);
	} else if (station_mode == 2) {
		// STRANDLINES (+740 m): 18+ concentric dead-level aragonite/selenite evaporite steps & rose-potash soda pan!
		float step_ring = smoothstep(0.62, 0.92, 0.5 + 0.5 * sin(v_wp.y * 4.2));
		float pan_w = smoothstep(0.56, 0.74, base_vc.r) * smoothstep(0.45, 0.68, base_vc.b);
		float rose_k = smoothstep(0.10, 0.24, base_vc.r - base_vc.g);
		vec3 arag = mix(a_ls * vec3(0.58, 0.50, 0.38), a_ev * vec3(0.84, 0.81, 0.74), clamp(step_ring * 0.75 + pan_w * 0.65, 0.0, 1.0));
		vec3 potash = a_ev * vec3(0.82, 0.56, 0.54);
		c = mix(arag, potash, rose_k * 0.80);
		tn_ground = mix(n_ls, n_ev * 1.15, clamp(step_ring + pan_w, 0.0, 1.0));
		rough = mix(0.88, 0.78, pan_w);
	}

	float ao = clamp(cav, 0.28, 1.0);
	if (cliff_w > 0.005) {
		vec3 an = abs(wn);
		vec2 w_lat = vec2(an.x, an.z) / max(an.x + an.z, 1e-4);
		vec3 gr_a; vec2 gr_n; float gr_r;
		ns_sample_cliff_tri(grav_alb, grav_nrm, grav_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.6, gr_a, gr_n, gr_r);
		float strata = 0.82 + 0.32 * (0.5 + 0.5 * sin(v_wp.y * 0.85 + mac_v * 3.0));
		c = mix(c, gr_a * vec3(0.38, 0.35, 0.31) * strata, cliff_w);
		wn = ns_safe_n(wn + vec3(gr_n.x * w_lat.y, gr_n.y, gr_n.x * w_lat.x) * (0.82 * cliff_w * det_fade), wn);
		rough = mix(rough, 0.86, cliff_w);
	} else {
		wn = ns_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * (0.34 * det_fade), wn);
	}

	float shore_damp = smoothstep(0.58, 0.95, raw_wet);
	if (shore_damp > 0.01) {
		c *= mix(1.0, 0.74, shore_damp);
		rough = mix(rough, 0.56, shore_damp * 0.65);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.0)));
	NORMAL = ns_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.52, 0.96);
	SPECULAR = 0.12;
	AO = clamp(ao, 0.24, 1.0);
	AO_LIGHT_AFFECT = 0.50;
}
