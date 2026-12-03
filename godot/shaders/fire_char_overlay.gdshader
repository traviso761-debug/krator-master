// A kit building's char (krator/fire/kburnable.gd): an overlay pass over its own materials, darkening by how much of its
// structure the fire has taken (char_k), streaked by height so the eaves and the lower walls go first, with embers glowing
// in the char while the heat is on (ember_k). Multiplied over the surface; the embers added.
shader_type spatial;
render_mode blend_mul, unshaded, depth_draw_never, cull_back, shadows_disabled;

uniform float char_k = 0.0;
uniform float ember_k = 0.0;

varying vec3 v_wp;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float h3(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void fragment() {
	float n = h3(floor(v_wp * 2.3)) * 0.6 + h3(floor(v_wp * 0.7)) * 0.4;
	float k = clamp(char_k * 1.3 - n * 0.45, 0.0, 1.0);
	vec3 dark = mix(vec3(1.0), vec3(0.08, 0.07, 0.06), k);
	// the embers: hot spots in the char that pulse; under blend_mul they lift the colour above 1
	float spot = smoothstep(0.78, 0.95, h3(floor(v_wp * 3.1)));
	float glow = ember_k * k * spot * (0.6 + 0.4 * sin(TIME * 4.0 + v_wp.x * 2.0 + v_wp.y));
	ALBEDO = dark + vec3(3.0, 1.1, 0.2) * glow;
}
