// The hero's skin: the blood under it, light that leaks round the terminator and through ears and nostrils (each colour as far
// as it travels in flesh), two lobes of oil and water, pores, stubble and the scalp under the hair. He blinks by his own lids.
shader_type spatial;
render_mode cull_back;

#include "res://shaders/hero/char_light.gdshaderinc"

uniform sampler2D face : source_color, filter_linear_mipmap_anisotropic, repeat_enable;   // the MakeHuman map, kept as variation
uniform vec3 face_ref = vec3(0.8, 0.72, 0.68);        // that map's mean over the open face (linear)
uniform sampler2D pores : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color = vec3(0.68, 0.48, 0.35);
uniform vec3 hair : source_color = vec3(0.12, 0.09, 0.07);
uniform float wet = 0.25;                             // a day's walking
uniform float pore_k = 0.60;
uniform vec4 lid = vec4(0.0);                         // blink, left and right, 0 open 1 shut; gaze up and down (radians) the lids follow
uniform vec3 eye0 = vec3(0.0); uniform vec3 eye1 = vec3(0.0); uniform float eye_r = 0.0125;
uniform vec4 head_rows[3];                            // the head's rest-to-posed rows
uniform float debug_view = 0.0;
uniform float bleed_k = 1.0;                          // light that leaks round the edge of the lit side, and through thin parts
uniform float thin_k = 1.0;

varying vec3 v_rest; varying vec4 v_a; varying vec4 v_b; varying vec3 v_w; varying vec3 v_n; varying vec4 v_mat; varying vec3 v_rn; varying vec3 v_bleed;

void vertex() {
	v_rest = CUSTOM2.xyz; v_a = CUSTOM0; v_b = CUSTOM1; v_rn = CUSTOM3.xyz;
	for (int e = 0; e < 2; e++) {                      // the lids turn about the middle of the eye
		vec3 c = e == 0 ? eye0 : eye1; vec3 o = v_rest - c; float d = length(o); float shut = e == 0 ? lid.x : lid.y;
		if (d < eye_r * 2.1 && o.z > 0.0) {
			float el = atan(o.y, o.z); float near = smoothstep(2.05, 1.12, d / eye_r) * smoothstep(1.25, 0.75, abs(o.x) / eye_r);
			float up = smoothstep(-0.02, 0.18, el) * smoothstep(1.35, 0.55, el), dn = smoothstep(0.02, -0.18, el) * smoothstep(-1.2, -0.45, el);
			float a = near * (up * (shut * 0.62 - lid.z * 0.55) - dn * (shut * 0.13 + lid.z * 0.25));
			float s = sin(a), k = cos(a); vec3 q = vec3(o.x, o.y * k - o.z * s, o.y * s + o.z * k) - o;
			VERTEX += vec3(dot(head_rows[0].xyz, q), dot(head_rows[1].xyz, q), dot(head_rows[2].xyz, q));
		}
	}
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec4 tri(sampler2D t, vec3 p, vec3 n, float m) {
	vec3 w = pow(abs(n), vec3(4.0)); w /= w.x + w.y + w.z;
	return texture(t, p.zy / m) * w.x + texture(t, p.xz / m) * w.y + texture(t, p.xy / m) * w.z;
}

void fragment() {
	vec3 n0 = normalize(NORMAL), px = dFdx(VERTEX), py = dFdy(VERTEX), rn = normalize(v_rn); vec3 p = v_rest;
	float mpp = cl_pixel(VERTEX, PROJECTION_MATRIX, VIEWPORT_SIZE.y);
	float lips = smoothstep(0.10, 0.95, v_b.z) * step(v_b.z, 1.5), nail = step(1.5, v_b.z), scalp = v_a.y, jaw = v_a.z, lobe = v_a.w;
	vec3 map = texture(face, UV).rgb / face_ref; vec3 c = tint * mix(vec3(1.0), clamp(map, 0.25, 1.7), mix(0.75, 0.45, lips));
	// blood near the surface, thin pale skin over bone, a sunburnt nose, a little unevenness everywhere
	float blot = cl_noise3(p * 34.0) * 0.6 + cl_noise3(p * 90.0) * 0.4;
	c *= mix(vec3(1.0), vec3(1.06, 0.83, 0.77), clamp(v_b.x * 0.75 + (blot - 0.5) * 0.35, 0.0, 1.0)); c = mix(c, c * vec3(1.05, 1.07, 1.02), v_b.y * 0.5);
	c *= 0.90 + 0.20 * blot; float spots = smoothstep(0.80, 0.90, cl_noise3(p * 520.0)) * smoothstep(0.45, 0.75, cl_noise3(p * 60.0 + 9.0)); c *= 1.0 - 0.07 * spots * smoothstep(0.001, 0.0003, mpp);
	c = mix(c, tint * vec3(0.80, 0.62, 0.64), lips * 0.6); c = mix(c, tint * vec3(1.12, 0.92, 0.88), nail * 0.8);
	// what grows out of it: the scalp's roots, a jaw shaved some days ago
	float root = smoothstep(0.55, 0.30, cl_noise3(p * vec3(1500.0, 1100.0, 1500.0))); root = mix(0.40, root, smoothstep(0.0008, 0.0002, mpp));
	c = mix(c, hair, clamp(scalp * 0.80 + scalp * root * 0.2, 0.0, 0.96)); c = mix(c, mix(c, hair * 1.8, 0.60), clamp(jaw * (0.42 + 0.45 * root), 0.0, 1.0));
	c = mix(vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), c, 0.72);      // a tone picked from a photograph has the light's own warmth in it: measured skin returns red, green and blue as 1, .6 and .4
	// pores and the lines between them, stretched into creases on the lips
	vec4 g = tri(pores, p, rn, 0.034), g2 = tri(pores, p + 0.31, rn, 0.0135); float k = pore_k * smoothstep(0.0009, 0.0002, mpp) * (1.0 - 0.7 * nail) * (1.0 - 0.6 * scalp);
	float h = (g.z - 0.72) * 0.00026 + (g2.z - 0.72) * 0.00010 + ((cl_noise3(p * 230.0) - 0.5) * 0.00012 + (cl_noise3(p * 480.0 + 5.0) - 0.5) * 0.00007) * (1.0 - lips);
	h += lips * 0.00007 * sin(p.x * 2500.0 + 7.0 * cl_noise3(p * vec3(420.0, 160.0, 420.0))) * (0.3 + 0.9 * cl_noise3(p * 260.0 + 3.0));
	vec3 n = cl_bend(n0, px, py, clamp(vec2(dFdx(h), dFdy(h)) * k * 2.4, -mpp * 0.7, mpp * 0.7));
	c *= mix(1.0, 0.86 + 0.14 * clamp(g.z * 1.35, 0.0, 1.1), k);
	float oil = clamp(wet + 0.35 * v_b.x * (1.0 - jaw) + 0.2 * smoothstep(0.02, 0.0, abs(p.x)) * smoothstep(1.60, 1.70, p.y), 0.0, 1.0);
	float r = mix(0.60, 0.44, oil) + 0.10 * (0.72 - g.z); r = mix(r, 0.40, lips); r = mix(r, 0.30, nail); r = mix(r, 0.75, scalp);
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz), ws = normalize((INV_VIEW_MATRIX * vec4(n0, 0.0)).xyz);
	float open = clamp(v_a.x, 0.04, 1.0) * (1.0 - 0.65 * scalp);
	v_bleed = clamp(vec3(0.0022, 0.0010, 0.00055) * v_b.w, vec3(0.022, 0.011, 0.006), vec3(0.18, 0.082, 0.045));      // how far light travels in each colour, against how sharply the skin turns
	LIGHT_VERTEX = VERTEX + n0 * 0.005;                 // lifted a little, or his own shadow cuts the light off where it should bleed round
	ALBEDO = c; ROUGHNESS = r; SPECULAR = 0.32 * open; NORMAL = n; v_n = n0; v_mat = vec4(r, open, lobe, scalp);
#if CL_LAND
	vec3 warm = cl_shade(ws, open, c), cool = cl_shade(wn, open, c); IRRADIANCE = vec4(vec3(warm.r * 1.05, mix(warm.g, cool.g, 0.6), cool.b * 0.97), 1.0);      // red light in the shade is a mean over more of the sky
	FOG = hl_haze(v_w, CAMERA_POSITION_WORLD);
#else
	AO = open;
#endif
	if (debug_view > 0.5) {
		ALBEDO = vec3(0.0); IRRADIANCE = vec4(0.0, 0.0, 0.0, 1.0); SPECULAR = 0.0;
		EMISSION = debug_view < 1.5 ? c : (debug_view < 2.5 ? wn * 0.5 + 0.5 : vec3(open, scalp, jaw));
		if (debug_view > 5.5) EMISSION = ws * 0.5 + 0.5;
		else if (debug_view > 3.5) { ALBEDO = vec3(1.0); EMISSION = vec3(0.0); }      // 4: the light term alone, 5: the sun on the smooth slope, on the pores, and how far red bleeds
	}
}

void light() {
	if (debug_view > 3.5 && debug_view < 5.5) {
		float a = dot(v_n, LIGHT), b = dot(NORMAL, LIGHT); vec3 w = v_bleed * bleed_k, s = vec3(a, mix(a, b, 0.55), b), x = clamp(s + w, vec3(0.0), 2.0 * w);
		DIFFUSE_LIGHT += debug_view < 4.5 ? (max(s - w, vec3(0.0)) + x * x / (4.0 * w)) * 0.5 : vec3(max(a, 0.0), max(b, 0.0), v_bleed.x) * 0.5;
	}
	if (debug_view < 0.5) {
		vec3 lc = LIGHT_COLOR * ATTENUATION, h = normalize(LIGHT + VIEW); float nv = max(dot(NORMAL, VIEW), 0.03), nl = dot(NORMAL, LIGHT), sl = dot(v_n, LIGHT), nh = clamp(dot(NORMAL, h), 0.0, 1.0), vh = clamp(dot(VIEW, h), 0.0, 1.0);
		// how far round the edge of the light each colour bleeds, and which slope it sees: red the smooth one, blue every pore
		vec3 w = v_bleed * bleed_k; vec3 s = vec3(sl, mix(sl, nl, 0.55), nl); vec3 x = clamp(s + w, vec3(0.0), 2.0 * w);
		vec3 d = max(s - w, vec3(0.0)) + x * x / (4.0 * w);      // the plain cosine, but rounded off within w of the edge
		d *= mix(1.0, v_mat.y, 0.2); float through = cl_sq(clamp(0.5 - 0.5 * dot(LIGHT, VIEW), 0.0, 1.0)) * v_mat.z * thin_k * (0.5 + 0.5 * clamp(-sl + 0.4, 0.0, 1.0));
		DIFFUSE_LIGHT += (d + vec3(1.1, 0.30, 0.13) * through) * lc / PI;
		float r = v_mat.x, f = 0.028 + 0.972 * cl_f(vh); float q = clamp(nl, 0.0, 1.0);
		float a = cl_d(nh, r) * cl_g(q, nv, r) * 0.72 + cl_d(nh, r * 0.62) * cl_g(q, nv, r * 0.62) * 0.28;
		SPECULAR_LIGHT += lc * a * f * q * mix(0.35, 1.0, v_mat.y);
		// down on the skin, seen against the sun
		SPECULAR_LIGHT += lc * ALBEDO * pow(1.0 - nv, 5.0) * pow(clamp(0.5 - 0.5 * dot(LIGHT, VIEW), 0.0, 1.0), 3.0) * clamp(nl * 0.7 + 0.45, 0.0, 1.0) * 0.55 * (1.0 - v_mat.w);
	}
}
