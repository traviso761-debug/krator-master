// The page's ground (the stage's ground look: KSTAGE.ground): its texture through the page's own uvs (repeat, offset,
// flipY), its material colour and vertex colours (linear), Lambert; and, when the export describes them (core/export's
// EXPORT.groundLayers: a material record with hook 'world-uv' and role 'ground'), the layers the page's ground hook
// multiplies over it: up to four world-xz maps in up to three terms, a term weighted by a channel of the weights texture
// (the crack field on the tile's grid), colour *= mix(1, gain * product(maps), amount * weight)
// (shaders/lib/world-uv.gdshaderinc). Not carried: the strata the biome hosts paint on rock (35-core-strata.js), the
// cave's occlusion.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/world-uv.gdshaderinc"
#include "res://shaders/lib/kground_kinds.gdshaderinc"
#include "res://shaders/lib/fire.gdshaderinc"

uniform sampler2D map_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_map = false;
uniform vec3 colour = vec3(1.0);
uniform vec2 uv_repeat = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);
uniform bool flip_v = true;
uniform bool use_vc = false;

// the layers (world-uv): map i samples at xz * st.xy + st.zw, belongs to term layer_term[i]; the samples are the
// maps' stored bytes (no source_color: three reads them in its own uniform, undecoded)
uniform int layer_n = 0;
uniform sampler2D layer0 : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D layer1 : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D layer2 : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D layer3 : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 layer_st[4];
uniform ivec4 layer_term = ivec4(0);
uniform ivec4 layer_flip = ivec4(1);
uniform int term_n = 0;
uniform vec4 term_k[3];                     // (gain, amount, weight channel (-1: none), 0)
uniform sampler2D weights_tex : filter_linear, repeat_disable;
uniform vec4 weights_box = vec4(0.0, 0.0, 1.0, 1.0);   // (x0, z0, 1 / step, 0): grid point i at x0 + i * step
uniform vec2 weights_n = vec2(1.0);                     // (nx, nz)

varying vec3 v_wp;
varying vec3 v_wn;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 wn_raw = mat3(MODEL_MATRIX) * NORMAL;
	float l2 = dot(wn_raw, wn_raw);
	v_wn = l2 > 1e-6 ? wn_raw * inversesqrt(l2) : vec3(0.0, 1.0, 0.0);
}

float gnd_cliff_h(vec3 p, out float fis) {
	vec2 rxz = vec2(0.8 * p.x - 0.6 * p.z, 0.6 * p.x + 0.8 * p.z);
	float yy = p.y + 0.10 * p.x - 0.07 * p.z + (kg_vn(rxz * 0.035, 11.0) - 0.5) * 3.8;
	float s_fr = fract(yy * 0.35);
	float bench = smoothstep(0.08, 0.34, s_fr) - 0.40 * smoothstep(0.84, 0.99, s_fr);
	float rib = 1.0 - abs(kg_vn(vec2(rxz.x * 0.20 + yy * 0.05, yy * 0.18), 41.0) * 2.0 - 1.0);
	float j1 = 1.0 - smoothstep(0.0, 0.085, abs(fract(rxz.x * 0.22 + p.y * 0.065) - 0.5));
	float j2 = 1.0 - smoothstep(0.0, 0.075, abs(fract(rxz.y * 0.17 - p.y * 0.085) - 0.5));
	fis = clamp(max(j1, j2 * 0.80), 0.0, 1.0);
	return clamp(0.48 * bench + 0.52 * rib * rib - 0.44 * fis, 0.0, 1.0);
}

vec3 layer_sample(int i, vec3 wp) {
	vec2 uv = wuv_planar(wp, layer_st[i].xy, layer_st[i].zw, layer_flip[i] != 0);
	if (i == 0) return texture(layer0, uv).rgb;
	if (i == 1) return texture(layer1, uv).rgb;
	if (i == 2) return texture(layer2, uv).rgb;
	return texture(layer3, uv).rgb;
}

void fragment() {
	vec2 uv = UV * uv_repeat + uv_offset;
	if (flip_v) uv.y = 1.0 - uv.y;
	vec3 c = colour * (has_map ? k_tex(texture(map_tex, uv).rgb) : vec3(1.0));
	if (use_vc) c *= COLOR.rgb;
	if (layer_n > 0) {
		// the weights between grid points, bilinear: grid point i is texel i's centre
		vec2 wuv = ((v_wp.xz - weights_box.xy) * weights_box.z + 0.5) / weights_n;
		vec4 wt = texture(weights_tex, wuv);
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
	vec3 wn = normalize(v_wn);
	float steep = 1.0 - clamp(abs(wn.y), 0.0, 1.0);
	float cliff_w = smoothstep(0.12, 0.34, steep);
	float rough = 0.90;
	float spec = 0.14;
	float ao = 1.0;
	if (cliff_w > 0.01) {
		float px = max(max(length(dFdx(v_wp)), length(dFdy(v_wp))), 0.05);
		float nyq = 1.0 - smoothstep(0.45, 2.5, px);
		float fis = 0.0;
		float hc = gnd_cliff_h(v_wp, fis);
		if (nyq > 0.01) {
			float eps = clamp(px * 0.85, 0.15, 0.55);
			float df;
			vec3 grad = vec3(
				gnd_cliff_h(v_wp + vec3(eps, 0.0, 0.0), df) - hc,
				gnd_cliff_h(v_wp + vec3(0.0, eps, 0.0), df) - hc,
				gnd_cliff_h(v_wp + vec3(0.0, 0.0, eps), df) - hc
			) / eps;
			grad -= wn * dot(grad, wn);
			wn = normalize(wn - grad * (0.82 * cliff_w * nyq));
		}
		c *= mix(1.0, (0.78 + 0.40 * hc) * (1.0 - 0.38 * fis * nyq), cliff_w);
		ao = clamp(1.0 - cliff_w * (0.36 * fis + 0.22 * (1.0 - hc)), 0.28, 1.0);
		rough = mix(rough, 0.76, cliff_w);
		spec = mix(spec, 0.26, cliff_w);
	}
	// a live fire and its burn-regrowth cycle (lib/fire.gdshaderinc; off while fire_on is 0)
	c = fire_ground(v_wp, c);
	EMISSION = fire_ground_glow(v_wp);
	ALBEDO = k_albedo(c);
	NORMAL = normalize((VIEW_MATRIX * vec4(FRONT_FACING ? wn : -wn, 0.0)).xyz);
	ROUGHNESS = rough;
	SPECULAR = spec;
	AO = ao;
	AO_LIGHT_AFFECT = 0.40;
}
