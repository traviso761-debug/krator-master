// The look, shared by character_fx_smoke.gdshader and character_fx_smoke_body.gdshader.


uniform sampler2D noise_tex : filter_linear, repeat_enable;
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
    vec2 p = UV - 0.5;
    p.y = -p.y;
    vec2 nuv = UV * 0.5 + vec2(seed, seed * 3.7 + life * 0.15);
    float n = texture(noise_tex, nuv).r;
    float n2 = texture(noise_tex, nuv * 2.3 + 0.37).r;
    float R = 0.36 * mix(grow, 1.0, min(life * 2.0, 1.0));
    float bulge = texture(noise_tex, vec2(atan(p.y, p.x) * 0.3183 + seed, seed * 1.9 + life * 0.1)).r;
    float d = length(p) / (0.85 + 0.3 * bulge) + (n - 0.5) * erosion * 0.2;
    float e = d / max(R, 0.001);
    float body = (1.0 - smoothstep(0.45, 1.0, e)) * (1.0 - smoothstep(0.4, 0.5, length(p)));
    float s = dot(p, normalize(light_dir)) / max(R, 0.001) + (n2 - 0.5) * 0.6 - life * age_shift;
    vec3 c = mix(col_dark, col_mid, smoothstep(-0.5, 0.2, s));
    c = mix(c, col_light, smoothstep(0.2, 0.8, s));
    if (rim) {
        c = mix(c, col_rim, smoothstep(0.7, 1.0, e) * (1.0 - smoothstep(-0.2, 0.4, s)) * 0.6);
    }
    ALBEDO = c;
    ALPHA = body * (0.55 + 0.35 * n2) * (1.0 - smoothstep(fade_start, 1.0, life)) * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.6);
}
