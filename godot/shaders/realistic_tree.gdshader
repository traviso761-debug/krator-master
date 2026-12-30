// THE REALISTIC TREE SHADER, ported for KLPLANT (krator/lplant/, 2026-12-15).
// Source: "Realistic Tree shader" by DeepCanionStudio, https://godotshaders.com/shader/realistic-tree-shader/
// The page puts its code under CC0 ("can be used freely without the author's permission"); its images are not, and
// none are used here. One material for wood and leaves: COLOR exactly (1, 0, 0) is wood, anything else a leaf.
//
// What changed from the page's code, and why (each marked KRATOR below):
//  1. Per instance, not per node: the random tint, scale and wind phase read the instance's origin (MODEL_MATRIX[3]),
//     not NODE_POSITION_WORLD, which a MultiMesh shares between every plant it draws. The tint is drawn from an integer
//     hash of that origin (core/rand's rule: no sin hash).
//  2. The page's `ambient_light_disabled` left every shaded leaf black under the open world's sky light; the ambient is
//     kept and scaled by `ambient_k` through AO (0 is the page's look).
//  3. The leaf atlas: a library card set is a 3 x 3 sheet of sprigs (core/materials/library/card.*). UV is the card's own
//     (0..1, UV.y rising from the card's base to its tip, as the page's wind wants), COLOR.b the cell / 8; the texture is
//     sampled in the cell with v turned over (the image's stem is at the bottom). `leaf_tint` colours a tinted card set,
//     `scatter_tint` its back-lit glow (the scattering map is the pale card itself: the library has no translucency map).
//  4. The view-space vector for the light gradient was mat3(MODEL) * mat3(VIEW) (the wrong order); it is VIEW * MODEL.
//  5. The trunk's textures are declared as colour and normal data (the page left them plain), with a roughness.
//  6. The wood test allows the GPU's rounding (r > 0.99, g and b < 0.01) instead of an exact vec3 compare.
//  7. The large wind has its own power (`large_wind_power`): a spray grown on a host tree (lplant_graft.gd) keeps its
//     base where the host's wood stands still. The clock is the world's (`atm_time`) unless `use_atm_time` is off.
//  8. `distance_from_center_factor` had no default (the brief: set it); 1.0 here, and KLPLANT sets it per variant to the
//     crown's reach.
shader_type spatial;
render_mode cull_disabled;

global uniform float atm_time;
// KRATOR 14: the share of the sky's lights a leaf takes (krator/sky.gd leaf_sun by day, 1 at night and with no KratorSky)
global uniform float atm_leaf_sun;
// KRATOR 9: the weather's wind (krator/atmos.gd), as foliage.gdshader and bark.gdshader take it: the crowns lean down
// the wind and sway harder as it rises (the owner, 2026-12-17). 0 (no weather in the scene) leaves the page's sway
global uniform vec2 atm_wind;
// KRATOR 10: frost and snow on the upper sides (shaders/lib/frost.gdshaderinc)
#include "res://shaders/lib/frost.gdshaderinc"

group_uniforms leaf_material;

uniform sampler2D leaf_texture : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D leaf_normal : hint_normal;
uniform float leaf_normal_map_depth = -2.0;
uniform float leaf_alpha_scissors_threshold : hint_range(0.0, 1.0, 0.01) = 0.4;
uniform float leaf_roughness : hint_range(0.0, 1.0, 0.01) = 0.8;
uniform float leaf_specular : hint_range(0.0, 1.0, 0.01) = 1.0;
// KRATOR 3
uniform float leaf_atlas_cells = 3.0;
uniform bool leaf_flip_v = true;
uniform vec3 leaf_tint : source_color = vec3(1.0);
// KRATOR 12: UV mode (0 standard grid/full, 1 left-stem 1x1 card, 2 card.leaf.photonic 3-rosette atlas) & grazing iridescence
uniform int leaf_uv_mode = 0;
uniform vec4 leaf_irid = vec4(0.0);

group_uniforms leaf_scattering;

uniform sampler2D leaf_scattering_texture : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D light_gradient : repeat_disable;

uniform float distance_from_center_factor = 1.0;
uniform vec3 distance_from_center_factor_offset = vec3(0.0);
uniform vec3 distance_from_center_factor_scale = vec3(1.0);

uniform float directional_shadows_power : hint_range(0.0, 1.0, 0.01) = 0.15;
uniform float edge_scattering_power = 1.1;
uniform float edge_scattering_minimum_power = 0.15;
uniform float distance_from_center_power = 1.4;
uniform float back_scattering_minimum_power = 0.25;
uniform float back_scattering_power = 0.6;
uniform float back_scattering_curve = 7.0;
uniform vec3 leaf_center_position = vec3(0.0);
uniform float scattering_exposure = 1.0;
uniform vec3 scatter_tint : source_color = vec3(1.0);
// KRATOR 2
uniform float ambient_k : hint_range(0.0, 1.0, 0.01) = 0.55;
// KRATOR 11 (off unless a scene asks): a leaf takes every light's share, and a lamp's only as far as the lamp reaches. As it was, each light replaced the
// last one's and none fell under directional_shadows_power, so a tree with lamps about it stood lit as by a floodlight at night.
uniform bool lamp_light = false;
// KRATOR 14 (off unless a scene asks): near the eye a card that is seen nearly edge on (its cosine under this) is left out: its picture is drawn out into streaks
uniform float leaf_edge_on : hint_range(0.0, 0.5, 0.01) = 0.0;

group_uniforms trunk_textures;

// KRATOR 5
uniform sampler2D trunk_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D trunk_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D trunk_rough_tex : hint_roughness_g, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_trunk_rough = false;
uniform float trunk_normal_scale = 1.22;
uniform float trunk_specular : hint_range(0.0, 1.0, 0.01) = 0.16;
uniform vec3 trunk_tint : source_color = vec3(1.0);
uniform float trunk_roughness : hint_range(0.0, 1.0, 0.01) = 0.85;
// KRATOR 12: optional opaline grazing sheen (xyz tint multiplier, w blend strength; 0 off)
uniform vec4 trunk_irid = vec4(0.0);
// KRATOR 13: optional lower-bole colour/sinter/stripped-cork band (xyz linear tint multiplier, w top height in model m; 0 off)
uniform vec4 trunk_lower_band = vec4(1.0, 1.0, 1.0, 0.0);

group_uniforms wind;

uniform sampler2D wind_texture : repeat_enable, filter_linear;
uniform float wind_speed = 1.0;
uniform float wind_scale = 1.0;
uniform float wind_power = 1.0;
// KRATOR 7
uniform float large_wind_power = 1.0;
uniform bool use_atm_time = true;

group_uniforms randomization;

uniform sampler2D random_gradient : source_color;
uniform float random_scale_power = 0.1;

varying float distance_factor;
varying vec3 vertex_color;
varying vec3 screen_vertex;
varying vec3 rand;
varying vec2 atlas_uv;
varying vec3 v_wp;
varying vec3 v_wn;
varying float v_spec;
varying float v_fk;            // KRATOR 10: the frost, passed on to light()
varying float v_local_y;       // KRATOR 13: model-space height for trunk_lower_band

// KRATOR 1: an integer hash of the instance's cell (decimetres), in [0, 1)
float random(vec2 p) {
	// offset so the cell is never negative before it turns unsigned
	uvec2 q = uvec2(floor(p * 10.0) + 8388608.0);
	uint h = (q.x * 2654435761u) ^ (q.y * 2246822507u);
	h = h ^ (h >> 16u);
	h = h * 3266489909u;
	h = h ^ (h >> 13u);
	return float(h & 16777215u) / 16777216.0;
}

bool is_wood(vec3 c) {
	return c.r > 0.99 && c.g < 0.01 && c.b < 0.01;
}

void vertex() {
	float t = use_atm_time ? atm_time : TIME;
	vec3 inst = MODEL_MATRIX[3].xyz;
	v_local_y = VERTEX.y;

	distance_factor = 1.0 - clamp(length(VERTEX.xyz * distance_from_center_factor_scale + distance_from_center_factor_offset) / distance_from_center_factor, 0.0, 1.0);

	vertex_color = COLOR.rgb;

	//small scale wind
	// KRATOR 9: the wind's strength (1 in a calm scene), and its direction in the tree's own frame (a uniform scale)
	float won = step(1e-4, length(atm_wind));
	float wk = mix(1.0, max(0.3, length(atm_wind)), won);
	mat3 m3 = mat3(MODEL_MATRIX);
	vec3 wl = transpose(m3) * vec3(atm_wind.x, 0.0, atm_wind.y) / max(dot(m3[0], m3[0]), 1e-6);
	VERTEX.y += vertex_color.g * texture(wind_texture, (VERTEX.xz + inst.xz * wind_scale) * 0.005 + t * 0.07).b * (1.0 - distance_factor) * UV.y * 2.0 * wind_power * wk;

	//large scale wind
	vec2 wind_pos = inst.xz * 0.1 * wind_scale + t * 0.4 * wind_speed;
	float lean_ph = random(inst.xz + 7.0) * TAU;
	vec2 lean = won * wl.xz * 1.6 * (0.9 + 0.6 * sin(t * 0.45 + lean_ph));
	VERTEX.xz += ((sin(wind_pos) * 1.5 + sin(wind_pos * 2.0357) + sin(wind_pos * 4.13565) * 0.5) * wk + lean) * pow(VERTEX.y * 0.02, 2.0) * wind_power * large_wind_power;

	// KRATOR 4
	screen_vertex = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX) * (VERTEX - leaf_center_position);

	float rand_float = random(inst.xz);
	VERTEX *= (rand_float - 0.5) * random_scale_power + 1.0;
	rand = texture(random_gradient, vec2(rand_float)).rgb;
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 wn_tmp = mat3(MODEL_MATRIX) * NORMAL;
	v_wn = length(wn_tmp) > 1e-4 ? normalize(wn_tmp) : vec3(0.0, 1.0, 0.0);
}

void fragment() {
	AO = ambient_k;
	atlas_uv = UV;
	AO_LIGHT_AFFECT = 0.0;
	// GLSL ES 3.00: evaluate derivatives in uniform control flow before wood/leaf branch
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	vec2 duvx = dFdx(UV);
	vec2 duvy = dFdy(UV);
	if (is_wood(vertex_color)) {
		vec3 bark_tex = texture(trunk_albedo, UV).rgb;
		ALBEDO = bark_tex * trunk_tint;
		// Screen-space cotangent-frame normal perturbation (Buf.to_mesh() has no ARRAY_TANGENT; matches bark.gdshader)
		vec3 wn_safe = length(v_wn) > 1e-4 ? normalize(v_wn) : vec3(0.0, 1.0, 0.0);
		float depth_w = length(CAMERA_POSITION_WORLD - v_wp);
		float pbr_fade = 1.0 - smoothstep(22.0, 55.0, depth_w);
		vec3 N_w = wn_safe;
		if (pbr_fade > 0.001) {
			float n_str = trunk_normal_scale * pbr_fade;
			vec2 n_xy = (textureGrad(trunk_normal, UV, duvx, duvy).rg * 2.0 - 1.0) * n_str;
			vec3 n_ts = normalize(vec3(n_xy, sqrt(max(0.0, 1.0 - min(dot(n_xy, n_xy), 1.0)))));
			vec3 q1perp = cross(dpdy, wn_safe);
			vec3 q0perp = cross(wn_safe, dpdx);
			vec3 T_ws = q1perp * duvx.x + q0perp * duvy.x;
			vec3 B_ws = q1perp * duvx.y + q0perp * duvy.y;
			float det_uv = max(dot(T_ws, T_ws), dot(B_ws, B_ws));
			if (det_uv > 1e-10) {
				float sc_uv = sign(dot(cross(dpdx, dpdy), wn_safe)) * inversesqrt(det_uv);
				vec3 np = T_ws * (n_ts.x * sc_uv) - B_ws * (n_ts.y * sc_uv) + wn_safe * n_ts.z;
				N_w = length(np) > 1e-4 ? normalize(np) : wn_safe;
			}
		}
		vec3 n_view = (VIEW_MATRIX * vec4(FRONT_FACING ? N_w : -N_w, 0.0)).xyz;
		NORMAL = length(n_view) > 1e-4 ? normalize(n_view) : vec3(0.0, 0.0, 1.0);
		// Crevice AO and roughness matching bark.gdshader
		float bark_luma = dot(bark_tex, vec3(0.2126, 0.7152, 0.0722));
		float bark_ao = clamp(mix(0.56, 1.0, smoothstep(0.03, 0.34, bark_luma)), 0.45, 1.0);
		AO = bark_ao;
		AO_LIGHT_AFFECT = 0.52;
		float r_base = mix(0.90, 0.64, smoothstep(0.04, 0.42, bark_luma));
		if (has_trunk_rough && pbr_fade > 0.001) {
			float r_map = clamp(textureGrad(trunk_rough_tex, UV, duvx, duvy).g + 0.14, 0.54, 1.0);
			r_base = mix(r_base, r_map, pbr_fade);
		}
		ROUGHNESS = clamp(r_base, 0.50, 1.0);
		SPECULAR = trunk_specular;
		v_spec = trunk_specular;
		// KRATOR 13: optional lower-bole sinter/stripped-cork band (off by default)
		if (trunk_lower_band.w > 0.0) {
			float lb_k = 1.0 - smoothstep(trunk_lower_band.w - 0.35, trunk_lower_band.w + 0.25, v_local_y);
			ALBEDO = mix(ALBEDO, bark_tex * trunk_lower_band.rgb, lb_k);
			ROUGHNESS = mix(ROUGHNESS, clamp(ROUGHNESS + 0.08, 0.0, 1.0), lb_k);
		}
		// KRATOR 12: optional opaline grazing sheen (off by default)
		if (trunk_irid.w > 0.0) {
			float fr = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.2);
			float ph = 0.55 + 0.45 * sin(dot(v_wp, vec3(0.42, 0.68, 0.36)) + fr * 4.0);
			ALBEDO = mix(ALBEDO, ALBEDO * trunk_irid.rgb, clamp(fr * ph * trunk_irid.w, 0.0, 0.85));
		}
		// KRATOR 10
		float fk = frost_k(FRONT_FACING ? N_w : -N_w, v_wp);
		v_fk = fk;
		ALBEDO = mix(ALBEDO, FROST_C, fk);
	} else {
		// KRATOR 10
		float fk = frost_k((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz, v_wp);
		v_fk = fk;
		// KRATOR 3 / KRATOR 12
		float cells = max(leaf_atlas_cells, 1.0);
		float ci = floor(vertex_color.b * 8.0 + 0.5);
		vec2 auv;
		float cells_eff = cells;
		if (leaf_uv_mode == 1) {
			auv = clamp(vec2(UV.y, UV.x), vec2(0.003), vec2(0.997));
			cells_eff = 1.0;
		} else if (leaf_uv_mode == 2) {
			float ri = mod(ci, 3.0);
			vec4 rc = (ri < 0.5) ? vec4(0.185, 0.030, 0.620, 0.490) : ((ri < 1.5) ? vec4(0.015, 0.440, 0.473, 0.528) : vec4(0.496, 0.440, 0.486, 0.510));
			vec2 cuv2 = clamp(vec2(UV.x, 1.0 - UV.y), vec2(0.004), vec2(0.996));
			auv = rc.xy + cuv2 * rc.zw;
			cells_eff = 2.0;
		} else {
			vec2 cell = vec2(mod(ci, cells), floor(ci / cells));
			vec2 cuv = clamp(vec2(UV.x, leaf_flip_v ? 1.0 - UV.y : UV.y), vec2(0.002), vec2(0.998));
			auv = (cell + cuv) / cells;
		}
		atlas_uv = auv;
		// KRATOR 11 (CosmoTreeGen's leaves shader, MIT): the mip level capped, so a far card's alpha is not averaged away
		// below the scissor (a far crown thinned to its twigs); the cap keeps a cell at 4 px or more, inside its own cell
		vec2 tsz = vec2(textureSize(leaf_texture, 0));
		vec2 tx = auv * tsz;
		float mip = 0.5 * log2(max(dot(dFdx(tx), dFdx(tx)), dot(dFdy(tx), dFdy(tx))));
		float lod = clamp(mip, 0.0, max(0.0, log2(min(tsz.x, tsz.y) / cells_eff) - 2.0));
		vec4 leaf_color = textureLod(leaf_texture, auv, lod);
		NORMAL_MAP = textureLod(leaf_normal, auv, lod).rgb;
		NORMAL_MAP_DEPTH = leaf_normal_map_depth;
		ALBEDO = leaf_color.rgb * leaf_tint * rand;
		ALPHA = leaf_color.a;
		ALPHA_SCISSOR_THRESHOLD = leaf_alpha_scissors_threshold;
		if (leaf_edge_on > 0.0) {      // KRATOR 14
			vec3 eye14 = CAMERA_POSITION_WORLD - v_wp;
			float face14 = abs(dot(normalize(cross(dpdx, dpdy) + vec3(1e-12)), normalize(eye14)));
			ALPHA *= step(leaf_edge_on * (1.0 - smoothstep(10.0, 26.0, length(eye14))), face14);
		}
		ROUGHNESS = leaf_roughness;
		float ls = clamp(leaf_specular * 0.5, 0.0, 1.0);
		SPECULAR = ls;
		v_spec = ls;
		// KRATOR 12: optional opaline grazing sheen (off by default)
		if (leaf_irid.w > 0.0) {
			float fr = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.8);
			float ph = 0.5 + 0.5 * sin(dot(v_wp, vec3(0.55, 0.75, 0.45)) + fr * 4.5);
			ALBEDO = mix(ALBEDO, ALBEDO * leaf_irid.rgb, clamp(fr * ph * leaf_irid.w, 0.0, 0.85));
		}
		ALBEDO = mix(ALBEDO, FROST_C, fk);
	}
}

float DistributionGGX(float cos_theta_m, float alpha)
{
	float alpha2 = alpha * alpha;
	float d = 1.0 + (alpha2 - 1.0) * cos_theta_m * cos_theta_m;
	return alpha2 / (PI * d * d);
}

float GeometryGGX(float NdotL, float NdotV, float alpha)
{
	return 0.5 / mix(2.0 * NdotL * NdotV, NdotL + NdotV, alpha);
}

vec3 SchlickBaseReflectivity(float metallic, float specular, vec3 albedo)
{
	float dielectric = 0.04 * specular * specular;
	return mix(vec3(dielectric), albedo, vec3(metallic));
}

float SchlickFresnel(float u)
{
	float m = 1.0 - u;
	float m2 = m * m;
	return m2 * m2 * m;
}

// KRATOR 14: light() runs once for each light, and every light ADDS its share (the page's `DIFFUSE_LIGHT =` let the last
// one replace the sun: square patches, a lamp's cluster tiles, on leaves by day). The floors under ATTENUATION are the
// soft shadow of a light from the sky; a lamp or a fire keeps its real falloff, so it lights nothing past its range.
void light() {
	float light_dot = dot(NORMAL, LIGHT);
	float sky_light = LIGHT_IS_DIRECTIONAL ? 1.0 : 0.0;
	float camera_light_dot = dot(VIEW, LIGHT);

	if (is_wood(vertex_color)) {
		// Physical Burley diffuse matching bark.gdshader / klight_std
		float cNdotL = max(light_dot, 0.0);
		float cNdotV = max(dot(NORMAL, VIEW), 1e-4);
		vec3 half_w = normalize(VIEW + LIGHT);
		float cLdotH = clamp(dot(LIGHT, half_w), 0.0, 1.0);
		float fd90_m1 = 2.0 * cLdotH * cLdotH * ROUGHNESS - 0.5;
		float FdV = 1.0 + fd90_m1 * SchlickFresnel(cNdotV);
		float FdL = 1.0 + fd90_m1 * SchlickFresnel(cNdotL);
		float crown_sh = mix(0.80, 1.0, clamp(distance_factor * 0.55 + 0.45, 0.0, 1.0));
		vec3 wood_d = LIGHT_COLOR * ((1.0 / PI) * FdV * FdL * cNdotL) * clamp(ATTENUATION, 0.08 * sky_light, 1.0) * crown_sh;
		if (v_fk > 0.0) {
			vec3 frost_d = vec3(clamp(light_dot, 0.0, 1.0) * 0.85 + 0.15) * LIGHT_COLOR * clamp(ATTENUATION, 0.35 * sky_light, 1.0);
			wood_d = mix(wood_d, frost_d, v_fk);
		}
		DIFFUSE_LIGHT += wood_d;
		float NdotH_w = max(dot(NORMAL, half_w), 0.0);
		float ggxAlpha_w = ROUGHNESS * ROUGHNESS;
		float D_w = DistributionGGX(NdotH_w, ggxAlpha_w);
		float G_w = GeometryGGX(cNdotL, cNdotV, ggxAlpha_w);
		vec3 f0_w = mix(vec3(0.16 * v_spec * v_spec), ALBEDO, vec3(METALLIC));
		float f90_w = clamp(50.0 * f0_w.g, 0.0, 1.0);
		vec3 F_w = f0_w + (f90_w - f0_w) * SchlickFresnel(cLdotH);
		SPECULAR_LIGHT += max(cNdotL * D_w * G_w * F_w, 0.0) * LIGHT_COLOR * ATTENUATION;
	} else {
		vec3 lc = LIGHT_COLOR * mix(1.0, atm_leaf_sun, sky_light);
		//BASE LIGHT DIRECTIONALITY
		vec3 leaf_d = vec3(clamp(-abs(light_dot * 0.4 - 0.2) + 0.3, edge_scattering_minimum_power, 1.0)) * lc * edge_scattering_power;

		//DISTANCE FACTOR, OFFSET BY LIGHT DIRECTION
		float factor = distance_factor - dot(LIGHT, normalize(screen_vertex)) * 0.3;
		vec3 light_color = texture(light_gradient, vec2(factor)).rgb;

		leaf_d *= clamp(ATTENUATION, directional_shadows_power * sky_light, 1.0) * light_color * distance_from_center_power;

		float subsurface_scattering_factor = clamp(-light_dot * 2.0 - 1.0, 0.0, 1.0);
		vec3 subsurface_scattering_color = lc * texture(leaf_scattering_texture, atlas_uv).rgb * scatter_tint * light_color;
		leaf_d += vertex_color.g * (subsurface_scattering_factor * subsurface_scattering_color) * clamp(-camera_light_dot * (1.0 + back_scattering_curve) - back_scattering_curve, back_scattering_minimum_power, 1.0) * back_scattering_power * mix(ATTENUATION, 1.0, sky_light);

		leaf_d *= scattering_exposure;
		// KRATOR 10: snow is lit as an opaque surface in the sun, not as a leaf's edge-lit glow (that left it a grey-blue)
		leaf_d = mix(leaf_d, vec3(clamp(light_dot, 0.0, 1.0) * 0.85 + 0.15) * lc * clamp(ATTENUATION, 0.35 * sky_light, 1.0), v_fk);
		DIFFUSE_LIGHT += leaf_d;

		// STANDARD SCHLICK SPECULAR
		vec3 half_v = normalize(VIEW + LIGHT);

		float NdotL = max(light_dot, 0.0);
		float NdotV = max(dot(NORMAL, VIEW), 0.0);
		float NdotH = max(dot(NORMAL, half_v), 0.0);
		float LdotH = max(dot(LIGHT, half_v), 0.0);

		float ggxAlpha = ROUGHNESS * ROUGHNESS;
		float D = DistributionGGX(NdotH, ggxAlpha);
		float G = GeometryGGX(NdotL, NdotV, ggxAlpha);

		vec3 f0 = mix(vec3(0.16 * v_spec * v_spec), ALBEDO, vec3(METALLIC));
		float LdotH5 = SchlickFresnel(LdotH);
		float f90 = clamp(50.0 * f0.g, 0.0, 1.0);
		vec3 F = f0 + (f90 - f0) * LdotH5;

		vec3 specularBRDF = max(NdotL * D * G * F, 0.0);
		SPECULAR_LIGHT += specularBRDF * lc * ATTENUATION;
	}
}
