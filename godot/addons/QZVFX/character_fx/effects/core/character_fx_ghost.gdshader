shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back;
// The model as a spirit: see-through, a glowing edge, wisps of light streaming up through it and a lower body
// that trails away.

#include "character_fx_common.gdshaderinc"

uniform vec3 albedo : source_color = vec3(0.7);
uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec2 uv_scale = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);

void vertex() {
    float h = ((MODEL_MATRIX * vec4(VERTEX, 1.0)).y - base_y) / max(height, 0.01);
    float low = 1.0 - clamp(h, 0.0, 1.0);
    VERTEX.x += sin(TIME * 2.1 + VERTEX.y * unit_scale * 6.0) * 0.025 * amount * low * low / unit_scale;
    VERTEX.z += cos(TIME * 1.7 + VERTEX.y * unit_scale * 5.0) * 0.018 * amount * low * low / unit_scale;
    BODY_VARYINGS
}

void fragment() {
    float h = (world_pos.y - base_y) / max(height, 0.01);
    float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
    float a = texture(surface_tex, vec2(world_pos.x * 0.9 + world_pos.z * 0.6, world_pos.y * 0.55 - TIME * 0.28)).r;
    float b = texture(surface_tex, vec2(world_pos.z * 1.7 - world_pos.x, world_pos.y * 1.1 - TIME * 0.5)).r;
    float wisp = smoothstep(0.55, 0.85, a * 0.6 + b * 0.4);
    float up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
    vec3 plain = albedo * texture(albedo_tex, UV * uv_scale + uv_offset).rgb * (0.35 + 0.4 * max(up, 0.0) + 0.2 * (1.0 - rim));
    vec3 spirit = mix(col_red * 0.8, col_orange, h) + col_yellow * pow(rim, 1.8) * 2.2 + col_core * (wisp * 0.9 + pow(rim, 5.0) * 1.5) + col_core * flash * 2.0;
    float body = clamp(0.14 + pow(rim, 1.6) * 0.85 + wisp * 0.4, 0.0, 1.0) * smoothstep(-0.05, 0.45, h + (b - 0.5) * 0.35);
    ALBEDO = mix(plain, spirit, amount);
    ALPHA = mix(1.0, body, amount);
}
