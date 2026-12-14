shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Godstep 4-Step Ponded Titanium-Basalt, Rille, Cold-Hearth Nemetos, Redlands Breakaway/Playa & Red-Soil Wall Shader
// (`godot/shaders/godstep_ground.gdshader`)
//   station_mode == 0 (`bench`):    Weathered brown-black ilmenite `tibasalt` colonnades, ochre `palagonite` spring partings, black-sand dunes & north-moss scoria
//   station_mode == 1 (`rille`):    Collapsed `tube_god_07` rille basalt rims, spatter scoria, parting seep streaks & cave-mouth guano/salt apron
//   station_mode == 2 (`hearths`):  High-Ti basalt bench + iron-red warm spring (`nemetos`) eye & snow-free green moss apron around Cold Hearths
//   station_mode == 3 (`redlands`): Polygon-cracked white *Saltomagos* evaporite salt playa (`0` plants in core!) + brick-red WA laterite/kaolin breakaway pediments
//   station_mode == 4 (`wall`):     Deep red iron-rich volcanic laterite terrace loam, irrigated `redstalk` furrows & mossy basalt steps
// Strictly `0.0` EMISSION at all hours, matte `0.78..0.95` roughness.

#include "res://shaders/kcolour.gdshaderinc"

uniform int station_mode = 0;
uniform vec2 pan_center = vec2(3235.0, 1055.0);
uniform float pan_core_radius = 128.0;
uniform vec2 nemetos_eye = vec2(-462.0, 268.0);
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-240.0, -240.0, 0.25, 0.0);
uniform vec2 nc_dims = vec2(121.0, 121.0);

// Slot 0: Ponded weathered brown-black titanium basalt (`rock.basalt.titanium`)
uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 1: Recessed ochre palagonite aquitard & steppe soil (`rock.palagonite`)
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 2: Black basalt sand & scoria cinders (`ground.sand.black`)
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 3: Brick-red laterite ironstone & red-wall terrace soil (`rock.laterite`)
uniform sampler2D s3_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 4: *Saltomagos* polygon-cracked salt crust & pallid kaolin (`ground.efflorescence`)
uniform sampler2D s4_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;

vec3 gp_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 gp_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 gp_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float gp_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(gp_hash22(i).x, gp_hash22(i + vec2(1.0, 0.0)).x, u.x),
		mix(gp_hash22(i + vec2(0.0, 1.0)).x, gp_hash22(i + vec2(1.0, 1.0)).x, u.x),
		u.y
	);
}

float gp_fbm(vec2 p, float salt) {
	return 0.65 * gp_vn(p, salt) + 0.35 * gp_vn(gp_rot37(p) * 2.13 + 3.4, salt + 7.0);
}

float gp_voronoi_edge(vec2 xz, float cell_m) {
	vec2 p = mod(xz / max(cell_m, 0.2), 4096.0);
	vec2 ip = floor(p);
	vec2 fp = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 o = vec2(float(i), float(j));
			vec2 h = gp_hash22(ip + o);
			vec2 r = o + 0.16 + 0.68 * h - fp;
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

void gp_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 wp, vec2 dpdx_xz, vec2 dpdy_xz, vec3 dpdx_3, vec3 dpdy_3,
	float inv_tile, float blend_w, float cliff_k,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp.xz * inv_tile;
	float sc2 = inv_tile * 0.61;
	vec2 p_cliff = vec2((wp.x - wp.z) * 0.7071 + wp.y * 0.18, wp.y * 1.05 + (wp.x + wp.z) * 0.15);
	vec2 uv2 = mix(gp_rot37(wp.xz), p_cliff, cliff_k) * sc2 + vec2(0.33, 0.69);
	vec2 duv2_dx = mix(gp_rot37(dpdx_xz), vec2((dpdx_3.x - dpdx_3.z) * 0.7071 + dpdx_3.y * 0.18, dpdx_3.y * 1.05 + (dpdx_3.x + dpdx_3.z) * 0.15), cliff_k) * sc2;
	vec2 duv2_dy = mix(gp_rot37(dpdy_xz), vec2((dpdy_3.x - dpdy_3.z) * 0.7071 + dpdy_3.y * 0.18, dpdy_3.y * 1.05 + (dpdy_3.x + dpdy_3.z) * 0.15), cliff_k) * sc2;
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
	v_wn_mesh = gp_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = gp_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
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
	float cliff_k = smoothstep(0.22, 0.54, slope);
	float north_k = clamp(-wn.z, 0.0, 1.0); // `-Z` is north in Krator (`+X` east, `+Z` south)!
	vec3 dpdx_3 = dFdx(wp);
	vec3 dpdy_3 = dFdy(wp);
	vec2 dpdx_xz = dpdx_3.xz;
	vec2 dpdy_xz = dpdy_3.xz;
	float macro_n = gp_fbm(wp.xz * 0.014, 7.0);
	float fine_n = gp_fbm(wp.xz * 0.15, 23.0);

	vec3 a_ti, a_pal, a_blk, a_lat, a_salt;
	vec2 n_ti, n_pal, n_blk, n_lat, n_salt;
	float r_ti, r_pal, r_blk, r_lat, r_salt;
	gp_sample_dual(s0_alb, s0_nrm, s0_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.22, macro_n, cliff_k, a_ti, n_ti, r_ti);
	gp_sample_dual(s1_alb, s1_nrm, s1_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.24, macro_n, cliff_k, a_pal, n_pal, r_pal);
	gp_sample_dual(s2_alb, s2_nrm, s2_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.30, macro_n, cliff_k, a_blk, n_blk, r_blk);
	gp_sample_dual(s3_alb, s3_nrm, s3_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.25, macro_n, cliff_k, a_lat, n_lat, r_lat);
	gp_sample_dual(s4_alb, s4_nrm, s4_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.32, macro_n, cliff_k, a_salt, n_salt, r_salt);

	// Ponded titanium-basalt flow-unit stratigraphy (`~14 m` flows: colonnade -> hackly entablature -> recessed ochre palagonite parting!)
	float flow_u = fract((wp.y + 1.8 * macro_n) / 14.0);
	float pal_parting = smoothstep(0.0, 0.08, flow_u) * (1.0 - smoothstep(0.14, 0.22, flow_u)) * cliff_k;
	vec3 tibasalt_col = mix(a_ti * vec3(0.32, 0.29, 0.27), a_blk * vec3(0.24, 0.23, 0.23), 0.35 + 0.3 * fine_n);
	tibasalt_col = mix(tibasalt_col, a_pal * vec3(0.78, 0.56, 0.28), pal_parting * 0.90);

	vec3 alb = tibasalt_col;
	vec2 nrm_xy = mix(n_ti, n_pal, pal_parting);
	float rgh = 0.86;

	if (station_mode == 0 || station_mode == 1) {
		// `bench` (0) & `rille` (1): Steppe turf on flats, black basalt-sand ripples in hollows, emerald moss on north slopes!
		float dune_k = (1.0 - cliff_k) * smoothstep(0.56, 0.82, macro_n);
		float step_turf = (1.0 - cliff_k) * (1.0 - dune_k) * (0.45 + 0.35 * fine_n);
		float north_moss = smoothstep(0.08, 0.34, north_k) * (0.55 + 0.45 * fine_n);
		alb = mix(alb, a_pal * vec3(0.42, 0.44, 0.28), step_turf * 0.68);
		alb = mix(alb, a_blk * vec3(0.16, 0.165, 0.18), dune_k * 0.82);
		alb = mix(alb, vec3(0.18, 0.42, 0.20), north_moss * 0.64);
		nrm_xy = mix(nrm_xy, n_blk, dune_k * 0.7);
	} else if (station_mode == 2) {
		// `hearths`: Cold-Hearth basalt bench + iron-red nemetos warm-spring eye & rich emerald moss lawn!
		float d_eye = length(wp.xz - nemetos_eye);
		float red_eye = 1.0 - smoothstep(3.5, 11.0, d_eye);
		float moss_lawn = (1.0 - red_eye) * (1.0 - smoothstep(14.0, 38.0, d_eye));
		alb = mix(tibasalt_col, a_pal * vec3(0.40, 0.39, 0.30), (1.0 - cliff_k) * 0.48);
		alb = mix(alb, vec3(0.18, 0.44, 0.22), moss_lawn * 0.84);
		alb = mix(alb, a_lat * vec3(0.68, 0.22, 0.12), red_eye * 0.90);
		nrm_xy = mix(n_ti, n_lat, red_eye);
	} else if (station_mode == 3) {
		// `redlands`: *Saltomagos* polygon-cracked white evaporite salt playa (`r < pan_core_radius`)
		// surrounded by Western-Australia brick-red laterite ironstone & white pallid-kaolin breakaway pediments!
		float d_pan = length(wp.xz - pan_center);
		float pan_k = 1.0 - smoothstep(pan_core_radius - 18.0, pan_core_radius + 26.0, d_pan);
		float poly_edge = gp_voronoi_edge(wp.xz, 2.35);
		float salt_ridge = 1.0 - smoothstep(0.02, 0.13, poly_edge);
		vec3 salt_pan = mix(a_salt * vec3(0.92, 0.91, 0.89), vec3(0.98, 0.98, 0.97), salt_ridge * 0.72);
		salt_pan = mix(salt_pan, a_lat * vec3(0.76, 0.56, 0.44), (1.0 - salt_ridge) * 0.18 * fine_n);

		// Outer WA-style red ironstone duricrust + white pallid kaolin middle band on steep breakaway slopes!
		float kaolin_band = cliff_k * smoothstep(0.28, 0.45, fract(wp.y / 11.0)) * (1.0 - smoothstep(0.62, 0.78, fract(wp.y / 11.0)));
		vec3 red_pediment = mix(a_lat * vec3(0.72, 0.30, 0.18), a_pal * vec3(0.64, 0.38, 0.24), 0.35 * macro_n);
		red_pediment = mix(red_pediment, a_salt * vec3(0.90, 0.87, 0.82), kaolin_band * 0.88);

		alb = mix(red_pediment, salt_pan, pan_k);
		nrm_xy = mix(n_lat, n_salt, max(pan_k, kaolin_band));
		rgh = mix(0.86, 0.80, pan_k);
	} else {
		// `wall`: Terraced red-laterite soil waterfalls (*Guli Blaca* & *Rrivar Cistal*) & spiral-forest humus!
		vec3 red_terrace = mix(a_lat * vec3(0.60, 0.25, 0.16), vec3(0.20, 0.38, 0.18), (1.0 - cliff_k) * (0.46 + 0.35 * macro_n));
		alb = mix(red_terrace, tibasalt_col, cliff_k * 0.78);
		nrm_xy = mix(n_lat, n_ti, cliff_k * 0.78);
	}

	alb *= mix(1.0, 0.72, clamp(cav * 0.85, 0.0, 1.0));

	vec3 t_world = gp_safe_n(vec3(1.0, 0.0, 0.0) - wn * wn.x, vec3(1.0, 0.0, 0.0));
	vec3 b_world = gp_safe_n(cross(wn, t_world), vec3(0.0, 0.0, 1.0));
	vec3 n_world = normalize(wn + (t_world * nrm_xy.x + b_world * nrm_xy.y) * 0.54);

	ALBEDO = clamp(alb, vec3(0.01), vec3(0.96));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);
	ROUGHNESS = clamp(rgh, 0.78, 0.95);
	METALLIC = 0.0;
	SPECULAR = 0.16;
	EMISSION = vec3(0.0);
}
