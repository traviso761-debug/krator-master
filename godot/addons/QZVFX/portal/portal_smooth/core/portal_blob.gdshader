shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// Smooth glow blob (the flash of an effect, a puff of light, a breathing aura): a soft round glow with a
// little noise in its edge that cools from the core color to the deep color over its life.

uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform float grid = 14.0;
uniform float shrink : hint_range(0.0, 1.0) = 0.85;
uniform float erosion : hint_range(0.0, 1.0) = 0.45;
uniform float edge : hint_range(0.0, 1.0) = 0.35;
uniform float dither : hint_range(0.0, 0.4) = 0.12;
// Brightness (HDR).
uniform float gain : hint_range(0.0, 4.0) = 1.8;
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

// 1 on a portal's own big glows and mist: they are drawn nearer, so the portal does not cut them off.
uniform float over_portal = 0.0;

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
    // nearer by half its own size and smaller to match: the same place and size on the screen
    vec3 at = MODELVIEW_MATRIX[3].xyz;
    float k = max(1.0 - over_portal * abs(VERTEX.x) * length(MODEL_MATRIX[0].xyz) / max(length(at), 0.001), 0.2);
    MODELVIEW_MATRIX = mat4(MODELVIEW_MATRIX[0] * k, MODELVIEW_MATRIX[1] * k, MODELVIEW_MATRIX[2] * k, vec4(at * k, 1.0));
}

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float n = texture(noise_tex, UV * 0.6 + vec2(seed, seed * 3.7 - life * 0.5)).r;
    float r = max(1.0 - life * shrink, 0.05);
    float d = length(p) / r + (n - 0.5) * erosion * 0.8;
    float a = (1.0 - smoothstep(0.2, 1.0, d)) * (1.0 - smoothstep(0.55, 1.0, life)) * (1.0 - smoothstep(0.7, 1.0, length(p)));
    float t = clamp(life + clamp(d, 0.0, 1.0) * edge, 0.0, 1.0);
    vec3 c = mix(col_core, col_yellow, smoothstep(0.0, 0.25, t));
    c = mix(c, col_orange, smoothstep(0.2, 0.5, t));
    c = mix(c, col_red, smoothstep(0.45, 0.75, t));
    c = mix(c, col_deep, smoothstep(0.7, 1.0, t));
    ALBEDO = c * gain;
    ALPHA = clamp(a, 0.0, 1.0) * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.5);
}
