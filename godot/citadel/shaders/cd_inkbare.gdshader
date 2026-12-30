shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, alpha_to_coverage;
// only the letters: what they are written on shows between them
#define BARE
#include "cd_ink.gdshaderinc"
