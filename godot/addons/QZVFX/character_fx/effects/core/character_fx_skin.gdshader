shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back;
// Skins over a model; `style` picks one (burning, poisoned, cursed, electrified, healing, flash, rim).

#include "character_fx_common.gdshaderinc"

uniform int style : hint_range(0, 6) = 0;
uniform float gain = 1.0;

void vertex() {
    BODY_VARYINGS
    LIE_ON_TOP
}

// lays `top` (with strength `k`) over the color built so far
void over(inout vec3 c, inout float al, vec3 top, float k) {
    k = clamp(k, 0.0, 1.0);
    float o = k + al * (1.0 - k);
    c = (top * k + c * al * (1.0 - k)) / max(o, 0.0001);
    al = o;
}

void fragment() {
    vec3 p = rest_pos;
    float t = TIME;
    float h = (world_pos.y - base_y) / max(height, 0.01);
    float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
    vec3 c = vec3(0.0);
    float al = 0.0;
    if (style == 0) {
        vec4 a = tri(surface_tex, p * 1.5, rest_nrm);
        vec4 flow = tri(surface_tex, p * 1.1 + vec3(0.0, -t * 0.22, t * 0.05), rest_nrm);
        vec2 cr = creep(h, a.r, amount);
        float char_mask = smoothstep(0.25, 0.75, a.r + (1.0 - h) * 0.25);
        float crack = 1.0 - smoothstep(0.0, 0.16, a.b);
        float heat = smoothstep(0.25, 0.85, flow.r);
        over(c, al, col_deep, cr.x * (0.45 + 0.45 * char_mask));
        over(c, al, mix(col_red, col_orange, heat) * (1.2 + 2.6 * heat), cr.x * crack * (0.35 + heat));
        over(c, al, col_yellow * 4.5, cr.x * (1.0 - smoothstep(0.0, 0.05, a.b)) * smoothstep(0.55, 0.9, flow.r));
        over(c, al, col_orange * 2.6, cr.x * pow(rim, 2.2) * (0.35 + flow.r));
        over(c, al, col_core * 5.0, cr.y);
    } else if (style == 1) {
        vec4 a = tri(surface_tex, vec3(p.x * 1.9, p.y * 0.75 + t * 0.12, p.z * 1.9), rest_nrm);
        vec4 w = tri(surface_tex, p * 0.9 + t * 0.03, rest_nrm);
        vec4 v = tri(surface_tex, p * 1.7 + (w.r - 0.5) * 0.5, rest_nrm);
        vec2 cr = creep(h, w.r, amount);
        float slime = smoothstep(0.52, 0.68, a.r);
        float lip = slime * (1.0 - smoothstep(0.68, 0.8, a.r));
        float vein = (1.0 - smoothstep(0.0, 0.12, v.b)) * smoothstep(0.35, 0.7, w.a);
        float throb = 0.6 + 0.4 * sin(t * 3.0 - h * 7.0);
        // bubbles: round cells that swell and burst, each on its own beat
        vec4 bb = tri(surface_tex, p * 3.1 + vec3(0.0, t * 0.04, 0.0), rest_nrm);
        float beat = fract(bb.r * 3.0 + t * 0.55);
        float bubble = (1.0 - smoothstep(0.0, 0.07, abs(bb.g - beat * 0.35))) * (1.0 - beat) * step(0.5, bb.r);
        over(c, al, col_deep * 1.4, cr.x * 0.4);
        over(c, al, mix(col_red, col_orange, a.r) * (0.9 + 0.5 * rim), cr.x * slime * 0.85);
        over(c, al, col_yellow * 1.7, cr.x * lip * 0.8);
        over(c, al, col_yellow * 2.4 * throb, cr.x * vein * 0.85);
        over(c, al, col_core * 2.8, cr.x * bubble);
        vec3 half_v = normalize(VIEW + normalize(vec3(-0.4, 0.8, 0.45)));
        float wet = pow(max(dot(normalize(NORMAL + (a.rrr - 0.5) * 0.7), half_v), 0.0), 40.0);
        over(c, al, col_core * 2.2, cr.x * slime * wet);
        over(c, al, col_orange * 2.0, cr.x * pow(rim, 2.5) * 0.8);
    } else if (style == 2) {
        vec4 w = tri(surface_tex, p * 0.8 + vec3(0.0, -t * 0.05, t * 0.02), rest_nrm);
        vec4 v = tri(surface_tex, p * 1.5 + vec3(w.r, w.a, w.r) * 0.45, rest_nrm);
        vec4 smoke = tri(surface_tex, p * 0.9 + vec3(0.0, -t * 0.14, 0.0), rest_nrm);
        vec2 cr = creep(h, w.r, amount);
        float vein = 1.0 - smoothstep(0.0, 0.13, v.b);
        float beat = pow(fract(h * 0.8 - t * 0.75 + w.r * 0.25), 5.0);
        over(c, al, col_deep, cr.x * (0.5 + 0.4 * smoothstep(0.35, 0.75, smoke.r)));
        over(c, al, col_red * 1.2, cr.x * (1.0 - smoothstep(0.0, 0.3, v.b)) * 0.6);
        over(c, al, col_yellow * (1.2 + 4.0 * beat), cr.x * vein * (0.5 + beat));
        over(c, al, col_orange * 2.4, cr.x * pow(rim, 2.4) * (0.4 + smoke.r));
        over(c, al, col_core * 4.0, cr.y);
    } else if (style == 3) {
        // Current: thin lines where two drifting noises meet.
        vec4 a = tri(surface_tex, p * 1.35 + vec3(t * 0.35, -t * 0.8, 0.0), rest_nrm);
        vec4 b = tri(surface_tex, p * 1.6 + vec3(-t * 0.5, t * 0.55, t * 0.3), rest_nrm);
        float tick = floor(t * 13.0);
        float spot = smoothstep(0.55, 0.75, tri(surface_tex, p * 0.8 + vec3(tick * 0.371, tick * 0.137, tick * 0.529), rest_nrm).r);
        float d = abs(a.r - b.r);
        float line = 1.0 - smoothstep(0.0, 0.035, d);
        float glow = 1.0 - smoothstep(0.0, 0.2, d);
        float flick = 0.75 + 0.25 * sin(t * 47.0) * sin(t * 31.0 + 1.0);
        over(c, al, col_deep, amount * 0.28);
        over(c, al, col_red * 1.6, amount * pow(rim, 1.6) * 0.65 * flick);
        over(c, al, col_orange * 2.2, amount * glow * spot * 0.75);
        over(c, al, col_core * 6.0, amount * line * spot);
        over(c, al, col_yellow * 3.0, amount * pow(rim, 4.0) * flick);
    } else if (style == 4) {
        vec4 a = tri(surface_tex, p * 1.2 + vec3(0.0, -t * 0.35, 0.0), rest_nrm);
        float k = fract(h * 1.35 - t * 0.7 + (a.r - 0.5) * 0.12);
        float band = smoothstep(0.0, 0.5, k) * (1.0 - smoothstep(0.9, 1.0, k));
        float lead = smoothstep(0.84, 0.92, k) * (1.0 - smoothstep(0.92, 1.0, k));
        float mote = smoothstep(0.82, 0.95, tri(surface_tex, p * 3.4 + vec3(0.0, -t * 0.5, 0.0), rest_nrm).a * (0.6 + a.r * 0.7));
        over(c, al, col_orange * 1.5, amount * band * band * 0.55);
        over(c, al, col_yellow * 2.8, amount * lead * 0.9);
        over(c, al, col_yellow * 1.8, amount * pow(rim, 2.2) * 0.8);
        over(c, al, col_core * 4.0, amount * mote);
    } else if (style == 5) {
        over(c, al, mix(col_orange * 1.6, col_core * 3.2, pow(rim, 1.5)), amount * (0.72 + 0.28 * rim));
    } else {
        float wave = 0.75 + 0.25 * sin((world_pos.y - base_y) * 9.0 - t * 4.0);
        over(c, al, col_orange * 2.2 * wave, amount * pow(rim, 2.6));
        over(c, al, col_yellow * 1.5, amount * 0.05);
    }
    over(c, al, col_core * 3.0, flash * 0.6);
    ALBEDO = c * gain;
    ALPHA = al;
}
