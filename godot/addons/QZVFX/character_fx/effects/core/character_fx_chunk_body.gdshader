shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always, skip_vertex_transform;
// character_fx_chunk.gdshader for particles built into the model (see QZCharacterFXBody).
#define BODY
#define BODY_SOLID
#include "character_fx_body_head.gdshaderinc"
#include "character_fx_chunk.gdshaderinc"
#include "character_fx_body.gdshaderinc"
