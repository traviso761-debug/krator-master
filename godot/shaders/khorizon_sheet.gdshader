shader_type spatial;
render_mode world_vertex_coords, cull_disabled, unshaded, shadows_disabled, ambient_light_disabled, fog_disabled;
// THE RANGES' SHADE FOR WHAT THE ENGINE LIGHTS (krator/khorizon_sheet.gd): a sheet that nobody sees and that casts a shadow, over the land between it and the
// sun, solid where the ranges' shade is full. VERTEX: the land; UV.x: how far over it the shade is asked for (it must be full there too).

global uniform vec3 atm_sun_dir;
#include "res://shaders/lib/klight_horizon.gdshaderinc"

uniform float lift = 500.0;      // m toward the sun, over whatever stands
uniform float full = 0.02;       // no more of the sun than this, or the sheet has a hole there

varying float left;

void vertex() {
	left = klight_horizon(vec3(VERTEX.x, VERTEX.y + UV.x, VERTEX.z));
	VERTEX += normalize(atm_sun_dir) * lift;
}

void fragment() {
	if (left > full) {
		discard;
	}
}
