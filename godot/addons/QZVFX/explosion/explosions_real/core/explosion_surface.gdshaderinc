uniform sampler2D turbulence : filter_linear_mipmap, repeat_enable;
uniform bool scorch = false;
uniform vec3 col_hot : source_color = vec3(1.0, 0.98, 0.85);
uniform vec3 col_line : source_color = vec3(1.0, 0.55, 0.15);
uniform vec3 col_fill : source_color = vec3(0.78, 0.20, 0.12);
uniform vec3 col_dark : source_color = vec3(0.28, 0.10, 0.10);

instance uniform float progress = 0.0;
instance uniform float fade = 0.0;

#ifdef WRAP
#include "ground_head.gdshaderinc"
#endif

void vertex() {
#ifdef WRAP
#include "ground_vertex.gdshaderinc"
#else
    VERTEX.y += 0.013;
#endif
}

void fragment() {
    vec2 uv = UV;
    float surface = 1.0;
#ifdef WRAP
#include "ground_fragment.gdshaderinc"
    uv = ground_uv;
    surface = ground_surface;
#endif
    vec2 p = uv * 2.0 - 1.0;
    float r = length(p);
    float coarse = texture(turbulence, p * 0.67 + vec2(0.11, 0.44)).r;
    float fine = texture(turbulence, p * 2.37 - vec2(0.4, progress * 0.19)).r;
    float breakup = 0.70 * coarse + 0.30 * fine;
    float edge = 1.0 - smoothstep(0.80, 0.99, r);
    if (scorch) {
        float profile = r + (breakup - 0.5) * 0.46;
        float stain = 1.0 - smoothstep(0.55, 0.96, profile);
        float fissure = 1.0 - smoothstep(0.012, 0.092, abs(fine - coarse * 0.68 - 0.22));
        float heat = fissure * smoothstep(0.41, 0.70, breakup) * (1.0 - progress) * (1.0 - fade);
        ALBEDO = mix(mix(col_dark, col_fill, stain), col_hot, heat * 0.86) + col_line * edge * 0.07;
        ALPHA = stain * edge * surface * (1.0 - fade) * mix(0.41, 0.87, progress);
    } else {
        float front = mix(0.14, 0.90, progress);
        float d = abs(r - front + (coarse - 0.5) * 0.12);
        float width = max(fwidth(r) * 0.77, mix(0.10, 0.025, progress));
        float crest = 1.0 - smoothstep(width * 0.40, width * 1.64, d);
        float wake = exp(-abs(r - front * 0.72) * 13.0) * (0.13 + breakup * 0.38);
        vec3 color = mix(col_fill, col_line, crest * 0.75 + 0.15);
        color = mix(color, col_hot, crest * (1.0 - progress) * 0.63);
        ALBEDO = color * (0.7 + crest * (1.0 - progress) * 1.7);
        ALPHA = (crest * 0.61 + wake) * edge * surface * (1.0 - fade) * (1.0 - progress * 0.71);
    }
}
