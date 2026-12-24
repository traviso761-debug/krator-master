shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_always, fog_disabled;
// The portal's second pass (next_pass): writes depth behind the opening, so see-through things farther back
// (other effects, glows, particles) do not show through it.
#define PORTAL_MASK
#include "portal_sheet.gdshaderinc"
