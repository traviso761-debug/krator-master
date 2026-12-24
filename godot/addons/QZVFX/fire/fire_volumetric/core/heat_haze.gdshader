shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
// Hot air above a fire: bends what is behind it. Drawn before the flames (render priority -1).

#include "particle_common.gdshaderinc"

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D fire_noise : filter_linear_mipmap, repeat_enable;
uniform float strength : hint_range(0.0, 0.05) = 0.012;

void vertex() {
    life = COLOR.r;
    seed = hash(float(INSTANCE_ID));
    VERTEX.xy *= vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz)) * mix(0.8, 1.2, life);
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
    float m = max(1.0 - length((UV - 0.5) * 2.0), 0.0) * sin(clamp(life, 0.0, 1.0) * PI);
    m *= soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.5);
    vec2 n = texture(fire_noise, UV * vec2(1.5, 1.1) + vec2(seed, seed + TIME * 0.6)).rb - 0.5;
    vec2 off = n * strength * m * min(6.0 / max(-VERTEX.z, 0.5), 2.0);
    ALBEDO = textureLod(screen_tex, SCREEN_UV + off, 0.0).rgb;
    ALPHA = clamp(m * 4.0, 0.0, 1.0);
}
