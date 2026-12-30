shader_type spatial;
render_mode cull_disabled, unshaded;
// WHAT KEEPS ANY LIGHT OUT, a lamp's as well as the sky's sun's (cd_shade.gdshader stops the sun alone, and folds itself away for lamps): for the few places where the sun
// that comes in by a glazed hole would go on through the room's own wall into the next one. Only ever drawn into shadow maps (cd_zone.gd `sh`), and only
// those lamps look at it that have been told to (cd_zone.gd `glass_sun`, "blind").
void fragment() {
	ALBEDO = vec3(0.0);
}
