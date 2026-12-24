// The look, shared by character_fx_ember.gdshader and character_fx_ember_body.gdshader.


uniform sampler2D noise_tex : filter_linear, repeat_enable;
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
varying float seed;
#define PARTICLE_COLOR COLOR
#endif

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float d2 = dot(p, p);
    float tw = 0.75 + 0.25 * sin(TIME * (8.0 + seed * 10.0) + seed * 40.0);
    float core = exp(-d2 * 40.0);
    float glow = exp(-d2 * 9.0) * 0.6 + 0.12 * exp(-d2 * 2.5);
    ALBEDO = PARTICLE_COLOR.rgb * 2.0 + mix(PARTICLE_COLOR.rgb, vec3(1.0), 0.4) * core * 1.1;  // the hot core stays tinted, so a saturated palette stays saturated
    ALPHA = clamp(glow + core, 0.0, 1.0) * PARTICLE_COLOR.a * tw * (1.0 - smoothstep(0.6, 1.0, sqrt(d2))) * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.12);
}
