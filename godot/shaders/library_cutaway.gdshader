// Dollhouse cutaway variant of the material-library surface: discards room walls and ceilings whose inward
// vertex normal (v_wn) points away from the viewer, revealing interior rooms and furnishings from any angle.
shader_type spatial;
render_mode cull_disabled;

#define K_LIB_CUTAWAY
#include "res://shaders/library_body.gdshaderinc"
