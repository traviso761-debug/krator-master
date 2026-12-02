// The valley's prayer flags (godot/oidong/ov_shrine.gd): squares of thin cloth hung along a line, each rippling from the edge
// it hangs by (the shader library's hook 'flag': flag_flutter, the Ring Sea pennants' wave), its colour the vertex's.
// UV.y is the distance down the flag from the line as a share of its drop (0 on the line: the hung edge never moves), UV2.x the
// flag's own phase along the line, UV2.y its drop in metres. The mesh is laid in the line's frame: x along it, y up, z across.
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley;

#include "res://shaders/lib/flag.gdshaderinc"

uniform float wind = 1.0;

void vertex() {
	float d = UV.y * UV2.y * 2.4 * wind;
	vec3 root = vec3(UV2.x * 3.7, 0.0, UV2.x * 1.9);
	vec3 p = flag_flutter(VERTEX, d, root, TIME);
	// the whole flag leans downwind with its drop
	p.z += UV.y * UV2.y * 0.35 * wind;
	VERTEX = p;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
	// thin cloth: a little of the light comes through
	BACKLIGHT = COLOR.rgb * 0.35;
}
