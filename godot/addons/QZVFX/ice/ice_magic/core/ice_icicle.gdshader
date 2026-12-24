shader_type spatial;
render_mode cull_disabled, depth_draw_always;
#include "ice_surface.gdshaderinc"

uniform float period = 1.5;
uniform float height = 5.0;

void vertex() {
    float phase = INSTANCE_CUSTOM.r;
    float seed = INSTANCE_CUSTOM.g;
    float local = t - phase * period;
    float cycle = floor(local / period);
    float c = fract(local / period);
    bool on = local >= 0.0 && (cycle + phase) * period < t_end;
    float form = clamp(c / 0.3, 0.0, 1.0);
    float fall = clamp((c - 0.45) / 0.2, 0.0, 1.0);
    float hit = (c - 0.65) * period;
    vec3 jitter = vec3(hash11(seed + cycle) - 0.5, 0.0, hash11(seed + cycle + 3.3) - 0.5) * 0.8;
    vec3 v = VERTEX * vec3(form, -form, form) * vec3(0.28, 0.9, 0.28) * (0.6 + 0.8 * seed);
    vec3 centre = CUSTOM0.xyz * vec3(0.28, -0.9, 0.28) * (0.6 + 0.8 * seed);
    v = shatter(v, centre, CUSTOM0.xyz, hit, seed + cycle, 0.7, vec3(0.0, -0.3, 0.0));
    obj_pos = VERTEX + seed * 7.0;
    hgt = clamp(VERTEX.y + 0.5, 0.0, 1.0);
    vanish = !on ? 2.0 : max(1.0 - form, smoothstep(0.1, 0.45, hit) * 1.1);
    flare = (1.0 - form) * 0.5 + step(0.0, hit) * exp(-max(hit, 0.0) * 14.0);
    VERTEX = v + jitter + vec3(0.0, mix(height, 0.3, fall * fall), 0.0);
}
