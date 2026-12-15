shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated 1K-PBR 12-Crater Secondary-Impact Boreal Archipelago Shader for Ricochet Peaks
// (`godot/shaders/ricochetpeaks_ground.gdshader`):
//   0=`ringlake`   (+3,250 m Dfb annular moat-lake, central rebound peak & radial shatter-cone suevite tors)
//   1=`notch`      (+3,820 m Dfc Skipper's Notch V-septum pass between twin crater lakes)
//   2=`vents`      (+3,180 m Dfb hydrothermal crater basin with bare >60 C sulfur/copper sinter rings)
//   3=`glasssheet` (+3,580 m Dfc frost-cracked glazed black `tagamite` impact-melt glass pavement & Fe-Ni-Au veins)
//   4=`highbowl`   (+5,100 m ET -12.5 C frozen crater tarn & Erebus fumarolic rime-ice snowfield)
// Strict zero-bioluminescence & matte-organic rules: zero EMISSION, dry ground roughness 0.74..0.95
// (glazed `tagamite` impact-melt glass ~0.50).

#include "res://shaders/kcolour.gdshaderinc"

// 0=ringlake, 1=notch, 2=vents, 3=glasssheet, 4=highbowl
uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// 1. Suevite Impact Breccia & Shatter-Cone Rock (`rock.megabreccia`)
uniform sampler2D suev_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D suev_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D suev_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. Boreal Forest Duff, Sedge & Lichen (`bark.mossy`)
uniform sampler2D moss_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Glazed Black Tagamite Impact-Melt Glass (`ground.obsidian`)
uniform sampler2D taga_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D taga_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D taga_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Hydrothermal Sinter & Sulfur Apron (`rock.tuff`)
uniform sampler2D sint_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sint_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sint_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Frost-Shattered Crater Wall Basalt (`rock.basalt.frostshatter`)
uniform sampler2D crat_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D crat_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D crat_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 6. High-Bowl Firn Snow & Rime Crust (`rock.gypsum.bedded`)
uniform sampler2D snow_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 rp_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 rp_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

float rp_hash12(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float rp_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(rp_hash12(i), rp_hash12(i + vec2(1.0, 0.0)), u.x),
		mix(rp_hash12(i + vec2(0.0, 1.0)), rp_hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float rp_fbm(vec2 p, float salt) {
	return 0.56 * rp_vn(p, salt)
		+ 0.28 * rp_vn(rp_rot37(p) * 2.09 + 3.4, salt + 7.0)
		+ 0.16 * rp_vn(rp_rot37(p) * 4.21 - 2.1, salt + 13.0);
}

void rp_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = rp_rot37(wp_xz) * sc2 + vec2(0.35, 0.69);
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, rp_rot37(dpdx_xz) * sc2, rp_rot37(dpdy_xz) * sc2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, rp_rot37(dpdx_xz) * sc2, rp_rot37(dpdy_xz) * sc2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, rp_rot37(dpdx_xz) * sc2, rp_rot37(dpdy_xz) * sc2).r;
	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void rp_sample_cliff_tri(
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

// Radial horsetail shatter-cone striations & overturned ejecta strata on secondary-crater walls!
float rp_shatter_cliff_field(vec3 p, out float out_ejecta, out float out_coul) {
	float cone_fan = 1.0 - abs(rp_vn(vec2((p.x + p.z * 0.75) * 0.45 + p.y * 0.08, p.y * 0.04), 53.0) * 2.0 - 1.0);
	out_ejecta = 0.5 + 0.5 * sin((p.y + rp_fbm(p.xz * 0.02, 59.0) * 18.0) * 0.22);
	float coul = 1.0 - abs(rp_vn(vec2((p.x - p.z * 0.55) * 0.06, p.y * 0.014), 67.0) * 2.0 - 1.0);
	out_coul = clamp(pow(clamp(1.0 - coul, 0.0, 1.0), 3.5) * 0.72, 0.0, 1.0);
	return clamp(0.60 * cone_fan + 0.40 * out_ejecta - 0.28 * out_coul, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = rp_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	float px_3d = max(max(length(dpdx), length(dpdy)), dist * 0.0018);

	vec3 base_vc = vec3(0.28, 0.34, 0.22);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	vec3 wn = rp_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float raw_wet = 0.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			wn = rp_safe_n(mix(wn, vec3(nxz.x, ny, nxz.y), 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
			raw_wet = nc.a * nc_edge;
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.15, 0.38, steep);
	float oct_b = smoothstep(0.24, 0.76, rp_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = rp_fbm(v_wp.xz * 0.015, 29.0);
	float det_fade = 1.0 - smoothstep(160.0, 580.0, dist);

	vec3 a_sv, a_ms, a_tg, a_sn, a_cr, a_sw;
	vec2 n_sv, n_ms, n_tg, n_sn, n_cr, n_sw;
	float r_sv, r_ms, r_tg, r_sn, r_cr, r_sw;

	rp_sample_dual(suev_alb, suev_nrm, suev_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.8, oct_b, a_sv, n_sv, r_sv);
	rp_sample_dual(moss_alb, moss_nrm, moss_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.0, oct_b, a_ms, n_ms, r_ms);
	rp_sample_dual(taga_alb, taga_nrm, taga_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.8, oct_b, a_tg, n_tg, r_tg);
	rp_sample_dual(sint_alb, sint_nrm, sint_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.0, oct_b, a_sn, n_sn, r_sn);
	rp_sample_dual(crat_alb, crat_nrm, crat_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.6, oct_b, a_cr, n_cr, r_cr);
	rp_sample_dual(snow_alb, snow_nrm, snow_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.2, oct_b, a_sw, n_sw, r_sw);

	float sinter_w = smoothstep(0.55, 0.70, min(base_vc.r, base_vc.g));
	float taga_w = 1.0 - smoothstep(0.10, 0.18, max(base_vc.r, max(base_vc.g, base_vc.b)));

	// Boreal suevite & spruce-larch duff default (`ringlake`, `notch`)
	vec3 c = mix(a_ms * vec3(0.24, 0.34, 0.18), a_sv * vec3(0.42, 0.40, 0.37), 0.42) * (0.85 + 0.30 * mac_v);
	vec2 tn_ground = mix(n_ms, n_sv, 0.45);
	float rough = 0.87;
	float spec = 0.12;

	if (station_mode == 2 && sinter_w > 0.02) {
		// VENTS (+3,180 m): hydrothermal silica/sulfur/copper sinter aprons around the 6 boiling crater fumaroles!
		float sulf = smoothstep(0.14, 0.26, min(base_vc.r, base_vc.g) - base_vc.b);
		vec3 sin_c = mix(a_sn * vec3(0.76, 0.74, 0.68), a_sn * vec3(0.78, 0.68, 0.18), sulf * 0.85);
		c = mix(c, sin_c, sinter_w * 0.90);
		tn_ground = mix(tn_ground, n_sn * 1.15, sinter_w);
		rough = mix(0.87, 0.79, sinter_w);
	} else if (station_mode == 3) {
		// GLASSSHEET (+3,580 m): frost-cracked glazed black `tagamite` impact-melt glass pavement veined with meteoritic Fe-Ni-Au!
		float r1 = 1.0 - abs(rp_vn(v_wp.xz * 0.22 + vec2(mac_v * 1.6), 97.0) * 2.0 - 1.0);
		float r2 = 1.0 - abs(rp_vn(rp_rot37(v_wp.xz) * 0.31 - vec2(mac_v * 1.4), 103.0) * 2.0 - 1.0);
		float crack = smoothstep(0.90, 0.985, max(r1, r2));
		float feni = smoothstep(0.84, 0.95, rp_fbm(v_wp.xz * 0.14, 109.0)) * taga_w;
		vec3 glass_c = mix(a_tg * vec3(0.09, 0.10, 0.125), a_ms * vec3(0.24, 0.36, 0.20), crack * 0.72);
		glass_c = mix(glass_c, vec3(0.60, 0.50, 0.28), feni * 0.75);
		c = mix(c, glass_c, taga_w * 0.94);
		tn_ground = mix(tn_ground, n_tg * 0.85, taga_w);
		rough = mix(0.86, 0.52, taga_w * (1.0 - crack));
		spec = mix(0.12, 0.20, taga_w);
	} else if (station_mode == 4) {
		// HIGHBOWL (+5,100 m, ET, -12.5 C): frozen rime-ice crater bowl & dark frost-shattered suevite rim
		float snow_w = smoothstep(0.55, 0.74, base_vc.b) * (1.0 - cliff_w * 0.82);
		vec3 firn = mix(a_sw * vec3(0.78, 0.83, 0.90), vec3(0.88, 0.91, 0.96), 0.45 + 0.22 * mac_v);
		c = mix(a_cr * vec3(0.28, 0.30, 0.33), firn, snow_w);
		tn_ground = mix(n_cr, n_sw * 0.75, snow_w);
		rough = mix(0.86, 0.78, snow_w);
	}

	float ao = clamp(cav, 0.28, 1.0);
	if (cliff_w > 0.005) {
		vec3 an = abs(wn);
		vec2 w_lat = vec2(an.x, an.z) / max(an.x + an.z, 1e-4);
		float ej = 0.0;
		float coul = 0.0;
		float cl_h = rp_shatter_cliff_field(v_wp, ej, coul);
		float nyq_c = 1.0 - smoothstep(0.45, 2.4, px_3d);
		if (nyq_c > 0.01) {
			float eps_c = clamp(px_3d * 0.85, 0.16, 0.55);
			float d1, d2;
			float gx = rp_shatter_cliff_field(v_wp + vec3(eps_c, 0.0, 0.0), d1, d2) - cl_h;
			float gy = rp_shatter_cliff_field(v_wp + vec3(0.0, eps_c, 0.0), d1, d2) - cl_h;
			float gz = rp_shatter_cliff_field(v_wp + vec3(0.0, 0.0, eps_c), d1, d2) - cl_h;
			vec3 grad = vec3(gx, gy, gz) / eps_c;
			grad -= wn * dot(grad, wn);
			wn = rp_safe_n(wn - grad * (0.80 * cliff_w * nyq_c), wn);
		}
		vec3 sv_a, cr_a; vec2 sv_n, cr_n; float sv_r, cr_r;
		rp_sample_cliff_tri(suev_alb, suev_nrm, suev_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.8, sv_a, sv_n, sv_r);
		rp_sample_cliff_tri(crat_alb, crat_nrm, crat_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.6, cr_a, cr_n, cr_r);
		vec3 cl_col = mix(cr_a * vec3(0.24, 0.25, 0.28), sv_a * vec3(0.46, 0.43, 0.39), ej * 0.55);
		cl_col *= (0.78 + 0.38 * cl_h) * (1.0 - 0.40 * coul);
		c = mix(c, cl_col, cliff_w);
		wn = rp_safe_n(wn + vec3(sv_n.x * w_lat.y, sv_n.y, sv_n.x * w_lat.x) * (0.85 * cliff_w * det_fade), wn);
		rough = mix(rough, 0.85, cliff_w);
		ao *= mix(1.0, clamp(1.0 - 0.38 * coul, 0.28, 1.0), cliff_w);
	} else {
		wn = rp_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * (0.34 * det_fade), wn);
	}

	float shore_damp = smoothstep(0.58, 0.95, raw_wet) * (1.0 - float(station_mode == 4));
	if (shore_damp > 0.01) {
		c *= mix(1.0, 0.72, shore_damp);
		rough = mix(rough, 0.56, shore_damp * 0.65);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.0)));
	NORMAL = rp_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.48, 0.96);
	SPECULAR = clamp(spec, 0.08, 0.24);
	AO = clamp(ao, 0.22, 1.0);
	AO_LIGHT_AFFECT = 0.52;
}
