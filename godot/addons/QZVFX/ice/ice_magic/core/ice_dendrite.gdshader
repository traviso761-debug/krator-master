shader_type spatial;
render_mode cull_disabled, depth_draw_always;
#include "ice_surface.gdshaderinc"

uniform float grow_time = 0.9;
uniform float turn = 0.6;

void vertex() {
    float start = UV2.x * grow_time;
    float g = clamp((t - start) / 0.22, 0.0, 1.0);
    float gone = t - t_end;
    float a = t * turn;
    mat2 rot = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
    vec3 v = mix(CUSTOM0.xyz, VERTEX, g <= 0.0 ? 0.0 : ease_out_back(g));
    vec3 centre = CUSTOM0.xyz;
    v.xy = rot * v.xy;
    centre.xy = rot * centre.xy;
    obj_pos = VERTEX * 2.0;
    hgt = 0.5 + UV2.x * 0.5;
    vanish = g <= 0.0 ? 2.0 : smoothstep(0.3, 0.8, gone) * 1.1;
    flare = exp(-max(t - start, 0.0) * 5.0) * 0.7 + smoothstep(-0.25, 0.0, gone) * step(gone, 0.0) * 0.8;
    v = shatter(v, centre, CUSTOM0.xyz, gone, 0.7, 1.1, vec3(0.0));
    v.z -= max(gone, 0.0) * 4.0;
    VERTEX = v;
}
