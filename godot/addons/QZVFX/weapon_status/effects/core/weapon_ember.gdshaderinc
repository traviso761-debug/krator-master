// The look, shared by weapon_ember.gdshader and weapon_ember_body.gdshader.


uniform sampler2D noise_tex : filter_linear, repeat_enable;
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
varying float seed;
#define PARTICLE_COLOR COLOR
#endif

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float d2 = dot(p, p);
    float tw = 0.88 + 0.12 * sin(TIME * (2.0 + seed * 3.0) + seed * 40.0);
    // a white-hot pin, and around it a tinted glow that thins out smoothly (not a disc): the light of a lit grain
    float pin = exp(-d2 * 130.0);
    float halo = pow(1.0 / (1.0 + d2 * 260.0), 2.0) * (1.0 - smoothstep(0.4, 0.8, sqrt(d2)));
    ALBEDO = PARTICLE_COLOR.rgb * halo * 1.3 + mix(PARTICLE_COLOR.rgb, vec3(1.0), 0.85) * pin * 2.0;
    ALPHA = PARTICLE_COLOR.a * tw * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.04);
}
