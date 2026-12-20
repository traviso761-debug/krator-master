// The look, shared by weapon_smoke.gdshader and weapon_smoke_body.gdshader.


uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D cloud_tex : filter_linear_mipmap, repeat_enable;
uniform float grid = 12.0;
uniform float erosion : hint_range(0.0, 1.0) = 0.5;
uniform float grow : hint_range(0.1, 1.0) = 0.4;
uniform float fade_start : hint_range(0.0, 0.95) = 0.55;
uniform vec2 light_dir = vec2(-0.6, 0.8);
uniform float age_shift : hint_range(-1.0, 1.0) = 0.35;
uniform bool rim = true;

uniform vec3 col_light : source_color = vec3(0.78, 0.78, 0.82);
uniform vec3 col_mid : source_color = vec3(0.56, 0.56, 0.64);
uniform vec3 col_dark : source_color = vec3(0.36, 0.36, 0.46);
uniform vec3 col_rim : source_color = vec3(0.22, 0.22, 0.32);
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
varying float seed;
#endif

void fragment() {
    vec2 p = (UV - 0.5) * 2.0;
    float r = length(p);
    // The puff forms out of its own noise (a high cut at first that sinks away) and dissolves into wisps at the end, instead of fading as a whole.
    float appear = smoothstep(0.0, 0.3, life);
    float vanish = smoothstep(fade_start, 1.0, life);
    float turn = seed * 6.2832 + life * 0.7;
    vec2 q = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * p * 0.3 + vec2(seed * 7.0, seed * 3.0);
    float n = texture(cloud_tex, q + vec2(0.0, -life * 0.1)).r * 0.65 + texture(cloud_tex, q * 1.9 + vec2(0.4, life * 0.08)).g * 0.35;
    float R = 0.85 * mix(grow * 0.4, 1.0, smoothstep(0.0, 0.7, life));
    float dens = 1.0 - r / R + (n - 0.5) * erosion * 1.4 - 0.55 * (1.0 - appear) - 0.7 * vanish;
    float body = smoothstep(0.0, 0.5, dens) * (1.0 - smoothstep(0.85, 1.0, r));
    float s = dot(p, normalize(light_dir)) / R + (n - 0.5) * 1.2 - life * age_shift;
    vec3 c = mix(col_dark, col_mid, smoothstep(-0.6, 0.1, s));
    c = mix(c, col_light, smoothstep(0.1, 0.7, s));
    if (rim) {
        c = mix(c, col_rim, (1.0 - smoothstep(0.0, 0.1, dens)) * 0.5);
    }
    ALBEDO = c;
    ALPHA = body * 0.7 * smoothstep(0.0, 0.12, life) * (1.0 - smoothstep(0.85, 1.0, life)) * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.04);
}
