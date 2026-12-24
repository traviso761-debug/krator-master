#ifdef WRAP
#include "ground_head.gdshaderinc"
#endif
// Floor light under a character: 0 glow, 1 selection ring, 2 pulses, 3 frost.

uniform sampler2D surface_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform int style : hint_range(0, 3) = 0;
uniform float amount : hint_range(0.0, 1.0) = 1.0;
uniform float flash = 0.0;
uniform float gain = 1.0;
uniform vec3 col_core : source_color = vec3(0.92, 0.99, 1.0);
uniform vec3 col_yellow : source_color = vec3(0.66, 0.9, 1.0);
uniform vec3 col_orange : source_color = vec3(0.3, 0.68, 0.98);
uniform vec3 col_red : source_color = vec3(0.14, 0.4, 0.78);
uniform vec3 col_deep : source_color = vec3(0.05, 0.14, 0.36);

#ifdef WRAP
void vertex() {
#include "ground_vertex.gdshaderinc"
}
#endif

#ifdef WRAP
#define UV ground_uv
#endif
void fragment() {
#ifdef WRAP
#include "ground_fragment.gdshaderinc"
#endif
    vec2 p = UV * 2.0 - 1.0;
    float r = length(p);
    float ang = atan(p.y, p.x) / TAU;
    float n = texture(surface_tex, UV * 1.1 + vec2(TIME * 0.03, -TIME * 0.02)).r;
    float n2 = texture(surface_tex, vec2(ang * 2.0 + TIME * 0.05, r * 0.8 - TIME * 0.18)).r;
    float fall = 1.0 - smoothstep(0.2, 1.0, r);
    vec3 c = vec3(0.0);
    if (style == 0) {
        c = col_red * fall * fall * (0.5 + n2) + col_orange * pow(fall, 3.0) * 0.8;
    } else if (style == 1) {
        float ring = exp(-pow((r - 0.72) * 26.0, 2.0));
        float outer = exp(-pow((r - 0.86) * 55.0, 2.0)) * smoothstep(0.35, 0.5, abs(fract(ang * 4.0 - TIME * 0.18) - 0.5));
        float run = pow(fract(ang - TIME * 0.4), 4.0);
        c = col_orange * (ring * (1.0 + run * 2.0) + outer) + col_core * ring * run * 1.5 + col_red * exp(-pow((r - 0.72) * 6.0, 2.0)) * 0.35;
    } else if (style == 2) {
        float k = fract(r * 1.6 - TIME * 0.7);
        float wave = smoothstep(0.55, 0.92, k) * (1.0 - smoothstep(0.92, 1.0, k)) * (1.0 - smoothstep(0.6, 1.0, r));
        c = col_orange * (wave + fall * fall * 0.35 * (0.6 + n2)) + col_core * wave * wave * 0.6;
    } else {
        vec4 t = texture(surface_tex, UV * 1.6);
        float reach = 1.0 - smoothstep(amount * 0.9 - 0.25, amount * 0.9, r + (n - 0.5) * 0.4);
        float vein = 1.0 - smoothstep(0.0, 0.1, t.b);
        c = (col_red * 0.35 * t.r + col_orange * vein * 0.55 + col_core * smoothstep(0.86, 0.97, t.a) * 0.8) * reach * (1.0 - smoothstep(0.55, 0.95, r));
    }
    ALBEDO = (c * (1.0 + flash * 2.0)) * gain * amount;
#ifdef WRAP
    ALPHA *= ground_surface;
#endif
}
