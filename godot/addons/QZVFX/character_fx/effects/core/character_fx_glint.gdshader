shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// Smooth glint (a sparkle): a four-point star with a bright center and a long soft flare across it that swells
// and shrinks again over its life (a twinkle).
#include "character_fx_glint.gdshaderinc"

void vertex() {
    life = COLOR.r;
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
            vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
            vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
            vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
            vec4(0.0, 0.0, 0.0, 1.0));
}
