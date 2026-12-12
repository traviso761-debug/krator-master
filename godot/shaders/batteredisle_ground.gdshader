shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Battered Isle Extinct Cinder-Cone, Olivine-Plug & Upturned Coal-Collar Ground Shader
// (`godot/shaders/batteredisle_ground.gdshader`)
//   station_mode == 0 (`cove`):    `worn-scoria-palagonite` (14 deg dip) + SE `upturned-coal-collar`, +18 m leeward trimline
//   station_mode == 1 (`plug`):    `olivine-plug-basalt` (82 deg vertical columnar basalt + emerald Ni=180 garnierite veins)
//   station_mode == 2 (`rampart`): `worn-scoria-palagonite` (14 deg dip) + radial feeder dikes, razor +56 m WNW megatsunami trimline
//   station_mode == 3 (`strait`):  `upturned-coal-collar` (42 deg dipping sandstone/shale + black coal=201 & oil=78 tar seams), +18 m trimline
// Tracks live `sea_level_m` (`0.0 m` calm/gale, `-12.0 m` WNW / `-3.4 m` leeward drawdown) to expose wet barnacle/coralline dike reefs!
// Strictly `0.0` EMISSION at all hours.

#include "res://shaders/kcolour.gdshaderinc"

uniform int station_mode = 0;
uniform float sea_level_m = 0.0;
uniform float trimline_m = 18.0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-240.0, -240.0, 0.25, 0.0);
uniform vec2 nc_dims = vec2(121.0, 121.0);

// Slot 0: Golden-ochre bedded palagonite tuff (`rock.palagonite`)
uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 1: Columnar & feeder-dike basalt (`rock.basalt.polygonal`)
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 2: Red-black weathered scoria cinders (`ground.scoria`)
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 3: Ultramafic serpentinite / garnierite (`rock.serpentinite`)
uniform sampler2D s3_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 4: Sedimentary coal-measure sandstone & tar parting (`rock.sandstone_blocks_04`)
uniform sampler2D s4_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;

vec3 bi_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 bi_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 bi_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float bi_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(bi_hash22(i).x, bi_hash22(i + vec2(1.0, 0.0)).x, u.x),
		mix(bi_hash22(i + vec2(0.0, 1.0)).x, bi_hash22(i + vec2(1.0, 1.0)).x, u.x),
		u.y
	);
}

float bi_fbm(vec2 p, float salt) {
	return 0.65 * bi_vn(p, salt) + 0.35 * bi_vn(bi_rot37(p) * 2.13 + 3.4, salt + 7.0);
}

void bi_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 wp, vec2 dpdx_xz, vec2 dpdy_xz, vec3 dpdx_3, vec3 dpdy_3,
	float inv_tile, float blend_w, float cliff_k,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp.xz * inv_tile;
	float sc2 = inv_tile * 0.61;
	vec2 p_cliff = vec2((wp.x - wp.z) * 0.7071 + wp.y * 0.18, wp.y * 1.05 + (wp.x + wp.z) * 0.15);
	vec2 uv2 = mix(bi_rot37(wp.xz), p_cliff, cliff_k) * sc2 + vec2(0.29, 0.71);
	vec2 duv2_dx = mix(bi_rot37(dpdx_xz), vec2((dpdx_3.x - dpdx_3.z) * 0.7071 + dpdx_3.y * 0.18, dpdx_3.y * 1.05 + (dpdx_3.x + dpdx_3.z) * 0.15), cliff_k) * sc2;
	vec2 duv2_dy = mix(bi_rot37(dpdy_xz), vec2((dpdy_3.x - dpdy_3.z) * 0.7071 + dpdy_3.y * 0.18, dpdy_3.y * 1.05 + (dpdy_3.x + dpdy_3.z) * 0.15), cliff_k) * sc2;
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, duv2_dx, duv2_dy).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, duv2_dx, duv2_dy).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, duv2_dx, duv2_dy).r;
	float w = max(blend_w * 0.45, cliff_k * 0.92);
	out_a = mix(a1, a2, w);
	out_n = mix(n1, n2, w);
	out_r = mix(r1, r2, w);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn_mesh = bi_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = bi_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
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

	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_k = smoothstep(0.24, 0.56, slope);
	vec3 dpdx_3 = dFdx(wp);
	vec3 dpdy_3 = dFdy(wp);
	vec2 dpdx_xz = dpdx_3.xz;
	vec2 dpdy_xz = dpdy_3.xz;
	float macro_n = bi_fbm(wp.xz * 0.016, 5.0);
	float fine_n = bi_fbm(wp.xz * 0.14, 17.0);

	vec3 a_pal, a_bas, a_sco, a_ser, a_sed;
	vec2 n_pal, n_bas, n_sco, n_ser, n_sed;
	float r_pal, r_bas, r_sco, r_ser, r_sed;
	bi_sample_dual(s0_alb, s0_nrm, s0_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.20, macro_n, cliff_k, a_pal, n_pal, r_pal);
	bi_sample_dual(s1_alb, s1_nrm, s1_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.25, macro_n, cliff_k, a_bas, n_bas, r_bas);
	bi_sample_dual(s2_alb, s2_nrm, s2_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.28, macro_n, cliff_k, a_sco, n_sco, r_sco);
	bi_sample_dual(s3_alb, s3_nrm, s3_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.24, macro_n, cliff_k, a_ser, n_ser, r_ser);
	bi_sample_dual(s4_alb, s4_nrm, s4_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.22, macro_n, cliff_k, a_sed, n_sed, r_sed);

	// Radial feeder-dike rib mask (`18` dikes fanning across the cone)
	float dike_rib = smoothstep(0.84, 0.96, 1.0 - abs(sin((wp.x * 0.026 - wp.z * 0.019) + 1.2 * macro_n)));
	float above_trim = smoothstep(trimline_m - 1.8, trimline_m + 5.5, wp.y);

	vec3 alb = a_pal;
	vec2 nrm_xy = n_pal;
	float rgh = 0.86;

	if (station_mode == 1) {
		// `plug`: `olivine-plug-basalt` (`82 deg` near-vertical dip + emerald `Ni = 180` garnierite-serpentine seams!)
		float dip82 = wp.x * 0.985 + wp.y * 0.14 + 4.5 * macro_n;
		float garn_vein = smoothstep(0.82, 0.95, 1.0 - abs(sin(dip82 * 0.19 + wp.z * 0.03)));
		vec3 col_plug = mix(a_bas * vec3(0.32, 0.34, 0.37), a_ser * vec3(0.28, 0.40, 0.32), 0.42 + 0.3 * macro_n);
		vec3 garn_green = a_ser * vec3(0.22, 0.78, 0.46);
		alb = mix(col_plug, garn_green, garn_vein * 0.82);
		alb = mix(alb, a_sco * vec3(0.36, 0.46, 0.28), (1.0 - cliff_k) * 0.32);
		nrm_xy = mix(n_bas, n_ser, garn_vein * 0.8);
		rgh = mix(0.84, 0.78, garn_vein);
	} else if (station_mode == 3) {
		// `strait`: `upturned-coal-collar` (`42 deg` dipping sandstone/shale + jet-black `coal = 201` & `oil = 78` tar partings!)
		float rock_exp = mix(0.18, 1.0, max(cliff_k, 1.0 - above_trim));
		float dip42 = wp.y * 0.743 + (wp.x * 0.62 + wp.z * 0.25) * 0.669 + 5.8 * macro_n + 1.8 * fine_n;
		float bed_ph = fract(dip42 / 5.4);
		float coal_seam = smoothstep(0.06, 0.13, bed_ph) * (1.0 - smoothstep(0.27, 0.34, bed_ph)) * rock_exp;
		float tar_part = smoothstep(0.58, 0.63, bed_ph) * (1.0 - smoothstep(0.68, 0.73, bed_ph)) * rock_exp;
		alb = a_sed * vec3(0.70, 0.65, 0.56);
		alb = mix(alb, a_bas * vec3(0.08, 0.08, 0.095), coal_seam * 0.92);
		alb = mix(alb, a_sco * vec3(0.14, 0.11, 0.08), tar_part * 0.86);
		// Above +18 m leeward trimline: coastal turf & wrack soil
		alb = mix(alb, mix(alb, vec3(0.22, 0.38, 0.20), 0.58), above_trim * (1.0 - cliff_k * 0.85));
		nrm_xy = mix(n_sed, n_bas, coal_seam);
		rgh = mix(0.86, 0.78, max(coal_seam, tar_part));
	} else {
		// `cove` (0) & `rampart` (2): `worn-scoria-palagonite` (`14 deg` outward dip) stripped bare below megatsunami trimline!
		float rock_exp0 = mix(0.14, 1.0, max(cliff_k, 1.0 - above_trim));
		float dip14 = wp.y * 0.97 + (wp.x * 0.21 + wp.z * 0.12) + 4.8 * macro_n + 1.6 * fine_n;
		float pal_bed = (0.5 + 0.5 * sin(dip14 * 0.72)) * rock_exp0;
		vec3 scoured_pal = mix(a_pal * vec3(0.76, 0.56, 0.30), a_bas * vec3(0.26, 0.27, 0.30), 0.35 * pal_bed);
		scoured_pal = mix(scoured_pal, a_bas * vec3(0.18, 0.19, 0.22), dike_rib * 0.88);
		// Above trimline (+56 m on WNW rampart, +18 m on leeward cove): red-black scoria cinders & wind-sheared turf!
		vec3 upper_scoria = mix(a_sco * vec3(0.42, 0.28, 0.22), vec3(0.20, 0.36, 0.20), (1.0 - cliff_k) * (0.52 + 0.28 * fine_n));
		alb = mix(scoured_pal, upper_scoria, above_trim * (1.0 - dike_rib * 0.55));
		nrm_xy = mix(mix(n_pal, n_bas, dike_rib), n_sco, above_trim);
		// On `cove` SE margin (`x > 165`), expose upturned coal collar beds on scoured rock & cliff exposures!
		if (station_mode == 0) {
			float se_collar = smoothstep(160.0, 218.0, wp.x) * mix(0.12, 1.0, max(cliff_k, 1.0 - above_trim));
			float c_ph = fract((wp.y * 0.74 + wp.x * 0.45 + 5.2 * macro_n + 1.6 * fine_n) / 5.2);
			float c_band = smoothstep(0.08, 0.15, c_ph) * (1.0 - smoothstep(0.27, 0.35, c_ph));
			vec3 collar_col = mix(a_sed * vec3(0.66, 0.61, 0.52), a_bas * vec3(0.08, 0.08, 0.095), c_band * 0.90);
			alb = mix(alb, collar_col, se_collar);
		}
	}

	// Intertidal & Tsunami-Drawdown Exposed Submarine Reef Band (`wp.y <= 1.2 m` down to `sea_level_m`)
	if (station_mode != 1) {
		float exposed_sub = (1.0 - smoothstep(-0.3, 1.4, wp.y)) * smoothstep(sea_level_m - 0.6, sea_level_m + 0.3, wp.y);
		float coralline = smoothstep(0.55, 0.85, fine_n) * (1.0 - smoothstep(-4.5, 0.6, wp.y));
		alb = mix(alb, alb * 0.46 + vec3(0.03, 0.045, 0.04), exposed_sub * 0.82);
		alb = mix(alb, vec3(0.38, 0.24, 0.28), coralline * exposed_sub * 0.35);
		rgh = mix(rgh, 0.48, exposed_sub * 0.72);
	}

	alb *= mix(1.0, 0.70, clamp(cav * 0.85, 0.0, 1.0));

	vec3 t_world = bi_safe_n(vec3(1.0, 0.0, 0.0) - wn * wn.x, vec3(1.0, 0.0, 0.0));
	vec3 b_world = bi_safe_n(cross(wn, t_world), vec3(0.0, 0.0, 1.0));
	vec3 n_world = normalize(wn + (t_world * nrm_xy.x + b_world * nrm_xy.y) * 0.54);

	ALBEDO = clamp(alb, vec3(0.01), vec3(0.95));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);
	ROUGHNESS = clamp(rgh, 0.46, 0.95);
	METALLIC = 0.0;
	SPECULAR = 0.18;
	EMISSION = vec3(0.0);
}
