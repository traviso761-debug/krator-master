shader_type spatial;
render_mode cull_disabled, depth_draw_always;
#include "ice_surface.gdshaderinc"

uniform float form_time = 0.25;
uniform float turn = 0.0;  // radians per second around the long axis (Y)
uniform float twist = 0.0;  // radians of twist from foot to tip
uniform float force = 1.6;

void vertex() {
    float form = clamp(t / max(form_time, 0.001), 0.0, 1.0);
    float gone = t - t_end;
    vec3 v = VERTEX;
    float a = v.y * twist + t * turn;
    v.xz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * v.xz;
    obj_pos = VERTEX;
    hgt = clamp(VERTEX.y * 0.5 + 0.5, 0.0, 1.0);
    vanish = gone > 0.0 ? smoothstep(0.25, 0.8, gone) * 1.1 : 1.0 - form;
    flare = (1.0 - form) * 0.8;
    vec3 centre = CUSTOM0.xyz;
    float ca = centre.y * twist + t * turn;  // the piece's middle turns with the crystal
    centre.xz = mat2(vec2(cos(ca), sin(ca)), vec2(-sin(ca), cos(ca))) * centre.xz;
    VERTEX = shatter(v * (0.6 + 0.4 * form), centre * (0.6 + 0.4 * form), CUSTOM0.xyz, gone, 0.3, force, inverse(mat3(MODEL_MATRIX)) * vec3(0.0, -1.0, 0.0));
}
