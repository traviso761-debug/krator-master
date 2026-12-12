shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated 1K-PBR 5-Terrace Windward Ti-Basalt Staircase & Lava-Tube Rille Shader for Greenstep
// (`godot/shaders/greenstep_ground.gdshader`):
//   0=`tallwalls`  (+1,980 m Citadel Step above twin 430 m Great Veil falls & Clodosriba rille confluence)
//   1=`gatestep`   (+920 m Terrace I Gate Mere & 600 m Gate Falls)
//   2=`loamstep`   (+1,465 m Terrace II bunded Free-Giant wet rice & taro paddy terraces)
//   3=`rilleforge` (+1,930 m roofed Da-Holwey lava-tube gallery lit solely by 90 m circular skylight — 0 glow!)
//   4=`cloudstep`  (+2,595 m Terrace IV cloud-forest lava-tube trench under 3 natural basalt bridges)
//   5=`headvent`   (+3,280 m Terrace V fissure shield spatter cones & warm fumarole crater-bog)
// Strict zero-bioluminescence & matte-organic rules: zero EMISSION, dry ground roughness 0.76..0.95,
// vertical columnar-basalt fluting on risers (`rock.basalt.titanium`, zero cobblestone grids!).

#include "res://shaders/kcolour.gdshaderinc"

// 0=tallwalls, 1=gatestep, 2=loamstep, 3=rilleforge, 4=cloudstep, 5=headvent
uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// 1. Ti-Rich Flood Basalt Risers (`rock.basalt.titanium`)
uniform sampler2D tibas_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tibas_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tibas_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. Flow-Banded Lava-Tube Rille Walls (`rock.basalt.flowbanded`)
uniform sampler2D flow_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D flow_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D flow_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Rain-Drenched Spray Moss & Cloud-Forest Turf (`bark.mossy`)
uniform sampler2D moss_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Volcanic Paddy Loam & Bunds (`rock.loess`)
uniform sampler2D loam_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D loam_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D loam_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Headvent Scoria & Spatter Apron (`ground.lava.aa`)
uniform sampler2D scor_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scor_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scor_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 gs_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 gs_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

float gs_hash12(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float gs_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(gs_hash12(i), gs_hash12(i + vec2(1.0, 0.0)), u.x),
		mix(gs_hash12(i + vec2(0.0, 1.0)), gs_hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float gs_fbm(vec2 p, float salt) {
	return 0.56 * gs_vn(p, salt)
		+ 0.28 * gs_vn(gs_rot37(p) * 2.09 + 3.8, salt + 7.0)
		+ 0.16 * gs_vn(gs_rot37(p) * 4.23 - 1.9, salt + 13.0);
}

void gs_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = gs_rot37(wp_xz) * sc2 + vec2(0.37, 0.71);
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, gs_rot37(dpdx_xz) * sc2, gs_rot37(dpdy_xz) * sc2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, gs_rot37(dpdx_xz) * sc2, gs_rot37(dpdy_xz) * sc2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, gs_rot37(dpdx_xz) * sc2, gs_rot37(dpdy_xz) * sc2).r;
	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void gs_sample_cliff_tri(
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

// Vertical Ti-basalt colonnade fluting & entablature tiers (0 regular cobblestone grids!)
float gs_colonnade_cliff_field(vec3 p, out float out_moss_shelf, out float out_coul) {
	float col_flute = 1.0 - abs(gs_vn(vec2((p.x + p.z * 0.72) * 0.78, p.y * 0.020), 61.0) * 2.0 - 1.0);
	float tier = fract((p.y + gs_fbm(p.xz * 0.015, 67.0) * 8.0) * 0.055);
	out_moss_shelf = smoothstep(0.84, 0.96, tier);
	float coul = 1.0 - abs(gs_vn(vec2((p.x - p.z * 0.55) * 0.058, p.y * 0.014), 73.0) * 2.0 - 1.0);
	out_coul = clamp(pow(clamp(1.0 - coul, 0.0, 1.0), 3.6) * 0.74, 0.0, 1.0);
	return clamp(0.68 * col_flute + 0.32 * smoothstep(0.08, 0.65, tier) - 0.28 * out_coul, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = gs_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	float px_3d = max(max(length(dpdx), length(dpdy)), dist * 0.0018);

	vec3 base_vc = vec3(0.18, 0.34, 0.16);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	vec3 wn = gs_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float raw_wet = 0.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			wn = gs_safe_n(mix(wn, vec3(nxz.x, ny, nxz.y), 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
			raw_wet = nc.a * nc_edge;
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.14, 0.36, steep);
	float oct_b = smoothstep(0.24, 0.76, gs_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = gs_fbm(v_wp.xz * 0.015, 29.0);
	float det_fade = 1.0 - smoothstep(160.0, 580.0, dist);

	vec3 a_tb, a_fl, a_ms, a_lm, a_sc;
	vec2 n_tb, n_fl, n_ms, n_lm, n_sc;
	float r_tb, r_fl, r_ms, r_lm, r_sc;

	gs_sample_dual(tibas_alb, tibas_nrm, tibas_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.4, oct_b, a_tb, n_tb, r_tb);
	gs_sample_dual(flow_alb, flow_nrm, flow_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.6, oct_b, a_fl, n_fl, r_fl);
	gs_sample_dual(moss_alb, moss_nrm, moss_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.8, oct_b, a_ms, n_ms, r_ms);
	gs_sample_dual(loam_alb, loam_nrm, loam_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.5, oct_b, a_lm, n_lm, r_lm);
	gs_sample_dual(scor_alb, scor_nrm, scor_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.2, oct_b, a_sc, n_sc, r_sc);

	// Lush rain-drenched emerald spray-moss & volcanic bench turf default
	vec3 c = mix(a_ms * vec3(0.20, 0.38, 0.16), a_lm * vec3(0.26, 0.24, 0.18), 0.25) * (0.85 + 0.30 * mac_v);
	vec2 tn_ground = n_ms;
	float rough = 0.85;

	// Compacted Tallwalls / fortress cobble promontory or bunded paddy loam
	float rock_pave = 1.0 - smoothstep(0.14, 0.23, base_vc.g);
	if (station_mode == 2) {
		// LOAMSTEP (+1,465 m): bunded volcanic clay-loam wet rice & taro paddy terraces!
		float bund_w = smoothstep(0.28, 0.42, base_vc.r - base_vc.b);
		c = mix(c, a_lm * vec3(0.38, 0.30, 0.21) * (0.86 + 0.28 * mac_v), bund_w * 0.78);
		tn_ground = mix(n_ms, n_lm, bund_w);
	} else if (station_mode == 3) {
		// RILLEFORGE (+1,930 m): wet dark columnar-basalt Da-Holwey lava-tube gallery floor & skylight moss halo (`0` glow!)
		float sky_moss = smoothstep(0.22, 0.36, base_vc.g - base_vc.r);
		vec3 tube_flr = mix(a_tb * vec3(0.15, 0.16, 0.18), a_fl * vec3(0.20, 0.20, 0.22), 0.45) * (0.84 + 0.30 * mac_v);
		c = mix(tube_flr, a_ms * vec3(0.22, 0.42, 0.18), sky_moss * 0.85);
		tn_ground = mix(n_tb, n_ms, sky_moss);
		rough = mix(0.74, 0.84, sky_moss);
	} else if (station_mode == 5) {
		// HEADVENT (+3,280 m): black-red basaltic spatter scoria cones & warm ochre-green fumarole bog!
		float scoria_w = rock_pave;
		float warm_bog = smoothstep(0.32, 0.48, base_vc.r) * (1.0 - scoria_w);
		c = mix(c, a_lm * vec3(0.46, 0.38, 0.18), warm_bog * 0.65);
		c = mix(c, a_sc * vec3(0.16, 0.14, 0.14) * (0.82 + 0.32 * mac_v), scoria_w * 0.92);
		tn_ground = mix(n_ms, n_sc * 1.2, scoria_w);
		rough = mix(0.85, 0.89, scoria_w);
	} else if (rock_pave > 0.05) {
		c = mix(c, a_tb * vec3(0.22, 0.23, 0.26) * (0.85 + 0.28 * mac_v), rock_pave * 0.85);
		tn_ground = mix(n_ms, n_tb, rock_pave);
	}

	float ao = clamp(cav, 0.26, 1.0);
	if (cliff_w > 0.005) {
		vec3 an = abs(wn);
		vec2 w_lat = vec2(an.x, an.z) / max(an.x + an.z, 1e-4);
		float m_shelf = 0.0;
		float coul = 0.0;
		float cl_h = gs_colonnade_cliff_field(v_wp, m_shelf, coul);
		float nyq_c = 1.0 - smoothstep(0.45, 2.4, px_3d);
		if (nyq_c > 0.01) {
			float eps_c = clamp(px_3d * 0.85, 0.16, 0.55);
			float d1, d2;
			float gx = gs_colonnade_cliff_field(v_wp + vec3(eps_c, 0.0, 0.0), d1, d2) - cl_h;
			float gy = gs_colonnade_cliff_field(v_wp + vec3(0.0, eps_c, 0.0), d1, d2) - cl_h;
			float gz = gs_colonnade_cliff_field(v_wp + vec3(0.0, 0.0, eps_c), d1, d2) - cl_h;
			vec3 grad = vec3(gx, gy, gz) / eps_c;
			grad -= wn * dot(grad, wn);
			wn = gs_safe_n(wn - grad * (0.82 * cliff_w * nyq_c), wn);
		}
		vec3 tb_a, fl_a; vec2 tb_n, fl_n; float tb_r, fl_r;
		gs_sample_cliff_tri(tibas_alb, tibas_nrm, tibas_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.4, tb_a, tb_n, tb_r);
		gs_sample_cliff_tri(flow_alb, flow_nrm, flow_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.8, fl_a, fl_n, fl_r);
		vec3 cl_col = mix(tb_a * vec3(0.17, 0.18, 0.21), fl_a * vec3(0.24, 0.25, 0.28), 0.42);
		// Emerald spray-moss ledges clinging to entablature breaks (suppressed inside dark `rilleforge`!)
		if (station_mode != 3) {
			cl_col = mix(cl_col, a_ms * vec3(0.20, 0.40, 0.16), m_shelf * 0.65);
		}
		cl_col *= (0.78 + 0.38 * cl_h) * (1.0 - 0.42 * coul);
		c = mix(c, cl_col, cliff_w);
		wn = gs_safe_n(wn + vec3(tb_n.x * w_lat.y, tb_n.y, tb_n.x * w_lat.x) * (0.86 * cliff_w * det_fade), wn);
		rough = mix(rough, 0.82, cliff_w);
		ao *= mix(1.0, clamp(1.0 - 0.40 * coul, 0.25, 1.0), cliff_w);
	} else {
		wn = gs_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * (0.34 * det_fade), wn);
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
	NORMAL = gs_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.52, 0.96);
	SPECULAR = 0.12;
	AO = clamp(ao, 0.20, 1.0);
	AO_LIGHT_AFFECT = 0.52;
}
