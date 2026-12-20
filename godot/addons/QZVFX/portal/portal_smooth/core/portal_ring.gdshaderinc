#ifdef WRAP
#include "ground_head.gdshaderinc"
#endif
// Smooth growing ring from `r_start` to `r_end`. COLOR.r = particle age.

uniform float grid = 33.0;
uniform float r_start : hint_range(0.0, 1.0) = 0.15;
uniform float r_end : hint_range(0.0, 1.0) = 1.0;
uniform vec3 col_core : source_color = vec3(0.92, 0.99, 1.0);
uniform vec3 col_yellow : source_color = vec3(0.62, 0.9, 1.0);
uniform vec3 col_orange : source_color = vec3(0.3, 0.65, 0.95);
uniform vec3 col_red : source_color = vec3(0.18, 0.4, 0.75);
uniform vec3 col_deep : source_color = vec3(0.08, 0.15, 0.4);

varying float life;

void vertex() {
    life = COLOR.r;
#ifdef WRAP
#include "ground_vertex.gdshaderinc"
#endif
}

#ifdef WRAP
#define UV ground_uv
#endif
void fragment() {
#ifdef WRAP
#include "ground_fragment.gdshaderinc"
#endif
    vec2 p = UV * 2.0 - 1.0;
    float lc = clamp(life, 0.0, 1.0);
    float e = 1.0 - pow(1.0 - lc, 2.5);  // fast at first, slow at the end
    float R = mix(r_start, r_end, e) * 0.9;
    float wd = mix(0.075, 0.025, e);
    float d = length(p) - R;
    float ring = exp(-d * d / (wd * wd)) + 0.25 * exp(-abs(d) / (wd * 4.0));
    float inner = 0.18 * (1.0 - smoothstep(0.0, R, length(p))) * (1.0 - e);  // a faint disc of light inside it
    vec3 c = mix(col_core, col_orange, smoothstep(0.0, 0.8, lc));
    ALBEDO = mix(c, col_yellow, 0.3) * 2.2;
    ALPHA = clamp(ring + inner, 0.0, 1.0) * (1.0 - smoothstep(0.2, 1.0, lc)) * (1.0 - smoothstep(0.8, 1.0, length(p)));
#ifdef WRAP
    ALPHA *= ground_surface;
#endif
}
