// The eyes of a MakeHuman figure (kchar_figure.gd): make_mpfb.py greys the irises and stores their mask in the
// texture's alpha; the eye colour (linear, gain folded in) multiplies in by that mask, so the whites stay white.
// The twin of irisTint() in core/charactermodels/src/50-figure.js. The gaze (kchar_figure.gd _look, _gaze): each
// eyeball turned by `gaze` about its own centre (eye_l, eye_r: the left one on +eye_ax's side), all in the skeleton's
// space as the head has carried them (VERTEX arrives skinned); identity leaves the eyes as the head has them.
shader_type spatial;

uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec3 tint = vec3(1.0);
uniform vec3 sclera_tint = vec3(1.0);
uniform float nictitating = 0.0;
uniform mat3 gaze = mat3(1.0);
uniform vec3 eye_l = vec3(0.0);
uniform vec3 eye_r = vec3(0.0);
uniform vec3 eye_ax = vec3(1.0, 0.0, 0.0);
uniform vec3 eye_up = vec3(0.0, 1.0, 0.0);
uniform float eye_blink = 0.0;
uniform vec3 lid_tint = vec3(0.35, 0.24, 0.18);

varying vec2 v_nict_coord;

void vertex() {
	vec3 span = eye_l - eye_r;
	bool has_3d = dot(span, span) > 1e-6;
	vec3 ax = normalize(eye_ax);
	bool is_l = has_3d ? (dot(VERTEX - 0.5 * (eye_l + eye_r), ax) > 0.0) : (UV.x > UV.y);
	vec3 c = is_l ? eye_l : eye_r;
	if (has_3d) {
		vec3 rel = VERTEX - c;
		vec3 dir = rel / max(length(rel), 1e-4);
		float med_cos = dot(dir, is_l ? -ax : ax);
		float u_med = clamp((0.68 - med_cos) / 1.36, 0.0, 1.0);
		float v_orb = clamp(dot(dir, normalize(eye_up)) / 0.55, -1.2, 1.2);
		v_nict_coord = vec2(u_med, v_orb);
	} else {
		float u_uv = clamp((UV.x - (is_l ? 0.461 : 0.052)) / 0.485, 0.0, 1.0);
		float v_uv = clamp((UV.y - (is_l ? 0.250 : 0.650)) / 0.240, -1.2, 1.2);
		v_nict_coord = vec2(u_uv, v_uv);
	}
	VERTEX = gaze * (VERTEX - c) + c;
	NORMAL = gaze * NORMAL;
}

void fragment() {
	vec4 t = texture(tex, UV);
	vec3 eye_col = t.rgb * mix(sclera_tint, tint, t.a);
	float rough_out = 0.35;
	if (nictitating > 0.0) {
		float n_clamped = clamp(nictitating, 0.0, 1.0);
		float lead_u = n_clamped * 0.62 + 0.065 * v_nict_coord.y * v_nict_coord.y * smoothstep(0.0, 0.25, n_clamped);
		float dist_edge = lead_u - v_nict_coord.x;
		float mem_mask = smoothstep(-0.014, 0.018, dist_edge);
		float rim_band = exp(-pow(dist_edge / 0.024, 2.0)) * step(-0.018, dist_edge);
		float fres = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.2);
		vec3 nict_body = mix(sclera_tint * 1.45 + vec3(0.045, 0.032, 0.070), vec3(0.42, 0.34, 0.52), 0.32 + 0.30 * fres);
		vec3 nict_rim = vec3(0.56, 0.44, 0.66) + 0.20 * fres;
		float mem_opacity = clamp(0.32 + 0.48 * rim_band + 0.08 * (1.0 - clamp(v_nict_coord.x / max(lead_u, 0.05), 0.0, 1.0)), 0.0, 0.80);
		eye_col = mix(eye_col, mix(nict_body, nict_rim, 0.72 * rim_band), mem_mask * mem_opacity);
		rough_out = 0.09;
	}
	if (eye_blink > 0.001) {
		float hx = (v_nict_coord.x - 0.5) * 0.9;
		float vy = v_nict_coord.y * 0.55;
		float arch = 0.08 * (1.0 - min(1.0, hx * hx * 3.5));
		float top_e = mix(0.52, -0.18, eye_blink) + arch * (1.0 - eye_blink);
		float bot_e = mix(-0.50, -0.18, eye_blink);
		float lid_m = max(smoothstep(top_e - 0.035, top_e + 0.025, vy), smoothstep(bot_e + 0.035, bot_e - 0.025, vy));
		if (lid_m > 0.001) {
			float lash = exp(-pow((vy - top_e) / 0.032, 2.0));
			vec3 lid_c = lid_tint * (0.78 + 0.22 * smoothstep(-0.2, 0.35, vy)) * (1.0 - 0.58 * lash);
			eye_col = mix(eye_col, lid_c, lid_m);
			rough_out = mix(rough_out, 0.72, lid_m);
		}
	}
	ALBEDO = eye_col;
	ROUGHNESS = rough_out;
}
