shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
// One smoke puff for GPUParticles3D: a baked billowing flipbook with its own light and shadow, warmed by the
// fire underneath while it is young, that grows and thins out.

#include "particle_common.gdshaderinc"

uniform sampler2D smoke_atlas : filter_linear_mipmap, repeat_disable;
uniform sampler2D fire_noise : filter_linear_mipmap, repeat_enable;

uniform float erosion : hint_range(0.0, 1.0) = 0.5;
uniform float opacity : hint_range(0.0, 1.0) = 0.7;

uniform vec3 col_light : source_color = vec3(0.3, 0.28, 0.4);
uniform vec3 col_mid : source_color = vec3(0.2, 0.19, 0.3);
uniform vec3 col_dark : source_color = vec3(0.13, 0.12, 0.2);
uniform vec3 col_warm : source_color = vec3(0.22, 0.08, 0.04);

void vertex() {
    life = COLOR.r;
    seed = hash(float(INSTANCE_ID));  // never from a position: a moving particle would re-roll it every frame
    vec2 q = VERTEX.xy * mix(0.8, 1.9, sqrt(life));
    q *= vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
    // a slow turn that keeps the baked top light roughly on top
    VERTEX = vec3(turn(q, (seed - 0.5) * 0.9 + (hash(seed * 13.0) - 0.5) * life), 0.0);
    if (hash(seed * 57.0) > 0.5) {
        UV.x = 1.0 - UV.x;
    }
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
    vec2 flow = texture(fire_noise, UV * 0.6 + vec2(seed, seed * 3.7 + TIME * 0.12)).rb - 0.5;
    vec2 uv = clamp(UV + flow * erosion * 0.16, 0.0, 1.0);
    vec2 s = flipbook(smoke_atlas, uv, mix(seed * 0.2, 1.0, life));

    vec3 c = mix(col_dark, col_mid, smoothstep(0.1, 0.5, s.r));
    c = mix(c, col_light, smoothstep(0.5, 0.95, s.r));
    c += col_warm * (1.0 - smoothstep(0.0, 0.45, life)) * (1.0 - 0.7 * s.r) * 2.2;  // young smoke still glows with the fire

    ALBEDO = c;
    ALPHA = s.g * opacity * smoothstep(0.0, 0.15, life) * (1.0 - smoothstep(0.35, 1.0, life))
            * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.6) * smoothstep(0.2, 1.2, -VERTEX.z);
}
