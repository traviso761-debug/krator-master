// A craft's solid parts (hull, posts, benches, the drive): object-space triplanar PBR, one side (lib/vessel_triplanar.gdshaderinc)
shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque;

#include "res://shaders/lib/vessel_triplanar.gdshaderinc"
