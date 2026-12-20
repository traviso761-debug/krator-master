shader_type spatial;
render_mode cull_disabled, depth_draw_always;
#include "ice_surface.gdshaderinc"

void vertex() {
    float start = INSTANCE_CUSTOM.r;
    float seed = INSTANCE_CUSTOM.g;
    float s = clamp(VERTEX.y, 0.0, 1.0);
    float k = clamp((t - start) / 0.75, 0.0, 1.0);
    float lean = INSTANCE_CUSTOM.b * ease_out_back(k);
    float sway = sin(t * 2.2 + seed * 6.0) * 0.05;
    float a = lean * (0.35 + 0.65 * s) + sway * s;
    float gone = t - (t_end + seed * 0.25);
    vec3 v = VERTEX * vec3(0.3 + 0.7 * k, min(k * 1.7, 1.0), 1.0);
    v.yz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * v.yz;
    vec3 centre = CUSTOM0.xyz;
    float cs = clamp(centre.y, 0.0, 1.0);  // one angle per piece, or it tears apart
    float ca = lean * (0.35 + 0.65 * cs) + sway * cs;
    centre.yz = mat2(vec2(cos(ca), sin(ca)), vec2(-sin(ca), cos(ca))) * centre.yz;
    obj_pos = VERTEX * length(MODEL_MATRIX[1].xyz) + seed * 3.0;
    hgt = s;
    vanish = k <= 0.0 ? 2.0 : smoothstep(0.3, 0.85, gone) * 1.1;
    flare = (1.0 - k) * 0.5 + smoothstep(0.85, 1.0, s) * 0.1;
    VERTEX = shatter(v, centre, CUSTOM0.xyz, gone, seed, 0.9, inverse(mat3(MODEL_MATRIX)) * vec3(0.0, -0.6, 0.0));
}
