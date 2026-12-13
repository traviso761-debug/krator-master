shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Ancient's Valley Zero-Weight-Guarded 6-Layer 1K-PBR Megalopolis, Stilled-Hold, Industrial Yards & Soleri Terraces Ground Shader
// (`godot/shaders/ancientsvalley_ground.gdshader`)
//   station_mode == 0 (`overlook`): 17-deg 165 m Ancient avenue grid, demolition rubble, invading lowland rainforest floor,
//                                   vitrified Dead Lobe / war craters & Valley Lake (+17.4 m) shore
//   station_mode == 1 (`stilled`):  Concentric `stilled.hold` around `stilled_core` (`r_core = 220 m` untouched pale Ancient plaza slabs,
//                                   `0` rubble/weeds/craters -> cracking slow rings -> feral jungle -> outer melt-glass rim)
//   station_mode == 2 (`yards`):    Axis-aligned 495 m superblock concrete, freight rail ballast bench, dark slag heaps & oily-acid spill tar
//   station_mode == 3 (`terraces`): 2.5 m contour-stepped Soleri agricultural loam & stone risers, Civic Hub ring plaza & south valley floor
// Performance: Every 1K PBR slot is guarded by `if (w > 0.015)` (`7-14` taps/px average instead of `49`), with far-field single-octave fallback.
// Atmosphere invariant: `EMISSION = vec3(0.0)` at all hours.

#include "res://shaders/kcolour.gdshaderinc"

uniform int station_mode = 0;
uniform vec2 stilled_core = vec2(0.0, 420.0);
uniform float stilled_core_r = 220.0;
uniform float stilled_hold_r = 2400.0;
uniform vec2 dead_lobe_center = vec2(540.0, -140.0);
uniform float lake_y = 17.4;

uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-3456.0, -3456.0, 0.0416667, 289.0);

// Slot 0: Ancient plaza concrete & avenue asphalt (`concrete.slab`)
uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 1: Feral lowland rainforest litter & moss (`ground.ground106`)
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 2: Shattered demolition rubble & spalled masonry (`ground.rubble.demolition`)
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 3: Cataclysm vitrified melt-glass / blast trinitite (`ground.glass.trinitite`)
uniform sampler2D s3_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 4: Freight rail ballast, dark slag & oily tar seep (`ground.tar.seep`)
uniform sampler2D s4_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 5: Soleri contour terrace loam & park turf (`ground.terrace.field`)
uniform sampler2D s5_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s5_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s5_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying float v_cam_dist;

vec3 av_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 av_rot17(vec2 p) {
	// 17-degree Ancient metropolis grid rotation (`cos 17 = 0.9563048, sin 17 = 0.2923717`)
	return vec2(0.9563048 * p.x + 0.2923717 * p.y, -0.2923717 * p.x + 0.9563048 * p.y);
}

vec2 av_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 av_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float av_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(av_hash22(i).x, av_hash22(i + vec2(1.0, 0.0)).x, u.x),
		mix(av_hash22(i + vec2(0.0, 1.0)).x, av_hash22(i + vec2(1.0, 1.0)).x, u.x),
		u.y
	);
}

float av_fbm(vec2 p, float salt) {
	return 0.66 * av_vn(p, salt) + 0.34 * av_vn(av_rot37(p) * 2.13 + 3.4, salt + 7.0);
}

void av_sample_slot(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 wp, vec2 dpdx_xz, vec2 dpdy_xz,
	float inv_tile, float dual_k,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp.xz * inv_tile;
	vec2 g1x = dpdx_xz * inv_tile;
	vec2 g1y = dpdy_xz * inv_tile;
	vec3 a1 = k_tex(textureGrad(t_a, uv1, g1x, g1y).rgb);
	vec2 n1 = textureGrad(t_n, uv1, g1x, g1y).xy * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, g1x, g1y).r;
	if (dual_k <= 0.02) {
		out_a = a1;
		out_n = n1;
		out_r = r1;
		return;
	}
	float sc2 = inv_tile * 0.59;
	vec2 uv2 = av_rot37(wp.xz) * sc2 + vec2(0.31, 0.67);
	vec2 g2x = av_rot37(dpdx_xz) * sc2;
	vec2 g2y = av_rot37(dpdy_xz) * sc2;
	vec3 a2 = k_tex(textureGrad(t_a, uv2, g2x, g2y).rgb);
	vec2 n2 = textureGrad(t_n, uv2, g2x, g2y).xy * 2.0 - 1.0;
	float r2 = textureGrad(t_r, uv2, g2x, g2y).r;
	out_a = mix(a1, a2, dual_k);
	out_n = mix(n1, vec2(0.7986 * n2.x + 0.6018 * n2.y, -0.6018 * n2.x + 0.7986 * n2.y), dual_k);
	out_r = mix(r1, r2, dual_k);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn_mesh = av_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
	v_cam_dist = length(INV_VIEW_MATRIX[3].xyz - v_wp);
}

void fragment() {
	vec3 wp = v_wp;
	vec3 n_world = av_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float slope = 1.0 - clamp(n_world.y, 0.0, 1.0);
	vec2 dpdx_xz = dFdx(wp.xz);
	vec2 dpdy_xz = dFdy(wp.xz);
	// Fade out second anti-tiling octave past 520 m so far ground costs 1 fetch per active slot
	float dual_k = (1.0 - smoothstep(320.0, 560.0, v_cam_dist)) * smoothstep(0.28, 0.72, av_vn(wp.xz * 0.025, 4.0));
	float n_mac = av_fbm(wp.xz * 0.0085, 11.0);
	float n_det = av_vn(wp.xz * 0.095, 29.0);

	float w0 = 0.0; // urban concrete / plaza / avenue
	float w1 = 0.0; // feral rainforest floor
	float w2 = 0.0; // demolition rubble
	float w3 = 0.0; // vitrified melt-glass / blast scar
	float w4 = 0.0; // industrial ballast / slag / oily tar
	float w5 = 0.0; // Soleri terrace loam / park turf
	float pristine_plaza = 0.0;
	float wet_spill = 0.0;

	if (station_mode == 0) {
		// Station 0: THE OVERLOOK (`17 deg` 165 m avenue grid + feral jungle + Dead Lobe + war craters + lake shore)
		vec2 g17 = av_rot17(wp.xz);
		vec2 cell_d = abs(fract(g17 / 165.0 + 0.5) - 0.5) * 165.0;
		float st_dist = min(cell_d.x, cell_d.y);
		float ave_k = 1.0 - smoothstep(11.0, 17.0, st_dist);
		float lot_edge = (1.0 - smoothstep(16.0, 36.0, st_dist)) * (1.0 - ave_k);
		float feral_wave = smoothstep(0.32, 0.68, 0.5 + 0.35 * sin(wp.x * 0.0024 + 1.2) * cos(wp.z * 0.0021 - 0.5) + 0.30 * (n_mac - 0.5));

		// Dead Lobe (`(540, -140)`) & 6 war blast craters
		float dl = length((wp.xz - dead_lobe_center) / vec2(290.0, 195.0));
		float glass_k = 1.0 - smoothstep(0.68, 1.06, dl);
		glass_k = max(glass_k, 1.0 - smoothstep(32.0, 56.0, length(wp.xz - vec2(195.0, -95.0))));
		glass_k = max(glass_k, 1.0 - smoothstep(40.0, 68.0, length(wp.xz - vec2(-220.0, 185.0))));
		glass_k = max(glass_k, 1.0 - smoothstep(56.0, 96.0, length(wp.xz - vec2(520.0, -145.0))));
		glass_k = max(glass_k, 1.0 - smoothstep(50.0, 88.0, length(wp.xz - vec2(-640.0, 420.0))));
		glass_k = max(glass_k, 1.0 - smoothstep(30.0, 52.0, length(wp.xz - vec2(88.0, 380.0))));

		float shore_k = 1.0 - smoothstep(lake_y - 0.5, lake_y + 3.2, wp.y);
		w3 = glass_k;
		float rem = max(0.0, 1.0 - w3);
		w2 = rem * clamp(lot_edge * 0.72 + shore_k * 0.65 + glass_k * 0.35, 0.0, 1.0);
		rem = max(0.0, rem - w2);
		w0 = rem * clamp(ave_k * (0.88 - 0.42 * feral_wave) + 0.18 * (1.0 - feral_wave), 0.0, 1.0);
		w1 = max(0.0, rem - w0);
	} else if (station_mode == 1) {
		// Station 1: THE STILLED GROUND (concentric temporal hold around `stilled_core = (0, 420)`)
		float r_c = length(wp.xz - stilled_core);
		float elapsed = smoothstep(stilled_core_r, stilled_hold_r, r_c);
		pristine_plaza = 1.0 - smoothstep(stilled_core_r - 12.0, stilled_core_r + 24.0, r_c);

		vec2 g17 = av_rot17(wp.xz);
		vec2 cell_d = abs(fract(g17 / 165.0 + 0.5) - 0.5) * 165.0;
		float ave_k = 1.0 - smoothstep(12.0, 18.0, min(cell_d.x, cell_d.y));

		float crater_k = 0.0;
		if (r_c > 560.0) {
			crater_k = max(crater_k, 1.0 - smoothstep(38.0, 64.0, length(wp.xz - vec2(-320.0, -340.0))));
			crater_k = max(crater_k, 1.0 - smoothstep(34.0, 58.0, length(wp.xz - vec2(360.0, -290.0))));
			crater_k = max(crater_k, 1.0 - smoothstep(44.0, 72.0, length(wp.xz - vec2(-95.0, -520.0))));
			crater_k = max(crater_k, 1.0 - smoothstep(48.0, 82.0, length(wp.xz - vec2(520.0, 980.0))));
		}
		float outer_glass = max(crater_k, smoothstep(0.72, 0.95, elapsed) * (0.55 + 0.45 * n_mac));

		w0 = mix(clamp(ave_k * (1.0 - 0.75 * elapsed) + (1.0 - smoothstep(0.0, 0.34, elapsed)) * 0.85, 0.0, 1.0), 1.0, pristine_plaza);
		float rem = max(0.0, 1.0 - w0);
		w3 = rem * outer_glass;
		rem = max(0.0, rem - w3);
		w2 = rem * smoothstep(0.08, 0.45, elapsed) * (0.42 + 0.35 * n_det);
		w1 = max(0.0, rem - w2);
	} else if (station_mode == 2) {
		// Station 2a: THE YARDS (495 m superblocks, rail ballast bench, 4 slag heaps & 5 corrosive spill pools)
		float rail_bench = 1.0 - smoothstep(135.0, 185.0, abs(wp.z + 30.0));
		vec2 sb = abs(fract(wp.xz / 495.0 + 0.5) - 0.5) * 495.0;
		float ave_y = 1.0 - smoothstep(16.0, 24.0, min(sb.x, sb.y));

		float slag_k = 0.0;
		slag_k = max(slag_k, 1.0 - smoothstep(22.0, 58.0, length((wp.xz - vec2(-310.0, 260.0)) * vec2(0.88, 1.12))));
		slag_k = max(slag_k, 1.0 - smoothstep(24.0, 64.0, length((wp.xz - vec2(340.0, -320.0)) * vec2(0.88, 1.12))));
		slag_k = max(slag_k, 1.0 - smoothstep(20.0, 52.0, length((wp.xz - vec2(-520.0, -310.0)) * vec2(0.88, 1.12))));
		slag_k = max(slag_k, 1.0 - smoothstep(22.0, 56.0, length((wp.xz - vec2(490.0, 290.0)) * vec2(0.88, 1.12))));

		float spill_k = 0.0;
		spill_k = max(spill_k, 1.0 - smoothstep(16.0, 34.0, length((wp.xz - vec2(-145.0, 88.0)) * vec2(0.85, 1.15))));
		spill_k = max(spill_k, 1.0 - smoothstep(18.0, 36.0, length((wp.xz - vec2(190.0, 104.0)) * vec2(0.85, 1.15))));
		spill_k = max(spill_k, 1.0 - smoothstep(15.0, 32.0, length((wp.xz - vec2(-360.0, 96.0)) * vec2(0.85, 1.15))));
		spill_k = max(spill_k, 1.0 - smoothstep(16.0, 33.0, length((wp.xz - vec2(390.0, -185.0)) * vec2(0.85, 1.15))));
		spill_k = max(spill_k, 1.0 - smoothstep(14.0, 30.0, length((wp.xz - vec2(-45.0, -198.0)) * vec2(0.85, 1.15))));
		wet_spill = spill_k;

		w4 = clamp(max(spill_k, max(slag_k * 0.92, rail_bench * 0.78)), 0.0, 1.0);
		float rem = max(0.0, 1.0 - w4);
		w0 = rem * clamp(ave_y + 0.52 * (1.0 - n_mac), 0.0, 1.0);
		rem = max(0.0, rem - w0);
		w2 = rem * 0.55;
		w1 = max(0.0, rem - w2);
	} else {
		// Station 2b: THE TERRACES (Soleri 2.5 m contour terraces, Civic Hub `(0, -36)`, 4 honeycomb pads & far city floor)
		float hub_k = 1.0 - smoothstep(68.0, 98.0, length(wp.xz - vec2(0.0, -36.0)));
		float pad_k = hub_k;
		pad_k = max(pad_k, 1.0 - smoothstep(78.0, 108.0, length(wp.xz - vec2(-235.0, 115.0))));
		pad_k = max(pad_k, 1.0 - smoothstep(78.0, 108.0, length(wp.xz - vec2(240.0, 105.0))));
		pad_k = max(pad_k, 1.0 - smoothstep(68.0, 96.0, length(wp.xz - vec2(-255.0, -295.0))));
		pad_k = max(pad_k, 1.0 - smoothstep(68.0, 96.0, length(wp.xz - vec2(260.0, -285.0))));
		float road_k = 1.0 - smoothstep(4.5, 7.5, abs(fract(wp.x / 132.0 + 0.5) - 0.5) * 132.0);
		float riser_k = smoothstep(0.18, 0.42, slope);
		float valley_floor_k = 1.0 - smoothstep(85.0, 135.0, wp.y);

		w0 = clamp(max(hub_k * 0.85, max(road_k * 0.72, valley_floor_k * 0.55)), 0.0, 1.0);
		float rem = max(0.0, 1.0 - w0);
		w2 = rem * clamp(riser_k * 0.82 + pad_k * 0.35, 0.0, 1.0);
		rem = max(0.0, rem - w2);
		w5 = rem * (0.68 + 0.25 * sin(wp.y * 2.51));
		w1 = max(0.0, rem - w5);
	}

	float w_sum = max(w0 + w1 + w2 + w3 + w4 + w5, 1e-4);
	w0 /= w_sum; w1 /= w_sum; w2 /= w_sum; w3 /= w_sum; w4 /= w_sum; w5 /= w_sum;

	vec3 alb = vec3(0.0);
	vec2 nxy = vec2(0.0);
	float rgh = 0.0;
	vec3 ta; vec2 tn; float tr;

	// Zero-weight-guarded 1K PBR fetches: inactive layers execute 0 texture reads!
	if (w0 > 0.015) {
		av_sample_slot(s0_alb, s0_nrm, s0_rgh, wp, dpdx_xz, dpdy_xz, 0.16, dual_k * (1.0 - 0.6 * pristine_plaza), ta, tn, tr);
		if (pristine_plaza > 0.02) {
			// Crisp pale Ancient architectural slab grid inside Stilled Held Core!
			vec2 jv = abs(fract(av_rot17(wp.xz) / 4.5) - 0.5);
			float joint = 1.0 - 0.16 * (1.0 - smoothstep(0.01, 0.03, min(jv.x, jv.y)));
			ta = mix(ta, ta * vec3(1.26, 1.25, 1.24) * joint, pristine_plaza);
		}
		alb += ta * w0;
		nxy += tn * w0;
		rgh += clamp(tr, 0.80, 0.94) * w0;
	}
	if (w1 > 0.015) {
		av_sample_slot(s1_alb, s1_nrm, s1_rgh, wp, dpdx_xz, dpdy_xz, 0.20, dual_k, ta, tn, tr);
		alb += (ta * vec3(0.84, 0.96, 0.80)) * w1;
		nxy += tn * w1;
		rgh += clamp(tr, 0.84, 0.96) * w1;
	}
	if (w2 > 0.015) {
		av_sample_slot(s2_alb, s2_nrm, s2_rgh, wp, dpdx_xz, dpdy_xz, 0.22, dual_k, ta, tn, tr);
		alb += ta * w2;
		nxy += tn * w2;
		rgh += clamp(tr, 0.85, 0.96) * w2;
	}
	if (w3 > 0.015) {
		av_sample_slot(s3_alb, s3_nrm, s3_rgh, wp, dpdx_xz, dpdy_xz, 0.19, dual_k, ta, tn, tr);
		// Dark vitrified trinitite / obsidian blast glass (matte-weathered `0.78+` so ground never looks plastic)
		alb += (ta * vec3(0.46, 0.52, 0.48)) * w3;
		nxy += tn * w3;
		rgh += clamp(tr, 0.78, 0.90) * w3;
	}
	if (w4 > 0.015) {
		av_sample_slot(s4_alb, s4_nrm, s4_rgh, wp, dpdx_xz, dpdy_xz, 0.20, dual_k, ta, tn, tr);
		vec3 tint4 = mix(vec3(0.76, 0.70, 0.64), vec3(0.32, 0.26, 0.18), wet_spill);
		alb += (ta * tint4) * w4;
		nxy += tn * w4;
		rgh += mix(clamp(tr, 0.84, 0.95), 0.52, wet_spill) * w4;
	}
	if (w5 > 0.015) {
		av_sample_slot(s5_alb, s5_nrm, s5_rgh, wp, dpdx_xz, dpdy_xz, 0.18, dual_k, ta, tn, tr);
		alb += (ta * vec3(0.88, 0.98, 0.82)) * w5;
		nxy += tn * w5;
		rgh += clamp(tr, 0.84, 0.96) * w5;
	}

	if (use_vc) {
		alb *= mix(vec3(1.0), clamp(COLOR.rgb * 2.15, vec3(0.55), vec3(1.30)), 0.34);
	} else if (has_far_col_tex) {
		vec2 fc_uv = clamp((wp.xz - far_col_box.xy) * far_col_box.z / max(far_col_box.w - 1.0, 1.0), vec2(0.0), vec2(1.0));
		vec3 fc = k_tex(texture(far_col_tex, fc_uv).rgb);
		alb *= mix(vec3(1.0), clamp(fc * 2.15, vec3(0.55), vec3(1.30)), 0.36);
	}

	// Build tangent basis around `n_world`
	vec3 t_world = av_safe_n(vec3(1.0, 0.0, 0.0) - n_world * n_world.x, vec3(0.0, 0.0, 1.0));
	vec3 b_world = av_safe_n(cross(n_world, t_world), vec3(0.0, 0.0, 1.0));
	float n_scale = 0.82 * (1.0 - 0.65 * smoothstep(350.0, 950.0, v_cam_dist));
	vec3 wn_final = av_safe_n(n_world + t_world * (nxy.x * n_scale) + b_world * (nxy.y * n_scale), n_world);

	ALBEDO = k_albedo(clamp(alb, vec3(0.02), vec3(0.92)));
	ROUGHNESS = clamp(rgh, 0.52, 0.97);
	METALLIC = 0.0;
	SPECULAR = 0.22;
	EMISSION = vec3(0.0);
	NORMAL = normalize((VIEW_MATRIX * vec4(wn_final, 0.0)).xyz);
}
