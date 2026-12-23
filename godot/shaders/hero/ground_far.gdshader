// The land beyond: the rift's floor stepping down to Xanadu's lake, the plateau behind, the ranges. COLOR: sky seen, how
// green, water, sunlit land faced. CUSTOM0: the horizon at four bearings.
shader_type spatial;
render_mode cull_back;

#include "ground_light.gdshaderinc"
#include "rock_strata.gdshaderinc"
#include "ground_sward.gdshaderinc"

uniform vec3 fr_wood : source_color = vec3(0.27, 0.31, 0.22);
uniform vec3 fr_field : source_color = vec3(0.52, 0.52, 0.37);
uniform vec3 fr_dry : source_color = vec3(0.68, 0.60, 0.44);
uniform vec3 fr_water : source_color = vec3(0.10, 0.16, 0.19);
varying vec3 v_w;
varying vec3 v_n;
varying vec4 v_hor;
varying float v_sun;
varying float v_wat;

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_n = NORMAL;
	v_hor = CUSTOM0;
}

void fragment() {
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 n = normalize(v_n);
	vec2 p = v_w.xz;
	float dist = distance(v_w, eye);
	float px = max(length(dFdx(p)), length(dFdy(p)));
	v_sun = hl_far_sun(v_hor) * hl_cloud_shade(p, dist);
	float a = hl_fbm(p * 0.0011 + 3.0, 4), b = hl_fbm(p * 0.006 + 9.0, 3);
	float k1 = 1.0 - smoothstep(20.0, 90.0, px), k2 = 1.0 - smoothstep(4.0, 18.0, px);
	float d = mix(0.5, hl_vnoise(p * 0.031), k1), e = mix(0.5, hl_vnoise(p * 0.14 + 5.0), k2);
	float steep = 1.0 - n.y;
	float green = clamp(COLOR.g * 0.8 + 0.35 * (a - 0.5) - steep * 0.6 + 0.25 * (COLOR.r - 0.8), 0.0, 1.0);
	vec3 c = mix(fr_dry, fr_field, smoothstep(0.25, 0.55, green + 0.3 * (b - 0.5)));
	float wood = smoothstep(0.50, 0.62, green + 0.45 * (b - 0.5) + 0.30 * (d - 0.5));
	c = mix(c, fr_wood * (0.55 + 0.9 * e), wood);
	c *= 0.66 + 0.40 * d + 0.32 * e;
	// watercourses: pale gravel in the folds of the floor
	float w1 = abs(hl_vnoise(p * vec2(0.00052, 0.00090) + 0.8 * vec2(a, b) + 40.0) - 0.5);
	c = mix(c, vec3(0.42, 0.40, 0.36), (1.0 - smoothstep(0.006, 0.014 + px * 0.0006, w1)) * 0.55 * k1);
	float rock = smoothstep(0.16, 0.34, steep + 0.12 * (d - 0.5));
	vec4 band = rk_bands(v_w, v_w.y + 0.21 * v_w.z - 0.12 * v_w.x, max(px, 1.0));
	c = mix(c, band.rgb * (0.65 + 0.6 * d), rock);
	vec3 wn = n;
	vec2 g = vec2(hl_vnoise((p + vec2(6.0, 0.0)) * 0.031) - hl_vnoise((p - vec2(6.0, 0.0)) * 0.031), hl_vnoise((p + vec2(0.0, 6.0)) * 0.031) - hl_vnoise((p - vec2(0.0, 6.0)) * 0.031));
	wn = normalize(wn - vec3(g.x, 0.0, g.y) * (0.5 + 1.2 * wood) * k1);
	v_wat = smoothstep(0.45, 0.55, COLOR.b);
	c = mix(c, fr_water, v_wat);
	if (v_wat > 0.0) {
		vec2 q = p * 0.004 + TIME * vec2(0.012, 0.004);
		vec3 rip = normalize(vec3((hl_vnoise(q * 3.1) - 0.5) * 0.10, 1.0, (hl_vnoise(q * 3.7 + 9.0) - 0.5) * 0.10));
		wn = normalize(mix(wn, rip, v_wat));
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ALBEDO = c;
	ROUGHNESS = 0.95;
	SPECULAR = 0.0;
	vec3 amb = hl_shade(wn, COLOR.r, COLOR.a * 1.3);
	IRRADIANCE = vec4(amb, 1.0);
	if (v_wat > 0.0) {
		vec3 v = normalize(v_w - eye);
		vec3 r = reflect(v, wn); r.y = abs(r.y);
		float fr = 0.02 + 0.98 * pow(1.0 - max(dot(-v, wn), 0.0), 5.0);
		vec3 skyc = hl_shade(r, 1.0, 0.0);
		float gl = pow(max(dot(normalize(r * vec3(1.0, 0.6, 1.0)), normalize(hl_sun * vec3(1.0, 0.6, 1.0))), 0.0), 90.0);
		EMISSION = (skyc * fr + hl_sun_col * gl * 2.2 * v_sun) * v_wat;
	}
	FOG = hl_haze(v_w, eye);
}

void light() {
	float nl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	DIFFUSE_LIGHT += nl * (LIGHT_IS_DIRECTIONAL ? v_sun : 1.0) * mix(1.0, ATTENUATION, 0.0) * LIGHT_COLOR / PI * (1.0 - v_wat);
}
