shader_type spatial;
render_mode cull_back, shadows_disabled;
// ONE DROP: it gathers at the point of the plummet, lets go, and has `fall` metres to go. cd_still.gdshader's `drop` makes the ring of it: both count by TIME.
uniform float per = 6.0;
uniform float fall = 2.15;
void vertex() {
	float t = mod(TIME, per);
	float down = 4.905 * t * t;
	if (down < fall) {
		VERTEX = VERTEX * vec3(0.92, 1.0 + 0.5 * t, 0.92) - vec3(0.0, down, 0.0);
	} else {
		float g = smoothstep(per * 0.35, per, t);
		VERTEX = VERTEX * vec3(g, g * (1.0 + 0.25 * g), g);
	}
}
void fragment() {
	ALBEDO = vec3(0.02, 0.022, 0.022);
	ROUGHNESS = 0.04;
	SPECULAR = 0.8;
	EMISSION = vec3(0.30, 0.25, 0.18) * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
}
