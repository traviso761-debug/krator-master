// The look, shared by character_fx_blob.gdshader and character_fx_blob_body.gdshader.


uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform float grid = 14.0;
uniform float shrink : hint_range(0.0, 1.0) = 0.85;
uniform float erosion : hint_range(0.0, 1.0) = 0.45;
uniform float edge : hint_range(0.0, 1.0) = 0.35;
uniform float dither : hint_range(0.0, 0.4) = 0.12;
// Brightness (HDR).
uniform float gain : hint_range(0.0, 4.0) = 1.4;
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

#ifndef BODY
varying float life;
varying float seed;
#endif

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
