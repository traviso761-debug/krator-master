shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_back;
// A see-through silhouette: where something stands in front of the model, it shows through as a glowing figure
// with a bright edge and scan lines.

#include "character_fx_common.gdshaderinc"

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
// How far (meters) something has to be in front before the silhouette shows.
uniform float self_gap = 0.4;

void vertex() {
    BODY_VARYINGS
}

void fragment() {
    float z = texture(depth_tex, SCREEN_UV).r;
    vec4 s = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
    float scene = -s.z / s.w;
    float hidden = smoothstep(self_gap * 0.6, self_gap, -VERTEX.z - scene);
    float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
    float scan = pow(0.5 + 0.5 * sin((world_pos.y - base_y) * 55.0 - TIME * 6.0), 3.0);
    float sweep = pow(fract((world_pos.y - base_y) / max(height, 0.01) - TIME * 0.6), 8.0);
    float edge = pow(rim, 2.0);
    ALBEDO = mix(col_orange * 1.2, col_core * 2.6, clamp(edge + sweep * 0.7, 0.0, 1.0)) + col_yellow * flash;
    ALPHA = hidden * amount * clamp(0.18 + scan * 0.16 + edge * 0.85 + sweep * 0.5, 0.0, 1.0);
}
