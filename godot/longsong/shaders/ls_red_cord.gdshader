shader_type spatial;
render_mode cull_back, diffuse_burley, specular_disabled, shadows_disabled;
// A CORD PULLED TIGHT (ls_z_red.gd, the third gate): it is five millimetres thick, and has to be seen from eighteen metres. So it is never drawn thinner than `least` of a picture's
// line; what it is too thick by then is taken from its light. NORMAL points away from its middle.
uniform vec3 col = vec3(0.86, 0.83, 0.76);
uniform float r = 0.004;
uniform float least = 1.15;               // pixels, across
uniform float glow = 0.0;
varying float thin;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float d = max(0.05, -(VIEW_MATRIX * vec4(w, 1.0)).z);
	float px = 2.0 * d / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
	float want = max(r, px * least * 0.5);
	VERTEX += NORMAL * (want - r);
	thin = clamp(r / want, 0.0, 1.0);
}

void fragment() {
	ALBEDO = col * mix(0.55, 1.0, thin);
	EMISSION = col * glow * mix(0.5, 1.0, thin);
	ROUGHNESS = 0.9;
}
