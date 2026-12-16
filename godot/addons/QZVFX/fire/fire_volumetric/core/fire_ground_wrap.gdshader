shader_type spatial;
render_mode unshaded, cull_front, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;
// The same picture wrapped onto the surfaces inside a box (the effect's Ground Mode: Decal-like).
#define WRAP
#include "fire_ground.gdshaderinc"
