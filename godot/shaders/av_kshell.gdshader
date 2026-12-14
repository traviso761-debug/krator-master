shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Ancient's Valley Unified Multi-Tier Metropolis LOD & `KSHELL` Relief Shader (`godot/shaders/av_kshell.gdshader`)
// Preserves all 10 `LOD-WRITEUP.md` working invariants on GPU with ZERO per-frame CPU MultiMesh rewrites:
//   - `tier_mode == 0` (`T0 Hero`):   Full 3D ruined architecture (`0 .. eff_near_r`), complementary IGN dither fade-out
//                                     over `[0.85 * eff_near_r .. eff_near_r]` when `can_shell == 1`, OR 100% opaque
//                                     out to `3,120 m` (`aBand = -1` rule!) when `can_shell == 0` (`skeleton` / `fallen`).
//   - `tier_mode == 1` (`T1 KSHELL`): Low-poly fluted architectural cage (`0.85 * eff_near_r .. 3,280 m`, `skeleton` & `fallen`
//                                     excluded), complementary IGN dither with T0 & T2, recessed parallax interior room grid,
//                                     mullion/spandrel normal relief & world-space rust / soot / Cataclysm laser-burn scars.
//   - `tier_mode == 2` (`T2/T3 Far`): Far metropolis silhouettes (`3,120 m+`) & `terraces` far-city prisms (`INSTANCE_CUSTOM.r < 0`),
//                                     strictly vertex-collapsed inside near/mid range (`0` impostor-inside-skeleton bleed!).
//   - Aerial `above` override (`cam.y > base_y + H + 25 m`) automatically expands `eff_near_r` identically on T0 & T1!
//   - Atmosphere invariant: `EMISSION = vec3(0.0)` at all hours.

#include "res://shaders/kcolour.gdshaderinc"

uniform int tier_mode = 0; // 0 = T0 Hero, 1 = T1 KSHELL Relief, 2 = T2/T3 Far Skyline
uniform int surface_role = 0; // 0 = concrete/stone facade, 1 = structural steel/metal, 2 = frosted/moonglass window

uniform sampler2D concrete_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D concrete_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D concrete_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D metal_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D metal_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D metal_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn;
varying float v_rel_y;
varying flat vec4 v_lod;     // (ld, eff_near_r, can_shell, rust_seed)
varying flat vec4 v_tint_wk; // (tint.rgb, weather_k)
varying flat float v_tower_h;

vec3 avs_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

float avs_hash21(vec2 p) {
	vec3 p3 = fract(vec3(mod(p, 4096.0).xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float avs_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(avs_hash21(i), avs_hash21(i + vec2(1.0, 0.0)), u.x),
		mix(avs_hash21(i + vec2(0.0, 1.0)), avs_hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void vertex() {
	float raw_near = INSTANCE_CUSTOM.r;
	float tower_h = max(INSTANCE_CUSTOM.g, 4.0);
	float raw_hb = INSTANCE_CUSTOM.b;
	float can_shell = raw_hb < 500.0 ? 1.0 : 0.0;
	float hb_w = max(2.0, can_shell > 0.5 ? raw_hb : (raw_hb - 1000.0));
	float rust_seed = INSTANCE_CUSTOM.a;

	vec3 base_wp = MODEL_MATRIX[3].xyz;
	vec3 box_center = base_wp + vec3(0.0, 0.5 * tower_h, 0.0);
	vec3 box_half = vec3(hb_w, 0.5 * tower_h, hb_w);
	vec3 cam_wp = INV_VIEW_MATRIX[3].xyz;

	// Identical un-leaned world AABB box distance across T0, T1 & T2!
	float ld = length(max(abs(cam_wp - box_center) - box_half, vec3(0.0)));
	bool is_above = cam_wp.y > (base_wp.y + tower_h + 25.0);
	float eff_near_r = max(abs(raw_near), 140.0) * (is_above ? 1.65 : 1.0);

	bool cull_inst = false;
	if (tier_mode == 0) {
		if (can_shell > 0.5 && ld > eff_near_r + 1.5) {
			cull_inst = true;
		} else if (can_shell < 0.5 && ld > 3285.0) {
			cull_inst = true;
		}
	} else if (tier_mode == 1) {
		if (can_shell < 0.5 || ld < 0.85 * eff_near_r - 1.5 || ld > 3285.0) {
			cull_inst = true;
		}
	} else {
		float far_start = raw_near < 0.0 ? abs(raw_near) : 3115.0;
		if (ld < far_start - 1.5) {
			cull_inst = true;
		}
	}

	if (cull_inst) {
		// Collapse all vertices of out-of-tier instance to zero-area point -> 0 rasterized fragments!
		VERTEX = vec3(0.0);
	}

	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_rel_y = max(0.0, v_wp.y - base_wp.y);
	v_wn = avs_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
	v_lod = vec4(ld, raw_near < 0.0 ? raw_near : eff_near_r, can_shell, rust_seed);
	v_tint_wk = COLOR;
	v_tower_h = tower_h;
}

void fragment() {
	float ld = v_lod.x;
	float eff_near_r = v_lod.y;
	float can_shell = v_lod.z;
	float rust_seed = v_lod.w;

	// Complementary Interleaved Gradient Noise (IGN) screen-door crossfade (`0` shimmer, `0` holes)
	float ign = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));

	if (tier_mode == 0) {
		if (can_shell > 0.5) {
			if (ld >= 0.85 * eff_near_r) {
				float s01 = smoothstep(0.85 * eff_near_r, eff_near_r, ld);
				if (ign < s01) {
					discard;
				}
			}
		} else if (ld >= 3120.0) {
			float s02 = smoothstep(3120.0, 3280.0, ld);
			if (ign < s02) {
				discard;
			}
		}
	} else if (tier_mode == 1) {
		if (ld < eff_near_r) {
			float s10 = smoothstep(0.85 * eff_near_r, eff_near_r, ld);
			if (ign >= s10) {
				discard;
			}
		} else if (ld >= 3120.0) {
			float s12 = smoothstep(3120.0, 3280.0, ld);
			if (ign < s12) {
				discard;
			}
		}
	} else {
		float far_min = eff_near_r < 0.0 ? abs(eff_near_r) : 3120.0;
		float far_span = eff_near_r < 0.0 ? 220.0 : 160.0;
		if (ld < far_min + far_span) {
			float s2 = smoothstep(far_min, far_min + far_span, ld);
			if (ign >= s2) {
				discard;
			}
		}
	}

	vec3 wp = v_wp;
	vec3 wn = avs_safe_n(v_wn, vec3(0.0, 1.0, 0.0));
	vec3 tint = clamp(v_tint_wk.rgb, vec3(0.18), vec3(1.0));
	float weather_k = clamp(v_tint_wk.a, 0.0, 1.0);

	// World-space triplanar UV along dominant wall normal
	vec3 an = abs(wn);
	vec2 wall_uv = an.y > 0.72 ? wp.xz : (an.x > an.z ? wp.zy : wp.xy);

	vec3 alb = tint;
	float rgh = 0.84;
	float met = 0.04;
	vec3 n_pert = wn;

	if (tier_mode == 2) {
		// T2 / T3 Far Metropolis Skyline: ultra-cheap atmospheric-tinted fluted silhouette (`1` noise tap, `0` texture fetches!)
		float bay_flute = 0.86 + 0.14 * sin(wall_uv.x * 1.45 + rust_seed);
		float storey_band = 0.90 + 0.10 * step(0.35, fract(wp.y / 3.8));
		float far_rust = weather_k * 0.35 * avs_vn(wall_uv * vec2(0.05, 0.025) + rust_seed);
		alb = mix(tint * bay_flute * storey_band, vec3(0.34, 0.22, 0.15), far_rust);
		rgh = 0.88;
		met = 0.05;
	} else {
		// T0 Hero & T1 `KSHELL`: 1K PBR Ancient concrete/metal + procedural weathering & recessed parallax window rooms
		vec2 c_uv = wall_uv * 0.14;
		vec3 c_alb = k_tex(texture(concrete_alb, c_uv).rgb);
		vec2 c_nrm = texture(concrete_nrm, c_uv).xy * 2.0 - 1.0;
		float c_rgh = texture(concrete_rgh, c_uv).r;

		bool is_window = (surface_role == 2);
		bool is_metal = (surface_role == 1);

		if (tier_mode == 1 && an.y < 0.55) {
			// T1 `KSHELL` Relief: architectural pier mullions (`3.6 m`), floor spandrels (`3.8 m`) & recessed parallax rooms!
			float bx = fract(wall_uv.x / 3.6);
			float by = fract(v_rel_y / 3.8);
			float top_band = smoothstep(v_tower_h - 4.5, v_tower_h - 0.8, v_rel_y);
			float pier = 1.0 - smoothstep(0.13, 0.19, min(bx, 1.0 - bx));
			float spandrel = 1.0 - smoothstep(0.15, 0.22, min(by, 1.0 - by));
			float frame = clamp(max(max(pier, spandrel), top_band), 0.0, 1.0);
			is_window = (frame < 0.42);

			// Mullion & spandrel bevel relief normal
			float nx_flute = (smoothstep(0.11, 0.19, bx) - smoothstep(0.81, 0.89, bx)) * 0.42;
			float ny_ledge = (smoothstep(0.12, 0.22, by) - smoothstep(0.78, 0.88, by)) * 0.36;
			vec3 t_dir = avs_safe_n(cross(vec3(0.0, 1.0, 0.0), wn), vec3(1.0, 0.0, 0.0));
			n_pert = avs_safe_n(wn + t_dir * (nx_flute + c_nrm.x * 0.32) + vec3(0.0, ny_ledge + c_nrm.y * 0.32, 0.0), wn);
		} else {
			vec3 t_dir = avs_safe_n(cross(vec3(0.0, 1.0, 0.0), wn), vec3(1.0, 0.0, 0.0));
			vec3 b_dir = avs_safe_n(cross(wn, t_dir), vec3(0.0, 1.0, 0.0));
			n_pert = avs_safe_n(wn + t_dir * (c_nrm.x * 0.45) + b_dir * (c_nrm.y * 0.45), wn);
		}

		if (is_window) {
			// Parallax interior room grid (`mpRoom`) behind frosted Ancient moonglass (or broken dark apertures when weathered!)
			vec3 view_w = normalize(wp - INV_VIEW_MATRIX[3].xyz);
			vec2 room_id = floor(vec2(wall_uv.x / 3.6, v_rel_y / 3.8));
			float r_hash = avs_hash21(room_id + vec2(rust_seed * 3.1, rust_seed * 1.7));
			float broken_pane = step(1.0 - weather_k * 0.72, r_hash);
			// Interior parallax offset
			vec2 para_uv = fract(vec2(wall_uv.x / 3.6, v_rel_y / 3.8) + view_w.xz * 0.22);
			float back_wall = 0.55 + 0.45 * smoothstep(0.15, 0.85, para_uv.y);
			vec3 room_col = mix(vec3(0.04, 0.045, 0.05), vec3(0.16, 0.17, 0.16) * back_wall, 1.0 - 0.65 * broken_pane);
			vec3 intact_glass = mix(vec3(0.42, 0.48, 0.50), room_col, 0.52);
			alb = mix(intact_glass, room_col * 0.55, broken_pane);
			rgh = mix(0.32, 0.90, broken_pane);
			met = mix(0.12, 0.0, broken_pane);
		} else if (is_metal) {
			vec3 m_alb = k_tex(texture(metal_alb, wall_uv * 0.22).rgb);
			float m_rgh = texture(metal_rgh, wall_uv * 0.22).r;
			alb = m_alb * mix(tint, vec3(0.42, 0.24, 0.15), weather_k * 0.68);
			rgh = clamp(mix(0.56, max(m_rgh, 0.82), weather_k), 0.50, 0.95);
			met = mix(0.45, 0.16, weather_k);
		} else {
			alb = c_alb * tint * 1.18;
			rgh = clamp(c_rgh, 0.78, 0.94);
			met = 0.02;
		}

		// World-space `avRust`: vertical rust streaks, rain soot & angled Cataclysm laser-burn scars (`0.0` in Stilled Core!)
		if (weather_k > 0.02) {
			float streak_n = avs_vn(vec2(wall_uv.x * 0.55 + rust_seed * 2.3, wp.y * 0.06));
			float rust_k = weather_k * smoothstep(0.48, 0.84, streak_n) * (1.0 - 0.5 * an.y);
			alb = mix(alb, vec3(0.32, 0.16, 0.09), rust_k * 0.64);
			rgh = max(rgh, rust_k * 0.88);

			// Angled thermal/eigenweapon scorch bands across ruined shafts
			float scorch_coord = (wp.x * 0.78 + wp.z * 0.62) * 0.028 + wp.y * 0.042 + rust_seed * 1.9;
			float scorch_band = smoothstep(0.84, 0.96, sin(scorch_coord) * 0.5 + 0.5) * avs_vn(wall_uv * 0.18 + 7.1);
			float scorch_k = weather_k * smoothstep(0.35, 0.95, weather_k) * scorch_band;
			alb = mix(alb, vec3(0.06, 0.058, 0.055), scorch_k * 0.78);
			rgh = max(rgh, scorch_k * 0.93);
		}
	}

	ALBEDO = k_albedo(clamp(alb, vec3(0.02), vec3(0.92)));
	ROUGHNESS = clamp(rgh, 0.30, 0.96);
	METALLIC = clamp(met, 0.0, 0.65);
	SPECULAR = 0.25;
	EMISSION = vec3(0.0);
	NORMAL = normalize((VIEW_MATRIX * vec4(n_pert, 0.0)).xyz);
}
