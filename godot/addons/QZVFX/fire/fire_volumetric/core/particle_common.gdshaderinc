// Shared by the volumetric fire particle shaders.

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

varying float life;
varying float seed;

// 0 where the scene is at the same depth as this pixel, 1 when it is `dist` meters (or more) behind it
float soft(vec2 suv, float vz, mat4 ip, float dist) {
    float zs = texture(depth_tex, suv).r;
    if (zs <= 0.00001) {
        return 1.0;
    }
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    zs = zs * 2.0 - 1.0;
#endif
    vec4 sv = ip * vec4(suv * 2.0 - 1.0, zs, 1.0);
    return clamp((-sv.z / sv.w + vz) / dist, 0.0, 1.0);
}

float hash(float n) {
    return fract(sin(n * 12.9898 + 4.1414) * 43758.5453);
}

vec2 turn(vec2 v, float a) {
    return mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * v;
}

// One frame of an 8 x 8 flipbook.
vec2 cell(sampler2D atlas, vec2 uv, float f) {
    return texture(atlas, (vec2(mod(f, 8.0), floor(f / 8.0)) + uv) / 8.0).rg;
}

// The two nearest frames blended, t = 0..1 through the book.
vec2 flipbook(sampler2D atlas, vec2 uv, float t) {
    float f = clamp(t, 0.0, 1.0) * 63.0;
    float f0 = floor(f);
    return mix(cell(atlas, uv, f0), cell(atlas, uv, min(f0 + 1.0, 63.0)), f - f0);
}
