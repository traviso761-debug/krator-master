#ifdef WRAP
#include "ground_head.gdshaderinc"
#endif
// Smooth glowing ground circles on a 2 x 2 plane; `style` picks the pattern.

uniform sampler2D noise_tex : filter_linear, repeat_enable;

// Not used by the smooth version (kept so a scene of either style has the same parameters).
uniform float pixel_world = 0.01;
instance uniform float qz_size = 1.0;  // set from the effect's scale
uniform float lift = 0.04;
uniform int style : hint_range(0, 14) = 0;
uniform float dashes = 12.0;
uniform float ticks = 4.0;
uniform float spin = 0.15;
uniform float fill = 0.12;
uniform float period = 1.6;
uniform float waves = 3.0;
uniform float cracks = 9.0;
// How much larger the plane is than the circle it draws.
uniform float margin = 1.5;

uniform vec3 col_line : source_color = vec3(1.0, 0.3, 0.25);
uniform vec3 col_fill : source_color = vec3(0.9, 0.15, 0.12);
uniform vec3 col_hot : source_color = vec3(1.0, 0.85, 0.7);
uniform vec3 col_dark : source_color = vec3(0.55, 0.1, 0.1);

instance uniform float progress = 1.0;
instance uniform float fade = 0.0;
instance uniform float flash = 0.0;

varying vec2 hs;

void vertex() {
    hs = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[2].xyz)) / margin;
    VERTEX.y += lift;
#ifdef WRAP
#include "ground_vertex.gdshaderinc"
#endif
}

float hash(float x) {
    return texelFetch(noise_tex, ivec2(int(mod(x * 13.0 + 5.0, 128.0)), 17), 0).g;
}

// A soft glowing line: d = distance from it, w = half width (meters).
float ln(float d, float w) {
    float a = abs(d);
    return clamp(1.0 - smoothstep(w * 0.5, w, a), 0.0, 1.0) + 0.35 * exp(-a / (w * 3.0));
}

// the outline of a triangle (inradius 0.36) turned by `rot`: the largest of three dot products
float tri(vec2 q, float rot) {
    float d = -1e9;
    for (int k = 0; k < 3; k++) {
        float an = float(k) * 2.0943951 + rot;
        d = max(d, dot(q, vec2(cos(an), sin(an))));
    }
    return d;
}

#ifdef WRAP
#define UV ground_uv
#endif
void fragment() {
#ifdef WRAP
#include "ground_fragment.gdshaderinc"
#endif
    vec2 uc = (UV - 0.5) * 2.0;
    vec2 p = uc * margin;
    vec2 wm = p * hs;  // meters from the center
    float R = hs.x;
    float r = length(wm) / R;
    float w = 0.045;  // line half width in meters
    float a01 = atan(wm.y, wm.x) / 6.28318 + 0.5;
    float t = TIME;
    float pg = clamp(progress, 0.0, 1.0);
    float edge_in = 1.0 - smoothstep(0.7, 1.0, length(uc));  // nothing reaches the border of the plane
    float L = 0.0;  // the bright line work
    float F = 0.0;  // the soft fill
    float cen = 0.0;  // the hot spots, drawn in col_hot

    if (style == 0) {
        float dm = dashes < 0.5 ? 1.0 : smoothstep(0.3, 0.5, fract(a01 * dashes - t * spin * dashes));
        L = ln((r - 0.93) * R, w) + ln((r - 0.80) * R, w * 0.8) * dm;
        float tk = ticks > 0.5 && r > 0.58 && r < 0.70 ? smoothstep(0.1, 0.0, fract(a01 * ticks + t * spin * ticks * 0.5)) : 0.0;
        L += tk * 0.8;
        F = fill * pow(max(1.0 - r, 0.0), 1.4) * (0.7 + 0.5 * texture(noise_tex, wm * 0.3 + t * 0.02).r);
        L *= step(r, pg * 1.02);
        F *= step(r, pg * 1.02);
    } else if (style == 9) {
        float f = a01 * cracks;
        float id = floor(f);
        float rnd = hash(id);
        float reach = 0.5 + 0.5 * fract(rnd * 7.31);
        float ac = (id + 0.25 + 0.5 * rnd) / cracks;
        float wig = sin(r * 18.0 + id * 2.7) * 0.02 / max(r, 0.2);
        float dm = (fract(a01 - ac - wig + 0.5) - 0.5) * 6.28318 * length(wm);
        float wd = 0.03 * (0.55 + 0.9 * (1.0 - r));
        float live = smoothstep(0.04, 0.12, r) * (1.0 - smoothstep(reach * pg - 0.08, reach * pg, r));
        L = ln(dm, wd) * live;
        F = 0.25 * exp(-r * 3.0) * pg;
        cen = exp(-r * r * 40.0) * pg;
    } else if (style == 10) {
        float rr = 0.88 - 0.7 * fract(t / period);
        float ds = smoothstep(0.3, 0.5, fract(a01 * dashes - t * spin * dashes));
        float sf = fract(a01 * 6.0 + t * spin * 2.0);
        float spoke = r > 0.14 && r < 0.58 ? ln(min(sf, 1.0 - sf) * 6.28318 * length(wm) / 6.0, w * 0.7) : 0.0;
        L = ln((r - 0.93) * R, w) + ln((r - 0.68) * R, w * 0.8) * ds + spoke * 0.8;
        cen = ln(rr * R - length(wm), w) * 0.9 + exp(-r * r * 150.0);
        F = 0.12 * (1.0 - r);
        L *= step(r, pg * 1.02);
        cen *= step(r, pg * 1.02);
        F *= step(r, pg * 1.02);
    } else if (style == 11) {
        float hd = max(abs(wm.x) * 0.866 + abs(wm.y) * 0.5, abs(wm.y)) / (R * 0.866);
        float ds = smoothstep(0.3, 0.5, fract(a01 * dashes + t * spin * dashes));
        float hp = 0.12 + 0.76 * fract(t / period);
        L = ln((hd - 0.93) * R, w) + ln((hd - 0.64) * R, w * 0.8) * ds;
        cen = ln((hd - hp) * R, w) * (1.0 - hp) + exp(-hd * hd * 150.0);
        F = fill * (1.0 - hd);
        L *= step(hd, pg * 1.02);
        cen *= step(hd, pg * 1.02);
        F *= step(hd, pg * 1.02);
    } else if (style == 14) {
        vec2 q = wm / R;
        float rot = t * spin * 6.28318;
        float d1 = tri(q, rot);
        float d2 = tri(q, rot + 3.14159265);
        float star = (ln((d1 - 0.36) * R, w * 0.8) + ln((d2 - 0.36) * R, w * 0.8)) * step(r, 0.74);
        float tf = fract(a01 * 12.0 - t * spin * 0.5);
        float tk = r > 0.82 && r < 0.92 ? ln(min(tf, 1.0 - tf) * 6.28318 * length(wm) / 12.0, w * 0.6) : 0.0;
        L = ln((r - 0.95) * R, w) + ln((r - 0.79) * R, w * 0.8) + tk * 0.7;
        cen = star + exp(-r * r * 150.0);
        F = fill * (1.0 - r) * step(r, 0.77);
        L *= step(r, pg * 1.02);
        cen *= step(r, pg * 1.02);
        F *= step(r, pg * 1.02);
    } else {
        // pulse waves (7) and burst (8): rings that race outward and thin out
        float rf = 0.05 + 0.95 * (1.0 - pow(1.0 - pg, 2.5));
        float band = 0.24 * (1.0 - 0.5 * pg);
        float tt = (rf - r) / max(band, 0.001);
        float n = texture(noise_tex, wm * 0.4 + 0.1).r;
        L = smoothstep(0.0, 0.2, tt) * (1.0 - smoothstep(0.5, 1.0, tt)) * (0.55 + 0.6 * n);
        cen = exp(-abs(rf - r) * R * 5.0) * 0.6 * (1.0 - pg);
        L *= 1.0 - smoothstep(0.6, 1.0, pg);
    }

    // a bright spot that runs around the rings
    float chase = style == 0 || style == 10 || style == 11 || style == 14 ? 0.7 + 0.8 * pow(0.5 + 0.5 * cos((a01 * 2.0 - t * 0.12) * 6.28318), 5.0) : 1.0;
    L *= chase;
    float k = (1.0 - clamp(fade, 0.0, 1.0)) * edge_in;
    vec3 col = col_line * L * 1.8 + col_fill * F * 1.5 + col_hot * cen * 2.2 + col_dark * F * 0.4;
    col = mix(col, col * 1.8 + col_hot * 0.4 * (L + cen), clamp(flash, 0.0, 1.0));
    ALBEDO = col;  // blend_add: the color is added to the floor, scaled by ALPHA
    ALPHA = k;
#ifdef WRAP
    ALPHA *= ground_surface;
#endif
}
