shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, skip_vertex_transform;
// character_fx_glint.gdshader for particles built into the model (see QZCharacterFXBody).
#define BODY
#include "character_fx_body_head.gdshaderinc"
#include "character_fx_glint.gdshaderinc"
#include "character_fx_body.gdshaderinc"
