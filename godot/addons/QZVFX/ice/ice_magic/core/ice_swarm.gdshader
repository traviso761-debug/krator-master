shader_type spatial;
render_mode cull_disabled, depth_draw_always;
#include "ice_surface.gdshaderinc"

uniform float height = 4.0;
instance uniform float stretch = 1.0;
uniform float radius_low = 0.4;
uniform float radius_high = 2.0;
uniform float rise = 0.3;
uniform float swirl = 4.0;
uniform float shard_size = 0.3;

void vertex() {
    float seed = INSTANCE_CUSTOM.r;
    float h = fract(seed + t * rise);
    float r = mix(radius_low, radius_high, pow(h, 1.4)) * (0.75 + 0.5 * hash11(seed * 3.0));
    float a = INSTANCE_CUSTOM.g * TAU + t * swirl * (1.3 - h * 0.6);
    float gone = max(t - t_end, 0.0);
    float live = clamp(t / 0.6, 0.0, 1.0) * clamp(1.0 - gone / 0.6, 0.0, 1.0) * smoothstep(0.0, 0.12, h) * (1.0 - smoothstep(0.85, 1.0, h));
    vec3 along = normalize(vec3(-sin(a), rise * 0.8, cos(a)));
    vec3 out_ = vec3(cos(a), 0.0, sin(a));
    vec3 side = normalize(cross(along, out_));
    vec3 v = spin_axis(VERTEX, vec3(0.0, 1.0, 0.0), t * 6.0 * (hash11(seed) - 0.5));
    v *= shard_size * (0.5 + hash11(seed * 7.0)) * live;
    obj_pos = VERTEX * shard_size + seed * 9.0;
    hgt = 0.7;
    vanish = live <= 0.0 ? 2.0 : 0.0;
    flare = 0.05;
    VERTEX = mat3(out_, along, side) * v + out_ * r * (1.0 + gone * 2.0) + vec3(0.0, h * height * stretch, 0.0);
}
