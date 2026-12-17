// The look, shared by weapon_glint.gdshader and weapon_glint_body.gdshader.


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
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    if (zs >= 0.99999) {
        return 1.0;
    }
    zs = zs * 2.0 - 1.0;  // OpenGL depth runs -1 to 1 where Vulkan's runs 0 to 1, and the far plane is 1 instead of 0
#else
    if (zs <= 0.00001) {
        return 1.0;
    }
#endif
    vec4 sv = ip * vec4(suv * 2.0 - 1.0, zs, 1.0);
    return clamp((-sv.z / sv.w + vz) / dist, 0.0, 1.0);
}

#ifndef BODY
varying float life;
#endif

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float sw = smoothstep(0.0, 0.5, life) * (1.0 - smoothstep(0.5, 1.0, life));  // swells, then shrinks
    sw = sqrt(sw);
    vec2 a2 = abs(p);
    // four thin spikes that taper to nothing, a shorter pair on the diagonals, a tiny white pin at the center
    float len = 0.95 * sw + 0.001;
    float h = exp(-a2.y * (28.0 + 140.0 * a2.x)) * (1.0 - smoothstep(0.0, len, a2.x));
    float v = exp(-a2.x * (28.0 + 140.0 * a2.y)) * (1.0 - smoothstep(0.0, len, a2.y));
    vec2 q = vec2(p.x + p.y, p.x - p.y) * 0.7071;
    vec2 aq = abs(q);
    float d = (exp(-aq.y * (36.0 + 160.0 * aq.x)) * (1.0 - smoothstep(0.0, len * 0.5, aq.x)) + exp(-aq.x * (36.0 + 160.0 * aq.y)) * (1.0 - smoothstep(0.0, len * 0.5, aq.y))) * 0.4;
    float pin = exp(-dot(p, p) * 110.0);
    float haze = exp(-dot(p, p) * 16.0) * 0.22;
    float a = clamp(h + v + d + pin + haze, 0.0, 1.0);
    ALBEDO = mix(col_yellow, col_core, clamp(pin * 1.5 + (h + v) * 0.3, 0.0, 1.0)) * 2.4;
    ALPHA = a * sw * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.04);
}
