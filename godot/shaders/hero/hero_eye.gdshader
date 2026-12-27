// The hero's eye: a white ball with a clear dome on it. The iris is a dish behind the dome, seen through it by the bend of the
// light, so it has depth from the side; its fibres, the dark ring and the wet edge of the lid are drawn, not painted.
shader_type spatial;
render_mode cull_back;

#include "res://shaders/hero/char_light.gdshaderinc"

uniform vec3 iris_a : source_color = vec3(0.23, 0.14, 0.08);
uniform vec3 iris_b : source_color = vec3(0.42, 0.27, 0.13);
uniform float pupil = 0.32;                            // of the iris
uniform float seed = 0.0;
uniform float debug_view = 0.0;

varying vec3 v_d; varying float v_open; varying vec3 v_w; varying vec3 v_eye; varying vec4 v_mat; varying vec3 v_ax;

void vertex() {
	v_d = CUSTOM0.yzw; v_open = CUSTOM0.x; v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_eye = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz - VERTEX; v_ax = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz;
}

void fragment() {
	vec3 d = normalize(v_d), n0 = normalize(NORMAL), e = normalize(v_eye); float ang = acos(clamp(d.z, -1.0, 1.0));
	const float R = 0.485;                              // the iris's edge, radians from the middle
	float clear_ = smoothstep(R + 0.05, R - 0.03, ang);
	// in through the dome, bent, and on to the iris: a shallow dish across the ball
	vec3 q = refract(-e, normalize(mix(d, vec3(0.0, 0.0, 1.0), -0.25 * clear_)), 1.0 / 1.336); float z0 = 0.872; float t = (z0 - d.z * (1.0 + 0.055 * clear_)) / min(q.z, -0.15); vec2 i = d.xy * (1.0 + 0.055 * clear_) + q.xy * t;
	float ri = length(i) / sin(R), th = atan(i.y, i.x);
	float f1 = hl_vnoise(vec2(th * 26.0 / TAU * 4.0 + seed * 17.0, ri * 2.2)), f2 = hl_vnoise(vec2(th * 60.0 / TAU * 4.0 + seed, ri * 4.0 + 7.0)); float fib = mix(0.5, f1 * 0.6 + f2 * 0.4, smoothstep(0.00045, 0.00012, length(fwidth(v_w))));
	float pup = pupil + 0.012 * (fib - 0.5); vec3 ir = mix(iris_a, iris_b, clamp(fib * 1.3 - 0.25, 0.0, 1.0)); ir = mix(ir * 1.25, ir, smoothstep(pup + 0.05, pup + 0.30, ri));
	ir *= 0.75 + 0.5 * smoothstep(0.2, 0.8, fib); ir *= 1.0 - 0.80 * smoothstep(0.76, 0.98, ri); ir *= smoothstep(pup - 0.02, pup + 0.05, ri);
	// the white: never white. Yellower and redder toward the corners, a few veins
	float side = smoothstep(0.35, 1.1, ang) * abs(d.x); float ve = smoothstep(0.60, 0.72, 1.0 - abs(hl_fbm(vec2(atan(d.y, abs(d.x)) * 7.0, ang * 3.0) + seed * 9.0, 4) - 0.5) * 6.0) * smoothstep(0.55, 1.1, ang);
	vec3 wh = mix(vec3(0.305, 0.275, 0.250), vec3(0.28, 0.17, 0.145), side * 0.8); wh = mix(wh, vec3(0.32, 0.11, 0.085), ve * 0.45);
	float in_ = smoothstep(R + 0.035, R - 0.02, ang); vec3 c = mix(wh, ir, in_);
	float open = clamp(v_open * 1.15, 0.0, 1.0); open = open * open * (3.0 - 2.0 * open); c *= mix(vec3(0.42, 0.26, 0.22), vec3(1.0), smoothstep(0.05, 0.55, open));
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(n0, 0.0)).xyz); vec3 rf = reflect(normalize(v_w - CAMERA_POSITION_WORLD), wn);
	ALBEDO = c; ROUGHNESS = 0.05; SPECULAR = 0.0; NORMAL = n0; v_mat = vec4(in_, open, clear_, fib);
	float fr = 0.025 + 0.975 * cl_f(clamp(dot(n0, VIEW), 0.0, 1.0));
#if CL_LAND
	IRRADIANCE = vec4(cl_shade(normalize(mix(wn, vec3(0.0, 1.0, 0.0), 0.15)), open * 0.85, c), 1.0);
	// the sky and the land mirrored in it, cut off by the lids and lashes
	float up = smoothstep(-0.06, 0.10, rf.y); vec3 sky = mix(hl_bounce * 0.32, mix(mix(hl_east, hl_west, 0.5 + 0.5 * dot(normalize(rf.xz + 1e-5), normalize(hl_sun.xz + 1e-5))), hl_zen, clamp(rf.y * 1.3, 0.0, 1.0)), up);
	EMISSION = sky * fr * open * 1.4 * smoothstep(0.75, 0.35, rf.y + 0.25 * (1.0 - open));
	FOG = hl_haze(v_w, CAMERA_POSITION_WORLD);
#else
	AO = open;
#endif
	if (debug_view > 0.5) { ALBEDO = vec3(0.0); IRRADIANCE = vec4(0.0, 0.0, 0.0, 1.0); EMISSION = debug_view < 1.5 ? c : (debug_view < 2.5 ? wn * 0.5 + 0.5 : vec3(open)); }
}

void light() {
	if (debug_view < 0.5) {
		vec3 lc = LIGHT_COLOR * ATTENUATION, h = normalize(LIGHT + VIEW); float nl = dot(NORMAL, LIGHT), nv = max(dot(NORMAL, VIEW), 0.05), nh = clamp(dot(NORMAL, h), 0.0, 1.0);
		// the dome gathers the sun and throws it on the far side of the iris
		float ca = mix(clamp((nl + 0.15) / 1.15, 0.0, 1.0), clamp(nl, 0.0, 1.0) * (0.75 + 0.9 * v_mat.w), v_mat.x);
		DIFFUSE_LIGHT += vec3(ca) * v_mat.y * lc / PI;
		float r = 0.085; SPECULAR_LIGHT += lc * cl_d(nh, r) * cl_g(clamp(nl, 0.0, 1.0), nv, r) * (0.028 + 0.97 * cl_f(clamp(dot(VIEW, h), 0.0, 1.0))) * clamp(nl, 0.0, 1.0) * smoothstep(0.1, 0.5, v_mat.y);
	}
}
