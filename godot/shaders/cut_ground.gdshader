shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated 1K-PBR The Cut (The Eigenweapon Bowl) Ground & Mirror-Smooth Sawn Megabreccia Shader
// (`godot/shaders/cut_ground.gdshader`):
//   0=`floor` (-1,456 m mirror-smooth concave eigenweapon floor, white salt-steppe flats & bamboo lake)
//   1=`wall`  (-140 m 11 deg mirror-smooth cut wall intersected by ravine & `contact-marble` skarn)
//   2=`face`  (+4,936 m unweathered 28 deg mirror-smooth `rock.cut.polished` megabreccia section
//              dotted with perfect non-overlapping `circlelichen` rings, meeting jagged crest rock!)
// Strict zero-ground-emission rule: 0.0 EMISSION everywhere.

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

// 1. Sawn Unweathered Eigenweapon Megabreccia (`rock.cut.polished`)
uniform sampler2D sawn_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sawn_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sawn_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. White Evaporite Salt-Steppe Flat (`rock.gypsum.bedded`)
uniform sampler2D salt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D salt_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D salt_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Dilihan `contact-marble` & Epidote-Garnet Skarn (`rock.marble.white`)
uniform sampler2D marb_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D marb_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D marb_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Jagged Uncut Outer-Wall Crest Rock (`rock.megabreccia`)
uniform sampler2D crag_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D crag_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D crag_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Hyperbamboo Shore & Ravine Turf (`bark.mossy`)
uniform sampler2D turf_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;

vec3 ct_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 ct_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 ct_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float ct_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = ct_hash22(i).x;
	float b = ct_hash22(i + vec2(1.0, 0.0)).x;
	float c = ct_hash22(i + vec2(0.0, 1.0)).x;
	float d = ct_hash22(i + vec2(1.0, 1.0)).x;
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float ct_fbm(vec2 p, float salt) {
	return 0.56 * ct_vn(p, salt)
		+ 0.28 * ct_vn(ct_rot37(p) * 2.09 + 3.4, salt + 7.0)
		+ 0.16 * ct_vn(ct_rot37(p) * 4.21 - 2.1, salt + 13.0);
}

// Nested non-touching perfect `circlelichen` rings on the bare mirror-smooth cut face!
vec4 ct_circle_lichen(vec2 p) {
	vec2 cell = floor(mod(p / 5.5, 4096.0));
	vec2 fp = fract(p / 5.5) - vec2(0.5);
	vec2 h = ct_hash22(cell);
	if (h.x < 0.42) {
		return vec4(0.0);
	}
	vec2 ctr = (h - vec2(0.5)) * 0.28;
	float r = length(fp - ctr);
	float outer_r = 0.22 + 0.12 * h.y;
	float ring1 = smoothstep(outer_r + 0.015, outer_r - 0.012, r) * smoothstep(outer_r - 0.075, outer_r - 0.045, r);
	float inner_r = outer_r * 0.52;
	float ring2 = (h.y > 0.45) ? (smoothstep(inner_r + 0.014, inner_r - 0.012, r) * smoothstep(inner_r - 0.06, inner_r - 0.03, r)) : 0.0;
	float w = clamp(ring1 + ring2, 0.0, 1.0);
	vec3 col = (h.y > 0.52) ? vec3(0.80, 0.46, 0.12) : vec3(0.64, 0.72, 0.18);
	return vec4(col, w);
}

void ct_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = ct_rot37(wp_xz) * sc2 + vec2(0.35, 0.69);
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, ct_rot37(dpdx_xz) * sc2, ct_rot37(dpdy_xz) * sc2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, ct_rot37(dpdx_xz) * sc2, ct_rot37(dpdy_xz) * sc2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, ct_rot37(dpdx_xz) * sc2, ct_rot37(dpdy_xz) * sc2).r;
	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn_mesh = ct_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = ct_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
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

	vec3 vc = vec3(0.45, 0.44, 0.40);
	if (use_vc) {
		vc = COLOR.rgb;
	} else if (has_far_col_tex) {
		vec2 fuv = clamp(((wp.xz - far_col_box.xy) * far_col_box.z + vec2(0.5)) / max(far_col_box.w, 1.0), vec2(0.0), vec2(1.0));
		vc = textureLod(far_col_tex, fuv, 0.0).rgb;
	}

	vec2 dpdx_xz = dFdx(wp.xz);
	vec2 dpdy_xz = dFdy(wp.xz);
	float macro_n = ct_fbm(wp.xz * 0.02, 9.0);
	float dual_w = smoothstep(0.30, 0.70, macro_n);

	vec3 a_sawn, a_salt, a_marb, a_crag, a_turf;
	vec2 n_sawn, n_salt, n_marb, n_crag, n_turf;
	float r_sawn, r_salt, r_marb, r_crag, r_turf;
	ct_sample_dual(sawn_alb, sawn_nrm, sawn_rgh, wp.xz, dpdx_xz, dpdy_xz, 0.065, dual_w, a_sawn, n_sawn, r_sawn);
	ct_sample_dual(salt_alb, salt_nrm, salt_rgh, wp.xz, dpdx_xz, dpdy_xz, 0.11, dual_w, a_salt, n_salt, r_salt);
	ct_sample_dual(marb_alb, marb_nrm, marb_rgh, wp.xz, dpdx_xz, dpdy_xz, 0.09, dual_w, a_marb, n_marb, r_marb);
	ct_sample_dual(crag_alb, crag_nrm, crag_rgh, wp.xz, dpdx_xz, dpdy_xz, 0.10, dual_w, a_crag, n_crag, r_crag);
	ct_sample_dual(turf_alb, turf_nrm, turf_rgh, wp.xz, dpdx_xz, dpdy_xz, 0.15, dual_w, a_turf, n_turf, r_turf);

	vec3 alb = a_turf * vec3(0.76, 0.90, 0.68);
	vec2 nxy = n_turf;
	float rgh = 0.86;
	float n_str = 0.40;

	if (station_mode == 0) {
		// `floor`: lush hyperbamboo shore turf (`vc.g` dominant) transitioning cleanly to bright evaporite salt steppe!
		float salt_k = smoothstep(0.46, 0.68, (vc.r + vc.b) * 0.5) * (1.0 - smoothstep(0.06, 0.16, vc.g - vc.r));
		vec3 salt_col = mix(vec3(0.76, 0.74, 0.69), vec3(0.86, 0.84, 0.79), a_salt.r);
		alb = mix(alb, salt_col, salt_k);
		// Mirror-smooth eigenweapon cut floor: almost zero micro-bump on the salt steppe!
		nxy = mix(n_turf * 0.45, n_salt * 0.14, salt_k);
		rgh = mix(0.86, 0.78, salt_k);
		n_str = mix(0.32, 0.10, salt_k);
	} else if (station_mode == 1) {
		// `wall`: 11 deg mirror-smooth cut wall + `contact-marble` white/blue-veined skarn scarp + green ravine
		float green_k = smoothstep(0.04, 0.14, vc.g - max(vc.r, vc.b) * 0.92);
		float marb_k = smoothstep(0.56, 0.76, vc.b) * (1.0 - green_k);
		// Epidote-garnet-magnetite skarn selvage bands across the contact-marble!
		float skarn_band = smoothstep(0.68, 0.88, sin(wp.y * 0.85 + macro_n * 3.2));
		vec3 marb_col = mix(a_marb * vec3(0.92, 0.93, 0.96), vec3(0.24, 0.34, 0.26), skarn_band * 0.65);
		alb = mix(a_sawn * vec3(0.96, 0.92, 0.88), marb_col, marb_k);
		alb = mix(alb, a_turf * vec3(0.78, 0.90, 0.68), green_k);
		nxy = mix(n_sawn * 0.12, n_turf * 0.5, green_k);
		rgh = mix(0.64, 0.86, green_k);
		n_str = mix(0.10, 0.42, green_k);
	} else {
		// `face`: razor boundary between the unweathered 28 deg mirror-smooth sawn `rock.cut.polished` megabreccia
		// (`vc.b > vc.g + 0.04`) and the jagged broken Outer Wall mountain crest (`rock.megabreccia` + alpine turf)!
		float cut_k = smoothstep(0.01, 0.09, vc.b - vc.g);
		float green_f = smoothstep(0.04, 0.14, vc.g - vc.r);
		vec3 outside_col = mix(a_crag * vec3(0.84, 0.80, 0.76), a_turf * vec3(0.74, 0.84, 0.64), green_f);

		// Sawn megabreccia blocks sliced flat with zero relief bump (`n_str -> 0.04`!) + nested perfect `circlelichen` rings!
		vec3 sawn_col = a_sawn * vec3(0.98, 0.95, 0.92);
		vec4 lich = ct_circle_lichen(wp.xz);
		sawn_col = mix(sawn_col, lich.rgb, lich.a * 0.88);

		alb = mix(outside_col, sawn_col, cut_k);
		nxy = mix(n_crag, n_sawn * 0.06, cut_k);
		rgh = mix(0.88, mix(0.50, 0.84, lich.a), cut_k);
		n_str = mix(0.55, 0.05, cut_k);
	}

	float ao = mix(1.0, 0.78, clamp(cav, 0.0, 1.0));
	vec3 n_pert = ct_safe_n(vec3(wn.x + nxy.x * n_str, wn.y, wn.z + nxy.y * n_str), wn);
	ALBEDO = clamp(alb * ao, vec3(0.02), vec3(0.92));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_pert, 0.0)).xyz);
	ROUGHNESS = clamp(rgh, 0.48, 0.94);
	METALLIC = 0.0;
	SPECULAR = 0.16;
}
