shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
// A BATH TOWEL, white and crimson, thin enough for the day to come through it. UV in metres (across, down); pat: how it is striped.
uniform int pat = 0;
uniform vec3 day = vec3(0.6);           // the light in the lantern over them (cd_mats.gd)
uniform float thin = 0.30;
uniform vec3 white = vec3(0.80, 0.77, 0.72);
uniform vec3 crim = vec3(0.52, 0.020, 0.035);
uniform float sway = 0.010;

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX += NORMAL * sway * smoothstep(0.0, 1.2, UV.y) * sin(TIME * 0.7 + p.x * 1.3 + p.z * 1.9 + UV.y * 2.2);
}
float bar(float x, float per, float share, float w) {
	float f = abs(fract(x / per) - 0.5) * 2.0;
	float e = w / per * 2.0;
	return 1.0 - smoothstep(share - e, share + e, f);
}
void fragment() {
	float wx = fwidth(UV.x) * 0.7 + 1e-4, wy = fwidth(UV.y) * 0.7 + 1e-4;
	float r = 0.0;
	if (pat == 0) { r = bar(UV.x + 0.03, 0.27, 0.5, wx); }                                                                       // broad
	else if (pat == 1) { r = bar(UV.x, 0.09, 0.42, wx) * (1.0 - bar(UV.x, 0.54, 0.34, wx)); }                                     // in threes
	else if (pat == 2) { r = bar(UV.y, 0.36, 0.5, wy); }                                                                          // across
	else if (pat == 3) { r = max(bar(UV.y - 1.36, 0.10, 0.5, wy) * step(1.30, UV.y), bar(UV.y - 0.04, 0.10, 0.5, wy) * step(UV.y, 0.42)); }      // at its ends
	else { r = 1.0 - bar(UV.x, 0.27, 0.16, wx); }                                                                                 // crimson, and a white line
	float tuft = 0.86 + 0.14 * sin(UV.x * 780.0) * sin(UV.y * 780.0) * (1.0 - smoothstep(0.0006, 0.004, wx));
	vec3 c = mix(white, crim, r) * tuft;
	ALBEDO = c;
	ROUGHNESS = 0.95;
	BACKLIGHT = c * 0.45;
	EMISSION = c * day * thin;
}
