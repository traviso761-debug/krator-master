// The look, shared by character_fx_flame_particle.gdshader and character_fx_flame_particle_body.gdshader.


uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

uniform float grid = 14.0;
uniform float shrink : hint_range(0.0, 1.0) = 0.85;
uniform float erosion : hint_range(0.0, 1.0) = 0.45;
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

    // Upward-streaming noise: one shapes the blob, one cuts it into tongues.
    float n = texture(noise_tex, UV * 0.5 + vec2(seed, seed * 3.7 - life * 0.7)).r;
    float tn = texture(noise_tex, vec2(p.x * 1.2 + seed * 7.0, p.y * 0.3 - life * 1.4 - TIME * 0.35 + seed * 3.0)).r;
    float r = 0.4 * (1.0 - life * shrink);
    // a tall teardrop: narrow tongues that taper to a point at the top, with a ragged edge
    float tip = 1.0 + max(p.y, 0.0) * 1.8;
    float d = length(vec2(p.x * tip * (0.8 + 0.6 * tn), p.y * 0.55)) + (n - 0.5) * erosion * 0.35;
    float k = d / max(r, 0.001);
    float body = 1.0 - smoothstep(0.55, 1.0, k);  // a fairly sharp edge: a flame is a solid thing, not a haze

    float t = clamp(life + clamp(k, 0.0, 1.0) * edge, 0.0, 1.0);
    vec3 c = col_core;
    c = mix(c, col_yellow, smoothstep(0.04, 0.16, t));
    c = mix(c, col_orange, smoothstep(0.2, 0.34, t));
    c = mix(c, col_red, smoothstep(0.44, 0.6, t));
    c = mix(c, col_deep, smoothstep(0.72, 0.88, t));
    float heat = 1.0 - t;

    // never cut by the quad: the blob ends well inside it
    float a = body * (1.0 - smoothstep(0.6, 1.0, life)) * (1.0 - smoothstep(0.36, 0.5, length(p))) * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.35);
    // Capped near full brightness so overlapping flames do not blow out.
    ALBEDO = c * (0.5 + 0.55 * heat) * a;
    ALPHA = a * mix(0.3, 0.85, smoothstep(0.2, 0.7, t));
}
