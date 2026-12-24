// The look, shared by weapon_flame_particle.gdshader and weapon_flame_particle_body.gdshader.


uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D cloud_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

uniform float grid = 14.0;
uniform float shrink : hint_range(0.0, 1.0) = 0.85;
uniform float erosion : hint_range(0.0, 1.0) = 0.2;
uniform float edge : hint_range(0.0, 1.0) = 0.35;
uniform float dither : hint_range(0.0, 0.4) = 0.12;

uniform vec3 col_core : source_color = vec3(1.0, 0.96, 0.72);
uniform vec3 col_yellow : source_color = vec3(1.0, 0.82, 0.25);
uniform vec3 col_orange : source_color = vec3(1.0, 0.54, 0.12);
uniform vec3 col_red : source_color = vec3(0.88, 0.23, 0.12);
uniform vec3 col_deep : source_color = vec3(0.54, 0.11, 0.15);


// Fades the flame where it meets the floor.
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
    float h = 1.0 - UV.y;  // 0 at the base of the flame, 1 at its tip
    float x = (UV.x - 0.5) * 2.0;
    float age = life;
    // Turbulence that rises with the flame: a slow wide layer and a fast fine one bend it sideways, more toward the tip.
    float t1 = texture(cloud_tex, vec2(x * 0.35 + seed * 9.0, h * 0.9 - age * 1.6 + seed * 3.0)).r - 0.5;
    float t2 = texture(cloud_tex, vec2(x * 0.9 + seed * 4.0 + 0.3, h * 2.1 - age * 3.4)).g - 0.5;
    float sway = sin(age * 9.0 + seed * 6.2832 + h * 4.0) * 0.08 * h;
    float xs = x + (t1 * 0.55 + t2 * 0.3) * h + sway;
    // Outline: wide at the base, narrowing to a ragged, flickering point.
    float w = 0.6 * pow(max(1.0 - h, 0.0), 0.85) * mix(0.5, 1.0, smoothstep(0.0, 0.3, h)) * (1.0 - age * shrink * 0.6);  // rounded at the bottom
    float top = h + t2 * 0.25;
    float d = abs(xs) / max(w, 0.001);
    float body = (1.0 - smoothstep(0.55, 1.0, d)) * (1.0 - smoothstep(0.76, 1.0, top)) * smoothstep(0.0, 0.32, h);  // grows out of the blade: no hard bottom edge
    // Heat: hottest low and in the middle, cooling toward the edge, the tip and with age. The bright core is a narrower flame inside.
    float heat = clamp(1.0 - h * 0.8 - d * 0.5 + t1 * 0.6 - age * 0.45, 0.0, 1.0);
    heat = max(heat, (1.0 - smoothstep(0.0, 0.45, d)) * (1.0 - smoothstep(0.0, 0.6, h + t2 * 0.2)) * (1.0 - age * 0.6));
    vec3 c = mix(col_deep, col_red, smoothstep(0.0, 0.25, heat));
    c = mix(c, col_orange, smoothstep(0.2, 0.5, heat));
    c = mix(c, col_yellow, smoothstep(0.45, 0.75, heat));
    c = mix(c, col_core, smoothstep(0.75, 1.0, heat));
    float a = body * smoothstep(0.0, 0.08, age) * (1.0 - smoothstep(0.7, 1.0, age)) * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.04);
    // Mostly additive (it glows) but with some body, so overlapping flames do not turn white.
    ALBEDO = c * a * (0.5 + 0.55 * heat);
    ALPHA = a * mix(0.3, 0.7, heat);
}
