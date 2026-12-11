shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Clivobredos ("The Cliff Lungs") Live Breath-Coupled Colonial Flue & Guild Epibiont Shader
// (`godot/shaders/clivobredos_lung.gdshader`).
//
// STRICT CANON INVARIANT (owner rule, 2026-11-02): NOTHING GLOWS. Zero EMISSION writes anywhere.
//
// Driven live each frame by `CbRegionLook` from `BreathStates.lung_engines(t_days, W)`:
//   breath_mode == 0 : `lring` & `lbore` travelling condensation sheen (`SHEEN_W = 0.30`) climbing foot -> mouth
//                      as `u_latent_s` overtakes per-segment `lag` (`INSTANCE_CUSTOM.r + default_lag`).
//                      Adds +1.2% radial turgor bulge and shifts matte chitin (`0.78`) to damp condensate film (`0.46`).
//   breath_mode == 1 : `ljoint` sphincter constriction (`bulge_amp = -0.16`) & `ventvalve` relief bulge (`+0.14`)
//                      driven by `u_slack` (`1 - smoothstep(0.05, 0.25, abs(b))`) when draught stalls at dusk/dawn.
//   breath_mode == 2 : `lfringe` inward bell-draw streamers, `mistfunnel`, `sporesail` & `borepleat` draw flex
//                      driven by `u_draw` (`clamp(b, 0.0, 1.0)`).
//   breath_mode == 3 : `lfringeout` outward cold-breath bell streamers & `coldcup` winter cold-breath trap unfurling
//                      driven by `u_cold` (`clamp(-b / 0.20, 0.0, 1.0)` on clear winter nights).

#include "res://shaders/kcolour.gdshaderinc"

uniform int breath_mode = 0;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform bool has_albedo_tex = true;
uniform bool has_normal_tex = true;
uniform bool has_rough_tex = true;

uniform vec3 base_tint = vec3(1.0, 1.0, 1.0); // linear multiplier
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform float normal_scale = 0.95;
uniform float dry_roughness = 0.78;
uniform float wet_roughness = 0.46;
uniform float specular_val = 0.14;
uniform float tex_mix = 0.58; // mixes 1K organic micro-grain luminance over pressure-band vertex/instance colour

// Live breath uniforms updated from `BreathStates.lung_engines(t, W)`
uniform float u_breath = 0.85;    // -0.20 .. +1.00
uniform float u_latent_s = 0.82;  // 0.00 .. 1.15 travelling condensation front
uniform float u_draw = 0.85;      // clamp(b, 0, 1)
uniform float u_cold = 0.0;       // clamp(-b / 0.2, 0, 1)
uniform float u_slack = 0.0;      // 1 - smoothstep(0.05, 0.25, abs(b))

uniform float default_lag = 0.0;
uniform float sheen_width = 0.30;
uniform float bulge_amp = 0.012;
uniform float bend_amp = 0.55;
uniform bool hanging_fringe = false; // true when mesh hangs from y=0 down to y=-1 (`lfringe` / `lfringeout`)
uniform bool radial_unfurl = false;  // true on `coldcup` winter cold-breath rosettes
uniform vec3 local_bend_dir = vec3(0.0, 0.0, 1.0);

varying float v_sheen;
varying vec4 v_col;

float cbl_sheen_band(float s, float lag, float w) {
	float d = s - lag;
	return smoothstep(0.0, w * 0.25, d) * (1.0 - smoothstep(w * 0.50, w, d));
}

void vertex() {
	v_col = COLOR;
	v_sheen = 0.0;

	float lag = clamp(INSTANCE_CUSTOM.r + default_lag, 0.0, 0.95);
	bool has_cust_dir = dot(INSTANCE_CUSTOM.gba, INSTANCE_CUSTOM.gba) > 1e-4;
	vec3 bdir = has_cust_dir ? (INSTANCE_CUSTOM.gba * 2.0 - 1.0) : local_bend_dir;
	float bl2 = dot(bdir, bdir);
	bdir = bl2 > 1e-6 ? bdir * inversesqrt(bl2) : vec3(0.0, 0.0, 1.0);

	if (breath_mode == 0) {
		// Travelling condensation wave + steady draw dampness along lower/mid rings
		float band_k = cbl_sheen_band(u_latent_s, lag, max(sheen_width, 0.08));
		float steady_k = 0.35 * u_draw * (1.0 - lag * 0.55);
		v_sheen = clamp(band_k + steady_k, 0.0, 1.0);
		VERTEX.xz *= 1.0 + bulge_amp * band_k;
	} else if (breath_mode == 1) {
		// Sphincter constriction (`ljoint`, bulge_amp < 0) or relief-flap swell (`ventvalve`, bulge_amp > 0)
		float prof = sin(clamp(UV.y, 0.0, 1.0) * 3.14159265);
		float k = u_slack * (0.45 + 0.55 * prof);
		VERTEX.xz *= max(0.35, 1.0 + bulge_amp * k);
		v_sheen = 0.25 * u_draw;
	} else if (breath_mode == 2) {
		// Inward bell-draw fringe / draft-horn / plume-vane flex on `u_draw`
		float h_w = hanging_fringe ? clamp(-VERTEX.y, 0.0, 1.2) : smoothstep(0.04, 0.88, VERTEX.y);
		float bend_k = h_w * h_w * bend_amp * u_draw;
		VERTEX += bdir * bend_k;
		v_sheen = 0.30 * u_draw;
	} else if (breath_mode == 3) {
		// Outward winter cold-breath fringe OR `coldcup` winter frost-rosette unfurling on `u_cold`
		if (radial_unfurl) {
			float h_w = smoothstep(0.05, 0.82, VERTEX.y);
			vec2 r_xz = VERTEX.xz;
			float rl = length(r_xz);
			if (rl > 1e-4) {
				// At noon (`u_cold == 0`) petals stay tightly furled inward; on winter cold-breath (`u_cold == 1`) they flare open!
				float open_k = mix(-0.34, 0.42, u_cold) * h_w;
				VERTEX.xz += (r_xz / rl) * (open_k * bend_amp);
				VERTEX.y -= 0.14 * u_cold * h_w * bend_amp;
			}
		} else {
			float h_w = hanging_fringe ? clamp(-VERTEX.y, 0.0, 1.2) : smoothstep(0.04, 0.88, VERTEX.y);
			float bend_k = h_w * h_w * bend_amp * u_cold;
			VERTEX += bdir * bend_k;
		}
		v_sheen = 0.35 * u_cold;
	}
}

void fragment() {
	vec2 uv = UV * uv_scale;
	vec3 tex_lin = vec3(1.0);
	if (has_albedo_tex) {
		vec3 s = k_tex(max(texture(albedo_tex, uv).rgb, vec3(0.0)));
		// Normalize average luminance around 1.0 so the 12 canonical pressure bands (`violet -> teal -> sage -> ochre -> rust -> bone`) read true!
		float lum = dot(s, vec3(0.299, 0.587, 0.114));
		vec3 grain = clamp(mix(vec3(1.0), s / max(0.34, lum * 0.65 + 0.22), tex_mix), vec3(0.42), vec3(1.48));
		tex_lin = grain;
	}

	vec3 col_lin = v_col.rgb * base_tint * tex_lin;
	// Travelling condensate film slightly deepens chitin value without any plastic gloss or glow
	col_lin *= mix(1.0, 0.78, v_sheen);

	ALBEDO = k_albedo(clamp(col_lin, vec3(0.0), vec3(1.6)));

	if (has_normal_tex) {
		NORMAL_MAP = texture(normal_tex, uv).rgb;
		NORMAL_MAP_DEPTH = normal_scale;
	}
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}

	float r_map = has_rough_tex ? texture(rough_tex, uv).r : 0.82;
	float r_dry = clamp(mix(dry_roughness, dry_roughness * (0.78 + 0.34 * r_map), 0.55), 0.56, 0.96);
	float r_wet = clamp(wet_roughness, 0.42, 0.88);
	ROUGHNESS = mix(r_dry, r_wet, v_sheen);
	METALLIC = 0.0;
	SPECULAR = mix(specular_val, min(specular_val + 0.05, 0.20), v_sheen);
}
