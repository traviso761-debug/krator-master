shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// Smooth glint (a sparkle): a four-point star with a bright center and a long soft flare across it that swells
// and shrinks again over its life (a twinkle).

uniform float grid = 9.0;
uniform vec3 col_core : source_color = vec3(0.92, 0.99, 1.0);
uniform vec3 col_yellow : source_color = vec3(0.62, 0.9, 1.0);
uniform vec3 col_orange : source_color = vec3(0.3, 0.65, 0.95);
uniform vec3 col_red : source_color = vec3(0.18, 0.4, 0.75);
uniform vec3 col_deep : source_color = vec3(0.08, 0.15, 0.4);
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

void vertex() {
    life = COLOR.r;
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
            vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
            vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
            vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
            vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float sw = pow(sin(clamp(life, 0.0, 1.0) * 3.14159), 0.7);  // swells, then shrinks
    float m = max(abs(p.x), abs(p.y));
    float arms = exp(-abs(p.x * p.y) * 38.0) * (1.0 - smoothstep(0.15, 0.95 * sw + 0.001, m));
    float core = exp(-dot(p, p) * 26.0);
    float flare = exp(-abs(p.y) * 34.0) * (1.0 - smoothstep(0.1, 0.95 * sw + 0.001, abs(p.x))) * 0.45;
    float a = clamp(arms * 0.85 + core + flare, 0.0, 1.0);
    ALBEDO = mix(col_yellow, col_core, clamp(core * 1.5, 0.0, 1.0)) * 2.8;
    ALPHA = a * sw * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.12);
}
