shader_type spatial;
render_mode cull_disabled, depth_draw_always;
#include "ice_surface.gdshaderinc"
// Chunks (CUSTOM0 = chunk centre) fly together overhead into one shape, which draws back and slams down.

uniform float drop_height = 4.0;
uniform float gather_time = 0.7;
uniform float slam_at = 1.3;

void vertex() {
    vec3 c = CUSTOM0.xyz;
    float seed = hash11(dot(c, vec3(7.3, 3.9, 5.7)));
    float a = clamp((t - seed * 0.35) / gather_time, 0.0, 1.0);
    float ease = 1.0 - pow(1.0 - a, 3.0);
    vec3 scatter = vec3(hash11(seed * 3.0), hash11(seed * 5.0), hash11(seed * 9.0)) - 0.5;
    vec3 away = normalize(c - vec3(0.0, 1.4, 0.0) + scatter * 2.0) * 3.5;
    vec3 piece = spin_axis(VERTEX - c, normalize(scatter + vec3(0.0, 0.6, 0.01)), (1.0 - ease) * 7.0);
    vec3 pos = c + away * (1.0 - ease) + piece * mix(0.3, 1.0, ease);
    float fall = clamp((t - (slam_at - 0.26)) / 0.26, 0.0, 1.0);
    float rear = smoothstep(slam_at - 0.65, slam_at - 0.3, t) * 0.6;  // draws back before it strikes
    pos.y += (drop_height + rear) * (1.0 - fall * fall * fall);
    float gone = t - t_end - seed * 0.2;
    obj_pos = VERTEX;
    hgt = clamp(VERTEX.y / 3.2, 0.0, 1.0);
    vanish = a <= 0.0 ? 2.0 : (gone > 0.0 ? smoothstep(0.3, 0.9, gone) * 1.1 : (1.0 - a) * 0.5);
    flare = step(slam_at, t) * exp(-max(t - slam_at, 0.0) * 7.0) * 0.7;
    VERTEX = shatter(pos, c, c, gone, seed, 2.2, vec3(0.0, -0.4, 0.0));
}
