shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated 1K-PBR NW Outer Wall (Yeti High Country / Khaay Qantir) Periglacial Shader
// (`godot/shaders/nwouterwall_ground.gdshader`):
//   0=`steppe` (+4,597 m aspect-split Leng forest-steppe & valley-floor blue-white aufeis sheet)
//   1=`taiga`  (+5,068 m permafrost open larch, 16 m sorted ice-wedge polygons, alases & 38 m pingo)
//   2=`yeti`   (+5,716 m Qoold Lheek pycrete valley, frozen +5,680 m lake, rock glacier & fellfield)
//   season_mode: 0=autumn (default), 1=winter (full snow cover), 2=spring (patchy melt), 3=summer
// Zero EMISSION, matte dry ground roughness 0.78..0.94 (layered blue-white aufeis/lake ice 0.30..0.38).

#include "res://shaders/kcolour.gdshaderinc"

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

// 1. Steppe & Fellfield Tundra Loam (`rock.loess`)
uniform sampler2D tund_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tund_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tund_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. Periglacial Frost-Shattered Stone Polygon Gravel (`rock.basalt.frostshatter`)
uniform sampler2D poly_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D poly_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D poly_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Alas Sphagnum & Caribou-Moss Carpet (`bark.mossy`)
uniform sampler2D moss_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Jointed Leng Granite & Rock-Glacier Talus (`rock.old_stone_wall`)
uniform sampler2D gran_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gran_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gran_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Wind-Packed Snow & Layered Blue-White Aufeis Ice (`rock.gypsum.bedded`)
uniform sampler2D snow_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;

vec3 no_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 no_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 no_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float no_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = no_hash22(i).x;
	float b = no_hash22(i + vec2(1.0, 0.0)).x;
	float c = no_hash22(i + vec2(0.0, 1.0)).x;
	float d = no_hash22(i + vec2(1.0, 1.0)).x;
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float no_fbm(vec2 p, float salt) {
	return 0.56 * no_vn(p, salt)
		+ 0.28 * no_vn(no_rot37(p) * 2.09 + 3.4, salt + 7.0)
		+ 0.16 * no_vn(no_rot37(p) * 4.21 - 2.1, salt + 13.0);
}

// 16 m Voronoi ice-wedge polygon border distance (`0` on stone-sorted trough rim, `>0.25` in turf core)
float no_ice_wedge_edge(vec2 xz) {
	vec2 p = mod(xz / 16.0, 4096.0);
	vec2 ip = floor(p);
	vec2 fp = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 o = vec2(float(i), float(j));
			vec2 r = o + 0.18 + 0.64 * no_hash22(ip + o) - fp;
			float d = dot(r, r);
			if (d < d1) {
				d2 = d1;
				d1 = d;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return sqrt(d2) - sqrt(d1);
}

void no_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = no_rot37(wp_xz) * sc2 + vec2(0.35, 0.69);
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, no_rot37(dpdx_xz) * sc2, no_rot37(dpdy_xz) * sc2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, no_rot37(dpdx_xz) * sc2, no_rot37(dpdy_xz) * sc2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, no_rot37(dpdx_xz) * sc2, no_rot37(dpdy_xz) * sc2).r;
	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn_mesh = no_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = no_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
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

	vec3 vc = vec3(0.40, 0.36, 0.28);
	if (use_vc) {
		vc = COLOR.rgb;
	} else if (has_far_col_tex) {
		vec2 fuv = clamp(((wp.xz - far_col_box.xy) * far_col_box.z + vec2(0.5)) / max(far_col_box.w, 1.0), vec2(0.0), vec2(1.0));
		vc = textureLod(far_col_tex, fuv, 0.0).rgb;
	}

	vec2 dpdx_xz = dFdx(wp.xz);
	vec2 dpdy_xz = dFdy(wp.xz);
	float macro_n = no_fbm(wp.xz * 0.018, 5.0);
	float fine_n = no_fbm(wp.xz * 0.14, 19.0);
	float dual_w = smoothstep(0.30, 0.70, macro_n);

	vec3 a_tund, a_poly, a_moss, a_gran, a_snow;
	vec2 n_tund, n_poly, n_moss, n_gran, n_snow;
	float r_tund, r_poly, r_moss, r_gran, r_snow;
	no_sample_dual(tund_alb, tund_nrm, tund_rgh, wp.xz, dpdx_xz, dpdy_xz, 0.12, dual_w, a_tund, n_tund, r_tund);
	no_sample_dual(poly_alb, poly_nrm, poly_rgh, wp.xz, dpdx_xz, dpdy_xz, 0.18, dual_w, a_poly, n_poly, r_poly);
	no_sample_dual(moss_alb, moss_nrm, moss_rgh, wp.xz, dpdx_xz, dpdy_xz, 0.16, dual_w, a_moss, n_moss, r_moss);
	no_sample_dual(gran_alb, gran_nrm, gran_rgh, wp.xz, dpdx_xz, dpdy_xz, 0.11, dual_w, a_gran, n_gran, r_gran);
	no_sample_dual(snow_alb, snow_nrm, snow_rgh, wp.xz, dpdx_xz, dpdy_xz, 0.10, dual_w, a_snow, n_snow, r_snow);

	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	float ice_vc = smoothstep(0.58, 0.78, vc.b) * smoothstep(0.04, 0.16, vc.b - vc.r * 0.85);
	float moss_vc = smoothstep(0.03, 0.14, vc.g - max(vc.r, vc.b) * 0.88);
	float steep_k = smoothstep(0.18, 0.44, slope);

	// 16 m sorted stone-polygon cobble borders on permafrost taiga & fellfield (natural frost-sorted grey cobbles!)
	float poly_k = 0.0;
	if (station_mode >= 1 && ice_vc < 0.25 && steep_k < 0.35) {
		float we = no_ice_wedge_edge(wp.xz + vec2(fine_n - 0.5) * 1.4);
		poly_k = (1.0 - smoothstep(0.015, 0.085, we)) * (0.55 + 0.45 * fine_n) * (station_mode == 1 ? 0.56 : 0.42);
	}

	vec3 alb = mix(a_tund * vec3(0.95, 0.88, 0.74), a_moss * vec3(0.76, 0.88, 0.68), moss_vc);
	vec2 nxy = mix(n_tund, n_moss, moss_vc);
	float rgh = mix(max(r_tund, 0.84), max(r_moss, 0.88), moss_vc);

	// Sorted stone polygon rims & steep jointed granite / rock-glacier scree
	float rock_w = clamp(max(poly_k, steep_k), 0.0, 1.0);
	vec3 rock_a = mix(a_gran * vec3(0.62, 0.60, 0.57), a_gran * vec3(0.82, 0.80, 0.77), steep_k);
	alb = mix(alb, rock_a, rock_w);
	nxy = mix(nxy, mix(n_poly, n_gran, steep_k), rock_w);
	rgh = mix(rgh, 0.84, rock_w);

	// Tint subtly by station/aspect vertex color
	alb = mix(alb, alb * clamp(vc * 2.2, vec3(0.55), vec3(1.45)), 0.55);

	// Layered blue-white `aufeis` sheet (`steppe`), `pingo` core ice (`taiga`), and frozen `+5,680 m` lake (`yeti`)
	if (ice_vc > 0.02) {
		float bub = 0.5 + 0.5 * sin(wp.x * 0.45 + macro_n * 5.0) * cos(wp.z * 0.38 - fine_n * 3.0);
		vec3 ice_col = mix(vec3(0.62, 0.78, 0.90), vec3(0.84, 0.91, 0.96), 0.45 + 0.45 * bub) * (0.85 + 0.20 * a_snow.r);
		alb = mix(alb, ice_col, ice_vc);
		nxy = mix(nxy, n_snow * 0.35, ice_vc);
		rgh = mix(rgh, 0.34, ice_vc);
	}

	// Seasonal lying snow (`0=autumn` first dusting on high slopes, `1=winter` blanket, `2=spring` drift hollows, `3=summer` clear)
	float snow_cov = 0.0;
	if (season_mode == 1) {
		snow_cov = smoothstep(0.45, 0.16, slope) * (0.82 + 0.18 * macro_n);
	} else if (season_mode == 2) {
		snow_cov = smoothstep(0.52, 0.74, macro_n + cav * 0.4) * smoothstep(0.38, 0.14, slope);
	} else if (season_mode == 0 && station_mode == 2) {
		snow_cov = smoothstep(0.62, 0.84, macro_n) * 0.45 * (1.0 - ice_vc);
	}
	if (snow_cov > 0.01) {
		vec3 s_col = mix(vec3(0.82, 0.86, 0.91), vec3(0.91, 0.93, 0.96), fine_n) * (0.90 + 0.12 * a_snow.g);
		alb = mix(alb, s_col, clamp(snow_cov, 0.0, 0.94));
		nxy = mix(nxy, n_snow * 0.45, snow_cov);
		rgh = mix(rgh, 0.82, snow_cov * (1.0 - ice_vc));
	}

	float ao = mix(1.0, 0.74, clamp(cav * 1.15, 0.0, 1.0));
	vec3 n_pert = no_safe_n(vec3(wn.x + nxy.x * 0.42, wn.y, wn.z + nxy.y * 0.42), wn);
	ALBEDO = clamp(alb * ao, vec3(0.02), vec3(0.94));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_pert, 0.0)).xyz);
	ROUGHNESS = clamp(rgh, 0.30, 0.95);
	METALLIC = 0.0;
	SPECULAR = mix(0.14, 0.34, ice_vc);
}
