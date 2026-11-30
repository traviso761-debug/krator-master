// Cutout character garment & trim shader (`GODOT-LOOK-PLAN` C5):
// Selected in `kchar_figure.gd` `_garment()` ONLY when `alpha_cut > 0.001` (pierced lace, feathers, tattered hems).
shader_type spatial;
render_mode cull_disabled;

#define K_CHAR_CUTOUT
#include "res://krator/character/kchar_push_body.gdshaderinc"
