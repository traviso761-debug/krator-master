shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, blend_mix, depth_draw_never;
// One leaf for GPUParticles3D: it turns as it drifts and flips over now and then, so it is seen edge-on for a moment.
// weapon_leaf.png: R = veins, G = light (one half of the leaf is lighter), B = how far inside the leaf (dark rim), A = the leaf.

uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D leaf_tex : filter_linear_mipmap, repeat_disable;
// How fast it turns and flips.
uniform float flutter = 1.0;

uniform vec3 col_core : source_color = vec3(0.9, 1.0, 0.8);
uniform vec3 col_yellow : source_color = vec3(0.6, 1.0, 0.45);
uniform vec3 col_orange : source_color = vec3(0.25, 0.85, 0.2);
uniform vec3 col_red : source_color = vec3(0.08, 0.5, 0.1);
uniform vec3 col_deep : source_color = vec3(0.02, 0.2, 0.05);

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
    float turn = seed * 6.2832 + life * flutter * (2.0 + seed * 3.0) * (seed > 0.5 ? 1.0 : -1.0);
    float c = cos(turn);
    float s = sin(turn);
    p = mat2(vec2(c, s), vec2(-s, c)) * p;
    // flipping over: the leaf gets narrow
    p.x /= max(abs(cos(life * flutter * 6.0 + seed * 9.0)), 0.2);
    vec4 t = texture(leaf_tex, p + 0.5);
    vec3 col = mix(col_red, col_orange, t.g * (0.55 + 0.45 * seed));
    col = mix(col, col_deep, (1.0 - t.b) * 0.55);
    col = mix(col, col_yellow, t.r * 0.8);
    ALBEDO = col;
    ALPHA = t.a * smoothstep(0.0, 0.08, life) * (1.0 - smoothstep(0.8, 1.0, life));
}
