shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// Smooth streak that lies along each particle's own direction of travel: a soft capsule with a glow around it,
// bright head to dim tail, shrinking as it ages.

uniform float grid = 9.0;
// Length in quad units.
uniform float streak_len = 0.42;
uniform vec3 col_hot : source_color = vec3(1.0, 1.0, 0.85);
uniform vec3 col_warm : source_color = vec3(1.0, 0.7, 0.2);
uniform vec3 col_cool : source_color = vec3(0.85, 0.3, 0.1);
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

varying float life;
varying vec2 dir;
varying float facing;

void vertex() {
    life = COLOR.r;
    vec3 fv = (VIEW_MATRIX * vec4(normalize(MODEL_MATRIX[1].xyz), 0.0)).xyz;
    facing = length(fv.xy);
    dir = facing > 0.001 ? fv.xy / facing : vec2(0.0, 1.0);
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
            vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
            vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
            vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
            vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
    vec2 p = UV - 0.5;
    p.y = -p.y;
    float u = dot(p, dir);
    float v = dot(p, vec2(-dir.y, dir.x));
    float len = streak_len * (1.0 - life * 0.5) * mix(0.25, 1.0, facing);
    float wd = 0.035;
    float body = exp(-v * v / (wd * wd)) * smoothstep(-len, -len * 0.1, u) * (1.0 - smoothstep(0.0, wd * 2.5, u));
    float head = exp(-(u * u + v * v) / (wd * wd * 3.0));
    float aura = exp(-v * v / (wd * wd * 7.0)) * smoothstep(-len, -len * 0.2, u) * (1.0 - smoothstep(0.0, wd * 3.5, u)) * 0.3;
    float t = clamp(-u / max(len, 0.001), 0.0, 1.0);
    vec3 c = mix(col_hot, mix(col_warm, col_cool, smoothstep(0.4, 1.0, t)), smoothstep(0.0, 0.5, t));
    ALBEDO = c * 2.6 + col_hot * head * 1.2;
    ALPHA = clamp(body + head + aura, 0.0, 1.0) * (1.0 - smoothstep(0.6, 1.0, life)) * (1.0 - smoothstep(0.42, 0.5, max(abs(p.x), abs(p.y)))) * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.12);
}
