shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
// Additive light: cold streaks, sharp glints and a faint halo.

// 0 = streak along the velocity, 1 = glint, 2 = halo
uniform int profile : hint_range(0, 2) = 1;
uniform float strength = 1.0;
uniform vec3 col_core : source_color = vec3(0.92, 0.99, 1.0);
uniform vec3 col_yellow : source_color = vec3(0.62, 0.9, 1.0);
uniform vec3 col_orange : source_color = vec3(0.3, 0.65, 0.95);

varying float life;
varying flat float seed;

void vertex() {
    life = COLOR.r;
    seed = fract(float(INSTANCE_ID) * 0.618034 + 0.29);
    float s = length(MODEL_MATRIX[0].xyz);
    if (profile == 0) {
        vec3 center = MODEL_MATRIX[3].xyz;
        vec3 axis = MODEL_MATRIX[1].xyz;
        vec3 side = normalize(cross(axis, CAMERA_POSITION_WORLD - center) + vec3(1e-5));
        VERTEX = center + side * VERTEX.x * s + axis * VERTEX.y;
        MODELVIEW_MATRIX = VIEW_MATRIX;
    } else {
        MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(INV_VIEW_MATRIX[0].xyz * s, 0.0), vec4(INV_VIEW_MATRIX[1].xyz * s, 0.0), vec4(INV_VIEW_MATRIX[2].xyz * s, 0.0), MODEL_MATRIX[3]);
    }
}

void fragment() {
    vec2 uv = UV * 2.0 - 1.0;
    float light;
    float fade = smoothstep(0.0, 0.06, life) * (1.0 - smoothstep(0.55, 1.0, life));
    if (profile == 0) {
        light = pow(max(1.0 - abs(uv.x), 0.0), 2.0) * pow(max(1.0 - abs(uv.y), 0.0), 1.2) * 0.8;
    } else if (profile == 1) {
        float cross_ = exp(-abs(uv.x) * 28.0) * max(1.0 - abs(uv.y), 0.0) + exp(-abs(uv.y) * 28.0) * max(1.0 - abs(uv.x), 0.0);
        light = (cross_ + exp(-dot(uv, uv) * 40.0)) * pow(abs(sin(life * PI * 2.0 + seed * TAU)), 2.0);
    } else {
        light = exp(-dot(uv, uv) * 4.5) * (1.0 - smoothstep(0.7, 1.0, length(uv))) * 0.35;
    }
    ALBEDO = mix(col_orange, mix(col_yellow, col_core, clamp(light, 0.0, 1.0)), clamp(light * 2.0, 0.0, 1.0)) * strength;
    ALPHA = clamp(light * fade, 0.0, 1.0);
}
