shader_type spatial;
render_mode cull_disabled, depth_draw_always;
#include "ice_surface.gdshaderinc"
// A flat grid (UV.x across, UV.y foot to lip) shaped into a breaking wave that rolls forward and freezes.

uniform float reach = 9.0;  // where it freezes
uniform float width = 6.5;
uniform float height = 2.8;
uniform float roll_time = 0.9;
instance uniform float stretch = 1.0;

vec3 wave(vec2 p, float go) {
    float ease = 1.0 - pow(1.0 - go, 2.0);
    float side = p.x * 2.0 - 1.0;
    float tall = height * smoothstep(0.0, 0.45, go) * (1.0 - 0.75 * side * side * side * side)
            * (0.92 + 0.16 * sin(p.x * 17.0) + 0.09 * sin(p.x * 41.0));
    float y;
    float z;
    if (p.y < 0.55) {
        float k = p.y / 0.55;
        y = tall * pow(k, 1.7);
        z = (1.0 - k) * tall * 0.95;
    } else {
        float k = (p.y - 0.55) / 0.45;
        float a = k * mix(1.0, 3.4, smoothstep(0.3, 1.0, go));  // the lip curls over
        float r = tall * 0.34;
        y = tall - r + r * cos(a);
        z = -r * sin(a) * 1.6;
    }
    z += (sin(p.x * 29.0 + p.y * 11.0) + sin(p.x * 13.0 - p.y * 23.0)) * 0.08 * min(tall, 1.0);
    return vec3(side * width * 0.5 * (1.0 + 0.1 * p.y), y, z - reach * stretch * ease + side * side * 1.6 * ease);
}

void vertex() {
    float go = clamp(t / roll_time, 0.0, 1.0);
    vec2 cell = (floor(CUSTOM0.xy * vec2(10.0, 5.0)) + 0.5) / vec2(10.0, 5.0);  // it breaks into plates, not single triangles
    float seed = hash11(cell.x * 91.0 + cell.y * 57.0);
    float gone = t - t_end - seed * 0.35;
    vec3 pos = wave(UV, go);
    obj_pos = pos - vec3(0.0, 0.0, -reach * stretch * (1.0 - pow(1.0 - go, 2.0)));
    hgt = UV.y;
    vanish = gone > 0.0 ? smoothstep(0.3, 0.9, gone) * 1.1 : 1.0 - clamp(t / 0.2, 0.0, 1.0);
    flare = step(roll_time, t) * exp(-max(t - roll_time, 0.0) * 6.0) * 0.45 + smoothstep(0.85, 1.0, UV.y) * 0.2;
    VERTEX = shatter(pos, wave(cell, go), vec3(cell, 0.0), gone, seed, 1.6, vec3(0.0, -0.6, 0.0));
}
