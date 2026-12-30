shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled;
// A SOAP BUBBLE: next to nothing in the middle, and at its rim all the colours a film of water has, sliding down it.
uniform float lit = 0.9;
global uniform vec3 cd_sun;             // the sun's light as it lies on the grounds (0 at night)
varying float h;
void vertex() { h = VERTEX.y * 9.0; }
void fragment() {
	float f = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	vec3 film = 0.5 + 0.5 * cos(6.2831853 * (f * 1.6 + h * 0.10 + TIME * 0.07 + vec3(0.0, 0.33, 0.67)));
	float rim = pow(f, 2.2);
	float spark = pow(clamp(dot(normalize(NORMAL), normalize(vec3(-0.4, 0.7, 0.6))), 0.0, 1.0), 60.0) + 0.5 * pow(clamp(dot(normalize(NORMAL), normalize(vec3(0.35, -0.5, 0.75))), 0.0, 1.0), 40.0);
	ALBEDO = (film * (0.05 + 0.75 * rim) + vec3(1.0) * spark * 0.7) * lit * (0.30 + 0.45 * length(cd_sun) / 1.7);
}
