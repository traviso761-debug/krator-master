shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_front;
// A soft burning shell around a model: tongues that lick upward off the silhouette (fire), or a slow smoky
// aura (curse).

#include "character_fx_common.gdshaderinc"

// Thickness of the shell at the sides, and how far the tongues are pulled upward (meters).
uniform float thickness = 0.05;
uniform float lift = 0.2;
// How fast the noise streams upward.
uniform float rise = 1.5;
uniform float gain = 1.6;

void vertex() {
    vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    vec3 wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
    float n = textureLod(surface_tex, vec2(w.x + w.z * 0.7, w.y - TIME * rise) * 0.9, 0.0).r;
    float n2 = textureLod(surface_tex, vec2(w.z - w.x * 0.6, w.y * 0.7 - TIME * rise * 1.4) * 1.7, 0.0).r;
    vec3 push = wn * thickness * (0.5 + n) * amount;
    push.y += lift * amount * n2 * n2 * (0.35 + 0.65 * clamp(wn.y + 0.6, 0.0, 1.0));
    VERTEX += inverse(mat3(MODEL_MATRIX)) * push;
    BODY_VARYINGS
}

void fragment() {
    vec3 w = world_pos;
    float n = texture(surface_tex, vec2(w.x * 1.3 + w.z * 0.9, w.y * 0.8 - TIME * rise * 0.9)).r;
    float n2 = texture(surface_tex, vec2(w.z * 2.3 - w.x * 1.7 + 0.4, w.y * 1.5 - TIME * rise * 1.7)).r;
    float facing = abs(dot(NORMAL, VIEW));
    float body = smoothstep(0.0, 0.75, facing);
    float tongue = smoothstep(0.35, 0.8, n * 0.6 + n2 * 0.4 + body * 0.25 - 0.08);
    float k = clamp(body * 0.6 + tongue * 0.6, 0.0, 1.0);
    vec3 c = mix(col_red, col_orange, smoothstep(0.15, 0.6, k));
    c = mix(c, col_yellow, smoothstep(0.55, 0.95, k));
    c = mix(c, col_core, smoothstep(0.92, 1.0, k * tongue));
    ALBEDO = c * gain;
    ALPHA = clamp(body * tongue * 1.25, 0.0, 1.0) * amount;
}
