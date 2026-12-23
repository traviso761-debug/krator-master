// The land beyond: the rift's floor stepping down to Xanadu's lake, the plateau behind, the ranges. COLOR: sky seen, how
// green, water, sunlit land faced. CUSTOM0: the horizon at four bearings. Within the 25 km that water has cut
// (tools/hero_ground/bake_rift.py) the maps carry all of it finer: hard beds stand out as pale cliffs, soft ones lie in
// aprons under them, woods follow the streams, and mist lies along the lowest ground.
shader_type spatial;
render_mode cull_back;

#include "ground_light.gdshaderinc"
#include "rock_strata.gdshaderinc"
#include "ground_sward.gdshaderinc"

uniform vec3 fr_wood : source_color = vec3(0.27, 0.31, 0.22);
uniform vec3 fr_field : source_color = vec3(0.52, 0.52, 0.37);
uniform vec3 fr_dry : source_color = vec3(0.68, 0.60, 0.44);
uniform vec3 fr_water : source_color = vec3(0.10, 0.16, 0.19);
uniform sampler2D rf_n : filter_linear_mipmap_anisotropic, repeat_disable;     // slope, sky seen, metres over the nearest stream / 255
uniform sampler2D rf_h : filter_linear_mipmap_anisotropic, repeat_disable;     // the horizon at four bearings
uniform sampler2D rf_w : filter_linear_mipmap_anisotropic, repeat_disable;     // streams, shore, water coming by, how hard the bed is
uniform vec4 rf_win = vec4(0.0);                                              // corner and size, metres
uniform float mist = 0.60;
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
	vec2 ru = (p - rf_win.xy) / max(rf_win.zw, vec2(1.0)), re = min(ru, 1.0 - ru);
	float in_ = rf_win.z > 1.0 ? smoothstep(0.0, 0.05, min(min(ru.x, re.y), re.x * 40.0)) : 0.0;
	vec4 tn = vec4(0.5, 0.5, 1.0, 1.0), th = vec4(0.0), tw = vec4(0.0);
	vec4 col = clamp(COLOR, vec4(0.0), vec4(1.0));
	float sky = col.r, hand = 200.0;
	if (in_ > 0.0) {
		tn = texture(rf_n, ru); th = texture(rf_h, ru); tw = texture(rf_w, ru);
		vec2 q = tn.xy * 2.0 - 1.0; float qq = dot(q, q);
		n = normalize(mix(n, vec3(2.0 * q.x, 1.0 - qq, 2.0 * q.y) / (1.0 + qq), in_));
		sky = mix(sky, tn.z, in_);
		hand = mix(200.0, tn.w * 255.0, in_);
	}
	v_sun = hl_far_sun(mix(v_hor, th, in_)) * hl_cloud_shade(p, dist);
	float a = hl_fbm(p * 0.0011 + 3.0, 4), b = hl_fbm(p * 0.006 + 9.0, 3);
	float k1 = 1.0 - smoothstep(20.0, 90.0, px), k2 = 1.0 - smoothstep(4.0, 18.0, px);
	float d = mix(0.5, hl_vnoise(p * 0.031), k1), e = mix(0.5, hl_vnoise(p * 0.14 + 5.0), k2);
	float steep = 1.0 - n.y;
	// green where water gathers and on slopes that turn from the sun; the open benches dry to straw
	float damp = exp(-hand / 34.0) * in_;
	float green = clamp(col.g * 0.8 + 0.35 * (a - 0.5) - steep * 0.5 + 0.25 * (sky - 0.8) + 0.34 * damp + 0.16 * n.x, 0.0, 1.0);
	vec3 c = mix(fr_dry, fr_field, smoothstep(0.25, 0.55, green + 0.3 * (b - 0.5)));
	float wood = smoothstep(0.50, 0.62, green + 0.45 * (b - 0.5) + 0.30 * (d - 0.5)) * (1.0 - smoothstep(0.16, 0.30, steep));
	c = mix(c, fr_wood * (0.55 + 0.9 * e), wood);
	c *= 0.66 + 0.40 * d + 0.32 * e;
	float rock = smoothstep(0.14, 0.30, steep + 0.10 * (d - 0.5) + 0.05 * (e - 0.5));
	vec4 band = rk_bands(v_w, v_w.y + 0.21 * v_w.z - 0.12 * v_w.x, max(px, 1.0));
	vec3 bed = band.rgb;
	if (in_ > 0.0) {
		// thin beds along the height, pale where hard, earthy where soft
		float t = v_w.y - 0.052 * p.x + 0.014 * p.y;
		float l1 = hl_vnoise(vec2(t * 0.045, a * 3.0)), l2 = mix(0.5, hl_vnoise(vec2(t * 0.16 + 9.0, b * 3.0)), k1);
		vec3 soft = mix(rk_ochre * 0.86, rk_mid, l1);
		vec3 hard = mix(rk_mid, rk_pale, 0.35 + 0.65 * l2);
		vec3 r2 = mix(soft, hard, smoothstep(0.25, 0.65, tw.a)) * (0.80 + 0.40 * l2);
		bed = mix(bed, r2, in_ * 0.85);
	}
	c = mix(c, bed * (0.65 + 0.6 * d), rock);
	// a stream's own gravel, then the water in it
	float bank = smoothstep(0.30, 0.46, tw.r) * in_;
	c = mix(c, vec3(0.50, 0.47, 0.40), bank * 0.6);
	vec3 wn = n;
	vec2 g = vec2(hl_vnoise((p + vec2(6.0, 0.0)) * 0.031) - hl_vnoise((p - vec2(6.0, 0.0)) * 0.031), hl_vnoise((p + vec2(0.0, 6.0)) * 0.031) - hl_vnoise((p - vec2(0.0, 6.0)) * 0.031));
	wn = normalize(wn - vec3(g.x, 0.0, g.y) * (0.5 + 1.2 * wood) * k1);
	v_wat = max(smoothstep(0.45, 0.55, col.b), smoothstep(0.50, 0.58, tw.r) * in_);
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
	vec3 amb = hl_shade(wn, sky, col.a * 1.3);
	IRRADIANCE = vec4(amb, 1.0);
	if (v_wat > 0.0) {
		vec3 v = normalize(v_w - eye);
		vec3 r = reflect(v, wn); r.y = abs(r.y);
		float fr = 0.02 + 0.98 * pow(1.0 - max(dot(-v, wn), 0.0), 5.0);
		vec3 skyc = hl_shade(r, 1.0, 0.0);
		float gl = pow(max(dot(normalize(r * vec3(1.0, 0.6, 1.0)), normalize(hl_sun * vec3(1.0, 0.6, 1.0))), 0.0), 90.0);
		EMISSION = (skyc * fr + hl_sun_col * gl * 2.2 * v_sun) * v_wat;
	}
	vec4 air = hl_haze(v_w, eye);
	float low = mist * hl_air.w * exp(-hand / 46.0) * in_ * smoothstep(1500.0, 5200.0, dist) * smoothstep(0.25, 0.7, a + 0.25);
	FOG = vec4(mix(air.rgb, air.rgb * 1.06 + hl_air_sun * 0.05, low), 1.0 - (1.0 - air.a) * (1.0 - low));
}

void light() {
	float nl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	DIFFUSE_LIGHT += nl * (LIGHT_IS_DIRECTIONAL ? v_sun : 1.0) * mix(1.0, ATTENUATION, 0.0) * LIGHT_COLOR / PI * (1.0 - v_wat);
}
