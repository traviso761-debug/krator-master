#ifdef WRAP
#include "ground_head.gdshaderinc"
#endif
// Soft firelight added onto the floor, on a 2 x 2 plane, with an optional bed of glowing coals.

uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D coals_tex : filter_linear_mipmap, repeat_enable;
// 1 = a bed of charred, glowing coals in the middle (style 0)
uniform float coals : hint_range(0.0, 1.0) = 0.0;

// Not used here (kept so a scene of any style has the same parameters).
uniform float pixel_world = 0.07;
instance uniform float qz_size = 1.0;  // set from the effect's scale
uniform float lift = 0.04;
uniform int style : hint_range(0, 15) = 0;
uniform float arc = 0.55;
uniform float inner = 0.45;
uniform float dashes = 12.0;
uniform float ticks = 4.0;
uniform float spin = 0.15;
uniform float fill = 0.12;
uniform float period = 1.6;
uniform float waves = 3.0;
uniform float stripe = 6.0;
uniform float cracks = 9.0;
uniform float spacing = 0.5;
uniform float step_fps : hint_range(2.0, 24.0) = 10.0;

uniform vec3 col_line : source_color = vec3(1.0, 0.3, 0.25);
uniform vec3 col_fill : source_color = vec3(0.9, 0.15, 0.12);
uniform vec3 col_hot : source_color = vec3(1.0, 0.85, 0.7);
uniform vec3 col_dark : source_color = vec3(0.55, 0.1, 0.1);

instance uniform float progress = 1.0;
instance uniform float fade = 0.0;
instance uniform float flash = 0.0;

varying vec2 hs;

void vertex() {
    hs = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[2].xyz));
    VERTEX.y += lift;
#ifdef WRAP
#include "ground_vertex.gdshaderinc"
#endif
}

// A soft glowing line: d = distance from it, w = half width (meters).
float ln(float d, float w) {
    float a = abs(d);
    return clamp(1.0 - smoothstep(w * 0.5, w, a), 0.0, 1.0) + 0.35 * exp(-a / (w * 3.0));
}

#ifdef WRAP
#define UV ground_uv
#endif
void fragment() {
#ifdef WRAP
#include "ground_fragment.gdshaderinc"
#endif
    vec2 p = (UV - 0.5) * 2.0;
    vec2 wm = p * hs;  // meters from the center
    float R = hs.x;
    float r = length(wm) / R;
    float t = TIME;
    float pg = clamp(progress, 0.0, 1.0);
    float a01 = atan(wm.y, wm.x) / 6.28318 + 0.5;
    float w = 0.04;
    float edge_in = 1.0 - smoothstep(0.82, 1.0, r);  // nothing reaches the border of the plane

    // heat that drifts over the pool: a slow patch noise and a quick flicker
    float n = texture(noise_tex, wm * 0.35 + vec2(t * 0.05, -t * 0.12)).r;
    float n2 = texture(noise_tex, wm * 0.9 + vec2(-t * 0.1, t * 0.22)).r;
    float flick = 0.8 + 0.4 * texture(noise_tex, vec2(t * 0.6, 0.31)).r;

    float L = 0.0;  // thin rings
    float F = 0.0;  // the pool of light
    float cen = 0.0;  // hot spots, drawn in col_hot
    vec3 bed = vec3(0.0);  // the light of the coals
    float soot = 0.0;  // how much the coals cover the floor
    if (style == 0) {
        float pool = pow(max(1.0 - r / 0.8, 0.0), 2.0);
        F = fill * pool * (0.5 + 0.8 * n2) * flick * smoothstep(0.0, 0.12, pg - r);
        cen = smoothstep(0.62, 0.95, n * n2 * 1.8) * pool * smoothstep(0.0, 0.12, pg - r);
        if (coals > 0.0) {
            vec3 co = texture(coals_tex, wm * 0.75 + 0.5).rgb;
            float disc = (1.0 - smoothstep(0.4, 0.7, r + (co.b - 0.5) * 0.45)) * smoothstep(0.0, 0.1, pg - r * 0.8) * coals;
            float breathe = 0.6 + 0.4 * sin(t * 1.6 + co.g * 40.0 + n * 6.0);
            float hot = clamp((co.r * breathe + co.b * co.b * n2 * 0.9) * (1.15 - r), 0.0, 1.0) * disc;
            bed = mix(col_dark, col_line, smoothstep(0.15, 0.6, hot));
            bed = mix(bed, col_hot, smoothstep(0.65, 1.0, hot)) * hot * 2.6;
            soot = disc * 0.85;
        }
    } else {
        float rf = 0.05 + 0.95 * (1.0 - pow(1.0 - pg, 2.5));
        float band = 0.24 * (1.0 - 0.5 * pg);
        float tt = (rf - r) / max(band, 0.001);
        L = smoothstep(0.0, 0.2, tt) * (1.0 - smoothstep(0.5, 1.0, tt)) * (0.55 + 0.6 * n) * (1.0 - smoothstep(0.6, 1.0, pg));
        F = fill * pow(max(1.0 - r / 0.8, 0.0), 1.5) * (0.6 + 0.8 * n2);
        cen = exp(-abs(rf - r) * R * 5.0) * 0.6 * (1.0 - pg);
    }

    float k = (1.0 - clamp(fade, 0.0, 1.0)) * edge_in;
    vec3 col = col_line * L * 1.0 + col_fill * F * 0.8 + col_hot * cen * 0.7 + col_dark * F * 0.2;
    col = mix(col, col * 1.8 + col_hot * 0.4 * (L + cen), clamp(flash, 0.0, 1.0));
    col += bed * (1.0 + clamp(flash, 0.0, 1.0));
#ifdef WRAP
    k *= ground_surface;
#endif
    ALBEDO = col * k;  // premultiplied: the light adds, the coals cover
    ALPHA = soot * k;
}
