shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, blend_premul_alpha, depth_draw_never, skip_vertex_transform;
// weapon_flame_particle.gdshader for particles built into the model (see QZWeaponBody).
#define BODY
#include "weapon_body_head.gdshaderinc"
#include "weapon_flame_particle.gdshaderinc"
#include "weapon_body.gdshaderinc"
