shader_type spatial;
render_mode cull_disabled, unshaded;
// WHAT KEEPS THE REAL SUN OUT OF A ROOM, and nothing else (cd_zone.gd `sh`): drawn into the sky's sun's shadow maps, which look square on, and folded away
// in those of a lamp, which look in perspective. (A lamp has a mask of what may stand in its way, and the renderer of 4.7.2 does not ask a spot for it:
// every stained window's lamp stood behind the room's own shutters.)
void vertex() {
	if (PROJECTION_MATRIX[3][3] < 0.5) {
		VERTEX = vec3(0.0);
	}
}
void fragment() {
	if (PROJECTION_MATRIX[3][3] < 0.5) {
		discard;      // (and with a `discard` in it the renderer does not put its plain shadow material in this one's place)
	}
	ALBEDO = vec3(0.0);
}
