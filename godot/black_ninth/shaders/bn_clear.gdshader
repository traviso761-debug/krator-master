shader_type spatial;
// Blown glass over a thing one is to look at: nothing where one looks straight through it, and a line where it turns away from the eye. (The Sanctum's `glass` is a pane: laid round
// a thing it is three veils one behind the other, and the thing is in milk.)
render_mode cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 body : source_color = vec3(0.72, 0.82, 0.80);
uniform float edge = 0.40;
uniform float veil = 0.012;

void fragment() {
	float f = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 2.8);
	ALBEDO = body;
	ALPHA = mix(veil, edge, f);
	ROUGHNESS = 0.06;
	SPECULAR = 0.45;
}
