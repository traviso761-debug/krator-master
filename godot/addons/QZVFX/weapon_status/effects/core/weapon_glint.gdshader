shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, blend_add, depth_draw_never;
// Smooth glint (a sparkle): a four-point star with a bright center and a long soft flare across it that swells
// and shrinks again over its life (a twinkle).
#include "weapon_glint.gdshaderinc"

// How far toward the camera it is moved, in sizes of the quad (0 = not moved).
uniform float lift : hint_range(0.0, 2.0) = 1.0;

void vertex() {
    life = COLOR.r;
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
            vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
            vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
            vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
            vec4(0.0, 0.0, 0.0, 1.0));
    // Moved toward the camera by the size of the quad, so the weapon never cuts into it where the particle is born on its surface.
    float up = max(abs(VERTEX.x), abs(VERTEX.y)) * length(MODEL_MATRIX[0].xyz) * lift;
    POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0) + vec4(0.0, 0.0, up, 0.0));
}
