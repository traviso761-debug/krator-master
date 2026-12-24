shader_type spatial;
render_mode cull_disabled, depth_draw_always;
#include "ice_surface.gdshaderinc"
// A serpent of crystal pieces swimming along one path: the head (no instance data) and one instance per
// body segment (custom: r = place in line, g = 0 neck .. 1 tail). Pieces appear at the ground and are used up
// at the far end.

uniform float reach = 12.0;
uniform float travel_time = 1.5;  // seconds the head needs
uniform float spacing = 0.028;  // gap between pieces, as a share of the path
uniform float lift = 3.0;
uniform float sway = 2.0;
instance uniform float stretch = 1.0;

vec3 path(float u) {
    float a = u * TAU * 1.75;
    float x = sin(a) * sway * (1.0 - u * 0.5) * (1.0 - smoothstep(0.82, 1.0, u));
    float y = lift * sin(PI * clamp(u, 0.0, 1.0)) + 0.35 + sin(a * 2.0) * 0.3 * (1.0 - u) - 1.4 * (1.0 - smoothstep(0.0, 0.1, u));
    return vec3(x, y, -reach * stretch * u);
}

void vertex() {
    float i = INSTANCE_CUSTOM.r;
    float u = t / travel_time - i * spacing;
    vec3 forward = normalize(path(u + 0.012) - path(u - 0.012));
    vec3 side = normalize(cross(forward, vec3(0.0, 1.0, 0.0)));
    mat3 frame = mat3(side, cross(side, forward), -forward);
    float size = i < 0.5 ? 1.0 : mix(0.95, 0.3, INSTANCE_CUSTOM.g);
    vec3 v = spin_axis(VERTEX * size, vec3(0.0, 0.0, 1.0), sin(t * 6.0 - i * 0.55) * 0.3);
    float gone = t - t_end;
    obj_pos = VERTEX + i * 1.7;
    hgt = clamp(VERTEX.y + 0.55, 0.0, 1.0);
    vanish = (u < 0.0 || u > 1.0) ? 2.0 : (gone > 0.0 ? smoothstep(0.1, 0.5, gone) * 1.1 : 0.0);
    flare = i < 0.5 ? 0.12 : exp(-u * 9.0) * 0.4;
    VERTEX = path(u) + frame * v;
}
