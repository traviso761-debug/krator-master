shader_type spatial;
render_mode cull_disabled, depth_draw_always;
#include "ice_surface.gdshaderinc"

uniform float force = 0.9;

void vertex() {
    float start = INSTANCE_CUSTOM.r;
    float seed = INSTANCE_CUSTOM.g;
    float age = t - start;
    float g = clamp(age / 0.24, 0.0, 1.0);
    float pop = ease_out_back(g);
    float gone = t - (max(t_end, start + 0.35) + seed * 0.3);
    vec3 scale = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
    obj_pos = VERTEX * scale + seed * 5.0;
    hgt = clamp(VERTEX.y, 0.0, 1.0);
    vanish = age <= 0.0 ? 2.0 : smoothstep(0.3, 0.9, gone) * 1.1;
    flare = exp(-max(age, 0.0) * 7.0) * 0.6;
    vec3 squash = vec3(0.55 + 0.45 * g, pop, 0.55 + 0.45 * g);
    VERTEX = shatter(VERTEX * squash, CUSTOM0.xyz * squash, CUSTOM0.xyz, gone, seed, force, inverse(mat3(MODEL_MATRIX)) * vec3(0.0, -0.5, 0.0));
}
