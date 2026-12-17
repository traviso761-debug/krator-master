shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, blend_add, depth_draw_never;
// One glowing rune for GPUParticles3D: each particle shows one of the eight glyphs of weapon_rune.png, fades in, hangs and fades out.
// weapon_rune.png: 4 x 2 glyphs; R = the sharp stroke, G = its glow.

uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D rune_tex : filter_linear_mipmap, repeat_disable;
uniform float gain = 2.4;

uniform vec3 col_core : source_color = vec3(1.0);
uniform vec3 col_yellow : source_color = vec3(0.8, 0.5, 1.0);
uniform vec3 col_orange : source_color = vec3(0.6, 0.2, 0.95);
uniform vec3 col_red : source_color = vec3(0.35, 0.08, 0.65);
uniform vec3 col_deep : source_color = vec3(0.15, 0.02, 0.3);

varying float life;
varying float seed;

void vertex() {
    life = COLOR.r;
    seed = fract(texelFetch(noise_tex, ivec2(INSTANCE_ID & 127, (INSTANCE_ID >> 7) & 127), 0).g);
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
            vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
            vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
            vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
            vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
    vec2 p = UV - 0.5;
    float tilt = (seed - 0.5) * 0.5;  // each rune stands a little crooked
    p = mat2(vec2(cos(tilt), sin(tilt)), vec2(-sin(tilt), cos(tilt))) * p + 0.5;
    float g = floor(fract(seed * 7.13) * 8.0);
    vec2 cell = vec2(mod(g, 4.0), floor(g / 4.0));
    vec4 t = texture(rune_tex, (p + cell) / vec2(4.0, 2.0));
    float inside = step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
    float fade = smoothstep(0.0, 0.2, life) * (1.0 - smoothstep(0.6, 1.0, life));
    vec3 c = mix(col_orange, col_yellow, t.r);
    c = mix(c, col_core, t.r * t.r);
    ALBEDO = c * gain;
    ALPHA = clamp(t.g * 0.7 + t.r, 0.0, 1.0) * fade * inside;
}
