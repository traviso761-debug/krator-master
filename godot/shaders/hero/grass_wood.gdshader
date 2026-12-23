// Trunks and stems. COLOR: a tint, sky seen. layer: the trunk's own picture, or -1 for plain wood.
shader_type spatial;
render_mode cull_disabled, specular_disabled;

#include "ground_light.gdshaderinc"

uniform sampler2DArray wood_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray wood_n : filter_linear_mipmap_anisotropic, repeat_enable;
instance uniform float layer = 0.0;
varying vec3 v_w;
varying vec3 v_n;

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 n = normalize(v_n), wn = n;
	vec3 c = pow(clamp(COLOR.rgb, vec3(0.0), vec3(1.0)), vec3(2.2)) * 0.8;
	float ao = 1.0;
	if (layer > -0.5) {
		vec4 t = texture(wood_c, vec3(UV, layer)), m = texture(wood_n, vec3(UV, layer));
		vec3 dx = dFdx(v_w), dy = dFdy(v_w);
		vec2 du = dFdx(UV), dv = dFdy(UV);
		vec3 pa = cross(dy, n), pb = cross(n, dx);
		float det = dot(dx, pa);
		vec3 T = (pa * du.x + pb * dv.x) * sign(det), B = (pa * du.y + pb * dv.y) * sign(det);
		float inv = 1.0 / sqrt(max(max(dot(T, T), dot(B, B)), 1e-20));
		vec2 q = (m.xy * 2.0 - 1.0) * 1.3;
		wn = normalize(n + (T * q.x - B * q.y) * inv);
		c = t.rgb;
		ao = m.a;
	}
	// grey-green lichen on the upper sides
	float li = smoothstep(0.52, 0.70, hl_fbm(v_w.xz * 2.6 + v_w.y * 1.9, 3) + 0.16 * wn.y);
	c = mix(c, vec3(0.30, 0.33, 0.23) * (0.6 + 1.6 * dot(c, vec3(0.333))), li * 0.55);
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ALBEDO = c;
	ROUGHNESS = 0.92;
	SPECULAR = 0.0;
	float s = clamp(COLOR.a, 0.0, 1.0) * ao;
	IRRADIANCE = vec4(hl_shade(wn, s, 0.16 * ao * clamp(0.6 - 0.6 * wn.y, 0.0, 1.0)), 1.0);
	FOG = hl_haze(v_w, CAMERA_POSITION_WORLD);
}

void light() {
	DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI;
}
