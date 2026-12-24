shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, blend_add, depth_draw_never;
// Smooth spark: a round soft glow with a white-hot core that faces the camera and twinkles, colored by the
// particle's color gradient (the palette recolors the gradient) and faded by the gradient's alpha.
#include "weapon_ember.gdshaderinc"

void vertex() {
    seed = fract(texelFetch(noise_tex, ivec2(INSTANCE_ID & 127, (INSTANCE_ID >> 7) & 127), 0).g);
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
            vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
            vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
            vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
            vec4(0.0, 0.0, 0.0, 1.0));
}
