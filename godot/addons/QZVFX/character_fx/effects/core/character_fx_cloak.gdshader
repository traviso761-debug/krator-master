shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_always, cull_back;
// Invisibility: the model becomes a lens that bends the world behind it, with a faint shimmering edge.

#include "character_fx_common.gdshaderinc"

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec3 albedo : source_color = vec3(0.7);
uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec2 uv_scale = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);
// How strongly the view bends.
uniform float bend = 0.035;

void vertex() {
    BODY_VARYINGS
}

void fragment() {
    float h = (world_pos.y - base_y) / max(height, 0.01);
    float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
    vec4 n = tri(surface_tex, rest_pos * 1.4 + vec3(0.0, -TIME * 0.18, TIME * 0.07), rest_nrm);
    vec2 c = creep(h, n.r, amount);
    vec2 off = (-NORMAL.xy * (0.35 + rim) + (vec2(n.r, n.a) - 0.5) * 0.35) * bend / max(-VERTEX.z * 0.25, 0.6);
    vec3 behind = vec3(
            textureLod(screen_tex, SCREEN_UV + off * 1.18, 0.0).r,
            textureLod(screen_tex, SCREEN_UV + off, 0.0).g,
            textureLod(screen_tex, SCREEN_UV + off * 0.82, 0.0).b);
    float up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
    vec3 plain = albedo * texture(albedo_tex, UV * uv_scale + uv_offset).rgb * (0.35 + 0.4 * max(up, 0.0) + 0.2 * (1.0 - rim));
    float wave = pow(fract(h * 1.2 - TIME * 0.45 + n.r * 0.2), 12.0);
    vec3 lens = behind * 1.03 + col_yellow * (pow(rim, 3.5) * (0.35 + 0.5 * n.r) + wave * 0.22 * rim) + col_core * flash;
    ALBEDO = mix(plain, lens, c.x) + col_core * c.y * 3.0;
    ALPHA = 1.0;
}
