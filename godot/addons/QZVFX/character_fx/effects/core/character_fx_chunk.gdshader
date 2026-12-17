shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always;
// Writes ALPHA so ground marks do not paint over it.
#include "character_fx_chunk.gdshaderinc"

void vertex() {
    float seed = fract(texelFetch(noise_tex, ivec2(INSTANCE_ID & 127, (INSTANCE_ID >> 7) & 127), 0).g);
    VERTEX = chunk_shape(VERTEX, clamp(COLOR.r, 0.0, 1.0), seed);
}
