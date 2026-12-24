shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, blend_mix, depth_draw_never, skip_vertex_transform;
// weapon_smoke.gdshader for particles built into the model (see QZWeaponBody).
#define BODY
#include "weapon_body_head.gdshaderinc"
#include "weapon_smoke.gdshaderinc"
#include "weapon_body.gdshaderinc"
