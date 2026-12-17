shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;
// A lit coating over a model, with real roughness, metal and bumps: 0 ice (clear glossy crystals with frost,
// sparkles and a glowing rim), 1 stone (grainy rock with cracks), 2 gold (polished metal with a sweeping
// glint).

#include "character_fx_common.gdshaderinc"

uniform int style : hint_range(0, 2) = 0;

void vertex() {
    BODY_VARYINGS
    LIE_ON_TOP
}

void fragment() {
    vec3 p = rest_pos;
    vec4 a = tri(surface_tex, p * 1.1, rest_nrm);
    vec4 b = tri(surface_tex, p * 3.3 + 0.31, rest_nrm);
    float h = (world_pos.y - base_y) / max(height, 0.01);
    vec2 c = creep(h, a.r * 0.7 + b.a * 0.3, amount);
    float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
    float cover = c.x;
    if (style == 0) {
        float frost = smoothstep(0.5, 0.85, a.r * 0.55 + b.a * 0.45 + (1.0 - h) * 0.15);
        float seam = 1.0 - smoothstep(0.02, 0.14, a.b);
        vec3 ice = mix(col_red, col_orange, a.g);
        ice = mix(ice, col_yellow, frost);
        NORMAL = bump(NORMAL, VERTEX, a.g * 0.6 + b.b * 0.25 + b.a * 0.1 * frost, 0.045);
        ALBEDO = mix(ice, col_core, seam * 0.45);
        ROUGHNESS = mix(0.07, 0.5, frost);
        SPECULAR = 0.9;
        // pin-point glints that come and go as the view moves
        float g = tri(surface_tex, p * 7.0 + VIEW * 0.22, rest_nrm).a * tri(surface_tex, p * 6.1 - VIEW * 0.19 + 0.5, rest_nrm).a;
        float spark = smoothstep(0.72, 0.9, g);
        float r2 = pow(rim, 2.5);
        EMISSION = col_orange * r2 * 1.4 + col_core * (pow(rim, 5.0) * 1.2 + spark * 5.0 + c.y * 3.0) + col_orange * (1.0 - a.g) * 0.08;
        ALPHA = cover * clamp(0.42 + frost * 0.45 + r2 * 0.5 + seam * 0.2 + c.y, 0.0, 0.97);
    } else if (style == 1) {
        float crack = (1.0 - smoothstep(0.015, 0.09, a.b)) * smoothstep(0.3, 0.6, b.r);
        float fine = 1.0 - smoothstep(0.02, 0.1, b.b);
        vec3 rock = mix(col_red, col_orange, smoothstep(0.2, 0.8, a.r));
        rock = mix(rock, col_yellow, smoothstep(0.65, 0.95, b.a) * 0.6);
        rock *= 1.0 - fine * 0.18;
        NORMAL = bump(NORMAL, VERTEX, a.r * 0.5 + b.r * 0.35 + b.a * 0.2 - crack * 0.7 - fine * 0.15, 0.06);
        ALBEDO = mix(rock, col_deep, crack);
        ROUGHNESS = 0.92;
        SPECULAR = 0.25;
        EMISSION = col_core * c.y * 0.5 + col_yellow * pow(rim, 4.0) * 0.08;
        ALPHA = cover;
    } else {
        NORMAL = bump(NORMAL, VERTEX, a.r * 0.35 + b.a * 0.06, 0.02);
        ALBEDO = mix(col_orange, col_yellow, smoothstep(0.25, 0.85, a.r));
        METALLIC = 1.0;
        ROUGHNESS = 0.16 + 0.2 * b.r;
        // a studio reflection of its own, so it reads as metal in a dark scene too
        vec3 refl = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
        float sky = smoothstep(-0.5, 0.9, refl.y);
        float box = smoothstep(0.82, 0.96, dot(refl, normalize(vec3(-0.6, 0.45, 0.65)))) + 0.6 * smoothstep(0.86, 0.98, dot(refl, normalize(vec3(0.8, 0.2, -0.4))));
        float sweep = pow(max(1.0 - abs(fract((world_pos.y - base_y) * 0.35 + world_pos.x * 0.15 - TIME * 0.32) - 0.5) * 9.0, 0.0), 2.0);
        float glint = smoothstep(0.78, 0.92, tri(surface_tex, p * 6.0 + VIEW * 0.25, rest_nrm).a * b.a * 1.4);
        EMISSION = mix(col_deep, col_orange, sky) * 0.28 + col_yellow * box * 0.9 + col_core * (sweep * 1.1 + glint * 3.0 + c.y * 4.0) + col_yellow * pow(rim, 3.0) * 0.5;
        ALPHA = cover;
    }
}
