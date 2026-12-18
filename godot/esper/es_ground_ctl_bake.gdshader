// THE GROUND'S CONTROL MAP, BAKED (2026-12-17; krator/kground_ctl.gd): the slow fields of es_ground.gdshader written at
// each texel's centre round the eye, seven tiles side by side (es_ground_fields.gdshaderinc says which field sits where).
// Drawn once into an RGBA16F viewport each time the eye moves on; nothing is blended (the alpha carries a field).
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://esper/es_ground_fields.gdshaderinc"

uniform vec2 origin = vec2(0.0);      // the box's corner, the ground's frame (x, z)
uniform float texel = 1.0;            // metres a texel
uniform float tile_px = 1024.0;       // a tile's texels each way
uniform float macro_scale = 0.0035;   // the ground's own (es_ground.gdshader)
uniform vec2 noise_off = vec2(0.0);   // the ground's own: the relief's fields are keyed to the scene frame

void fragment() {
	float tile = floor(FRAGCOORD.x / tile_px);
	// a texel's centre: FRAGCOORD is (i + 0.5) on the pixel grid
	vec2 w = origin + vec2(FRAGCOORD.x - tile * tile_px, FRAGCOORD.y) * texel;
	vec4 c = vec4(0.0);
	if (tile < 0.5) {
		c = vec4(gf_macro(w, macro_scale), gf_m2(w), gf_ruddy(w), gf_lit(w));
	} else if (tile < 1.5) {
		c = vec4(gf_pg(w), gf_olive(w), gf_soil(w), gf_mott(w));
	} else if (tile < 2.5) {
		c = vec4(gf_mv(w), gf_fl(w), gf_sn(w), gf_spatch(w));
	} else if (tile < 3.5) {
		c = vec4(gf_verd(w), gf_terr(w), gf_scol(w), 0.0);
	} else {
		c = vec4(gf_relief(w + noise_off, int(tile - 4.0 + 0.5)), 0.0);
	}
	COLOR = c;
}
