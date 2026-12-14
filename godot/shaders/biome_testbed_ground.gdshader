// Biome Testbed PBR Terrain & Far-Horizon Ground Shader (`godot/shaders/biome_testbed_ground.gdshader`).
// Upgrades `ground.gdshader` while preserving 100% compatibility with `KData.ground_material()` and `KratorWorld.ground_layers()`:
//   1. Keeps all page ground uniforms (`map_tex`, `colour`, `uv_repeat`, `uv_offset`, `flip_v`, `use_vc`, `layer0..3`, `weights_tex`).
//   2. Adds synthesized `normal_cav_tex` (smooth heightfield normals + multi-ring gully cavity AO + water-margin wetness).
//   3. Adds Mikkelsen (2022) hex-tiled PBR soil/turf micro-grain & tangent normals from `kgd_albedo_arr` / `kgd_nr_arr`
//      (mean-normalized so the biome's exact authored palette stays true!).
//   4. Adds multi-scale 3D structural crag facets, 4-step view-ray Cliff Parallax Occlusion Mapping (POM), conjugate rock
//      fissures, stepped geological strata benches, scree aprons, and mossy micro-ledges on steep slopes (`steep > 0.11`).
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/world-uv.gdshaderinc"
#include "res://shaders/lib/kground_kinds.gdshaderinc"

global uniform sampler2DArray kgd_albedo_arr : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
global uniform sampler2DArray kgd_nr_arr : filter_linear_mipmap_anisotropic, repeat_enable;
global uniform vec4 kgd_params;
global uniform float atm_wet;

uniform sampler2D map_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_map = false;
uniform vec3 colour = vec3(1.0);
uniform vec2 uv_repeat = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);
uniform bool flip_v = true;
uniform bool use_vc = false;

// Exported world-uv ground layers (KratorWorld.ground_layers)
uniform int layer_n = 0;
uniform sampler2D layer0 : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D layer1 : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D layer2 : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D layer3 : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 layer_st[4];
uniform ivec4 layer_term = ivec4(0);
uniform ivec4 layer_flip = ivec4(1);
uniform int term_n = 0;
uniform vec4 term_k[3];
uniform sampler2D weights_tex : filter_linear, repeat_disable;
uniform vec4 weights_box = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec2 weights_n = vec2(1.0);

// Biome Testbed PBR surface enhancement uniforms
uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-240.0, -240.0, 0.25, 0.25); // (x0, z0, 1/step, 0)
uniform vec2 nc_dims = vec2(121.0, 121.0);
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable; // linear RGB8 from far_terrain.json
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0); // (x0, z0, 1/step, nx)
uniform vec4 world_uv_fit = vec4(0.0); // (ax, bx, az, bz): when x!=0, maps world xz -> map_tex UV seamlessly on FarTerrain!
uniform bool clamp_map_uv = false;   // true on region-wide [0..1] ground maps so outer horizon clamps cleanly without wrapping
uniform int soil_layer_id = 0;       // 0=lush turf, 1=moss/karst, 2=alpine turf, 3=arid gravel/scree
uniform int strata_palette = 0;      // 0=natural mineral, 1=painted badlands/Zion polychrome, 2=rift tuff/basalt
uniform float strata_strength = 0.78;
uniform float detail_strength = 0.88;
uniform vec3 cliff_tint = vec3(0.94, 0.90, 0.85);
uniform vec4 glacier_zone = vec4(0.0); // (snout_x, half_width, apron_len, enabled)

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 bt_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 bt_rot(vec2 p) {
	return vec2(0.8 * p.x - 0.6 * p.y, 0.6 * p.x + 0.8 * p.y);
}

vec2 bt_hex_hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.xx + q.yz) * q.zy);
}

void bt_sample_hex(int lid, vec2 p, vec2 dpdx, vec2 dpdy, out vec3 out_alb, out vec4 out_nr) {
	vec2 skew = vec2(p.x - 0.57735027 * p.y, 1.15470054 * p.y);
	vec2 base_i = floor(skew);
	vec2 f = fract(skew);
	float upper = step(1.0, f.x + f.y);
	vec2 v1 = base_i + vec2(upper, upper);
	vec2 v2 = base_i + vec2(1.0, 0.0);
	vec2 v3 = base_i + vec2(0.0, 1.0);
	float w1 = abs(1.0 - f.x - f.y);
	float w2 = upper > 0.5 ? (1.0 - f.y) : f.x;
	float w3 = upper > 0.5 ? (1.0 - f.x) : f.y;
	vec3 w3v = max(vec3(w1, w2, w3), vec3(1e-4));
	vec3 w = w3v * w3v * w3v;
	w /= max(w.x + w.y + w.z, 1e-5);
	vec2 vs[3] = vec2[3](v1, v2, v3);
	float ws[3] = float[3](w.x, w.y, w.z);
	out_alb = vec3(0.0);
	out_nr = vec4(0.0);
	float fl = float(lid);
	for (int k = 0; k < 3; k++) {
		if (ws[k] < 0.01) continue;
		vec2 h = bt_hex_hash(vs[k] + vec2(fl * 13.0, fl * 7.0));
		float ang = floor(h.x * 6.0) * 1.04719755 + (h.y - 0.5) * 0.25;
		float cs = cos(ang);
		float sn = sin(ang);
		vec2 vc = vec2(vs[k].x + 0.5 * vs[k].y, 0.8660254 * vs[k].y);
		vec2 rel = p - vc;
		vec2 ruv = vec2(cs * rel.x - sn * rel.y, sn * rel.x + cs * rel.y) + h;
		vec2 gdx = vec2(cs * dpdx.x - sn * dpdx.y, sn * dpdx.x + cs * dpdx.y);
		vec2 gdy = vec2(cs * dpdy.x - sn * dpdy.y, sn * dpdy.x + cs * dpdy.y);
		out_alb += k_tex(max(textureGrad(kgd_albedo_arr, vec3(ruv, fl), gdx, gdy).rgb, vec3(0.0))) * ws[k];
		out_nr += textureGrad(kgd_nr_arr, vec3(ruv, fl), gdx, gdy) * ws[k];
	}
}

vec3 bt_layer_mean(int lid) {
	if (lid == 0) return vec3(0.1069, 0.2524, 0.0209);
	if (lid == 1) return vec3(0.2516, 0.2474, 0.1304);
	if (lid == 2) return vec3(0.1703, 0.1623, 0.0895);
	if (lid == 3) return vec3(0.2463, 0.2167, 0.1635);
	return vec3(0.3685, 0.3052, 0.2515);
}

vec3 layer_sample(int i, vec3 wp) {
	vec2 uv = wuv_planar(wp, layer_st[i].xy, layer_st[i].zw, layer_flip[i] != 0);
	if (i == 0) return texture(layer0, uv).rgb;
	if (i == 1) return texture(layer1, uv).rgb;
	if (i == 2) return texture(layer2, uv).rgb;
	return texture(layer3, uv).rgb;
}

// Multi-scale organic 3D cliff relief field (0..1): C1-continuous irregular rock outcrops + domain-warped crag facets + sporadic crevices (zero periodic grid or wrap discontinuities!)
vec2 bt_rot2(vec2 p) {
	return vec2(0.28 * p.x - 0.96 * p.y, 0.96 * p.x + 0.28 * p.y);
}

float bt_cliff_relief(vec3 p, out float out_fissure, out float out_bed) {
	vec2 rxz = bt_rot(p.xz);
	vec2 rxz2 = bt_rot2(p.xz);
	float w_coarse = (kg_vn(rxz * 0.026 + vec2(3.1, 7.4), 11.0) - 0.5) * 7.5;
	float w_med = (kg_vn(rxz2 * 0.082 + vec2(p.y * 0.055, -4.2), 17.0) - 0.5) * 2.8;
	float yy = p.y + 0.08 * p.x - 0.06 * p.z + w_coarse + w_med;

	// C1-continuous irregular outcrop ledges (returns smoothly to 0 at both ends of fract(s_cyc) so finite-difference normals never crease!)
	float ledge_patch = smoothstep(0.32, 0.76, kg_vn(rxz * 0.038 + vec2(yy * 0.025, 2.7), 23.0));
	float s_cyc = yy * 0.19 + kg_vn(rxz2 * 0.055 + vec2(5.1, yy * 0.03), 27.0) * 1.65;
	float s_fr = fract(s_cyc);
	float bench = smoothstep(0.08, 0.42, s_fr) * (1.0 - smoothstep(0.64, 0.95, s_fr)) * ledge_patch;
	out_bed = kg_vn(vec2(yy * 0.13 + w_med * 0.45, rxz.x * 0.028), 29.0);

	// Multi-octave domain-warped non-lattice crag blocks & erosion chutes
	vec2 q1 = bt_rot(vec2(rxz.x * 0.11 + w_med * 0.18, yy * 0.10 + rxz.y * 0.06));
	vec2 q2 = bt_rot2(vec2(rxz2.x * 0.23 - yy * 0.09, yy * 0.21 + w_med * 0.25));
	vec2 q3 = bt_rot(vec2((rxz.x - rxz2.y) * 0.39 + 1.9, yy * 0.37 - w_med * 0.30));
	float n1 = 0.65 * kg_vn(q1, 41.0) + 0.35 * kg_vn(bt_rot2(q1 * 1.73 + 4.1), 43.0);
	float n2 = 0.65 * kg_vn(q2, 53.0) + 0.35 * kg_vn(bt_rot(q2 * 1.67 + 8.3), 57.0);
	float n3 = kg_vn(q3, 59.0);
	float r1 = 1.0 - abs(n1 * 2.0 - 1.0);
	float r2 = 1.0 - abs(n2 * 2.0 - 1.0);
	float r3 = 1.0 - abs(n3 * 2.0 - 1.0);
	float crag = smoothstep(0.05, 0.95, r1) * 0.52 + smoothstep(0.05, 0.95, r2) * 0.31 + r3 * r3 * 0.17;

	// Natural sporadic rock crevices in localized fracture zones
	float c_mask = smoothstep(0.46, 0.84, kg_vn(rxz2 * 0.052 + vec2(yy * 0.038, 9.2), 61.0));
	float crack1 = pow(clamp(1.0 - r1, 0.0, 1.0), 5.0);
	float crack2 = pow(clamp(1.0 - r2, 0.0, 1.0), 6.0);
	out_fissure = clamp((crack1 * 0.75 + crack2 * 0.55) * c_mask, 0.0, 1.0);

	return clamp(0.38 * bench + 0.62 * crag - 0.28 * out_fissure, 0.0, 1.0);
}

// Dual-scale smooth wall-triplanar granite/limestone sample on layer 4
void bt_sample_cliff_triplanar(vec3 p, vec2 w_lat, vec3 dpdx, vec3 dpdy, float sc, out vec3 out_alb, out vec4 out_nr) {
	vec2 uv_zy = p.zy * sc;
	vec2 uv_xy = p.xy * sc;
	vec2 dx_zy = dpdx.zy * sc, dy_zy = dpdy.zy * sc;
	vec2 dx_xy = dpdx.xy * sc, dy_xy = dpdy.xy * sc;

	vec3 a_zy = k_tex(max(textureGrad(kgd_albedo_arr, vec3(uv_zy, 4.0), dx_zy, dy_zy).rgb, vec3(0.0)));
	vec3 a_xy = k_tex(max(textureGrad(kgd_albedo_arr, vec3(uv_xy, 4.0), dx_xy, dy_xy).rgb, vec3(0.0)));
	vec4 n_zy = textureGrad(kgd_nr_arr, vec3(uv_zy, 4.0), dx_zy, dy_zy);
	vec4 n_xy = textureGrad(kgd_nr_arr, vec3(uv_xy, 4.0), dx_xy, dy_xy);

	// Secondary rotated octave breaks any repeat across tall cliffs
	vec2 uv_zy2 = bt_rot(uv_zy) * 0.37 + vec2(0.41, 0.73);
	vec2 uv_xy2 = bt_rot(uv_xy) * 0.37 + vec2(0.41, 0.73);
	vec3 a_zy2 = k_tex(max(textureGrad(kgd_albedo_arr, vec3(uv_zy2, 4.0), bt_rot(dx_zy) * 0.37, bt_rot(dy_zy) * 0.37).rgb, vec3(0.0)));
	vec3 a_xy2 = k_tex(max(textureGrad(kgd_albedo_arr, vec3(uv_xy2, 4.0), bt_rot(dx_xy) * 0.37, bt_rot(dy_xy) * 0.37).rgb, vec3(0.0)));
	vec4 n_zy2 = textureGrad(kgd_nr_arr, vec3(uv_zy2, 4.0), bt_rot(dx_zy) * 0.37, bt_rot(dy_zy) * 0.37);
	vec4 n_xy2 = textureGrad(kgd_nr_arr, vec3(uv_xy2, 4.0), bt_rot(dx_xy) * 0.37, bt_rot(dy_xy) * 0.37);

	float oct_w = smoothstep(0.25, 0.75, kg_vn(p.xz * 0.09 + p.y * 0.07, 71.0));
	out_alb = mix(a_zy * w_lat.x + a_xy * w_lat.y, a_zy2 * w_lat.x + a_xy2 * w_lat.y, oct_w * 0.48);
	out_nr = mix(n_zy * w_lat.x + n_xy * w_lat.y, n_zy2 * w_lat.x + n_xy2 * w_lat.y, oct_w * 0.48);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = bt_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	float px_3d = max(max(length(dpdx), length(dpdy)), dist * 0.0018);

	// 1. Base page ground look + organic domain-warped UV breakup (eliminates linear/sawtooth snowline & 32 m FarTerrain seams!)
	vec2 z_warp = vec2(
		kg_vn(v_wp.xz * 0.042 + 3.1, 17.0) - 0.5 + 0.45 * (kg_vn(v_wp.xz * 0.14 + 9.7, 23.0) - 0.5),
		kg_vn(v_wp.xz * 0.042 + 11.4, 29.0) - 0.5 + 0.45 * (kg_vn(v_wp.xz * 0.14 + 5.3, 31.0) - 0.5)
	) * 14.0;
	vec2 wp_warped = v_wp.xz + z_warp;

	vec3 c = colour;
	ivec2 map_sz = has_map ? textureSize(map_tex, 0) : ivec2(0);
	bool valid_map = has_map && (map_sz.x > 4 && map_sz.y > 4);
	if (valid_map) {
		vec2 uv_base = (abs(world_uv_fit.x) > 1e-7)
			? vec2(world_uv_fit.x * wp_warped.x + world_uv_fit.y, world_uv_fit.z * wp_warped.y + world_uv_fit.w)
			: (UV * uv_repeat + uv_offset + z_warp * 0.0016);
		vec2 uv = clamp_map_uv ? clamp(uv_base, vec2(0.0015), vec2(0.9985)) : uv_base;
		if (flip_v) uv.y = 1.0 - uv.y;
		vec3 map_c = colour * k_tex(max(texture(map_tex, uv).rgb, vec3(0.0)));
		if (clamp_map_uv && abs(world_uv_fit.x) > 1e-7 && has_far_col_tex) {
			// Smoothly hand off near outer edge of region map_tex to far_col_tex
			float in_map = smoothstep(0.01, 0.08, uv_base.x) * smoothstep(0.99, 0.92, uv_base.x)
				* smoothstep(0.01, 0.08, uv_base.y) * smoothstep(0.99, 0.92, uv_base.y);
			vec2 fuv0 = ((wp_warped - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
			vec3 f_c0 = texture(far_col_tex, clamp(fuv0, vec2(0.0), vec2(1.0))).rgb;
			c = mix(f_c0, map_c, in_map);
		} else {
			c = map_c;
		}
	} else if (has_far_col_tex) {
		vec2 fuv = ((wp_warped - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		c = colour * texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		c *= max(COLOR.rgb, vec3(0.0));
	}
	if (use_vc && (valid_map || !has_far_col_tex) && abs(world_uv_fit.x) <= 1e-7 && valid_map) {
		c *= max(COLOR.rgb, vec3(0.0));
	}
	if (layer_n > 0) {
		vec2 wuv = ((v_wp.xz - weights_box.xy) * weights_box.z + 0.5) / max(weights_n, vec2(1.0));
		vec4 wt = texture(weights_tex, clamp(wuv, vec2(0.0), vec2(1.0)));
		vec3 s[4];
		for (int i = 0; i < 4; i++) s[i] = i < layer_n ? layer_sample(i, v_wp) : vec3(1.0);
		for (int t = 0; t < 3; t++) {
			if (t >= term_n) break;
			vec3 p = vec3(1.0);
			for (int i = 0; i < 4; i++) if (i < layer_n && layer_term[i] == t) p *= s[i];
			int ch = int(term_k[t].z);
			float w = ch < 0 ? 1.0 : wt[ch];
			c = wuv_layer(c, p, term_k[t].x, term_k[t].y * w);
		}
	}
	// Guard against unbaked white/neutral dummy base color on hot tropical karst & hyperjungle stations (`k-guilin`, `nwbay`, `swbay`, `hyperjungle`):
	if (strata_palette >= 24 && strata_palette <= 26) {
		float raw_luma = dot(c, vec3(0.299, 0.587, 0.114));
		float neutral_white = smoothstep(0.46, 0.68, raw_luma) * (1.0 - smoothstep(0.03, 0.11, abs(c.r - c.b) + abs(c.g - c.r)));
		if (neutral_white > 0.01) {
			float k_var = 0.58 * kg_vn(bt_rot(v_wp.xz) * 0.028, 405.0) + 0.42 * kg_vn(v_wp.xz * 0.085, 407.0);
			vec3 karst_turf = mix(vec3(0.075, 0.145, 0.052), vec3(0.135, 0.215, 0.082), k_var);
			vec3 karst_cap = mix(vec3(0.24, 0.26, 0.22), vec3(0.34, 0.35, 0.31), k_var);
			float st_mesh = 1.0 - clamp(v_wn_mesh.y, 0.0, 1.0);
			c = mix(c, mix(karst_turf, karst_cap, smoothstep(0.12, 0.38, st_mesh)), neutral_white);
		}
	}
	// Guard against pale bleached HTML rock vertex colors on N Highlands mossy megabreccia waterfall & cirque ramps below snowline (`< 2,080 m`):
	if (strata_palette == 31 && v_wp.y < 2080.0) {
		float raw_luma31 = dot(c, vec3(0.299, 0.587, 0.114));
		float pale_rock31 = smoothstep(0.32, 0.54, raw_luma31) * (1.0 - smoothstep(0.04, 0.14, abs(c.g - c.r) + abs(c.r - c.b)))
			* (1.0 - smoothstep(1960.0, 2080.0, v_wp.y));
		if (pale_rock31 > 0.01) {
			float m_var31 = 0.60 * kg_vn(bt_rot(v_wp.xz) * 0.034 + vec2(v_wp.y * 0.02, 1.7), 495.0) + 0.40 * kg_vn(v_wp.xz * 0.11, 497.0);
			vec3 wet_mega = mix(vec3(0.105, 0.115, 0.120), vec3(0.20, 0.195, 0.175), m_var31);
			vec3 moss_ledge = vec3(0.085, 0.165, 0.075);
			float st_m31 = 1.0 - clamp(v_wn_mesh.y, 0.0, 1.0);
			vec3 dark_crag31 = mix(mix(wet_mega, moss_ledge, 0.52), wet_mega, smoothstep(0.08, 0.28, st_m31));
			c = mix(c, dark_crag31, pale_rock31 * 0.94);
		}
	}

	// 2. Smooth heightfield normal, gully cavity AO & shoreline wetness
	vec3 wn = bt_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float wet = clamp(atm_wet * 0.45, 0.0, 0.85);
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			// Weight smooth float32 central-difference heightfield normal heavily so regular-grid diagonal triangles
			// NEVER show sawtooth/repeating vertical stripes at sheer canyon bases, fading smoothly to mesh normal at box edge!
			vec3 nc_wn = bt_safe_n(vec3(nxz.x, ny, nxz.y), wn);
			float smooth_k = mix(0.84, 0.95, smoothstep(0.25, 0.65, 1.0 - ny)) * nc_edge;
			wn = bt_safe_n(mix(wn, nc_wn, smooth_k), wn);
			cav = mix(1.0, nc.b, nc_edge);
			wet = max(wet, nc.a * nc_edge);
		}
	}

	// Optional snow-and-blue-ice valley glacier mask (Opal Valley Prism Glacier snout & eastern icefield)
	float gl_on_ice = 0.0;
	float gl_snow_cover = 0.0;
	if (glacier_zone.w > 0.5) {
		float gl_cen_z = -(30.0 * sin(v_wp.x * 0.0013 + 0.4) + 12.0 * sin(v_wp.x * 0.0036 + 1.1));
		float gl_hw = glacier_zone.y + 0.09 * max(v_wp.x - glacier_zone.x, 0.0);
		float gl_lat = abs(v_wp.z - gl_cen_z);
		gl_on_ice = smoothstep(glacier_zone.x - 18.0, glacier_zone.x + 6.0, v_wp.x)
			* (1.0 - smoothstep(gl_hw * 0.86, gl_hw * 1.04, gl_lat));
		float apr_n = 0.65 + 0.35 * kg_vn(v_wp.xz * 0.024 + 2.1, 53.0);
		float gl_apron = smoothstep(glacier_zone.x - glacier_zone.z * apr_n, glacier_zone.x - 4.0, v_wp.x)
			* (1.0 - smoothstep(gl_hw * 0.76, gl_hw * 1.02, gl_lat));
		gl_snow_cover = clamp(max(gl_on_ice, gl_apron * 0.94), 0.0, 1.0);
	}

	// Organic snow-drift & windswept rock breakup on bright snow transitions (Xanadu Ranges, SE Outer Wall, High Rift)
	// Note: On Siphon Pits (`strata_palette == 19`), the exported blizzard-mode bake painted bright snow noise onto the warm
	// geothermal maar floors (`< +4,225 m`); restore dark phreatomagmatic basaltic tephra & sulfur-ash across the maar bowls!
	if (strata_palette == 19 && v_wp.y < 4245.0) {
		float maar_tephra_k = 1.0 - smoothstep(4210.0, 4252.0, v_wp.y);
		float snow_static_k = smoothstep(0.18, 0.42, dot(c, vec3(0.299, 0.587, 0.114)));
		float teph_n = 0.62 * kg_vn(bt_rot(v_wp.xz) * 0.016, 287.0) + 0.38 * kg_vn(v_wp.xz * 0.055, 289.0);
		vec3 maar_tephra = mix(vec3(0.048, 0.045, 0.049), vec3(0.095, 0.082, 0.066), teph_n);
		c = mix(c, maar_tephra, maar_tephra_k * snow_static_k);
	}
	float c_luma0 = dot(c, vec3(0.299, 0.587, 0.114));
	float st_pre = 1.0 - clamp(wn.y, 0.0, 1.0);
	if (gl_snow_cover > 0.01) {
		float sas = 0.95 + 0.10 * kg_vn(vec2(v_wp.x * 0.08, v_wp.z * 0.22), 57.0);
		vec3 gl_snow_c = vec3(0.80, 0.84, 0.90) * sas;
		c = mix(c, gl_snow_c, gl_snow_cover * (1.0 - smoothstep(0.18, 0.44, st_pre) * 0.72));
	}
	if (c_luma0 > 0.34 && gl_snow_cover < 0.95 && !(strata_palette >= 24 && strata_palette <= 26)) {
		float drift_n = 0.62 * kg_vn(v_wp.xz * 0.065 + 4.3, 61.0) + 0.38 * kg_vn(v_wp.xz * 0.21 - 2.7, 67.0);
		// Steep sun-scoured ribs shed snow to reveal dark alpine rock (never on active glacier ice!); sheltered hollows hold crisp snow drifts!
		float bare_rib = smoothstep(0.16, 0.44, st_pre + (0.52 - drift_n) * 0.32 - (1.0 - cav) * 0.25) * smoothstep(0.34, 0.62, c_luma0) * (1.0 - gl_snow_cover);
		vec3 alpine_rock = vec3(0.11, 0.105, 0.10) * cliff_tint;
		c = mix(c, alpine_rock, bare_rib * 0.78);
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	// Activate cliff rock relief starting at ~26 deg (steep=0.10) and full by ~46 deg (steep=0.31), or ~18 deg on N Highlands waterfall ramps
	float cliff_w = (strata_palette == 31) ? smoothstep(0.045, 0.21, steep) : smoothstep(0.10, 0.31, steep);
	float scree_w = smoothstep(0.05, 0.14, steep) * (1.0 - smoothstep(0.24, 0.40, steep));
	float rough = 0.89;
	float spec = 0.16;
	float ao = clamp(cav, 0.32, 1.0);

	vec2 w_lat = pow(abs(wn.xz), vec2(4.0));
	w_lat /= max(w_lat.x + w_lat.y, 1e-4);

	// 3. Multi-scale 3D Cliff Parallax Relief, Crag Facet Normals, Conjugate Fissures & Strata (0..1800 m)
	float n_macro = 0.60 * kg_vn(bt_rot(v_wp.xz) * 0.0045, 7.0) + 0.40 * kg_vn(v_wp.xz * 0.018, 13.0);
	c *= 0.91 + 0.18 * n_macro;

	vec3 p_cliff = v_wp;
	float opal_seam_mask = 0.0;
	if (cliff_w > 0.01 && strata_strength > 0.01) {
		// View-ray cliff Parallax Occlusion Mapping (POM) within 95 m for real apparent rock depth & ledge overhang!
		float pom_fade = (1.0 - smoothstep(32.0, 95.0, dist)) * cliff_w;
		if (pom_fade > 0.01) {
			vec3 v_dir = bt_safe_n(-v_cam_rel, wn);
			float ndv = max(dot(wn, v_dir), 0.22);
			vec3 tan_step = (v_dir - wn * dot(v_dir, wn)) / ndv * (0.34 * pom_fade / 4.0);
			vec3 cur_p = v_wp;
			vec3 prev_p = v_wp;
			float cur_l = 0.0;
			float prev_l = 0.0;
			float dummy_f, dummy_b;
			float cur_d = 1.0 - bt_cliff_relief(cur_p, dummy_f, dummy_b);
			float prev_d = cur_d;
			for (int s = 0; s < 4; s++) {
				if (cur_l >= cur_d) break;
				prev_p = cur_p;
				prev_d = cur_d;
				prev_l = cur_l;
				cur_p -= tan_step;
				cur_l += 0.25;
				cur_d = 1.0 - bt_cliff_relief(cur_p, dummy_f, dummy_b);
			}
			float af = cur_d - cur_l;
			float bf = prev_d - prev_l;
			float pw = abs(af - bf) > 1e-4 ? clamp(af / (af - bf), 0.0, 1.0) : 0.0;
			p_cliff = mix(cur_p, prev_p, pw);
		}

		float fissure = 0.0;
		float bed = 0.5;
		float h_c = bt_cliff_relief(p_cliff, fissure, bed);
		float nyq = 1.0 - smoothstep(0.45, 2.40, px_3d);
		float mid_fade = 1.0 - smoothstep(260.0, 1850.0, dist);
		float far_crag_nyq = 1.0 - smoothstep(4.5, 18.0, px_3d);

		// 3D finite-difference gradient of the procedural cliff crag heightfield -> strong faceted rock normals!
		if (nyq > 0.01) {
			float eps = clamp(px_3d * 0.85, 0.14, 0.55);
			float df, db;
			float hx = bt_cliff_relief(p_cliff + vec3(eps, 0.0, 0.0), df, db) - h_c;
			float hy = bt_cliff_relief(p_cliff + vec3(0.0, eps, 0.0), df, db) - h_c;
			float hz = bt_cliff_relief(p_cliff + vec3(0.0, 0.0, eps), df, db) - h_c;
			vec3 grad = vec3(hx, hy, hz) / eps;
			// Project out normal component so bump tilts surface normal toward crag facets & bench overhangs
			grad -= wn * dot(grad, wn);
			wn = bt_safe_n(wn - grad * (0.88 * cliff_w * strata_strength * nyq), wn);
		}
		// Meso/Macro dendritic gully & dihedral crag buttress relief (18 m & 58 m scales) valid out to 2.6 km
		// so distant mountain & canyon walls have crisp sunlit rock ribs and shadowed drainage chutes instead of smooth ramps!
		float macro_chute = 0.0;
		float macro_rib = 0.5;
		if (far_crag_nyq > 0.02) {
			vec2 p_g1 = bt_rot(p_cliff.xz) * 0.052 + vec2(p_cliff.y * 0.011, -p_cliff.y * 0.009);
			vec2 p_g2 = p_cliff.xz * 0.018 + vec2(-p_cliff.y * 0.005, p_cliff.y * 0.006);
			float r1 = 1.0 - abs(kg_vn(p_g1, 457.0) * 2.0 - 1.0);
			float r2 = 1.0 - abs(kg_vn(p_g2, 461.0) * 2.0 - 1.0);
			macro_rib = clamp(0.58 * (r1 * r1) + 0.42 * r2, 0.0, 1.0);
			macro_chute = clamp(1.0 - (0.62 * r1 + 0.38 * r2), 0.0, 1.0);
			float eps_g = clamp(px_3d * 1.15, 2.2, 9.5);
			float rx1 = 1.0 - abs(kg_vn(bt_rot(p_cliff.xz + vec2(eps_g, 0.0)) * 0.052 + vec2(p_cliff.y * 0.011, -p_cliff.y * 0.009), 457.0) * 2.0 - 1.0);
			float rx2 = 1.0 - abs(kg_vn((p_cliff.xz + vec2(eps_g, 0.0)) * 0.018 + vec2(-p_cliff.y * 0.005, p_cliff.y * 0.006), 461.0) * 2.0 - 1.0);
			float rz1 = 1.0 - abs(kg_vn(bt_rot(p_cliff.xz + vec2(0.0, eps_g)) * 0.052 + vec2(p_cliff.y * 0.011, -p_cliff.y * 0.009), 457.0) * 2.0 - 1.0);
			float rz2 = 1.0 - abs(kg_vn((p_cliff.xz + vec2(0.0, eps_g)) * 0.018 + vec2(-p_cliff.y * 0.005, p_cliff.y * 0.006), 461.0) * 2.0 - 1.0);
			float hx_m = (0.58 * (rx1 * rx1) + 0.42 * rx2) - macro_rib;
			float hz_m = (0.58 * (rz1 * rz1) + 0.42 * rz2) - macro_rib;
			vec3 g_mac = vec3(hx_m / eps_g, 0.0, hz_m / eps_g);
			g_mac -= wn * dot(g_mac, wn);
			wn = bt_safe_n(wn - g_mac * (4.2 * cliff_w * strata_strength * far_crag_nyq * (1.0 - nyq * 0.45)), wn);
			h_c = mix(h_c, clamp(0.45 * h_c + 0.75 * macro_rib, 0.0, 1.0), 0.55 * far_crag_nyq);
			fissure = max(fissure, smoothstep(0.62, 0.90, macro_chute) * 0.65 * far_crag_nyq);
		}

		// Rich geological rock palette: either painted-desert polychrome stratigraphy (E Badlands / Zion / Catch / Bowl)
		// or natural weathered limestone/basalt/granite beds + dark tectonic fissures (or calved glacial blue-ice on snowy glacier snouts)!
		float luma_c = max(dot(c, vec3(0.299, 0.587, 0.114)), 0.06);
		bool no_cliff_snow = (strata_palette >= 24 && strata_palette <= 26)
			|| (strata_palette >= 28 && strata_palette <= 30)
			|| (strata_palette == 31 && p_cliff.y < 2080.0)
			|| ((strata_palette == 32 || strata_palette == 33) && p_cliff.y < 4600.0);
		float snow_ice_cliff = no_cliff_snow
			? 0.0
			: max(gl_on_ice, smoothstep(0.34, 0.60, luma_c) * smoothstep(-0.02, 0.07, c.b - c.r * 0.94));
		vec3 rock_col;
		if (strata_palette == 1) {
			// Polychrome Badland (Chinle/Moenkopi marls below 330 m) + Canyon (Navajo/Wingate cross-bedded sandstones above)!
			float dip_y = p_cliff.y + 0.004 * (0.6 * p_cliff.x - 0.8 * p_cliff.z)
				+ (kg_vn(p_cliff.xz * 0.008, 79.0) - 0.5) * 11.0
				+ (kg_vn(p_cliff.xz * 0.035, 83.0) - 0.5) * 2.4;
			float b_idx = fract(dip_y * 0.052 + kg_vn(vec2(dip_y * 0.09, 3.1), 89.0) * 0.45);
			float fine_lam = 0.84 + 0.32 * kg_vn(vec2(dip_y * 0.68, 7.4), 97.0);
			vec3 c_verm  = vec3(0.46, 0.13, 0.075); // Navajo vermilion-terracotta
			vec3 c_cream = vec3(0.68, 0.58, 0.42);  // bleached white-buff sandstone
			vec3 c_ochre = vec3(0.52, 0.30, 0.09);  // golden-ochre cross-bed
			vec3 c_maro  = vec3(0.21, 0.055, 0.055);// deep Chinle maroon shale
			vec3 c_mauve = vec3(0.28, 0.23, 0.27);  // lavender-mauve ash marl
			vec3 c_rose  = vec3(0.54, 0.24, 0.15);  // desert rose sandstone
			vec3 sc_p = mix(c_verm, c_cream, smoothstep(0.06, 0.20, b_idx));
			sc_p = mix(sc_p, c_ochre, smoothstep(0.22, 0.38, b_idx));
			sc_p = mix(sc_p, c_maro,  smoothstep(0.40, 0.54, b_idx));
			sc_p = mix(sc_p, c_mauve, smoothstep(0.56, 0.68, b_idx));
			sc_p = mix(sc_p, c_rose,  smoothstep(0.70, 0.85, b_idx));
			sc_p = mix(sc_p, c_verm,  smoothstep(0.87, 0.98, b_idx));
			// Vertical desert-varnish drip streaks down sheer canyon walls
			float streak_u = (w_lat.x > w_lat.y ? p_cliff.z : p_cliff.x) * 0.16;
			float varnish_drip = smoothstep(0.52, 0.86, kg_vn(vec2(streak_u, p_cliff.y * 0.012), 101.0)) * smoothstep(0.45, 0.85, steep);
			sc_p = mix(sc_p * fine_lam, vec3(0.06, 0.045, 0.042), varnish_drip * 0.55);
			rock_col = mix(c, sc_p * cliff_tint, 0.88);
		} else if (strata_palette == 2 || strata_palette == 3) {
			// Opal Valley Stratigraphy (`PLAN.md` §2 + Queensland Boulder-Opal & Paleo-Water-Table Lens Geology):
			// Palette 2 (`glacier`, `upperbed`, `middlebed`): banded rhyolitic ignimbrite, cream perlitic tuff, Liesegang ironstone & titanium-basalt contacts
			// Palette 3 (`lowerbed`, `riftmouth`): cherry-terracotta fire-opal tuff, golden welded ash & dark ironstone/basalt contact sills
			bool is_fire = (strata_palette == 3);
			float dip_y = p_cliff.y + 0.014 * (0.56 * p_cliff.x - 0.82 * p_cliff.z)
				+ (kg_vn(p_cliff.xz * 0.0075, 79.0) - 0.5) * 14.0
				+ (kg_vn(p_cliff.xz * 0.034, 83.0) - 0.5) * 2.8;
			float b_idx = fract(dip_y * 0.046 + kg_vn(vec2(dip_y * 0.085, 4.3), 89.0) * 0.38);
			float fine_lam = 0.84 + 0.32 * kg_vn(vec2(dip_y * 0.74, 8.1), 97.0);

			vec3 c_ignim = is_fire ? vec3(0.48, 0.19, 0.095) : vec3(0.45, 0.35, 0.24);
			vec3 c_tuff  = is_fire ? vec3(0.62, 0.43, 0.23)  : vec3(0.63, 0.56, 0.45);
			vec3 c_ochre = is_fire ? vec3(0.54, 0.27, 0.13)  : vec3(0.44, 0.24, 0.11);
			vec3 c_iron  = vec3(0.15, 0.078, 0.048); // chocolate-umber Liesegang ironstone
			vec3 c_bas   = vec3(0.062, 0.066, 0.082); // Twins titanium-basalt contact sill (Rift Black Opal host)
			vec3 c_potch = is_fire ? vec3(0.66, 0.58, 0.50)  : vec3(0.56, 0.62, 0.68);

			vec3 sc_o = mix(c_ignim, c_tuff,  smoothstep(0.06, 0.22, b_idx));
			sc_o = mix(sc_o, c_ochre, smoothstep(0.24, 0.40, b_idx));
			sc_o = mix(sc_o, c_bas,   smoothstep(0.42, 0.53, b_idx));
			sc_o = mix(sc_o, c_potch, smoothstep(0.55, 0.63, b_idx));
			sc_o = mix(sc_o, c_iron,  smoothstep(0.66, 0.78, b_idx));
			sc_o = mix(sc_o, c_ignim, smoothstep(0.82, 0.96, b_idx));

			// Concentric/wavy Liesegang ironstone rings around fracture & water-table horizons
			float lies_phase = dip_y * 0.52 + kg_vn(p_cliff.xz * 0.055 + dip_y * 0.04, 103.0) * 3.4;
			float lies_ring = smoothstep(0.58, 0.92, sin(lies_phase * 3.14159) * 0.5 + 0.5) * smoothstep(0.32, 0.72, steep);
			sc_o = mix(sc_o * fine_lam, c_iron * 0.85, lies_ring * 0.38);
			rock_col = mix(c, sc_o * cliff_tint, 0.90);

			// Pinching-and-swelling paleo-water-table opal lenses + sub-vertical silica-feeder fracture veins (never on snow/glacier ice!)
			if (snow_ice_cliff < 0.85) {
				float hor_id1 = floor(dip_y * 0.062 + 0.25);
				float cyc1 = abs(fract(dip_y * 0.062 + 0.25) - 0.5) * 2.0;
				float lens1 = smoothstep(0.28, 0.68, kg_vn(p_cliff.xz * 0.015 + vec2(hor_id1 * 4.1, hor_id1 * 1.7), 107.0));
				float seam1 = (1.0 - smoothstep(0.035 * lens1, 0.135 * lens1 + 0.012, cyc1)) * step(0.04, lens1);
				float rind1 = (1.0 - smoothstep(0.11 * lens1, 0.26 * lens1 + 0.02, cyc1)) * step(0.04, lens1);

				float hor_id2 = floor(dip_y * 0.175 + 0.61);
				float cyc2 = abs(fract(dip_y * 0.175 + 0.61) - 0.5) * 2.0;
				float lens2 = smoothstep(0.40, 0.76, kg_vn(p_cliff.xz * 0.038 + vec2(hor_id2 * 2.9, -hor_id2 * 3.3), 113.0));
				float seam2 = (1.0 - smoothstep(0.03 * lens2, 0.12 * lens2 + 0.01, cyc2)) * step(0.05, lens2) * (1.0 - smoothstep(220.0, 680.0, dist));
				float rind2 = (1.0 - smoothstep(0.10 * lens2, 0.24 * lens2 + 0.02, cyc2)) * step(0.05, lens2) * (1.0 - smoothstep(220.0, 680.0, dist));

				// Vertical/conjugate silica-feeder fracture infills connecting into the lenses
				float feeder = fissure * smoothstep(0.32, 0.66, max(lens1, lens2)) * nyq * 0.82;
				float rind_w = clamp(max(rind1, rind2) * (1.0 - snow_ice_cliff), 0.0, 1.0);
				float opal_w = clamp(max(max(seam1, seam2), feeder) * smoothstep(0.14, 0.36, steep) * (1.0 - snow_ice_cliff), 0.0, 1.0);

				// Dark chocolate-ironstone / basalt matrix selvage framing every precious-opal lens so the gem seam pops naturally
				rock_col = mix(rock_col, vec3(0.052, 0.034, 0.028), rind_w * 0.76);
				if (opal_w > 0.005) {
					vec3 v_eye_o = bt_safe_n(-v_cam_rel, wn);
					float fres_o = 1.0 - clamp(dot(wn, v_eye_o), 0.0, 1.0);
					float dom_broad = kg_vn(p_cliff.xz * 0.28 + vec2(p_cliff.y * 0.35, 2.7), 127.0);
					float dom_pin = kg_vn(p_cliff.xz * 1.45 + vec2(-p_cliff.y * 1.15, 6.3), 131.0);
					float ph_o = fres_o * 1.65 + dom_broad * 1.45 + dom_pin * 0.72 * nyq + dip_y * 0.09;
					vec3 op_a = is_fire ? vec3(0.04, 0.84, 0.74) : vec3(0.03, 0.80, 0.96); // electric turquoise-cyan
					vec3 op_b = is_fire ? vec3(0.98, 0.34, 0.06) : vec3(0.03, 0.26, 0.94); // fire-cherry / Queensland royal cobalt
					vec3 op_c = is_fire ? vec3(0.98, 0.76, 0.10) : vec3(0.04, 0.88, 0.50); // golden broadflash / peacock emerald
					vec3 op_d = is_fire ? vec3(0.06, 0.42, 0.94) : vec3(0.38, 0.18, 0.92); // cobalt / violet-harlequin pinfire
					float cyc_p = fract(ph_o);
					vec3 play = mix(op_a, op_b, smoothstep(0.05, 0.30, cyc_p));
					play = mix(play, op_c, smoothstep(0.34, 0.58, cyc_p));
					play = mix(play, op_d, smoothstep(0.62, 0.84, cyc_p));
					play = mix(play, op_a, smoothstep(0.86, 0.99, cyc_p));
					float flash = 0.72 + 0.52 * smoothstep(0.32, 0.82, dom_pin * 0.6 + dom_broad * 0.4) + 0.28 * fres_o;
					vec3 potch_core = is_fire ? vec3(0.18, 0.10, 0.08) : vec3(0.14, 0.34, 0.48);
					vec3 gem_col = mix(potch_core, play * flash, 0.82);
					rock_col = mix(rock_col, gem_col, opal_w * 0.92);
					opal_seam_mask = opal_w;
				}
			}
		} else if (strata_palette == 4) {
			// God's Hearth Ring-Fault Caldera Stratigraphy (`biomes/godshearth/PLAN.md` §2 & Scale-Model 5.1 Obsidian-Pancake Note):
			// Thin black ilmenite-sheen titanium-basalt (`tibasalt`) flows interleaved with blazing "Pele's Amber" orange volcanic
			// glass-bead horizons, ochre palagonite tuff, vitreous mahogany-banded `obsidian-pancake` sills, and sulfur fracture crusts!
			float dip_g = p_cliff.y + 0.011 * (0.64 * p_cliff.x + 0.76 * p_cliff.z)
				+ (kg_vn(p_cliff.xz * 0.008, 137.0) - 0.5) * 12.0
				+ (kg_vn(p_cliff.xz * 0.036, 139.0) - 0.5) * 2.4;
			float b_idx = fract(dip_g * 0.056 + kg_vn(vec2(dip_g * 0.09, 5.2), 149.0) * 0.34);
			float fine_lam = 0.85 + 0.30 * kg_vn(vec2(dip_g * 0.82, 9.3), 151.0);

			vec3 c_tibas = vec3(0.048, 0.050, 0.062); // black titanium-basalt with cool ilmenite sheen
			vec3 c_palag = vec3(0.46, 0.29, 0.095);   // altered ochre-amber palagonite tuff
			vec3 c_obsid = vec3(0.024, 0.022, 0.028); // vitreous black obsidian-pancake carapace
			vec3 c_mahog = vec3(0.26, 0.092, 0.042);  // mahogany-bronze obsidian flow swirl
			vec3 c_sinter = vec3(0.62, 0.58, 0.48);   // pale hydrothermal geyserite bench

			float swirl = smoothstep(0.36, 0.78, kg_vn(vec2(dip_g * 0.42, (p_cliff.x - p_cliff.z) * 0.085), 157.0));
			vec3 obs_flow = mix(c_obsid, c_mahog, swirl * 0.65);

			vec3 sc_g = mix(c_tibas, c_palag, smoothstep(0.08, 0.22, b_idx));
			sc_g = mix(sc_g, obs_flow, smoothstep(0.28, 0.44, b_idx));
			sc_g = mix(sc_g, c_tibas,  smoothstep(0.50, 0.64, b_idx));
			sc_g = mix(sc_g, c_sinter, smoothstep(0.68, 0.76, b_idx));
			sc_g = mix(sc_g, c_tibas,  smoothstep(0.80, 0.94, b_idx));
			rock_col = mix(c, sc_g * fine_lam * cliff_tint, 0.92);

			if (snow_ice_cliff < 0.85) {
				// Blazing "Pele's Amber" translucent orange glass-bead horizons between tibasalt eruption flows
				float cyc_a1 = abs(fract(dip_g * 0.074 + 0.18) - 0.5) * 2.0;
				float lens_a1 = smoothstep(0.22, 0.66, kg_vn(p_cliff.xz * 0.016 + vec2(floor(dip_g * 0.074 + 0.18) * 3.7, 1.9), 163.0));
				float amber1 = (1.0 - smoothstep(0.04 * lens_a1, 0.15 * lens_a1 + 0.014, cyc_a1)) * step(0.04, lens_a1);

				float cyc_a2 = abs(fract(dip_g * 0.195 + 0.57) - 0.5) * 2.0;
				float lens_a2 = smoothstep(0.34, 0.74, kg_vn(p_cliff.xz * 0.042 + vec2(floor(dip_g * 0.195 + 0.57) * 2.3, -2.7), 167.0));
				float amber2 = (1.0 - smoothstep(0.035 * lens_a2, 0.13 * lens_a2 + 0.01, cyc_a2)) * step(0.05, lens_a2) * (1.0 - smoothstep(240.0, 720.0, dist));

				float amber_w = clamp(max(amber1, amber2) * smoothstep(0.14, 0.36, steep) * (1.0 - snow_ice_cliff), 0.0, 1.0);
				// Sub-vertical canary-sulfur solfatara fracture veins along tectonic fissures
				float sulf_vein = fissure * smoothstep(0.46, 0.78, kg_vn(p_cliff.xz * 0.045 + 4.1, 173.0)) * nyq * 0.78 * (1.0 - snow_ice_cliff);
				float obs_band = smoothstep(0.28, 0.42, b_idx) * (1.0 - smoothstep(0.44, 0.54, b_idx)) * (1.0 - snow_ice_cliff);

				vec3 bead_grain = mix(vec3(0.76, 0.24, 0.03), vec3(1.02, 0.56, 0.09), kg_vn(p_cliff.xz * 1.35 + p_cliff.y * 1.1, 179.0));
				rock_col = mix(rock_col, bead_grain, amber_w * 0.90);
				rock_col = mix(rock_col, vec3(0.88, 0.78, 0.14), sulf_vein * 0.82);
				opal_seam_mask = clamp(max(amber_w * 0.85, obs_band * 0.75), 0.0, 1.0);
			}
		} else if (strata_palette >= 5 && strata_palette <= 33) {
			// Mountainous / Volcanic / Glacier (`5..9`), Galvanic (`10`), Labyrinth (`11`),
			// Catch Evaporite-Strand (`12`), Twins Ti-Basalt/Obsidian/Sinter (`13`),
			// Bowl Kalut/Red-Sandstone (`14`), SE Outer Wall / Stalker-Gate Megabreccia (`15`),
			// Oidong Tibetan Granite & White Marble (`16`), High Rift Hematite/Redbed/Amethyst (`17`),
			// Loom Chasms `chasm-trap` (`18`), Siphon Pits `rift-volcanic` Maar-Diatreme (`19`),
			// Slab Fields 7-9 deg Tilted `slab-floodbasalt` (`20`),
			// E Badlands Polychrome Chinle Marl & Rills (`21`), E Badlands Navajo Cross-Bedded Varnish (`22`),
			// East Abyss Redbed Fault-Shelf + Rose-Halite Evaporite-Strand (`23`),
			// NW Bay / Karst Guilin Tropical Marine Limestone (`24`), SW Bay / Ring Isles Coquina & Skarn-Marble (`25`),
			// Savage & Northern Hyperjungle Tharnish Laterite & Humus (`26`), and Throne Hot-Spot Ti-Basalt & Brimstone (`27`):
			//   5 = Godthrone Shield (`tibasalt` ilmenite flows + Apollo-17 orange/black volcanic glass-bead horizons & ochre palagonite)
			//   6 = Godthrone Rim (`megabreccia` polychrome overturned-flap angular blocks in dark pseudotachylite matrix)
			//   7 = Godthrone Bloodfalls (`ice.rust` ferric-stained glacier cliff contacts, stepped `rust.terrace` & dark tibasalt)
			//   8 = Copper Glacier (`rock.gneiss.banded` + malachite-green & azurite-blue `contact-marble` skarn veins & rust gossan)
			//   9 = Firebliss Range (bimodal flow-banded basalt + vitreous peacock `obsidian-pancake` coulees + sulfur/sinter veins)
			//  10 = Galvanic Rift Battery (red leached "iron hat" `rock.gossan` cap over dark oxidized pyrite/sulfide & ochre vitriol bands)
			float dip_m = p_cliff.y + 0.012 * (0.60 * p_cliff.x - 0.80 * p_cliff.z)
				+ (kg_vn(p_cliff.xz * 0.0085, 181.0) - 0.5) * 13.0
				+ (kg_vn(p_cliff.xz * 0.038, 191.0) - 0.5) * 2.6;
			float b_idx = fract(dip_m * 0.054 + kg_vn(vec2(dip_m * 0.09, 6.1), 193.0) * 0.36);
			float fine_lam = 0.85 + 0.30 * kg_vn(vec2(dip_m * 0.78, 3.9), 197.0);
			vec3 sc_m = c;
			if (strata_palette == 5) {
				vec3 c_ilmen = vec3(0.042, 0.045, 0.058);
				vec3 c_palag = vec3(0.42, 0.25, 0.085);
				vec3 c_orange = vec3(0.82, 0.32, 0.05);
				sc_m = mix(c_ilmen, c_palag, smoothstep(0.14, 0.30, b_idx));
				sc_m = mix(sc_m, c_ilmen, smoothstep(0.36, 0.56, b_idx));
				sc_m = mix(sc_m, c_orange, smoothstep(0.62, 0.70, b_idx) * (1.0 - smoothstep(0.72, 0.80, b_idx)));
			} else if (strata_palette == 6) {
				float blk = kg_vn(p_cliff.xz * 0.095 + vec2(p_cliff.y * 0.085, 4.7), 199.0);
				vec3 c_matx = vec3(0.055, 0.052, 0.068);
				vec3 c_cl1  = vec3(0.54, 0.25, 0.14);
				vec3 c_cl2  = vec3(0.56, 0.52, 0.44);
				sc_m = mix(c_matx, c_cl1, smoothstep(0.38, 0.52, blk));
				sc_m = mix(sc_m, c_cl2, smoothstep(0.68, 0.80, blk));
			} else if (strata_palette == 7) {
				vec3 c_tib  = vec3(0.052, 0.048, 0.058);
				vec3 c_rust = vec3(0.50, 0.13, 0.032);
				vec3 c_crim = vec3(0.36, 0.038, 0.018);
				float streak_r = smoothstep(0.36, 0.78, kg_vn(vec2((w_lat.x > w_lat.y ? p_cliff.z : p_cliff.x) * 0.18, p_cliff.y * 0.025), 211.0));
				sc_m = mix(c_tib, c_rust, smoothstep(0.24, 0.52, b_idx));
				sc_m = mix(sc_m, c_crim, streak_r * 0.72);
			} else if (strata_palette == 8) {
				vec3 c_gns = vec3(0.18, 0.19, 0.22);
				vec3 c_mal = vec3(0.06, 0.42, 0.28);
				vec3 c_azu = vec3(0.05, 0.18, 0.54);
				vec3 c_gos = vec3(0.44, 0.18, 0.08);
				sc_m = mix(c_gns, c_gos, smoothstep(0.18, 0.34, b_idx) * 0.65);
				float skarn_v = smoothstep(0.52, 0.82, kg_vn(p_cliff.xz * 0.048 + dip_m * 0.05, 223.0)) * (1.0 - snow_ice_cliff);
				float mal_band = (1.0 - smoothstep(0.02, 0.10, abs(b_idx - 0.52))) * skarn_v;
				float azu_band = (1.0 - smoothstep(0.02, 0.09, abs(b_idx - 0.76))) * skarn_v;
				sc_m = mix(sc_m, c_mal, mal_band * 0.88);
				sc_m = mix(sc_m, c_azu, azu_band * 0.88);
				opal_seam_mask = clamp(max(mal_band, azu_band) * 0.75, 0.0, 1.0);
			} else if (strata_palette == 9) {
				vec3 c_fbas = vec3(0.058, 0.056, 0.066);
				vec3 c_fobs = vec3(0.020, 0.020, 0.026);
				vec3 c_fmah = vec3(0.24, 0.082, 0.036);
				vec3 c_fsnt = vec3(0.58, 0.54, 0.46);
				float sw_f = smoothstep(0.38, 0.78, kg_vn(vec2(dip_m * 0.46, (p_cliff.x + p_cliff.z) * 0.08), 227.0));
				sc_m = mix(c_fbas, mix(c_fobs, c_fmah, sw_f * 0.65), smoothstep(0.22, 0.46, b_idx));
				sc_m = mix(sc_m, c_fsnt, smoothstep(0.68, 0.78, b_idx) * (1.0 - smoothstep(0.80, 0.90, b_idx)) * 0.75);
				float sf_v = fissure * smoothstep(0.48, 0.80, kg_vn(p_cliff.xz * 0.05 + 2.3, 229.0)) * nyq * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, vec3(0.86, 0.78, 0.14), sf_v * 0.80);
				opal_seam_mask = clamp(smoothstep(0.24, 0.44, b_idx) * (1.0 - smoothstep(0.46, 0.56, b_idx)) * 0.75 * (1.0 - snow_ice_cliff), 0.0, 1.0);
			} else if (strata_palette == 10) {
				// strata_palette == 10: Galvanic leached red "iron hat" gossan over dark oxidized sulfide & ochre vitriol
				vec3 c_gos_hat = vec3(0.44, 0.12, 0.045);
				vec3 c_sulfide = vec3(0.065, 0.068, 0.078);
				vec3 c_ochre_v = vec3(0.64, 0.34, 0.055);
				vec3 c_vitriol = vec3(0.14, 0.36, 0.34);
				sc_m = mix(c_sulfide, c_ochre_v, smoothstep(0.16, 0.36, b_idx));
				sc_m = mix(sc_m, c_gos_hat, smoothstep(0.52, 0.78, b_idx));
				float vit_seep = fissure * smoothstep(0.45, 0.78, kg_vn(p_cliff.xz * 0.06, 233.0)) * nyq;
				sc_m = mix(sc_m, c_vitriol, vit_seep * 0.75);
			} else if (strata_palette == 11) {
				// strata_palette == 11: Labyrinth Chaos 3-tier stratigraphy (ponded flood-basalt, impact megabreccia, warm buff loess)
				vec3 c_tibas = vec3(0.058, 0.060, 0.070);
				vec3 c_mbrec = vec3(0.24, 0.21, 0.185);
				vec3 c_clast = vec3(0.44, 0.37, 0.29);
				vec3 c_loess = vec3(0.56, 0.44, 0.28);
				float brec_blk = kg_vn(p_cliff.xz * 0.085 + vec2(p_cliff.y * 0.075, 3.1), 239.0);
				vec3 brec_mix = mix(c_mbrec, c_clast, smoothstep(0.46, 0.68, brec_blk));
				sc_m = mix(c_tibas, brec_mix, smoothstep(0.18, 0.42, b_idx));
				sc_m = mix(sc_m, c_tibas, smoothstep(0.54, 0.68, b_idx) * (1.0 - smoothstep(0.76, 0.86, b_idx)));
				sc_m = mix(sc_m, c_loess, smoothstep(0.80, 0.93, b_idx));
			} else if (strata_palette == 12) {
				// strata_palette == 12: Catch `evaporite-strand` & White-Dragon lacustrine yardang beds (aragonite/trona tufa, green-grey marl, specular gypsum & halite crusts)
				vec3 c_silt  = vec3(0.46, 0.37, 0.25);
				vec3 c_marl  = vec3(0.34, 0.36, 0.31);
				vec3 c_trona = vec3(0.66, 0.60, 0.49);
				vec3 c_halit = vec3(0.84, 0.81, 0.75);
				sc_m = mix(c_silt, c_marl, smoothstep(0.16, 0.34, b_idx));
				sc_m = mix(sc_m, c_trona, smoothstep(0.44, 0.62, b_idx));
				float gyp_seam = (1.0 - smoothstep(0.015, 0.065, abs(b_idx - 0.74))) + (1.0 - smoothstep(0.012, 0.050, abs(b_idx - 0.28)));
				sc_m = mix(sc_m, c_halit, clamp(gyp_seam, 0.0, 1.0) * 0.88);
				opal_seam_mask = clamp(gyp_seam * 0.62, 0.0, 1.0);
			} else if (strata_palette == 13) {
				// strata_palette == 13: Twins / Two Horns columnar titanium-basalt (`tibasalt`), glassy obsidian coulees & hydrothermal sinter/sulfur veins
				vec3 c_tibas2 = vec3(0.044, 0.046, 0.058);
				vec3 c_obs2   = vec3(0.022, 0.024, 0.030);
				vec3 c_ferric = vec3(0.36, 0.16, 0.075);
				vec3 c_sinter2 = vec3(0.72, 0.69, 0.62);
				sc_m = mix(c_tibas2, c_obs2, smoothstep(0.20, 0.42, b_idx));
				sc_m = mix(sc_m, c_ferric, smoothstep(0.50, 0.62, b_idx) * (1.0 - smoothstep(0.64, 0.76, b_idx)) * 0.72);
				float sint_band = smoothstep(0.78, 0.86, b_idx) * (1.0 - smoothstep(0.88, 0.96, b_idx)) * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, c_sinter2, sint_band * 0.65);
				float sf_tw = fissure * smoothstep(0.50, 0.82, kg_vn(p_cliff.xz * 0.052 + 3.7, 241.0)) * nyq * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, vec3(0.84, 0.76, 0.16), sf_tw * 0.75);
				opal_seam_mask = clamp(smoothstep(0.22, 0.40, b_idx) * (1.0 - smoothstep(0.42, 0.50, b_idx)) * 0.65 * (1.0 - snow_ice_cliff), 0.0, 1.0);
			} else if (strata_palette == 14) {
				// strata_palette == 14: Bowl / SE Desert cross-bedded red-ochre sandstone, desert-varnish ledges & rose-halite Kalut evaporite beds
				vec3 c_redss = vec3(0.48, 0.23, 0.13);
				vec3 c_ochss = vec3(0.62, 0.42, 0.24);
				vec3 c_varn  = vec3(0.16, 0.11, 0.09);
				vec3 c_pinkh = vec3(0.78, 0.64, 0.56);
				sc_m = mix(c_redss, c_ochss, smoothstep(0.18, 0.48, b_idx));
				sc_m = mix(sc_m, c_varn, smoothstep(0.54, 0.64, b_idx) * (1.0 - smoothstep(0.66, 0.76, b_idx)) * 0.70);
				sc_m = mix(sc_m, c_pinkh, smoothstep(0.80, 0.92, b_idx) * 0.82);
			} else if (strata_palette == 15) {
				// strata_palette == 15: SE Outer Wall & Stalker Gate naturally-eroded cordilleran alpine gneiss & hornblende-granodiorite
				// (3D jointed crag blocks, vertical dihedral meltwater/avalanche chutes, basal scree cones & discontinuous shear lenses — ZERO horizontal zebra stripes!)
				float blk_mac = kg_vn(bt_rot(p_cliff.xz) * 0.036 + vec2(p_cliff.y * 0.022, 5.3), 251.0);
				float blk_mid = kg_vn(p_cliff.xz * 0.14 + vec2(-p_cliff.y * 0.09, 2.7), 253.0);
				float lens_p  = smoothstep(0.58, 0.86, kg_vn(p_cliff.xz * 0.016 + vec2(p_cliff.y * 0.009, 1.7), 257.0));
				float dip_15  = p_cliff.y + 0.34 * p_cliff.x - 0.28 * p_cliff.z + (blk_mac - 0.5) * 44.0;
				float shear_s = (1.0 - smoothstep(0.02, 0.14, abs(fract(dip_15 * 0.024) - 0.5))) * lens_p;
				vec3 c_pseudo = vec3(0.11, 0.12, 0.14);
				vec3 c_gneiss = vec3(0.27, 0.27, 0.26);
				vec3 c_gran   = vec3(0.47, 0.45, 0.42);
				vec3 c_talus  = vec3(0.54, 0.51, 0.47);
				sc_m = mix(c_gneiss, c_gran, smoothstep(0.24, 0.76, blk_mac * 0.65 + blk_mid * 0.35));
				sc_m = mix(sc_m, c_pseudo, shear_s * 0.72);
				// Dark wet fall-line drainage/avalanche chutes on steep cliffs + clastic scree/talus accumulation in lower chutes
				float chute_wet = smoothstep(0.46, 0.82, macro_chute) * smoothstep(0.42, 0.80, steep) * (1.0 - snow_ice_cliff);
				float talus_fan = smoothstep(0.36, 0.76, macro_chute) * (1.0 - smoothstep(0.32, 0.64, steep)) * (1.0 - snow_ice_cliff);
				sc_m *= mix(1.0, 0.68, chute_wet * 0.75);
				sc_m = mix(sc_m, c_talus * (0.86 + 0.28 * blk_mid), talus_fan * 0.65);
				opal_seam_mask = clamp(shear_s * 0.35 * (1.0 - snow_ice_cliff), 0.0, 1.0);
			} else if (strata_palette == 16) {
				// strata_palette == 16: Oidong & Glaciated Cirque pale Tibetan biotite-granite batholith (Yading / Yosemite vertical exfoliation slabs,
				// dark meltwater drip-streaks & pinching steeply-foliated white contact-marble/jadeite veins — ZERO horizontal contour stripes!)
				float lat_16  = (w_lat.x > w_lat.y ? p_cliff.z : p_cliff.x);
				float g_mac   = kg_vn(p_cliff.xz * 0.032 + vec2(p_cliff.y * 0.018, 2.9), 263.0);
				float g_slab  = kg_vn(vec2(lat_16 * 0.085, p_cliff.y * 0.024) + g_mac * 0.6, 265.0);
				vec3 c_gran_lt = vec3(0.58, 0.56, 0.53);
				vec3 c_gran_dk = vec3(0.30, 0.31, 0.34);
				vec3 c_marble  = vec3(0.78, 0.80, 0.77);
				vec3 c_jade_m  = vec3(0.28, 0.42, 0.35);
				sc_m = mix(c_gran_dk, c_gran_lt, smoothstep(0.22, 0.78, g_mac * 0.58 + g_slab * 0.42));
				// Discontinuous steeply-inclined metamorphic marble lenses (`lens_16` pinches out laterally)
				float lens_16 = smoothstep(0.62, 0.88, kg_vn(p_cliff.xz * 0.019 + vec2(-p_cliff.y * 0.012, 4.1), 267.0));
				float dip_16  = p_cliff.y + 0.48 * p_cliff.x + 0.32 * p_cliff.z + (g_mac - 0.5) * 48.0;
				float marb_v  = (1.0 - smoothstep(0.02, 0.12, abs(fract(dip_16 * 0.021) - 0.5))) * lens_16;
				sc_m = mix(sc_m, c_marble, marb_v * 0.68);
				float drip_16 = smoothstep(0.44, 0.80, macro_chute) * smoothstep(0.40, 0.78, steep) * (1.0 - snow_ice_cliff);
				sc_m *= mix(1.0, 0.66, drip_16 * 0.78);
				float jade_fiss = fissure * smoothstep(0.46, 0.78, kg_vn(p_cliff.xz * 0.055 + 1.3, 269.0)) * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, c_jade_m, jade_fiss * 0.58);
				opal_seam_mask = clamp(marb_v * 0.32 * (1.0 - snow_ice_cliff), 0.0, 1.0);
			} else if (strata_palette == 17) {
				// strata_palette == 17: High Rift jointed russet-grey arkosic hornfels, dark steel-hematite slickenside fault chutes &
				// steeply-dipping hydrothermal amethyst/quartz fracture veins (ZERO horizontal black-white-red barber-pole stripes!)
				float blk_17   = kg_vn(bt_rot(p_cliff.xz) * 0.034 + vec2(p_cliff.y * 0.020, 3.7), 271.0);
				float fine_17  = kg_vn(p_cliff.xz * 0.13 + vec2(p_cliff.y * 0.08, 6.1), 273.0);
				vec3 c_hem_steel = vec3(0.11, 0.12, 0.15);
				vec3 c_arkose    = vec3(0.44, 0.32, 0.26);
				vec3 c_hornfels  = vec3(0.28, 0.26, 0.27);
				vec3 c_talus17   = vec3(0.50, 0.43, 0.38);
				vec3 c_amethyst  = vec3(0.38, 0.24, 0.52);
				sc_m = mix(c_hornfels, c_arkose, smoothstep(0.24, 0.76, blk_17 * 0.65 + fine_17 * 0.35));
				float fault_chute = smoothstep(0.44, 0.80, macro_chute) * smoothstep(0.38, 0.76, steep) * (1.0 - snow_ice_cliff);
				float scree_17 = smoothstep(0.35, 0.75, macro_chute) * (1.0 - smoothstep(0.30, 0.62, steep)) * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, c_hem_steel, fault_chute * 0.76);
				sc_m = mix(sc_m, c_talus17, scree_17 * 0.64);
				float am_fiss = fissure * smoothstep(0.52, 0.84, kg_vn(p_cliff.xz * 0.058 + 4.9, 275.0)) * nyq * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, c_amethyst, am_fiss * 0.68);
				opal_seam_mask = clamp(max(fault_chute * 0.42, am_fiss * 0.55) * (1.0 - snow_ice_cliff), 0.0, 1.0);
			} else if (strata_palette == 18) {
				// strata_palette == 18: Loom Chasms `chasm-trap` (entablature + hexagonal colonnade flood-basalt, vesicular ftop, brick-red baked bole, Lake Nim evaporite & Caelum sulfur)
				float col_u = (w_lat.x > w_lat.y ? p_cliff.z : p_cliff.x) * 0.58;
				float hex_rib = 0.5 + 0.5 * cos(col_u * 3.14159 + kg_vn(vec2(col_u * 0.25, floor(dip_m * 0.054)), 277.0) * 1.4);
				vec3 c_entab = vec3(0.038, 0.035, 0.034);
				vec3 c_colon = vec3(0.165, 0.152, 0.132) * (0.84 + 0.28 * hex_rib);
				vec3 c_ftop  = vec3(0.125, 0.064, 0.044);
				vec3 c_bole  = vec3(0.32, 0.075, 0.036);
				sc_m = mix(c_entab, c_colon, smoothstep(0.18, 0.42, b_idx) * (1.0 - smoothstep(0.62, 0.72, b_idx)));
				sc_m = mix(sc_m, c_ftop, smoothstep(0.66, 0.78, b_idx) * (1.0 - smoothstep(0.84, 0.90, b_idx)));
				float bole_seam = 1.0 - smoothstep(0.012, 0.055, abs(b_idx - 0.88));
				sc_m = mix(sc_m, c_bole, bole_seam * 0.88);
				// Iron-hydroxide / verdigris fracture seep ribbons on sheer slot walls + Caelum high-summit sulfur veins
				float seep_v = fissure * smoothstep(0.48, 0.80, kg_vn(p_cliff.xz * 0.058 + 2.3, 281.0)) * nyq * (1.0 - snow_ice_cliff);
				vec3 seep_c = p_cliff.y > 4100.0 ? vec3(0.82, 0.72, 0.14) : vec3(0.46, 0.26, 0.14);
				sc_m = mix(sc_m, seep_c, seep_v * 0.68);
				if (p_cliff.y < 265.0) {
					float hal_band = smoothstep(262.0, 241.0, p_cliff.y);
					sc_m = mix(sc_m, vec3(0.78, 0.75, 0.68), hal_band * 0.80);
				}
			} else if (strata_palette == 19) {
				// strata_palette == 19: Siphon Pits `rift-volcanic` cryomagmatic maar-diatreme (polygonal flood-basalt, pale base-surge ash-tuff, rust scoria, amber sulfur-wax sinter & amethyst vugs)
				float col_s = (w_lat.x > w_lat.y ? p_cliff.z : p_cliff.x) * 0.64;
				float col_joint = smoothstep(0.72, 0.96, abs(sin(col_s * 1.5708)));
				vec3 c_bas_p = vec3(0.042, 0.039, 0.042) * (1.0 - 0.26 * col_joint);
				vec3 c_surge = vec3(0.58, 0.55, 0.48);
				vec3 c_scoria = vec3(0.24, 0.072, 0.044);
				vec3 c_waxsint = vec3(0.64, 0.44, 0.16);
				sc_m = mix(c_bas_p, c_scoria, smoothstep(0.20, 0.36, b_idx) * (1.0 - smoothstep(0.42, 0.54, b_idx)));
				float surge_band = (1.0 - smoothstep(0.018, 0.078, abs(b_idx - 0.68))) * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, c_surge, surge_band * 0.84);
				float wax_fiss = fissure * smoothstep(0.46, 0.78, kg_vn(p_cliff.xz * 0.054 + 6.1, 283.0)) * nyq * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, c_waxsint, wax_fiss * 0.76);
				opal_seam_mask = clamp(wax_fiss * 0.48, 0.0, 1.0);
			} else if (strata_palette == 20) {
				// strata_palette == 20: Slab Fields 7-9 deg South-tilted `slab-floodbasalt` (tilted massive basalt flows, vesicular copper/zeolite flow-tops, red bole slide-planes, tuff & fresh ochre collapse scars)
				float dip_sl = p_cliff.y - 0.135 * p_cliff.z + 0.035 * p_cliff.x
					+ (kg_vn(p_cliff.xz * 0.007, 293.0) - 0.5) * 18.0
					+ (kg_vn(p_cliff.xz * 0.032, 307.0) - 0.5) * 3.2;
				float sl_idx = fract(dip_sl * 0.048 + kg_vn(vec2(dip_sl * 0.08, 2.7), 311.0) * 0.28);
				vec3 c_flow = vec3(0.056, 0.050, 0.046);
				vec3 c_vtop = vec3(0.145, 0.082, 0.062);
				vec3 c_rbole = vec3(0.34, 0.078, 0.040);
				vec3 c_mtuff = vec3(0.42, 0.37, 0.28);
				sc_m = mix(c_flow, c_vtop, smoothstep(0.56, 0.72, sl_idx) * (1.0 - smoothstep(0.78, 0.86, sl_idx)));
				float bole_sl = 1.0 - smoothstep(0.012, 0.050, abs(sl_idx - 0.84));
				float tuff_sl = 1.0 - smoothstep(0.014, 0.055, abs(sl_idx - 0.34));
				sc_m = mix(sc_m, c_mtuff, tuff_sl * 0.78);
				sc_m = mix(sc_m, c_rbole, bole_sl * 0.86);
				// Fresh unweathered rockfall scar & pioneer scar-spore ochre highlight patches
				float scar_patch = smoothstep(0.68, 0.88, kg_vn(p_cliff.xz * 0.012 + vec2(0.0, p_cliff.y * 0.008), 313.0)) * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, sc_m * 1.48 + vec3(0.09, 0.075, 0.045), scar_patch * 0.65);
			} else if (strata_palette == 21) {
				// strata_palette == 21: E Badlands Polychrome Chinle/Danxia Bentonite & Volcanic-Ash Marls + Vertical Fall-Line Erosion Rills
				float dip_bd = p_cliff.y + 0.006 * p_cliff.x - 0.008 * p_cliff.z
					+ (kg_vn(p_cliff.xz * 0.009, 317.0) - 0.5) * 7.5
					+ (kg_vn(p_cliff.xz * 0.042, 331.0) - 0.5) * 1.4;
				float bd_u = fract(dip_bd * 0.038 + kg_vn(vec2(dip_bd * 0.07, 4.1), 337.0) * 0.20);
				vec3 c_cream  = vec3(0.74, 0.68, 0.56);
				vec3 c_ochre  = vec3(0.62, 0.41, 0.16);
				vec3 c_rose   = vec3(0.56, 0.24, 0.19);
				vec3 c_maroon = vec3(0.30, 0.082, 0.092);
				vec3 c_mauve  = vec3(0.36, 0.27, 0.38);
				vec3 c_sage   = vec3(0.35, 0.39, 0.34);
				vec3 c_teal   = vec3(0.18, 0.42, 0.38);
				sc_m = mix(c_maroon, c_rose, smoothstep(0.06, 0.18, bd_u));
				sc_m = mix(sc_m, c_cream,  smoothstep(0.22, 0.32, bd_u));
				sc_m = mix(sc_m, c_mauve,  smoothstep(0.36, 0.48, bd_u));
				sc_m = mix(sc_m, c_ochre,  smoothstep(0.52, 0.64, bd_u));
				sc_m = mix(sc_m, c_sage,   smoothstep(0.68, 0.80, bd_u));
				sc_m = mix(sc_m, c_rose,   smoothstep(0.84, 0.94, bd_u));
				float teal_str = (1.0 - smoothstep(0.008, 0.032, abs(bd_u - 0.72))) * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, c_teal, teal_str * 0.78);
				// Fall-line badland erosion rills (1.8 m & 4.7 m vertical flutes down steep clay flanks)
				float lat_u = (w_lat.x > w_lat.y ? p_cliff.z : p_cliff.x);
				float rill_1 = abs(fract(lat_u * 0.54 + (kg_vn(p_cliff.xz * 0.08, 347.0) - 0.5) * 0.9) * 2.0 - 1.0);
				float rill_2 = abs(fract(lat_u * 0.21 + (kg_vn(p_cliff.xz * 0.03, 349.0) - 0.5) * 1.1) * 2.0 - 1.0);
				float rill_g = ((1.0 - smoothstep(0.0, 0.36, rill_1)) * 0.55 + (1.0 - smoothstep(0.0, 0.42, rill_2)) * 0.45) * nyq;
				sc_m *= 1.0 - 0.26 * rill_g;
				float r_side = sin(lat_u * 3.39) * rill_g * 0.34 * cliff_w;
				wn = bt_safe_n(wn + vec3(r_side * w_lat.y, 0.0, r_side * w_lat.x), wn);
			} else if (strata_palette == 22) {
				// strata_palette == 22: E Badlands Cross-Bedded Navajo/Wingate Sandstone & Vertical Manganese Desert-Varnish Seep Streaks
				float lat_c = (w_lat.x > w_lat.y ? p_cliff.z : p_cliff.x);
				float xbed_set = floor(dip_m * 0.11);
				float xbed_dir = (fract(xbed_set * 0.618) > 0.5) ? 1.0 : -1.0;
				float xbed = kg_vn(vec2(lat_c * 0.22 * xbed_dir + dip_m * 0.52, dip_m * 0.95), 353.0);
				vec3 c_nav_red  = vec3(0.54, 0.23, 0.12);
				vec3 c_nav_gold = vec3(0.68, 0.46, 0.26);
				vec3 c_nav_buff = vec3(0.76, 0.67, 0.52);
				sc_m = mix(c_nav_red, c_nav_gold, smoothstep(0.18, 0.52, b_idx));
				sc_m = mix(sc_m, c_nav_buff, smoothstep(0.62, 0.86, b_idx) * (1.0 - smoothstep(0.88, 0.96, b_idx)));
				sc_m *= 0.88 + 0.24 * xbed * nyq;
				// Vertical manganese-iron desert-varnish water-seep ribbons streaming down sheer canyon walls
				float v_u = lat_c * 0.095 + (kg_vn(vec2(lat_c * 0.025, p_cliff.y * 0.008), 359.0) - 0.5) * 1.3;
				float v_rib = smoothstep(0.54, 0.84, kg_vn(vec2(v_u, p_cliff.y * 0.005 + 3.1), 367.0))
					* smoothstep(0.32, 0.72, steep) * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, vec3(0.068, 0.052, 0.062), v_rib * 0.82);
				opal_seam_mask = clamp(v_rib * 0.42, 0.0, 1.0);
			} else if (strata_palette == 23) {
				// strata_palette == 23: East Abyss Dual-Zone Step-Fault Redbed Shelf + Rose-Halite & Aragonite `evaporite-strand` Tufa Benches
				float strand_k = 1.0 - smoothstep(14.0, 32.0, p_cliff.y);
				// Upper redbed arkose & desert-varnished caprock scarp (`bench` 360 m wall & `chasm` shelf foot)
				vec3 c_ab_red  = vec3(0.48, 0.20, 0.12);
				vec3 c_ab_buff = vec3(0.62, 0.45, 0.28);
				vec3 c_ab_varn = vec3(0.11, 0.082, 0.076);
				vec3 sc_up = mix(c_ab_red, c_ab_buff, smoothstep(0.22, 0.58, b_idx));
				float cap_v = smoothstep(0.66, 0.78, b_idx) * (1.0 - smoothstep(0.80, 0.90, b_idx));
				sc_up = mix(sc_up, c_ab_varn, cap_v * 0.72);
				// Lower shoreline white aragonite tufa steps, green-grey marl & rose-archaeal halite seams (`lakes`, `delta-sabkha`, `savanna-belt`)
				float tufa_u = fract(p_cliff.y * 0.85 + kg_vn(p_cliff.xz * 0.04, 373.0) * 0.35);
				vec3 c_aragon = vec3(0.82, 0.78, 0.72);
				vec3 c_ab_marl = vec3(0.35, 0.38, 0.33);
				vec3 c_rose_h = vec3(0.80, 0.56, 0.53);
				vec3 sc_lo = mix(c_ab_marl, c_aragon, smoothstep(0.24, 0.56, tufa_u));
				float rose_seam = 1.0 - smoothstep(0.02, 0.11, abs(tufa_u - 0.82));
				sc_lo = mix(sc_lo, c_rose_h, rose_seam * 0.86);
				sc_m = mix(sc_up, sc_lo, strand_k);
				opal_seam_mask = clamp(mix(cap_v * 0.30, rose_seam * 0.55, strand_k), 0.0, 1.0);
			} else if (strata_palette == 24) {
				// strata_palette == 24: NW Bay & Karst Guilin Tropical Marine Limestone (`fenglin` / `tsingy` / `travertine`)
				// Pale dove-grey & cream reef limestone beds, recessed marl partings, vertical charcoal cyanobacterial rain-flutes,
				// and a dark intertidal libration-notch barnacle/algal band near sea/lake level (`y ~ -0.8..+2.2 m`)!
				float lat_k = (w_lat.x > w_lat.y ? p_cliff.z : p_cliff.x);
				vec3 c_lime_lt = vec3(0.68, 0.67, 0.63);
				vec3 c_lime_md = vec3(0.45, 0.46, 0.44);
				vec3 c_trav_cr = vec3(0.76, 0.68, 0.52);
				sc_m = mix(c_lime_md, c_lime_lt, smoothstep(0.18, 0.62, b_idx));
				sc_m = mix(sc_m, c_trav_cr, smoothstep(0.74, 0.90, b_idx) * 0.65);
				// Vertical rainwater dissolution flutes & black epilithic cyanobacterial drip-streaks
				float flute_u = lat_k * 0.32 + (kg_vn(vec2(lat_k * 0.04, p_cliff.y * 0.015), 409.0) - 0.5) * 1.4;
				float flute_g = (1.0 - smoothstep(0.0, 0.38, abs(fract(flute_u) * 2.0 - 1.0))) * nyq;
				float drip_st = smoothstep(0.48, 0.82, kg_vn(vec2(lat_k * 0.11, p_cliff.y * 0.009 + 2.1), 419.0)) * smoothstep(0.35, 0.78, steep);
				sc_m = mix(sc_m * (1.0 - 0.18 * flute_g), vec3(0.085, 0.095, 0.090), drip_st * 0.74);
				float tide_visor = (1.0 - smoothstep(0.4, 2.4, abs(p_cliff.y - 0.6))) * step(-1.2, p_cliff.y);
				sc_m = mix(sc_m, vec3(0.10, 0.13, 0.09), tide_visor * 0.68);
			} else if (strata_palette == 25) {
				// strata_palette == 25: SW Bay & Ring Sea Isles Cream Coquina `carbonate-shelf` & Epidote-Garnet-Magnetite `contact-marble` Skarn
				vec3 c_coq    = vec3(0.74, 0.69, 0.57);
				vec3 c_marb_w = vec3(0.84, 0.82, 0.79);
				vec3 c_marb_r = vec3(0.74, 0.56, 0.54);
				vec3 c_epid   = vec3(0.28, 0.48, 0.18); // pistachio epidote skarn
				vec3 c_garn   = vec3(0.46, 0.12, 0.10); // red-brown andradite garnet
				vec3 c_magn   = vec3(0.075, 0.080, 0.092); // specular magnetite ore selvage
				sc_m = mix(c_coq, c_marb_w, smoothstep(0.22, 0.52, b_idx));
				sc_m = mix(sc_m, c_marb_r, smoothstep(0.58, 0.76, b_idx) * 0.70);
				float sk_n = smoothstep(0.44, 0.78, kg_vn(p_cliff.xz * 0.052 + dip_m * 0.06, 421.0));
				float ep_band = (1.0 - smoothstep(0.018, 0.085, abs(b_idx - 0.36))) * sk_n;
				float ga_band = (1.0 - smoothstep(0.015, 0.075, abs(b_idx - 0.82))) * sk_n;
				float mg_vein = fissure * sk_n * nyq;
				sc_m = mix(sc_m, c_epid, ep_band * 0.84);
				sc_m = mix(sc_m, c_garn, ga_band * 0.82);
				sc_m = mix(sc_m, c_magn, mg_vein * 0.78);
				opal_seam_mask = clamp(max(ep_band, max(ga_band, mg_vein)) * 0.55, 0.0, 1.0);
			} else if (strata_palette == 26) {
				// strata_palette == 26: Savage & Northern Hyperjungle (Mav's-Refuge Tharnish Brick-Red Oxisol Laterite, Saprolite & Mossy Humus Banks)
				vec3 c_lat_red = vec3(0.42, 0.15, 0.075);
				vec3 c_sap_och = vec3(0.54, 0.34, 0.16);
				vec3 c_hum_dk  = vec3(0.11, 0.10, 0.075);
				vec3 c_moss_em = vec3(0.10, 0.25, 0.085);
				sc_m = mix(c_sap_och, c_lat_red, smoothstep(0.18, 0.56, b_idx));
				sc_m = mix(sc_m, c_hum_dk, smoothstep(0.76, 0.94, b_idx) * 0.82);
				float moss_drp = smoothstep(0.42, 0.76, kg_vn(p_cliff.xz * 0.085 + vec2(0.0, p_cliff.y * 0.03), 431.0));
				sc_m = mix(sc_m, c_moss_em, moss_drp * 0.52);
			} else if (strata_palette == 27) {
				// strata_palette == 27: Throne Oceanic Hot-Spot Shield (`tibasalt` flows, acid-plume ochre ash beds & crystalline brimstone sulfur veins)
				float col_th = (w_lat.x > w_lat.y ? p_cliff.z : p_cliff.x) * 0.62;
				float hex_th = 0.5 + 0.5 * cos(col_th * 3.14159);
				vec3 c_tibas_th = vec3(0.045, 0.047, 0.058) * (0.86 + 0.24 * hex_th);
				vec3 c_ash_och  = vec3(0.44, 0.35, 0.16);
				vec3 c_scoria_r = vec3(0.28, 0.088, 0.045);
				vec3 c_brimst   = vec3(0.88, 0.82, 0.14);
				sc_m = mix(c_tibas_th, c_scoria_r, smoothstep(0.20, 0.38, b_idx) * (1.0 - smoothstep(0.44, 0.56, b_idx)));
				sc_m = mix(sc_m, c_ash_och, smoothstep(0.64, 0.78, b_idx) * (1.0 - smoothstep(0.82, 0.92, b_idx)) * 0.76);
				float brim_v = fissure * smoothstep(0.44, 0.78, kg_vn(p_cliff.xz * 0.055 + 5.7, 433.0)) * nyq * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, c_brimst, brim_v * 0.85);
				opal_seam_mask = clamp(brim_v * 0.55, 0.0, 1.0);
			} else if (strata_palette == 28) {
				// strata_palette == 28: SW Highlands Wrinkle-Fold Belt & Liesegang Sandstone Pillars
				// Diagonal/chevron-folded iron-oxide Liesegang sandstone bands, rain-fluted karst limestone & iridescent ammolite shell lenses!
				float lat_28 = (w_lat.x > w_lat.y ? p_cliff.z : p_cliff.x);
				float fold_w = sin(lat_28 * 0.038 + kg_vn(p_cliff.xz * 0.015, 463.0) * 3.2) * 22.0;
				float lies_d = p_cliff.y + 0.38 * p_cliff.x - 0.24 * p_cliff.z + fold_w;
				float l_idx  = fract(lies_d * 0.062 + kg_vn(p_cliff.xz * 0.045, 467.0) * 0.35);
				vec3 c_sand_bf = vec3(0.66, 0.53, 0.36);
				vec3 c_lies_rs = vec3(0.46, 0.20, 0.10);
				vec3 c_karst_g = vec3(0.52, 0.54, 0.52);
				sc_m = mix(c_sand_bf, c_lies_rs, smoothstep(0.18, 0.46, l_idx) * (1.0 - smoothstep(0.54, 0.74, l_idx)));
				sc_m = mix(sc_m, c_karst_g, smoothstep(0.76, 0.92, l_idx) * 0.74);
				// Iridescent nacreous ammolite shell-bed lenses in fold hinges
				float ammo_lens = (1.0 - smoothstep(0.015, 0.075, abs(l_idx - 0.84)))
					* smoothstep(0.56, 0.84, kg_vn(p_cliff.xz * 0.036 + vec2(p_cliff.y * 0.02, 2.3), 479.0));
				vec3 ammo_col = mix(vec3(0.08, 0.68, 0.54), vec3(0.84, 0.26, 0.14), kg_vn(p_cliff.xz * 0.42 + p_cliff.y * 0.3, 487.0));
				sc_m = mix(sc_m, ammo_col, ammo_lens * 0.82);
				float rain_fl = smoothstep(0.46, 0.82, macro_chute) * smoothstep(0.38, 0.78, steep);
				sc_m *= mix(1.0, 0.70, rain_fl * 0.70);
				opal_seam_mask = clamp(ammo_lens * 0.75, 0.0, 1.0);
			} else if (strata_palette == 29) {
				// strata_palette == 29: SW Lowlands Carbonate Shelf (`gorge`, `plain`, `delta`)
				// Warm cream-buff oolitic limestone ledges, grey-green marl partings, red `terra-rossa` karst pockets & mossy spring seeps!
				vec3 c_oolite = vec3(0.74, 0.69, 0.57);
				vec3 c_marl29 = vec3(0.44, 0.47, 0.41);
				vec3 c_trossa = vec3(0.48, 0.19, 0.11);
				vec3 c_moss29 = vec3(0.13, 0.26, 0.10);
				sc_m = mix(c_marl29, c_oolite, smoothstep(0.16, 0.56, b_idx));
				float tr_pocket = (1.0 - smoothstep(0.02, 0.11, abs(b_idx - 0.78)))
					* smoothstep(0.42, 0.76, kg_vn(p_cliff.xz * 0.048, 491.0));
				sc_m = mix(sc_m, c_trossa, tr_pocket * 0.82);
				float seep_m = smoothstep(0.44, 0.80, macro_chute) * smoothstep(0.35, 0.75, steep);
				sc_m = mix(sc_m, c_moss29, seep_m * 0.62);
			} else if (strata_palette == 30) {
				// strata_palette == 30: NW Lowlands Incised Blue-Grey Marl Gorge (`rock.marl.blue`) & Red Flood-Silt Rim Cap
				vec3 c_bmarl_dk = vec3(0.24, 0.30, 0.36);
				vec3 c_bmarl_lt = vec3(0.46, 0.53, 0.58);
				vec3 c_hard_rib = vec3(0.68, 0.70, 0.67);
				vec3 c_redsilt  = vec3(0.48, 0.24, 0.15);
				sc_m = mix(c_bmarl_dk, c_bmarl_lt, smoothstep(0.18, 0.64, b_idx));
				float rib_30 = (1.0 - smoothstep(0.015, 0.075, abs(b_idx - 0.74))) + (1.0 - smoothstep(0.012, 0.060, abs(b_idx - 0.32)));
				sc_m = mix(sc_m, c_hard_rib, clamp(rib_30, 0.0, 1.0) * 0.78);
				float rim_cap = smoothstep(18.0, 34.0, p_cliff.y) * (1.0 - smoothstep(0.55, 0.85, steep));
				sc_m = mix(sc_m, c_redsilt, rim_cap * 0.64);
				sc_m *= mix(1.0, 0.72, smoothstep(0.45, 0.82, macro_chute) * 0.68);
			} else if (strata_palette == 31) {
				// strata_palette == 31: N Highlands Inner Wall Shattered Impact Megabreccia & Jointed Quartz-Sandstone Slickrock
				float clast_31 = kg_vn(bt_rot(p_cliff.xz) * 0.068 + vec2(p_cliff.y * 0.052, 3.3), 499.0);
				float fine_31  = kg_vn(p_cliff.xz * 0.22 + vec2(-p_cliff.y * 0.14, 1.9), 503.0);
				vec3 c_mb_matx = vec3(0.22, 0.23, 0.25);
				vec3 c_mb_sand = vec3(0.56, 0.51, 0.43);
				vec3 c_mb_gran = vec3(0.42, 0.43, 0.44);
				vec3 c_mb_moss = vec3(0.11, 0.24, 0.10);
				sc_m = mix(c_mb_matx, c_mb_gran, smoothstep(0.22, 0.56, clast_31));
				sc_m = mix(sc_m, c_mb_sand, smoothstep(0.54, 0.82, clast_31 * 0.65 + fine_31 * 0.35));
				float moss_ch = smoothstep(0.44, 0.80, macro_chute) * (1.0 - snow_ice_cliff);
				sc_m = mix(sc_m, c_mb_moss, moss_ch * 0.52);
			} else if (strata_palette == 32) {
				// strata_palette == 32: S Highlands Right-Handed (+1) Helical Jointed Alpine Biotite-Granite & Mossy Cloud-Scarp (`cloud`, `conifers`, `fellfield`, `ordeal`)
				// Jointed 3D granite crag blocks, gently climbing right-handed (+1) foliation joints, dark wet drainage chutes & emerald cloud-moss shelves (ZERO zebra stripes!)
				float g_mac32 = kg_vn(bt_rot(p_cliff.xz) * 0.036 + vec2(p_cliff.y * 0.022, 4.1), 509.0);
				float g_mid32 = kg_vn(p_cliff.xz * 0.15 + vec2(-p_cliff.y * 0.09, 2.3), 513.0);
				float hel_dip = p_cliff.y + 0.26 * p_cliff.x - 0.22 * p_cliff.z + (g_mac32 - 0.5) * 38.0;
				float hel_jnt = (1.0 - smoothstep(0.02, 0.11, abs(fract(hel_dip * 0.026) - 0.5)))
					* smoothstep(0.54, 0.84, kg_vn(p_cliff.xz * 0.018 + 1.9, 517.0));
				vec3 c_gr_dk = vec3(0.24, 0.26, 0.28);
				vec3 c_gr_lt = vec3(0.46, 0.46, 0.44);
				vec3 c_gr_jn = vec3(0.14, 0.16, 0.17);
				vec3 c_cl_ms = vec3(0.13, 0.27, 0.11);
				sc_m = mix(c_gr_dk, c_gr_lt, smoothstep(0.22, 0.78, g_mac32 * 0.62 + g_mid32 * 0.38));
				sc_m = mix(sc_m, c_gr_jn, hel_jnt * 0.65);
				float wet_ch32 = smoothstep(0.44, 0.80, macro_chute) * (1.0 - snow_ice_cliff);
				sc_m *= mix(1.0, 0.68, wet_ch32 * 0.72);
				if (p_cliff.y < 3950.0) {
					float moss_k32 = smoothstep(0.42, 0.78, g_mid32 * 0.6 + macro_chute * 0.4) * (1.0 - smoothstep(0.55, 0.88, steep)) * (1.0 - snow_ice_cliff);
					sc_m = mix(sc_m, c_cl_ms, moss_k32 * 0.56);
				}
			} else {
				// strata_palette == 33: Shumari Natural *Ablaq* Columnar-Basalt / Warm Iron-Limestone Canyon Beds (`shighlands/shumar` ONLY)
				float lat_33 = (w_lat.x > w_lat.y ? p_cliff.z : p_cliff.x);
				float col_33 = 0.5 + 0.5 * cos(lat_33 * 1.85 + kg_vn(p_cliff.xz * 0.08, 509.0) * 1.4);
				float ab_dip = p_cliff.y + 0.18 * (p_cliff.x * 0.7 - p_cliff.z * 0.7) + (kg_vn(p_cliff.xz * 0.018, 521.0) - 0.5) * 26.0;
				float ab_u   = fract(ab_dip * 0.046);
				float ab_lens = smoothstep(0.32, 0.74, kg_vn(p_cliff.xz * 0.014 + 2.1, 523.0));
				vec3 c_bas_ab  = vec3(0.14, 0.145, 0.165) * (0.86 + 0.24 * col_33);
				vec3 c_lime_ab = vec3(0.54, 0.48, 0.38);
				vec3 c_gran_sh = vec3(0.40, 0.39, 0.38);
				vec3 ablaq_bed = mix(c_bas_ab, c_lime_ab, smoothstep(0.36, 0.52, ab_u) * (1.0 - smoothstep(0.76, 0.88, ab_u)));
				sc_m = mix(c_gran_sh, ablaq_bed, 0.55 + 0.45 * ab_lens);
				sc_m *= mix(1.0, 0.70, smoothstep(0.46, 0.82, macro_chute) * (1.0 - snow_ice_cliff) * 0.70);
			}
			rock_col = mix(c, sc_m * fine_lam * cliff_tint, 0.90);
		} else {
			vec3 mineral_warm = mix(c, vec3(luma_c) * vec3(1.18, 1.05, 0.88), 0.55) * cliff_tint;
			vec3 mineral_cool = mix(c, vec3(luma_c) * vec3(0.74, 0.78, 0.86), 0.55) * cliff_tint;
			rock_col = mix(mineral_cool, mineral_warm, smoothstep(0.18, 0.82, bed * 0.68 + h_c * 0.32));
		}
		// Brighten sun-catching outer crag ribs, darken recessed chutes and tectonic fissures (preserving bright opal infill!)
		rock_col *= mix(0.78 + 0.40 * h_c, 0.94 + 0.18 * h_c, opal_seam_mask);
		rock_col *= 1.0 - 0.44 * fissure * (0.45 + 0.55 * nyq) * (1.0 - opal_seam_mask * 0.88);

		// Macro wall-triplanar granite/limestone texture visible all the way to 950 m so steep slopes never look untextured!
		if (kgd_params.x > 0.5 && mid_fade > 0.02) {
			vec3 mac_alb; vec4 mac_nr;
			bt_sample_cliff_triplanar(p_cliff, w_lat, dpdx, dpdy, 1.0 / 9.5, mac_alb, mac_nr);
			vec3 r_mean_m = bt_layer_mean(4);
			vec3 mac_ratio = clamp(mac_alb / max(r_mean_m, vec3(0.05)), vec3(0.48), vec3(1.72));
			rock_col *= mix(vec3(1.0), mac_ratio, 0.68 * mid_fade * (1.0 - opal_seam_mask * 0.80));
			vec2 m_tn = (mac_nr.rg * 2.0 - 1.0) * (0.95 * cliff_w * mid_fade * (1.0 - opal_seam_mask * 0.70));
			wn = bt_safe_n(wn + vec3(m_tn.x * w_lat.y, m_tn.y, m_tn.x * w_lat.x), wn);
		}

		if (snow_ice_cliff > 0.02) {
			float firn_s = 0.5 + 0.34 * sin(p_cliff.y * 0.36 + p_cliff.x * 0.04 + sin(p_cliff.z * 0.035) * 1.4)
				+ 0.16 * sin(p_cliff.y * 1.15 - p_cliff.z * 0.09);
			vec3 gl_upper = vec3(0.36, 0.66, 0.86);
			vec3 gl_basal = vec3(0.045, 0.22, 0.46);
			vec3 gl_ice = mix(gl_upper, gl_basal, clamp(smoothstep(0.22, 0.84, steep) * (0.58 + 0.42 * (1.0 - firn_s)), 0.0, 1.0));
			gl_ice *= (0.85 + 0.28 * h_c);
			float cornice_top = smoothstep(0.42, 0.72, wn.y);
			gl_ice = mix(gl_ice, vec3(0.80, 0.84, 0.90), cornice_top);
			rock_col = mix(rock_col, gl_ice, snow_ice_cliff);
		}
		c = mix(c, rock_col, cliff_w * max(gl_on_ice, clamp(strata_strength * 1.18, 0.0, 1.0)));
		ao *= clamp(1.0 - cliff_w * (0.42 * fissure * (1.0 - opal_seam_mask * 0.85) + 0.26 * (1.0 - h_c)) * (0.45 + 0.55 * mid_fade), 0.22, 1.0);
		float base_cliff_rgh = mix(clamp(0.84 - 0.16 * h_c + 0.10 * fissure, 0.48, 0.96), 0.15, opal_seam_mask);
		float base_cliff_spc = mix(0.28 + 0.08 * h_c, 0.72, opal_seam_mask);
		rough = mix(rough, mix(base_cliff_rgh, 0.16 + 0.14 * fissure, snow_ice_cliff), cliff_w * 0.85);
		spec = mix(spec, mix(base_cliff_spc, 0.56, snow_ice_cliff), cliff_w * 0.80);
	}

	// 4. Close-to-mid PBR hex-tiled soil, scree apron & crisp 2.2 m triplanar cliff clasts (0..260 m)
	float det_w = (1.0 - smoothstep(70.0, 265.0, dist)) * detail_strength;
	if (kgd_params.x > 0.5 && det_w > 0.01) {
		float snow_shelf_guard = smoothstep(0.36, 0.58, dot(c, vec3(0.299, 0.587, 0.114))) * smoothstep(-0.02, 0.06, c.b - c.r * 0.94);
		int slid = clamp(soil_layer_id, 0, 3);
		float s_sc = 1.0 / 1.65;
		vec3 s_alb; vec4 s_nr;
		bt_sample_hex(slid, v_wp.xz * s_sc, dpdx.xz * s_sc, dpdy.xz * s_sc, s_alb, s_nr);
		vec3 s_mean = max(bt_layer_mean(slid), vec3(0.04));
		float s_luma = dot(s_alb / s_mean, vec3(0.30, 0.55, 0.15));
		vec3 s_grain = clamp(mix(vec3(s_luma), s_alb / s_mean, 0.34 * (1.0 - snow_shelf_guard)), vec3(0.62), vec3(1.45));

		// Blend coarse scree/talus clasts (layer 3) across intermediate 18..36 deg slope toes & shoulders (never over snow/ice!)
		float scree_eff = scree_w * (1.0 - snow_shelf_guard * 0.92);
		if (scree_eff > 0.04 && slid != 3) {
			vec3 sc_alb; vec4 sc_nr;
			bt_sample_hex(3, v_wp.xz * (1.0 / 1.40), dpdx.xz * (1.0 / 1.40), dpdy.xz * (1.0 / 1.40), sc_alb, sc_nr);
			vec3 sc_mean = bt_layer_mean(3);
			vec3 sc_grain = clamp(sc_alb / sc_mean, vec3(0.55), vec3(1.55));
			float clast_mask = smoothstep(0.32, 0.68, sc_nr.a + scree_eff * 0.35);
			s_grain = mix(s_grain, sc_grain, scree_eff * clast_mask * 0.85);
			s_nr = mix(s_nr, sc_nr, scree_eff * clast_mask * 0.85);
		}

		vec3 f_grain = s_grain;
		vec4 f_nr = s_nr;
		if (cliff_w > 0.03) {
			vec3 r_alb; vec4 r_nr;
			bt_sample_cliff_triplanar(p_cliff, w_lat, dpdx, dpdy, 1.0 / 2.25, r_alb, r_nr);
			vec3 r_mean = bt_layer_mean(4);
			vec3 r_ratio = r_alb / max(r_mean, vec3(0.05));
			float r_luma = dot(r_ratio, vec3(0.3333));
			vec3 r_grain = clamp(mix(vec3(r_luma), r_ratio, 0.52 * (1.0 - snow_shelf_guard * 0.85)), vec3(0.45), vec3(1.75));
			f_grain = mix(s_grain, r_grain, cliff_w);
			f_nr = mix(s_nr, r_nr, cliff_w);
		}

		float opal_guard = 1.0 - opal_seam_mask * 0.85;
		c = mix(c, c * f_grain, det_w * 0.90 * opal_guard);
		float n_amp = mix(0.62, 1.38, cliff_w) * det_w * opal_guard;
		vec2 tn = clamp(f_nr.rg * 2.0 - 1.0, vec2(-1.0), vec2(1.0)) * n_amp;
		vec3 n_flat = vec3(tn.x, 0.0, tn.y);
		vec3 n_cliff = vec3(tn.x * w_lat.y, tn.y, tn.x * w_lat.x);
		wn = bt_safe_n(wn + mix(n_flat, n_cliff, cliff_w), wn);
		rough = mix(rough, clamp(0.58 + 0.36 * f_nr.b, 0.42, 0.96), det_w * 0.72 * opal_guard * (1.0 - snow_shelf_guard * cliff_w * 0.85));
		ao *= mix(1.0, clamp(0.60 + 0.62 * f_nr.a, 0.56, 1.04), det_w * (0.45 + 0.45 * cliff_w) * opal_guard);

		// Ecological moss/turf pockets on upward-facing micro-ledges of vegetated biomes (never on snow/glacier ice or opal seams!)
		if (cliff_w > 0.15 && soil_layer_id <= 2 && snow_shelf_guard < 0.35 && opal_seam_mask < 0.25) {
			float shelf = smoothstep(0.66, 0.88, wn.y) * cliff_w * (1.0 - smoothstep(0.58, 0.85, steep));
			if (shelf > 0.02) {
				vec3 moss_tint = (soil_layer_id == 2) ? vec3(0.16, 0.21, 0.09) : vec3(0.11, 0.23, 0.07);
				c = mix(c, moss_tint * s_grain, shelf * 0.68);
				rough = mix(rough, 0.90, shelf * 0.70);
			}
		}
	}

	// 4B. Mid (90..1450 m, ~14 m) & Far (420..3800 m, ~56 m) Nyquist-antialiased Gentle-Slope Meso/Macro Relief:
	// Keeps broad volcanic shield flanks, pahoehoe lava lobes, ash ripples, gossan slopes, and wind-sculpted glacial
	// sastrugi / crevasse ogives crisp and sun-sculpted far past the 265 m hex-detail fade without distant aliasing!
	if ((strata_palette >= 5 || c_luma0 > 0.34) && dist > 85.0 && cliff_w < 0.92) {
		float flat_w = 1.0 - cliff_w;
		float meso_w = smoothstep(85.0, 250.0, dist) * (1.0 - smoothstep(880.0, 1480.0, dist))
			* (1.0 - smoothstep(3.2, 9.2, px_3d)) * flat_w;
		float macro_w = smoothstep(380.0, 920.0, dist) * (1.0 - smoothstep(2500.0, 3850.0, dist))
			* (1.0 - smoothstep(13.0, 36.0, px_3d)) * flat_w;
		float is_snow_ice = smoothstep(0.36, 0.62, c_luma0) * smoothstep(-0.03, 0.06, c.b - c.r * 0.92);
		if (meso_w > 0.01) {
			vec2 p_ms = bt_rot(v_wp.xz) * vec2(0.088, 0.046);
			float h_ms0 = is_snow_ice > 0.5
				? (0.64 * abs(kg_vn(p_ms, 211.0) * 2.0 - 1.0) + 0.36 * kg_vn(v_wp.xz * 0.135, 223.0))
				: (0.58 * kg_vn(p_ms * 1.15, 227.0) + 0.42 * (1.0 - abs(kg_vn(v_wp.xz * 0.095, 229.0) * 2.0 - 1.0)));
			float eps_m = clamp(px_3d * 0.95, 1.4, 4.8);
			vec2 p_msx = bt_rot(v_wp.xz + vec2(eps_m, 0.0)) * vec2(0.088, 0.046);
			vec2 p_msz = bt_rot(v_wp.xz + vec2(0.0, eps_m)) * vec2(0.088, 0.046);
			float h_msx = is_snow_ice > 0.5
				? (0.64 * abs(kg_vn(p_msx, 211.0) * 2.0 - 1.0) + 0.36 * kg_vn((v_wp.xz + vec2(eps_m, 0.0)) * 0.135, 223.0))
				: (0.58 * kg_vn(p_msx * 1.15, 227.0) + 0.42 * (1.0 - abs(kg_vn((v_wp.xz + vec2(eps_m, 0.0)) * 0.095, 229.0) * 2.0 - 1.0)));
			float h_msz = is_snow_ice > 0.5
				? (0.64 * abs(kg_vn(p_msz, 211.0) * 2.0 - 1.0) + 0.36 * kg_vn((v_wp.xz + vec2(0.0, eps_m)) * 0.135, 223.0))
				: (0.58 * kg_vn(p_msz * 1.15, 227.0) + 0.42 * (1.0 - abs(kg_vn((v_wp.xz + vec2(0.0, eps_m)) * 0.095, 229.0) * 2.0 - 1.0)));
			vec2 g_ms = vec2(h_msx - h_ms0, h_msz - h_ms0) / eps_m;
			wn = bt_safe_n(wn - vec3(g_ms.x, 0.0, g_ms.y) * (1.55 * meso_w), wn);
			c *= mix(1.0, 0.90 + 0.20 * h_ms0, meso_w * 0.85);
			ao *= mix(1.0, 0.86 + 0.16 * h_ms0, meso_w * 0.75);
		}
		if (macro_w > 0.01) {
			vec2 p_mc = bt_rot(v_wp.xz) * vec2(0.021, 0.013);
			float h_mc0 = 0.62 * kg_vn(p_mc, 233.0) + 0.38 * (1.0 - abs(kg_vn(v_wp.xz * 0.024, 239.0) * 2.0 - 1.0));
			float eps_c = clamp(px_3d * 0.95, 5.5, 16.0);
			float h_mcx = 0.62 * kg_vn(bt_rot(v_wp.xz + vec2(eps_c, 0.0)) * vec2(0.021, 0.013), 233.0)
				+ 0.38 * (1.0 - abs(kg_vn((v_wp.xz + vec2(eps_c, 0.0)) * 0.024, 239.0) * 2.0 - 1.0));
			float h_mcz = 0.62 * kg_vn(bt_rot(v_wp.xz + vec2(0.0, eps_c)) * vec2(0.021, 0.013), 233.0)
				+ 0.38 * (1.0 - abs(kg_vn((v_wp.xz + vec2(0.0, eps_c)) * 0.024, 239.0) * 2.0 - 1.0));
			vec2 g_mc = vec2(h_mcx - h_mc0, h_mcz - h_mc0) / eps_c;
			wn = bt_safe_n(wn - vec3(g_mc.x, 0.0, g_mc.y) * (4.20 * macro_w), wn);
			c *= mix(1.0, 0.88 + 0.24 * h_mc0, macro_w * 0.80);
			ao *= mix(1.0, 0.84 + 0.18 * h_mc0, macro_w * 0.75);
		}
	}

	// 4C. Anti-Monotony Arid Desert, Badland & Sabkha Floor Relief (`strata_palette` 12, 14, 21, 22, 23):
	//   - Erg / Varnished Reg / Salt-Sabkha multi-hundred-metre province mosaic (never a single flat colour wash!)
	//   - Forking asymmetric sawtooth wind-ripples (`0.56 m` crest-to-crest, `68/32` stoss/slipface, `4.5 cm` raked normal)
	//   - Polygonal salt-thrust pressure ridges & desiccation-cracked playa polygons (`2.1 m` cells)
	if ((strata_palette == 12 || strata_palette == 14 || (strata_palette >= 21 && strata_palette <= 23)) && cliff_w < 0.62 && wet < 0.45) {
		float flat_ar = (1.0 - smoothstep(0.18, 0.58, cliff_w)) * (1.0 - smoothstep(0.15, 0.45, wet));
		float snow_g_ar = smoothstep(0.42, 0.65, c_luma0) * smoothstep(-0.01, 0.07, c.b - c.r * 0.95);
		flat_ar *= (1.0 - snow_g_ar);
		if (flat_ar > 0.01) {
			// 1. Multi-scale Erg (warm sand sheet) vs. Reg (dark ironstone/ventifact pavement) mosaic
			float pv_ar = kg_vn(v_wp.xz * (1.0 / 165.0), 379.0) * 0.64 + kg_vn(v_wp.xz * (1.0 / 540.0), 383.0) * 0.36;
			float erg_w = smoothstep(0.46, 0.68, pv_ar) * flat_ar;
			float reg_w = (1.0 - smoothstep(0.28, 0.48, pv_ar)) * flat_ar;
			c *= mix(vec3(1.0), vec3(1.08, 1.02, 0.90), erg_w * 0.72);
			c *= mix(vec3(1.0), vec3(0.82, 0.81, 0.83), reg_w * 0.68);
			rough = clamp(rough + 0.05 * reg_w - 0.04 * erg_w, 0.25, 1.0);

			// 2. Asymmetric forking eolian wind-ripples on sandy sheets within 155 m (Nyquist-clamped!)
			float rip_fade = (1.0 - smoothstep(42.0, 155.0, dist)) * (1.0 - smoothstep(0.12, 0.28, px_3d));
			float warm_sand = smoothstep(0.03, 0.16, c.r - c.b) * (0.45 + 0.55 * erg_w);
			float rip_w = flat_ar * rip_fade * warm_sand;
			if (rip_w > 0.015) {
				vec2 w_dir = normalize(vec2(0.34, 0.94));
				float r_wl = 0.56;
				float rd = 0.085;
				float ru0 = dot(v_wp.xz, w_dir) / r_wl + (kg_vn(v_wp.xz * 0.32, 389.0) - 0.5) * 1.35;
				float rup = dot(v_wp.xz + w_dir * rd, w_dir) / r_wl + (kg_vn((v_wp.xz + w_dir * rd) * 0.32, 389.0) - 0.5) * 1.35;
				float rum = dot(v_wp.xz - w_dir * rd, w_dir) / r_wl + (kg_vn((v_wp.xz - w_dir * rd) * 0.32, 389.0) - 0.5) * 1.35;
				float rf0 = fract(ru0);
				float rfp = fract(rup);
				float rfm = fract(rum);
				float p0 = rf0 < 0.68 ? smoothstep(0.0, 1.0, rf0 / 0.68) : 1.0 - smoothstep(0.0, 1.0, (rf0 - 0.68) / 0.32);
				float pp = rfp < 0.68 ? smoothstep(0.0, 1.0, rfp / 0.68) : 1.0 - smoothstep(0.0, 1.0, (rfp - 0.68) / 0.32);
				float pm = rfm < 0.68 ? smoothstep(0.0, 1.0, rfm / 0.68) : 1.0 - smoothstep(0.0, 1.0, (rfm - 0.68) / 0.32);
				float rg = (pp - pm) * 0.048 / (2.0 * rd);
				wn = bt_safe_n(wn - vec3(w_dir.x * rg, 0.0, w_dir.y * rg) * rip_w, wn);
				c *= 1.0 + rip_w * 0.065 * (p0 - 0.5) * 2.0;
			}

			// 3. Polygonal salt-thrust pressure ridges & mud-playa desiccation cracks (`2.1 m` cells within 190 m)
			if (strata_palette == 12 || strata_palette == 14 || strata_palette == 23 || strata_palette == 21) {
				float pan_tone = smoothstep(0.30, 0.55, c_luma0) * (1.0 - smoothstep(0.10, 0.26, abs(c.r - c.b)));
				float poly_fade = (1.0 - smoothstep(55.0, 195.0, dist)) * (1.0 - smoothstep(0.22, 0.55, px_3d));
				float poly_w = flat_ar * pan_tone * poly_fade;
				if (poly_w > 0.02) {
					vec2 qp = v_wp.xz * 0.46 + vec2(kg_vn(v_wp.xz * 0.14, 397.0), kg_vn(v_wp.xz * 0.14 + 4.3, 401.0)) * 0.85;
					float e1 = abs(fract(qp.x) - 0.5) * 2.0;
					float e2 = abs(fract(qp.y * 0.866 + qp.x * 0.5) - 0.5) * 2.0;
					float e3 = abs(fract(qp.y * 0.866 - qp.x * 0.5) - 0.5) * 2.0;
					float rim_p = smoothstep(0.76, 0.97, max(max(e1, e2), e3));
					bool is_mud_crack = (strata_palette == 21);
					c *= is_mud_crack ? (1.0 - 0.24 * rim_p * poly_w) : (1.0 + 0.16 * rim_p * poly_w);
					ao *= 1.0 - 0.22 * rim_p * poly_w;
				}
			}
		}
	}

	// 4D. Mav's-Refuge Dual-Grid `rot37` Hyperjungle, Tropical Karst, Lowland & Temperate Bog/Forest Floor Mosaic (`strata_palette` 24..26, 28..31):
	// Breaks up broad rainforest, bayou, karst polje, blue-marl plain & raised-bog floors with irrational-angle (`37 deg`)
	// soil/peat/terra-rossa patches, damp leaf-litter hollows, and bryophyte swells without Cartesian tiling!
	if (((strata_palette >= 24 && strata_palette <= 26) || (strata_palette >= 28 && strata_palette <= 31) || (strata_palette == 32 && v_wp.y < 4100.0)) && cliff_w < 0.55) {
		float flat_hj = 1.0 - smoothstep(0.18, 0.55, cliff_w);
		float sand_guard = smoothstep(0.44, 0.64, c_luma0) * (1.0 - smoothstep(0.04, 0.16, c.g - c.r));
		flat_hj *= (1.0 - sand_guard * 0.85);
		if (flat_hj > 0.02) {
			vec2 p_r37 = bt_rot(v_wp.xz);
			float hj_m1 = kg_vn(p_r37 * (1.0 / 38.0), 439.0);
			float hj_m2 = kg_vn(v_wp.xz * (1.0 / 14.5) + vec2(3.7, -2.1), 443.0);
			float lat_patch = smoothstep(0.58, 0.82, hj_m1 * 0.65 + hj_m2 * 0.35) * flat_hj * (1.0 - wet * 0.6);
			float litter_hollow = (1.0 - smoothstep(0.18, 0.42, hj_m1 * 0.55 + hj_m2 * 0.45)) * flat_hj;
			vec3 soil_accent = (strata_palette == 32)
				? vec3(0.12, 0.24, 0.09)
				: ((strata_palette == 30)
					? vec3(0.28, 0.16, 0.11)
					: ((strata_palette == 31) ? vec3(0.15, 0.10, 0.065) : vec3(0.24, 0.10, 0.055)));
			float patch_str = (strata_palette == 26) ? 0.78 : ((strata_palette == 32) ? 0.68 : ((strata_palette >= 28) ? 0.46 : 0.42));
			c = mix(c, mix(c, soil_accent, 0.42), lat_patch * patch_str);
			c *= mix(vec3(1.0), vec3(0.76, 0.84, 0.72), litter_hollow * 0.52);
			rough = clamp(rough - 0.06 * litter_hollow + 0.04 * lat_patch, 0.22, 0.98);
			ao *= 1.0 - 0.14 * litter_hollow;
		}
	}

	// 5. Shore / seep moisture darkening & wet sheen
	if (wet > 0.01) {
		float wk = clamp(wet, 0.0, 1.0) * (1.0 - cliff_w * 0.45);
		c *= mix(1.0, 0.60, wk);
		rough = mix(rough, 0.24, wk * 0.80);
		spec = mix(spec, 0.44, wk * 0.78);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.5)));
	NORMAL = bt_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.20, 1.0);
	SPECULAR = clamp(spec, 0.06, 0.52);
	AO = clamp(ao, 0.14, 1.0);
	AO_LIGHT_AFFECT = 0.46;
}
