// Scanned rock lying in the hero ground: the scan gives the relief and the light and dark, the wall's own bands give the
// colour, and where it meets the turf it darkens, takes soil and moss, and blades stand against it.
// Each is a node of its own and carries nothing but its place: from that come its number, how mossy it is, whether it is let
// into the wall below the rim, and how much of its foot takes soil and shade.
shader_type spatial;
render_mode cull_disabled;       // a joint in a scan is open: what is seen through it is rock, not nothing

#include "ground_light.gdshaderinc"
#include "ground_maps.gdshaderinc"
#include "rock_strata.gdshaderinc"
#include "ground_sward.gdshaderinc"

uniform sampler2DArray scan_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray scan_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float layer = 0.0;
uniform vec3 extent = vec3(1.0);                 // the model's width, height and depth, metres
uniform float debug_view = 0.0;
varying vec3 v_w;
varying vec3 v_n;
varying vec3 v_l;
varying flat vec4 v_c;

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	vec3 s = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	v_l = VERTEX * s;
	vec3 o = MODEL_MATRIX[3].xyz;
	vec2 h = hl_hash2(ivec2(floor(o.xz * 97.0)));
	float tall = dot(abs(vec3(MODEL_MATRIX[0].y, MODEL_MATRIX[1].y, MODEL_MATRIX[2].y)), extent);
	v_c = vec4(h.x, 0.30 + 0.30 * h.y, step(o.y, 12.0), clamp(0.20 * tall, 0.015, 0.20));
}

void fragment() {
	vec3 eye = CAMERA_POSITION_WORLD;
	float dist = distance(v_w, eye);
	vec3 n = normalize(v_n) * (FRONT_FACING ? 1.0 : -1.0);
	vec3 dxw = dFdx(v_w), dyw = dFdy(v_w);
	float px = max(length(dxw), length(dyw));
	vec4 sc = texture(scan_c, vec3(UV, layer)), sn = texture(scan_n, vec3(UV, layer));
	// the scan's own frame, from the way its picture lies on the surface
	vec2 du = dFdx(UV), dv = dFdy(UV);
	vec3 pa = cross(dyw, n), pb = cross(n, dxw);
	float det = dot(dxw, pa);
	vec3 T = (pa * du.x + pb * dv.x) * sign(det), B = (pa * du.y + pb * dv.y) * sign(det);
	float inv = 1.0 / sqrt(max(max(dot(T, T), dot(B, B)), 1e-20));
	vec2 t = (sn.xy * 2.0 - 1.0) * 1.15;
	vec3 wn = normalize(n + (T * t.x - B * t.y) * inv);
	// which way the face really looks: a rounded normal would lay a picture on it from the wrong side, and smear it
	vec3 gn = cross(dyw, dxw);
	gn *= sign(dot(gn, n) + 1e-9);
	gn = normalize(n * 0.22 + gn / max(length(gn), 1e-12));
	if (UV.x > 1.5) {
		// the sides no scan shows (bake_rocks.py close): the wall's own stone, broken flat
		vec3 at = v_w + v_c.x * 37.0;
		Rk s = rk_tri(0.0, at, at.y, gn, 2.9, dxw, dyw, dxw.y, dyw.y);
		sc = vec4(s.c, s.h); sn = vec4(0.5, 0.5, 1.0, s.ao);
		n = normalize(mix(n, gn, 0.65));
		wn = normalize(n + s.n * 1.3);
	}

	// bands: a face still in place carries the wall's, a fallen block its own
	float f = mix(v_l.y + v_c.x * 90.0 + v_l.x * 0.15, v_w.y + 0.21 * v_w.z - 0.12 * v_w.x, v_c.z);
	vec4 band = rk_bands(mix(v_l + v_c.x * 311.0, v_w, v_c.z), f, px);
	float ls = dot(sc.rgb, vec3(0.333));
	float near = 1.0 - smoothstep(5.0, 28.0, dist);
	vec3 c = mix(rk_mid, band.rgb, 0.72) * (0.35 + 0.65 * ls / 0.29);
	c = mix(c, sc.rgb * (dot(c, vec3(0.333)) / max(ls, 0.02)), 0.42);
	float ao = sn.a;
	if (near > 0.01) {
		// nearer than the scan was taken: the stone's grain, and the small breaks that weather makes across it
		Rk g = rk_tri(1.0, v_w + v_c.x * 7.0, v_w.y, gn, 1.3, dxw, dyw, dxw.y, dyw.y);
		Rk j = rk_tri(0.0, v_w + v_c.x * 11.0, v_w.y + 0.37, gn, 1.05, dxw, dyw, dxw.y, dyw.y);
		c *= mix(1.0, dot(g.c, vec3(0.333)) / 0.28, 0.45 * near) * mix(1.0, dot(j.c, vec3(0.333)) / 0.30, 0.55 * near);
		wn = normalize(wn + (g.n * 0.55 + j.n * 1.05) * near);
		ao *= mix(1.0, j.ao * mix(0.55, 1.0, smoothstep(0.12, 0.50, j.h)), 0.85 * near);
	}
	// lichen on what the weather reaches, moss in the hollows of the upper side
	float lm = hl_fbm(vec2(v_l.x + v_l.z * 0.8, v_l.y - v_l.z * 0.5) * 1.3 + v_c.x * 40.0, 4);
	float up = clamp(wn.y * 0.75 + 0.35, 0.0, 1.0);
	float li = smoothstep(0.60, 0.70, lm + 0.14 * up + 0.10 * (sc.a - 0.5)) * (1.0 - 0.5 * band.a);
	c = mix(c, rk_lichen * (0.40 + 1.1 * ls), li * 0.60);
	c = mix(c, rk_gold * (0.40 + 1.1 * ls), smoothstep(0.66, 0.74, hl_vnoise(v_l.xz * 5.1 + v_l.y * 3.0 + v_c.x * 17.0) * 0.4 + lm * 0.6) * 0.55 * near);
	float crisp = 1.0 - smoothstep(6.0, 15.0, dist);
	if (crisp > 0.01) {
		vec3 q = abs(gn);
		vec2 u = (q.y > q.x && q.y > q.z ? v_w.xz : (q.x > q.z ? v_w.zy : v_w.xy)) + v_c.x * 53.0;
		vec2 cr = rk_crust(u, 0.62 * smoothstep(0.40, 0.66, lm + 0.10 * up), px) * crisp;
		vec3 lc = mix(rk_lichen * 0.92, mix(vec3(0.50, 0.50, 0.44), rk_gold, step(0.72, hl_vnoise(u * 5.3))), step(0.55, hl_vnoise(u * 3.1 + 40.0)));
		c = mix(c, lc * (0.55 + 0.75 * ls), cr.x * 0.72);
		c *= 1.0 - 0.30 * cr.y;
	}
	// dust and crumbs of soil lie where the top holds them
	float dust = smoothstep(0.52, 0.86, wn.y) * smoothstep(0.34, 0.62, 0.5 * hl_vnoise(v_l.xz * 2.3 + v_c.x * 23.0) + 0.5 * (1.0 - sc.a)) * (1.0 - v_c.z);
	c = mix(c, textureLod(soil_c, vec3(0.5, 0.5, 2.0), 9.0).rgb * (0.95 + 0.5 * ls), dust * 0.55);
	float ms = smoothstep(0.55, 0.75, (1.0 - ao) * 0.55 + (1.0 - sc.a) * 0.35 + 0.45 * hl_vnoise(v_l.xz * 1.9 + v_c.x * 9.0) * up + 0.25 * v_c.y - 0.12) * smoothstep(0.15, 0.6, wn.y) * v_c.y;

	float gone = 1.0, sky = clamp(0.55 + 0.45 * n.y, 0.1, 1.0), bou = 0.5 - 0.5 * n.y;
	if (v_c.z < 0.5) {
		vec2 p = v_w.xz;
		float k = hg_core(p);
		float h = v_w.y - hg_height(p);
		float foot = max(v_c.w, 0.01);
		float dirt = 1.0 - smoothstep(0.0, foot, h + foot * (0.6 * (sc.a - 0.5) + 0.5 * (lm - 0.5)));
		vec4 so = textureGrad(soil_c, vec3(p / 1.9, 4.0), dxw.xz / 1.9, dyw.xz / 1.9);
		vec3 dry = gr_colour(gr_drift(p, hg_cover(p, k, 3.0)));
		c = mix(c, so.rgb * 0.9, ms * 0.9);
		c = mix(c, mix(so.rgb, dry * 0.62, 0.6), dirt * 0.62);
		gone = mix(0.50, 1.0, smoothstep(-0.02, foot * 1.4, h));
		sky *= mix(0.60, 1.0, smoothstep(0.0, foot * 3.0, h));
	} else {
		sky = clamp(0.36 + 0.40 * n.y, 0.06, 0.8);
		bou *= 0.8;
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ALBEDO = clamp(c, vec3(0.012), vec3(0.85)) * mix(1.0, gone, 0.45);
	ROUGHNESS = 0.92;
	SPECULAR = 0.2;
	IRRADIANCE = vec4(hl_shade(wn, sky * ao * gone, bou * 0.58 * gone * mix(1.0, ao, 0.5)), 1.0);
	FOG = hl_haze(v_w, eye);
	if (debug_view > 0.5) { ALBEDO = vec3(0.0); EMISSION = debug_view < 1.5 ? c : (debug_view < 2.5 ? wn * 0.5 + 0.5 : vec3(ms, li, 0.0)); IRRADIANCE = vec4(0.0, 0.0, 0.0, 1.0); }
}

void light() {
	float nl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	DIFFUSE_LIGHT += nl * ATTENUATION * LIGHT_COLOR / PI;
	vec3 h = normalize(LIGHT + VIEW);
	SPECULAR_LIGHT += pow(max(dot(NORMAL, h), 0.0), 18.0) * 0.05 * nl * ATTENUATION * LIGHT_COLOR / PI;
}
