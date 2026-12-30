shader_type spatial;
// the same for what stands in a zone: one mesh, whose patches end where the floor or the table does on which they lie (cd_contact.gd `_mesh`)
render_mode blend_mul, unshaded, depth_draw_never, shadows_disabled, fog_disabled, cull_back;

#define LAID
#include "res://citadel/shaders/cd_contact.gdshaderinc"
