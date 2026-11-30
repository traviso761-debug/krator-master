// Opaque character garment & armor shader (`GODOT-LOOK-PLAN` C5):
// NEVER writes `ALPHA`, keeping 97%+ of character garments in Godot Forward+'s opaque depth prepass,
// early-Z rejection, SSAO/SSIL contact shadows, and valid TAA/FSR2 motion vectors.
shader_type spatial;
render_mode cull_disabled;

#include "res://krator/character/kchar_push_body.gdshaderinc"
