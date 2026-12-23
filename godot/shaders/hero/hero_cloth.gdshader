// The hero's clothes. A garment's shape is an average and a few dozen simulated shapes (tools/hero_cloth/bake.py), mixed here
// by hero_char.gd's amounts and carried by its own six bones a point; so are its two tangents (the normal is taken across them),
// the light its folds let in and how the weave is squeezed, which draws the wrinkles finer than the mesh.
shader_type spatial;
render_mode cull_disabled;

#include "res://shaders/hero/char_light.gdshaderinc"

uniform highp sampler2DArray shapes : filter_nearest, repeat_disable;   // a layer a shape (0: the average); three blocks: place and openness, one tangent and the other, each with half the squeeze
uniform highp sampler2D skins : filter_nearest, repeat_disable;         // bones and weights
uniform vec4 rows[66];                                                  // three rows a bone, rest to posed
uniform float amt[96];
uniform int count = 0;
uniform int wide = 128;
uniform int high = 1;

uniform int kind = 0;                    // 0 tunica, 1 braccae, 2 focale, 3 its loose end
uniform sampler2D weave : filter_linear_mipmap_anisotropic, repeat_enable;     // slope, light and dark, roughness
uniform float weave_m = 0.22;
uniform float weave_k = 1.0;
uniform sampler2D band : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // tablet-woven trim; height in alpha
uniform sampler2D round_ : source_color, filter_linear_mipmap_anisotropic, repeat_disable;   // the tapestry roundel
uniform vec3 dye : source_color = vec3(0.2, 0.36, 0.31);
uniform vec3 faded : source_color = vec3(0.33, 0.47, 0.40);
uniform vec3 sheen = vec3(0.016, 0.017, 0.015);
uniform float sheen_r = 0.42;
uniform float wrap = 0.12;
uniform float thin = 0.05;               // how much of the sun one layer lets through
uniform vec3 thin_col = vec3(1.0, 0.9, 0.7);
uniform float wave = 0.026;              // the finest wrinkles' length, metres
uniform float wave_k = 0.20;             // their steepest slope
uniform vec3 dust : source_color = vec3(0.56, 0.48, 0.36);
uniform float dusty = 0.5;
uniform float debug_view = 0.0;

varying vec4 v_trim;                     // metres to the garment's own edges: hem, cuff, neck (for the trousers outer seam, hem, waist)
varying vec3 v_along;                    // metres along them
varying vec2 v_sq;                       // how hard the weave is squeezed, along twice the angle it is squeezed at
varying float v_open;
varying float v_y;                       // height at rest
varying vec3 v_w;
varying vec3 v_n;                        // the shape's own normal, facing the eye
varying vec4 v_mat;                      // for light(): roughness, thickness left, fuzz, dust

void vertex() {
	int id = int(UV2.x + 0.5); ivec2 at = ivec2(id % wide, id / wide);
	vec3 p = VERTEX; vec4 t1 = vec4(1.0, 0.0, 0.0, 0.0), t2 = vec4(0.0, 0.0, -1.0, 0.0); float open = 1.0;
	v_y = VERTEX.y;
	if (IN_SHADOW_PASS) {
		for (int k = 0; k < count; k++) { p += texelFetch(shapes, ivec3(at, k + 1), 0).xyz * amt[k]; }
	} else {
		t1 = texelFetch(shapes, ivec3(at + ivec2(0, high), 0), 0); t2 = texelFetch(shapes, ivec3(at + ivec2(0, 2 * high), 0), 0); open = texelFetch(shapes, ivec3(at, 0), 0).w;
		for (int k = 0; k < count; k++) {
			float a = amt[k]; vec4 b = texelFetch(shapes, ivec3(at, k + 1), 0);
			p += b.xyz * a; open += b.w * a;
			t1 += texelFetch(shapes, ivec3(at + ivec2(0, high), k + 1), 0) * a;
			t2 += texelFetch(shapes, ivec3(at + ivec2(0, 2 * high), k + 1), 0) * a;
		}
	}
	vec4 j = texelFetch(skins, at, 0), a = texelFetch(skins, at + ivec2(0, high), 0), b = texelFetch(skins, at + ivec2(0, 2 * high), 0);
	int J[6] = int[](int(j.x), int(j.y), int(j.z), int(j.w), int(a.x), int(a.y)); float W[6] = float[](a.z, a.w, b.x, b.y, b.z, b.w);
	vec4 r0 = vec4(0.0), r1 = vec4(0.0), r2 = vec4(0.0);
	for (int k = 0; k < 6; k++) { int i = J[k] * 3; r0 += rows[i] * W[k]; r1 += rows[i + 1] * W[k]; r2 += rows[i + 2] * W[k]; }
	VERTEX = vec3(dot(r0, vec4(p, 1.0)), dot(r1, vec4(p, 1.0)), dot(r2, vec4(p, 1.0)));
	NORMAL = normalize(cross(vec3(dot(r0.xyz, t1.xyz), dot(r1.xyz, t1.xyz), dot(r2.xyz, t1.xyz)), vec3(dot(r0.xyz, t2.xyz), dot(r1.xyz, t2.xyz), dot(r2.xyz, t2.xyz))) + vec3(0.0, 1e-9, 0.0));
	v_sq = vec2(t1.w, t2.w); v_open = open; v_trim = vec4(CUSTOM0.x, CUSTOM0.z, CUSTOM1.x, UV2.y); v_along = vec3(CUSTOM0.y, CUSTOM0.w, CUSTOM1.y);
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// waves across the way the weave is squeezed, each cell's own phase, summed as turning arrows so the ridges join up:
// height and its slope along u and v, for a wave one unit high
vec3 wrinkles(vec2 uv, vec2 dir, float len, float seed) {
	float cell = len * 1.7; vec2 p = uv / cell + seed * vec2(3.7, 9.1); ivec2 i0 = ivec2(floor(p)); vec2 g = vec2(0.0); vec4 dg = vec4(0.0);
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			ivec2 c = i0 + ivec2(i, j); vec2 o = p - vec2(c) - hl_hash2(c); float w = exp(-2.4 * dot(o, o));
			float f = TAU / len * (0.82 + 0.36 * hl_hash(c + ivec2(91, 7)));
			float ph = f * cell * dot(o, dir) + TAU * hl_hash(c + ivec2(13, 57)); vec2 e = vec2(cos(ph), sin(ph)) * w;
			g += e; vec2 dw = -4.8 * o / cell;
			dg += vec4(e.x * dw - e.y * f * dir, e.y * dw + e.x * f * dir);
		}
	}
	float m = max(dot(g, g), 1e-4); vec2 dp = (g.x * dg.zw - g.y * dg.xy) / m; float a = smoothstep(0.02, 0.35, sqrt(m));
	float c = g.x / sqrt(m), s = g.y / sqrt(m), r = 0.5 + 0.5 * c;
	return vec3(r * r, -r * s * dp) * a;                    // round ridges, wider hollows
}

float dash(float x, float step_, float duty) { float t = abs(fract(x / step_) - 0.5) * 2.0; return smoothstep(1.0 - duty - 0.25, 1.0 - duty + 0.25, 1.0 - t); }

void fragment() {
	vec3 n0 = normalize(NORMAL), px = dFdx(VERTEX), py = dFdy(VERTEX); vec2 ux = dFdx(UV), uy = dFdy(UV);
	float mpp = max(length(ux), length(uy));                 // metres a pixel on the cloth
	float mpv = length(VERTEX) * 2.0 / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
	vec2 dh = vec2(0.0); float h = 0.0;                      // slope along the screen's steps; height of the small sewn things
	// ---- wrinkles
	float ang = 0.5 * atan(v_sq.y, v_sq.x + 1e-6); vec2 dir = vec2(-sin(ang), cos(ang));
	float sq = smoothstep(0.17, 0.55, length(v_sq));
	vec3 a1 = wrinkles(UV, dir, wave, 0.0), a2 = wrinkles(UV, dir, wave * 0.47, 1.0);
	float k1 = wave_k * wave / TAU * 1.6 * sq * smoothstep(0.7, 0.2, mpp / wave), k2 = wave_k * 0.6 * wave * 0.47 / TAU * 1.6 * sq * smoothstep(0.7, 0.2, mpp / (wave * 0.47));
	vec2 sl = a1.yz * k1 + a2.yz * k2; float hollow = 1.0 - sq * (0.20 * (1.0 - a1.x) + 0.12 * (1.0 - a2.x));
	// ---- the weave
	vec2 wuv = vec2(UV.x, -UV.y) / weave_m + UV2.y * vec2(0.37, 0.61); vec4 w = texture(weave, wuv); vec2 nx = (w.xy * 2.0 - 1.0) * weave_k;
	sl += -nx; float thread = w.z * 2.0;
	dh += vec2(dot(sl, ux), dot(sl, uy));
	// ---- colour: dyed in the wool, so no two yarns quite match; bleached where the sun lies on it
	float mott = hl_fbm(UV * 7.0 + UV2.y * 5.0, 3), fine = hl_vnoise(UV * vec2(900.0, 260.0)) * 0.5 + hl_vnoise(UV * vec2(260.0, 900.0) + 31.0) * 0.5;
	float up = smoothstep(1.05, 1.52, v_y); vec3 c = mix(dye, faded, clamp(0.10 + 0.55 * up * (0.5 + mott) + 0.45 * (mott - 0.5) + 0.10 * (a1.x - 0.35) * sq, 0.0, 1.0));
	float near = smoothstep(0.0016, 0.0003, mpp); c *= mix(1.0, 0.72 + 0.56 * fine, 0.55 * near); c *= mix(0.94, clamp(thread, 0.3, 1.7), 0.75);
	float r = 0.62 + 0.38 * w.w, fuzz = 1.0, orn = 0.0;
	float edge = 9.0;
	if (kind == 0) {
		float hem = v_trim.x, cuff = v_trim.y, neck = v_trim.z, au = abs(UV.x); edge = min(hem, min(cuff, neck));
		vec2 b = vec2(0.0); float in_ = 0.0;
		// the two stripes a man of standing wears down his tunica, the bands at hem and wrist, the facing at the neck, two roundels
		float cv = (au - 0.142) / 0.0125; if (abs(cv) < 1.0 && hem > 0.058 && v_trim.w < 1.5) { b = vec2(cv * 0.5 + 0.5, -UV.y / 0.040); in_ = 1.0; }
		float hb = (hem - 0.040) / 0.0165; if (abs(hb) < 1.0) { b = vec2(hb * 0.5 + 0.5, v_along.x / 0.0528); in_ = 1.0; }
		float cb = (cuff - 0.032) / 0.0150; if (abs(cb) < 1.0) { b = vec2(cb * 0.5 + 0.5, v_along.y / 0.048); in_ = 1.0; }
		float nb = (neck - 0.0125) / 0.0085; if (abs(nb) < 1.0) { b = vec2(nb * 0.5 + 0.5, v_along.z / 0.0272); in_ = 1.0; }
		vec2 e = fwidth(UV); vec4 t = textureLod(band, b, min(log2(max(max(e.x, e.y) / 0.000069, 1.0)), 6.0));
		vec2 ro = (vec2(au, UV.y) - vec2(0.262, 0.690)) / 0.062; float ri = step(length(ro), 1.0) * (1.0 - in_);
		vec4 rt = textureLod(round_, vec2(ro.x, -ro.y) * 0.5 + 0.5, min(log2(max(max(e.x, e.y) / 0.000242, 1.0)), 6.0));
		orn = max(in_, ri * rt.a); vec3 oc = mix(rt.rgb, t.rgb, in_);
		// sewn on: a sunk stitch line either side
		float side = min(min(abs(abs(cv) - 1.0) * 0.0125 + (hem > 0.058 ? 0.0 : 1.0), abs(abs(hb) - 1.0) * 0.0165), min(abs(abs(cb) - 1.0) * 0.0150, abs(abs(nb) - 1.0) * 0.0085)); side = min(side, abs(length(ro) - 1.0) * 0.062);
		float sew = exp(-side * side / 6e-7); c = mix(c, oc * (0.86 + 0.28 * thread * 0.5) * mix(vec3(1.0), vec3(1.05, 0.98, 0.90), up), orn); h += (orn * 0.0009 + orn * (in_ * t.a + (1.0 - in_) * 0.5) * 0.00035) - sew * 0.0006; c *= 1.0 - 0.45 * sew;
		// hems: turned under and stitched down
		float st = exp(-pow((hem - 0.0185) / 0.0007, 2.0)) * dash(v_along.x, 0.0062, 0.62); h -= st * 0.0005; c = mix(c, c * 0.55, st * 0.6);
		r = mix(r, 0.80, orn);
	} else if (kind == 1) {
		float seam = v_trim.x; edge = v_trim.z; h += 0.0011 * exp(-pow(seam / 0.0035, 2.0)); c *= 1.0 - 0.35 * exp(-pow((seam - 0.0050) / 0.0011, 2.0));
		float st = exp(-pow((seam - 0.0085) / 0.0006, 2.0)) * dash(UV.y, 0.0050, 0.6); c *= 1.0 - 0.35 * st; h -= st * 0.0004;
	} else {
		edge = min(v_trim.x, v_trim.y);
		float line = (kind == 2) ? edge : v_trim.y; float s1 = exp(-pow((line - 0.017) / 0.0022, 2.0)), s2 = exp(-pow((line - 0.0245) / 0.0010, 2.0)); c = mix(c, vec3(0.62, 0.52, 0.37), 0.8 * max(s1, s2 * 0.8));
		if (kind == 3) {                                      // woven bars, then its own warp ends, knotted
			float d = v_trim.x; float bar = max(exp(-pow((d - 0.085) / 0.006, 2.0) * 1.0), max(exp(-pow((d - 0.104) / 0.0022, 2.0)), exp(-pow((d - 0.066) / 0.0022, 2.0)))); c = mix(c, vec3(0.62, 0.52, 0.37), 0.85 * bar);
		}
	}
	// the edge itself is a fold two layers thick, not the end of a sheet
	h -= 0.0016 * exp(-edge / 0.0018);
	dh += vec2(dFdx(h), dFdy(h)) * smoothstep(0.0045, 0.0012, mpp);
	vec3 n = cl_bend(n0, px, py, dh);
	// ---- dust, from the ground up
	float low = smoothstep(0.95, 0.30, v_y) * dusty; float du = clamp(low * (0.35 + 1.1 * hl_fbm(UV * 16.0 + 3.0, 3)) * (0.7 + 0.6 * thread * 0.5), 0.0, 0.8); c = mix(c, dust * (0.7 + 0.3 * thread * 0.5), du * 0.55);
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float open = clamp(v_open, 0.03, 1.0) * hollow; if (!FRONT_FACING) { open *= 0.45; }
	LIGHT_VERTEX = VERTEX + n0 * 0.004;
	ALBEDO = c; ROUGHNESS = r; SPECULAR = 0.18 * open; NORMAL = n; v_n = n0;
	float nv0 = clamp(dot(n0, VIEW), 0.0, 1.0); float line = cl_outline(nv0, mpv);
	v_mat = vec4(r, open, exp(-pow(line / 0.0034, 2.0)) * (1.0 - 0.5 * orn), du);
#if CL_LAND
	IRRADIANCE = vec4(cl_shade(wn, open, c), 1.0);
	FOG = hl_haze(v_w, CAMERA_POSITION_WORLD);
#else
	AO = open;
#endif
	if (debug_view > 0.5) {
		ALBEDO = vec3(0.0); IRRADIANCE = vec4(0.0, 0.0, 0.0, 1.0); SPECULAR = 0.0;
		EMISSION = debug_view < 1.5 ? c : (debug_view < 2.5 ? wn * 0.5 + 0.5 : (debug_view < 3.5 ? vec3(open) : vec3(sq, a1.x * sq, 0.0)));
	}
}

void light() {
	if (debug_view < 0.5) {
		vec3 h = normalize(LIGHT + VIEW); float nl = dot(NORMAL, LIGHT), g = dot(v_n, LIGHT), nv = max(dot(NORMAL, VIEW), 0.03), nh = clamp(dot(NORMAL, h), 0.0, 1.0);
		vec3 lc = LIGHT_COLOR * ATTENUATION; float x = clamp((nl + wrap) / (1.0 + wrap), 0.0, 1.0); float d = pow(x, 1.4) * (1.0 + wrap) * 0.93;
		d *= mix(1.0, v_mat.y, 0.25);                        // a fold hides part of the sun's face too
		float thru = thin * smoothstep(-0.05, 0.75, -g) * v_mat.y;
		DIFFUSE_LIGHT += (vec3(d) + thin_col * thru * 3.0) * lc / PI;
		float back = pow(clamp(0.5 - 0.5 * dot(LIGHT, VIEW), 0.0, 1.0), 3.0); float up = clamp(nl * 0.6 + 0.5, 0.0, 1.0);
		SPECULAR_LIGHT += lc * (sheen * cl_sheen(nh, clamp(nl, 0.0, 1.0), nv, sheen_r) * clamp(nl + 0.1, 0.0, 1.0) + ALBEDO * v_mat.z * up * (0.05 + 0.55 * back) * 0.6);
	}
}
