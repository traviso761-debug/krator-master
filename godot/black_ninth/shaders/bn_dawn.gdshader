shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
// A WINDOW WITH THE MORNING BEHIND IT, seen from a dark room. The eye in the room has opened for a lamp and a table; what is outside is many times as bright, and
// a renderer that has one exposure for both shows it brown. So the light that stands in the opening is laid over what one sees through it: all of it from
// across the room, next to nothing for whoever leans on the sill and looks out.
uniform vec3 col = vec3(1.0, 0.50, 0.26);
uniform float energy = 0.0;
varying float high;

void vertex() {
	high = VERTEX.y / 2.5;
}

void fragment() {
	float d = length(VERTEX);
	ALBEDO = col * energy * mix(1.0, 0.62, clamp(high, 0.0, 1.0)) * mix(0.12, 1.0, smoothstep(3.0, 9.0, d));
}
