shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled;
// Snow: small soft grains and clumped flakes.

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform bool flake = false;
uniform vec3 col_core : source_color = vec3(0.92, 0.99, 1.0);
uniform vec3 col_yellow : source_color = vec3(0.62, 0.9, 1.0);
uniform vec3 col_orange : source_color = vec3(0.3, 0.65, 0.95);

varying float life;
varying flat float seed;

void vertex() {
    life = COLOR.r;
    seed = fract(float(INSTANCE_ID) * 0.618034 + 0.71);
    float s = length(MODEL_MATRIX[0].xyz);
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(INV_VIEW_MATRIX[0].xyz * s, 0.0), vec4(INV_VIEW_MATRIX[1].xyz * s, 0.0), vec4(INV_VIEW_MATRIX[2].xyz * s, 0.0), MODEL_MATRIX[3]);
}

void fragment() {
    vec2 uv = UV * 2.0 - 1.0;
    float a = seed * TAU + life * (seed - 0.5) * 8.0;
    vec2 p = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * uv;
    float d = length(p * vec2(1.0, flake ? 1.35 : 1.0));
    if (flake) {
        d += (texture(noise_tex, p * 0.35 + seed * 7.0).r - 0.5) * 1.1;
    }
    ALBEDO = mix(mix(col_orange, col_yellow, seed), col_core, 1.0 - smoothstep(0.0, 0.8, d)) * 1.15;
    ALPHA = (1.0 - smoothstep(flake ? 0.35 : 0.1, 1.0, d)) * smoothstep(0.0, 0.05, life) * (1.0 - smoothstep(0.7, 1.0, life)) * 0.9;
}
