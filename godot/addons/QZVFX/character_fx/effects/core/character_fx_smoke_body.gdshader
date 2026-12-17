shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, skip_vertex_transform;
// character_fx_smoke.gdshader for particles built into the model (see QZCharacterFXBody).
#define BODY
#include "character_fx_body_head.gdshaderinc"
#include "character_fx_smoke.gdshaderinc"
#include "character_fx_body.gdshaderinc"
