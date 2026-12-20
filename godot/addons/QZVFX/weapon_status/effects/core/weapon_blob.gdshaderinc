// The look, shared by weapon_blob.gdshader and weapon_blob_body.gdshader.


uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D cloud_tex : filter_linear_mipmap, repeat_enable;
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
    vec2 p = UV * 2.0 - 1.0;
    float rad = max(1.0 - life * shrink, 0.05);
    float rr = length(p) / (0.64 * rad);  // 1 at the edge of the ball; the glow reaches past it
    float z = sqrt(max(1.0 - rr * rr, 0.0));  // how far toward us the ball bulges here
    vec3 nrm = vec3(p / (0.64 * rad), z);
    // two layers of plasma at different depths drift against each other: the parallax is what makes it a ball
    float turn = seed * 6.2832 + life * 0.2;  // slow, or the thin lines crawl and the ball seems to shake
    mat2 rot = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
    vec2 q = rot * p * 0.45 + vec2(seed * 5.0, seed * 2.0);
    float layer_a = texture(cloud_tex, q + nrm.xy * 0.18).r;
    float layer_b = texture(cloud_tex, q * 1.4 + 0.5 - nrm.xy * 0.18 + vec2(life * 0.03, 0.0)).g;
    float plasma = mix(layer_b, layer_a, 0.5);
    // ridged noise: thin bright filaments inside a soft envelope instead of a smooth ball
    float ridge = mix(plasma, pow(1.0 - abs(plasma * 2.0 - 1.0), 2.5), 0.6);
    float body = pow(1.0 - smoothstep(0.0, 1.05, rr), 2.0) * (0.15 + 0.5 * pow(z, 1.3)) * (0.35 + ridge * (0.5 + erosion));
    float core = exp(-rr * rr * 16.0);
    float rim = pow(1.0 - z, 2.5) * (1.0 - smoothstep(0.9, 1.1, rr)) * (0.6 + 0.8 * plasma);
    float halo = exp(-rr * rr * 1.3) * (1.0 - smoothstep(0.7, 1.0, length(p)));
    float lit = clamp(dot(nrm, normalize(vec3(-0.4, 0.55, 0.75))), 0.0, 1.0);
    float a = body * 0.5 + core * 0.7 + halo * 0.2;  // no rim term: it drew a ring at the edge of the ball
    vec3 c = mix(col_red, col_orange, smoothstep(0.0, 0.45, z));
    c = mix(c, col_yellow, smoothstep(0.3, 0.85, z * (0.65 + 0.7 * plasma)));
    c = mix(c, col_core, core * 0.9);
    c = mix(c, col_deep, smoothstep(0.55, 1.0, life) * edge * 2.0);  // cools as it ages
    float fade = smoothstep(0.0, 0.1, life) * (1.0 - smoothstep(0.55, 1.0, life));
    ALBEDO = c * gain * (0.8 + 0.45 * lit);
    ALPHA = clamp(a, 0.0, 1.0) * fade * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.04);
}
