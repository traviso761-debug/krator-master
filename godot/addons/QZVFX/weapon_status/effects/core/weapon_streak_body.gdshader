shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, blend_add, depth_draw_never, skip_vertex_transform;
// weapon_streak.gdshader for particles built into the model (see QZWeaponBody).
#define BODY
#define BODY_ALIGNED
#include "weapon_body_head.gdshaderinc"
#include "weapon_streak.gdshaderinc"
#include "weapon_body.gdshaderinc"
