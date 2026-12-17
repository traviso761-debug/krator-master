shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_front;
// A smooth glowing outline of a model, a fixed number of pixels wide at any distance: 0 flowing (a light runs
// along it: selected), 1 alert (pulsing dashes: an enemy), 2 steady (a friend or something to use).

#include "character_fx_common.gdshaderinc"

uniform int style : hint_range(0, 2) = 0;
// Width in pixels of a 1080 pixel high view.
uniform float width_px = 5.0;
uniform float gain = 2.4;

void vertex() {
    BODY_VARYINGS
    vec4 clip = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
    vec3 vn = mat3(MODELVIEW_MATRIX) * NORMAL;
    vec2 dir = (PROJECTION_MATRIX * vec4(vn, 0.0)).xy * VIEWPORT_SIZE;
    dir /= max(length(dir), 0.00001);
    float w = width_px * amount * (1.0 + flash * 1.2);
    if (style == 1) {
        w *= 1.0 + 0.3 * sin(TIME * 7.0);
    } else if (style == 0) {
        w *= 1.0 + 0.12 * sin(TIME * 3.0);
    }
    clip.xy += dir * w * 2.0 / VIEWPORT_SIZE * (VIEWPORT_SIZE.y / 1080.0) * clip.w;
    POSITION = clip;
}

void fragment() {
    float h = world_pos.y - base_y;
    float side = world_pos.x + world_pos.z;
    vec3 c = col_orange;
    float k = 1.0;
    if (style == 0) {
        float run = pow(0.5 + 0.5 * sin(h * 5.5 + side * 2.0 - TIME * 5.0), 6.0);
        c = mix(col_orange, col_core, run);
        k = gain * (0.85 + 0.7 * run);
    } else if (style == 1) {
        float dash = smoothstep(0.3, 0.45, abs(fract((h + side * 0.35) * 4.0 - TIME * 1.4) - 0.5) * 2.0);
        c = mix(col_red, col_orange, dash);
        k = gain * (0.55 + 0.75 * dash) * (0.85 + 0.15 * sin(TIME * 7.0));
    } else {
        c = mix(col_orange, col_yellow, 0.25 + 0.25 * sin(h * 2.0 - TIME * 1.5));
        k = gain;
    }
    ALBEDO = c * k + col_core * flash * 2.0;
    ALPHA = amount;
}
