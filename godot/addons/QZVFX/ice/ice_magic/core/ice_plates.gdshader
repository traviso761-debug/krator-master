shader_type spatial;
render_mode cull_disabled, depth_draw_always;
#include "ice_surface.gdshaderinc"

uniform float radius = 1.5;

void vertex() {
    vec3 c = CUSTOM0.xyz;
    float seed = hash11(dot(c, vec3(12.9, 78.2, 37.7)));
    float start = max(c.y, 0.0) * 0.5 + seed * 0.25;
    float k = clamp((t - start) / 0.45, 0.0, 1.0);
    float e = ease_out_back(k);
    float gone = t - (t_end + seed * 0.3);
    vec3 centre = c * radius;
    vec3 piece = spin_axis(VERTEX * radius - centre, normalize(vec3(seed - 0.5, 0.6, hash11(seed) - 0.5)), (1.0 - e) * 3.5);
    vec3 v = centre + piece * k + c * (1.0 - e) * 1.8;
    obj_pos = VERTEX * radius;
    hgt = 0.6;
    vanish = k <= 0.0 ? 2.0 : smoothstep(0.35, 0.9, gone) * 1.1;
    flare = pow(max(sin(c.y * 7.0 - t * 3.2), 0.0), 16.0) * 0.22 + step(start + 0.3, t) * exp(-max(t - start - 0.3, 0.0) * 8.0) * 0.4;
    VERTEX = shatter(v, centre, c, gone, seed, 1.4, vec3(0.0, -0.6, 0.0));
}
