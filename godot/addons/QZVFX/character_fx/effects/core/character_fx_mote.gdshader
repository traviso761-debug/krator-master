shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// A glowing mote that spirals around the vertical axis of the effect as it rises (the lights that dance up a
// beam).

uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
// Turns around the axis over the particle life (negative = the other way).
uniform float swirl = 1.5;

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
    vec3 pos = MODEL_MATRIX[3].xyz;
    vec2 rel = pos.xz - NODE_POSITION_WORLD.xz;
    float life = clamp(COLOR.r, 0.0, 1.0);
    float a = atan(rel.y, rel.x) + life * swirl * 6.2832;
    pos.xz = NODE_POSITION_WORLD.xz + length(rel) * vec2(cos(a), sin(a));
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(pos, 1.0));
    MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
            vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
            vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
            vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
            vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float d2 = dot(p, p);
    float tw = 0.75 + 0.25 * sin(TIME * (7.0 + seed * 9.0) + seed * 40.0);
    float core = exp(-d2 * 36.0);
    float glow = exp(-d2 * 8.0) * 0.6 + 0.12 * exp(-d2 * 2.5);
    ALBEDO = COLOR.rgb * 2.0 + mix(COLOR.rgb, vec3(1.0), 0.4) * core * 1.1;
    ALPHA = clamp(glow + core, 0.0, 1.0) * COLOR.a * tw * (1.0 - smoothstep(0.6, 1.0, sqrt(d2))) * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.12);
}
