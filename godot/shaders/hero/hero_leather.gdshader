// The hero's boots, belt and pouch: oiled hide worn pale on its edges and creases, dark where hands and rain have been, dust from
// the ground up; bronze polished by use.
shader_type spatial;
render_mode cull_back;

#include "res://shaders/hero/char_light.gdshaderinc"

uniform sampler2D hide : filter_linear_mipmap_anisotropic, repeat_enable;      // slope, light and dark, roughness
uniform float hide_m = 0.16;
uniform vec3 upper : source_color = vec3(0.385, 0.250, 0.160);
uniform vec3 strap : source_color = vec3(0.330, 0.205, 0.130);
uniform vec3 sole : source_color = vec3(0.225, 0.165, 0.120);
uniform vec3 worn : source_color = vec3(0.545, 0.400, 0.280);
uniform vec3 dust : source_color = vec3(0.56, 0.48, 0.36);
uniform float dusty = 0.42;
uniform bool belt = false;
uniform float debug_view = 0.0;

varying vec3 v_rest; varying vec4 v_a; varying vec3 v_rn; varying vec3 v_w; varying vec4 v_mat; varying float v_lost;

void vertex() { v_rest = CUSTOM2.xyz; v_a = CUSTOM0; v_rn = CUSTOM3.xyz; v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

vec4 tri(sampler2D t, vec3 p, vec3 n, float m) {
	vec3 w = pow(abs(n), vec3(5.0)); w /= w.x + w.y + w.z; return texture(t, p.zy / m) * w.x + texture(t, p.xz / m) * w.y + texture(t, p.xy / m) * w.z;
}

void fragment() {
	vec3 n0 = normalize(NORMAL), rn = normalize(v_rn), px = dFdx(VERTEX), py = dFdy(VERTEX), p = v_rest; float mpp = cl_pixel(VERTEX, PROJECTION_MATRIX, VIEWPORT_SIZE.y);
	int part = int(v_a.x + 0.5); bool metal = belt && part == 1; float open = clamp(v_a.w, 0.16, 1.0), cav = v_a.y;
	vec4 g = tri(hide, p, rn, hide_m), g2 = tri(hide, p + 0.37, rn, hide_m * 0.37);
	float big = cl_noise3(p * 26.0) * 0.6 + cl_noise3(p * 70.0) * 0.4, scuff = smoothstep(0.58, 0.80, cl_noise3(p * vec3(120.0, 40.0, 120.0)) * 0.6 + cl_noise3(p * 330.0) * 0.4);
	vec3 c = belt ? (part == 2 ? upper : strap) : (part == 1 ? strap : (part == 2 ? sole : upper)); float edge = clamp((cav - 0.5) * 2.2, 0.0, 1.0), pit = clamp((0.5 - cav) * 2.2, 0.0, 1.0);
	c *= 0.70 + 0.60 * big; c *= mix(1.0, g.z * 2.0, 0.6) * mix(1.0, g2.z * 2.0, 0.35); c = mix(c, worn * (0.8 + 0.4 * big), clamp(edge * 0.55 + scuff * 0.28, 0.0, 0.8)); c *= 1.0 - 0.45 * pit;
	float r = mix(0.70, 0.57, big) + 0.16 * scuff + 0.18 * pit;
	float h = (g.z - 0.5) * 0.0011 + (g2.z - 0.5) * 0.0005;
	if (!belt && part == 2) { float ly = fract(p.y / 0.0055); h += 0.0007 * smoothstep(0.0, 0.25, ly) * smoothstep(1.0, 0.75, ly); c *= 0.80 + 0.25 * smoothstep(0.0, 0.3, ly); r = 0.8; }
	if (metal) { c = mix(vec3(0.58, 0.36, 0.16), vec3(0.10, 0.16, 0.12), clamp(pit * 1.2 + 0.25 * (big - 0.4), 0.0, 0.85)); r = mix(0.26, 0.60, clamp(pit + (1.0 - big) * 0.35, 0.0, 1.0)); h *= 0.25; }
	vec3 n = cl_bend(n0, px, py, clamp(vec2(dFdx(h), dFdy(h)) * smoothstep(0.0030, 0.0006, mpp), -mpp, mpp));
	// the relief too fine for the pixel has not gone: it spreads the shine
	v_lost = (metal ? 0.03 : 0.18) * (1.0 - smoothstep(0.0030, 0.0006, mpp)); r = sqrt(r * r + v_lost);
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float low = smoothstep(0.42, 0.02, p.y) * dusty * (belt ? 0.0 : 1.0); float du = clamp(low * (0.30 + 1.0 * big) + 0.5 * low * pit + 0.35 * dusty * smoothstep(0.5, 1.0, rn.y) * low * 2.0, 0.0, 0.85); c = mix(c, dust * (0.75 + 0.35 * big), du * 0.8); r = mix(r, 0.92, du);
	ALBEDO = c; ROUGHNESS = r; METALLIC = metal ? 0.9 : 0.0; SPECULAR = 0.24 * open * (1.0 - 0.7 * du); NORMAL = n; v_mat = vec4(r, open, metal ? 1.0 : 0.0, du);
#if CL_LAND
	IRRADIANCE = vec4(cl_shade(wn, open, c), 1.0); FOG = hl_haze(v_w, CAMERA_POSITION_WORLD);
#else
	AO = open;
#endif
	if (debug_view > 0.5) { ALBEDO = vec3(0.0); METALLIC = 0.0; SPECULAR = 0.0; IRRADIANCE = vec4(0.0, 0.0, 0.0, 1.0); EMISSION = debug_view < 1.5 ? c : (debug_view < 2.5 ? wn * 0.5 + 0.5 : vec3(open, cav, 0.0)); }
}

void light() {
	if (debug_view < 0.5) {
		vec3 lc = LIGHT_COLOR * ATTENUATION, h = normalize(LIGHT + VIEW); float nl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0), nv = max(dot(NORMAL, VIEW), 0.03), nh = clamp(dot(NORMAL, h), 0.0, 1.0), f = cl_f(clamp(dot(VIEW, h), 0.0, 1.0));
		// own: light that has been in among the fibres comes back brown
		vec3 f0 = mix(vec3(0.036), ALBEDO, v_mat.z), own = mix(vec3(1.0), ALBEDO / max(max(ALBEDO.r, ALBEDO.g), 1e-3), 0.5 * (1.0 - v_mat.z)); DIFFUSE_LIGHT += vec3(nl * (1.0 - v_mat.z)) * lc / PI;
		float r = v_mat.x, wax = sqrt(0.09 + v_lost); float s = cl_d(nh, r) * cl_g(nl, nv, r) + (1.0 - v_mat.w) * (1.0 - v_mat.z) * 0.05 * cl_d(nh, wax) * cl_g(nl, nv, wax);         // the wax on top
		SPECULAR_LIGHT += lc * own * s * (f0 + (1.0 - f0) * f * mix(0.18, 1.0, v_mat.z)) * nl * mix(0.4, 1.0, v_mat.y);
	}
}
