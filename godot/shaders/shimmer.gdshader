// Desert heat shimmer & grazing-angle inferior mirage post-pass (krator/shimmer_fx.gd; port of core/atmos/fx/89-atmos-fx-shimmer.js
// plus grazing-angle inferior mirage over hot desert basins and salt flats).
//   - Sanitized against `vp.w == 0` and HDR / NaN / Inf `screen_tex` spikes so bloom fireflies can never be generated or spread.
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, blend_mix, fog_disabled, shadows_disabled;

#include "res://shaders/lib/kground_kinds.gdshaderinc"

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform bool has_heat_tex = false;
uniform sampler2D heat_tex : filter_linear, repeat_disable;
uniform vec4 heat_box = vec4(0.0, 0.0, 1.0, 1.0);   // (x0, z0, span_x, span_z)
uniform vec2 heat_dims = vec2(2.0, 2.0);            // (nx, nz)
uniform bool has_rain_tex = false;
uniform sampler2D rain_tex : filter_linear, repeat_disable;
uniform vec4 rain_box = vec4(0.0, 0.0, 1282000.0, 1056000.0);
uniform bool has_climate_mask = false;
uniform sampler2D climate_mask_tex : filter_linear, repeat_disable;
uniform vec4 climate_mask_box = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec2 climate_mask_dims = vec2(2.0, 2.0);

// shimmer_params: (strength 0..1.5, amp_uv 0.0035, speed 1.2, cell_scale 34.0)
uniform vec4 shimmer_params = vec4(0.0, 0.0035, 1.2, 34.0);
// shimmer_ramp: (near_m 6.0, far_m 120.0, hot_top_y 2400.0, time_s)
uniform vec4 shimmer_ramp = vec4(6.0, 120.0, 2400.0, 0.0);
// mirage_params: (mirage_strength 0..1.5, near_m 160.0, far_m 1800.0, max_grazing_sin 0.022)
uniform vec4 mirage_params = vec4(0.0, 160.0, 1800.0, 0.022);
uniform vec3 sky_horizon_col = vec3(0.55, 0.50, 0.42);

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

vec3 sanitize_hdr(vec3 c, vec3 fb) {
	if (any(isnan(c)) || any(isinf(c))) {
		return fb;
	}
	return clamp(c, vec3(0.0), vec3(4.5));
}

vec3 world_from_uv(vec2 uv, mat4 inv_proj, mat4 inv_view, out float dist, out bool is_sky) {
	float d = texture(depth_tex, uv).x;
	is_sky = d <= 0.000001;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(uv, d) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(uv * 2.0 - 1.0, d);
#endif
	vec4 vp = inv_proj * vec4(ndc, 1.0);
	float w_safe = abs(vp.w) > 1e-6 ? vp.w : (vp.w >= 0.0 ? 1e-6 : -1e-6);
	vec3 vpos = vp.xyz / w_safe;
	dist = length(vpos);
	return (inv_view * vec4(vpos, 1.0)).xyz;
}

float ground_heat_at(vec3 wp) {
	float dry_k = 1.0;
	if (has_rain_tex) {
		vec2 ruv = clamp((wp.xz - rain_box.xy) / max(rain_box.zw, vec2(1.0)), vec2(0.0), vec2(1.0));
		float rain_mm = textureLod(rain_tex, ruv, 0.0).r * 4000.0;
		dry_k = 1.0 - smoothstep(880.0, 1180.0, rain_mm);
	}
	if (has_heat_tex) {
		vec2 g = (wp.xz - heat_box.xy) / max(heat_box.zw, vec2(1e-3));
		if (g.x < 0.0 || g.y < 0.0 || g.x > 1.0 || g.y > 1.0) {
			return 0.0;
		}
		g = (g * (heat_dims - 1.0) + 0.5) / heat_dims;
		return texture(heat_tex, g).r * dry_k;
	}
	float hot_top = shimmer_ramp.z;
	float low_boost = 1.0 + 0.35 * (1.0 - smoothstep(-1200.0, 200.0, wp.y));
	float hk = clamp((1.0 - smoothstep(hot_top - 700.0, hot_top + 900.0, wp.y)) * low_boost, 0.0, 1.25) * dry_k;
	if (has_climate_mask) {
		vec2 cg = (wp.xz - climate_mask_box.xy) / max(climate_mask_box.zw, vec2(1e-3));
		if (cg.x >= 0.0 && cg.y >= 0.0 && cg.x <= 1.0 && cg.y <= 1.0) {
			cg = (cg * (climate_mask_dims - 1.0) + 0.5) / climate_mask_dims;
			vec4 cm = texture(climate_mask_tex, cg);
			float wet_suppress = max(smoothstep(0.45, 0.53, cm.b), smoothstep(800.0, 1200.0, cm.r * 2000.0));
			hk *= (1.0 - wet_suppress);
		}
	}
	return hk;
}

void fragment() {
	float dist;
	bool is_sky;
	vec3 wp = world_from_uv(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, dist, is_sky);
	if (is_sky || (shimmer_params.x <= 0.001 && mirage_params.x <= 0.001)) {
		ALBEDO = vec3(0.0);
		ALPHA = 0.0;
	} else {
		vec3 cam = INV_VIEW_MATRIX[3].xyz;
		float h_k = ground_heat_at(wp);
		float t = shimmer_ramp.w * shimmer_params.z;
		float aspect = VIEWPORT_SIZE.x / max(VIEWPORT_SIZE.y, 1.0);

		// 1. Upward thermal boil (ATMOS.shimmer)
		float k_boil = h_k * smoothstep(shimmer_ramp.x, shimmer_ramp.y, dist)
			* (1.0 - smoothstep(6000.0, 28000.0, dist)) * shimmer_params.x;

		// 2. Grazing-angle inferior mirage over distant flat desert/salt basins
		vec3 ray = (wp - cam) / max(dist, 1e-3);
		float graze = (1.0 - smoothstep(0.0015, max(mirage_params.w, 0.003), abs(ray.y)))
			* smoothstep(mirage_params.y, mirage_params.z, dist)
			* (1.0 - smoothstep(35000.0, 120000.0, dist));
		float low_eye = 1.0 - smoothstep(80.0, 420.0, max(0.0, cam.y - wp.y));
		float k_mir = graze * low_eye * clamp(h_k, 0.0, 1.0) * mirage_params.x;

		float total = clamp(max(k_boil, k_mir), 0.0, 1.0);
		if (total <= 0.002) {
			ALBEDO = vec3(0.0);
			ALPHA = 0.0;
		} else {
			vec2 p = vec2(SCREEN_UV.x * aspect, SCREEN_UV.y) * shimmer_params.w;
			float nx = kg_vn(p + vec2(0.0, -t * 3.0), 13.0) - 0.5;
			float ny = kg_vn(p * 1.7 + vec2(5.2, -t * 4.1), 29.0) - 0.5;
			vec2 uv_boil = clamp(SCREEN_UV + vec2(nx * 0.5, ny - 0.35) * shimmer_params.y * min(k_boil, 1.2) * 2.0, vec2(0.001), vec2(0.999));

			float d2;
			bool sky2;
			vec3 wp2 = world_from_uv(uv_boil, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, d2, sky2);
			// Tight depth guard so background desert/sky never bleeds across foreground tree crowns or trunks
			bool valid_boil = !sky2 && (abs(d2 - dist) <= max(dist * 0.16, 1.5)) && ground_heat_at(wp2) > 0.05;
			vec3 fb_col = clamp(sky_horizon_col, vec3(0.0), vec3(2.0));
			vec3 col = sanitize_hdr(textureLod(screen_tex, valid_boil ? uv_boil : SCREEN_UV, 0.0).rgb, fb_col);

			if (k_mir > 0.005) {
				float wave = kg_vn(vec2(SCREEN_UV.x * aspect * 26.0, SCREEN_UV.y * 95.0 - t * 2.6), 43.0) - 0.5;
				float lift = clamp((mirage_params.w - abs(ray.y)) * 1.65 + 0.008 + wave * 0.004, 0.003, 0.055);
				vec2 uv_mir = clamp(vec2(SCREEN_UV.x + nx * 0.0025, SCREEN_UV.y - lift), vec2(0.002), vec2(0.998));
				vec3 mir_col = sanitize_hdr(textureLod(screen_tex, uv_mir, 1.0).rgb, fb_col);
				mir_col = mix(mir_col, max(mir_col, fb_col), 0.22);
				col = mix(col, mir_col, clamp(k_mir * 0.78, 0.0, 0.82));
			}

			ALBEDO = col;
			ALPHA = clamp(total * 1.25, 0.0, 1.0);
		}
	}
}
