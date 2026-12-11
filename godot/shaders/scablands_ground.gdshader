shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated 1K-PBR Channeled Scablands & Floodlands (`floodzone`) Shader
// (`godot/shaders/scablands_ground.gdshader`):
//   0=`coulee`      (107 m horseshoe Dry Falls plucked Ti-basalt cataract, kolk potholes & teardrop loess islands)
//   1=`highline`    (+834 m flood wrack high-water line, Touchet rhythmite silt steps & giant current ripples)
//   2=`highline-nw` (+834 m 100 m scoured basalt strait & even-aged `yearsDry` pioneer forest humus)
// Strict zero-ground-emission & matte-organic rules: zero EMISSION, dry ground roughness 0.76..0.95,
// vertical plucked columnar-basalt fluting on cataract walls (`rock.basalt.titanium`, 0 cobblestone grids!).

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

// 1. Plucked Columnar Ti-Basalt Cataract & Kolk Floor (`rock.basalt.titanium`)
uniform sampler2D basa_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D basa_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D basa_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. Flow-Banded Flood-Scoured Basalt Bench (`rock.basalt.flowbanded`)
uniform sampler2D flow_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D flow_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D flow_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Touchet Rhythmite Silt & Teardrop Loess Cap (`rock.loess`)
uniform sampler2D loes_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D loes_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D loes_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Giant-Current-Ripple Flood Gravel & Erratic Apron (`rock.megabreccia`)
uniform sampler2D grav_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grav_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grav_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Loess-Island Sage Turf & Pioneer NW Forest Moss (`bark.mossy`)
uniform sampler2D moss_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 sc_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 sc_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

float sc_hash12(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float sc_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(sc_hash12(i), sc_hash12(i + vec2(1.0, 0.0)), u.x),
		mix(sc_hash12(i + vec2(0.0, 1.0)), sc_hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float sc_fbm(vec2 p, float salt) {
	return 0.56 * sc_vn(p, salt)
		+ 0.28 * sc_vn(sc_rot37(p) * 2.09 + 3.4, salt + 7.0)
		+ 0.16 * sc_vn(sc_rot37(p) * 4.21 - 2.1, salt + 13.0);
}

void sc_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = sc_rot37(wp_xz) * sc2 + vec2(0.35, 0.69);
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, sc_rot37(dpdx_xz) * sc2, sc_rot37(dpdy_xz) * sc2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, sc_rot37(dpdx_xz) * sc2, sc_rot37(dpdy_xz) * sc2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, sc_rot37(dpdx_xz) * sc2, sc_rot37(dpdy_xz) * sc2).r;
	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void sc_sample_cliff_tri(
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

float sc_cataract_fluting(vec3 p, out float out_coul) {
	float col = 1.0 - abs(sc_vn(vec2((p.x + p.z * 0.74) * 0.82, p.y * 0.022), 61.0) * 2.0 - 1.0);
	float tier = smoothstep(0.12, 0.72, fract((p.y + sc_fbm(p.xz * 0.015, 67.0) * 7.0) * 0.06));
	float coul = 1.0 - abs(sc_vn(vec2((p.x - p.z * 0.55) * 0.06, p.y * 0.014), 73.0) * 2.0 - 1.0);
	out_coul = clamp(pow(clamp(1.0 - coul, 0.0, 1.0), 3.6) * 0.74, 0.0, 1.0);
	return clamp(0.70 * col + 0.30 * tier - 0.28 * out_coul, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = sc_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	float px_3d = max(max(length(dpdx), length(dpdy)), dist * 0.0018);

	vec3 base_vc = vec3(0.24, 0.23, 0.24);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	vec3 wn = sc_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float raw_wet = 0.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			wn = sc_safe_n(mix(wn, vec3(nxz.x, ny, nxz.y), 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
			raw_wet = nc.a * nc_edge;
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.14, 0.36, steep);
	float oct_b = smoothstep(0.24, 0.76, sc_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = sc_fbm(v_wp.xz * 0.015, 29.0);
	float det_fade = 1.0 - smoothstep(160.0, 580.0, dist);

	vec3 a_bs, a_fl, a_ls, a_gr, a_ms;
	vec2 n_bs, n_fl, n_ls, n_gr, n_ms;
	float r_bs, r_fl, r_ls, r_gr, r_ms;
	sc_sample_dual(basa_alb, basa_nrm, basa_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.4, oct_b, a_bs, n_bs, r_bs);
	sc_sample_dual(flow_alb, flow_nrm, flow_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.6, oct_b, a_fl, n_fl, r_fl);
	sc_sample_dual(loes_alb, loes_nrm, loes_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.4, oct_b, a_ls, n_ls, r_ls);
	sc_sample_dual(grav_alb, grav_nrm, grav_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.8, oct_b, a_gr, n_gr, r_gr);
	sc_sample_dual(moss_alb, moss_nrm, moss_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.8, oct_b, a_ms, n_ms, r_ms);

	// Plucked dark flood-scoured basalt scabland default (`coulee`)
	vec3 c = mix(a_bs * vec3(0.20, 0.21, 0.24), a_fl * vec3(0.28, 0.27, 0.26), 0.42) * (0.85 + 0.30 * mac_v);
	vec2 tn_ground = mix(n_bs, n_fl, 0.45);
	float rough = 0.85;

	float loess_cap = smoothstep(0.06, 0.20, base_vc.g - base_vc.b);
	if (station_mode == 0) {
		// COULEE: untouched green teardrop Palouse-loess island caps contrasting against stripped black Dry Falls basalt!
		vec3 cap_c = mix(a_ls * vec3(0.46, 0.40, 0.28), a_ms * vec3(0.28, 0.42, 0.20), 0.58) * (0.86 + 0.26 * mac_v);
		c = mix(c, cap_c, loess_cap * 0.92);
		tn_ground = mix(tn_ground, n_ms, loess_cap);
	} else if (station_mode == 1) {
		// HIGHLINE (+834 m over N Semiarid): Touchet graded silt-sand rhythmite beds & giant-current-ripple gravel bars!
		float rhyth = 0.5 + 0.5 * sin(v_wp.y * 2.6 + mac_v * 2.0);
		float rip_bar = 0.5 + 0.5 * sin(v_wp.x * 0.24 + v_wp.z * 0.11);
		c = mix(a_ls * vec3(0.58, 0.50, 0.38), a_gr * vec3(0.44, 0.41, 0.37), clamp(0.35 * rhyth + 0.35 * rip_bar, 0.0, 0.85));
		tn_ground = mix(n_ls, n_gr, 0.45);
		rough = 0.88;
	} else if (station_mode == 2) {
		// HIGHLINE-NW (+834 m over NW Lowlands): scoured basalt strait & lush even-aged pioneer forest humus!
		c = mix(c, a_ms * vec3(0.18, 0.38, 0.16) * (0.86 + 0.28 * mac_v), loess_cap * 0.90);
		tn_ground = mix(tn_ground, n_ms, loess_cap);
	}

	float ao = clamp(cav, 0.24, 1.0);
	if (cliff_w > 0.005) {
		vec3 an = abs(wn);
		vec2 w_lat = vec2(an.x, an.z) / max(an.x + an.z, 1e-4);
		float coul = 0.0;
		float cl_h = sc_cataract_fluting(v_wp, coul);
		float nyq_c = 1.0 - smoothstep(0.45, 2.4, px_3d);
		if (nyq_c > 0.01) {
			float eps_c = clamp(px_3d * 0.85, 0.16, 0.55);
			float d1;
			float gx = sc_cataract_fluting(v_wp + vec3(eps_c, 0.0, 0.0), d1) - cl_h;
			float gy = sc_cataract_fluting(v_wp + vec3(0.0, eps_c, 0.0), d1) - cl_h;
			float gz = sc_cataract_fluting(v_wp + vec3(0.0, 0.0, eps_c), d1) - cl_h;
			vec3 grad = vec3(gx, gy, gz) / eps_c;
			grad -= wn * dot(grad, wn);
			wn = sc_safe_n(wn - grad * (0.82 * cliff_w * nyq_c), wn);
		}
		vec3 bs_a, fl_a; vec2 bs_n, fl_n; float bs_r, fl_r;
		sc_sample_cliff_tri(basa_alb, basa_nrm, basa_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.4, bs_a, bs_n, bs_r);
		sc_sample_cliff_tri(flow_alb, flow_nrm, flow_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.8, fl_a, fl_n, fl_r);
		vec3 cl_col = mix(bs_a * vec3(0.18, 0.19, 0.22), fl_a * vec3(0.25, 0.25, 0.28), 0.42);
		cl_col *= (0.78 + 0.38 * cl_h) * (1.0 - 0.40 * coul);
		c = mix(c, cl_col, cliff_w);
		wn = sc_safe_n(wn + vec3(bs_n.x * w_lat.y, bs_n.y, bs_n.x * w_lat.x) * (0.86 * cliff_w * det_fade), wn);
		rough = mix(rough, 0.83, cliff_w);
		ao *= mix(1.0, clamp(1.0 - 0.38 * coul, 0.24, 1.0), cliff_w);
	} else {
		wn = sc_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * (0.34 * det_fade), wn);
	}

	float shore_damp = smoothstep(0.56, 0.94, raw_wet);
	if (shore_damp > 0.01) {
		c *= mix(1.0, 0.70, shore_damp);
		rough = mix(rough, 0.54, shore_damp * 0.65);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.0)));
	NORMAL = sc_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.52, 0.96);
	SPECULAR = 0.12;
	AO = clamp(ao, 0.22, 1.0);
	AO_LIGHT_AFFECT = 0.52;
}
