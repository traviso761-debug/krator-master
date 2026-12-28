shader_type spatial;
// WHERE A THING STANDS ON THE FLOOR it is dark, whatever the lamps do: laid as one soft patch under each (cd_contact.gd). It only takes light away: it is multiplied with what is there
render_mode blend_mul, unshaded, depth_draw_never, shadows_disabled, fog_disabled, cull_back;

#include "res://citadel/shaders/cd_contact.gdshaderinc"
