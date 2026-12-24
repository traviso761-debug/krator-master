shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// NOTHING: the dark one looks down into through still water (cd_still.gdshader), where a painted black would show its brush strokes.
void fragment() {
	ALBEDO = vec3(0.0012, 0.0015, 0.0018);
}
