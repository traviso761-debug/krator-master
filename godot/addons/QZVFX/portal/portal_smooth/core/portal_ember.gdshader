shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// Smooth spark: a round soft glow with a white-hot core that faces the camera and twinkles, colored by the
// particle's color gradient (the palette recolors the gradient) and faded by the gradient's alpha.

uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

// 0 where the scene is at the same depth as this pixel, 1 when it is `dist` meters (or more) behind it
float soft(vec2 suv, float vz, mat4 ip, float dist) {
    float zs = texture(depth_tex, suv).r;
    if (zs <= 0.00001) {
        return 1.0;
    }
    vec4 sv = ip * vec4(suv * 2.0 - 1.0, zs, 1.0);
    return clamp((-sv.z / sv.w + vz) / dist, 0.0, 1.0);
}

varying float seed;

void vertex() {
    seed = fract(texelFetch(noise_tex, ivec2(INSTANCE_ID & 127, (INSTANCE_ID >> 7) & 127), 0).g);
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
            vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
            vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
            vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
            vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float d2 = dot(p, p);
    float tw = 0.75 + 0.25 * sin(TIME * (8.0 + seed * 10.0) + seed * 40.0);
    float core = exp(-d2 * 40.0);
    float glow = exp(-d2 * 9.0) * 0.6 + 0.12 * exp(-d2 * 2.5);
    ALBEDO = COLOR.rgb * 2.4 + vec3(1.0) * core * 1.6;
    ALPHA = clamp(glow + core, 0.0, 1.0) * COLOR.a * tw * (1.0 - smoothstep(0.6, 1.0, sqrt(d2))) * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.12);
}
