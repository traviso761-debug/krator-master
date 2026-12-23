// The rift's wall: baked relief, banded gneiss, ledges with their soil. COLOR: sky seen, soil and turf, sunlit rock faced,
// crack. UV: metres across the foliation, metres below the lip. CUSTOM0: the horizon at four bearings, for the sun past the
// shadow maps.
shader_type spatial;
render_mode cull_back;

#include "ground_light.gdshaderinc"
#include "rock_strata.gdshaderinc"
#include "ground_sward.gdshaderinc"

uniform vec2 far_shadow = vec2(300.0, 390.0);     // metres over which the traced horizon takes over from the shadow maps
uniform float debug_view = 0.0;
varying vec3 v_w;
varying vec3 v_n;
varying vec4 v_hor;
varying float v_sun;

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_n = NORMAL;
	v_hor = CUSTOM0;
}

void fragment() {
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 n = normalize(v_n);
	vec4 col = clamp(COLOR, vec4(0.0), vec4(1.0));     // read outside a sliver, a varying runs away
	float dist = distance(v_w, eye);
	vec3 dxw = dFdx(v_w), dyw = dFdy(v_w);
	float f = UV.x, dxf = dFdx(f), dyf = dFdy(f);
	float px = max(length(dxw), length(dyw));
	v_sun = mix(1.0, hl_far_sun(v_hor), smoothstep(far_shadow.x, far_shadow.y, dist)) * hl_cloud_shade(v_w.xz, dist);

	vec4 band = rk_bands(v_w, f, px);
	float fine = 1.0 - smoothstep(18.0, 70.0, dist);
	Rk a = rk_tri(0.0, v_w, f, n, 7.3, dxw, dyw, dxf, dyf);
	Rk g = rk_tri(1.0, v_w, f, n, 2.6, dxw, dyw, dxf, dyf);
	Rk big = rk_tri(0.0, v_w + 31.0, f * 0.93 + 17.0, n, 31.0, dxw, dyw, dxf, dyf);
	float la = dot(a.c, vec3(0.333)), lg = dot(g.c, vec3(0.333)), lb = dot(big.c, vec3(0.333));
	// light and dark of the scans, the colour from the bands
	vec3 c = band.rgb;
	c *= mix(1.0, la / 0.30, 0.62);
	c *= mix(1.0, lg / 0.28, 0.45 * (1.0 - band.a) * (0.35 + 0.65 * fine));
	c *= mix(1.0, lb / 0.30, 0.50);
	c = mix(c, a.c * (dot(c, vec3(0.333)) / max(la, 0.02)), 0.22);
	vec3 tn = a.n * 1.25 + g.n * (0.35 + 0.35 * fine) + big.n * 1.1;
	float ao = a.ao * mix(1.0, big.ao, 0.7);

	vec2 st = rk_streaks(v_w, n);
	c = mix(c, c * vec3(0.46, 0.44, 0.43), st.x * 0.80);
	c = mix(c, rk_ochre * (0.5 + la), st.y * 0.42);
	// lichen: crusts where the rock stands proud, thickest up near the turf and on the faces that look north and up
	float lk = smoothstep(260.0, 0.0, UV.y) * 0.30 + 0.30 * clamp(-n.z * 0.6 + n.y * 0.7 + 0.3, 0.0, 1.0);
	float lm = hl_fbm(vec2(v_w.z + v_w.x * 0.7, v_w.y) * 0.21 + 3.0, 4);
	float li = smoothstep(0.62, 0.74, lm + lk * 0.45 + (a.h - 0.5) * 0.25) * (1.0 - st.x) * (1.0 - band.a * 0.6);
	c = mix(c, rk_lichen * (0.45 + 0.9 * la), li * 0.55);
	c = mix(c, rk_gold * (0.45 + 0.9 * la), smoothstep(0.70, 0.78, hl_vnoise(v_w.zy * 0.9) * 0.55 + lm * 0.55) * 0.45 * fine * step(0.01, li));

	// ledges: soil first in the joints, then turf and straw over it
	float lay = col.g;
	float up = clamp((n.y + tn.y * 0.5 - 0.20) / 0.5, 0.0, 1.0);
	float grow = smoothstep(0.34, 0.60, lay * 0.8 + up * 0.35 + (0.5 - a.h) * 0.35 + 0.35 * (hl_fbm(v_w.xz * 0.35 + v_w.y * 0.11, 3) - 0.5));
	grow = max(grow, smoothstep(0.55, 0.8, up + 0.25 * (0.5 - a.h)) * 0.8);
	if (grow > 0.01) {
		float dry = clamp(0.35 + 0.5 * hl_vnoise(v_w.xz * 0.05 + v_w.y * 0.01) + 0.15 * n.y, 0.0, 1.0);
		vec4 dr = gr_drift(v_w.xz + v_w.y * 0.6, dry);
		vec4 t = textureGrad(soil_c, vec3(v_w.xz / 1.9 + v_w.y * 0.2, dr.x > 0.5 ? 1.0 : 0.0), dxw.xz / 1.9, dyw.xz / 1.9);
		float tf = gr_tufts(v_w.xz + vec2(v_w.y * 0.7, 0.0));
		float tk = 1.0 - smoothstep(0.35, 1.6, px * 2.3);
		vec3 gc = gr_colour(dr) * mix(0.72, 0.36 + 0.95 * tf, tk) * mix(1.0, dot(t.rgb, vec3(0.333)) / 0.20, 0.35);
		c = mix(c, gc, grow);
		tn *= 1.0 - 0.75 * grow;
		n = normalize(n + vec3(0.0, 0.55, 0.0) * grow);
		ao = mix(ao, 0.9, grow);
	}
	float crack = col.a * (1.0 - 0.6 * grow);
	c *= 1.0 - 0.62 * crack;
	ao *= 1.0 - 0.55 * crack;
	// kilometres off a pixel holds whole ledges and the shade under them: their mean, not a sample of them
	float calm = smoothstep(1.2, 4.5, px);
	c = mix(c, vec3(0.225, 0.200, 0.172) * (0.75 + 0.5 * dot(band.rgb, vec3(0.333)) / 0.30 * 0.5), calm * 0.85);
	vec3 wn = normalize(n + tn * mix(1.0, 0.7, smoothstep(200.0, 1500.0, dist)) * (1.0 - 0.85 * calm));
	wn = normalize(mix(wn, vec3(-0.90, 0.40, 0.0), 0.70 * calm));
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ALBEDO = clamp(c, vec3(0.012), vec3(0.85));
	ROUGHNESS = 0.92;
	SPECULAR = 0.2;
	float sky = col.r;
	IRRADIANCE = vec4(hl_shade(wn, sky * ao, col.b * 1.5 * mix(1.0, ao, 0.5)) , 1.0);
	FOG = hl_haze(v_w, eye);
	if (debug_view > 0.5) { ALBEDO = vec3(0.0); EMISSION = debug_view < 1.5 ? c : (debug_view < 2.5 ? wn * 0.5 + 0.5 : col.rgb); IRRADIANCE = vec4(0.0, 0.0, 0.0, 1.0); }
}

void light() {
	float nl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	float s = ATTENUATION * (LIGHT_IS_DIRECTIONAL ? v_sun : 1.0);
	DIFFUSE_LIGHT += nl * s * LIGHT_COLOR / PI;
	// a dull sheen at grazing light, as weathered feldspar has
	vec3 h = normalize(LIGHT + VIEW);
	SPECULAR_LIGHT += pow(max(dot(NORMAL, h), 0.0), 14.0) * 0.045 * nl * s * LIGHT_COLOR / PI;
}
