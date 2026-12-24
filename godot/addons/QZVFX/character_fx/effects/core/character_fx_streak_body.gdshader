shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, skip_vertex_transform;
// character_fx_streak.gdshader for particles built into the model (see QZCharacterFXBody).
#define BODY
#define BODY_ALIGNED
#include "character_fx_body_head.gdshaderinc"
#include "character_fx_streak.gdshaderinc"
#include "character_fx_body.gdshaderinc"
