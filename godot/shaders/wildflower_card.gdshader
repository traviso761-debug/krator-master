// The wildflowers past the first steps: the same plants, a square a head (krator/wildflowers; lib/wildflower_plant has all of it)
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform, specular_disabled;
#define FLOWER_CARD
#include "res://shaders/lib/wildflower_plant.gdshaderinc"
