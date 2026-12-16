shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
// A flying spark: a tiny bright ember drawn out a little along its path, in several sizes, that flickers and wanders
// from side to side in the hot air. It is never drawn thinner than a couple of pixels (it fades instead), so far sparks
// do not shimmer. Colored by the particle's color gradient (the palette recolors the gradient) and faded by the
// gradient's alpha.

#include "particle_common.gdshaderinc"

// how long a moving spark is drawn, against its width
uniform float stretch : hint_range(1.0, 8.0) = 2.4;
uniform float brightness : hint_range(0.0, 12.0) = 3.0;
// half the width of the thinnest spark on screen, in pixels
uniform float min_pixels : hint_range(0.5, 8.0) = 1.8;
// how far a spark drifts off its path by the end of its life, in meters
uniform float wander : hint_range(0.0, 1.0) = 0.14;

varying float thin;  // how much a spark widened to stay visible has to fade

void vertex() {
    seed = hash(float(INSTANCE_ID));  // never from a position: a moving particle would re-roll it every frame
    float age = clamp(INSTANCE_CUSTOM.y, 0.0, 1.0);
    vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));

    // two slow waves per direction, each spark on its own beat, widening as it ages
    vec3 beat = vec3(2.1, 1.7, 2.6) * (0.8 + 0.6 * hash(seed * 3.0));
    vec3 start = vec3(hash(seed * 11.0), hash(seed * 17.0), hash(seed * 23.0)) * TAU;
    vec3 swing = vec3(1.0, 0.35, 1.0) * wander * age;
    vec3 drift = (sin(TIME * beat + start) + 0.5 * sin(TIME * beat.zxy * 2.3 + start.yzx)) * swing;
    vec3 drifting = (cos(TIME * beat + start) * beat + 1.15 * cos(TIME * beat.zxy * 2.3 + start.yzx) * beat.zxy) * swing;
    vec3 at = MODEL_MATRIX[3].xyz + drift;

    // it points where it is really going: along its path, bent by the drift
    vec3 going = MODEL_MATRIX[1].xyz / max(sc.y, 0.0001) * 1.4 + drifting;
    vec2 a = (VIEW_MATRIX * vec4(normalize(going), 0.0)).xy;
    float len = min(length(a), 1.0);
    vec2 up = len > 0.05 ? normalize(a) : vec2(0.0, 1.0);
    // meters per pixel where this spark is
    float away = PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : max(-(VIEW_MATRIX * vec4(at, 1.0)).z, 0.05);
    float pixel = 2.0 * away / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
    // mostly tiny, now and then a bigger one
    float wide = abs(VERTEX.x) * sc.x * mix(0.16, 0.5, seed * seed * seed);
    float drawn = max(wide, pixel * min_pixels);
    thin = clamp(wide / max(drawn, 0.00001), 0.35, 1.0);
    vec2 q = sign(VERTEX.xy) * vec2(drawn, drawn * mix(1.0, stretch * (0.6 + 0.8 * hash(seed * 7.0)), len));
    VERTEX = vec3(vec2(up.y, -up.x) * q.x + up * q.y, 0.0);
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(at, 1.0));
}

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float core = exp(-(p.x * p.x * 14.0 + p.y * p.y * 4.5));
    float halo = exp(-dot(p, p) * 4.0) * 0.1;
    float flicker = 0.8 + 0.2 * sin(TIME * (7.0 + seed * 9.0) + seed * 40.0);
    ALBEDO = COLOR.rgb * brightness + vec3(core * core * 0.6);
    ALPHA = clamp(core + halo, 0.0, 1.0) * COLOR.a * flicker * thin * (1.0 - smoothstep(0.75, 1.0, max(abs(p.x), abs(p.y))))
            * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.1);
}
