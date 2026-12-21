shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, blend_premul_alpha, depth_draw_never;
// One smooth flame blob for GPUParticles3D (local_coords off): a soft teardrop that licks upward and cools
// from the white-hot core through yellow, orange and red to a dark ember as it ages.
#include "weapon_flame_particle.gdshaderinc"

void vertex() {
    life = COLOR.r;
    seed = fract(texelFetch(noise_tex, ivec2(INSTANCE_ID & 127, (INSTANCE_ID >> 7) & 127), 0).g);
    VERTEX.y += max(abs(VERTEX.x), abs(VERTEX.y));  // the flame's base sits where it is born
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
            vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
            vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
            vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
            vec4(0.0, 0.0, 0.0, 1.0));
}
