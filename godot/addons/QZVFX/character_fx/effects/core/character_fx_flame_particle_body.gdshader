shader_type spatial;
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, skip_vertex_transform;
// character_fx_flame_particle.gdshader for particles built into the model (see QZCharacterFXBody).
#define BODY
#include "character_fx_body_head.gdshaderinc"
#include "character_fx_flame_particle.gdshaderinc"
#include "character_fx_body.gdshaderinc"
