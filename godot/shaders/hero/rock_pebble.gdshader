// Loose stones round the camera, scanned shapes cut small (bake_rocks.py). One instance is one cell of the land
// (ground_scatter pb_stone); the ground under them draws the same stones' feet and shade. They lie flat, a third to two
// thirds of them in the soil, and wear its dust: the land's colour first, their own second.
shader_type spatial;
render_mode cull_back, skip_vertex_transform, specular_disabled;

#include "ground_light.gdshaderinc"
#include "ground_maps.gdshaderinc"
#include "rock_strata.gdshaderinc"
#include "ground_scatter.gdshaderinc"

uniform sampler2DArray scan_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray scan_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 eye_pos;
instance uniform float octave = 0.0;
instance uniform vec3 reach = vec3(-1.0, 9.0, 1.0);     // metres from the eye this level is drawn from and to; 1: none after it
varying vec3 v_w;
varying vec3 v_n;
varying flat vec4 v_h;          // its number, path, slab, how far it stands out of the soil in metres
varying float v_y;

void vertex() {
	vec2 r = MODEL_MATRIX[3].xz;
	int o = int(octave + 0.5);
	ivec2 c = ivec2(floor(r / PB_CELL[o]));
	float k = hg_core(r);
	float path = hg_cover(r, k, 0.0), slab = hg_cover(r, k, 9.0);
	vec4 t = pb_stone(c, o, pb_many(r, path, hg_cover(r, k, 1.0), hg_cover(r, k, 4.0), slab, hg_cover(r, k, 10.0)));
	float d = distance(t.xy, eye_pos.xz) * (0.85 + 0.3 * t.w);
	float size = t.z * step(0.52, hg_cover(r, k, 7.0)) * step(reach.x, d) * step(d, reach.y) * (1.0 - reach.z * smoothstep(reach.y * 0.7, reach.y, d));
	if (size < 0.001) {
		VERTEX = vec3(0.0); NORMAL = vec3(0.0, 1.0, 0.0);
		v_w = vec3(0.0); v_n = vec3(0.0, 1.0, 0.0); v_h = vec4(0.0); v_y = 0.0;
	} else {
		float a = t.w * 6.2832 * 7.0, f1 = fract(t.w * 5.31), f2 = fract(t.w * 9.77), f3 = fract(t.w * 23.1);
		vec3 q = vec3(0.92 + 0.30 * f1, 0.52 + 0.36 * f2, 0.74 + 0.24 * f3);
		vec3 up = normalize(hg_normal(t.xy, 0.25) + vec3(f1 - 0.5, 0.0, f2 - 0.5) * 0.34);
		vec3 x = normalize(cross(up, vec3(-sin(a), 0.0, cos(a)))), z = cross(x, up);
		mat3 m = mat3(x, up, z);
		vec3 l = VERTEX * q * size;
		float sink = mix(-0.12, 0.20, f3) * size;       // where its middle lies, below or above the soil
		vec3 w = m * l + up * sink;
		float y = hg_height(t.xy);
		v_y = w.y;
		v_w = vec3(t.x, y, t.y) + w;
		v_n = normalize(m * (NORMAL / q));
		v_h = vec4(t.w, path, slab, size);
		VERTEX = (VIEW_MATRIX * vec4(v_w, 1.0)).xyz;
		NORMAL = (VIEW_MATRIX * vec4(v_n, 0.0)).xyz;
	}
}

void fragment() {
	vec3 n = normalize(v_n);
	vec3 dxw = dFdx(v_w), dyw = dFdy(v_w);
	vec4 sc = texture(scan_c, vec3(UV, 3.0)), sn = texture(scan_n, vec3(UV, 3.0));
	vec2 du = dFdx(UV), dv = dFdy(UV);
	vec3 pa = cross(dyw, n), pb = cross(n, dxw);
	float det = dot(dxw, pa);
	vec3 T = (pa * du.x + pb * dv.x) * sign(det), B = (pa * du.y + pb * dv.y) * sign(det);
	float inv = 1.0 / sqrt(max(max(dot(T, T), dot(B, B)), 1e-20));
	vec2 t = sn.xy * 2.0 - 1.0;
	vec3 wn = normalize(n + (T * t.x - B * t.y) * inv);
	float ls = dot(sc.rgb, vec3(0.333)) / 0.29;
	vec3 c = mix(rk_mid, rk_pale, smoothstep(0.55, 0.95, v_h.x));
	c = mix(c, rk_dark, step(0.86, fract(v_h.x * 3.1)) * 0.7);
	c = mix(c, rk_pink, step(0.80, fract(v_h.x * 7.9)) * 0.6);
	// the soil it lies in, averaged: earth on the path, the slabs' crumbs on the shelf
	vec3 soil = textureLod(soil_c, vec3(v_w.xz * 0.47, mix(3.0, 2.0, step(0.5, v_h.y))), 6.5).rgb * (0.80 + 0.40 * hl_fbm(v_w.xz * 0.035 + 5.0, 3));
	c = mix(c, soil, mix(0.66, 0.40, v_h.z));
	c *= 0.42 + 0.58 * ls;
	// dust settles on top; the foot is damp and dark
	float up = clamp(wn.y, 0.0, 1.0);
	c = mix(c, soil * 1.08, 0.25 * up * up);
	float low = smoothstep(-0.05, 0.55, v_y / max(v_h.w, 0.001));
	c *= mix(0.55, 1.0, low);
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ALBEDO = c;
	ROUGHNESS = 0.95;
	SPECULAR = 0.0;
	IRRADIANCE = vec4(hl_shade(wn, mix(0.30, 1.0, low) * clamp(0.60 + 0.4 * wn.y, 0.0, 1.0) * sn.a, 0.16 * (1.0 - 0.5 * up)), 1.0);
	FOG = hl_haze(v_w, CAMERA_POSITION_WORLD);
}

void light() {
	DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI;
}
