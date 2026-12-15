shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Unified 1K-PBR NW Ultramafic-Serpentinite-Surtseyan-Foredeep Region Ground Shader
// (`godot/shaders/nw_arch_region_ground.gdshader`)
//   biome_mode:
//     0 = The Arch (`confluence`, `dome`, `barrens`, `sound`, `cove`, `lakes`: green-black chrysotile serpentinite,
//         brick-red nickel-laterite & apple-green garnierite lavakas, chalk-white brucite/travertine, ropy basalt)
//     1 = Steaming Seamounts (`coast`, `caldera`, `laze-shoal`: jet-black Surtseyan tephra sand, golden-ochre bedded
//         palagonite tuff, native yellow sulphur fumarole crusts, chloride-quenched vesicular lava delta)
//     2 = The Drownlands (`shoal`, `bar`, `drowned`, `skerry`: waxy serpentinite skerries & brucite rims, +48.0 m
//         megatsunami trimline, imbricated boulder bar, and SE sedimentary `drown-coal-measure` sandstone/shale/coal seams)
//     3 = Arcflow / Kulaneva (`klint`, `koski`, `seep`, `neva`, `auger`: golden kukersite oil-shale over blue-green
//         glauconite clay, Bushveld black-chromitite/bronze-pyroxenite/white-anorthosite zebra cumulates, cerulean tufa,
//         raha-maak penny-ore bog vs Mg/Ca>8 ruby-crimson Carnelian serpentinite & 68 m bone-white Orbital Bleach-Swath)
// C2-quintic `mod(p, 4096.0)` noise, strictly `0.0` EMISSION, matte rock/soil roughness `0.76..0.94`.

#include "res://shaders/kcolour.gdshaderinc"

uniform int biome_mode = 0;
uniform int station_mode = 0;
uniform float tide_level_m = 0.0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// Slot 0: Green-black waxy Serpentinite (`drownlands/tex/serpRock` or `arcflow/tex/rock.serpentinite`)
uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 1: Chalk-white Lost-City Brucite / Travertine / Bleach-Ceramic (`drownlands/tex/brucite`)
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 2: Brick-Red Nickel-Laterite / Golden Palagonite Tuff / Kukersite Oil-Shale (`rock.laterite` / `rock.palagonite`)
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 3: Black Vesicular Basalt / Tephra Sand / Coal-Measure / Zebra Cumulate (`drownlands/tex/coalRock` / `rock.cumulate`)
uniform sampler2D s3_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 4: Ultramafic Humus / Alvar Moss / Carnelian Ruby Turf (`bark.mossy` / `carnelian.ruby`)
uniform sampler2D s4_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;

vec3 na_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 na_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 na_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float na_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = na_hash22(i).x;
	float b = na_hash22(i + vec2(1.0, 0.0)).x;
	float c = na_hash22(i + vec2(0.0, 1.0)).x;
	float d = na_hash22(i + vec2(1.0, 1.0)).x;
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float na_fbm(vec2 p, float salt) {
	return 0.65 * na_vn(p, salt)
		+ 0.35 * na_vn(na_rot37(p) * 2.13 + 3.4, salt + 7.0);
}

vec2 na_voronoi_edge_id(vec2 xz, float cell_m) {
	vec2 p = mod(xz / max(cell_m, 0.2), 4096.0);
	vec2 ip = floor(p);
	vec2 fp = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	float cid = 0.5;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 o = vec2(float(i), float(j));
			vec2 h = na_hash22(ip + o);
			vec2 r = o + 0.16 + 0.68 * h - fp;
			float d = dot(r, r);
			if (d < d1) {
				d2 = d1;
				d1 = d;
				cid = h.y;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return vec2(sqrt(d2) - sqrt(d1), cid);
}

void na_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 wp, vec2 dpdx_xz, vec2 dpdy_xz, vec3 dpdx_3, vec3 dpdy_3,
	float inv_tile, float blend_w, float cliff_k,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp.xz * inv_tile;
	float sc2 = inv_tile * 0.62;
	vec2 p_cliff = vec2((wp.x - wp.z) * 0.7071 + wp.y * 0.18, wp.y * 1.05 + (wp.x + wp.z) * 0.15);
	vec2 uv2 = mix(na_rot37(wp.xz), p_cliff, cliff_k) * sc2 + vec2(0.35, 0.69);
	vec2 duv2_dx = mix(na_rot37(dpdx_xz), vec2((dpdx_3.x - dpdx_3.z) * 0.7071 + dpdx_3.y * 0.18, dpdx_3.y * 1.05 + (dpdx_3.x + dpdx_3.z) * 0.15), cliff_k) * sc2;
	vec2 duv2_dy = mix(na_rot37(dpdy_xz), vec2((dpdy_3.x - dpdy_3.z) * 0.7071 + dpdy_3.y * 0.18, dpdy_3.y * 1.05 + (dpdy_3.x + dpdy_3.z) * 0.15), cliff_k) * sc2;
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
	v_wn_mesh = na_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = na_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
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

	vec3 vc = vec3(0.18, 0.32, 0.24);
	if (use_vc) {
		vc = COLOR.rgb;
	} else if (has_far_col_tex) {
		vec2 fuv = clamp(((wp.xz - far_col_box.xy) * far_col_box.z + vec2(0.5)) / max(far_col_box.w, 1.0), vec2(0.0), vec2(1.0));
		vc = textureLod(far_col_tex, fuv, 0.0).rgb;
	}

	vec3 cam_wp = (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float cam_d = length(wp - cam_wp);
	float detail_fade = 1.0 - smoothstep(260.0, 1350.0, cam_d);

	vec3 dpdx_3 = dFdx(wp);
	vec3 dpdy_3 = dFdy(wp);
	vec2 dpdx_xz = dpdx_3.xz;
	vec2 dpdy_xz = dpdy_3.xz;
	float macro_n = na_fbm(wp.xz * 0.017, 7.0);
	float fine_n = mix(0.5, na_fbm(wp.xz * 0.14, 23.0), detail_fade);
	float dual_w = smoothstep(0.28, 0.72, macro_n);

	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	float steep_k = smoothstep(0.16, 0.44, slope);
	float cliff_uv_k = smoothstep(0.22, 0.54, slope);

	vec3 a0, a1, a2, a3, a4;
	vec2 n0, n1, n2, n3, n4;
	float r0, r1, r2, r3, r4;
	na_sample_dual(s0_alb, s0_nrm, s0_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.13, dual_w, cliff_uv_k, a0, n0, r0);
	na_sample_dual(s1_alb, s1_nrm, s1_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.15, dual_w, cliff_uv_k, a1, n1, r1);
	na_sample_dual(s2_alb, s2_nrm, s2_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.12, dual_w, cliff_uv_k, a2, n2, r2);
	na_sample_dual(s3_alb, s3_nrm, s3_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.14, dual_w, cliff_uv_k, a3, n3, r3);
	na_sample_dual(s4_alb, s4_nrm, s4_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.17, dual_w, cliff_uv_k, a4, n4, r4);

	// Single unified domain-warped Voronoi cell lookup per fragment (natural sinuous chrysotile shear veins, zero straight grid!)
	float vor_cell = (biome_mode == 1 && station_mode == 0) ? 2.4 : ((biome_mode == 2 && station_mode == 1) ? 5.8 : 8.5);
	vec2 vor_warp = vec2(macro_n - 0.5, fine_n - 0.5) * (vor_cell * 0.78);
	vec2 vor = na_voronoi_edge_id(wp.xz + vec2(wp.y * 0.22) + vor_warp, vor_cell);
	float vein_line = (1.0 - smoothstep(0.012, 0.058, vor.x)) * detail_fade;

	// Decoded regional vertex-color masks
	float white_brucite_vc = smoothstep(0.66, 0.82, min(vc.r, min(vc.g, vc.b)));
	float red_lat_vc = smoothstep(0.18, 0.34, vc.r - vc.g) * (1.0 - smoothstep(0.05, 0.16, vc.b - vc.g));
	float garnierite_vc = smoothstep(0.18, 0.34, vc.g - vc.r) * smoothstep(0.46, 0.62, vc.g);
	float sulphur_vc = smoothstep(0.55, 0.70, vc.r) * smoothstep(0.50, 0.65, vc.g) * (1.0 - smoothstep(0.24, 0.38, vc.b));
	float dark_basalt_vc = 1.0 - smoothstep(0.14, 0.23, max(vc.r, max(vc.g, vc.b)));
	float carnelian_vc = smoothstep(0.16, 0.28, vc.r - vc.g) * smoothstep(0.01, 0.08, vc.b - vc.g * 0.92);
	float green_turf_vc = smoothstep(0.06, 0.18, vc.g - vc.r) * (1.0 - garnierite_vc);

	// Base waxy green-black serpentinite with pale silky chrysotile/brucite fracture veins
	vec3 serp_col = mix(a0 * vec3(0.42, 0.66, 0.54), a1 * vec3(0.76, 0.86, 0.80), vein_line * 0.42);
	vec3 brucite_col = a1 * vec3(0.92, 0.94, 0.96);
	vec3 alb = serp_col;
	vec2 nxy = n0;
	float rgh = 0.82;

	if (biome_mode == 0) {
		// 1. THE ARCH (`0=confluence`, `1=dome`, `2=barrens`, `3=sound`, `4=cove`, `5=lakes`)
		vec3 lat_col = a2 * vec3(0.84, 0.34, 0.21);
		vec3 garn_col = mix(a0 * vec3(0.38, 1.12, 0.68), a1 * vec3(0.52, 0.94, 0.68), 0.35 + 0.35 * fine_n);
		vec3 turf_col = a4 * vec3(0.56, 0.78, 0.48);

		alb = mix(serp_col, turf_col, green_turf_vc * (1.0 - steep_k * 0.82) * 0.78);
		alb = mix(alb, lat_col, red_lat_vc);
		alb = mix(alb, garn_col, garnierite_vc);
		alb = mix(alb, a3 * vec3(0.24, 0.24, 0.27), dark_basalt_vc);
		alb = mix(alb, a2 * vec3(0.96, 0.88, 0.28), sulphur_vc);
		alb = mix(alb, brucite_col, white_brucite_vc);
		nxy = mix(mix(n0, n2, max(red_lat_vc, sulphur_vc)), n1, white_brucite_vc);
		rgh = mix(0.83, 0.78, max(white_brucite_vc, garnierite_vc * 0.5));

		// Macrotidal `arch/cove` (`station_mode == 4`) & `arch/sound` (`station_mode == 3`) wet barnacle/brucite intertidal band
		if (station_mode == 3 || station_mode == 4) {
			float wet_band = (1.0 - smoothstep(tide_level_m - 0.2, tide_level_m + 2.4, wp.y)) * smoothstep(tide_level_m - 7.8, tide_level_m - 6.2, wp.y);
			alb = mix(alb, alb * vec3(0.68, 0.74, 0.72) + brucite_col * 0.14 * vein_line, wet_band * 0.65);
			rgh = mix(rgh, 0.76, wet_band * 0.65);
		}

	} else if (biome_mode == 1) {
		// 2. STEAMING SEAMOUNTS (`0=coast`, `1=caldera`, `2=laze-shoal`)
		vec3 black_tephra = a3 * vec3(0.22, 0.22, 0.25) * (0.86 + 0.24 * smoothstep(0.0, 0.14, vor.x));
		// Bedded golden-ochre palagonite & hyaloclastite tuff (`sin(y)` surge laminae!)
		float tuff_lam = 0.5 + 0.5 * sin(wp.y * 1.45 + 2.6 * macro_n);
		vec3 palag_col = a2 * mix(vec3(0.76, 0.56, 0.28), vec3(0.94, 0.74, 0.38), tuff_lam);
		vec3 sulph_col = mix(a2 * vec3(0.96, 0.88, 0.24), a1 * vec3(0.88, 0.86, 0.64), 0.32 * fine_n);
		float palag_k = smoothstep(0.16, 0.32, vc.r - vc.b) * (1.0 - sulphur_vc);

		alb = mix(black_tephra, a4 * vec3(0.54, 0.76, 0.44), green_turf_vc * (1.0 - steep_k * 0.85));
		alb = mix(alb, palag_col, palag_k);
		alb = mix(alb, sulph_col, sulphur_vc);
		alb = mix(alb, brucite_col, white_brucite_vc * 0.85);
		nxy = mix(n3, n2, max(palag_k, sulphur_vc));
		rgh = mix(0.88, 0.82, palag_k);

	} else if (biome_mode == 2) {
		// 3. THE DROWNLANDS (`0=shoal`, `1=bar`, `2=drowned`, `3=skerry`)
		if (station_mode == 2) {
			// SE Sedimentary `drown-coal-measure` lagoon (`ultramafic == 0`!): buff sandstone, grey shale & jet-black coal seams
			float strata = sin(wp.y * 2.35 + 1.4 * macro_n);
			vec3 sand_shale = mix(a2 * vec3(0.76, 0.68, 0.52), a3 * vec3(0.52, 0.53, 0.54), smoothstep(-0.2, 0.4, strata));
			vec3 coal_seam = a3 * vec3(0.16, 0.16, 0.18);
			alb = mix(sand_shale, coal_seam, dark_basalt_vc);
			alb = mix(alb, a4 * vec3(0.52, 0.72, 0.44), (1.0 - steep_k) * smoothstep(1.6, 5.5, wp.y) * (1.0 - dark_basalt_vc) * 0.48);
			nxy = mix(n2, n3, dark_basalt_vc);
			rgh = mix(0.87, 0.79, dark_basalt_vc);
		} else {
			// Ultramafic serpentinite skerries, `+24.5 m` boulder bar (`station_mode==1`), & `+48.0 m` trimline (`station_mode==3`)
			vec3 clast_serp = serp_col * (0.82 + 0.30 * vor.y);
			alb = (station_mode == 1) ? mix(clast_serp, a3 * vec3(0.32, 0.34, 0.36), step(0.62, vor.y) * 0.65) : serp_col;
			if (station_mode == 3) {
				// Razor-sharp `+48.0 m` megatsunami trimline on `skerry`!
				float above_trim = smoothstep(47.2, 49.0, wp.y);
				float trim_scar = (1.0 - abs(above_trim * 2.0 - 1.0));
				alb = mix(alb, a4 * vec3(0.48, 0.76, 0.44), above_trim * (1.0 - steep_k * 0.78) * 0.82);
				alb = mix(alb, brucite_col * 0.88, trim_scar * 0.42);
			} else {
				alb = mix(alb, a4 * vec3(0.46, 0.72, 0.46), green_turf_vc * (1.0 - steep_k * 0.75) * 0.55);
			}
			// Chalk-white Lost-City brucite intertidal crust (`0..+3.6 m`)
			float bruc_band = max(white_brucite_vc, (1.0 - smoothstep(tide_level_m + 0.2, tide_level_m + 3.4, wp.y)) * smoothstep(tide_level_m - 1.5, tide_level_m + 0.2, wp.y) * 0.45);
			alb = mix(alb, brucite_col, clamp(bruc_band, 0.0, 0.88));
			nxy = mix(n0, n1, clamp(bruc_band, 0.0, 0.88));
			rgh = mix(0.81, 0.77, bruc_band);
		}

	} else {
		// 4. ARCFLOW / KULANEVA (`0=klint`, `1=koski`, `2=seep`, `3=neva`, `4=auger`)
		vec3 earth_turf = a4 * vec3(0.56, 0.82, 0.46);
		// Ruby-crimson Carnelian *Erythrophyll* mat over dark waxy `Mg/Ca > 8` serpentinite!
		vec3 carn_mat = mix(serp_col, a2 * vec3(0.76, 0.22, 0.28), (1.0 - steep_k * 0.65) * (0.62 + 0.28 * fine_n));

		if (station_mode == 0) {
			// `klint`: Golden *kukersite* oil-shale cap (`y > 24 m`) over soft blue-green *glauconite* clay (`y <= 24 m`) on cliffs!
			float glauc_k = 1.0 - smoothstep(20.0, 27.0, wp.y);
			float kuker_band = 0.5 + 0.5 * sin(wp.y * 1.9 + 1.5 * macro_n);
			vec3 klint_wall = mix(
				a2 * mix(vec3(0.82, 0.68, 0.42), vec3(0.62, 0.46, 0.24), kuker_band),
				a0 * vec3(0.42, 0.74, 0.74),
				glauc_k
			);
			alb = mix(earth_turf, klint_wall, clamp(steep_k * 1.15, 0.0, 1.0));
			nxy = mix(n4, n2, steep_k);
			rgh = 0.86;
		} else if (station_mode == 1) {
			// `koski`: Tilted Bushveld zebra-layered cumulate rock (black chromitite / bronze pyroxenite / white anorthosite)
			float zband = sin((wp.x * 0.42 + wp.z * 0.24 + wp.y * 0.55) * 1.35 + 0.6 * macro_n);
			vec3 zebra_col = mix(a3 * vec3(0.48, 0.38, 0.26), a3 * vec3(0.16, 0.16, 0.19), smoothstep(-0.15, -0.55, zband));
			zebra_col = mix(zebra_col, a1 * vec3(0.88, 0.89, 0.91), smoothstep(0.28, 0.62, zband));
			float on_zebra = clamp(max(steep_k, 1.0 - smoothstep(16.0, 26.0, abs(wp.z))), 0.0, 1.0);
			alb = mix(earth_turf, carn_mat, carnelian_vc);
			alb = mix(alb, zebra_col, on_zebra);
			nxy = mix(n4, n3, on_zebra);
			rgh = mix(0.86, 0.79, on_zebra);
		} else if (station_mode == 3) {
			// `neva`: Humic peat + rust-metallic `raha-maak` Fe-Ni penny-ore pool aprons + 6 `Mg/Ca > 8` Carnelian serpentinite islands!
			float penny_ore = (1.0 - smoothstep(48.3, 49.0, wp.y)) * (1.0 - carnelian_vc);
			vec3 bog_col = mix(earth_turf * vec3(0.88, 0.86, 0.66), a2 * vec3(0.56, 0.32, 0.16), penny_ore * 0.82);
			alb = mix(bog_col, carn_mat, carnelian_vc);
			nxy = mix(n4, n0, carnelian_vc);
			rgh = mix(0.88, 0.81, penny_ore);
		} else if (station_mode == 4) {
			// `auger`: `Mg/Ca = 14` crimson Carnelian barren + razor-smooth `68 m` bone-white Orbital Bleach-Swath + `45 m` green Earth oasis!
			float d_swath_px = abs(-0.4695 * wp.x + 0.8829 * (wp.z + 6.0)) + (macro_n - 0.5) * 1.4;
			float d_auger_px = length(wp.xz - vec2(64.0, -28.0)) + (fine_n - 0.5) * 0.9;
			float oasis_px = 1.0 - smoothstep(44.2, 45.8, d_auger_px);
			float bleach_px = (1.0 - smoothstep(32.8, 34.8, d_swath_px)) * (1.0 - oasis_px);
			float carn_px = (1.0 - oasis_px) * (1.0 - bleach_px);
			vec3 bleach_col = mix(a1 * vec3(0.92, 0.91, 0.88), a3 * vec3(0.68, 0.70, 0.68), vein_line * 0.35);
			alb = earth_turf * oasis_px + carn_mat * carn_px + bleach_col * bleach_px;
			nxy = mix(mix(n4, n0, carn_px), n1, bleach_px);
			rgh = mix(0.85, 0.80, bleach_px);
		} else {
			// `seep`: `Mg/Ca > 8` crimson Carnelian upper thrust scarp + chalk-white cerulean travertine cascade + green Earth bench!
			alb = mix(earth_turf, carn_mat, carnelian_vc);
			alb = mix(alb, brucite_col, white_brucite_vc);
			nxy = mix(mix(n4, n0, carnelian_vc), n1, white_brucite_vc);
			rgh = mix(0.86, 0.78, white_brucite_vc);
		}
	}

	// Subtle cavity ambient shadow & distance micro-normal fade
	alb *= (1.0 - clamp(cav, 0.0, 0.55) * 0.24) * (0.94 + 0.12 * fine_n);
	nxy *= (0.86 * detail_fade);

	vec3 t_world = na_safe_n(vec3(1.0, 0.0, 0.0) - wn * wn.x, vec3(0.0, 0.0, 1.0));
	vec3 b_world = na_safe_n(cross(wn, t_world), vec3(0.0, 0.0, 1.0));
	vec3 pert_w = na_safe_n(wn + t_world * nxy.x + b_world * nxy.y, wn);

	ALBEDO = clamp(alb, vec3(0.02), vec3(0.96));
	ROUGHNESS = clamp(rgh, 0.76, 0.95);
	METALLIC = 0.0;
	SPECULAR = 0.14;
	EMISSION = vec3(0.0);
	NORMAL = normalize((VIEW_MATRIX * vec4(pert_w, 0.0)).xyz);
}
