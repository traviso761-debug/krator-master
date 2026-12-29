// one body's shadow: robe, head and hands as one coarse thing, of which nothing else is drawn
shader_type spatial;
render_mode cull_disabled, unshaded, shadows_disabled;
#include "res://longsong/shaders/ls_body.gdshaderinc"
#include "res://longsong/shaders/ls_body_lain.gdshaderinc"

void vertex() {
	float row = row_of(INSTANCE_CUSTOM);
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	if (UV2.x > -0.5) {
		vec3 sq;
		lain(int(UV2.x + 0.5), row, p, n, sq);
	}
	carried(p, n, CUSTOM0, CUSTOM1, row, 0.0, 0.0);
	VERTEX = p;
	NORMAL = n;
}

void fragment() {
	ALBEDO = vec3(0.0);
}
