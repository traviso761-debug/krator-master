shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never, depth_test_default, blend_mix, ambient_light_disabled;
stencil_mode read, write, compare_not_equal, 77;
// somebody's outline (krator/interact/shaders/khl_line.gdshader does it for a thing; the line of it): posed as ls_body_shade.gdshader poses them
#include "res://krator/interact/shaders/khl.gdshaderinc"
#include "res://longsong/shaders/ls_body.gdshaderinc"
#include "res://longsong/shaders/ls_body_lain.gdshaderinc"
varying float dist;

void vertex() {
	float row = row_of(INSTANCE_CUSTOM);
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	if (UV2.x > -0.5) {
		vec3 sq;
		lain(int(UV2.x + 0.5), row, v, n, sq);
	}
	carried(v, n, CUSTOM0, CUSTOM1, row, 0.0, 0.0);
	vec3 p = (MODELVIEW_MATRIX * vec4(v, 1.0)).xyz;
	dist = length(p);
	POSITION = khl_hull(PROJECTION_MATRIX, p, mat3(MODELVIEW_MATRIX) * n, khl_px(dist, VIEWPORT_SIZE), VIEWPORT_SIZE);
}

void fragment() {
	vec4 c = khl_colour(dist);
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
