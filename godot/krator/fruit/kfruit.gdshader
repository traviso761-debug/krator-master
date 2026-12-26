// GODOT-NATIVE TREE FRUIT AND HANGING PODS SHADER (krator/fruit/kfruit.gdshader, 2026-12-20).
// Paired with krator/fruit/kfruit.gd for both KLPLANT trees and biome-kit instanced fruit items:
//   - Vertex encoding:
//       COLOR.rgb   linear target ripe colour (or MultiMesh INSTANCE_COLOR * white-modulated template vertex colour)
//       COLOR.a     ambient occlusion / crevice shade (0..1; also packed into floor(CUSTOM0.w)/250 on kit MultiMeshes)
//       UV          (u round 0..1, v top-to-tip 0..1) for form normal maps, papery husk albedo/veins & inner-berry mask
//       UV2.x       ripeness in [0..1] on fruit skin; < 0 on woody stalk (-1.0) and calyx/cap (-0.5)
//       UV2.y       thin-skin backlight transmittance in [0..1] (0.92 papery lanterns, 0.55 berries, -0.5 inner lantern core)
//       CUSTOM0.xyz stalk attach point in mesh-local space (32-bit float pivot for rigid pendulum swing & tree-wind coupling)
//       CUSTOM0.w   per-fruit deterministic phase in fract(CUSTOM0.w), optional integer AO*250 in floor(CUSTOM0.w)
//   - Coupled 1:1 at CUSTOM0.xyz to realistic_tree.gdshader's large-scale wind and per-instance random scale when
//     follow_tree = true, so stalks stay welded inside moving KLPLANT branches even in gale wind.
//   - Supports KratorWorld / KratorCells per-row chunk LOD culling (lib/lod.gdshaderinc), live burn cycle (lib/fire.gdshaderinc),
//     bioluminescent night glow (nhighlands hang bulbs/pods), and frost on upward faces (lib/frost.gdshaderinc).
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/lib/lod.gdshaderinc"
#include "res://shaders/lib/fire.gdshaderinc"
#include "res://shaders/lib/frost.gdshaderinc"
instance uniform float fire_skip = 0.0;

group_uniforms fruit_surface;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_albedo = false;
uniform bool has_tex = false;
uniform vec3 albedo_mean = vec3(0.6784, 0.6589, 0.6165);
uniform vec2 albedo_tile = vec2(2.0, 1.5);
uniform float albedo_contrast : hint_range(0.0, 3.5, 0.05) = 2.15;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool has_normal = false;
uniform float normal_depth : hint_range(0.0, 2.5, 0.01) = 0.85;
uniform vec2 normal_tile = vec2(1.0, 1.0);
uniform sampler2D detail_normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool has_detail_normal = false;
uniform float detail_normal_depth : hint_range(0.0, 2.0, 0.01) = 0.65;
uniform vec2 detail_normal_tile = vec2(2.0, 1.5);
uniform vec3 material_colour = vec3(1.0);
uniform bool instanced_item = false;
uniform float skin_gloss : hint_range(0.0, 1.0, 0.01) = 0.45;
uniform float unripe_roughness : hint_range(0.5, 1.0, 0.01) = 0.82;
uniform float bloom_strength : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform vec3 bloom_color : source_color = vec3(0.76, 0.80, 0.88);
uniform vec3 unripe_color : source_color = vec3(0.24, 0.42, 0.10);
uniform float ripen_amount : hint_range(0.0, 1.0, 0.01) = 0.45;
uniform float ripen_tree_spread : hint_range(0.0, 0.8, 0.01) = 0.28;
uniform float backlight_exposure : hint_range(0.0, 3.0, 0.01) = 1.35;
uniform float lantern_core_k : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float ambient_k : hint_range(0.1, 1.0, 0.01) = 0.65;
uniform vec3 emissive = vec3(0.0);
uniform vec2 night_k = vec2(0.0);

group_uniforms wind_and_lod;
uniform bool follow_tree = true;
uniform bool use_atm_time = true;
uniform float tree_wind_power = 0.12;
uniform float large_wind_power = 1.0;
uniform float wind_speed = 1.0;
uniform float wind_scale = 1.0;
uniform float random_scale_power = 0.16;
uniform float pendulum_amp : hint_range(0.0, 0.5, 0.005) = 0.085;
uniform float pendulum_freq : hint_range(0.5, 5.0, 0.05) = 2.15;
// Per-instance distance window (metres from camera to MODEL_MATRIX[3]): y <= 0 disables culling.
uniform vec2 dist_range = vec2(0.0, 0.0);

varying vec3 v_col;
varying float v_ao;
varying float v_ripe;
varying float v_part;
varying float v_thin;
varying vec3 v_wp;
varying float v_fk;
varying float v_lod;
varying float v_vein_occ;

// Matches realistic_tree.gdshader's KRATOR 1 decimetre integer hash so per-instance scale and wind phase match 1:1.
float kfruit_rand(vec2 p) {
	uvec2 q = uvec2(floor(p * 10.0) + 8388608.0);
	uint h = (q.x * 2654435761u) ^ (q.y * 2246822507u);
	h = h ^ (h >> 16u);
	h = h * 3266489909u;
	h = h ^ (h >> 13u);
	return float(h & 16777215u) / 16777216.0;
}

vec3 kfruit_rodrigues(vec3 v, vec3 ax, float s, float c) {
	return v * c + cross(ax, v) * s + ax * (dot(ax, v) * (1.0 - c));
}

void vertex() {
	vec3 inst = MODEL_MATRIX[3].xyz;
	v_lod = klod(inst, CAMERA_POSITION_WORLD, INSTANCE_ID);
	bool culled = v_lod > 1.5;
	if (!culled && dist_range.y > 0.0) {
		float cd = distance(inst, CAMERA_POSITION_WORLD);
		if (cd < dist_range.x || cd >= dist_range.y) {
			culled = true;
		}
	}
	if (culled) {
		VERTEX = vec3(0.0);
	} else {
		float t = use_atm_time ? atm_time : TIME;
		vec3 pivot = CUSTOM0.xyz;
		vec3 arm = VERTEX - pivot;
		float cw = CUSTOM0.w;
		float fruit_seed = fract(cw);

		mat3 m3 = mat3(MODEL_MATRIX);
		vec3 ax_sc = vec3(max(length(m3[0]), 1e-4), max(length(m3[1]), 1e-4), max(length(m3[2]), 1e-4));
		float m_sc2 = max(dot(m3[0], m3[0]), 1e-6);
		float won = step(1e-4, length(atm_wind));
		float wk = mix(1.0, max(0.3, length(atm_wind)), won);

		// 1. Follow the host KLPLANT branch at the stalk's attach point (exact realistic_tree.gdshader large wind + scale).
		float inst_scale = 1.0;
		vec3 pivot_p = pivot;
		if (follow_tree) {
			vec3 wl_tree = transpose(m3) * vec3(atm_wind.x, 0.0, atm_wind.y) / m_sc2;
			vec2 wind_pos = inst.xz * 0.1 * wind_scale + t * 0.4 * wind_speed;
			float lean_ph = kfruit_rand(inst.xz + 7.0) * TAU;
			vec2 lean = won * wl_tree.xz * 1.6 * (0.9 + 0.6 * sin(t * 0.45 + lean_ph));
			pivot_p.xz += ((sin(wind_pos) * 1.5 + sin(wind_pos * 2.0357) + sin(wind_pos * 4.13565) * 0.5) * wk + lean)
				* pow(max(pivot.y, 0.0) * 0.02, 2.0) * tree_wind_power * large_wind_power;
			float rf = kfruit_rand(inst.xz);
			inst_scale = (rf - 0.5) * random_scale_power + 1.0;
		}

		// 2. Rigid 3D pendulum rotation of the hanging fruit about its stalk attach point (in isotropic metric metres so
		// non-uniformly scaled kit MultiMesh instances swing rigidly without shearing).
		vec2 w_gust = won > 0.5 ? atm_wind_at(inst.xz) : vec2(0.32, 0.14);
		mat3 m_rot = mat3(m3[0] / ax_sc.x, m3[1] / ax_sc.y, m3[2] / ax_sc.z);
		vec3 w_loc = transpose(m_rot) * vec3(w_gust.x, 0.0, w_gust.y);
		float ph = fruit_seed * TAU + dot(pivot, vec3(7.13, 3.71, 5.39)) + kfruit_rand(inst.xz + vec2(inst.y * 1.7, 3.0)) * TAU;
		float osc1 = sin(t * pendulum_freq + ph) + 0.34 * sin(t * (pendulum_freq * 1.73) + ph * 1.37);
		float osc2 = cos(t * (pendulum_freq * 0.83) + ph * 1.19) * 0.42;
		vec2 w_dir = length(w_loc.xz) > 1e-4 ? normalize(w_loc.xz) : vec2(0.88, 0.47);
		vec2 w_perp = vec2(-w_dir.y, w_dir.x);
		float w_mag = clamp(length(w_gust), 0.25, 4.5);
		float steady = won * clamp(length(w_loc.xz) * 0.55, 0.0, 1.8) * pendulum_amp;
		float swing = osc1 * pendulum_amp * (0.45 + 0.45 * w_mag);
		float cross_swing = osc2 * pendulum_amp * (0.25 + 0.25 * w_mag);
		vec2 tilt = w_dir * (steady + swing) + w_perp * cross_swing;
		vec3 arm_m = arm * ax_sc;
		float flex = smoothstep(0.0, 0.018, length(arm_m));
		tilt *= flex;
		float th = clamp(length(tilt), 0.0, 0.44);
		if (th > 1e-5) {
			vec3 ax = normalize(vec3(-tilt.y, 0.0, tilt.x));
			float s = sin(th);
			float c = cos(th);
			arm = kfruit_rodrigues(arm_m, ax, s, c) / ax_sc;
			NORMAL = normalize(kfruit_rodrigues(NORMAL * ax_sc, ax, s, c) / ax_sc);
			TANGENT.xyz = normalize(kfruit_rodrigues(TANGENT.xyz * ax_sc, ax, s, c) / ax_sc);
		}

		VERTEX = (pivot_p + arm) * inst_scale;
		v_col = max(COLOR.rgb, vec3(0.0)) * material_colour;
		float packed_ao = cw >= 1.0 ? (floor(cw) / 250.0) : COLOR.a;
		v_ao = clamp(packed_ao, 0.15, 1.0);
		v_part = UV2.x;
		float tree_shift = (kfruit_rand(inst.xz + vec2(inst.y * 2.3, 19.0)) - 0.5) * ripen_tree_spread;
		v_ripe = clamp(UV2.x + tree_shift, 0.0, 1.0);
		v_thin = UV2.y;
		v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	}
}

void fragment() {
	// Sample mipmapped textures in uniform control flow before klod_drop's discard.
	vec3 alb_s = has_albedo ? texture(albedo_tex, UV * albedo_tile).rgb : albedo_mean;
	vec3 nrm_s = has_normal ? texture(normal_tex, UV * normal_tile).rgb : vec3(0.5, 0.5, 1.0);
	vec3 det_n = has_detail_normal ? texture(detail_normal_tex, UV * detail_normal_tile).rgb : vec3(0.5, 0.5, 1.0);

	if (klod_drop(v_lod, FRAGCOORD.xy)) {
		discard;
	}

	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float fk = frost_k(wn, v_wp);
	v_fk = fk;
	v_vein_occ = 0.0;

	if (has_normal && has_detail_normal) {
		vec2 n1 = (nrm_s.xy * 2.0 - 1.0) * normal_depth;
		vec2 n2 = (det_n.xy * 2.0 - 1.0) * detail_normal_depth;
		vec2 nb = clamp(n1 + n2, vec2(-1.4), vec2(1.4));
		vec3 nc = normalize(vec3(nb, sqrt(max(0.05, 1.0 - min(dot(nb, nb), 0.95)))));
		NORMAL_MAP = nc * 0.5 + 0.5;
		NORMAL_MAP_DEPTH = 1.0;
	} else if (has_normal) {
		NORMAL_MAP = nrm_s;
		NORMAL_MAP_DEPTH = normal_depth;
	}

	AO = mix(1.0, v_ao, 0.85) * ambient_k;
	AO_LIGHT_AFFECT = 0.25;
	METALLIC = 0.0;

	vec3 out_c;
	float out_r;
	float out_s;
	if (v_part < -0.25) {
		// Woody peduncle stalk (-1.0) or green sepal calyx/cap (-0.5): matte botanical wood/bract
		if (instanced_item) {
			vec3 base_st = v_part < -0.75 ? vec3(0.11, 0.085, 0.045) : vec3(0.10, 0.17, 0.048);
			out_c = mix(base_st, v_col * 0.34, 0.18);
		} else {
			out_c = v_col;
		}
		out_r = v_part < -0.75 ? 0.88 : 0.80;
		out_s = 0.14;
	} else {
		// Ripening progression from unripe chlorophyll green through warm mid-ripening to full ripe colour
		float r_k = mix(1.0, v_ripe, ripen_amount);
		vec3 mid_c = mix(unripe_color, v_col, 0.55) * vec3(1.12, 1.04, 0.82);
		vec3 skin_c = r_k < 0.5
			? mix(unripe_color, mid_c, r_k * 2.0)
			: mix(mid_c, v_col, (r_k - 0.5) * 2.0);

		if (has_albedo && v_thin >= 0.0) {
			vec3 rel = alb_s / max(albedo_mean, vec3(0.05));
			vec3 mod_c = clamp(vec3(1.0) + (rel - vec3(1.0)) * albedo_contrast, vec3(0.56), vec3(1.42));
			skin_c *= mod_c;
			// Raised paler vascular veins in reflected light are thicker cellulose bundles that cast lacy vein shadows in backlight
			float vein_lift = dot(rel - vec3(1.0), vec3(0.3333));
			v_vein_occ = clamp(vein_lift * 2.6, -0.18, 0.42);
		}

		float ripe_rough = mix(0.80, 0.34, skin_gloss);
		float rough = mix(unripe_roughness, ripe_rough, r_k);
		float spec = mix(0.14, 0.38, skin_gloss * r_k);

		// Epicuticular wax / dust bloom (olives, plums, grapes): powdery pale lift strongest at grazing angles
		if (bloom_strength > 0.005) {
			float ndv = clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
			float fres = pow(1.0 - ndv, 1.85);
			vec2 bp = UV * vec2(7.0, 5.0);
			vec2 bi = floor(bp);
			vec2 bf = fract(bp);
			vec2 bu = bf * bf * bf * (bf * (bf * 6.0 - 15.0) + 10.0);
			float h00 = fract(sin(dot(bi, vec2(127.1, 311.7))) * 43758.5453);
			float h10 = fract(sin(dot(bi + vec2(1.0, 0.0), vec2(127.1, 311.7))) * 43758.5453);
			float h01 = fract(sin(dot(bi + vec2(0.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
			float h11 = fract(sin(dot(bi + vec2(1.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
			float wax_patch = mix(mix(h00, h10, bu.x), mix(h01, h11, bu.x), bu.y);
			float bk = clamp(bloom_strength * (0.25 + 0.75 * r_k) * (0.32 + 0.68 * fres) * (0.72 + 0.42 * wax_patch), 0.0, 0.85);
			skin_c = mix(skin_c, mix(skin_c, bloom_color, 0.68), bk);
			rough = mix(rough, 0.84, bk);
			spec = mix(spec, 0.14, bk);
		}

		out_c = skin_c;
		out_r = rough;
		out_s = spec;
	}

	vec3 em_out = emissive * mix(night_k.x, night_k.y, atm_night) * max(v_part >= -0.25 ? 1.0 : 0.15, 0.0);
	if (fire_skip < 0.5) {
		out_c = fire_wood(v_wp, out_c);
		em_out += fire_wood_glow(v_wp);
	}
	EMISSION = clamp(em_out, vec3(0.0), vec3(16.0));
	ALBEDO = mix(out_c, FROST_C, fk);
	ROUGHNESS = mix(out_r, 0.88, fk);
	SPECULAR = out_s;
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	float ndl = max(nl, 0.0);
	float wrap = clamp((nl + 0.22) / 1.22, 0.0, 1.0);
	vec3 diff = LIGHT_COLOR * ATTENUATION * mix(ndl, wrap, 0.28) * v_ao;

	// Thin-skin backlight translucency (papery lantern husks, translucent berries & grapes, samara wings)
	float thin = max(v_thin, 0.0) * (1.0 - v_fk);
	if (thin > 0.01 && v_part >= -0.1) {
		float back_nl = clamp(-nl * 0.65 + 0.35, 0.0, 1.0);
		float view_sun = pow(clamp(-dot(VIEW, LIGHT), 0.0, 1.0), 2.6);
		float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.5);
		float trans = thin * (0.28 * back_nl + 0.72 * back_nl * view_sun + 0.26 * rim * view_sun);
		trans *= clamp(1.0 - v_vein_occ, 0.52, 1.18);
		// Optical silhouette shadow of the dark suspended berry inside a backlit papery lantern shell
		if (lantern_core_k > 0.01) {
			float dy = (UV.y - 0.50) / 0.22;
			float core_band = exp(-dy * dy);
			float center_face = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.35);
			float berry_occ = clamp(lantern_core_k * core_band * center_face * (0.45 + 0.55 * view_sun), 0.0, 0.82);
			trans *= (1.0 - berry_occ);
		}
		vec3 glow_tint = mix(vec3(1.0), vec3(1.12, 0.96, 0.78), 0.45);
		diff += glow_tint * LIGHT_COLOR * clamp(ATTENUATION, 0.22, 1.0) * trans * backlight_exposure;
	}

	DIFFUSE_LIGHT += diff / PI;

	if (ndl > 0.0) {
		vec3 h = normalize(VIEW + LIGHT);
		float ndv = max(dot(NORMAL, VIEW), 1e-4);
		float ndh = max(dot(NORMAL, h), 0.0);
		float ldh = max(dot(LIGHT, h), 0.0);
		float a = max(ROUGHNESS * ROUGHNESS, 0.02);
		float a2 = a * a;
		float denom = ndh * ndh * (a2 - 1.0) + 1.0;
		float D = a2 / max(PI * denom * denom, 1e-5);
		float G = 0.5 / max(mix(2.0 * ndl * ndv, ndl + ndv, a), 1e-4);
		float f0 = 0.08 * SPECULAR_AMOUNT;
		float F = f0 + (1.0 - f0) * pow(1.0 - ldh, 5.0);
		SPECULAR_LIGHT += max(ndl * D * G * F, 0.0) * LIGHT_COLOR * ATTENUATION * (1.0 - v_fk);
	}
}
