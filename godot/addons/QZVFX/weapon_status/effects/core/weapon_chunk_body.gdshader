shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always, skip_vertex_transform;
// weapon_chunk.gdshader for particles built into the model (see QZWeaponBody).
#define BODY
#define BODY_SOLID
#include "weapon_body_head.gdshaderinc"
#include "weapon_chunk.gdshaderinc"
#include "weapon_body.gdshaderinc"
