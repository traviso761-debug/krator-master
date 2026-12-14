// Character skin shader (`kchar_figure.gd` `_join` + `_skin_mat`):
// - Per-region hidden skin culling via `CUSTOM0.x` -> `hide_tex` (single surface, single draw call)
// - Arm's-length micro-pore detail normal (`M9` `k_detail_arr`, fading cleanly over 2.5..5.0 m)
// - Subtle warm ear/nostril/skin subsurface `BACKLIGHT` translucency
// - Interactive debug view modes (`debug_mode` 0..4, `skin = #FF00FF` in Mode 1 RGB Layer-Segmentation Audit)
shader_type spatial;
render_mode cull_back;

#include "res://shaders/lib/detail.gdshaderinc"

uniform sampler2D tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D ntex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float nscale = 0.0;
uniform float rough = 0.7;
uniform sampler2D detail_tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D detail_ntex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float detail_repeat = 0.0;
uniform sampler2D mask_tex : hint_default_black, filter_linear;
uniform float pattern_on = 0.0;
uniform vec3 c1 : source_color = vec3(1.0);
uniform vec3 c2 : source_color = vec3(0.0);
uniform vec3 c3 : source_color = vec3(1.0);
uniform float kind = 0.0;
uniform float amount = 0.4;
// one texel per region, red 1 where a worn item hides it (as many regions as the kit has: no fixed limit)
uniform sampler2D hide_tex : filter_nearest;

// M9 arm's-length micro-detail pores & warm skin subsurface BACKLIGHT
uniform float detail_layer = 1.0;
uniform vec2 detail_scale = vec2(16.0);
uniform float detail_strength : hint_range(0.0, 1.5) = 0.28;
uniform vec3 backlight_col = vec3(0.16, 0.042, 0.018);

// Interactive debug view modes (0=PBR, 1=RGB Layer Audit #FF00FF, 2=Normals, 3=ORM, 4=Bevel Base)
uniform int debug_mode = 0;
uniform vec3 debug_rgb = vec3(1.0, 0.0, 1.0);

varying flat float hidden;

vec2 kc_skin_detail(vec2 d_uv, float layer, float dist) {
	vec2 d = texture(k_detail_arr, vec3(d_uv, layer)).rg * 2.0 - 1.0;
	return d * (1.0 - smoothstep(2.5, 5.0, dist));
}

// the jaw & lips (KCharFigure.talking): for bodies without baked talk blendshapes (Giants, crowd_lite), jaw_hinge swings
// the lower lip & chin open below the lip seam while jaw_shape (x = round, y = wide, z = brow_up) shapes the lips & brow
instance uniform vec4 jaw_hinge = vec4(0.0);
instance uniform vec3 jaw_up = vec3(0.0, 1.0, 0.0);
instance uniform vec3 jaw_fwd = vec3(0.0, 0.0, 1.0);
instance uniform vec3 jaw_shape = vec3(0.0);

// Procedural blinks & saccadic upper-lid gaze follow (KCharFigure._blink_step):
// blink_eye_l.xyz / blink_eye_r.xyz = left/right eyeball centres in skinned mesh space;
// blink_eye_l.w = blink closure angle (rad, 0..0.52), blink_eye_r.w = vertical-gaze upper-lid follow (rad, -0.14..0.14).
instance uniform vec4 blink_eye_l = vec4(0.0);
instance uniform vec4 blink_eye_r = vec4(0.0);
instance uniform vec3 blink_up = vec3(0.0, 1.0, 0.0);
instance uniform vec3 blink_fwd = vec3(0.0, 0.0, 1.0);

void vertex() {
	hidden = texelFetch(hide_tex, ivec2(int(CUSTOM0.x + 0.5), 0), 0).r;
	if (jaw_hinge.w > 0.0005 || dot(jaw_shape, jaw_shape) > 1e-6) {
		vec3 p = VERTEX - jaw_hinge.xyz;
		vec3 ax = cross(jaw_up, jaw_fwd);
		float x = dot(p, ax);
		float y = dot(p, jaw_up);
		float z = dot(p, jaw_fwd);
		float r2 = dot(p, p);
		if (jaw_hinge.w > 0.0005 && r2 < 0.05) {
			// from the lower lip down to the chin, tapering at the mouth corners so lips part cleanly over the teeth
			float corner = 1.0 - smoothstep(0.018, 0.032, abs(x)) * smoothstep(-0.034, -0.016, y);
			float w = smoothstep(-0.016, -0.028, y) * smoothstep(0.02, 0.06, z) * smoothstep(-0.165, -0.125, y) * corner;
			if (w > 0.0) {
				float a = jaw_hinge.w * w;
				float c = cos(a);
				float sn = sin(a);
				float ny = y * c - z * sn;
				float nz = y * sn + z * c;
				y = ny;
				z = nz;
			}
		}
		if (r2 < 0.06 && (abs(jaw_shape.x) > 0.001 || abs(jaw_shape.y) > 0.001)) {
			float lip_y = y + 0.014;
			float lip_w = (1.0 - smoothstep(0.012, 0.028, abs(lip_y))) * (1.0 - smoothstep(0.022, 0.040, abs(x))) * smoothstep(0.055, 0.085, z);
			x -= 0.30 * x * lip_w * jaw_shape.x;
			z += 0.0055 * lip_w * jaw_shape.x;
			float wide_w = (1.0 - smoothstep(0.010, 0.026, abs(lip_y))) * smoothstep(0.006, 0.018, abs(x)) * (1.0 - smoothstep(0.028, 0.044, abs(x))) * smoothstep(0.050, 0.082, z);
			float sg = x >= 0.0 ? 1.0 : -1.0;
			x += 0.0075 * sg * wide_w * jaw_shape.y;
			y += 0.0015 * wide_w * jaw_shape.y;
			z -= 0.0025 * wide_w * jaw_shape.y;
		}
		if (r2 < 0.06 && jaw_shape.z > 0.001) {
			float brow_w = smoothstep(0.055, 0.075, y) * (1.0 - smoothstep(0.095, 0.120, y)) * (1.0 - smoothstep(0.040, 0.062, abs(x))) * smoothstep(0.055, 0.085, z);
			y += 0.0038 * brow_w * jaw_shape.z;
		}
		VERTEX = jaw_hinge.xyz + ax * x + jaw_up * y + jaw_fwd * z;
	}
	if (abs(blink_eye_l.w) + abs(blink_eye_r.w) > 0.0005) {
		vec3 ax_e = cross(blink_up, blink_fwd);
		vec3 d_l = VERTEX - blink_eye_l.xyz;
		vec3 d_r = VERTEX - blink_eye_r.xyz;
		vec3 ec = dot(d_l, d_l) < dot(d_r, d_r) ? blink_eye_l.xyz : blink_eye_r.xyz;
		vec3 pe = VERTEX - ec;
		float r2 = dot(pe, pe);
		if (r2 < 0.00062) {
			float ye = dot(pe, blink_up);
			float ze = dot(pe, blink_fwd);
			float xe = abs(dot(pe, ax_e));
			float orb_w = smoothstep(0.005, 0.010, ze) * (1.0 - smoothstep(0.012, 0.020, xe));
			if (orb_w > 0.001) {
				float up_w = smoothstep(0.0005, 0.0055, ye) * (1.0 - smoothstep(0.011, 0.018, ye));
				float lo_w = smoothstep(-0.0005, -0.0045, ye) * (1.0 - smoothstep(-0.009, -0.015, ye));
				float ang_e = orb_w * (up_w * clamp(blink_eye_l.w + blink_eye_r.w, -0.14, 0.54) - lo_w * (0.22 * blink_eye_l.w));
				if (abs(ang_e) > 0.0003) {
					float ce = cos(ang_e);
					float se = sin(ang_e);
					VERTEX = ec + ax_e * dot(pe, ax_e) + blink_up * (ye * ce - ze * se) + blink_fwd * (ye * se + ze * ce);
				}
			}
		}
	}
}

void fragment() {
	if (hidden > 0.5) {
		discard;
	}
	vec3 alb_c = vec3(1.0);
	vec3 n_ts = vec3(0.0, 0.0, 1.0);
	bool has_n = false;
	if (detail_repeat > 0.0) {
		vec2 uv = UV * detail_repeat;
		alb_c = texture(detail_tex, uv).rgb * albedo.rgb;
		n_ts = texture(detail_ntex, uv).rgb * 2.0 - 1.0;
		has_n = true;
	} else {
		alb_c = texture(tex, UV).rgb * albedo.rgb;
		if (abs(nscale) > 0.001) {
			n_ts = texture(ntex, UV).rgb * 2.0 - 1.0;
			n_ts.xy *= nscale;
			has_n = true;
		}
		float det_k = k_surface.x > 0.001 ? k_surface.x : detail_strength;
		if (detail_layer >= 0.0 && det_k > 0.001 && pattern_on < 0.5) {
			vec2 d_xy = kc_skin_detail(UV * detail_scale, detail_layer, length(VERTEX)) * det_k;
			n_ts = normalize(vec3(n_ts.xy + d_xy, max(n_ts.z, 0.2)));
			has_n = true;
		}
	}
	if (pattern_on > 0.5) {
		vec4 pm = texture(mask_tex, UV);
		float m = 0.0;
		if (kind > 0.5 && kind < 1.5) {
			m = 1.0 - smoothstep(0.6 * amount, 0.6 * amount + 0.05, pm.r);
		} else if (kind > 1.5 && kind < 2.5) {
			m = 1.0 - smoothstep(0.3 * amount, 0.3 * amount + 0.04, pm.g);
		} else if (kind > 2.5) {
			m = smoothstep(1.0 - amount - 0.04, 1.0 - amount + 0.04, pm.b);
		}
		alb_c = alb_c / max(albedo.rgb, vec3(1e-4)) * mix(mix(c1, c2, m), c3, pm.a);
	}
	vec3 N_geom = length(NORMAL) > 1e-5 ? normalize(NORMAL) : vec3(0.0, 0.0, 1.0);
	if (has_n && length(TANGENT) > 1e-4) {
		n_ts = normalize(n_ts);
		vec3 n_comb = TANGENT * n_ts.x + BINORMAL * n_ts.y + N_geom * n_ts.z;
		NORMAL = length(n_comb) > 1e-5 ? normalize(n_comb) : N_geom;
	} else if (has_n) {
		NORMAL_MAP = normalize(n_ts) * 0.5 + 0.5;
		NORMAL_MAP_DEPTH = 1.0;
	}

	if (debug_mode == 0) {
		ALBEDO = alb_c;
		ROUGHNESS = rough;
		if (detail_repeat <= 0.0 && pattern_on < 0.5 && dot(backlight_col, vec3(1.0)) > 0.001) {
			BACKLIGHT = alb_c * backlight_col;
		}
	} else {
		ALBEDO = vec3(0.0);
		ROUGHNESS = 1.0;
		SPECULAR = 0.0;
		float h_lam = 0.34 + 0.66 * (0.5 + 0.5 * dot(NORMAL, normalize(vec3(0.32, 0.74, 0.58))));
		if (debug_mode == 1) {
			EMISSION = debug_rgb * h_lam;
		} else if (debug_mode == 2) {
			vec3 wn_v = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz) * 0.5 + 0.5;
			EMISSION = pow(clamp(wn_v, vec3(0.0), vec3(1.0)), vec3(2.2));
		} else if (debug_mode == 3) {
			vec3 orm_v = vec3(1.0, clamp(rough, 0.0, 1.0), 0.0);
			EMISSION = pow(orm_v, vec3(2.2));
		} else {
			EMISSION = pow(vec3(0.06, 0.07, 0.10) * h_lam, vec3(2.2));
		}
	}
}
