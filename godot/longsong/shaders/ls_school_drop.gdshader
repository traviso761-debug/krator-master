shader_type spatial;
render_mode blend_mix, unshaded, cull_back, shadows_disabled;
// WATER, A VERY LITTLE OF IT, WITH LIGHT GOING THROUGH IT (ls_z_school.gd). A drop is a lens: what is above it is seen at the bottom, what is below it at the top, the slit as a line of
// fire, and round the outside, where the light gets in and not out again, there is a dark ring. The light comes in level from the south; whoever sits with it behind them, and the drop
// forty-two degrees over it, gets one point of it back in one colour, and leaning forward another
uniform vec3 tint = vec3(1.0, 0.96, 0.88);
uniform float up = 1.0;
varying vec3 wn;
varying vec3 wv;
const vec3 SOUTH = vec3(0.0, 0.0, 1.0);

void vertex() {
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	wv = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD;
}

// the room, as the drop has it round itself: the pale ceiling, the dark floor, the slit to the south of it and the round of light on the wall to the north
vec3 about(vec3 d, float wide) {
	vec3 c = mix(vec3(0.020, 0.020, 0.021), vec3(0.24, 0.225, 0.20), smoothstep(-0.25, 0.85, d.y)) * mix(0.45, 1.0, up);
	float w = sqrt(0.0072 + wide * wide);
	float slit = 0.085 / w * exp(-pow(d.x / w, 2.0) - pow((d.y - 0.02) / (0.17 + wide), 2.0)) * step(0.0, d.z);
	float disc = exp(-(d.x * d.x + pow(d.y + 0.11, 2.0)) / 0.050) * step(d.z, 0.0);
	return c + tint * up * (slit * 14.0 + disc * 0.9);
}

vec3 bow(float a) {      // a: 0 the violet edge .. 1 the red one
	return clamp(vec3(1.5 - abs(a - 0.95) * 3.2, 1.25 - abs(a - 0.55) * 3.6, 1.35 - abs(a - 0.12) * 4.2), 0.0, 2.0);
}

void fragment() {
	vec3 n = normalize(wn);
	vec3 v = normalize(wv);
	float far = length(fwidth(n)) * 0.45;
	float c = clamp(-dot(v, n), 0.0, 1.0);
	float bend = 2.0 * (acos(c) - asin(sqrt(max(0.0, 1.0 - c * c)) / 1.33));
	vec3 in_ = -n + v * dot(n, v);
	in_ = in_ / max(length(in_), 1e-4);
	vec3 thru = cos(bend) * v + sin(bend) * in_;
	float skin = 0.02 + 0.98 * pow(1.0 - c, 5.0);
	vec3 col = mix(about(thru, far) * (1.0 - 0.86 * smoothstep(0.55, 0.18, c)), about(reflect(v, n), far) * (1.0 + 2.0 * step(0.0, dot(n, SOUTH))), skin);
	// what comes back out of it, after one turn inside
	vec3 aside = SOUTH - v * dot(SOUTH, v);
	aside = aside / max(length(aside), 1e-4);
	float ang = degrees(acos(clamp(-dot(v, SOUTH), -1.0, 1.0)));
	float there = smoothstep(33.0, 38.0, ang) * smoothstep(50.0, 44.0, ang);
	float spark = pow(max(0.0, dot(n, normalize(-v * 0.62 - aside * 0.78))), 46.0);
	col += bow(clamp((ang - 37.0) / 7.5, 0.0, 1.0)) * spark * there * 3.4 * up;
	ALBEDO = col;
}
