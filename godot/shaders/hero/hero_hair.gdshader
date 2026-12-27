// The hero's hair: every strand a ribbon turned to the eye, no thinner than a pixel, lit as a fibre: a pale gleam off its scales,
// a second, tinted and nearer the root, from light that went in and out again, and light straight through when the sun is behind.
shader_type spatial;
render_mode cull_disabled;

#include "res://shaders/hero/char_light.gdshaderinc"

uniform float thick = 0.00006;           // a strand's half width, metres
uniform float least = 0.55;              // and never fewer than this many pixels of half width, seen from afar
uniform float least_near = 0.30;         // nor than this many close up, where there are strands enough to the pixel
uniform vec3 root_c : source_color = vec3(0.10, 0.075, 0.055);
uniform vec3 tip_c : source_color = vec3(0.24, 0.17, 0.115);
uniform float vary = 0.35;
uniform float gleam = 1.0;
uniform float shadowed = 1.0;            // how dark the mass of it is inside
uniform vec3 under : source_color = vec3(0.11, 0.08, 0.06);     // what is behind a strand: one drawn wider than it is lets that much of it through
uniform bool lash = false;               // these go with the lids
uniform vec4 lid = vec4(0.0); uniform vec3 eye0 = vec3(0.0); uniform vec3 eye1 = vec3(0.0); uniform float eye_r = 0.0125; uniform vec4 head_rows[3];
uniform float debug_view = 0.0;

varying vec3 v_t; varying vec4 v_a; varying vec3 v_nn; varying vec3 v_w; varying float v_lock; varying float v_cover;

void vertex() {
	vec4 a = CUSTOM0; vec3 t = normalize(NORMAL), n = normalize(TANGENT.xyz);     // carried by the bones as normal and tangent
	if (lash) {
		vec3 o = VERTEX - vec3(head_rows[0].w, head_rows[1].w, head_rows[2].w); vec3 p = head_rows[0].xyz * o.x + head_rows[1].xyz * o.y + head_rows[2].xyz * o.z;      // back to where it is at rest
		vec3 q = cl_lids(p, eye0, eye_r, lid.x, lid.z, true) + cl_lids(p, eye1, eye_r, lid.y, lid.z, true);
		VERTEX += vec3(dot(head_rows[0].xyz, q), dot(head_rows[1].xyz, q), dot(head_rows[2].xyz, q));
	}
	vec3 eye = IN_SHADOW_PASS ? normalize((inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 1.0, 0.0)).xyz) : normalize((inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz - VERTEX);
	vec3 side = normalize(cross(t, eye) + 1e-6); float w = thick * mix(1.0, 0.45, a.x * a.x);
	v_cover = 1.0;
	if (IN_SHADOW_PASS) { w = max(w, 0.00035); }
	else { float px = cl_pixel((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, PROJECTION_MATRIX, VIEWPORT_SIZE.y); px *= mix(least_near, least, smoothstep(0.00035, 0.0013, px)); v_cover = min(1.0, w / px); w = max(w, px * mix(1.0, 0.6, a.x)); }
	VERTEX += side * (a.y * 2.0 - 1.0) * w;
	v_t = (MODELVIEW_MATRIX * vec4(t, 0.0)).xyz; v_nn = (MODELVIEW_MATRIX * vec4(n, 0.0)).xyz; NORMAL = n; v_a = vec4(a.xyz, mix(1.0, mix(0.22, 1.0, smoothstep(0.0, 0.8, a.x)) * mix(0.45, 1.0, clamp(a.w, 0.0, 1.0)), shadowed)); v_lock = CUSTOM1.x; v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float own = clamp(v_cover * 2.0, 0.30, 1.0); vec3 n = normalize(v_nn); float rnd = mix(0.5, v_a.z, own); vec3 c = mix(root_c, tip_c, clamp(v_a.x * 0.75 + (v_lock - 0.5) * vary + (rnd - 0.5) * vary * 1.3, 0.0, 1.0)); c = mix(under, c * (0.75 + 0.5 * rnd), own);
	float open = v_a.w;                                  // less light toward the root and in under the other hair
	LIGHT_VERTEX = VERTEX + n * 0.007;                   // shadows of other things only: strand on strand is what `open` stands for
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz); ALBEDO = c; ROUGHNESS = 0.55; SPECULAR = 0.0; NORMAL = n;
#if CL_LAND
	IRRADIANCE = vec4(cl_shade(wn, open, c), 1.0); FOG = hl_haze(v_w, CAMERA_POSITION_WORLD);
	vec3 t = normalize((INV_VIEW_MATRIX * vec4(v_t, 0.0)).xyz), v = normalize(v_w - CAMERA_POSITION_WORLD); vec3 rf = normalize(reflect(v, normalize(wn - t * dot(wn, t)))); EMISSION = hl_shade(rf, 1.0, 0.0) * 0.030 * open * gleam;
#else
	AO = open;
#endif
	if (debug_view > 0.5) { ALBEDO = vec3(0.0); EMISSION = debug_view < 1.5 ? c : (debug_view < 2.5 ? wn * 0.5 + 0.5 : vec3(open)); IRRADIANCE = vec4(0.0, 0.0, 0.0, 1.0); }
}

void light() {
	if (debug_view < 0.5) {
		vec3 t = normalize(v_t), n = normalize(v_nn); float tl = dot(t, LIGHT), tv = dot(t, VIEW); float sl = sqrt(max(1.0 - tl * tl, 0.0)), sv = sqrt(max(1.0 - tv * tv, 0.0));
		float nl = dot(n, LIGHT); vec3 lc = LIGHT_COLOR * ATTENUATION; float open = v_a.w; float face_ = clamp(nl * 0.75 + 0.35, 0.0, 1.0);
		DIFFUSE_LIGHT += vec3(sl * 0.62 * face_ * (0.35 + 0.65 * open)) * lc / PI;
		float jit = (v_a.z - 0.5) * 0.16 * clamp(v_cover * 2.0, 0.0, 1.0); float a = asin(clamp(tl, -1.0, 1.0)) + asin(clamp(tv, -1.0, 1.0));          // zero where the light mirrors along the strand
		float g1 = exp(-cl_sq((a + 0.10 + jit) / 0.15)), g2 = exp(-cl_sq((a - 0.17 + jit) / 0.30));
		float cosphi = dot(normalize(LIGHT - t * tl + 1e-5), normalize(VIEW - t * tv + 1e-5)); float half_ = sqrt(clamp(0.5 + 0.5 * cosphi, 0.0, 1.0)); float back = pow(clamp(0.5 - 0.5 * cosphi, 0.0, 1.0), 4.0);
		float own = clamp(v_cover * 2.0, 0.30, 1.0);          // a gleam is as wide as its strand, not as the pixels it is drawn on
		SPECULAR_LIGHT += lc * own * gleam * open * face_ * (vec3(0.060) * g1 * half_ + sqrt(ALBEDO) * 0.075 * g2 * half_);
		SPECULAR_LIGHT += lc * own * open * sqrt(ALBEDO) * exp(-cl_sq(a / 0.42)) * back * 0.32 * clamp(nl * 0.6 + 0.75, 0.0, 1.0);
	}
}
