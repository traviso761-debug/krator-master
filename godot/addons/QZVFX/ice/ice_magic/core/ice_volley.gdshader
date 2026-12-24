shader_type spatial;
render_mode cull_disabled, depth_draw_always;
#include "ice_surface.gdshaderinc"

uniform float count = 9.0;
uniform float arc = 1.6;
uniform float fire_at = 1.0;
uniform float fire_step = 0.09;
instance uniform bool aimed = false;
instance uniform vec3 endpoint = vec3(0.0, 0.0, -14.0);
uniform float reach = 14.0;
uniform float velocity = 26.0;

void vertex() {
    float i = INSTANCE_CUSTOM.r;
    float u = count > 1.0 ? i / (count - 1.0) : 0.5;
    float a = mix(-1.9, 1.9, u);
    float form = clamp((t - i * 0.06) / 0.4, 0.0, 1.0);
    float f = t - (fire_at + i * fire_step);
    float go = max(f, 0.0);
    float travelled = velocity * go + 30.0 * go * go;
    vec3 pos = vec3(sin(a) * arc, cos(a) * arc * 0.7 + sin(t * 3.0 + i) * 0.06, 0.5);
    vec3 launch = vec3(pos.x, cos(a) * arc * 0.7, 0.5);
    vec3 path = (f >= 0.0 ? INSTANCE_CUSTOM.gba : endpoint) - launch;
    float distance_to_tip = length(path);
    vec3 forward = distance_to_tip > 0.0001 ? path / distance_to_tip : vec3(0.0, 0.0, -1.0);
    pos.xy *= 1.0 - 0.55 * clamp(go * 3.0, 0.0, 1.0);
    pos.z += smoothstep(-0.3, 0.0, f) * step(f, 0.0) * 0.45 - travelled;
    vec3 v = VERTEX * vec3(0.3, 1.5 * (1.0 + clamp(go * 8.0, 0.0, 1.0)), 0.3);
    float roll = t * 3.0 + i;
    v.xz = mat2(vec2(cos(roll), sin(roll)), vec2(-sin(roll), cos(roll))) * v.xz;
    v = vec3(v.x, v.z, -v.y);  // the long axis now points forward
    if (aimed) {
        if (f >= 0.0) { pos = launch + forward * min(travelled, distance_to_tip); }
        vec3 up = abs(forward.y) > 0.99 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
        vec3 right = normalize(cross(forward, up));
        v = mat3(right, cross(right, forward), -forward) * v;
    }
    obj_pos = VERTEX + i;
    hgt = clamp(VERTEX.y + 0.5, 0.0, 1.0);
    vanish = (travelled > (aimed ? distance_to_tip : reach) || t > t_end) ? 2.0 : 1.0 - form;
    flare = (1.0 - form) * 0.7 + step(0.0, f) * exp(-go * 8.0) * 0.9;
    VERTEX = v + pos;
}
