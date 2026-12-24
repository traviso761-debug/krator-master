// Bark and wood buckets (material kind 'bark'; library hook 'bark': shaders/lib/bark.gdshaderinc holds the kinds' maths): vertex-coloured, textured, double-sided, Lambert. Also 'plain'
// instanced solids, where COLOR is the instance colour. Two kit kinds the export names (since 2026-10-05):
//   mode 1 'irid'  (BIO.iridBarkMat): the colour swings between two tints with the view angle, a slow shimmer
//   mode 2 'gloss' (barkMat2): the map is DATA (red: brightness over its mean; green: a mask toward a second colour),
//                  read raw, plus a sun highlight on the unmasked bark
//   mode 3 'far', pack c2-rule (rift's impostors): uv.x packs a second colour, uv.y the rule that blends to it
//   mode 4 'far', pack gloss (swlowlands' impostors): uv.x is the trunk's gloss, a sun highlight
//   mode 5 'hang' (nhighlands' bulbs and pods): swing on their threads; glow by night
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/bark.gdshaderinc"
#include "res://shaders/lib/lod.gdshaderinc"
#include "res://shaders/lib/fire.gdshaderinc"
#include "res://shaders/lib/lampglow.gdshaderinc"   // the street lamps' map at night (krator/lamp_glow.gd)
#include "res://shaders/lib/frost.gdshaderinc"
#include "res://shaders/lib/klight.gdshaderinc"   // the sun under the sky's clouds (SHADER-PARITY.md row 1)
// (1: a plant the fire cycle itself drew, the bloom: krator/fire/kburn_cycle.gd; the burn does not touch it)
instance uniform float fire_skip = 0.0;
global uniform float k_gao_on;   // 1 by default; 0 with --no-ground-ao (xanadu/xa_look.gd)

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D data_tex : filter_linear_mipmap_anisotropic, repeat_enable;   // the same map, undecoded (gloss)
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_g, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_tex = false;
uniform bool has_normal = false;
uniform bool has_rough = false;
uniform float normal_scale = 1.0;
uniform float rough_k = 1.0;
uniform float rough_lift = 0.0;
uniform vec3 crown_ao = vec3(0.0, 1.0, 0.0); // (crown foot y, crown mid y, strength; z=0 off)
uniform float leaf_cup_k = 0.0;              // >0 on lotus-trumpet stems+cups: smooths green funnels off bark rings into backlit leaf skin
uniform float dream_k = 0.0;                 // >0 on Xanadu dressed bark: mossy sward root-foot blend & soft far aerial opalescence
uniform float desat_gain = 0.0;              // >0 normalises colour library maps (gillcoral, mosaic) to greyscale luma so vertex colours tint freely
uniform float silk_back_k = 0.0;             // >0 on translucent painted-silk parasols & lantern bells: transmits warm vertex-tinted sunlight
uniform vec3 colour = vec3(1.0);
uniform vec2 uv_repeat = vec2(1.0);         // texture.repeat
uniform vec2 uv_offset = vec2(0.0);         // texture.offset (a card that shows one cell of a library sheet)
uniform bool flip_v = true;                // the texture's flipY: a canvas (true) is uploaded flipped, a DataTexture (false) is not
uniform float alpha_test = 0.0;
uniform int mode = 0;
uniform vec3 irid_a = vec3(0.78, 1.18, 0.92);
uniform vec3 irid_b = vec3(1.45, 0.82, 0.74);
uniform vec3 gloss_alt = vec3(0.22);
uniform float gloss_mean = 0.55;
uniform float gloss_gain = 0.52;
uniform float gloss_k = 0.0;
uniform vec3 emissive = vec3(0.0);
uniform vec2 night_k = vec2(0.0);           // hang: emissive intensity by day and by night
uniform float hang_a = 0.05;
uniform bool srgb_vcol = false;
// the export form's wind fields in the mesh's second UV set (core/biome aWind; krator/world_import.gd _wind): u the
// vertex's stiffness (1 a trunk, 0 a twig's tip), v its branch's phase. Off, a branch stands still, as it always has
uniform bool wind_uv2 = false;
uniform float wind_a = 0.035;                // metres a twig's tip moves in a calm breeze
uniform vec2 dist_fade = vec2(0.0);          // (fade_start, fade_end) smooth staggered distance taper (0 = off)
uniform bool beam_taper = false;             // BIO.beam centered unit cylinders pack [2*r0, L, 2*r1] in instance scale; taper circularly r0 -> r1

varying vec3 v_wp;
varying vec3 v_wn;
varying float v_lod;
varying float v_local_y;
varying float v_dist_alpha;
varying vec2 v_foot;   // (metres above the instance origin, metres from it across): lib ground AO (SHADER-PARITY.md row 5)

vec3 bark_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-6 ? v * inversesqrt(l2) : fb;
}

// Exact inverse of orthogonal scaled basis `mat3(M)` so a world-space wind displacement `push_w` lands on the exact
// world-space metre offset whether the node is an unscaled bucket or a 25 m scaled MultiMesh tree instance!
vec3 bark_world_to_local(vec3 push_w, mat4 m) {
	vec3 c0 = m[0].xyz;
	vec3 c1 = m[1].xyz;
	vec3 c2 = m[2].xyz;
	return vec3(
		dot(push_w, c0) / max(dot(c0, c0), 1e-6),
		dot(push_w, c1) / max(dot(c1, c1), 1e-6),
		dot(push_w, c2) / max(dot(c2, c2), 1e-6)
	);
}

void vertex() {
	v_local_y = VERTEX.y;
	if (beam_taper) {
		float bsx = max(length(MODEL_MATRIX[0].xyz), 1e-4);
		float bsz = max(length(MODEL_MATRIX[2].xyz), 1e-4);
		float bt = clamp(VERTEX.y + 0.5, 0.0, 1.0);
		float b_diam = mix(bsx, bsz, bt);
		VERTEX.x *= b_diam / bsx;
		VERTEX.z *= b_diam / bsz;
	}
	v_dist_alpha = 1.0;
	vec3 origin0 = MODEL_MATRIX[3].xyz;
	if (dist_fade.y > 0.0) {
		float h_inst = fract(sin(dot(origin0, vec3(12.9898, 4.1414, 78.233))) * 43758.5453);
		float stag = (h_inst - 0.5) * 48.0;
		float cd = distance(origin0, CAMERA_POSITION_WORLD);
		float df = 1.0 - smoothstep(dist_fade.x + stag * 0.6, dist_fade.y + stag, cd);
		v_dist_alpha = df;
		VERTEX *= mix(0.28, 1.0, df);
	}
	if (mode == 5) {   // 50-biome-nhighlands-species.js: the bulbs sway on their threads (local, before the instance matrix)
		VERTEX = bark_hang(VERTEX, origin0, atm_time, hang_a);
	}
	if (wind_uv2) {
		vec2 k_w = atm_wind_at(origin0.xz);   // the gusts, the same as foliage.gdshader's (coupled crowns)
		// Coupled 1:1 with foliage.gdshader (`coupled_tree = true`) so tree limbs and foliage crowns sway as one connected unit!
		vec3 origin = origin0;
		float root_ph = dot(origin, vec3(0.131, 0.073, 0.117));
		float on = step(1e-4, length(k_w));
		float wk = mix(1.0, max(0.3, length(k_w)), on);
		vec3 push = vec3(0.0);
		if (UV2.y < -0.5) {
			float h_u = clamp(v_local_y, 0.0, 1.0);
			float wg = smoothstep(0.14, 0.72, h_u) * (0.35 + 0.65 * h_u);
			float sc = length(MODEL_MATRIX[0].xyz);
			vec3 lean = on * vec3(k_w.x, 0.0, k_w.y) * (0.9 + 0.6 * sin(atm_time * 0.45 + root_ph * 2.1));
			vec3 carrier = vec3(
				sin(atm_time * 0.9 + root_ph),
				0.14 * sin(atm_time * 1.6 + root_ph * 0.6),
				cos(atm_time * 0.7 + root_ph * 1.3)
			) * wk + lean;
			push = wg * sc * carrier * wind_a;
		} else {
			float give = (1.0 - clamp(UV2.x, 0.0, 1.0));
			give *= give;
			float ph = root_ph + UV2.y * 1.25;
			vec2 dir = length(k_w) > 1e-3 ? normalize(k_w) : vec2(0.85, 0.35);
			float s = sin(atm_time * 0.9 + ph) + 0.22 * sin(atm_time * 2.1 + ph * 1.7);
			push = vec3(dir.x, 0.0, dir.y) * (wind_a * give * wk * (0.30 * (wk - 1.0) + s * 0.65));
		}
		VERTEX += bark_world_to_local(push, MODEL_MATRIX);
	}
	v_lod = klod(origin0, CAMERA_POSITION_WORLD, INSTANCE_ID);
	if (v_lod > 1.5 || v_dist_alpha <= 0.002) {
		VERTEX = vec3(0.0);   // past its range: every vertex at the origin, nothing rasterized (lib/lod.gdshaderinc)
	}
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = bark_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
	v_foot = vec2(v_wp.y - origin0.y, length(v_wp.xz - origin0.xz));
}

void fragment() {
	if (IN_SHADOW_PASS) {
		if (klod_drop(v_lod, FRAGCOORD.xy)) {
			discard;
		}
		if (v_dist_alpha < 0.999 && klod_drop(1.0 - v_dist_alpha, FRAGCOORD.xy)) {
			discard;
		}
		if (alpha_test > 0.0 && has_tex) {
			vec2 tuv_s = UV * uv_repeat + uv_offset;
			vec2 uv_s = vec2(tuv_s.x, flip_v ? 1.0 - tuv_s.y : tuv_s.y);
			ALPHA = texture(albedo_tex, uv_s).a;
			ALPHA_SCISSOR_THRESHOLD = alpha_test;
		}
	} else {
	vec2 tuv = UV * uv_repeat + uv_offset;   // three's uv transform (repeat, then offset), then its flipY
	vec2 uv = vec2(tuv.x, flip_v ? 1.0 - tuv.y : tuv.y);
	vec4 tx = has_tex ? texture(albedo_tex, uv) : vec4(1.0);
	vec3 tx_lin = k_tex(max(tx.rgb, vec3(0.0)));
	float luma = dot(tx_lin, vec3(0.2126, 0.7152, 0.0722));
	if (desat_gain > 0.0) {
		luma = clamp(luma * desat_gain, 0.0, 1.35);
		tx_lin = vec3(luma);
	}
	// GLSL ES 3.00: evaluate derivatives in uniform control flow BEFORE klod_drop's discard
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	vec2 dx_uv = dFdx(uv);
	vec2 dy_uv = dFdy(uv);
	float dlx = dFdx(luma);
	float dly = dFdy(luma);
	if (klod_drop(v_lod, FRAGCOORD.xy)) {
		discard;
	}
	if (v_dist_alpha < 0.999 && klod_drop(1.0 - v_dist_alpha, FRAGCOORD.xy)) {
		discard;
	}
	vec3 col_raw = max(COLOR.rgb, vec3(0.0));
	vec3 vcol = srgb_vcol ? k_s2l(col_raw) : col_raw;
	float leaf_t = 0.0;
	if (leaf_cup_k > 0.0) {
		leaf_t = clamp(smoothstep(0.06, 0.34, (vcol.g - vcol.r) / max(vcol.g, 0.02)) * leaf_cup_k, 0.0, 1.0);
	}
	vec3 surf_lin = tx_lin * colour;
	if (leaf_t > 0.001) {
		// Smooth botanical leaf-pad skin on the lotus trumpet's flaring funnel & bowl (matches BARKMEAN[4] = 0.2273 linear)
		float vein = 1.0 + 0.055 * sin(tuv.x * 18.849556);
		surf_lin = mix(surf_lin, vec3(0.224, 0.236, 0.212) * vein, leaf_t);
		luma = mix(luma, 0.232 * vein, leaf_t);
	}
	vec3 c = surf_lin * vcol;
	vec3 to_cam = CAMERA_POSITION_WORLD - v_wp;
	float depth = length(to_cam);
	vec3 V = depth > 1e-4 ? (to_cam / depth) : vec3(0.0, 0.0, 1.0);
	bool is_impostor = (mode == 3 || mode == 4);
	// Guard interpolated v_wn against zero-crossings across thin cylindrical twigs & simplified LOD meshes (prevents NaN glow blooms!)
	vec3 wn_safe = bark_safe_n(v_wn, vec3(0.0, 1.0, 0.0));
	vec3 sdir_safe = bark_safe_n(atm_sun_dir, vec3(0.0, 1.0, 0.0));
	float pbr_fade = (!is_impostor && mode != 5) ? (1.0 - smoothstep(22.0, 50.0, depth)) : 0.0;
	vec3 N = wn_safe;
	if (has_normal && pbr_fade > 0.001) {
		float n_str = normal_scale * pbr_fade * (1.0 - 0.85 * leaf_t);
		vec2 n_xy = (textureGrad(normal_tex, uv, dx_uv, dy_uv).rg * 2.0 - 1.0) * n_str;
		vec3 n_ts = normalize(vec3(n_xy, sqrt(max(0.0, 1.0 - min(dot(n_xy, n_xy), 1.0)))));
		vec3 q1perp = cross(dpdy, wn_safe);
		vec3 q0perp = cross(wn_safe, dpdx);
		vec3 T_ws = q1perp * dx_uv.x + q0perp * dy_uv.x;
		vec3 B_ws = q1perp * dx_uv.y + q0perp * dy_uv.y;
		float det_uv = max(dot(T_ws, T_ws), dot(B_ws, B_ws));
		if (det_uv > 1e-10) {
			float sc_uv = sign(dot(cross(dpdx, dpdy), wn_safe)) * inversesqrt(det_uv);
			N = bark_safe_n(T_ws * (n_ts.x * sc_uv) - B_ws * (n_ts.y * sc_uv) + wn_safe * n_ts.z, wn_safe);
		}
	} else {
		N = bark_safe_n(bark_furrow_normal(wn_safe, dpdx, dpdy, dlx, dly, depth, has_tex && !is_impostor && mode != 5 && leaf_t < 0.5), wn_safe);
	}
	vec3 bar = bark_ao_rough(luma, v_local_y, is_impostor || mode == 5);
	if (has_rough && pbr_fade > 0.001) {
		float r_map = clamp(textureGrad(rough_tex, uv, dx_uv, dy_uv).g * rough_k + rough_lift, 0.54, 1.0);
		bar.y = mix(bar.y, r_map, pbr_fade);
	}
	if (leaf_t > 0.001) {
		bar.y = mix(bar.y, 0.72, leaf_t * 0.85);
	}
	if (crown_ao.z > 0.0 && !is_impostor && mode != 5) {
		float cao_t = smoothstep(crown_ao.x, max(crown_ao.y, crown_ao.x + 0.5), v_local_y);
		bar.x *= 1.0 - crown_ao.z * cao_t;
		bar.z *= 1.0 - (crown_ao.z * 0.36) * cao_t;
	}
	if (dream_k > 0.0 && !is_impostor && mode != 5) {
		float moss_foot = (1.0 - smoothstep(0.04, 0.68, max(v_local_y, 0.0))) * (1.0 - smoothstep(35.0, 90.0, depth)) * dream_k * (1.0 - leaf_t);
		if (moss_foot > 0.001) {
			float moss_n = clamp(0.55 + 0.45 * wn_safe.y, 0.0, 1.0);
			c = mix(c, vec3(0.075, 0.135, 0.038) * (0.75 + 0.55 * luma), moss_foot * 0.50 * moss_n);
			bar.y = mix(bar.y, 0.88, moss_foot * 0.50);
		}
	}
	// BIO._groundHook: the lowest 0.35 m of a trunk darkens to 0.72, a contact shade where the shadow map is coarse.
	// The instance origin is the foot; a merged bucket's origin is not, so only within 3 m of it across
	if (k_gao_on > 0.5 && !is_impostor && mode != 5 && v_foot.x > -0.25 && v_foot.y < 3.0) {
		c *= mix(0.72, 1.0, smoothstep(0.0, 0.35, v_foot.x));
	}
	vec3 em_out = vec3(0.0);
	if (mode == 1) {
		c *= bark_irid(N, V, v_wp, atm_time, irid_a, irid_b);
	} else if (mode == 2) {
		vec4 d = has_tex ? texture(data_tex, uv) : vec4(gloss_mean, 0.0, 0.0, 1.0);
		float bl = d.r / max(gloss_mean, 1e-4);
		float bm = d.g;
		c = colour * mix(vcol, gloss_alt, bm) * bl * gloss_gain;
		bar.y = mix(0.46, 0.84, bm);
		vec3 nf = dot(N, V) < 0.0 ? -N : N;
		vec3 hv = bark_safe_n(sdir_safe + V, nf);
		float bspec = pow(max(dot(nf, hv), 0.0), 26.0) * step(0.0, dot(nf, sdir_safe));
		em_out = gloss_k * bspec * vec3(1.0, 0.93, 0.8) * (1.0 - bm * 0.8) * bl * max(atm_light, 0.0);
	} else if (mode == 3 && UV.y > 0.5) {   // RIFT.farMat
		c = mix(c, bark_c2_unpack(UV.x), bark_far_k(N, V, sdir_safe, v_wp, atm_time, UV.y));
	} else if (mode == 4 && UV.x > 0.0) {   // SWLOW.farMat
		vec3 nf4 = dot(N, V) < 0.0 ? -N : N;
		vec3 hv4 = bark_safe_n(sdir_safe + V, nf4);
		float bspec4 = pow(max(dot(nf4, hv4), 0.0), 26.0) * step(0.0, dot(nf4, sdir_safe));
		em_out = UV.x * bspec4 * vec3(1.0, 0.93, 0.8) * max(atm_light, 0.0);
	} else if (mode == 5) {
		em_out = emissive * mix(night_k.x, night_k.y, atm_night);
	}
	// a live fire and its burn-regrowth cycle (lib/fire.gdshaderinc; off while fire_on is 0)
	if (fire_skip < 0.5) {
		c = fire_wood(v_wp, c);
		em_out += fire_wood_glow(v_wp);
	}
	em_out += lamp_glow(v_wp, vec3(0.0, 0.3, 0.0), max(c, vec3(0.0)));
	EMISSION = clamp(em_out, vec3(0.0), vec3(16.0));
	c = clamp(c * bar.z, vec3(0.0), vec3(8.0));
	if (dream_k > 0.0) {
		float day_b = clamp(sdir_safe.y * 2.4, 0.0, 1.0);
		float air_b = smoothstep(100.0, 1280.0, depth) * dream_k * day_b;
		if (air_b > 0.001) {
			float sun_fb = smoothstep(-0.25, 0.85, dot(-V, sdir_safe));
			vec3 haze_b = mix(vec3(0.18, 0.27, 0.40), vec3(0.40, 0.34, 0.27), sun_fb * 0.65) * day_b;
			c = mix(c, haze_b, air_b * 0.14);
		}
	}
	c = mix(c, FROST_C, frost_k(FRONT_FACING ? N : -N, v_wp));
	ALBEDO = k_albedo(c);
	NORMAL = bark_safe_n((VIEW_MATRIX * vec4(FRONT_FACING ? N : -N, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(bar.y, 0.48, 1.0);
	SPECULAR = is_impostor ? 0.10 : mix(0.16, 0.14, leaf_t);
	AO = clamp(bar.x, 0.1, 1.0);
	AO_LIGHT_AFFECT = is_impostor ? 0.0 : 0.54;
	// snow above the ground's snow line on the limbs' upper faces and the far crowns (lib/ksnow)
	ALBEDO = mix(ALBEDO, KSNOW_COLOR, ksnow(v_wp, N.y, leaf_t > 0.001 ? 0.6 : 0.85));
	k_specular = SPECULAR;
	k_sun_shade = klight_sun(v_wp);
	if (leaf_t > 0.001) {
		vec3 nf_cup = FRONT_FACING ? N : -N;
		float cup_gate = clamp(-dot(nf_cup, sdir_safe) * 0.65 + 0.35 * (1.0 - abs(dot(nf_cup, sdir_safe))), 0.0, 1.0);
		BACKLIGHT = clamp(c, vec3(0.02), vec3(1.4)) * vec3(0.55, 0.88, 0.22) * (0.48 * leaf_t * cup_gate);
	} else if (silk_back_k > 0.001) {
		vec3 nf_silk = FRONT_FACING ? N : -N;
		float silk_gate = clamp(-dot(nf_silk, sdir_safe) * 0.62 + 0.38 * (1.0 - abs(dot(nf_silk, sdir_safe))), 0.0, 1.0);
		BACKLIGHT = clamp(c, vec3(0.02), vec3(1.8)) * vec3(1.18, 0.96, 0.82) * (silk_back_k * silk_gate);
	}
	if (alpha_test > 0.0) {
		ALPHA = tx.a;
		ALPHA_SCISSOR_THRESHOLD = alpha_test;
	}
	}
}

// the engine's light written out (lib/klight), so the sun alone takes the clouds' shade (three: BIO.cloudShade)
void light() {
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
}
