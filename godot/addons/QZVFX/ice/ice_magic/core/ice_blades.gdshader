shader_type spatial;
render_mode cull_disabled, depth_draw_always;
#include "ice_surface.gdshaderinc"
// Ice swords that appear in a ring above the target and plunge into it one after another.
// One instance per sword; custom: r = its number, g = how many there are.

uniform float ring = 1.7;
uniform float hang = 3.4;
uniform float fire_at = 1.1;
uniform float fire_step = 0.12;

void vertex() {
    float i = INSTANCE_CUSTOM.r;
    float a = i / max(INSTANCE_CUSTOM.g, 1.0) * TAU;
    vec3 out_ = vec3(cos(a), 0.0, sin(a));
    float form = clamp((t - i * 0.09) / 0.3, 0.0, 1.0);
    float since = t - (fire_at + i * fire_step);
    float fall = clamp(since / 0.14, 0.0, 1.0);
    vec3 from = out_ * ring + vec3(0.0, hang + sin(t * 3.0 + i) * 0.08, 0.0);
    vec3 to = out_ * ring * 0.42 + vec3(0.0, 0.75, 0.0);
    vec3 at = mix(from, to, fall * fall);
    vec3 tangent = vec3(-out_.z, 0.0, out_.x);
    float tilt = mix(0.35, 0.22, fall) - smoothstep(-0.25, 0.0, since) * step(since, 0.0) * 0.2;
    vec3 v = spin_axis(VERTEX, vec3(0.0, 1.0, 0.0), -a + (1.0 - fall) * sin(t * 2.0 + i) * 0.5);
    vec3 c = spin_axis(CUSTOM0.xyz, vec3(0.0, 1.0, 0.0), -a);
    v = spin_axis(v, tangent, -tilt);  // tips point at the middle
    float gone = t - t_end - hash11(i + 2.0) * 0.25;
    obj_pos = VERTEX + i * 2.0;
    hgt = clamp(VERTEX.y * 0.5 + 0.5, 0.0, 1.0);
    vanish = form <= 0.0 ? 2.0 : (gone > 0.0 ? smoothstep(0.25, 0.8, gone) * 1.1 : 1.0 - form);
    flare = (1.0 - form) * 0.7 + step(0.14, since) * exp(-max(since - 0.14, 0.0) * 6.0) * 0.8;
    VERTEX = shatter(v * ease_out_back(form) + at, spin_axis(c, tangent, -tilt) + at, CUSTOM0.xyz, gone, i * 0.13, 1.4, vec3(0.0, -0.5, 0.0));
}
