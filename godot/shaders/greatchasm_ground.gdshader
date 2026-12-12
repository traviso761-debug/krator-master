shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated 1K-PBR 12.8 km Bone-Dry Failed-Rift Graben Shader for Great Chasm
// (`godot/shaders/greatchasm_ground.gdshader`):
//   0=`sill`     (+1,695 m BWk horst saddle, basalt-regolith & dry cobble wash)
//   1=`bench`    (+1,750 m BWk East Bench caravan road, NNW-SSE black basalt feeder-dike ribs & 2.9 km abyss wall)
//   2=`deep`     (-1,180 m XW +38..52 C komatiite & pancake-flaked obsidian furnace floor + 3 bone-dry white CO2 salt hollows)
//   3=`headwall` (+1,628 m BWk back-tilted ochre-sandstone-over-basalt Chaos blocks & dry stepcut box channels)
//   4=`eastrim`  (+6,850 m HT -16 C frost-shattered flood-basalt horn peak with dry hoarfrost rime & 7.9 km precipice)
// Strict zero-bioluminescence & zero-natural-water rules: zero EMISSION, dry roughness 0.74..0.95 (obsidian crust ~0.62).

#include "res://shaders/kcolour.gdshaderinc"

// 0=sill, 1=bench, 2=deep, 3=headwall, 4=eastrim
uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// 1. Flood Basalt & Feeder Dikes (`rock.basalt.polygonal`)
uniform sampler2D basalt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D basalt_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D basalt_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. Komatiite & Pancake-Flaked Obsidian Furnace Crust (`ground.obsidian`)
uniform sampler2D obsid_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D obsid_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D obsid_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Bone-Dry White Halite CO2 Hollow Crust (`ground.salt`)
uniform sampler2D salt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D salt_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D salt_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Arid Graben Regolith & Loess (`rock.loess`)
uniform sampler2D rego_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rego_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rego_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Headwall Chaos Ochre Sandstone (`rock.sandstone.navajo`)
uniform sampler2D ochre_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ochre_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ochre_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 6. Frost-Shattered High Flood Basalt & Rime (`rock.basalt.frostshatter`)
uniform sampler2D frost_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D frost_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D frost_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 gc_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 gc_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

float gc_hash12(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float gc_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(gc_hash12(i), gc_hash12(i + vec2(1.0, 0.0)), u.x),
		mix(gc_hash12(i + vec2(0.0, 1.0)), gc_hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float gc_fbm(vec2 p, float salt) {
	return 0.55 * gc_vn(p, salt)
		+ 0.29 * gc_vn(gc_rot37(p) * 2.08 + 3.7, salt + 7.0)
		+ 0.16 * gc_vn(gc_rot37(p) * 4.21 - 1.9, salt + 13.0);
}

// Polygonal dry halite-crust desiccation ridges inside the 3 CO2 hollows on `deep` (flat ground only!)
float gc_salt_poly_edge(vec2 p) {
	vec2 g = floor(mod(p, 4096.0));
	vec2 f = fract(mod(p, 4096.0));
	float d1 = 8.0;
	float d2 = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 o = vec2(float(i), float(j));
			vec2 h = vec2(gc_hash12(g + o), gc_hash12(g + o + vec2(19.3, 41.7)));
			vec2 r = o + 0.18 + 0.64 * h - f;
			float d = dot(r, r);
			if (d < d1) {
				d2 = d1;
				d1 = d;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return 1.0 - smoothstep(0.02, 0.13, sqrt(d2) - sqrt(d1));
}

void gc_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = gc_rot37(wp_xz) * sc2 + vec2(0.39, 0.73);
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, gc_rot37(dpdx_xz) * sc2, gc_rot37(dpdy_xz) * sc2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, gc_rot37(dpdx_xz) * sc2, gc_rot37(dpdy_xz) * sc2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, gc_rot37(dpdx_xz) * sc2, gc_rot37(dpdy_xz) * sc2).r;
	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void gc_sample_cliff_tri(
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

// Stacked Deccan/Afar flood-basalt trap tiers & vertical dike-chute fractures (0 regular Voronoi pillow grids!)
float gc_graben_cliff_field(vec3 p, out float out_bole, out float out_coul) {
	float fault_shift = (gc_fbm(p.xz * 0.012, 51.0) - 0.5) * 22.0;
	float sy = p.y + fault_shift;
	float trap_tier = fract(sy * 0.045);
	out_bole = smoothstep(0.86, 0.97, trap_tier);
	float col_rib = 1.0 - abs(gc_vn(vec2((p.x + p.z * 0.72) * 0.58, sy * 0.022), 57.0) * 2.0 - 1.0);
	float coul = 1.0 - abs(gc_vn(vec2((p.z - p.x * 0.45) * 0.055, sy * 0.012), 63.0) * 2.0 - 1.0);
	out_coul = clamp(pow(clamp(1.0 - coul, 0.0, 1.0), 3.5) * 0.74, 0.0, 1.0);
	return clamp(0.62 * col_rib + 0.38 * smoothstep(0.08, 0.65, trap_tier) - 0.30 * out_coul, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = gc_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	float px_3d = max(max(length(dpdx), length(dpdy)), dist * 0.0018);

	vec3 base_vc = vec3(0.32, 0.25, 0.19);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	vec3 wn = gc_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			wn = gc_safe_n(mix(wn, vec3(nxz.x, ny, nxz.y), 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.15, 0.38, steep);
	float oct_b = smoothstep(0.24, 0.76, gc_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = gc_fbm(v_wp.xz * 0.015, 29.0);
	float det_fade = 1.0 - smoothstep(160.0, 580.0, dist);

	vec3 a_bs, a_ob, a_sl, a_rg, a_oc, a_fr;
	vec2 n_bs, n_ob, n_sl, n_rg, n_oc, n_fr;
	float r_bs, r_ob, r_sl, r_rg, r_oc, r_fr;

	gc_sample_dual(basalt_alb, basalt_nrm, basalt_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.4, oct_b, a_bs, n_bs, r_bs);
	gc_sample_dual(obsid_alb, obsid_nrm, obsid_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.0, oct_b, a_ob, n_ob, r_ob);
	gc_sample_dual(salt_alb, salt_nrm, salt_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.8, oct_b, a_sl, n_sl, r_sl);
	gc_sample_dual(rego_alb, rego_nrm, rego_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.8, oct_b, a_rg, n_rg, r_rg);
	gc_sample_dual(ochre_alb, ochre_nrm, ochre_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 4.2, oct_b, a_oc, n_oc, r_oc);
	gc_sample_dual(frost_alb, frost_nrm, frost_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.4, oct_b, a_fr, n_fr, r_fr);

	float lum_vc = max(base_vc.r, max(base_vc.g, base_vc.b));
	float dark_dike_w = 1.0 - smoothstep(0.16, 0.24, lum_vc);
	float salt_hollow_w = smoothstep(0.55, 0.72, min(base_vc.r, min(base_vc.g, base_vc.b)));

	vec3 c = mix(a_rg * vec3(0.46, 0.36, 0.27), a_bs * vec3(0.24, 0.22, 0.22), 0.34) * (0.85 + 0.30 * mac_v);
	vec2 tn_ground = mix(n_rg, n_bs, 0.35);
	float rough = 0.89;
	float spec = 0.11;

	if (station_mode == 1) {
		// BENCH (+1,750 m): arid caravan gravel bench ribbed by black basalt feeder-dike ridges
		c = mix(c, a_bs * vec3(0.14, 0.14, 0.16) * (0.85 + 0.28 * mac_v), dark_dike_w * 0.90);
		tn_ground = mix(tn_ground, n_bs * 1.15, dark_dike_w);
		rough = mix(0.89, 0.82, dark_dike_w);
	} else if (station_mode == 2) {
		// DEEP (-1,180 m, XW, +38..52 C): dark komatiite & pancake-flaked obsidian furnace pavement + 3 bone-dry white CO2 salt hollows!
		float ropy = 0.5 + 0.5 * sin((v_wp.x * 0.55 + v_wp.z * 0.42) + mac_v * 6.5);
		vec3 komat = mix(a_ob * vec3(0.11, 0.115, 0.13), a_bs * vec3(0.18, 0.16, 0.15), ropy * 0.48) * (0.82 + 0.34 * mac_v);
		c = komat;
		tn_ground = mix(n_ob, n_bs, 0.45);
		rough = mix(0.64, 0.82, ropy);
		spec = 0.16;
		if (salt_hollow_w > 0.02) {
			float poly = gc_salt_poly_edge(v_wp.xz * 0.22) * (1.0 - smoothstep(70.0, 220.0, dist));
			vec3 halite = mix(a_sl * vec3(0.84, 0.82, 0.77), vec3(0.62, 0.58, 0.50), poly * 0.65);
			c = mix(c, halite, salt_hollow_w * 0.95);
			tn_ground = mix(tn_ground, n_sl + vec2(poly * 0.32), salt_hollow_w);
			rough = mix(rough, 0.78, salt_hollow_w);
			spec = mix(spec, 0.13, salt_hollow_w);
		}
	} else if (station_mode == 3) {
		// HEADWALL (+1,628 m): back-tilted ochre sandstone caprock over dark flood-basalt fault blocks
		float ochre_cap = smoothstep(1652.0, 1660.0, v_wp.y);
		vec3 cap_c = a_oc * vec3(0.68, 0.45, 0.22) * (0.85 + 0.30 * mac_v);
		c = mix(c, cap_c, ochre_cap * 0.90);
		tn_ground = mix(tn_ground, n_oc, ochre_cap);
	} else if (station_mode == 4) {
		// EASTRIM (+6,850 m, HT, -16 C): frost-shattered dark flood basalt dusted with dry hoarfrost rime (`0` liquid water!)
		float rime_w = smoothstep(0.46, 0.68, base_vc.b) * (1.0 - cliff_w * 0.85);
		vec3 fr_rock = a_fr * vec3(0.19, 0.20, 0.23) * (0.84 + 0.32 * mac_v);
		vec3 hoar = mix(a_sl * vec3(0.72, 0.76, 0.82), vec3(0.82, 0.86, 0.91), 0.45);
		c = mix(fr_rock, hoar, rime_w * 0.82);
		tn_ground = mix(n_fr, n_sl * 0.7, rime_w);
		rough = mix(0.86, 0.79, rime_w);
	}

	float ao = clamp(cav, 0.26, 1.0);
	if (cliff_w > 0.005) {
		vec3 an = abs(wn);
		vec2 w_lat = vec2(an.x, an.z) / max(an.x + an.z, 1e-4);
		float bole = 0.0;
		float coul = 0.0;
		float cl_h = gc_graben_cliff_field(v_wp, bole, coul);
		float nyq_c = 1.0 - smoothstep(0.45, 2.4, px_3d);
		if (nyq_c > 0.01) {
			float eps_c = clamp(px_3d * 0.85, 0.16, 0.55);
			float d1, d2;
			float gx = gc_graben_cliff_field(v_wp + vec3(eps_c, 0.0, 0.0), d1, d2) - cl_h;
			float gy = gc_graben_cliff_field(v_wp + vec3(0.0, eps_c, 0.0), d1, d2) - cl_h;
			float gz = gc_graben_cliff_field(v_wp + vec3(0.0, 0.0, eps_c), d1, d2) - cl_h;
			vec3 grad = vec3(gx, gy, gz) / eps_c;
			grad -= wn * dot(grad, wn);
			wn = gc_safe_n(wn - grad * (0.82 * cliff_w * nyq_c), wn);
		}

		vec3 bs_a, oc_a; vec2 bs_n, oc_n; float bs_r, oc_r;
		gc_sample_cliff_tri(basalt_alb, basalt_nrm, basalt_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.6, bs_a, bs_n, bs_r);
		gc_sample_cliff_tri(ochre_alb, ochre_nrm, ochre_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 4.2, oc_a, oc_n, oc_r);

		vec3 cl_col = mix(bs_a * vec3(0.16, 0.16, 0.19), oc_a * vec3(0.56, 0.24, 0.15), bole * 0.62);
		if (station_mode == 3 && v_wp.y > 1654.0) {
			cl_col = oc_a * vec3(0.64, 0.42, 0.20);
		}
		cl_col *= (0.76 + 0.42 * cl_h) * (1.0 - 0.42 * coul);
		c = mix(c, cl_col, cliff_w);
		wn = gc_safe_n(wn + vec3(bs_n.x * w_lat.y, bs_n.y, bs_n.x * w_lat.x) * (0.86 * cliff_w * det_fade), wn);
		rough = mix(rough, 0.85, cliff_w);
		ao *= mix(1.0, clamp(1.0 - 0.40 * coul, 0.25, 1.0), cliff_w);
	} else {
		wn = gc_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * (0.35 * det_fade), wn);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.0)));
	NORMAL = gc_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.58, 0.96);
	SPECULAR = clamp(spec, 0.08, 0.20);
	AO = clamp(ao, 0.20, 1.0);
	AO_LIGHT_AFFECT = 0.54;
}
